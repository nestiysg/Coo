import 'package:coo/app.dart';
import 'package:coo/data/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const today = '2026-11-14';

Future<CooStore> pumpApp(WidgetTester tester, {Map<String, Object> saved = const {}}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  final store = CooStore(prefs, clock: () => today);
  await tester.pumpWidget(ChangeNotifierProvider.value(value: store, child: const CooApp()));
  await tester.pumpAndSettle();
  return store;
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

void main() {
  testWidgets('onboarding: expecting via due date opens the pregnancy journey', (tester) async {
    final store = await pumpApp(tester);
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

    expect(store.profile!.parentNames, ['Sam']);
    expect(store.profile!.childName, 'Bean');
    expect(store.profile!.dueDate, isNotNull);
    expect(find.text('Bean’s journey'), findsOneWidget);
    expect(find.text('This week’s steps'), findsOneWidget);
  });

  testWidgets('sample family: tick every task to complete a step, then schedule it', (tester) async {
    final store = await pumpApp(tester);
    await tapText(tester, 'Explore with a sample family');
    expect(find.text('Pip’s journey'), findsOneWidget);
    expect(find.textContaining('Week 24'), findsOneWidget);

    await tapText(tester, 'Glucose screening test');
    expect(find.text('2 of 4 tasks done'), findsOneWidget); // sticky bottom bar
    await scrollTo(tester, 'Your checklist');

    await scrollTo(tester, 'Book the appointment');
    await tapText(tester, 'Book the appointment');
    await scrollTo(tester, 'Save the result to the Vault');
    await tapText(tester, 'Save the result to the Vault');
    expect(store.progressFor('preg-glucose').done, isTrue);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Mark not done'), findsOneWidget);

    // Reopen it.
    await tapText(tester, 'Mark not done');
    expect(store.progressFor('preg-glucose').done, isFalse);
  });

  testWidgets('vault: growth records need a measurement and accept a comma decimal', (tester) async {
    final store = await pumpApp(tester);
    await tapText(tester, 'Explore with a sample family');
    await tapText(tester, 'Vault');
    expect(find.textContaining('6 records saved'), findsOneWidget);

    await tester.tap(find.byTooltip('Add a record'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Growth');
    await tapText(tester, 'Save to Vault');
    expect(find.text('Add at least one measurement'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, '8.6'), '4,1');
    await tapText(tester, 'Save to Vault');
    expect(store.records.first.weightKg, 4.1);
    expect(find.textContaining('7 records saved'), findsOneWidget);
  });

  testWidgets('family: adding the birth date switches the journey to newborn steps', (tester) async {
    final store = await pumpApp(tester);
    await tapText(tester, 'Explore with a sample family');
    await tapText(tester, 'Family');
    await tapText(tester, 'Choose a date');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Welcome our baby');
    expect(store.profile!.birthDate, today);

    await tapText(tester, 'Journey');
    expect(find.textContaining('Baby ·'), findsOneWidget);
    expect(find.text('Newborn screening and hearing test'), findsWidgets);
  });

  testWidgets('saved data is restored on the next launch', (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Explore with a sample family');
    final saved = (await SharedPreferences.getInstance()).getString(CooStore.storageKey)!;

    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, saved: {CooStore.storageKey: saved});
    expect(find.text('Pip’s journey'), findsOneWidget);
  });

  testWidgets('corrupt saved data falls back to onboarding instead of crashing', (tester) async {
    await pumpApp(tester, saved: {CooStore.storageKey: '{not json'});
    expect(find.text('Start our journey'), findsOneWidget);
  });
}
