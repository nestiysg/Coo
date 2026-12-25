import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show PlatformException;
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'api_client.dart';
import 'config.dart';

/// The Nestiy account, as nestiy.com describes it.
class NestiyUser {
  const NestiyUser({
    required this.id,
    required this.email,
    required this.name,
    required this.country,
  });

  final int id;
  final String email;
  final String name;

  /// ISO country code, or '' if the account has none yet.
  final String country;

  factory NestiyUser.fromJson(Map<String, dynamic> j) => NestiyUser(
    id: (j['id'] as num).toInt(),
    email: (j['email'] as String?) ?? '',
    name: (j['name'] as String?) ?? '',
    country: (j['country'] as String?) ?? '',
  );
}

/// Where the sign-in token is kept between launches (the phone's keychain).
abstract class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> delete();
}

class SecureTokenStore implements TokenStore {
  static const _key = 'coo_nestiy_token';
  final _storage = const FlutterSecureStorage();

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String token) async {
    try {
      await _storage.write(key: _key, value: token);
    } catch (_) {
      // Keychain unavailable: stay signed in for this run only.
    }
  }

  @override
  Future<void> delete() async {
    try {
      await _storage.delete(key: _key);
    } catch (_) {}
  }
}

/// The signed-in Nestiy account (same accounts as nestiy.com, My Grocery, My Wallet and
/// Smart Office). Sign-in goes through the website's `api/auth.php`, which returns a token.
/// Same steps as My Wallet's AuthService.
class AuthService extends ChangeNotifier {
  AuthService(this.api, {TokenStore? tokens})
    : _tokens = tokens ?? SecureTokenStore() {
    api.onUnauthorized = _onUnauthorized;
  }

  final ApiClient api;
  final TokenStore _tokens;

  NestiyUser? _user;
  NestiyUser? get user => _user;
  bool get signedIn => _user != null;

  /// Set while the saved sign-in is being checked at start-up.
  bool restoring = false;

  GoogleSignIn? _google;
  bool _checkingSession = false;

  /* ---------------- start-up ---------------- */

  /// Restores the saved sign-in, if the server still accepts it.
  Future<void> restore() async {
    final saved = await _tokens.read();
    if (saved == null) return;
    api.token = saved;
    restoring = true;
    notifyListeners();
    try {
      final res = await api.get('auth', 'me');
      final u = res['user'];
      if (u is Map) {
        _user = NestiyUser.fromJson(u.cast<String, dynamic>());
      } else {
        await _clear();
      }
    } on ApiException catch (e) {
      // Offline: keep the token and assume the account; saving retries later.
      if (!e.offline) await _clear();
    } finally {
      restoring = false;
      notifyListeners();
    }
  }

  /* ---------------- signing in ---------------- */

  Future<void> login(String email, String password) async {
    final res = await api.post('auth', 'login', {
      'email': email.trim().toLowerCase(),
      'password': password,
    });
    await _finish(res);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String country,
  }) async {
    final res = await api.post('auth', 'register', {
      'email': email.trim().toLowerCase(),
      'password': password,
      'country': country,
    });
    await _finish(res);
    if (name.trim().isNotEmpty) {
      try {
        await updateName(name.trim());
      } catch (_) {
        // The account exists; the name can be set later.
      }
    }
  }

  /// Returns false if the person closed the Google sheet.
  Future<bool> signInWithGoogle({String? country}) async {
    final google = await _googleClient();
    await google.signOut().catchError(
      (_) => null,
    ); // always show the account picker
    final account = await google.signIn();
    if (account == null) return false;
    final idToken = (await account.authentication).idToken;
    if (idToken == null) {
      throw ApiException(
        'Google did not return a sign-in token. Please try again.',
      );
    }
    final res = await api.post('auth', 'google', {
      'credential': idToken,
      'country': ?country,
    });
    await _finish(res);
    return true;
  }

  // The token is addressed to the website's own Google client; the website says which one it is.
  Future<GoogleSignIn> _googleClient() async {
    if (_google != null) return _google!;
    final cfg = await api.get('auth', 'config');
    final serverClientId = (cfg['googleClientId'] as String?) ?? '';
    if (serverClientId.isEmpty) {
      throw ApiException(
        'Google sign-in is not set up on the Nestiy website yet.',
      );
    }
    return _google = GoogleSignIn(
      scopes: const ['email', 'profile'],
      clientId: AppConfig.isIOS ? AppConfig.googleIosClientId : null,
      serverClientId: serverClientId,
    );
  }

  /// Returns false if the person closed the Apple sheet.
  Future<bool> signInWithApple({String? country}) async {
    final rawNonce = _nonce();
    AuthorizationCredentialAppleID cred;
    try {
      cred = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: sha256.convert(utf8.encode(rawNonce)).toString(),
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return false;
      rethrow;
    }
    final token = cred.identityToken;
    if (token == null) {
      throw ApiException(
        'Apple did not return a sign-in token. Please try again.',
      );
    }
    // Apple shares the name only the first time someone signs in to the app.
    final name = [
      cred.givenName,
      cred.familyName,
    ].whereType<String>().join(' ').trim();
    final res = await api.post('auth', 'apple', {
      'identityToken': token,
      'name': name,
      'nonce': rawNonce,
      'country': ?country,
    });
    await _finish(res);
    return true;
  }

  /// Emails a link to choose a new password.
  Future<String> forgotPassword(String email) async {
    final res = await api.post('auth', 'forgot_password', {
      'email': email.trim().toLowerCase(),
    });
    return (res['message'] as String?) ?? 'Please check your inbox.';
  }

  /* ---------------- the account ---------------- */

  Future<void> updateName(String name) async =>
      _setUser(await api.post('auth', 'update_name', {'name': name}));

  Future<void> updateCountry(String country) async =>
      _setUser(await api.post('auth', 'update_country', {'country': country}));

  Future<void> logout() async {
    try {
      await api.post('auth', 'logout');
    } catch (_) {
      // Signing out on this phone is what matters.
    }
    await _google?.signOut().catchError((_) => null);
    await _clear();
  }

  /// Permanently deletes the account and everything saved in it, on every Nestiy product.
  /// A password isn't needed for accounts that sign in with Google or Apple.
  Future<void> deleteAccount({String? password}) async {
    await api.post('auth', 'delete_account', {
      'confirm': 'DELETE',
      if (password != null && password.isNotEmpty) 'password': password,
    });
    await _google?.signOut().catchError((_) => null);
    await _clear();
  }

  /* ---------------- helpers ---------------- */

  Future<void> _finish(Map<String, dynamic> res) async {
    final t = res['token'] as String?;
    if (t == null) {
      throw ApiException(
        'Sign-in failed: the server did not return a token. Please try again later.',
      );
    }
    api.token = t;
    await _tokens.write(t);
    _setUser(res);
  }

  void _setUser(Map<String, dynamic> res) {
    final u = res['user'];
    if (u is Map) {
      _user = NestiyUser.fromJson(u.cast<String, dynamic>());
      notifyListeners();
    }
  }

  Future<void> _clear() async {
    api.token = null;
    _user = null;
    await _tokens.delete();
    notifyListeners();
  }

  // A 401 can also mean "wrong password", so ask the server whether the sign-in itself has
  // ended before signing out.
  Future<void> _onUnauthorized() async {
    if (_checkingSession || api.token == null) return;
    _checkingSession = true;
    try {
      final res = await api.get('auth', 'me');
      if (res['user'] == null) await _clear();
    } catch (_) {
      // Leave things as they are; the next request will tell.
    } finally {
      _checkingSession = false;
    }
  }

  String _nonce([int length = 32]) {
    const chars =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final r = Random.secure();
    return List.generate(length, (_) => chars[r.nextInt(chars.length)]).join();
  }
}

/// What to show when Google sign-in fails, with Google's own number so it can be traced
/// (10 = the package name or SHA-1 of the Android OAuth client doesn't match the app).
String googleErrorText(PlatformException e) {
  // Release builds shorten Google's class name ("c2: 10: "), so look for the number after any name.
  final m = RegExp(r'(?:^|\s|:)\s*(\d{1,5})\s*:')
      .firstMatch('${e.message ?? ''} ${e.details ?? ''}');
  final code = m?.group(1);
  if (e.code == 'network_error' || code == '7') {
    return 'No connection to Google. Check your internet and try again.';
  }
  return 'Google sign-in didn’t work (code ${code ?? e.code}). Please try again.';
}
