import { bankColor, bankShort, bankLogoKey } from './BankIcon';

@Component
export struct BankLogo {
  @Prop name: string = '';
  @Prop size: number = 40;
  build() {
    Stack() {
      Circle({ width: this.size, height: this.size }).fill('#FFFFFF')
        .stroke('#66FFFFFF').strokeWidth(1)
      if (bankLogoKey(this.name) === 'icbc') { Image($r('app.media.bank_icbc')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'ccb') { Image($r('app.media.bank_ccb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'abc') { Image($r('app.media.bank_abc')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'boc') { Image($r('app.media.bank_boc')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'bocom') { Image($r('app.media.bank_bocom')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'cmb') { Image($r('app.media.bank_cmb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'cmbc') { Image($r('app.media.bank_cmbc')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'cib') { Image($r('app.media.bank_cib')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'spdb') { Image($r('app.media.bank_spdb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'citic') { Image($r('app.media.bank_citic')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'ceb') { Image($r('app.media.bank_ceb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'pab') { Image($r('app.media.bank_pab')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'hxb') { Image($r('app.media.bank_hxb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'cgb') { Image($r('app.media.bank_cgb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'psbc') { Image($r('app.media.bank_psbc')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'jining') { Image($r('app.media.bank_jining')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'qd') { Image($r('app.media.bank_qd')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'qilu') { Image($r('app.media.bank_qilu')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'rz') { Image($r('app.media.bank_rz')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'sdrc') { Image($r('app.media.bank_sdrc')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'czb') { Image($r('app.media.bank_czb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'bhb') { Image($r('app.media.bank_bhb')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else if (bankLogoKey(this.name) === 'hf') { Image($r('app.media.bank_hf')).width(this.size * 0.82).height(this.size * 0.82).objectFit(ImageFit.Contain) }
      else {
        Circle({ width: this.size, height: this.size }).fill(bankColor(this.name))
        Text(bankShort(this.name)).fontSize(this.size * 0.45).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
      }
    }.width(this.size).height(this.size)
  }
}
