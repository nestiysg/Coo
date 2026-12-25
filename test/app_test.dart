import 'dart:typed_data';

import 'package:coo/app.dart';
import 'package:coo/data/models.dart';
import 'package:coo/data/store.dart';
import 'package:coo/main.dart';
import 'package:coo/theme.dart';
import 'package:coo/services/api_client.dart';
import 'package:coo/services/auth_service.dart';
import 'package:coo/services/feed_reminders.dart';
import 'package:coo/services/reminder_controller.dart';
import 'package:coo/services/sync_service.dart';
import 'package:coo/services/theme_controller.dart';
import 'package:coo/widgets/live_clock.dart';
import 'package:coo/widgets/nestiy.dart';
import 'package:coo/widgets/tab_bar.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart' show OffsetLayer;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_nestiy.dart';

const today = '2026-11-14';
final now = DateTime(2026, 11, 14, 10, 0);

class TestApp {
  TestApp(
    this.store,
    this.auth,
    this.sync,
    this.server,
    this.reminders,
    this.theme,
  );
  final CooStore store;
  final AuthService auth;
  final SyncService sync;
  final FakeNestiy server;
  final NoFeedReminders reminders;
  final ThemeController theme;
}

Future<TestApp> pumpApp(
  WidgetTester tester, {
  Brightness phone = Brightness.light,
  Map<String, Object> saved = const {},
  FakeNestiy? server,
}) async {
  cooLiveClock = false;
  cooMotion = false;
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  final store = CooStore(prefs, clock: () => today, now: () => now);
  final fake = server ?? FakeNestiy();
  final api = ApiClient(httpClient: fake.client);
  final auth = AuthService(api, tokens: MemoryTokenStore());
  final sync = SyncService(
    store: store,
    auth: auth,
    api: api,
    prefs: prefs,
    debounce: const Duration(milliseconds: 10),
  );
  final reminders = NoFeedReminders();
  final theme = ThemeController(prefs, platformBrightness: () => phone);
  addTearDown(theme.dispose);
  final controller = ReminderController(store, reminders);
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    CooProviders(
      store: store,
      auth: auth,
      sync: sync,
      reminders: reminders,
      theme: theme,
      child: const CooApp(),
    ),
  );
  await tester.pumpAndSettle();
  return TestApp(store, auth, sync, fake, reminders, theme);
}

Future<void> tapText(WidgetTester tester, String text) async {
  // Other tabs stay alive offstage, so only look at what's actually on screen.
  // Centre it, so pinned headers can't cover it.
  final all = find.text(text);
  final element = all.evaluate().firstWhere(
    (e) => find.text(text).hitTestable().evaluate().contains(e),
    orElse: () => all.evaluate().first,
  );
  await Scrollable.ensureVisible(element, alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(all.hitTestable().first);
  await tester.pumpAndSettle();
}

/// Scrolls the visible list until [text] has been built and is on screen.
Future<void> scrollTo(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(
    find.text(text),
    200,
    scrollable: find.byType(Scrollable).hitTestable().first,
  );
  await tester.pumpAndSettle();
}

/// Taps a tab in the bottom navigation bar.
Future<void> tapTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(CooTabBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

Future<void> openSample(WidgetTester tester, {bool born = false}) async {
  await tapText(tester, 'Explore with a sample family');
  await tapText(tester, born ? 'With a newborn' : 'Expecting');
}

void main() {
  testWidgets(
    'onboarding: expecting via due date, with country, then the account question',
    (tester) async {
      final app = await pumpApp(tester);
      expect(find.text('Start our journey'), findsOneWidget);

      await tapText(tester, 'Start our journey');
      await tester.enterText(find.byType(TextField).first, 'Sam');
      await tester.pump();
      await tapText(tester, 'Continue');

      await tapText(tester, 'We’re expecting');
      await tapText(tester, 'Continue');

      // "Open our journey" stays disabled until a date is picked.
      final open = find.widgetWithText(FilledButton, 'Open our journey');
      expect(tester.widget<FilledButton>(open).onPressed, isNull);

      await tapText(tester, 'Choose a date');
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Bean');
      await tapText(tester, 'Open our journey');

      expect(app.store.profile!.parentNames, ['Sam']);
      expect(app.store.profile!.childName, 'Bean');
      expect(app.store.profile!.dueDate, isNotNull);
      expect(
        app.store.profile!.country,
        isNotNull,
        reason: 'defaults to the phone’s region',
      );

      // Coo asks once to save the journey to a Nestiy account.
      expect(find.text('Keep Bean’s journey safe'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(
        find.text('Not now').hitTestable(),
        findsOneWidget,
        reason: 'in sight without scrolling',
      );
      await tapText(tester, 'Not now');
      expect(find.text('Bean’s journey'), findsOneWidget);
      expect(find.text('This week’s steps'), findsOneWidget);
    },
  );

  testWidgets(
    'sample family: own task in a step, tick every task to complete it',
    (tester) async {
      final app = await pumpApp(tester);
      await openSample(tester);
      expect(find.text('Pip’s journey'), findsOneWidget);
      expect(find.textContaining('Week 24'), findsOneWidget);

      await tapText(tester, 'Glucose screening test');
      expect(
        find.text('2 of 5 tasks done'),
        findsOneWidget,
      ); // 4 built in + the sample's own task
      await scrollTo(tester, 'Add your own task');
      await tester.enterText(
        find.widgetWithText(TextField, 'Add your own task'),
        'Pack snacks for after',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('2 of 6 tasks done'), findsOneWidget);

      for (final t in [
        'Book the appointment',
        'Save the result to the Vault',
        'Ask Bo to drive me there',
        'Pack snacks for after',
      ]) {
        await scrollTo(tester, t);
        await tapText(tester, t);
      }
      expect(app.store.progressFor('preg-glucose').done, isTrue);
      expect(find.text('Completed'), findsOneWidget);

      await tapText(tester, 'Mark not done');
      expect(app.store.progressFor('preg-glucose').done, isFalse);
    },
  );

  testWidgets('own step: add one, it shows in the Journey and Calendar', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    await openSample(tester);
    await scrollTo(tester, 'Add your own step');
    await tapText(tester, 'Add your own step');
    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Hospital maternity tour'),
      'Buy a pram',
    );
    await tapText(tester, 'Choose a date');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Add step');
    expect(app.store.customSteps.map((c) => c.title), contains('Buy a pram'));

    await tapTab(tester, 'Calendar');
    expect(find.text('Buy a pram'), findsOneWidget);
  });

  testWidgets(
    'baby tab: start a feed, stop it, bottle feed, reminders follow',
    (tester) async {
      final app = await pumpApp(tester);
      await openSample(tester, born: true);
      expect(
        find.textContaining('Next feed'),
        findsWidgets,
      ); // strip on the Journey

      await tapTab(tester, 'Baby');
      expect(
        find.text('Offer the right side first'),
        findsOneWidget,
      ); // last sample feed was left
      final before = app.store.feeds.length;

      await tester.tap(
        find.bySemanticsLabel('Start feeding on the right side'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Feeding now · Right'), findsOneWidget);
      await tapText(tester, 'Stop & save');
      expect(app.store.feeds.length, before + 1);
      expect(app.store.feeds.first.side, BreastSide.right);
      expect(app.reminders.scheduled, isNotEmpty);

      await tester.tap(find.bySemanticsLabel('Log a bottle feed'));
      await tester.pumpAndSettle();
      await tapText(tester, '120 ml');
      await tapText(tester, 'Save feed');
      expect(app.store.feeds.first.amountMl, 120);
      // The next feed is counted from the newest feed.
      expect(
        app.reminders.scheduled.single,
        now.add(
          Duration(minutes: app.store.feedSettings.intervalMinutes ?? 180),
        ),
      );
    },
  );

  testWidgets('baby tab: add weight and height', (tester) async {
    final app = await pumpApp(tester);
    await openSample(tester, born: true);
    await tapTab(tester, 'Baby');
    await scrollTo(tester, 'Add weight & height');
    await tapText(tester, 'Add weight & height');
    await tester.enterText(find.widgetWithText(TextField, '4.9'), '5,1');
    await tester.enterText(find.widgetWithText(TextField, '57'), '58');
    await tapText(tester, 'Save');
    final latest = app.store.records.first;
    expect((latest.weightKg, latest.heightCm), (5.1, 58.0));
  });

  testWidgets('account: create one, the journey is saved to it', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    await openSample(tester);
    await tapTab(tester, 'Family');
    await scrollTo(tester, 'Sign in or create an account');
    await tapText(tester, 'Sign in or create an account');
    await tapText(tester, 'Create an account with email');
    await tester.enterText(
      find.widgetWithText(TextField, 'you@example.com'),
      'nesti@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'At least 8 characters'),
      'Sunny-Nest-2026',
    );
    await scrollTo(tester, 'Create account');
    await tapText(tester, 'Create account');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(app.auth.signedIn, isTrue);
    expect(app.server.clientHeaders, contains('coo-app'));
    expect(app.server.cooData?['profile']?['childName'], 'Pip');
    expect(
      app.server.users['nesti@example.com']!['country'],
      'SG',
      reason: 'the sample family is in Singapore',
    );
    expect(find.textContaining('Saved to your account'), findsOneWidget);
  });

  testWidgets(
    'vault: growth records need a measurement and accept a comma decimal',
    (tester) async {
      final app = await pumpApp(tester);
      await openSample(tester);
      await tapTab(tester, 'Vault');
      expect(find.textContaining('6 records saved'), findsOneWidget);

      await tester.tap(find.byTooltip('Add a record'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Growth');
      await tapText(tester, 'Save to Vault');
      expect(find.text('Add at least one measurement'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, '8.6'), '4,1');
      await tapText(tester, 'Save to Vault');
      expect(app.store.records.first.weightKg, 4.1);
      expect(find.textContaining('7 records saved'), findsOneWidget);
    },
  );

  testWidgets(
    'family: adding the birth date switches the journey to newborn steps',
    (tester) async {
      final app = await pumpApp(tester);
      await openSample(tester);
      await tapTab(tester, 'Family');
      await tapText(tester, 'Choose a date');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Welcome our baby');
      expect(app.store.profile!.birthDate, today);

      await tapTab(tester, 'Journey');
      expect(find.textContaining('Baby ·'), findsOneWidget);
      expect(find.text('Newborn screening and hearing test'), findsWidgets);
    },
  );

  testWidgets('saved data is restored on the next launch', (tester) async {
    await pumpApp(tester);
    await openSample(tester);
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(CooStore.storageKey)!;

    await tester.pumpWidget(const SizedBox());
    await pumpApp(
      tester,
      saved: {CooStore.storageKey: saved, 'coo-account-asked': true},
    );
    expect(find.text('Pip’s journey'), findsOneWidget);
  });

  testWidgets(
    'dark theme: follows a dark phone, every main screen draws, Family switches it',
    (tester) async {
      final app = await pumpApp(tester, phone: Brightness.dark);
      expect(CooTheme.isDark, isTrue);
      expect(find.text('Start our journey'), findsOneWidget);
      await openSample(tester, born: true);
      for (final tab in ['Journey', 'Baby', 'Vault', 'Calendar', 'Family']) {
        await tapTab(tester, tab);
        expect(tester.takeException(), isNull, reason: tab);
      }
      await scrollTo(tester, 'Appearance');
      expect(
        Theme.of(tester.element(find.text('Appearance')))
            .scaffoldBackgroundColor,
        CooPalette.dark.page,
      );

      await tapText(tester, 'Light');
      expect(app.theme.mode, CooThemeMode.light);
      expect(CooTheme.isDark, isFalse);
      expect(
        Theme.of(tester.element(find.text('Appearance')))
            .scaffoldBackgroundColor,
        CooPalette.light.page,
      );

      await tapText(tester, 'Auto');
      expect(CooTheme.isDark, isTrue, reason: 'the phone is in dark mode');
    },
  );

  // Pinned headers and painters decide for themselves when to redraw, so they can keep the old
  // colours: every tab must look the same after a switch as when opened in that theme.
  testWidgets('switching the theme recolours every tab completely', (
    tester,
  ) async {
    Future<List<Uint8List>> shots(CooThemeMode start, CooThemeMode end) async {
      final app = await pumpApp(tester);
      app.theme.setMode(start);
      await tester.pumpAndSettle();
      await openSample(tester, born: true);
      final out = <Uint8List>[];
      for (final tab in ['Journey', 'Baby', 'Vault', 'Calendar', 'Family']) {
        await tapTab(tester, tab);
        app.theme.setMode(start);
        await tester.pumpAndSettle();
        app.theme.setMode(end);
        await tester.pumpAndSettle();
        final view = tester.binding.renderViews.first;
        out.add(
          (await tester.runAsync(() async {
            final image = await (view.debugLayer! as OffsetLayer).toImage(
              Offset.zero & tester.view.physicalSize,
              pixelRatio: 1 / 3,
            );
            final data = await image.toByteData();
            image.dispose();
            return data!.buffer.asUint8List();
          }))!,
        );
      }
      await tester.pumpWidget(const SizedBox());
      return out;
    }

    for (final (from, to) in [
      (CooThemeMode.light, CooThemeMode.dark),
      (CooThemeMode.dark, CooThemeMode.light),
    ]) {
      final fresh = await shots(to, to);
      final switched = await shots(from, to);
      for (var i = 0; i < fresh.length; i++) {
        expect(
          listEquals(switched[i], fresh[i]),
          isTrue,
          reason: 'tab ${i + 1}, ${from.name} to ${to.name}',
        );
      }
    }
  });

  testWidgets('auto: changes when the phone switches while Coo is open', (
    tester,
  ) async {
    var phone = Brightness.light;
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final theme = ThemeController(prefs, platformBrightness: () => phone);
    addTearDown(theme.dispose);
    expect(CooTheme.isDark, isFalse);
    phone = Brightness.dark;
    theme.didChangePlatformBrightness();
    expect(CooTheme.isDark, isTrue);
    theme.setMode(CooThemeMode.light);
    expect(CooTheme.isDark, isFalse);
    expect(
      prefs.getString('coo-theme'),
      'light',
      reason: 'the choice is remembered',
    );
  });

  testWidgets(
    'corrupt saved data falls back to onboarding instead of crashing',
    (tester) async {
      await pumpApp(tester, saved: {CooStore.storageKey: '{not json'});
      expect(find.text('Start our journey'), findsOneWidget);
    },
  );
}
