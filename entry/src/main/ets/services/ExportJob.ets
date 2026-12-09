import { BusinessError } from '@kit.BasicServicesKit';
import { fileIo } from '@kit.CoreFileKit';
import { Logger } from '../common/Logger';

export const TOTAL_STEPS: number = 60;
export const STEP_MS: number = 500;
const ROWS_PER_STEP: number = 1000;

export class ExportJob {
  private file: fileIo.File | undefined = undefined;
  private timer: number = -1;
  private step: number = 0;
  readonly path: string;

  constructor(filesDir: string) {
    this.path = `${filesDir}/export.csv`;
  }

  start(onStep: (step: number) => void, onDone: (bytes: number) => void): void {
    try {
      this.file = fileIo.openSync(this.path,
        fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY | fileIo.OpenMode.TRUNC);
      fileIo.writeSync(this.file.fd, 'step,row,value\n');
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      throw new Error(`cannot create ${this.path}: ${err.code} ${err.message}`);
    }
    this.step = 0;
    this.timer = setInterval(() => {
      this.step++;
      this.writeStep(this.step);
      onStep(this.step);
      if (this.step >= TOTAL_STEPS) {
        onDone(this.stop());
      }
    }, STEP_MS);
  }

  stop(): number {
    clearInterval(this.timer);
    let bytes: number = 0;
    if (this.file !== undefined) {
      try {
        fileIo.closeSync(this.file);
        bytes = fileIo.statSync(this.path).size;
      } catch (error) {
        const err: BusinessError = error as BusinessError;
        Logger.warn('ExportJob', `close failed: ${err.code}`);
      }
      this.file = undefined;
    }
    return bytes;
  }

  private writeStep(step: number): void {
    if (this.file === undefined) {
      return;
    }
    const lines: string[] = [];
    for (let row = 0; row < ROWS_PER_STEP; row++) {
      lines.push(`${step},${row},${step * ROWS_PER_STEP + row}`);
    }
    const chunk: string = lines.join('\n');
    try {
      fileIo.writeSync(this.file.fd, `${chunk}\n`);
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      Logger.error('ExportJob', `write failed at step ${step}: ${err.code}`);
    }
  }
}
