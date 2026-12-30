import { bankColor, bankShort, bankLogoKey } from './BankIcon';

@Component
export struct BankLogo {
  @Prop bankName: string = '';
  @Prop logoSize: number = 40;
  build() {
    Stack() {
      Circle({ width: this.logoSize, height: this.logoSize }).fill('#FFFFFF')
        .stroke('#66FFFFFF').strokeWidth(1)
      if (bankLogoKey(this.bankName) === 'icbc') { Image($r('app.media.bank_icbc')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'ccb') { Image($r('app.media.bank_ccb')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'abc') { Image($r('app.media.bank_abc')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'boc') { Image($r('app.media.bank_boc')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'bocom') { Image($r('app.media.bank_bocom')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'cmb') { Image($r('app.media.bank_cmb')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'cmbc') { Image($r('app.media.bank_cmbc')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'cib') { Image($r('app.media.bank_cib')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'spdb') { Image($r('app.media.bank_spdb')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'citic') { Image($r('app.media.bank_citic')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'ceb') { Image($r('app.media.bank_ceb')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'pab') { Image($r('app.media.bank_pab')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'hxb') { Image($r('app.media.bank_hxb')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'cgb') { Image($r('app.media.bank_cgb')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'psbc') { Image($r('app.media.bank_psbc')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'jining') { Image($r('app.media.bank_jining')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'qd') { Image($r('app.media.bank_qd')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'qilu') { Image($r('app.media.bank_qilu')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'rz') { Image($r('app.media.bank_rz')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'sdrc') { Image($r('app.media.bank_sdrc')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'czb') { Image($r('app.media.bank_czb')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'bhb') { Image($r('app.media.bank_bhb')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'hf') { Image($r('app.media.bank_hf')).width(this.logoSize * 0.78).height(this.logoSize * 0.78).objectFit(ImageFit.Contain) }
      else {
        Circle({ width: this.logoSize, height: this.logoSize }).fill(bankColor(this.bankName))
        Text(bankShort(this.bankName)).fontSize(this.logoSize * 0.45).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
      }
    }.width(this.logoSize).height(this.logoSize).borderRadius(this.logoSize / 2).clip(true)
  }
}
