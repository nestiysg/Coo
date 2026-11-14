/**
 * Calendar-date helpers.
 *
 * Coo works with whole calendar days only, stored as ISO strings ("YYYY-MM-DD").
 * Internally a date is converted to a "day number" (days since 1970-01-01 in UTC),
 * which makes date arithmetic exact and immune to time-zone / DST shifts.
 */

export type ISODate = string;

const ISO_RE = /^(\d{4})-(\d{2})-(\d{2})$/;
const MS_PER_DAY = 86_400_000;

/** Average month length, used to convert "months of age" into days. */
export const DAYS_PER_MONTH = 30.4375;
/** A full-term pregnancy is counted as 280 days (40 weeks) from the last period. */
export const PREGNANCY_DAYS = 280;

export function isValidISODate(value: string): boolean {
  const m = ISO_RE.exec(value.trim());
  if (!m) return false;
  const [y, mo, d] = [Number(m[1]), Number(m[2]), Number(m[3])];
  const dt = new Date(Date.UTC(y, mo - 1, d));
  return dt.getUTCFullYear() === y && dt.getUTCMonth() === mo - 1 && dt.getUTCDate() === d;
}

export function toDayNumber(date: ISODate): number {
  if (!isValidISODate(date)) throw new Error(`Invalid date: ${date}`);
  const [y, m, d] = date.trim().split('-').map(Number);
  return Math.round(Date.UTC(y, m - 1, d) / MS_PER_DAY);
}

export function fromDayNumber(day: number): ISODate {
  const dt = new Date(day * MS_PER_DAY);
  const y = dt.getUTCFullYear();
  const m = String(dt.getUTCMonth() + 1).padStart(2, '0');
  const d = String(dt.getUTCDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

/** Today's date in the device's local time zone. */
export function todayISO(now: Date = new Date()): ISODate {
  const m = String(now.getMonth() + 1).padStart(2, '0');
  const d = String(now.getDate()).padStart(2, '0');
  return `${now.getFullYear()}-${m}-${d}`;
}

export function addDays(date: ISODate, days: number): ISODate {
  return fromDayNumber(toDayNumber(date) + days);
}

/** Whole days from `a` to `b` (positive when `b` is later). */
export function daysBetween(a: ISODate, b: ISODate): number {
  return toDayNumber(b) - toDayNumber(a);
}

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const MONTHS_LONG = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/** "3 Mar" or "3 Mar 2027" when the year differs from `relativeTo`. */
export function formatShort(date: ISODate, relativeTo?: ISODate): string {
  const [y, m, d] = date.split('-').map(Number);
  const sameYear = relativeTo ? relativeTo.slice(0, 4) === date.slice(0, 4) : true;
  return `${d} ${MONTHS[m - 1]}${sameYear ? '' : ` ${y}`}`;
}

export function formatLong(date: ISODate): string {
  const [y, m, d] = date.split('-').map(Number);
  return `${d} ${MONTHS_LONG[m - 1]} ${y}`;
}

export function monthLabel(date: ISODate): string {
  const [y, m] = date.split('-').map(Number);
  return `${MONTHS_LONG[m - 1]} ${y}`;
}

/** Whole calendar months from `from` to `to` (14 Feb → 14 Nov is 9; 14 Feb → 13 Nov is 8). */
export function calendarMonthsBetween(from: ISODate, to: ISODate): number {
  const [y1, m1, d1] = from.split('-').map(Number);
  const [y2, m2, d2] = to.split('-').map(Number);
  let months = (y2 - y1) * 12 + (m2 - m1);
  if (d2 < d1) months -= 1;
  return months;
}

/** Human-friendly age, e.g. "3 weeks", "9 months", "2 yrs 4 m". */
export function formatAge(birthDate: ISODate, today: ISODate): string {
  const days = daysBetween(birthDate, today);
  if (days < 0) return 'not born yet';
  if (days < 14) return `${days} day${days === 1 ? '' : 's'}`;
  if (days < 91) return `${Math.floor(days / 7)} weeks`;
  const months = calendarMonthsBetween(birthDate, today);
  if (months < 24) return `${months} months`;
  const years = Math.floor(months / 12);
  const rest = months % 12;
  return rest ? `${years} yrs ${rest} m` : `${years} years`;
}

/** Relative wording for a deadline, e.g. "today", "in 3 days", "5 days ago". */
export function relativeDays(target: ISODate, today: ISODate): string {
  const diff = daysBetween(today, target);
  if (diff === 0) return 'today';
  if (diff === 1) return 'tomorrow';
  if (diff === -1) return 'yesterday';
  if (diff > 0) return diff < 14 ? `in ${diff} days` : `in ${Math.round(diff / 7)} weeks`;
  const ago = -diff;
  return ago < 14 ? `${ago} days ago` : `${Math.round(ago / 7)} weeks ago`;
}
