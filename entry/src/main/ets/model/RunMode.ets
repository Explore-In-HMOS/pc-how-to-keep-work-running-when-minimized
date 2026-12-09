export enum RunMode {
  Plain = 'No background task',
  Transient = 'Transient task',
  Continuous = 'Continuous task'
}

export const RUN_MODES: RunMode[] = [RunMode.Plain, RunMode.Transient, RunMode.Continuous];

export class StepRecord {
  step: number;
  at: number;
  gapMs: number;
  inBackground: boolean;

  constructor(step: number, at: number, gapMs: number, inBackground: boolean) {
    this.step = step;
    this.at = at;
    this.gapMs = gapMs;
    this.inBackground = inBackground;
  }
}
