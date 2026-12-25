import 'package:flutter/foundation.dart';

/// App-wide settings. Coo saves to the same Nestiy accounts as nestiy.com, My Grocery,
/// My Wallet and Smart Office, through the website's `/api`.
class AppConfig {
  AppConfig._();

  /// Website the API lives on. Override for testing with
  /// `--dart-define=NESTIY_SITE=http://10.0.2.2:8099`.
  static const String siteUrl = String.fromEnvironment(
    'NESTIY_SITE',
    defaultValue: 'https://www.nestiy.com',
  );

  static String get apiBase => '$siteUrl/api';

  static const String supportEmail = 'hello@nestiy.com';

  /// Sign in with Apple needs the "Sign In with Apple" capability on the com.nestiy.coo app ID.
  /// The TestFlight workflow turns this on only when the provisioning profile includes the
  /// capability. (nestiy.com already accepts Coo.)
  static const bool appleSignInReady = bool.fromEnvironment(
    'COO_APPLE_SIGN_IN',
    defaultValue: false,
  );

  /// Google sign-in works as in My Wallet: the app asks Google for a token addressed to the
  /// website's own client, which nestiy.com names in `auth.php?action=config`. Coo's own iOS and
  /// Android clients must be in that same Google Cloud project (NestiyWebPage, 599386397163).
  ///
  /// This is the iOS OAuth client for com.nestiy.coo ("Coo iOS", Dec 2026). It is also in
  /// ios/Runner/Info.plist, as GIDClientID and (reversed) as a URL scheme: change them together.
  static const String googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
    defaultValue: '599386397163-8c130vq42ua2lbu49saf7eoubt1nftio.apps.googleusercontent.com',
  );

  /// Android needs an Android OAuth client for com.nestiy.coo with the SHA-1 of the key the app is
  /// signed with (for Google Play: Play Console, App integrity, App signing key). The owner made it
  /// ("Coo Android", Dec 2026), so it works in installs from Google Play, not in the test APK from GitHub.
  static const bool googleAndroidReady = bool.fromEnvironment(
    'GOOGLE_ANDROID_READY',
    defaultValue: true,
  );

  /// Shows every sign-in button, for design previews only (they can't sign in on the web).
  static const bool previewAllSignIn = bool.fromEnvironment(
    'COO_PREVIEW',
    defaultValue: false,
  );

  static bool get isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get appleSignInAvailable =>
      previewAllSignIn || (isIOS && appleSignInReady);
  static bool get googleSignInAvailable =>
      previewAllSignIn ||
      (isIOS ? googleIosClientId.isNotEmpty : isAndroid && googleAndroidReady);

  /// Sent as `X-Nestiy-Device` so people can tell their signed-in devices apart.
  static String get deviceLabel => isIOS
      ? 'Coo for iPhone'
      : isAndroid
      ? 'Coo for Android'
      : 'Coo';
}
