import type { ISODate } from '../dates';

export type StageId = 'planning' | 'pregnancy' | 'baby' | 'toddler' | 'preschool' | 'school';

export type RecordCategory = 'health' | 'vaccines' | 'growth' | 'milestones' | 'documents';

/**
 * What a step's timing window is measured from.
 * - planning:  days since the family started planning
 * - pregnancy: weeks of pregnancy (counted from the last period, due date = week 40)
 * - birth:     age of the child
 */
export type Anchor = 'planning' | 'pregnancy' | 'birth';

export type TimeUnit = 'day' | 'week' | 'month';

export interface StepWindow {
  anchor: Anchor;
  unit: TimeUnit;
  from: number;
  to: number;
}

export type Priority = 'must' | 'recommended' | 'optional';

export interface StepTask {
  id: string;
  label: string;
}

export interface JourneyStep {
  id: string;
  stage: StageId;
  title: string;
  /** One line shown on cards. */
  summary: string;
  /** Short explanation shown on the step screen. */
  why: string;
  window: StepWindow;
  priority: Priority;
  tasks: StepTask[];
  /** Where the outcome of this step belongs in the Vault. */
  record?: RecordCategory;
  /** Shown when rules differ by country, so parents confirm locally. */
  localNote?: string;
}

export interface Stage {
  id: StageId;
  label: string;
  tagline: string;
}

export interface FamilyProfile {
  parentNames: string[];
  /** The child's name or nickname. Defaults to "Baby". */
  childName: string;
  /** Set when the family starts planning inside the app. */
  planningStart?: ISODate;
  dueDate?: ISODate;
  birthDate?: ISODate;
  createdAt: ISODate;
}

export interface StepProgress {
  tasks: Record<string, boolean>;
  done: boolean;
  doneAt?: ISODate;
  /** Appointment or planned date the parent picked for this step. */
  scheduledFor?: ISODate;
  note?: string;
}

export type StepStatus =
  | 'done'
  /** Its window is open right now. */
  | 'due'
  /** The window has closed and the step is not done. */
  | 'overdue'
  /** The window closed before the family started using Coo: ask, don't nag. */
  | 'catchup'
  | 'upcoming'
  /** Belongs to a stage the family has already moved past. */
  | 'past'
  /** The family's timeline doesn't include this anchor (e.g. planning steps after joining pregnant). */
  | 'unavailable';

export interface ResolvedStep {
  step: JourneyStep;
  status: StepStatus;
  start?: ISODate;
  end?: ISODate;
  /** True when dates are estimated (e.g. baby steps calculated from the due date). */
  estimated: boolean;
  progress: StepProgress;
  tasksDone: number;
}
