/// Calendar-date helpers.
///
/// Coo works with whole calendar days only, stored as ISO strings ("YYYY-MM-DD").
/// Internally a date is converted to a "day number" (days since 1970-01-01 in UTC),
/// which makes date arithmetic exact and immune to time-zone and DST shifts.
library;

typedef IsoDate = String;

/// Average month length, used to convert "months of age" into days.
const double daysPerMonth = 30.4375;

/// A full-term pregnancy is counted as 280 days (40 weeks) from the last period.
const int pregnancyDays = 280;

final RegExp _isoRe = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

bool isValidIsoDate(String value) {
  final m = _isoRe.firstMatch(value.trim());
  if (m == null) return false;
  final y = int.parse(m.group(1)!);
  final mo = int.parse(m.group(2)!);
  final d = int.parse(m.group(3)!);
  final dt = DateTime.utc(y, mo, d);
  return dt.year == y && dt.month == mo && dt.day == d;
}

int toDayNumber(IsoDate date) {
  if (!isValidIsoDate(date)) throw ArgumentError('Invalid date: $date');
  final p = date.trim().split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}

IsoDate fromDayNumber(int day) {
  final dt = DateTime.fromMillisecondsSinceEpoch(
    day * Duration.millisecondsPerDay,
    isUtc: true,
  );
  return isoFromDateTime(dt);
}

IsoDate isoFromDateTime(DateTime dt) {
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '${dt.year.toString().padLeft(4, '0')}-$m-$d';
}

/// A local-midnight DateTime, for use with Flutter's date picker.
DateTime toLocalDateTime(IsoDate date) {
  final p = date.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

/// Today's date in the device's local time zone.
IsoDate todayIso([DateTime? now]) => isoFromDateTime(now ?? DateTime.now());

IsoDate addDays(IsoDate date, int days) =>
    fromDayNumber(toDayNumber(date) + days);

/// Whole days from [a] to [b] (positive when [b] is later).
int daysBetween(IsoDate a, IsoDate b) => toDayNumber(b) - toDayNumber(a);

/// Whole calendar months from [from] to [to] (14 Feb → 14 Nov is 9; 14 Feb → 13 Nov is 8).
int calendarMonthsBetween(IsoDate from, IsoDate to) {
  final a = from.split('-').map(int.parse).toList();
  final b = to.split('-').map(int.parse).toList();
  var months = (b[0] - a[0]) * 12 + (b[1] - a[1]);
  if (b[2] < a[2]) months -= 1;
  return months;
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
const _monthsLong = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

List<int> _parts(IsoDate d) => d.split('-').map(int.parse).toList();

/// "3 Mar", or "3 Mar 2027" when the year differs from [relativeTo].
String formatShort(IsoDate date, [IsoDate? relativeTo]) {
  final p = _parts(date);
  final sameYear =
      relativeTo == null || relativeTo.substring(0, 4) == date.substring(0, 4);
  return '${p[2]} ${_months[p[1] - 1]}${sameYear ? '' : ' ${p[0]}'}';
}

String formatLong(IsoDate date) {
  final p = _parts(date);
  return '${p[2]} ${_monthsLong[p[1] - 1]} ${p[0]}';
}

String monthLabel(IsoDate date) {
  final p = _parts(date);
  return '${_monthsLong[p[1] - 1]} ${p[0]}';
}

String shortMonth(IsoDate date) => _months[_parts(date)[1] - 1];

int dayOfMonth(IsoDate date) => _parts(date)[2];

/// Human-friendly age, e.g. "3 weeks", "9 months", "2 yrs 4 m".
String formatAge(IsoDate birthDate, IsoDate today) {
  final days = daysBetween(birthDate, today);
  if (days < 0) return 'not born yet';
  if (days < 14) return '$days day${days == 1 ? '' : 's'}';
  if (days < 91) return '${days ~/ 7} weeks';
  final months = calendarMonthsBetween(birthDate, today);
  if (months < 24) return '$months months';
  final years = months ~/ 12;
  final rest = months % 12;
  return rest > 0 ? '$years yrs $rest m' : '$years years';
}

/// Relative wording for a date, e.g. "today", "in 3 days", "5 days ago".
String relativeDays(IsoDate target, IsoDate today) {
  final diff = daysBetween(today, target);
  if (diff == 0) return 'today';
  if (diff == 1) return 'tomorrow';
  if (diff == -1) return 'yesterday';
  if (diff > 0) {
    return diff < 14 ? 'in $diff days' : 'in ${(diff / 7).round()} weeks';
  }
  final ago = -diff;
  return ago < 14 ? '$ago days ago' : '${(ago / 7).round()} weeks ago';
}
