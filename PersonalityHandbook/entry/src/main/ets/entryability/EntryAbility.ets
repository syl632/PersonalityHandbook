import { Configuration, UIAbility } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { notifyAppearanceChanged } from '../theme/Appearance';

export default class EntryAbility extends UIAbility {
  onWindowStageCreate(stage: window.WindowStage): void {
    stage.loadContent('pages/Index');
  }

  onConfigurationUpdate(_configuration: Configuration): void {
    notifyAppearanceChanged();
  }
}
