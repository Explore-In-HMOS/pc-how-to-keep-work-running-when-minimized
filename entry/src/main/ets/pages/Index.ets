import { common } from '@kit.AbilityKit';
import { Logger } from '../common/Logger';
import { BACKGROUND_KEY } from '../entryability/EntryAbility';
import { RUN_MODES, RunMode, StepRecord } from '../model/RunMode';
import { BackgroundGuard } from '../services/BackgroundGuard';
import { ExportJob, STEP_MS, TOTAL_STEPS } from '../services/ExportJob';
import { Notifier } from '../services/Notifier';

@Entry
@Component
struct Index {
  @StorageProp(BACKGROUND_KEY) @Watch('onVisibilityChange') inBackground: boolean = false;
  @State mode: RunMode = RunMode.Transient;
  @State running: boolean = false;
  @State step: number = 0;
  @State notifications: string = 'not requested';
  @State lines: string[] = [];
  @State summary: string = 'Choose a mode, start the export and minimize the window';
  private records: StepRecord[] = [];
  private lastStepAt: number = 0;
  private job: ExportJob | undefined = undefined;
  private guard: BackgroundGuard | undefined = undefined;
  private notifier: Notifier = new Notifier();

  context(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  addLine(line: string): void {
    this.lines = this.lines.concat([line]).slice(-16);
    Logger.info('Index', line);
  }

  onVisibilityChange(): void {
    this.addLine(this.inBackground ? 'window went to the background' : 'window is back in the foreground');
    if (this.running && this.guard !== undefined) {
      this.guard.remaining().then((ms: number) => {
        if (ms >= 0) {
          this.addLine(`suspend delay remaining: ${Math.round(ms / 1000)} s`);
        }
      });
    }
  }

  async start(): Promise<void> {
    this.notifications = (await this.notifier.enable(this.context())) ? 'allowed' : 'denied, the export still runs';
    this.guard = new BackgroundGuard(this.context());
    this.addLine(`${this.mode}: ${await this.guard.acquire(this.mode, () => this.onExpiring())}`);
    this.records = [];
    this.step = 0;
    this.lastStepAt = Date.now();
    this.running = true;
    this.job = new ExportJob(this.context().filesDir);
    try {
      this.job.start((step: number) => this.onStep(step), (bytes: number) => this.onDone(bytes));
    } catch (error) {
      this.addLine((error as Error).message);
      this.running = false;
      await this.guard.release();
    }
  }

  onStep(step: number): void {
    const now: number = Date.now();
    const record: StepRecord = new StepRecord(step, now, now - this.lastStepAt, this.inBackground);
    this.records.push(record);
    this.lastStepAt = now;
    this.step = step;
    if (record.gapMs > STEP_MS * 3) {
      this.addLine(`step ${step} came ${record.gapMs} ms after the previous one: the app was suspended`);
    }
    if (step % 10 === 0 && step < TOTAL_STEPS) {
      this.notifier.progress(step, TOTAL_STEPS);
      this.addLine(`step ${step}/${TOTAL_STEPS}${record.inBackground ? ' (in background)' : ''}`);
    }
  }

  onDone(bytes: number): void {
    const background: number = this.records.filter((record: StepRecord) => record.inBackground).length;
    const longest: number = this.records.reduce((max: number, record: StepRecord) => Math.max(max, record.gapMs), 0);
    const seconds: number = Math.round((this.lastStepAt - this.records[0].at + STEP_MS) / 100) / 10;
    this.summary = `${this.mode}: ${TOTAL_STEPS} steps in ${seconds} s, ${background} in background, ` +
      `longest gap ${longest} ms, ${Math.round(bytes / 1024)} KB written`;
    this.addLine(this.summary);
    this.notifier.finished(`${Math.round(bytes / 1024)} KB written to export.csv`);
    this.finish();
  }

  onExpiring(): void {
    this.addLine('suspend delay is about to expire, saving progress');
  }

  cancel(): void {
    this.job?.stop();
    this.notifier.cancelProgress();
    this.addLine(`cancelled at step ${this.step}`);
    this.finish();
  }

  finish(): void {
    this.running = false;
    this.guard?.release();
    this.job = undefined;
  }

  @Builder
  modeBar() {
    Row({ space: 8 }) {
      ForEach(RUN_MODES, (mode: RunMode) => {
        Button(mode, { type: ButtonType.Normal })
          .borderRadius(8)
          .enabled(!this.running)
          .fontColor(mode === this.mode ? $r('app.color.on_accent') : $r('app.color.text_primary'))
          .backgroundColor(mode === this.mode ? $r('app.color.accent') : $r('app.color.status_background'))
          .onClick(() => {
            this.mode = mode;
          })
      }, (mode: RunMode) => mode)
    }
  }

  @Builder
  controlBar() {
    Row({ space: 8 }) {
      Button('Start export', { type: ButtonType.Normal })
        .borderRadius(8)
        .enabled(!this.running)
        .backgroundColor($r('app.color.accent'))
        .onClick(() => {
          this.start();
        })
      Button('Cancel', { type: ButtonType.Normal })
        .borderRadius(8)
        .enabled(this.running)
        .backgroundColor($r('app.color.error'))
        .onClick(() => this.cancel())
      Text(`Notifications: ${this.notifications}`)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
    }
  }

  @Builder
  logPanel() {
    Column({ space: 4 }) {
      ForEach(this.lines, (line: string, index: number) => {
        Text(line)
          .fontSize(13)
          .fontFamily('monospace')
          .fontColor($r('app.color.text_secondary'))
      }, (line: string, index: number) => `${index}_${line}`)
    }
    .width('100%')
    .layoutWeight(1)
    .padding(16)
    .borderRadius(12)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.card_background'))
  }

  build() {
    Column({ space: 16 }) {
      this.modeBar()
      this.controlBar()
      Row({ space: 12 }) {
        Progress({ value: this.step, total: TOTAL_STEPS, type: ProgressType.Linear })
          .layoutWeight(1)
        Text(`${this.step}/${TOTAL_STEPS}`)
          .width(70)
          .fontSize(15)
          .fontColor($r('app.color.text_primary'))
      }
      .width('100%')
      Text(this.summary)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
      this.logPanel()
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.page_background'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
