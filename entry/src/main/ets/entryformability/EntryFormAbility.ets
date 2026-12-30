import { formBindingData, FormExtensionAbility, formInfo, formProvider } from '@kit.FormKit';
import { Want } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { Card, FormCardData, buildFormCardData } from '../common/CardCalc';

export default class EntryFormAbility extends FormExtensionAbility {
  onAddForm(want: Want): formBindingData.FormBindingData {
    let dimension: number = 2;
    if (want.parameters !== undefined) {
      const d: Object = want.parameters[formInfo.FormParam.DIMENSION_KEY] as Object;
      if (typeof d === 'number') {
        dimension = d as number;
      }
    }
    const formId: string = want.parameters !== undefined
      ? want.parameters[formInfo.FormParam.IDENTITY_KEY] as string : '';
    // 先返回占位数据，随后异步读 preferences 并推送真实数据
    this.registerForm(formId, dimension);
    this.refreshForm(formId, dimension);
    const placeholder: FormCardData = buildFormCardData([]);
    return formBindingData.createFormBindingData(this.toRecord(placeholder, dimension));
  }

  onUpdateForm(formId: string): void {
    this.refreshForm(formId, 0);
  }

  onRemoveForm(formId: string): void {
    this.unregisterForm(formId);
  }

  private async registerForm(formId: string, dimension: number): Promise<void> {
    if (formId.length === 0) { return; }
    try {
      const pref: preferences.Preferences =
        await preferences.getPreferences(this.context, { name: 'credit_grace' });
      const raw: preferences.ValueType = await pref.get('form_ids', '{}');
      const map: Record<string, number> = JSON.parse(raw as string) as Record<string, number>;
      map[formId] = dimension;
      await pref.put('form_ids', JSON.stringify(map));
      await pref.flush();
    } catch (e) {
    }
  }

  private async unregisterForm(formId: string): Promise<void> {
    try {
      const pref: preferences.Preferences =
        await preferences.getPreferences(this.context, { name: 'credit_grace' });
      const raw: preferences.ValueType = await pref.get('form_ids', '{}');
      const old: Record<string, number> = JSON.parse(raw as string) as Record<string, number>;
      const map: Record<string, number> = {};
      const keys: string[] = Object.keys(old);
      for (let i: number = 0; i < keys.length; i++) {
        if (keys[i] !== formId) { map[keys[i]] = old[keys[i]]; }
      }
      await pref.put('form_ids', JSON.stringify(map));
      await pref.flush();
    } catch (e) {
    }
  }

  onFormEvent(formId: string, message: string): void {
  }

  private toRecord(data: FormCardData, dimension: number): Record<string, Object> {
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
      'dimension': dimension
    };
    return record;
  }

  private async refreshForm(formId: string, dimension: number): Promise<void> {
    if (formId.length === 0) {
      return;
    }
    try {
      const pref: preferences.Preferences =
        await preferences.getPreferences(this.context, { name: 'credit_grace' });
      const raw: preferences.ValueType = await pref.get('cards', '[]');
      const cards: Card[] = JSON.parse(raw as string) as Card[];
      const data: FormCardData = buildFormCardData(cards);
      const binding: formBindingData.FormBindingData =
        formBindingData.createFormBindingData(this.toRecord(data, dimension));
      await formProvider.updateForm(formId, binding);
    } catch (e) {
      // 读取失败时保留占位数据，下次定时刷新再试
    }
  }
}
