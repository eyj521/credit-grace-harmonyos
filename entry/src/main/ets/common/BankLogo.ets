import { bankColor, bankShort, bankLogoKey } from './BankIcon';

@Component
export struct BankLogo {
  @Prop bankName: string = '';
  @Prop size: number = 40;
  build() {
    Stack() {
      Circle({ width: this.size, height: this.size }).fill('#FFFFFF')
        .stroke('#66FFFFFF').strokeWidth(1)
      if (bankLogoKey(this.bankName) === 'icbc') { Image($r('app.media.bank_icbc')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'ccb') { Image($r('app.media.bank_ccb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'abc') { Image($r('app.media.bank_abc')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'boc') { Image($r('app.media.bank_boc')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'bocom') { Image($r('app.media.bank_bocom')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'cmb') { Image($r('app.media.bank_cmb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'cmbc') { Image($r('app.media.bank_cmbc')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'cib') { Image($r('app.media.bank_cib')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'spdb') { Image($r('app.media.bank_spdb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'citic') { Image($r('app.media.bank_citic')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'ceb') { Image($r('app.media.bank_ceb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'pab') { Image($r('app.media.bank_pab')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'hxb') { Image($r('app.media.bank_hxb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'cgb') { Image($r('app.media.bank_cgb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'psbc') { Image($r('app.media.bank_psbc')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'jining') { Image($r('app.media.bank_jining')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'qd') { Image($r('app.media.bank_qd')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'qilu') { Image($r('app.media.bank_qilu')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'rz') { Image($r('app.media.bank_rz')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'sdrc') { Image($r('app.media.bank_sdrc')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'czb') { Image($r('app.media.bank_czb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'bhb') { Image($r('app.media.bank_bhb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.bankName) === 'hf') { Image($r('app.media.bank_hf')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else {
        Circle({ width: this.size, height: this.size }).fill(bankColor(this.bankName))
        Text(bankShort(this.bankName)).fontSize(this.size * 0.45).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
      }
    }.width(this.size).height(this.size)
  }
}
