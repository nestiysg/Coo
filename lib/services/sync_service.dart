import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/store.dart';
import 'api_client.dart';
import 'auth_service.dart';

enum SyncState { off, syncing, saved, offline, error }

/// Keeps the family's Coo journey saved to their Nestiy account (website `api/coo.php`).
///
/// The phone is always the working copy: every change is saved on the phone first, then sent
/// to nestiy.com a moment later. If another phone saved in between, the server refuses the
/// save with the newer copy ("conflict"); both copies are merged ([mergeDocs]) and saved again.
class SyncService extends ChangeNotifier {
  SyncService({
    required this.store,
    required this.auth,
    required this.api,
    required this.prefs,
    this.debounce = const Duration(seconds: 2),
  }) {
    store.onLocalChange = _onLocalChange;
    auth.addListener(_onAuthChanged);
    _wasSignedIn = auth.signedIn;
  }

  final CooStore store;
  final AuthService auth;
  final ApiClient api;
  final SharedPreferences prefs;
  final Duration debounce;

  SyncState _state = SyncState.off;
  SyncState get state => _state;
  String? lastError;
  DateTime? lastSavedAt;

  Timer? _timer;
  bool _busy = false;
  bool _again = false;
  bool _wasSignedIn = false;

  String get _baseKey => 'coo-sync-base-${auth.user?.id ?? 0}';
  String get _dirtyKey => 'coo-sync-dirty-${auth.user?.id ?? 0}';
  int get _base => prefs.getInt(_baseKey) ?? 0;
  set _base(int v) => prefs.setInt(_baseKey, v);
  bool get _dirty => prefs.getBool(_dirtyKey) ?? false;
  set _dirty(bool v) => prefs.setBool(_dirtyKey, v);

  /// True when this phone has changes that haven't reached the account yet.
  bool get hasPending => auth.signedIn && _dirty;

  void _set(SyncState s, [String? error]) {
    _state = s;
    lastError = error;
    notifyListeners();
  }

  void _onAuthChanged() {
    final now = auth.signedIn;
    if (now && !_wasSignedIn) {
      _wasSignedIn = true;
      unawaited(connect());
    } else if (!now && _wasSignedIn) {
      _wasSignedIn = false;
      _timer?.cancel();
      _set(SyncState.off);
    }
  }

  void _onLocalChange() {
    if (!auth.signedIn) return;
    _dirty = true;
    _timer?.cancel();
    _timer = Timer(debounce, () => unawaited(push()));
  }

  /// Called after signing in (and at start-up when already signed in): loads the account's
  /// journey and joins it with this phone's.
  Future<void> connect() async {
    if (!auth.signedIn) return;
    _set(SyncState.syncing);
    _matchCountry();
    try {
      final res = await api.get('coo', 'get');
      final remote = res['data'];
      final remoteAt = (res['updatedAt'] as num?)?.toInt() ?? 0;
      if (remote is Map) {
        final doc = remote.cast<String, Object?>();
        if (store.isEmpty) {
          store.applyDoc(doc);
          _base = remoteAt;
          _dirty = false;
          _matchCountry();
          _set(SyncState.saved);
          lastSavedAt = DateTime.now();
          return;
        }
        if (remoteAt != _base || _base == 0) {
          // Both sides have a journey: join them, keeping this phone's latest edits.
          store.applyDoc(mergeDocs(store.toDoc(), doc));
          _base = remoteAt;
          _dirty = true;
        }
      } else {
        _base = 0;
        if (!store.isEmpty) _dirty = true;
      }
      if (_dirty) {
        await push();
      } else {
        _set(SyncState.saved);
      }
    } on ApiException catch (e) {
      _set(e.offline ? SyncState.offline : SyncState.error, e.message);
    }
  }

  /// Sends this phone's journey to the account.
  Future<void> push() async {
    if (!auth.signedIn || store.isEmpty) return;
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    _set(SyncState.syncing);
    try {
      for (var attempt = 0; attempt < 3; attempt++) {
        try {
          final res = await api.post('coo', 'save', {
            'data': store.toDoc(),
            'baseUpdatedAt': _base,
          });
          _base = (res['updatedAt'] as num).toInt();
          _dirty = false;
          lastSavedAt = DateTime.now();
          _set(SyncState.saved);
          break;
        } on ApiException catch (e) {
          if (e.status == 409 &&
              e.code == 'conflict' &&
              e.data?['data'] is Map) {
            final remote = (e.data!['data'] as Map).cast<String, Object?>();
            store.applyDoc(mergeDocs(store.toDoc(), remote));
            _base = (e.data!['updatedAt'] as num?)?.toInt() ?? 0;
            continue;
          }
          rethrow;
        }
      }
    } on ApiException catch (e) {
      _set(e.offline ? SyncState.offline : SyncState.error, e.message);
    } finally {
      _busy = false;
      if (_again) {
        _again = false;
        unawaited(push());
      }
    }
  }

  /// Saves anything still waiting (e.g. after coming back online).
  Future<void> retry() async {
    if (_dirty) {
      await push();
    } else {
      await connect();
    }
  }

  /// The account's country chooses the country rules; a country chosen in the app is saved
  /// to an account that has none.
  void _matchCountry() {
    final u = auth.user;
    final p = store.profile;
    if (u == null || p == null) return;
    if (u.country.isNotEmpty && (p.country == null || p.country!.isEmpty)) {
      store.updateProfile((x) => x.copyWith(country: u.country));
    } else if (u.country.isEmpty && (p.country?.isNotEmpty ?? false)) {
      unawaited(auth.updateCountry(p.country!).catchError((_) {}));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
