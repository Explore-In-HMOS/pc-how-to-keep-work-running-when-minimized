import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { Logger } from '../common/Logger';

export const BACKGROUND_KEY: string = 'inBackground';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    AppStorage.setOrCreate<boolean>(BACKGROUND_KEY, false);
    Logger.info('EntryAbility', `onCreate launchReason=${launchParam.launchReason}`);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (error: BusinessError) => {
      if (error.code) {
        Logger.error('EntryAbility', `loadContent failed: ${error.code} ${error.message}`);
        return;
      }
      Logger.info('EntryAbility', 'loadContent succeeded');
    });
  }

  onForeground(): void {
    AppStorage.setOrCreate<boolean>(BACKGROUND_KEY, false);
    Logger.info('EntryAbility', 'onForeground');
  }

  onBackground(): void {
    AppStorage.setOrCreate<boolean>(BACKGROUND_KEY, true);
    Logger.info('EntryAbility', 'onBackground');
  }
}
