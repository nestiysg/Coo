import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dates.dart';
import 'demo.dart';
import 'models.dart';

/// App state: the family profile, step progress and Vault records.
/// Everything is saved on the device (SharedPreferences) after each change.
class CooStore extends ChangeNotifier {
  CooStore(this._prefs, {IsoDate Function()? clock}) : _clock = clock ?? todayIso {
    _load();
  }

  static const storageKey = 'coo-family-v1';

  final SharedPreferences _prefs;
  final IsoDate Function() _clock;

  FamilyProfile? _profile;
  Map<String, StepProgress> _progress = {};
  List<VaultRecord> _records = [];

  FamilyProfile? get profile => _profile;
  Map<String, StepProgress> get progress => Map.unmodifiable(_progress);
  List<VaultRecord> get records => List.unmodifiable(_records);

  /// Today's date. Injectable so tests and demos can fix the clock.
  IsoDate get today => _clock();

  void _load() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, Object?>;
      final p = j['profile'];
      _profile = p == null ? null : FamilyProfile.fromJson((p as Map).cast<String, Object?>());
      _progress = ((j['progress'] as Map?) ?? {}).map(
        (k, v) => MapEntry(k as String, StepProgress.fromJson((v as Map).cast<String, Object?>())),
      );
      _records = ((j['records'] as List?) ?? [])
          .map((r) => VaultRecord.fromJson((r as Map).cast<String, Object?>()))
          .toList();
    } catch (e) {
      // Corrupt data should never crash the app; start fresh but keep a copy.
      debugPrint('Coo: could not read saved data: $e');
      _prefs.setString('$storageKey-corrupt', raw);
      _profile = null;
      _progress = {};
      _records = [];
    }
  }

  void _save() {
    _prefs.setString(
      storageKey,
      jsonEncode({
        'profile': _profile?.toJson(),
        'progress': _progress.map((k, v) => MapEntry(k, v.toJson())),
        'records': _records.map((r) => r.toJson()).toList(),
      }),
    );
    notifyListeners();
  }

  void completeOnboarding(FamilyProfile profile) {
    _profile = profile;
    _save();
  }

  void updateProfile(FamilyProfile Function(FamilyProfile p) update) {
    if (_profile == null) return;
    _profile = update(_profile!);
    _save();
  }

  StepProgress progressFor(String stepId) => _progress[stepId] ?? StepProgress.empty;

  /// Ticks or unticks a task. Completing every task completes the step;
  /// unticking one reopens it.
  void toggleTask(String stepId, String taskId, List<String> allTaskIds) {
    final p = progressFor(stepId);
    final tasks = {...p.tasks, taskId: !p.isTaskDone(taskId)};
    final allDone = allTaskIds.every((id) => tasks[id] ?? false);
    _progress[stepId] = StepProgress(
      tasks: tasks,
      done: allDone,
      doneAt: allDone ? (p.doneAt ?? today) : null,
      scheduledFor: p.scheduledFor,
    );
    _save();
  }

  void setStepDone(String stepId, bool done) {
    final p = progressFor(stepId);
    _progress[stepId] = StepProgress(
      tasks: p.tasks,
      done: done,
      doneAt: done ? today : null,
      scheduledFor: p.scheduledFor,
    );
    _save();
  }

  void scheduleStep(String stepId, IsoDate? date) {
    final p = progressFor(stepId);
    _progress[stepId] = StepProgress(tasks: p.tasks, done: p.done, doneAt: p.doneAt, scheduledFor: date);
    _save();
  }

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
      id: '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-${Random().nextInt(1 << 20)}',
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
    _save();
  }

  void resetAll() {
    _profile = null;
    _progress = {};
    _records = [];
    _save();
  }

  /// Fill the app with the sample family (Nesti, Bo and Pip).
  void loadDemo() {
    final d = demoFamily(today);
    _profile = d.profile;
    _progress = d.progress;
    _records = d.records;
    _save();
  }
}
