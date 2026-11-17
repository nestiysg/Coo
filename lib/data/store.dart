import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dates.dart';
import 'demo.dart';
import 'models.dart';

/// App state: the family profile, step progress, the family's own steps, Vault records and feeds.
///
/// Everything is saved on the phone (SharedPreferences) after each change. When the family is
/// signed in to a Nestiy account, [SyncService] also saves it to nestiy.com: [onLocalChange] tells
/// it something changed, and [toDoc] / [applyDoc] / [mergeDocs] move whole journeys in and out.
class CooStore extends ChangeNotifier {
  CooStore(this._prefs, {IsoDate Function()? clock, DateTime Function()? now})
    : _clock = clock ?? todayIso,
      _now = now ?? DateTime.now {
    _load();
  }

  static const storageKey = 'coo-family-v1';

  /// Ids of deleted items are remembered (up to this many) so a merge with an older copy
  /// from another phone can't bring them back.
  static const maxTombstones = 3000;

  final SharedPreferences _prefs;
  final IsoDate Function() _clock;
  final DateTime Function() _now;

  FamilyProfile? _profile;
  Map<String, StepProgress> _progress = {};
  List<VaultRecord> _records = [];
  List<CustomStep> _customSteps = [];
  List<Feed> _feeds = [];
  ActiveFeed? _activeFeed;
  FeedSettings _feedSettings = const FeedSettings();
  List<String> _deleted = [];

  /// Called after every change made on this phone (not when a cloud copy is applied).
  VoidCallback? onLocalChange;

  FamilyProfile? get profile => _profile;
  Map<String, StepProgress> get progress => Map.unmodifiable(_progress);
  List<VaultRecord> get records => List.unmodifiable(_records);
  List<CustomStep> get customSteps => List.unmodifiable(_customSteps);

  /// Newest first.
  List<Feed> get feeds => List.unmodifiable(_feeds);
  ActiveFeed? get activeFeed => _activeFeed;
  FeedSettings get feedSettings => _feedSettings;

  /// Today's date. Injectable so tests and demos can fix the clock.
  IsoDate get today => _clock();
  DateTime get now => _now();

  /* ---------------- saving ---------------- */

  void _load() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return;
    try {
      _read(jsonDecode(raw) as Map<String, Object?>);
    } catch (e) {
      // Corrupt data should never crash the app; start fresh but keep a copy.
      debugPrint('Coo: could not read saved data: $e');
      _prefs.setString('$storageKey-corrupt', raw);
      _reset();
    }
  }

  void _reset() {
    _profile = null;
    _progress = {};
    _records = [];
    _customSteps = [];
    _feeds = [];
    _activeFeed = null;
    _feedSettings = const FeedSettings();
    _deleted = [];
  }

  static List<T> _list<T>(Object? v, T Function(Map<String, Object?>) f) =>
      ((v as List?) ?? [])
          .map((e) => f((e as Map).cast<String, Object?>()))
          .toList();

  void _read(Map<String, Object?> j) {
    final p = j['profile'];
    _profile = p == null
        ? null
        : FamilyProfile.fromJson((p as Map).cast<String, Object?>());
    // An empty {} may arrive as [] from older servers: treat anything but a map as empty.
    _progress = (j['progress'] is Map ? j['progress'] as Map : const {}).map(
      (k, v) => MapEntry(
        k as String,
        StepProgress.fromJson((v as Map).cast<String, Object?>()),
      ),
    );
    _records = _list(j['records'], VaultRecord.fromJson);
    _customSteps = _list(j['customSteps'], CustomStep.fromJson);
    _feeds = _list(j['feeds'], Feed.fromJson)
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    final a = j['activeFeed'];
    _activeFeed = a == null
        ? null
        : ActiveFeed.fromJson((a as Map).cast<String, Object?>());
    final s = j['feedSettings'];
    _feedSettings = s == null
        ? const FeedSettings()
        : FeedSettings.fromJson((s as Map).cast<String, Object?>());
    _deleted = ((j['deleted'] as List?) ?? []).cast<String>();
  }

  /// The whole journey as one JSON-ready document (saved on the phone and to nestiy.com).
  Map<String, Object?> toDoc() => {
    'version': 2,
    'profile': _profile?.toJson(),
    'progress': _progress.map((k, v) => MapEntry(k, v.toJson())),
    'records': _records.map((r) => r.toJson()).toList(),
    'customSteps': _customSteps.map((c) => c.toJson()).toList(),
    'feeds': _feeds.map((f) => f.toJson()).toList(),
    'activeFeed': _activeFeed?.toJson(),
    'feedSettings': _feedSettings.toJson(),
    'deleted': _deleted,
  };

  void _persist() => _prefs.setString(storageKey, jsonEncode(toDoc()));

  /// A change made on this phone.
  void _save() {
    _persist();
    notifyListeners();
    onLocalChange?.call();
  }

  /// Replaces everything with [doc] (a journey loaded from nestiy.com).
  void applyDoc(Map<String, Object?> doc) {
    try {
      _read(doc);
    } catch (e) {
      debugPrint('Coo: could not read the saved journey: $e');
      return;
    }
    _persist();
    notifyListeners();
  }

  bool get isEmpty => _profile == null;

  /* ---------------- the account question ---------------- */

  static const _askedKey = 'coo-account-asked';

  /// Whether Coo has asked (once, after onboarding) to save the journey to a Nestiy account.
  bool get accountAsked => _prefs.getBool(_askedKey) ?? false;

  void markAccountAsked() {
    _prefs.setBool(_askedKey, true);
    notifyListeners();
  }

  /* ---------------- profile ---------------- */

  void completeOnboarding(FamilyProfile profile) {
    _profile = profile;
    _save();
  }

  void updateProfile(FamilyProfile Function(FamilyProfile p) update) {
    if (_profile == null) return;
    _profile = update(_profile!);
    _save();
  }

  /* ---------------- steps and tasks ---------------- */

  StepProgress progressFor(String stepId) =>
      _progress[stepId] ?? StepProgress.empty;

  /// Ticks or unticks a task. Completing every task completes the step;
  /// unticking one reopens it. [allTaskIds] are the step's built-in tasks; the family's own
  /// tasks are added here.
  void toggleTask(String stepId, String taskId, List<String> allTaskIds) {
    final p = progressFor(stepId);
    final tasks = {...p.tasks, taskId: !p.isTaskDone(taskId)};
    final ids = [...allTaskIds, ...p.customTasks.map((t) => t.id)];
    final allDone = ids.isNotEmpty && ids.every((id) => tasks[id] ?? false);
    _progress[stepId] = p.copyWith(
      tasks: tasks,
      done: allDone,
      doneAt: () => allDone ? (p.doneAt ?? today) : null,
    );
    _save();
  }

  void setStepDone(String stepId, bool done) {
    final p = progressFor(stepId);
    _progress[stepId] = p.copyWith(
      done: done,
      doneAt: () => done ? today : null,
    );
    _save();
  }

  void scheduleStep(String stepId, IsoDate? date) {
    _progress[stepId] = progressFor(stepId).copyWith(scheduledFor: () => date);
    _save();
  }

  /// Adds the family's own task to a step. Adding a task reopens a finished step.
  void addCustomTask(String stepId, String label) {
    final text = label.trim();
    if (text.isEmpty) return;
    final p = progressFor(stepId);
    _progress[stepId] = p.copyWith(
      customTasks: [...p.customTasks, StepTask('own-${_newId()}', text)],
      done: false,
      doneAt: () => null,
    );
    _save();
  }

  void removeCustomTask(String stepId, String taskId) {
    final p = progressFor(stepId);
    _progress[stepId] = p.copyWith(
      customTasks: p.customTasks.where((t) => t.id != taskId).toList(),
      tasks: {...p.tasks}..remove(taskId),
    );
    _save();
  }

  CustomStep addCustomStep({
    required String title,
    required IsoDate date,
    required StageId stage,
    String? notes,
  }) {
    final c = CustomStep(
      id: 'own-${_newId()}',
      title: title.trim(),
      date: date,
      stage: stage,
      notes: (notes?.trim().isEmpty ?? true) ? null : notes!.trim(),
    );
    _customSteps = [..._customSteps, c];
    _save();
    return c;
  }

  void updateCustomStep(CustomStep c) {
    _customSteps = [for (final s in _customSteps) s.id == c.id ? c : s];
    _save();
  }

  void deleteCustomStep(String id) {
    _customSteps = _customSteps.where((s) => s.id != id).toList();
    _progress.remove(id);
    _tombstone(id);
    _save();
  }

  /* ---------------- Vault ---------------- */

  VaultRecord addRecord({
    required RecordCategory category,
    required String title,
    required IsoDate date,
    String? notes,
    double? weightKg,
    double? heightCm,
    double? headCm,
    String? stepId,
  }) {
    final record = VaultRecord(
      id: _newId(),
      category: category,
      title: title,
      date: date,
      notes: notes,
      weightKg: weightKg,
      heightCm: heightCm,
      headCm: headCm,
      stepId: stepId,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    _records = [record, ..._records];
    _save();
    return record;
  }

  void deleteRecord(String id) {
    _records = _records.where((r) => r.id != id).toList();
    _tombstone(id);
    _save();
  }

  /* ---------------- feeding ---------------- */

  Feed logFeed({
    required FeedType type,
    DateTime? startedAt,
    BreastSide? side,
    int? minutes,
    int? amountMl,
    BottleMilk? milk,
    String? note,
  }) {
    final f = Feed(
      id: 'feed-${_newId()}',
      startedAt: startedAt ?? now,
      type: type,
      side: side,
      minutes: minutes,
      amountMl: amountMl,
      milk: milk,
      note: (note?.trim().isEmpty ?? true) ? null : note!.trim(),
    );
    _feeds = [f, ..._feeds]..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    _save();
    return f;
  }

  void deleteFeed(String id) {
    _feeds = _feeds.where((f) => f.id != id).toList();
    _tombstone(id);
    _save();
  }

  /// Starts the breastfeeding timer.
  void startFeed(BreastSide side) {
    _activeFeed = ActiveFeed(side: side, startedAt: now);
    _save();
  }

  /// Changes side during a feed: the feed continues on both sides.
  void switchActiveSide() {
    final a = _activeFeed;
    if (a == null) return;
    _activeFeed = ActiveFeed(side: BreastSide.both, startedAt: a.startedAt);
    _save();
  }

  /// Stops the timer and logs the feed. Returns it, or null if no feed was running.
  Feed? stopFeed() {
    final a = _activeFeed;
    if (a == null) return null;
    _activeFeed = null;
    final minutes = max(1, now.difference(a.startedAt).inMinutes);
    return logFeed(
      type: FeedType.breast,
      startedAt: a.startedAt,
      side: a.side,
      minutes: minutes,
    );
  }

  void cancelActiveFeed() {
    _activeFeed = null;
    _save();
  }

  void updateFeedSettings(FeedSettings s) {
    _feedSettings = s;
    _save();
  }

  /// Adds a weight / height measurement to the Vault's growth records.
  VaultRecord addGrowth({
    required IsoDate date,
    double? weightKg,
    double? heightCm,
    double? headCm,
  }) => addRecord(
    category: RecordCategory.growth,
    title: 'Growth check',
    date: date,
    weightKg: weightKg,
    heightCm: heightCm,
    headCm: headCm,
  );

  /* ---------------- everything ---------------- */

  void resetAll() {
    _reset();
    _prefs.remove(_askedKey);
    _save();
  }

  /// Fill the app with the sample family (Nesti, Bo and Pip).
  void loadDemo({bool born = false}) {
    final d = demoFamily(today, born: born, now: now);
    _reset();
    _profile = d.profile;
    _progress = d.progress;
    _records = d.records;
    _feeds = d.feeds;
    _customSteps = d.customSteps;
    // People exploring a sample family aren't asked to make an account.
    _prefs.setBool(_askedKey, true);
    _save();
  }

  void _tombstone(String id) {
    _deleted = [..._deleted, id];
    if (_deleted.length > maxTombstones) {
      _deleted = _deleted.sublist(_deleted.length - maxTombstones);
    }
  }

  String _newId() =>
      '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-${Random().nextInt(1 << 20).toRadixString(36)}';
}

/// Merges two copies of a journey (this phone's and the cloud's) after both changed.
/// Lists are joined by id, without anything deleted on either side; for the same step's
/// progress and for the profile and settings, [local] (this phone's latest) wins.
Map<String, Object?> mergeDocs(
  Map<String, Object?> local,
  Map<String, Object?> remote,
) {
  final deleted = <String>{
    ...((local['deleted'] as List?) ?? []).cast<String>(),
    ...((remote['deleted'] as List?) ?? []).cast<String>(),
  };

  List<Object?> byId(String key) {
    final out = <String, Object?>{};
    for (final src in [remote, local]) {
      for (final e in (src[key] as List?) ?? const []) {
        final id = (e as Map)['id'] as String?;
        if (id != null && !deleted.contains(id)) out[id] = e;
      }
    }
    return out.values.toList();
  }

  final progress = <String, Object?>{
    ..._asMap(remote['progress']),
    ..._asMap(local['progress']),
  }..removeWhere((k, _) => deleted.contains(k));

  final tombs = deleted.toList();
  return {
    'version': 2,
    'profile': local['profile'] ?? remote['profile'],
    'progress': progress,
    'records': byId('records'),
    'customSteps': byId('customSteps'),
    'feeds': byId('feeds'),
    'activeFeed': local['activeFeed'] ?? remote['activeFeed'],
    'feedSettings': local['feedSettings'] ?? remote['feedSettings'],
    'deleted': tombs.length > CooStore.maxTombstones
        ? tombs.sublist(tombs.length - CooStore.maxTombstones)
        : tombs,
  };
}

/// A JSON object, or empty when it's missing or arrived as an empty list.
Map<String, Object?> _asMap(Object? v) =>
    v is Map ? v.cast<String, Object?>() : const {};
