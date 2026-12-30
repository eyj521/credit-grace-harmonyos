// 账单文本解析（纯函数，可单测）：图片识别出的文字、粘贴的账单文字都走这里。
// 只提取银行名、卡尾号、账单日、还款日、应还金额，不保存完整卡号。

export interface ParsedBill {
  bank: string;
  tail: string;
  billDay: number; // 每月几号，0=未识别
  dueDay: number; // 每月几号，0=未识别
  amount: string;
  minAmount: string;
  billDate: string; // 完整账单日期 yyyy年m月d日，未识别为空
  dueDate: string; // 完整还款日期 yyyy年m月d日，未识别为空
  subject: string;
}

interface BankRule {
  name: string;
  keys: string[];
}

const BANKS: BankRule[] = [
  { name: '招商银行', keys: ['招商银行', 'cmbchina', '掌上生活'] },
  { name: '工商银行', keys: ['工商银行', 'icbc'] },
  { name: '建设银行', keys: ['建设银行', 'ccb.com', '龙卡'] },
  { name: '农业银行', keys: ['农业银行', 'abchina'] },
  { name: '中国银行', keys: ['中国银行', 'boc.cn', 'bankofchina'] },
  { name: '交通银行', keys: ['交通银行', 'bankcomm', '买单吧'] },
  { name: '邮储银行', keys: ['邮储银行', '邮政储蓄', 'psbc'] },
  { name: '浦发银行', keys: ['浦发银行', 'spdb'] },
  { name: '中信银行', keys: ['中信银行', 'citicbank', '动卡空间'] },
  { name: '光大银行', keys: ['光大银行', 'cebbank'] },
  { name: '民生银行', keys: ['民生银行', 'cmbc'] },
  { name: '平安银行', keys: ['平安银行', 'pingan'] },
  { name: '兴业银行', keys: ['兴业银行', 'cib.com'] },
  { name: '广发银行', keys: ['广发银行', 'cgbchina', '发现精彩'] },
  { name: '华夏银行', keys: ['华夏银行', 'hxb.com'] },
  { name: '北京银行', keys: ['北京银行', 'bankofbeijing'] },
  { name: '宁波银行', keys: ['宁波银行', 'nbcb'] },
  { name: '江苏银行', keys: ['江苏银行', 'jsbchina'] },
  { name: '上海银行', keys: ['上海银行', 'bankofshanghai'] },
  { name: '浙商银行', keys: ['浙商银行', 'czbank'] },
  { name: '渤海银行', keys: ['渤海银行', 'cbhb'] },
  { name: '恒丰银行', keys: ['恒丰银行', 'hfbank'] },
  { name: '花呗', keys: ['花呗'] }
];

export function detectBank(text: string): string {
  const lower: string = text.toLowerCase();
  for (let i: number = 0; i < BANKS.length; i++) {
    const rule: BankRule = BANKS[i];
    for (let j: number = 0; j < rule.keys.length; j++) {
      if (lower.indexOf(rule.keys[j].toLowerCase()) >= 0) {
        return rule.name;
      }
    }
  }
  return '';
}

function dayFromDateMatch(m: RegExpExecArray | null): number {
  if (m === null) { return 0; }
  const d: number = parseInt(m[3]);
  return (d >= 1 && d <= 31) ? d : 0;
}

// OCR 文本常见毛病修正：汉字间多余空格、全角符号、金额里的逗号空格等
export function normalizeOcrText(raw: string): string {
  let t: string = raw;
  t = t.replace(/：/g, ':').replace(/￥/g, '¥').replace(/，/g, ',');
  // 去掉汉字与汉字/数字之间的空格（账 单 日 -> 账单日）
  t = t.replace(/([一-龥])\s+(?=[一-龥0-9])/g, '$1');
  t = t.replace(/([0-9])\s+(?=[一-龥])/g, '$1');
  // 金额里的空格：1, 234. 56 -> 1,234.56
  t = t.replace(/([0-9]),\s+([0-9])/g, '$1,$2');
  t = t.replace(/([0-9])\.\s+([0-9]{2})/g, '$1.$2');
  return t;
}

export function parseBillText(subject: string, body: string): ParsedBill {
  const text: string = normalizeOcrText(subject + '\n' + body);
  const bill: ParsedBill = {
    bank: detectBank(text),
    tail: '',
    billDay: 0,
    dueDay: 0,
    amount: '',
    minAmount: '',
    billDate: '',
    dueDate: '',
    subject: subject
  };

  // 账单日：账单日 2026年12月5日 / 账单日：2026-12-05 / 本期账单日为每月5日
  let m: RegExpExecArray | null =
    /(?:账单日|出账日|结账日)[^0-9]{0,6}(\d{4})[-年\/](\d{1,2})[-月\/](\d{1,2})/.exec(text);
  bill.billDay = dayFromDateMatch(m);
  if (bill.billDay === 0) {
    m = /(?:账单日|出账日)[^0-9]{0,8}(?:每月)?\s*(\d{1,2})\s*[日号]/.exec(text);
    if (m !== null) {
      const d: number = parseInt(m[1]);
      if (d >= 1 && d <= 31) { bill.billDay = d; }
    }
  }

  // 还款日：到期还款日/最后还款日/还款日 + 完整日期或每月几号
  m = /(?:到期还款日|最后还款日|还款到期日|还款日)[^0-9]{0,6}(\d{4})[-年\/](\d{1,2})[-月\/](\d{1,2})/.exec(text);
  bill.dueDay = dayFromDateMatch(m);
  if (bill.dueDay === 0) {
    m = /(?:到期还款日|最后还款日|还款日)[^0-9]{0,8}(?:每月)?\s*(\d{1,2})\s*[日号]/.exec(text);
    if (m !== null) {
      const d: number = parseInt(m[1]);
      if (d >= 1 && d <= 31) { bill.dueDay = d; }
    }
  }
  // 兜底：请于2026年12月25日前还款
  if (bill.dueDay === 0) {
    m = /请于\s*(\d{4})[-年\/](\d{1,2})[-月\/](\d{1,2})[日号]?\s*前(?:还款|还清)/.exec(text);
    bill.dueDay = dayFromDateMatch(m);
  }

  // 完整日期（用于展示本期还款日期）
  m = /(?:账单日|出账日|结账日)[^0-9]{0,6}(\d{4})[-年\/](\d{1,2})[-月\/](\d{1,2})/.exec(text);
  if (m !== null) { bill.billDate = `${m[1]}年${parseInt(m[2])}月${parseInt(m[3])}日`; }
  m = /(?:到期还款日|最后还款日|还款到期日|还款日)[^0-9]{0,6}(\d{4})[-年\/](\d{1,2})[-月\/](\d{1,2})/.exec(text);
  if (m === null) {
    m = /请于\s*(\d{4})[-年\/](\d{1,2})[-月\/](\d{1,2})[日号]?\s*前(?:还款|还清)/.exec(text);
  }
  if (m !== null) { bill.dueDate = `${m[1]}年${parseInt(m[2])}月${parseInt(m[3])}日`; }

  // 应还金额
  m = /(?:本期待还|本期应还(?:款)?(?:金额|额)?|应还(?:款)?(?:金额|额)|账单金额|应还款额|本期账单金额|还款金额)[^0-9]{0,10}(?:RMB|CNY|人民币|￥|¥)?\s*([0-9,]+\.[0-9]{2})/.exec(text);
  if (m === null) {
    m = /(?:本期应还|应还金额|账单金额)[^0-9]{0,10}(?:RMB|CNY|人民币|￥|¥)\s*([0-9,]+(?:\.[0-9]{1,2})?)/.exec(text);
  }
  if (m !== null) { bill.amount = m[1]; }
  m = /(?:最低待还|最低还款(?:额|金额)?|最低应还(?:款)?(?:额|金额)?)[^0-9]{0,10}(?:RMB|CNY|人民币|￥|¥)?\s*([0-9,]+\.[0-9]{2})/.exec(text);
  if (m !== null) { bill.minAmount = m[1]; }

  // 截图常见格式兜底：账单日12月5日 / 还款日01月10日（无年份）
  if (bill.billDay === 0) {
    m = /(?:账单日|出账日|结账日)[^0-9]{0,6}\d{1,2}月(\d{1,2})[日号]/.exec(text);
    if (m !== null) {
      const d: number = parseInt(m[1]);
      if (d >= 1 && d <= 31) { bill.billDay = d; }
    }
  }
  if (bill.dueDay === 0) {
    m = /(?:到期还款日|最后还款日|还款到期日|还款日)[^0-9]{0,6}\d{1,2}月(\d{1,2})[日号]/.exec(text);
    if (m !== null) {
      const d: number = parseInt(m[1]);
      if (d >= 1 && d <= 31) { bill.dueDay = d; }
    }
  }
  // 应还金额整数兜底：应还金额 ¥1234 / 本期应还1234元
  if (bill.amount.length === 0) {
    m = /(?:本期待还|本期应还(?:款)?(?:金额|额)?|应还(?:款)?(?:金额|额)|账单金额|还款金额)[^0-9]{0,10}(?:RMB|CNY|人民币|¥)?\s*([0-9,]+(?:\.[0-9]{1,2})?)/.exec(text);
    if (m !== null) { bill.amount = m[1]; }
  }

  // MM/DD 格式：最后还款日01/13 账单日01/24
  if (bill.dueDay === 0) {
    m = /(?:到期还款日|最后还款日|还款到期日|还款日)[^0-9]{0,6}\d{1,2}\/(\d{1,2})/.exec(text);
    if (m !== null) { const d: number = parseInt(m[1]); if (d >= 1 && d <= 31) { bill.dueDay = d; } }
  }
  if (bill.billDay === 0) {
    m = /(?:账单日|出账日|结账日)[^0-9]{0,6}\d{1,2}\/(\d{1,2})/.exec(text);
    if (m !== null) { const d: number = parseInt(m[1]); if (d >= 1 && d <= 31) { bill.billDay = d; } }
  }
  if (bill.amount.length === 0) {
    m = /(?:本期待还|本期应还|应还金额|账单金额)[\s\S]{0,30}?(?:¥|￥)\s*([0-9,]+\.[0-9]{2})/.exec(text);
    if (m !== null) { bill.amount = m[1]; }
  }
  if (bill.minAmount.length === 0) {
    m = /(?:最低待还|最低还款|最低应还)[\s\S]{0,20}?(?:¥|￥)\s*([0-9,]+\.[0-9]{2})/.exec(text);
    if (m !== null) { bill.minAmount = m[1]; }
  }

  // 卡尾号（只取尾号，不存完整卡号）
  m = /(?:尾号|后四位)\s*[:：]?\s*(\d{4})/.exec(text);
  if (m === null) { m = /\*{2,}\s*(\d{4})/.exec(text); }
  if (m === null) { m = /卡号[^0-9]{0,6}(?:\d{4}[\s\-]?){2,3}(\d{4})/.exec(text); }
  if (m !== null) { bill.tail = m[1]; }

  return bill;
}
