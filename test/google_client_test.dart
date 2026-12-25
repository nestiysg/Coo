import 'dart:io';

import 'package:coo/services/auth_service.dart';
import 'package:coo/services/config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// On iPhone, Google returns to the app through a URL scheme made from the client ID. If the two
/// differ, the app crashes when the Google button is tapped.
void main() {
  test('the iPhone app is set up for the Google client Coo uses', () {
    const id = AppConfig.googleIosClientId;
    const suffix = '.apps.googleusercontent.com';
    expect(id, endsWith(suffix));
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist, contains('<string>$id</string>'));
    final reversed = id.substring(0, id.length - suffix.length);
    expect(
      plist,
      contains('<string>com.googleusercontent.apps.$reversed</string>'),
    );
  });

  test('Android and iPhone both offer Google', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final p in [TargetPlatform.android, TargetPlatform.iOS]) {
      debugDefaultTargetPlatformOverride = p;
      expect(AppConfig.googleSignInAvailable, isTrue, reason: '$p');
    }
  });

  test('a failed Google sign-in shows Google’s number', () {
    expect(
      googleErrorText(
        PlatformException(code: 'sign_in_failed', message: 'c2: 10: '),
      ),
      contains('code 10'),
    );
    expect(
      googleErrorText(PlatformException(code: 'network_error')),
      contains('No connection'),
    );
  });
}
