import 'dart:async';

import '../data/dates.dart';
import '../data/feeding.dart';
import '../data/store.dart';
import 'feed_reminders.dart';

/// Keeps the feeding reminders in line with the latest feed and the chosen interval.
class ReminderController {
  ReminderController(this.store, this.reminders) {
    store.addListener(_update);
    _update();
  }

  final CooStore store;
  final FeedReminders reminders;
  String _lastKey = '';

  /// When the next feed is due, or null when there is nothing to remind about.
  DateTime? get due {
    final p = store.profile;
    if (p?.birthDate == null ||
        store.feeds.isEmpty ||
        store.activeFeed != null) {
      return null;
    }
    final ageDays = daysBetween(p!.birthDate!, store.today);
    return nextFeedDue(
      store.feeds,
      intervalFor(store.feedSettings, ageDays, store.feeds),
    );
  }

  void _update() {
    final d = due;
    final s = store.feedSettings;
    final key =
        '${d?.toIso8601String()}|${s.reminders}|${s.remindBeforeMinutes}|${store.profile?.childName}';
    if (key == _lastKey) return;
    _lastKey = key;
    if (d == null || !s.reminders) {
      unawaited(reminders.cancel().catchError((_) {}));
      return;
    }
    unawaited(
      reminders
          .schedule(
            due: d,
            childName: store.profile!.childName,
            settings: s,
            side: nextSide(store.feeds),
          )
          .catchError((_) {}),
    );
  }

  void dispose() => store.removeListener(_update);
}
