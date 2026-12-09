import { common, wantAgent } from '@kit.AbilityKit';
import { backgroundTaskManager } from '@kit.BackgroundTasksKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { Logger } from '../common/Logger';
import { RunMode } from '../model/RunMode';

function describe(error: Object): string {
  const err: BusinessError = error as BusinessError;
  return `${err.code ?? ''} ${err.message}`.trim();
}

export class BackgroundGuard {
  private context: common.UIAbilityContext;
  private delayId: number = -1;
  private continuous: boolean = false;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  async acquire(mode: RunMode, onExpiring: () => void): Promise<string> {
    if (mode === RunMode.Transient) {
      try {
        const info: backgroundTaskManager.DelaySuspendInfo =
          backgroundTaskManager.requestSuspendDelay('Exporting records', onExpiring);
        this.delayId = info.requestId;
        return `suspend delay granted, id ${info.requestId}, ${Math.round(info.actualDelayTime / 1000)} s`;
      } catch (error) {
        return `suspend delay refused: ${describe(error)}`;
      }
    }
    if (mode === RunMode.Continuous) {
      try {
        const agent: object = await wantAgent.getWantAgent({
          wants: [{ bundleName: this.context.abilityInfo.bundleName, abilityName: this.context.abilityInfo.name }],
          actionType: wantAgent.OperationType.START_ABILITY,
          requestCode: 0,
          actionFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
        });
        await backgroundTaskManager.startBackgroundRunning(this.context,
          backgroundTaskManager.BackgroundMode.DATA_TRANSFER, agent);
        this.continuous = true;
        return 'continuous task started (dataTransfer)';
      } catch (error) {
        return `continuous task refused: ${describe(error)}`;
      }
    }
    return 'no background task requested';
  }

  async remaining(): Promise<number> {
    if (this.delayId < 0) {
      return -1;
    }
    try {
      return await backgroundTaskManager.getRemainingDelayTime(this.delayId);
    } catch (error) {
      Logger.warn('BackgroundGuard', `remaining time failed: ${describe(error)}`);
      return -1;
    }
  }

  async release(): Promise<void> {
    if (this.delayId >= 0) {
      try {
        backgroundTaskManager.cancelSuspendDelay(this.delayId);
        Logger.info('BackgroundGuard', `suspend delay ${this.delayId} cancelled`);
      } catch (error) {
        Logger.warn('BackgroundGuard', `cancelSuspendDelay failed: ${describe(error)}`);
      }
      this.delayId = -1;
    }
    if (this.continuous) {
      try {
        await backgroundTaskManager.stopBackgroundRunning(this.context);
        Logger.info('BackgroundGuard', 'continuous task stopped');
      } catch (error) {
        Logger.warn('BackgroundGuard', `stopBackgroundRunning failed: ${describe(error)}`);
      }
      this.continuous = false;
    }
  }
}
