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

  /// Sign in with Apple needs the "Sign In with Apple" capability on the com.nestiy.coo app ID,
  /// and com.nestiy.coo in the website's apple_client_ids. The TestFlight workflow turns this on
  /// only when the provisioning profile includes the capability.
  static const bool appleSignInReady = bool.fromEnvironment(
    'COO_APPLE_SIGN_IN',
    defaultValue: false,
  );

  /// Google sign-in: the Android "web" client shared with My Grocery and My Wallet
  /// (nestiy.com accepts its tokens: google_app_client_ids in the website's config.php).
  static const String googleServerClientId =
      '482392428890-n358j9emt3chvd4n9emi4vdmf3viubie.apps.googleusercontent.com';

  /// The iOS OAuth client for com.nestiy.coo (Google Cloud Console, same project).
  /// Until it exists, the Google button is hidden on iPhone. When adding it, also add its
  /// reversed ID as a URL scheme in ios/Runner/Info.plist.
  static const String googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
    defaultValue: '',
  );

  /// Android needs an Android OAuth client for com.nestiy.coo with the signing key's SHA-1.
  static const bool googleAndroidReady = bool.fromEnvironment(
    'GOOGLE_ANDROID_READY',
    defaultValue: false,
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
