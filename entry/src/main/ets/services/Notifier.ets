import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { notificationManager } from '@kit.NotificationKit';
import { Logger } from '../common/Logger';

const PROGRESS_ID: number = 1;
const DONE_ID: number = 2;

export class Notifier {
  private enabled: boolean = false;

  async enable(context: common.UIAbilityContext): Promise<boolean> {
    try {
      this.enabled = await notificationManager.isNotificationEnabled();
      if (!this.enabled) {
        await notificationManager.requestEnableNotification(context);
        this.enabled = await notificationManager.isNotificationEnabled();
      }
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      Logger.warn('Notifier', `notifications not allowed: ${err.code} ${err.message}`);
      this.enabled = false;
    }
    if (this.enabled) {
      notificationManager.cancelAll().catch((error: BusinessError) => {
        Logger.warn('Notifier', `cancelAll failed: ${error.code}`);
      });
    }
    return this.enabled;
  }

  progress(done: number, total: number): void {
    this.publish(PROGRESS_ID, 'Exporting records', `${done} of ${total} steps written`);
  }

  finished(text: string): void {
    this.cancelProgress();
    this.publish(DONE_ID, 'Export finished', text);
  }

  cancelProgress(): void {
    if (!this.enabled) {
      return;
    }
    notificationManager.cancel(PROGRESS_ID).catch((error: BusinessError) => {
      Logger.warn('Notifier', `cancel failed: ${error.code}`);
    });
  }

  private publish(id: number, title: string, text: string): void {
    if (!this.enabled) {
      return;
    }
    const request: notificationManager.NotificationRequest = {
      id: id,
      content: {
        notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: { title: title, text: text }
      }
    };
    notificationManager.publish(request).catch((error: BusinessError) => {
      Logger.warn('Notifier', `publish failed: ${error.code} ${error.message}`);
    });
  }
}
