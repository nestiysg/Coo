// Coo's real screens with the sample family, for the App Store and Google Play.
//
//   STORE_SHOTS=store/raw flutter test test/store_screenshots_test.dart && python3 store/frame.py
//
// Writes store/raw/<device>/NN-name.png; store/frame.py adds the captions and the status bar.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:coo/services/theme_controller.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'app_test.dart' show openSample, pumpApp, tapTab, tapText;

final _out = Platform.environment['STORE_SHOTS'];

/// (folder, logical size, pixel ratio, top and bottom safe area)
const _devices = [
  ('iphone', Size(402, 874), 3.0, 62.0, 34.0), // 6.3": 1206 x 2622
  ('iphone-large', Size(440, 956), 3.0, 62.0, 34.0), // 6.9": 1320 x 2868
  ('ipad', Size(1032, 1376), 2.0, 32.0, 20.0), // 13": 2064 x 2752
  ('android', Size(400, 800), 2.7, 28.0, 16.0), // Google Play: 1080 x 2160
];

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

void main() {
  setUpAll(_loadFonts);

  for (final (device, size, ratio, top, bottom) in _devices) {
    Future<void> shot(WidgetTester tester, String name) async {
      await tester.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
      await tester.runAsync(() async {
        // The root layer is already in the device's own pixels.
        final image = await layer.toImage(
          Offset.zero & tester.view.physicalSize,
        );
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$_out/$device/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    void useDevice(WidgetTester tester) {
      tester.view.devicePixelRatio = ratio;
      tester.view.physicalSize = size * ratio;
      tester.view.padding = FakeViewPadding(
        top: top * ratio,
        bottom: bottom * ratio,
      );
      tester.view.viewPadding = tester.view.padding;
    }

    Future<void> skipAccount(WidgetTester tester) async {
      if (find.text('Not now').evaluate().isNotEmpty) {
        await tapText(tester, 'Not now');
      }
    }

    testWidgets('store: $device', (tester) async {
      final app = await pumpApp(tester);
      useDevice(tester);
      await tester.pumpAndSettle();
      await shot(tester, '07-welcome');

      await openSample(tester, born: true);
      await skipAccount(tester);
      await shot(tester, '01-journey');
      await tester.tap(find.textContaining('Due by').hitTestable().first);
      await tester.pumpAndSettle();
      await shot(tester, '03-step');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tapTab(tester, 'Baby');
      await shot(tester, '02-feeding');
      await tapTab(tester, 'Vault');
      await shot(tester, '04-vault');
      await tapTab(tester, 'Calendar');
      await shot(tester, '05-calendar');

      await tapTab(tester, 'Baby');
      await tester.drag(find.text('Today').first, const Offset(0, -1600));
      await tester.pumpAndSettle();
      await shot(tester, '06-growth');
      app.theme.setMode(CooThemeMode.light);
    }, skip: _out == null);

    testWidgets('store: $device, dark', (tester) async {
      await pumpApp(tester, phone: Brightness.dark);
      useDevice(tester);
      await tester.pumpAndSettle();
      await openSample(tester, born: true);
      await skipAccount(tester);
      await tapTab(tester, 'Baby');
      await shot(tester, '08-dark');
    }, skip: _out == null);
  }
}
