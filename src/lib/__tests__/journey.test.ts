import { describe, expect, it } from '@jest/globals';

import { addDays, daysBetween, formatAge, isValidISODate, toDayNumber, fromDayNumber } from '../dates';
import { STEPS, STAGE_ORDER } from '../journey/content';
import {
  anchorDate,
  currentStage,
  pregnancyWeek,
  resolveStep,
  stepDates,
  thisWeek,
  upcoming,
} from '../journey/engine';
import type { FamilyProfile, JourneyStep } from '../journey/types';
import { demoFamily } from '../demo';

const TODAY = '2026-11-14';
const step = (id: string): JourneyStep => {
  const s = STEPS.find((x) => x.id === id);
  if (!s) throw new Error(`missing step ${id}`);
  return s;
};

describe('dates', () => {
  it('validates real calendar dates only', () => {
    expect(isValidISODate('2027-02-28')).toBe(true);
    expect(isValidISODate('2027-02-29')).toBe(false);
    expect(isValidISODate('2028-02-29')).toBe(true);
    expect(isValidISODate('2027-13-01')).toBe(false);
    expect(isValidISODate('27-1-1')).toBe(false);
  });

  it('round-trips day numbers and crosses month/year boundaries', () => {
    expect(fromDayNumber(toDayNumber('2026-12-31'))).toBe('2026-12-31');
    expect(addDays('2026-12-31', 1)).toBe('2027-01-01');
    expect(addDays('2027-03-01', -1)).toBe('2027-02-28');
    expect(daysBetween('2026-11-14', '2027-03-03')).toBe(109);
  });

  it('formats ages', () => {
    expect(formatAge('2026-11-10', TODAY)).toBe('4 days');
    expect(formatAge('2026-10-03', TODAY)).toBe('6 weeks');
    expect(formatAge('2026-02-14', TODAY)).toBe('9 months');
    expect(formatAge('2024-07-14', TODAY)).toBe('2 yrs 4 m');
  });
});

describe('content', () => {
  it('has unique step ids and unique task ids within each step', () => {
    const ids = STEPS.map((s) => s.id);
    expect(new Set(ids).size).toBe(ids.length);
    for (const s of STEPS) {
      const t = s.tasks.map((x) => x.id);
      expect(new Set(t).size).toBe(t.length);
      expect(s.tasks.length).toBeGreaterThan(0);
    }
  });

  it('has valid windows and at least one step per stage', () => {
    for (const s of STEPS) expect(s.window.to).toBeGreaterThanOrEqual(s.window.from);
    for (const stage of STAGE_ORDER) expect(STEPS.some((s) => s.stage === stage)).toBe(true);
  });
});

describe('stages', () => {
  const base: FamilyProfile = { parentNames: ['A'], childName: 'Pip', createdAt: TODAY };

  it('derives the stage from the family timeline', () => {
    expect(currentStage({ ...base, planningStart: TODAY }, TODAY)).toBe('planning');
    expect(currentStage({ ...base, dueDate: '2027-03-01' }, TODAY)).toBe('pregnancy');
    expect(currentStage({ ...base, birthDate: '2026-06-01' }, TODAY)).toBe('baby');
    expect(currentStage({ ...base, birthDate: '2025-06-01' }, TODAY)).toBe('toddler');
    // Exactly on the first birthday the child is a toddler.
    expect(currentStage({ ...base, birthDate: '2025-11-14' }, TODAY)).toBe('toddler');
    expect(currentStage({ ...base, birthDate: '2025-11-15' }, TODAY)).toBe('baby');
    expect(currentStage({ ...base, birthDate: '2022-06-01' }, TODAY)).toBe('preschool');
    expect(currentStage({ ...base, birthDate: '2021-06-01' }, TODAY)).toBe('school');
  });

  it('computes pregnancy week from the due date', () => {
    // Due in exactly 16 weeks → 24 weeks pregnant.
    expect(pregnancyWeek({ ...base, dueDate: addDays(TODAY, 112) }, TODAY)).toEqual({ weeks: 24, days: 0 });
    expect(pregnancyWeek({ ...base, dueDate: addDays(TODAY, 110) }, TODAY)).toEqual({ weeks: 24, days: 2 });
  });
});

describe('step timing', () => {
  const pregnant: FamilyProfile = {
    parentNames: ['A'],
    childName: 'Pip',
    dueDate: addDays(TODAY, 112), // week 24 today
    createdAt: addDays(TODAY, -120), // joined early in pregnancy
  };

  it('places pregnancy steps by gestational week', () => {
    const d = stepDates(step('preg-glucose'), pregnant)!;
    expect(d.start).toBe(TODAY); // week 24 starts today
    expect(d.end).toBe(addDays(TODAY, 28));
    expect(d.estimated).toBe(false);
  });

  it('estimates baby steps from the due date before birth', () => {
    const d = stepDates(step('baby-register'), pregnant)!;
    expect(d.start).toBe(pregnant.dueDate);
    expect(d.estimated).toBe(true);
    expect(anchorDate(pregnant, 'planning')).toBeNull();
  });

  it('resolves statuses: due, upcoming, overdue, done', () => {
    expect(resolveStep(step('preg-glucose'), pregnant, {}, TODAY).status).toBe('due');
    expect(resolveStep(step('preg-bag'), pregnant, {}, TODAY).status).toBe('upcoming');
    expect(resolveStep(step('preg-anatomy'), pregnant, {}, TODAY).status).toBe('overdue');
    expect(
      resolveStep(step('preg-anatomy'), pregnant, { 'preg-anatomy': { tasks: {}, done: true } }, TODAY).status,
    ).toBe('done');
  });

  it('asks about steps that closed before the family joined instead of nagging', () => {
    const joinedLate = { ...pregnant, createdAt: TODAY };
    expect(resolveStep(step('preg-anatomy'), joinedLate, {}, TODAY).status).toBe('catchup');
    // Joined earlier, so a missed step is genuinely overdue.
    const joinedEarly = { ...pregnant, createdAt: addDays(TODAY, -120) };
    expect(resolveStep(step('preg-anatomy'), joinedEarly, {}, TODAY).status).toBe('overdue');
    expect(thisWeek(joinedLate, {}, TODAY).some((r) => r.status === 'catchup')).toBe(false);
  });

  it('marks planning steps as past once pregnant (no nagging about earlier stages)', () => {
    expect(resolveStep(step('plan-folic'), pregnant, {}, TODAY).status).toBe('past');
  });

  it('stops pregnancy steps from being overdue after birth', () => {
    const born = { ...pregnant, birthDate: '2026-10-01' };
    expect(resolveStep(step('preg-bag'), born, {}, TODAY).status).toBe('past');
    // Birth registration (within 42 days of 1 Oct) is overdue by 14 Nov.
    expect(resolveStep(step('baby-register'), born, {}, TODAY).status).toBe('overdue');
    // The 6–8 week check opened on 12 Nov.
    expect(resolveStep(step('baby-6-week'), born, {}, TODAY).status).toBe('due');
  });

  it('builds this week’s list with overdue and must-do first', () => {
    const list = thisWeek(pregnant, {}, TODAY);
    expect(list.length).toBeGreaterThan(0);
    const statuses = list.map((r) => r.status);
    const firstNonOverdue = statuses.findIndex((s) => s !== 'overdue');
    if (firstNonOverdue > 0) expect(statuses.slice(firstNonOverdue)).not.toContain('overdue');
    expect(list.some((r) => r.step.id === 'preg-glucose')).toBe(true);
    expect(list.every((r) => r.status !== 'done' && r.status !== 'past')).toBe(true);
  });

  it('lists upcoming steps in date order, honouring scheduled dates', () => {
    const progress = { 'preg-bag': { tasks: {}, done: false, scheduledFor: addDays(TODAY, 1) } };
    const list = upcoming(pregnant, progress, TODAY, 120);
    const keys = list.map((r) => r.progress.scheduledFor ?? r.start!);
    expect([...keys].sort()).toEqual(keys);
  });
});

describe('demo family', () => {
  it('is 24 weeks pregnant with the glucose test due', () => {
    const demo = demoFamily(TODAY);
    expect(pregnancyWeek(demo.profile, TODAY)?.weeks).toBe(24);
    const top = thisWeek(demo.profile, demo.progress, TODAY);
    expect(top.some((r) => r.step.id === 'preg-glucose')).toBe(true);
  });
});
