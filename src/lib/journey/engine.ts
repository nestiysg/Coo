import {
  DAYS_PER_MONTH,
  PREGNANCY_DAYS,
  addDays,
  calendarMonthsBetween,
  daysBetween,
  toDayNumber,
  type ISODate,
} from '../dates';
import { STAGE_ORDER, STEPS } from './content';
import type {
  Anchor,
  FamilyProfile,
  JourneyStep,
  Priority,
  ResolvedStep,
  StageId,
  StepProgress,
  StepWindow,
} from './types';

export const EMPTY_PROGRESS: StepProgress = { tasks: {}, done: false };

/** Which stage the family is in today. */
export function currentStage(profile: FamilyProfile, today: ISODate): StageId {
  if (profile.birthDate) {
    const months = calendarMonthsBetween(profile.birthDate, today);
    if (months < 12) return 'baby';
    if (months < 36) return 'toddler';
    // School steps start well before the first day; treat 5+ as school stage.
    if (months < 60) return 'preschool';
    return 'school';
  }
  if (profile.dueDate) return 'pregnancy';
  return 'planning';
}

/** Weeks + days of pregnancy, e.g. { weeks: 24, days: 3 }. Null when not pregnant. */
export function pregnancyWeek(
  profile: FamilyProfile,
  today: ISODate,
): { weeks: number; days: number } | null {
  if (!profile.dueDate || profile.birthDate) return null;
  const gestationalDays = PREGNANCY_DAYS - daysBetween(today, profile.dueDate);
  const clamped = Math.max(0, gestationalDays);
  return { weeks: Math.floor(clamped / 7), days: clamped % 7 };
}

interface AnchorDate {
  date: ISODate;
  estimated: boolean;
}

/**
 * The calendar date where an anchor's "zero" sits.
 * - pregnancy → first day of last period (due date − 280 days)
 * - birth     → birth date, or the due date as an estimate
 */
export function anchorDate(profile: FamilyProfile, anchor: Anchor): AnchorDate | null {
  switch (anchor) {
    case 'planning':
      return profile.planningStart ? { date: profile.planningStart, estimated: false } : null;
    case 'pregnancy': {
      if (profile.dueDate) return { date: addDays(profile.dueDate, -PREGNANCY_DAYS), estimated: false };
      if (profile.birthDate) return { date: addDays(profile.birthDate, -PREGNANCY_DAYS), estimated: true };
      return null;
    }
    case 'birth': {
      if (profile.birthDate) return { date: profile.birthDate, estimated: false };
      if (profile.dueDate) return { date: profile.dueDate, estimated: true };
      return null;
    }
  }
}

function unitToDays(value: number, unit: StepWindow['unit']): number {
  switch (unit) {
    case 'day':
      return value;
    case 'week':
      return value * 7;
    case 'month':
      return Math.round(value * DAYS_PER_MONTH);
  }
}

/** Absolute start/end dates of a step for this family, or null if its anchor is unknown. */
export function stepDates(
  step: JourneyStep,
  profile: FamilyProfile,
): { start: ISODate; end: ISODate; estimated: boolean } | null {
  const anchor = anchorDate(profile, step.window.anchor);
  if (!anchor) return null;
  return {
    start: addDays(anchor.date, unitToDays(step.window.from, step.window.unit)),
    end: addDays(anchor.date, unitToDays(step.window.to, step.window.unit)),
    estimated: anchor.estimated,
  };
}

export function resolveStep(
  step: JourneyStep,
  profile: FamilyProfile,
  progressMap: Record<string, StepProgress>,
  today: ISODate,
): ResolvedStep {
  const progress = progressMap[step.id] ?? EMPTY_PROGRESS;
  const tasksDone = step.tasks.filter((t) => progress.tasks[t.id]).length;
  const dates = stepDates(step, profile);
  const base = {
    step,
    progress,
    tasksDone,
    start: dates?.start,
    end: dates?.end,
    estimated: dates?.estimated ?? false,
  };

  if (progress.done) return { ...base, status: 'done' };

  const stageIdx = STAGE_ORDER.indexOf(step.stage);
  const currentIdx = STAGE_ORDER.indexOf(currentStage(profile, today));
  // Steps from stages the family has already left are not nagged about.
  // Pregnancy steps also become "past" once the baby is born.
  if (stageIdx < currentIdx) return { ...base, status: 'past' };
  if (!dates) return { ...base, status: 'unavailable' };

  const t = toDayNumber(today);
  if (toDayNumber(dates.end) < t) {
    // A step from a later stage can only be overdue once its window has truly closed;
    // a step anchored to a pregnancy that has ended is past, not overdue.
    if (step.window.anchor === 'pregnancy' && profile.birthDate) return { ...base, status: 'past' };
    // Steps that closed before the family joined were probably done elsewhere.
    if (toDayNumber(dates.end) < toDayNumber(profile.createdAt)) return { ...base, status: 'catchup' };
    return { ...base, status: 'overdue' };
  }
  if (toDayNumber(dates.start) <= t) return { ...base, status: 'due' };
  return { ...base, status: 'upcoming' };
}

export function resolveAll(
  profile: FamilyProfile,
  progressMap: Record<string, StepProgress>,
  today: ISODate,
  steps: JourneyStep[] = STEPS,
): ResolvedStep[] {
  return steps.map((s) => resolveStep(s, profile, progressMap, today));
}

const PRIORITY_RANK: Record<Priority, number> = { must: 0, recommended: 1, optional: 2 };

function byUrgency(a: ResolvedStep, b: ResolvedStep): number {
  const statusRank = (r: ResolvedStep) => (r.status === 'overdue' ? 0 : r.status === 'due' ? 1 : 2);
  return (
    statusRank(a) - statusRank(b) ||
    PRIORITY_RANK[a.step.priority] - PRIORITY_RANK[b.step.priority] ||
    (a.end && b.end ? toDayNumber(a.end) - toDayNumber(b.end) : 0)
  );
}

/**
 * The parent's to-do list for now: overdue steps, steps whose window is open,
 * and steps that open within the next `lookaheadDays`.
 */
export function thisWeek(
  profile: FamilyProfile,
  progressMap: Record<string, StepProgress>,
  today: ISODate,
  lookaheadDays = 7,
): ResolvedStep[] {
  const horizon = toDayNumber(today) + lookaheadDays;
  return resolveAll(profile, progressMap, today)
    .filter(
      (r) =>
        r.status === 'overdue' ||
        r.status === 'due' ||
        (r.status === 'upcoming' && r.start !== undefined && toDayNumber(r.start) <= horizon),
    )
    .sort(byUrgency);
}

/** Steps that open in the next `days` days, soonest first (for the calendar). */
export function upcoming(
  profile: FamilyProfile,
  progressMap: Record<string, StepProgress>,
  today: ISODate,
  days = 365,
): ResolvedStep[] {
  const t = toDayNumber(today);
  return resolveAll(profile, progressMap, today)
    .filter((r) => r.status !== 'done' && r.status !== 'past' && r.status !== 'unavailable' && r.status !== 'catchup')
    .filter((r) => r.start !== undefined && toDayNumber(r.start) <= t + days)
    .sort((a, b) => {
      const da = toDayNumber(a.progress.scheduledFor ?? a.start!);
      const db = toDayNumber(b.progress.scheduledFor ?? b.start!);
      return da - db;
    });
}

export function stageSteps(
  stage: StageId,
  profile: FamilyProfile,
  progressMap: Record<string, StepProgress>,
  today: ISODate,
): ResolvedStep[] {
  return resolveAll(
    profile,
    progressMap,
    today,
    STEPS.filter((s) => s.stage === stage),
  );
}

/** Steps from before the family joined that they haven't ticked off yet. */
export function catchUp(
  profile: FamilyProfile,
  progressMap: Record<string, StepProgress>,
  today: ISODate,
): ResolvedStep[] {
  return resolveAll(profile, progressMap, today).filter((r) => r.status === 'catchup');
}

export function stageCompletion(
  stage: StageId,
  progressMap: Record<string, StepProgress>,
): { done: number; total: number } {
  const steps = STEPS.filter((s) => s.stage === stage);
  return { done: steps.filter((s) => progressMap[s.id]?.done).length, total: steps.length };
}
