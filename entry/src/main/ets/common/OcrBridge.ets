import { common } from '@kit.AbilityKit';
import { image } from '@kit.ImageKit';
import { fileIo } from '@kit.CoreFileKit';
import ocr from 'libocr.so';

// 图片识别：选图/拍照后在本机离线 OCR（Tesseract 原生库 + 中英文模型），
// 图片只在本机处理，不上传、不保存。识别文字再交给 BillParse 解析账单字段。

export interface GrayImage {
  data: ArrayBuffer; // 每像素 1 字节灰度，紧凑排列
  width: number;
  height: number;
}

export async function decodeToGray(uri: string): Promise<GrayImage> {
  const file: fileIo.File = fileIo.openSync(uri, fileIo.OpenMode.READ_ONLY);
  const src: image.ImageSource = image.createImageSource(file.fd);
  const pm: image.PixelMap = await src.createPixelMap({
    desiredPixelFormat: image.PixelMapFormat.RGBA_8888
  });
  let info: image.ImageInfo = await pm.getImageInfo();
  // 太大的图先缩小，长边不超过 2000；太小的放大一倍，识别更准
  const longSide: number = Math.max(info.size.width, info.size.height);
  if (longSide > 2000) {
    const s: number = 2000 / longSide;
    await pm.scale(s, s);
    info = await pm.getImageInfo();
  } else if (longSide < 900) {
    await pm.scale(2, 2);
    info = await pm.getImageInfo();
  }
  const w: number = info.size.width;
  const h: number = info.size.height;
  const buf: ArrayBuffer = new ArrayBuffer(w * h * 4);
  await pm.readPixelsToBuffer(buf);
  const rgba: Uint8Array = new Uint8Array(buf);
  const gray: Uint8Array = new Uint8Array(w * h);
  for (let i: number = 0; i < w * h; i++) {
    const r: number = rgba[i * 4];
    const g: number = rgba[i * 4 + 1];
    const b: number = rgba[i * 4 + 2];
    gray[i] = Math.round(0.299 * r + 0.587 * g + 0.114 * b);
  }
  pm.release();
  src.release();
  fileIo.closeSync(file);
  return { data: gray.buffer as ArrayBuffer, width: w, height: h };
}

// 模型文件在 HAP 的 rawfile 里，OCR 引擎需要真实路径，首次使用时拷到沙箱
async function ensureTessdata(ctx: common.UIAbilityContext): Promise<string> {
  const dir: string = `${ctx.filesDir}/tessdata`;
  const names: string[] = ['chi_sim.traineddata', 'eng.traineddata'];
  let ready: boolean = true;
  for (let i: number = 0; i < names.length; i++) {
    try {
      if (!fileIo.accessSync(`${dir}/${names[i]}`)) { ready = false; }
    } catch (e) {
      ready = false;
    }
  }
  if (!ready) {
    try {
      fileIo.mkdirSync(dir, true);
    } catch (e) {
      // 目录已存在时忽略
    }
    for (let i: number = 0; i < names.length; i++) {
      const bytes: Uint8Array = await ctx.resourceManager.getRawFileContent(`tessdata/${names[i]}`);
      const f: fileIo.File = fileIo.openSync(`${dir}/${names[i]}`,
        fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.TRUNC);
      fileIo.writeSync(f.fd, bytes.buffer as ArrayBuffer);
      fileIo.closeSync(f);
    }
  }
  return dir;
}

export async function recognizeImageText(ctx: common.UIAbilityContext, uri: string): Promise<string> {
  const gray: GrayImage = await decodeToGray(uri);
  const dir: string = await ensureTessdata(ctx);
  // psm 6 = 整块文本，账单截图/卡面都适用；中英文模型一起识别
  const text: string = await ocr.recognize(gray.data, gray.width, gray.height, dir, 'chi_sim+eng', 6);
  return text;
}
