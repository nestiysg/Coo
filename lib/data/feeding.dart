// Feeding: the next feed, which side to offer, a suggested gap and daily totals.
//
// The suggested gaps are typical figures from common infant-feeding guidance, not rules:
// babies should be fed when they show hunger cues, and parents should follow their doctor,
// midwife or child health nurse. Coo always lets parents set their own gap.

import 'models.dart';

class SuggestedInterval {
  const SuggestedInterval(this.minutes, this.range);
  final int minutes;

  /// Plain words, e.g. "every 2 to 3 hours".
  final String range;
}

/// A typical gap between the start of one feed and the next, for a baby [ageDays] old.
SuggestedInterval suggestedInterval(int ageDays, {FeedType? usual}) {
  final bottle = usual == FeedType.bottle;
  if (ageDays < 14) {
    return bottle
        ? const SuggestedInterval(180, 'every 2 to 3 hours')
        : const SuggestedInterval(150, 'every 2 to 3 hours');
  }
  if (ageDays < 61) return const SuggestedInterval(180, 'every 2½ to 3½ hours');
  if (ageDays < 122) return const SuggestedInterval(210, 'every 3 to 4 hours');
  return const SuggestedInterval(240, 'every 3½ to 4½ hours');
}

/// Which breast to offer first next time: the other side from the last breastfeed.
BreastSide? nextSide(List<Feed> feeds) {
  for (final f in feeds) {
    if (f.type != FeedType.breast) continue;
    return switch (f.side) {
      BreastSide.left => BreastSide.right,
      BreastSide.right => BreastSide.left,
      _ => null,
    };
  }
  return null;
}

/// The newest feed, or null. [feeds] are kept newest first.
Feed? lastFeed(List<Feed> feeds) => feeds.isEmpty ? null : feeds.first;

int intervalFor(FeedSettings settings, int ageDays, List<Feed> feeds) =>
    settings.intervalMinutes ??
    suggestedInterval(ageDays, usual: usualType(feeds)).minutes;

/// Bottle if most of the last 10 feeds were bottles, otherwise breast.
FeedType? usualType(List<Feed> feeds) {
  if (feeds.isEmpty) return null;
  final recent = feeds.take(10);
  final bottles = recent.where((f) => f.type == FeedType.bottle).length;
  return bottles * 2 > recent.length ? FeedType.bottle : FeedType.breast;
}

DateTime? nextFeedDue(List<Feed> feeds, int intervalMinutes) {
  final last = lastFeed(feeds);
  return last?.startedAt.add(Duration(minutes: intervalMinutes));
}

/// "1 h 20 min", "45 min", "2 min".
String formatMinutes(int minutes) {
  final m = minutes.abs();
  if (m < 60) return '$m min';
  final h = m ~/ 60, r = m % 60;
  return r == 0 ? '$h h' : '$h h $r min';
}

/// "2:05 pm"
String formatClock(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m ${t.hour < 12 ? 'am' : 'pm'}';
}

String sideLabel(BreastSide s) => switch (s) {
  BreastSide.left => 'Left',
  BreastSide.right => 'Right',
  BreastSide.both => 'Both sides',
};

String describeFeed(Feed f) {
  if (f.type == FeedType.bottle) {
    final what = f.milk == BottleMilk.formula
        ? 'formula'
        : f.milk == BottleMilk.breastMilk
        ? 'breast milk'
        : null;
    return [
      'Bottle',
      if (f.amountMl != null) '${f.amountMl} ml',
      ?what,
    ].join(' · ');
  }
  return [
    f.side == null
        ? 'Breast'
        : '${sideLabel(f.side!)}${f.side == BreastSide.both ? '' : ' breast'}',
    if (f.minutes != null) '${f.minutes} min',
  ].join(' · ');
}

class DayFeeds {
  const DayFeeds(this.day, this.count, this.bottleMl, this.breastMinutes);
  final DateTime day;
  final int count;
  final int bottleMl;
  final int breastMinutes;
}

/// Feeds per day for the last [days] days, oldest first (today last).
List<DayFeeds> feedsByDay(List<Feed> feeds, DateTime now, {int days = 7}) {
  final today = DateTime(now.year, now.month, now.day);
  return [
    for (var i = days - 1; i >= 0; i--)
      () {
        final day = today.subtract(Duration(days: i));
        final next = day.add(const Duration(days: 1));
        final list = feeds.where(
          (f) => !f.startedAt.isBefore(day) && f.startedAt.isBefore(next),
        );
        return DayFeeds(
          day,
          list.length,
          list.fold(0, (a, f) => a + (f.amountMl ?? 0)),
          list.fold(
            0,
            (a, f) => a + (f.type == FeedType.breast ? (f.minutes ?? 0) : 0),
          ),
        );
      }(),
  ];
}

/// Feeds started on the same calendar day as [now], oldest first.
List<Feed> feedsToday(List<Feed> feeds, DateTime now) {
  final start = DateTime(now.year, now.month, now.day);
  return feeds
      .where(
        (f) =>
            !f.startedAt.isBefore(start) &&
            f.startedAt.isBefore(start.add(const Duration(days: 1))),
      )
      .toList()
    ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
}
