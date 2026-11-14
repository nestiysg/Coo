import { addDays, type ISODate } from './dates';
import type { FamilyProfile, StepProgress } from './journey/types';
import type { VaultRecord } from './store';

/**
 * A sample family so people can explore Coo before entering their own details:
 * Nesti and Bo, expecting "Pip", currently 24 weeks pregnant.
 */
export function demoFamily(today: ISODate): {
  profile: FamilyProfile;
  progress: Record<string, StepProgress>;
  records: VaultRecord[];
} {
  // 24 weeks + 2 days pregnant → due date is 16 weeks − 2 days from today.
  const dueDate = addDays(today, 16 * 7 - 2);
  const lmp = addDays(dueDate, -280);
  const at = (weeks: number) => addDays(lmp, weeks * 7);
  const all = (ids: string[]) => Object.fromEntries(ids.map((id) => [id, true]));

  const progress: Record<string, StepProgress> = {
    'preg-confirm': { tasks: all(['test', 'book', 'lmp']), done: true, doneAt: at(6) },
    'preg-warning': { tasks: all(['read', 'number']), done: true, doneAt: at(7) },
    'preg-provider': { tasks: all(['options', 'choose']), done: true, doneAt: at(10) },
    'preg-first-scan': { tasks: all(['book', 'screening', 'save']), done: true, doneAt: at(12) },
    'preg-work': { tasks: all(['tell', 'dates']), done: true, doneAt: at(16) },
    'preg-anatomy': { tasks: all(['book', 'save']), done: true, doneAt: at(20) },
    'preg-glucose': { tasks: all(['why', 'fasting']), done: false },
    'preg-vaccines': { tasks: all(['ask']), done: false },
  };

  const rec = (r: Omit<VaultRecord, 'id' | 'createdAt'>, i: number): VaultRecord => ({
    ...r,
    id: `demo-${i}`,
    createdAt: `${r.date}T09:00:00.000Z`,
  });

  const records: VaultRecord[] = [
    rec({ category: 'health', title: 'Anatomy scan: all normal', date: at(20), notes: 'Placenta high, growth on track.', stepId: 'preg-anatomy' }, 1),
    rec({ category: 'health', title: 'Dating scan', date: at(12), notes: 'Due date confirmed.', stepId: 'preg-first-scan' }, 2),
    rec({ category: 'health', title: 'First pregnancy appointment', date: at(8), notes: 'Blood tests taken. Blood pressure 112/70.' }, 3),
    rec({ category: 'documents', title: 'Maternity leave letter to employer', date: at(16), stepId: 'preg-work' }, 4),
    rec({ category: 'milestones', title: 'First kicks felt', date: at(19), notes: 'Bo felt them too!' }, 5),
    rec({ category: 'vaccines', title: 'Flu vaccine (in pregnancy)', date: at(22) }, 6),
  ];

  return {
    profile: {
      parentNames: ['Nesti', 'Bo'],
      childName: 'Pip',
      dueDate,
      createdAt: at(6),
    },
    progress,
    records,
  };
}
