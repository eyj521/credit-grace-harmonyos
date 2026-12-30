// 银行图标：品牌色圆徽 + 简称字（不使用银行商标图，避免侵权）
export function bankColor(name: string): string {
  if (name.indexOf('工商') >= 0) { return '#C7000B'; }
  if (name.indexOf('建设') >= 0) { return '#003B8E'; }
  if (name.indexOf('农业') >= 0) { return '#009174'; }
  if (name.indexOf('中国银行') >= 0) { return '#A71E32'; }
  if (name.indexOf('交通') >= 0) { return '#003087'; }
  if (name.indexOf('招商') >= 0) { return '#E60012'; }
  if (name.indexOf('民生') >= 0) { return '#007A87'; }
  if (name.indexOf('兴业') >= 0) { return '#003DA5'; }
  if (name.indexOf('浦发') >= 0 || name.indexOf('浦东') >= 0) { return '#003087'; }
  if (name.indexOf('中信') >= 0) { return '#C8102E'; }
  if (name.indexOf('光大') >= 0) { return '#6C1D8F'; }
  if (name.indexOf('平安') >= 0) { return '#F26522'; }
  if (name.indexOf('华夏') >= 0) { return '#C8102E'; }
  if (name.indexOf('广发') >= 0) { return '#E60012'; }
  if (name.indexOf('邮政') >= 0 || name.indexOf('邮储') >= 0) { return '#007A3D'; }
  if (name.indexOf('济宁') >= 0) { return '#005BAC'; }
  if (name.indexOf('青岛') >= 0) { return '#005EB8'; }
  if (name.indexOf('齐鲁') >= 0) { return '#C8102E'; }
  if (name.indexOf('农商') >= 0 || name.indexOf('农村') >= 0) { return '#009174'; }
  return '#2A4A7F';
}
export function bankShort(name: string): string {
  const keys: string[] = ['工商','建设','农业','交通','招商','民生','兴业','浦发','中信','光大','平安','华夏','广发','邮储','济宁','青岛','齐鲁','农商'];
  for (let i: number = 0; i < keys.length; i++) {
    if (name.indexOf(keys[i]) >= 0) { return keys[i].substring(0, 1); }
  }
  if (name.indexOf('中国银行') >= 0) { return '中'; }
  if (name.indexOf('邮政') >= 0) { return '邮'; }
  return name.length > 0 ? name.substring(0, 1) : '卡';
}
export function bankLogoKey(name: string): string {
  if (name.indexOf('工商') >= 0) { return 'icbc'; }
  if (name.indexOf('建设') >= 0) { return 'ccb'; }
  if (name.indexOf('农业') >= 0) { return 'abc'; }
  if (name.indexOf('中国银行') >= 0) { return 'boc'; }
  if (name.indexOf('交通') >= 0) { return 'bocom'; }
  if (name.indexOf('招商') >= 0) { return 'cmb'; }
  if (name.indexOf('民生') >= 0) { return 'cmbc'; }
  if (name.indexOf('兴业') >= 0) { return 'cib'; }
  if (name.indexOf('浦发') >= 0 || name.indexOf('浦东') >= 0) { return 'spdb'; }
  if (name.indexOf('中信') >= 0) { return 'citic'; }
  if (name.indexOf('光大') >= 0) { return 'ceb'; }
  if (name.indexOf('平安') >= 0) { return 'pab'; }
  if (name.indexOf('华夏') >= 0) { return 'hxb'; }
  if (name.indexOf('广发') >= 0) { return 'cgb'; }
  if (name.indexOf('邮政') >= 0 || name.indexOf('邮储') >= 0) { return 'psbc'; }
  if (name.indexOf('济宁') >= 0) { return 'jining'; }
  if (name.indexOf('青岛') >= 0) { return 'qd'; }
  if (name.indexOf('齐鲁') >= 0) { return 'qilu'; }
  if (name.indexOf('日照') >= 0) { return 'rz'; }
  if (name.indexOf('山东') >= 0 && (name.indexOf('农村') >= 0 || name.indexOf('农商') >= 0)) { return 'sdrc'; }
  if (name.indexOf('浙商') >= 0) { return 'czb'; }
  if (name.indexOf('渤海') >= 0) { return 'bhb'; }
  if (name.indexOf('恒丰') >= 0) { return 'hf'; }
  return '';
}
