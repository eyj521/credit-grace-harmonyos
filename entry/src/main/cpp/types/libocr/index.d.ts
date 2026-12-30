export const recognize: (grayPixels: ArrayBuffer, width: number, height: number,
  tessdataPath: string, lang?: string, psm?: number) => Promise<string>;
export const recognizeSync: (grayPixels: ArrayBuffer, width: number, height: number,
  tessdataPath: string, lang?: string, psm?: number) => string;
