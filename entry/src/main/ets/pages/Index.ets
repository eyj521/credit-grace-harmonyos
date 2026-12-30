import { BankLogo } from '../common/BankLogo';
import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { formBindingData, formProvider } from '@kit.FormKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { camera, cameraPicker } from '@kit.CameraKit';
import { Card, Computed, FormCardData, buildFormCardData, computeCard } from '../common/CardCalc';
import { ParsedBill, parseBillText } from '../common/BillParse';
import { recognizeImageText } from '../common/OcrBridge';

@Entry
@Component
struct Index {
  @State cards: Card[] = [];
  @State showForm: boolean = false;
  @State editId: number = 0;
  @State fName: string = '';
  @State fBill: string = '';
  @State fDueType: number = 0;
  @State fDueValue: string = '';
  @State fGrace: string = '0';
  @State fAmount: string = '';
  @State fMinAmount: string = '';
  @State fAmountDue: string = '';
  @State fBillDate: string = '';
  @State msg: string = '';
  @State showImport: boolean = false;
  @State importMsg: string = '';
  @State bills: ParsedBill[] = [];
  @State pasteText: string = '';
  @State imgUri: string = '';
  @State ocrBusy: boolean = false;
  @State ocrText: string = '';
  @State showOcrText: boolean = false;

  async aboutToAppear(): Promise<void> {
    try {
      const ctx: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const pref: preferences.Preferences = await preferences.getPreferences(ctx, { name: 'credit_grace' });
      const raw: preferences.ValueType = await pref.get('cards', '[]');
      this.cards = JSON.parse(raw as string) as Card[];
    } catch (e) {
      this.cards = [];
    }
  }

  async saveCards(): Promise<void> {
    try {
      const ctx: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const pref: preferences.Preferences = await preferences.getPreferences(ctx, { name: 'credit_grace' });
      await pref.put('cards', JSON.stringify(this.cards));
      await pref.flush();
      this.refreshForms();
    } catch (e) {
      this.msg = '保存失败';
    }
  }

  async refreshForms(): Promise<void> {
    try {
      const ctx: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const pref: preferences.Preferences = await preferences.getPreferences(ctx, { name: 'credit_grace' });
      const raw: preferences.ValueType = await pref.get('form_ids', '{}');
      const map: Record<string, number> = JSON.parse(raw as string) as Record<string, number>;
      const data: FormCardData = buildFormCardData(this.cards);
      const ids: string[] = Object.keys(map);
      for (let i: number = 0; i < ids.length; i++) {
        const record: Record<string, Object> = {
          'hasCard': data.hasCard,
          'bestName': data.bestName,
          'bestDays': data.bestDays,
          'dueText': data.dueText,
          'dueWarn': data.dueWarn,
          'subText': data.subText,
          'repayName': data.repayName,
          'repayAmount': data.repayAmount,
          'repayDate': data.repayDate,
          'repayDays': data.repayDays,
          'dimension': map[ids[i]]
        };
        await formProvider.updateForm(ids[i],
          formBindingData.createFormBindingData(record));
      }
    } catch (e) {
      // 桌面卡片刷新失败不影响应用内使用，定时刷新会兜底
    }
  }

  computedList(): Computed[] {
    const today: Date = new Date();
    const list: Computed[] = [];
    for (let i: number = 0; i < this.cards.length; i++) {
      list.push(computeCard(this.cards[i], today));
    }
    list.sort((a: Computed, b: Computed) => b.graceDays - a.graceDays);
    return list;
  }

  openAdd(): void {
    this.editId = 0;
    this.fName = '';
    this.fBill = '';
    this.fDueType = 0;
    this.fDueValue = '';
    this.fGrace = '0';
    this.fAmount = '';
    this.fMinAmount = '';
    this.fAmountDue = '';
    this.fBillDate = '';
    this.msg = '';
    this.showForm = true;
  }

  openEdit(card: Card): void {
    this.editId = card.id;
    this.fName = card.name;
    this.fBill = card.billDay.toString();
    this.fDueType = card.dueType;
    this.fDueValue = card.dueValue.toString();
    this.fGrace = card.grace.toString();
    this.fAmount = card.amount !== undefined ? card.amount : '';
    this.fMinAmount = card.minAmount !== undefined ? card.minAmount : '';
    this.fAmountDue = card.amountDue !== undefined ? card.amountDue : '';
    this.fBillDate = card.billDate !== undefined ? card.billDate : '';
    this.msg = '';
    this.showForm = true;
  }

  submitForm(): void {
    const bill: number = parseInt(this.fBill);
    const dueV: number = parseInt(this.fDueValue);
    const grace: number = this.fGrace.length === 0 ? 0 : parseInt(this.fGrace);
    if (this.fName.trim().length === 0) { this.msg = '请填银行/卡名'; return; }
    if (isNaN(bill) || bill < 1 || bill > 31) { this.msg = '账单日填1-31'; return; }
    if (this.fDueType === 0 && (isNaN(dueV) || dueV < 1 || dueV > 31)) { this.msg = '还款日填1-31'; return; }
    if (this.fDueType === 1 && (isNaN(dueV) || dueV < 1 || dueV > 60)) { this.msg = '账单日后天数填1-60'; return; }
    if (isNaN(grace) || grace < 0 || grace > 10) { this.msg = '宽限期填0-10'; return; }
    const card: Card = {
      id: this.editId === 0 ? Date.now() : this.editId,
      name: this.fName.trim(),
      billDay: bill,
      dueType: this.fDueType,
      dueValue: dueV,
      grace: grace,
      amount: this.fAmount.trim(),
      minAmount: this.fMinAmount.trim(),
      amountDue: this.fAmountDue.trim(),
      billDate: this.fBillDate.trim()
    };
    const next: Card[] = [];
    let replaced: boolean = false;
    for (let i: number = 0; i < this.cards.length; i++) {
      if (this.cards[i].id === card.id) {
        next.push(card);
        replaced = true;
      } else {
        next.push(this.cards[i]);
      }
    }
    if (!replaced) { next.push(card); }
    this.cards = next;
    this.showForm = false;
    this.saveCards();
  }

  deleteCard(id: number): void {
    const next: Card[] = [];
    for (let i: number = 0; i < this.cards.length; i++) {
      if (this.cards[i].id !== id) { next.push(this.cards[i]); }
    }
    this.cards = next;
    this.saveCards();
  }

  // ---------- 图片识别 / 粘贴账单文本识别 ----------

  addBillResult(bill: ParsedBill): boolean {
    if (bill.bank.length === 0 && bill.billDay === 0 && bill.dueDay === 0 &&
        bill.amount.length === 0) {
      return false;
    }
    const key: string = bill.bank + '|' + bill.tail + '|' + bill.billDay.toString() +
      '|' + bill.dueDay.toString() + '|' + bill.amount;
    for (let i: number = 0; i < this.bills.length; i++) {
      const b: ParsedBill = this.bills[i];
      const k: string = b.bank + '|' + b.tail + '|' + b.billDay.toString() +
        '|' + b.dueDay.toString() + '|' + b.amount;
      if (k === key) { return false; }
    }
    const next: ParsedBill[] = this.bills.slice();
    next.push(bill);
    this.bills = next;
    return true;
  }

  async pickFromAlbum(): Promise<void> {
    if (this.ocrBusy) { return; }
    try {
      const picker: photoAccessHelper.PhotoViewPicker = new photoAccessHelper.PhotoViewPicker();
      const options: photoAccessHelper.PhotoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
      options.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      options.maxSelectNumber = 1;
      const result: photoAccessHelper.PhotoSelectResult = await picker.select(options);
      if (result.photoUris.length > 0) {
        this.recognizeImage(result.photoUris[0]);
      }
    } catch (e) {
      this.importMsg = '选图取消或失败，请重试';
    }
  }

  async takePhoto(): Promise<void> {
    if (this.ocrBusy) { return; }
    try {
      const ctx: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const profile: cameraPicker.PickerProfile = new cameraPicker.PickerProfile();
      profile.cameraPosition = camera.CameraPosition.CAMERA_POSITION_BACK;
      const result: cameraPicker.PickerResult = await cameraPicker.pick(ctx,
        [cameraPicker.PickerMediaType.PHOTO], profile);
      if (result.resultUri.length > 0) {
        this.recognizeImage(result.resultUri);
      }
    } catch (e) {
      this.importMsg = '拍照取消或失败，请重试';
    }
  }

  async recognizeImage(uri: string): Promise<void> {
    this.imgUri = uri;
    this.ocrBusy = true;
    this.ocrText = '';
    this.showOcrText = false;
    this.importMsg = '正在本机识别图片文字，请稍等…';
    try {
      const ctx: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const text: string = await recognizeImageText(ctx, uri);
      this.ocrText = text;
      const bill: ParsedBill = parseBillText('', text);
      if (this.addBillResult(bill)) {
        this.importMsg = `已识别：${bill.bank.length > 0 ? bill.bank : '未识别银行'}` +
          `${bill.tail.length > 0 ? '尾号' + bill.tail : ''}` +
          `${bill.amount.length > 0 ? '，应还 ¥' + bill.amount : ''}` +
          `${bill.dueDate.length > 0 ? '，还款日期 ' + bill.dueDate : ''}。核对后点下面「添加/更新这张卡」。`;
      } else {
        this.importMsg = '图片里没识别出账单信息。换一张能看清银行、账单日、还款日、应还金额的账单截图再试；也可以展开下面识别文字看看，或用粘贴账单文本识别。';
        this.showOcrText = true;
      }
    } catch (e) {
      const err: Error = e as Error;
      this.importMsg = '图片识别失败：' + err.message + '。可以改用下面「粘贴账单文本识别」。';
    }
    this.ocrBusy = false;
  }

  parsePaste(): void {
    if (this.pasteText.trim().length === 0) { this.importMsg = '先粘贴账单内容'; return; }
    const bill: ParsedBill = parseBillText('', this.pasteText);
    if (this.addBillResult(bill)) {
      this.importMsg = '已解析粘贴内容，核对应还金额和还款日期后点「添加/更新这张卡」';
    } else {
      this.importMsg = '粘贴内容里没识别出账单信息，确认粘贴的是信用卡账单全文';
    }
  }

  billCardName(bill: ParsedBill): string {
    if (bill.bank.length === 0) { return ''; }
    return bill.tail.length > 0 ? bill.bank + '尾号' + bill.tail : bill.bank;
  }

  addFromBill(bill: ParsedBill): void {
    const name: string = this.billCardName(bill);
    let existing: Card | null = null;
    for (let i: number = 0; i < this.cards.length; i++) {
      if (name.length > 0 && this.cards[i].name === name) {
        existing = this.cards[i];
        break;
      }
    }
    if (existing !== null) {
      // 同一张卡：更新本期应还金额和还款日期，其余沿用已保存设置
      this.editId = existing.id;
      this.fName = existing.name;
      this.fBill = bill.billDay > 0 ? bill.billDay.toString() : existing.billDay.toString();
      this.fDueType = existing.dueType;
      this.fDueValue = existing.dueType === 0 && bill.dueDay > 0
        ? bill.dueDay.toString() : existing.dueValue.toString();
      this.fGrace = existing.grace.toString();
    } else {
      this.editId = 0;
      this.fName = name;
      this.fBill = bill.billDay > 0 ? bill.billDay.toString() : '';
      this.fDueType = 0;
      this.fDueValue = bill.dueDay > 0 ? bill.dueDay.toString() : '';
      this.fGrace = '0';
    }
    this.fAmount = bill.amount;
    this.fMinAmount = bill.minAmount;
    this.fAmountDue = bill.dueDate;
    this.fBillDate = bill.billDate;
    this.msg = '已按识别结果预填，请核对账单日、还款日、应还金额和还款日期再保存';
    this.showImport = false;
    this.showForm = true;
  }


  build() {
    Stack() {
      Column().width('100%').height('100%')
        .linearGradient({ angle: 160, colors: [['#0B2A5B', 0.0], ['#123E7A', 0.45], ['#050B1A', 1.0]] })
      Circle({ width: 320, height: 320 }).fill('#2E6BFF').opacity(0.35).blur(90)
        .position({ x: -90, y: -70 })
      Circle({ width: 280, height: 280 }).fill('#7A3CFF').opacity(0.28).blur(90)
        .position({ x: 220, y: 420 })
      Circle({ width: 240, height: 240 }).fill('#00C2FF').opacity(0.22).blur(90)
        .position({ x: -60, y: 760 })
    Scroll() {
      Column() {
        Text('信用卡免息期').fontSize(28).fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary')).margin({ top: 28, bottom: 4 })
        Text('今天刷哪张卡，免息最长').fontSize(14)
          .fontColor($r('app.color.text_secondary')).margin({ bottom: 20 })

        if (this.showForm) {
          Column() {
            Text(this.editId === 0 ? '添加信用卡' : '编辑信用卡').fontSize(18).fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            TextInput({ placeholder: '银行/卡名，如 招商银行', text: this.fName })
              .fontColor($r('app.color.text_primary'))
              .placeholderColor($r('app.color.placeholder'))
              .backgroundColor($r('app.color.input_bg'))
              .borderRadius(16).height(52).padding({ left: 14, right: 14 })
              .onChange((v: string) => { this.fName = v; }).margin({ top: 16 })
            TextInput({ placeholder: '账单日（每月几号，1-31）', text: this.fBill })
              .type(InputType.Number)
              .fontColor($r('app.color.text_primary'))
              .placeholderColor($r('app.color.placeholder'))
              .backgroundColor($r('app.color.input_bg'))
              .borderRadius(16).height(52).padding({ left: 14, right: 14 })
              .onChange((v: string) => { this.fBill = v; }).margin({ top: 12 })
            Row() {
              Radio({ value: 'fixed', group: 'dueType' }).checked(this.fDueType === 0)
                .onChange((checked: boolean) => { if (checked) { this.fDueType = 0; } })
              Text('还款日每月固定几号').fontSize(14).fontColor($r('app.color.text_primary'))
              Radio({ value: 'after', group: 'dueType' }).checked(this.fDueType === 1)
                .onChange((checked: boolean) => { if (checked) { this.fDueType = 1; } })
                .margin({ left: 16 })
              Text('账单日后N天').fontSize(14).fontColor($r('app.color.text_primary'))
            }.margin({ top: 14 })
            TextInput({ placeholder: this.fDueType === 0 ? '还款日（每月几号，1-31）' : '账单日后几天还款', text: this.fDueValue })
              .type(InputType.Number)
              .fontColor($r('app.color.text_primary'))
              .placeholderColor($r('app.color.placeholder'))
              .backgroundColor($r('app.color.input_bg'))
              .borderRadius(16).height(52).padding({ left: 14, right: 14 })
              .onChange((v: string) => { this.fDueValue = v; }).margin({ top: 12 })
            TextInput({ placeholder: '本期应还金额（元，可空）', text: this.fAmount })
              .type(InputType.Number)
              .fontColor($r('app.color.text_primary'))
              .placeholderColor($r('app.color.placeholder'))
              .backgroundColor($r('app.color.input_bg'))
              .borderRadius(16).height(52).padding({ left: 14, right: 14 })
              .onChange((v: string) => { this.fAmount = v; }).margin({ top: 12 })
            TextInput({ placeholder: '本期还款日期，如 2026年1月10日（可空）', text: this.fAmountDue })
              .fontColor($r('app.color.text_primary'))
              .placeholderColor($r('app.color.placeholder'))
              .backgroundColor($r('app.color.input_bg'))
              .borderRadius(16).height(52).padding({ left: 14, right: 14 })
              .onChange((v: string) => { this.fAmountDue = v; }).margin({ top: 12 })
            TextInput({ placeholder: '宽限期天数（没有填0）', text: this.fGrace })
              .type(InputType.Number)
              .fontColor($r('app.color.text_primary'))
              .placeholderColor($r('app.color.placeholder'))
              .backgroundColor($r('app.color.input_bg'))
              .borderRadius(16).height(52).padding({ left: 14, right: 14 })
              .onChange((v: string) => { this.fGrace = v; }).margin({ top: 12 })
            if (this.msg.length > 0) {
              Text(this.msg).fontSize(14).fontColor($r('app.color.warn')).margin({ top: 10 })
            }
            Row() {
              Button('保存').onClick(() => { this.submitForm(); }).layoutWeight(1).height(48)
                .backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent'))
                .borderRadius(24).fontSize(16)
              Button('取消').onClick(() => { this.showForm = false; }).layoutWeight(1).height(48)
                .margin({ left: 12 })
                .backgroundColor($r('app.color.btn_secondary_bg'))
                .fontColor($r('app.color.btn_secondary_text'))
                .borderRadius(24).fontSize(16)
            }.margin({ top: 20 })
          }
          .padding(20).backgroundColor($r('app.color.card_bg')).linearGradient({ angle: 145, colors: [['#59FFFFFF', 0.0], ['#1AFFFFFF', 0.45], ['#0D7AB8FF', 1.0]] }).borderRadius(24).width('100%')
            .backgroundBlurStyle(BlurStyle.Thick)
            .border({ width: 1, color: '#59FFFFFF' })
            .shadow({ radius: 24, color: '#1F0A2A5E', offsetY: 8 })
          .alignItems(HorizontalAlign.Start)
        } else {
          Button('+ 添加信用卡').onClick(() => { this.openAdd(); }).width('100%').height(48)
            .backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent'))
            .borderRadius(24).fontSize(16)

          Button(this.showImport ? '收起图片识别' : '📷 图片识别账单')
            .onClick(() => { this.showImport = !this.showImport; }).width('100%').height(48)
            .margin({ top: 12 })
            .backgroundColor($r('app.color.btn_secondary_bg'))
            .fontColor($r('app.color.btn_secondary_text'))
            .borderRadius(24).fontSize(16)
          if (this.showImport) {
            Column() {
              Text('图片识别账单').fontSize(18).fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
              Text('拍一张账单，或从相册选账单截图/卡面照片，软件在本机自动识别银行、账单日、账单金额、还款日和卡尾号，预填后你核对再保存。图片只在本机处理，不上传，不保存完整卡号。')
                .fontSize(13).fontColor($r('app.color.text_secondary')).margin({ top: 8 })
              Row() {
                Button(this.ocrBusy ? '识别中…' : '拍照识别')
                  .onClick(() => { this.takePhoto(); })
                  .layoutWeight(1).height(48)
                  .backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent'))
                  .borderRadius(24).fontSize(16)
                Button(this.ocrBusy ? '识别中…' : '从相册选图')
                  .onClick(() => { this.pickFromAlbum(); })
                  .layoutWeight(1).height(48).margin({ left: 12 })
                  .backgroundColor($r('app.color.btn_secondary_bg'))
                  .fontColor($r('app.color.btn_secondary_text'))
                  .borderRadius(24).fontSize(16)
              }.margin({ top: 14 }).width('100%')
              if (this.imgUri.length > 0) {
                Image(this.imgUri).width('100%').height(220)
                  .objectFit(ImageFit.Contain).borderRadius(12).margin({ top: 14 })
                  .backgroundColor($r('app.color.input_bg'))
              }
              if (this.importMsg.length > 0) {
                Text(this.importMsg).fontSize(14).fontColor($r('app.color.text_primary')).margin({ top: 12 })
              }
              if (this.ocrText.length > 0) {
                Button(this.showOcrText ? '收起识别文字' : '查看识别文字')
                  .onClick(() => { this.showOcrText = !this.showOcrText; })
                  .height(36).margin({ top: 10 }).padding({ left: 16, right: 16 })
                  .backgroundColor($r('app.color.btn_secondary_bg'))
                  .fontColor($r('app.color.btn_secondary_text'))
                  .borderRadius(18).fontSize(13)
                if (this.showOcrText) {
                  Text(this.ocrText).fontSize(12).fontColor($r('app.color.text_secondary'))
                    .margin({ top: 8 }).width('100%')
                }
              }
              ForEach(this.bills, (bill: ParsedBill, idx: number) => {
                Column() {
                  Text(`${bill.bank.length > 0 ? bill.bank : '未识别银行'}${bill.tail.length > 0 ? ' 尾号' + bill.tail : ''}`)
                    .fontSize(16).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
                  Text(`应还金额 ${bill.amount.length > 0 ? '¥' + bill.amount : '未识别'}${bill.minAmount.length > 0 ? '　最低还款 ¥' + bill.minAmount : ''}`)
                    .fontSize(17).fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.warn')).margin({ top: 8 })
                  Text(`还款日期 ${bill.dueDate.length > 0 ? bill.dueDate : (bill.dueDay > 0 ? '每月' + bill.dueDay.toString() + '号' : '未识别')}　账单日 ${bill.billDate.length > 0 ? bill.billDate : (bill.billDay > 0 ? '每月' + bill.billDay.toString() + '号' : '未识别')}`)
                    .fontSize(14).fontColor($r('app.color.text_primary')).margin({ top: 6 })
                  Button('添加/更新这张卡')
                    .onClick(() => { this.addFromBill(bill); })
                    .height(38).margin({ top: 10 }).padding({ left: 20, right: 20 })
                    .backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent'))
                    .borderRadius(19).fontSize(14)
                }
                .padding(16).backgroundColor($r('app.color.input_bg')).borderRadius(12).width('100%')
                .margin({ top: 12 }).alignItems(HorizontalAlign.Start)
              }, (bill: ParsedBill, idx: number) => idx.toString() + bill.bank + bill.tail + bill.amount)
              Text('图片识别不了时，也可以把账单文字粘贴到下面识别：')
                .fontSize(13).fontColor($r('app.color.text_secondary')).margin({ top: 18 })
              TextArea({ placeholder: '粘贴账单文字', text: this.pasteText })
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.placeholder'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(10).height(110).padding(14)
                .onChange((v: string) => { this.pasteText = v; }).margin({ top: 10 })
              Button('粘贴账单文本识别')
                .onClick(() => { this.parsePaste(); })
                .width('100%').height(44).margin({ top: 12 })
                .backgroundColor($r('app.color.btn_secondary_bg'))
                .fontColor($r('app.color.btn_secondary_text'))
                .borderRadius(22).fontSize(15)
            }
            .padding(20).backgroundColor($r('app.color.card_bg')).linearGradient({ angle: 145, colors: [['#59FFFFFF', 0.0], ['#1AFFFFFF', 0.45], ['#0D7AB8FF', 1.0]] }).borderRadius(24).width('100%')
            .backgroundBlurStyle(BlurStyle.Thick)
            .border({ width: 1, color: '#59FFFFFF' })
            .shadow({ radius: 24, color: '#1F0A2A5E', offsetY: 8 })
            .margin({ top: 14 }).alignItems(HorizontalAlign.Start)
          }
          if (this.cards.length === 0) {
            Text('还没有卡。点上面按钮添加，或用图片识别账单，就能看今天刷哪张免息最长、每张卡应还多少、哪天还款。')
              .fontSize(15).fontColor($r('app.color.text_secondary')).margin({ top: 24 })
          }
          ForEach(this.computedList(), (item: Computed, index: number) => {
            Column() {
              Row() {
                BankLogo({ bankName: item.card.name, logoSize: 20 }).margin({ right: 12 })
                Text(item.card.name).fontSize(18).fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary')).layoutWeight(1)
                if (index === 0 && this.cards.length > 1) {
                  Text('今天刷这张').fontSize(13).fontColor($r('app.color.badge_text'))
                    .backgroundColor($r('app.color.badge_bg'))
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 }).borderRadius(8)
                }
              }.width('100%')
              Text(`今天刷免息 ${item.graceDays} 天`).fontSize(24).fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.accent')).margin({ top: 10 })
              if (item.card.amount !== undefined && item.card.amount.length > 0) {
                Text(`本期应还 ¥${item.card.amount}${item.card.minAmount !== undefined && item.card.minAmount.length > 0 ? '　最低还款 ¥' + item.card.minAmount : ''}`)
                  .fontSize(18).fontWeight(FontWeight.Bold)
                  .fontColor(item.daysToDue <= 3 ? $r('app.color.warn') : $r('app.color.text_primary'))
                  .margin({ top: 10 })
              }
              Text(`还款日期 ${item.card.amountDue !== undefined && item.card.amountDue.length > 0 ? item.card.amountDue : item.nextDue}　${item.daysToDue === 0 ? '⚠ 今天还款' : '还有 ' + item.daysToDue.toString() + ' 天'}`)
                .fontSize(15).fontWeight(FontWeight.Bold)
                .fontColor(item.daysToDue <= 3 ? $r('app.color.warn') : $r('app.color.text_primary'))
                .margin({ top: 6 })
              Text(`计入账单：${item.stmt}　今天刷最晚还款：${item.due}`).fontSize(14)
                .fontColor($r('app.color.text_secondary')).margin({ top: 8 })
              Text(`账单日每月${item.card.billDay}号　${item.card.dueType === 0 ? `还款日每月${item.card.dueValue}号` : `账单日后${item.card.dueValue}天还款`}${item.card.grace > 0 ? `　宽限期${item.card.grace}天` : ''}`)
                .fontSize(13).fontColor($r('app.color.text_tertiary')).margin({ top: 6 })
              Text(`最短免息 ${item.minG} 天　最长免息 ${item.maxG} 天`)
                .fontSize(13).fontColor($r('app.color.text_tertiary')).margin({ top: 2 })
              Row() {
                Button('编辑').onClick(() => { this.openEdit(item.card); })
                  .backgroundColor($r('app.color.btn_secondary_bg'))
                  .fontColor($r('app.color.btn_secondary_text')).fontSize(14)
                  .borderRadius(18).height(36).padding({ left: 20, right: 20 })
                Button('删除').onClick(() => { this.deleteCard(item.card.id); })
                  .backgroundColor($r('app.color.btn_danger_bg'))
                  .fontColor($r('app.color.warn')).fontSize(14).margin({ left: 12 })
                  .borderRadius(18).height(36).padding({ left: 20, right: 20 })
              }.margin({ top: 14 })
            }
            .padding(20).backgroundColor($r('app.color.card_bg')).linearGradient({ angle: 145, colors: [['#59FFFFFF', 0.0], ['#1AFFFFFF', 0.45], ['#0D7AB8FF', 1.0]] }).borderRadius(24).width('100%')
            .backgroundBlurStyle(BlurStyle.Thick)
            .border({ width: 1, color: '#59FFFFFF' })
            .shadow({ radius: 24, color: '#1F0A2A5E', offsetY: 8 })
            .margin({ top: 14 })
            .alignItems(HorizontalAlign.Start)
          }, (item: Computed) => item.card.id.toString())
        }

        Text('口径：账单日当天消费计入当期账单，次日计入下期；免息天数=最晚还款日-消费日。应还金额和还款日期来自最近一期账单识别，每期重新识别即可更新。具体以发卡行账单为准，取现不享免息。卡片数据和图片识别都只在本机。')
          .fontSize(12).fontColor($r('app.color.text_tertiary')).margin({ top: 24, bottom: 32 })
      }
      .padding({ left: 16, right: 16 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%').height('100%')
    }
    .width('100%').height('100%')
  }
}
