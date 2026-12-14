import { common, ConfigurationConstant } from '@kit.AbilityKit';

export enum Appearance {
  System = 'system',
  Light = 'light',
  Dark = 'dark'
}

export interface AppearanceOption {
  mode: Appearance;
  label: string;
}

export const APPEARANCE_OPTIONS: AppearanceOption[] = [
  { mode: Appearance.System, label: '跟随系统' },
  { mode: Appearance.Light, label: '浅色' },
  { mode: Appearance.Dark, label: '深色' }
];

export function notifyAppearanceChanged(): void {
  AppStorage.setOrCreate('appearanceRevision', (AppStorage.get<number>('appearanceRevision') ?? 0) + 1);
}

export function applyAppearance(context: common.UIAbilityContext, choice: Appearance): void {
  const mode = choice === Appearance.Dark ? ConfigurationConstant.ColorMode.COLOR_MODE_DARK :
    choice === Appearance.Light ? ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT :
      ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET;
  context.getApplicationContext().setColorMode(mode);
  notifyAppearanceChanged();
}
