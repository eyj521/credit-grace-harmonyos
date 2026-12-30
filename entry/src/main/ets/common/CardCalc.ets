export interface Card {
  id: number;
  name: string;
  billDay: number;
  dueType: number; // 0=每月固定几号 1=账单日后N天
  dueValue: number;
  grace: number;
  amount?: string; // 本期应还金额（随每期账单识别更新）
  minAmount?: string; // 本期最低还款额
  amountDue?: string; // 本期还款日期（完整日期文本）
  billDate?: string; // 本期账单日期（完整日期文本）
}

export interface Computed {
  card: Card;
  graceDays: number;
  stmt: string;
  due: string;
  daysToDue: number;
  nextDue: string; // 下个还款日完整日期
  minG: number;
  maxG: number;
}

export interface FormCardData {
  hasCard: boolean;
  bestName: string;
  bestDays: number;
  dueText: string;
  dueWarn: boolean;
  subText: string;
  repayName: string; // 最近一笔待还款卡名
  repayAmount: string; // 最近一笔待还款金额，无数据为 --
  repayDate: string; // 最近一笔还款日期
  repayDays: number; // 距还款天数
}

function daysInMonth(y: number, m: number): number {
  return new Date(y, m + 1, 0).getDate();
}

function clampDate(y: number, m: number, d: number): Date {
  const dim: number = daysInMonth(y, m);
  return new Date(y, m, d > dim ? dim : d);
}

function addDays(dt: Date, n: number): Date {
  return new Date(dt.getFullYear(), dt.getMonth(), dt.getDate() + n);
}

function diffDays(a: Date, b: Date): number {
  const ua: number = Date.UTC(a.getFullYear(), a.getMonth(), a.getDate());
  const ub: number = Date.UTC(b.getFullYear(), b.getMonth(), b.getDate());
  return Math.round((ua - ub) / 86400000);
}

function fmt(dt: Date): string {
  return `${dt.getFullYear()}年${dt.getMonth() + 1}月${dt.getDate()}日`;
}

function dueForStatement(stmt: Date, card: Card): Date {
  if (card.dueType === 1) {
    return addDays(stmt, card.dueValue);
  }
  for (let i: number = 0; i < 3; i++) {
    const cand: Date = clampDate(stmt.getFullYear(), stmt.getMonth() + i, card.dueValue);
    if (diffDays(cand, stmt) > 0) {
      return cand;
    }
  }
  return addDays(stmt, 20);
}

function statementForPurchase(purchase: Date, billDay: number): Date {
  const thisStmt: Date = clampDate(purchase.getFullYear(), purchase.getMonth(), billDay);
  if (diffDays(purchase, thisStmt) <= 0) {
    return thisStmt;
  }
  return clampDate(purchase.getFullYear(), purchase.getMonth() + 1, billDay);
}

function graceForPurchase(card: Card, purchase: Date): number {
  const stmt: Date = statementForPurchase(purchase, card.billDay);
  const due: Date = addDays(dueForStatement(stmt, card), card.grace);
  return diffDays(due, purchase);
}

export function computeCard(card: Card, today: Date): Computed {
  const stmt: Date = statementForPurchase(today, card.billDay);
  const due: Date = addDays(dueForStatement(stmt, card), card.grace);
  let daysToDue: number = 9999;
  let nextDueDate: Date = due;
  for (let i: number = -2; i <= 2; i++) {
    const s: Date = clampDate(today.getFullYear(), today.getMonth() + i, card.billDay);
    const d: Date = addDays(dueForStatement(s, card), card.grace);
    const dd: number = diffDays(d, today);
    if (dd >= 0 && dd < daysToDue) {
      daysToDue = dd;
      nextDueDate = d;
    }
  }
  let minG: number = 9999;
  let maxG: number = 0;
  for (let i: number = 0; i < 365; i++) {
    const g: number = graceForPurchase(card, addDays(new Date(2026, 0, 1), i));
    if (g < minG) { minG = g; }
    if (g > maxG) { maxG = g; }
  }
  const result: Computed = {
    card: card,
    graceDays: diffDays(due, today),
    stmt: fmt(stmt),
    due: fmt(due),
    daysToDue: daysToDue,
    nextDue: fmt(nextDueDate),
    minG: minG,
    maxG: maxG
  };
  return result;
}

export function buildFormCardData(cards: Card[]): FormCardData {
  if (cards.length === 0) {
    const empty: FormCardData = {
      hasCard: false,
      bestName: '',
      bestDays: 0,
      dueText: '',
      dueWarn: false,
      subText: '点开应用添加信用卡，卡片会显示今天刷哪张免息最长',
      repayName: '',
      repayAmount: '--',
      repayDate: '',
      repayDays: -1
    };
    return empty;
  }
  const today: Date = new Date();
  const list: Computed[] = [];
  for (let i: number = 0; i < cards.length; i++) {
    list.push(computeCard(cards[i], today));
  }
  const byGrace: Computed[] = list.slice().sort((a: Computed, b: Computed) => b.graceDays - a.graceDays);
  const byDue: Computed[] = list.slice().sort((a: Computed, b: Computed) => a.daysToDue - b.daysToDue);
  const best: Computed = byGrace[0];
  const nearest: Computed = byDue[0];
  const amt: string = nearest.card.amount !== undefined && nearest.card.amount.length > 0
    ? ` 应还¥${nearest.card.amount}` : '';
  const dueText: string = nearest.daysToDue === 0
    ? `${nearest.card.name} 今天还款${amt}`
    : `${nearest.card.name} 还有${nearest.daysToDue}天还款${amt}`;
  const data: FormCardData = {
    hasCard: true,
    bestName: best.card.name,
    bestDays: best.graceDays,
    dueText: dueText,
    dueWarn: nearest.daysToDue <= 3,
    subText: `最晚还款 ${best.due}`,
    repayName: nearest.card.name,
    repayAmount: nearest.card.amount !== undefined && nearest.card.amount.length > 0
      ? nearest.card.amount : '--',
    repayDate: nearest.card.amountDue !== undefined && nearest.card.amountDue.length > 0
      ? nearest.card.amountDue : nearest.nextDue,
    repayDays: nearest.daysToDue
  };
  return data;
}
