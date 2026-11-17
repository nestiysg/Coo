import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/feeding.dart';
import '../data/models.dart' show BreastSide, FeedSettings;

/// Feeding reminders: a nudge shortly before the next feed is due, when it's due, and if it
/// has been missed. They are scheduled on the phone only (nothing is sent anywhere) and are
/// rescheduled every time a feed is logged or the settings change.
abstract class FeedReminders {
  /// Asks for permission to show notifications. Returns false if the person said no.
  Future<bool> requestPermission();

  /// Replaces any scheduled reminders.
  Future<void> schedule({
    required DateTime due,
    required String childName,
    required FeedSettings settings,
    BreastSide? side,
  });

  Future<void> cancel();
}

/// Used in tests and where notifications aren't available.
class NoFeedReminders implements FeedReminders {
  final List<DateTime> scheduled = [];

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> schedule({
    required DateTime due,
    required String childName,
    required FeedSettings settings,
    BreastSide? side,
  }) async {
    scheduled
      ..clear()
      ..add(due);
  }

  @override
  Future<void> cancel() async => scheduled.clear();
}

class LocalFeedReminders implements FeedReminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _soonId = 4101, _dueId = 4102, _lateId = 4103;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'coo_feeding',
      'Feeding reminders',
      channelDescription: 'Reminders when the next feed is coming up',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      presentBadge: false,
    ),
  );

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Permission is asked the first time reminders are needed, not at launch.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    await _init();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    return false;
  }

  @override
  Future<void> schedule({
    required DateTime due,
    required String childName,
    required FeedSettings settings,
    BreastSide? side,
  }) async {
    if (kIsWeb) return;
    await _init();
    await cancel();
    if (!settings.reminders) return;
    final now = DateTime.now();
    final offer = side == null || side == BreastSide.both
        ? ''
        : ' Start on the ${sideLabel(side).toLowerCase()} side.';
    final plan = <(int, DateTime, String, String)>[
      (
        _soonId,
        due.subtract(Duration(minutes: settings.remindBeforeMinutes)),
        'Feed coming up',
        '$childName’s next feed is due in ${settings.remindBeforeMinutes} minutes, at ${formatClock(due)}.$offer',
      ),
      (
        _dueId,
        due,
        'Time to feed $childName',
        'The next feed is due now.$offer',
      ),
      (
        _lateId,
        due.add(const Duration(minutes: 30)),
        'Feed is 30 minutes late',
        'Log the feed in Coo when you’re done, so the next reminder is right.',
      ),
    ];
    for (final (id, at, title, body) in plan) {
      if (!at.isAfter(now)) continue;
      await _plugin.zonedSchedule(
        id: id,
        // An exact moment in time; using UTC avoids needing the phone's time zone name.
        scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
        notificationDetails: _details,
        // Inexact keeps us clear of Android's exact-alarm permission; it fires within minutes.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: title,
        body: body,
      );
    }
  }

  @override
  Future<void> cancel() async {
    if (kIsWeb || !_ready) return;
    for (final id in [_soonId, _dueId, _lateId]) {
      await _plugin.cancel(id: id);
    }
  }
}
