import { bankColor, bankShort } from '../../common/BankIcon';
let storage: LocalStorage = new LocalStorage();

@Entry(storage)
@Component
struct WidgetCard {
  @LocalStorageProp('hasCard') hasCard: boolean = false;
  @LocalStorageProp('bestName') bestName: string = '';
  @LocalStorageProp('bestDays') bestDays: number = 0;
  @LocalStorageProp('dueText') dueText: string = '';
  @LocalStorageProp('dueWarn') dueWarn: boolean = false;
  @LocalStorageProp('subText') subText: string = '点开应用添加信用卡';
  @LocalStorageProp('dimension') dimension: number = 2;
  @LocalStorageProp('repayName') repayName: string = '';
  @LocalStorageProp('repayAmount') repayAmount: string = '--';
  @LocalStorageProp('repayDate') repayDate: string = '';
  @LocalStorageProp('repayDays') repayDays: number = -1;

  build() {
    Column() {
      Row() {
        Text('信用卡免息期')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.form_sub'))
        Blank()
        Text('今天刷')
          .fontSize(11)
          .fontColor($r('app.color.on_accent'))
          .backgroundColor($r('app.color.form_accent'))
          .padding({ left: 7, right: 7, top: 2, bottom: 2 })
          .borderRadius(7)
      }
      .width('100%')

      if (this.hasCard) {
        Row() {
          Stack() {
            Circle({ width: 30, height: 30 }).fill(bankColor(this.bestName))
              .stroke('#66FFFFFF').strokeWidth(1)
            Text(bankShort(this.bestName)).fontSize(14).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
          }.width(30).height(30).margin({ right: 8 })
          Text(this.bestName)
          .fontSize(this.dimension === 3 ? 19 : 16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.form_title'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 8 })
        }.margin({ top: 8 })
        Row() {
          Text(`免息 ${this.bestDays}`)
            .fontSize(this.dimension === 3 ? 28 : 23)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.form_accent'))
          Text(' 天')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.form_accent'))
            .margin({ bottom: 4 })
        }
        .alignItems(VerticalAlign.Bottom)
        .margin({ top: 2 })
        if (this.dimension === 3) {
          Text(this.subText)
            .fontSize(12)
            .fontColor($r('app.color.form_sub'))
            .maxLines(1)
            .margin({ top: 4 })
        }
        Blank()
        Divider().color($r('app.color.form_sub')).opacity(0.35).margin({ bottom: 6 })
        Row() {
          Text('待还款')
            .fontSize(11)
            .fontColor($r('app.color.form_sub'))
          Text(this.repayAmount === '--' ? ' ¥--' : ` ¥${this.repayAmount}`)
            .fontSize(this.dimension === 3 ? 18 : 16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.dueWarn ? $r('app.color.form_warn') : $r('app.color.form_title'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(VerticalAlign.Bottom)
        Text(`${this.repayName} · 还款日 ${this.repayDate}${this.repayDays === 0 ? '（今天）' : this.repayDays > 0 ? `（${this.repayDays}天后）` : ''}`)
          .fontSize(11)
          .fontColor(this.dueWarn ? $r('app.color.form_warn') : $r('app.color.form_sub'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 2, bottom: 4 })
      } else {
        Blank()
        Text('还没有添加信用卡')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.form_title'))
        Text(this.subText)
          .fontSize(12)
          .fontColor($r('app.color.form_sub'))
          .margin({ top: 6 })
        Blank()
      }
    }
    .width('100%')
    .height('100%')
    .padding(14)
    .alignItems(HorizontalAlign.Start)
    .linearGradient({ angle: 145, colors: [['#2A3D5C', 0.0], ['#101E36', 0.45], ['#050B1A', 1.0]] })
    .border({ width: 1, color: '#66FFFFFF' })
    .borderRadius(24)
    .shadow({ radius: 20, color: '#66000000', offsetY: 6 })
    .onClick(() => {
      postCardAction(this, {
        action: 'router',
        abilityName: 'EntryAbility'
      });
    })
  }
}
