import AsyncStorage from '@react-native-async-storage/async-storage';
import { create } from 'zustand';
import { createJSONStorage, persist } from 'zustand/middleware';

import type { ISODate } from './dates';
import { todayISO } from './dates';
import type { FamilyProfile, RecordCategory, StepProgress } from './journey/types';
import { EMPTY_PROGRESS } from './journey/engine';
import { demoFamily } from './demo';

export interface VaultRecord {
  id: string;
  category: RecordCategory;
  title: string;
  date: ISODate;
  notes?: string;
  /** Growth measurements (only for the growth category). */
  weightKg?: number;
  heightCm?: number;
  headCm?: number;
  /** The journey step this record came from, if any. */
  stepId?: string;
  createdAt: string;
}

export type NewVaultRecord = Omit<VaultRecord, 'id' | 'createdAt'>;

interface CooState {
  profile: FamilyProfile | null;
  progress: Record<string, StepProgress>;
  records: VaultRecord[];
  /** True once the persisted state has been loaded from the device. */
  hydrated: boolean;

  completeOnboarding: (profile: FamilyProfile) => void;
  updateProfile: (patch: Partial<FamilyProfile>) => void;
  toggleTask: (stepId: string, taskId: string, allTaskIds: string[]) => void;
  setStepDone: (stepId: string, done: boolean) => void;
  scheduleStep: (stepId: string, date: ISODate | undefined) => void;
  setStepNote: (stepId: string, note: string) => void;
  addRecord: (record: NewVaultRecord) => VaultRecord;
  deleteRecord: (id: string) => void;
  resetAll: () => void;
  /** Fill the app with the sample family (Nesti, Bo and Pip). */
  loadDemo: () => void;
}

function newId(): string {
  return `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 8)}`;
}

function withStep(
  progress: Record<string, StepProgress>,
  stepId: string,
  update: (p: StepProgress) => StepProgress,
): Record<string, StepProgress> {
  const current = progress[stepId] ?? EMPTY_PROGRESS;
  return { ...progress, [stepId]: update({ ...current, tasks: { ...current.tasks } }) };
}

const initialData = { profile: null, progress: {}, records: [] };

export const useCoo = create<CooState>()(
  persist(
    (set) => ({
      ...initialData,
      hydrated: false,

      completeOnboarding: (profile) => set({ profile }),

      updateProfile: (patch) =>
        set((s) => (s.profile ? { profile: { ...s.profile, ...patch } } : s)),

      toggleTask: (stepId, taskId, allTaskIds) =>
        set((s) => ({
          progress: withStep(s.progress, stepId, (p) => {
            p.tasks[taskId] = !p.tasks[taskId];
            // Completing every task completes the step; unticking one reopens it.
            const allDone = allTaskIds.every((id) => p.tasks[id]);
            return allDone
              ? { ...p, done: true, doneAt: p.doneAt ?? todayISO() }
              : { ...p, done: false, doneAt: undefined };
          }),
        })),

      setStepDone: (stepId, done) =>
        set((s) => ({
          progress: withStep(s.progress, stepId, (p) => ({
            ...p,
            done,
            doneAt: done ? todayISO() : undefined,
          })),
        })),

      scheduleStep: (stepId, date) =>
        set((s) => ({ progress: withStep(s.progress, stepId, (p) => ({ ...p, scheduledFor: date })) })),

      setStepNote: (stepId, note) =>
        set((s) => ({ progress: withStep(s.progress, stepId, (p) => ({ ...p, note })) })),

      addRecord: (input) => {
        const record: VaultRecord = { ...input, id: newId(), createdAt: new Date().toISOString() };
        set((s) => ({ records: [record, ...s.records] }));
        return record;
      },

      deleteRecord: (id) => set((s) => ({ records: s.records.filter((r) => r.id !== id) })),

      resetAll: () => set({ ...initialData }),

      loadDemo: () => set(demoFamily(todayISO())),
    }),
    {
      name: 'coo-family-v1',
      version: 1,
      storage: createJSONStorage(() => AsyncStorage),
      partialize: ({ profile, progress, records }) => ({ profile, progress, records }),
      onRehydrateStorage: () => () => {
        useCoo.setState({ hydrated: true });
      },
    },
  ),
);

/** Today's date; a single place to change if we ever need a fixed clock for demos. */
export function useToday(): ISODate {
  return todayISO();
}
