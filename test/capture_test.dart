// Renders Coo's main screens to PNG files for design reviews (light and dark).
// Runs only when asked: COO_CAPTURE=<out dir> flutter test test/capture_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'app_test.dart' show pumpApp, tapText, tapTab, openSample, scrollTo;

final _out = Platform.environment['COO_CAPTURE'];

Future<void> _loadFonts() async {
  final jakarta = FontLoader('PlusJakartaSans');
  for (final w in [
    '400Regular',
    '500Medium',
    '600SemiBold',
    '700Bold',
    '800ExtraBold',
  ]) {
    final bytes = File('assets/fonts/PlusJakartaSans_$w.ttf').readAsBytesSync();
    jakarta.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await jakarta.load();
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    await (FontLoader(
          'MaterialIcons',
        )..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync()))))
        .load();
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  // Let pictures decode, then draw a frame.
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await tester.pumpAndSettle();
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  // The root layer is in physical pixels (3x); save at 2x.
  await tester.runAsync(() async {
    final image = await layer.toImage(
      Offset.zero & tester.view.physicalSize,
      pixelRatio: 2 / tester.view.devicePixelRatio,
    );
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_out/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_loadFonts);

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    final phone = dark ? Brightness.dark : Brightness.light;

    testWidgets('capture $mode', (tester) async {
      await pumpApp(tester, phone: phone);
      await _shot(tester, '1-welcome-$mode');

      await openSample(tester);
      if (find.text('Not now').evaluate().isNotEmpty) {
        await tapText(tester, 'Not now');
      }
      await _shot(tester, '2-journey-$mode');

      await tester.tap(find.textContaining('Due by').hitTestable().first);
      await tester.pumpAndSettle();
      await _shot(tester, '3-step-$mode');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tapTab(tester, 'Vault');
      await _shot(tester, '4-vault-$mode');
      await tapTab(tester, 'Family');
      await _shot(tester, '5-family-$mode');
      await scrollTo(tester, 'Terms of Use');
      await _shot(tester, '9-privacy-$mode');
      await tapText(tester, 'See the health sources');
      await _shot(tester, '10-sources-$mode');
    }, skip: _out == null);

    testWidgets('capture account question $mode', (tester) async {
      await pumpApp(tester, phone: phone);
      await tapText(tester, 'Start our journey');
      await tester.enterText(find.byType(TextField).first, 'Sam');
      await tester.pump();
      await tapText(tester, 'Continue');
      await tapText(tester, 'We’re expecting');
      await tapText(tester, 'Continue');
      await tapText(tester, 'Choose a date');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Open our journey');
      await _shot(tester, '11-account-$mode');
    }, skip: _out == null);

    testWidgets('capture baby $mode', (tester) async {
      final app = await pumpApp(tester, phone: phone);
      await openSample(tester, born: true);
      if (find.text('Not now').evaluate().isNotEmpty) {
        await tapText(tester, 'Not now');
      }
      await _shot(tester, '6-journey-baby-$mode');
      await tapTab(tester, 'Baby');
      await _shot(tester, '7-baby-$mode');
      // A family that is behind: overdue badges, long titles.
      app.store.updateProfile((p) => p.copyWith(birthDate: '2026-08-10'));
      await tapTab(tester, 'Journey');
      await tester.drag(find.text('This week’s steps'), const Offset(0, -220));
      await tester.pumpAndSettle();
      await _shot(tester, '8-journey-overdue-$mode');
    }, skip: _out == null);
  }
}
