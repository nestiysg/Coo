import 'content.dart';
import 'country_rules.dart';
import 'dates.dart';
import 'models.dart';

/// Which stage the family is in on [today].
StageId currentStage(FamilyProfile profile, IsoDate today) {
  final birth = profile.birthDate;
  if (birth != null) {
    final months = calendarMonthsBetween(birth, today);
    if (months < 12) return StageId.baby;
    if (months < 36) return StageId.toddler;
    if (months < 60) return StageId.preschool;
    return StageId.school;
  }
  if (profile.dueDate != null) return StageId.pregnancy;
  return StageId.planning;
}

/// Weeks and days of pregnancy, or null when not pregnant.
({int weeks, int days})? pregnancyWeek(FamilyProfile profile, IsoDate today) {
  final due = profile.dueDate;
  if (due == null || profile.birthDate != null) return null;
  final gestational = pregnancyDays - daysBetween(today, due);
  final clamped = gestational < 0 ? 0 : gestational;
  return (weeks: clamped ~/ 7, days: clamped % 7);
}

/// The calendar date where an anchor's "zero" sits.
/// - pregnancy → first day of last period (due date − 280 days)
/// - birth     → birth date, or the due date as an estimate
({IsoDate date, bool estimated})? anchorDate(
  FamilyProfile profile,
  Anchor anchor,
) {
  switch (anchor) {
    case Anchor.planning:
      final p = profile.planningStart;
      return p == null ? null : (date: p, estimated: false);
    case Anchor.pregnancy:
      if (profile.dueDate != null) {
        return (
          date: addDays(profile.dueDate!, -pregnancyDays),
          estimated: false,
        );
      }
      if (profile.birthDate != null) {
        return (
          date: addDays(profile.birthDate!, -pregnancyDays),
          estimated: true,
        );
      }
      return null;
    case Anchor.birth:
      if (profile.birthDate != null) {
        return (date: profile.birthDate!, estimated: false);
      }
      if (profile.dueDate != null) {
        return (date: profile.dueDate!, estimated: true);
      }
      return null;
  }
}

int _unitToDays(num value, TimeUnit unit) => switch (unit) {
  TimeUnit.day => value.round(),
  TimeUnit.week => (value * 7).round(),
  TimeUnit.month => (value * daysPerMonth).round(),
};

/// Absolute start/end dates of a step for this family, or null if its anchor is unknown.
({IsoDate start, IsoDate end, bool estimated})? stepDates(
  JourneyStep step,
  FamilyProfile profile,
) {
  if (step.fixedStart != null) {
    return (
      start: step.fixedStart!,
      end: step.fixedEnd ?? step.fixedStart!,
      estimated: false,
    );
  }
  final a = anchorDate(profile, step.window.anchor);
  if (a == null) return null;
  return (
    start: addDays(a.date, _unitToDays(step.window.from, step.window.unit)),
    end: addDays(a.date, _unitToDays(step.window.to, step.window.unit)),
    estimated: a.estimated,
  );
}

ResolvedStep resolveStep(
  JourneyStep step,
  FamilyProfile profile,
  Map<String, StepProgress> progressMap,
  IsoDate today,
) {
  final progress = progressMap[step.id] ?? StepProgress.empty;
  final allTasks = [...step.tasks, ...progress.customTasks];
  final tasksDone = allTasks.where((t) => progress.isTaskDone(t.id)).length;
  final dates = stepDates(step, profile);

  ResolvedStep make(StepStatus status) => ResolvedStep(
    step: step,
    status: status,
    progress: progress,
    tasksDone: tasksDone,
    taskTotal: allTasks.length,
    start: dates?.start,
    end: dates?.end,
    estimated: dates?.estimated ?? false,
  );

  if (progress.done) return make(StepStatus.done);

  // Steps from stages the family has already left are not nagged about
  // (their own steps keep their dates, whatever the stage).
  if (!step.custom && step.stage.index < currentStage(profile, today).index) {
    return make(StepStatus.past);
  }
  if (dates == null) return make(StepStatus.unavailable);

  final t = toDayNumber(today);
  if (toDayNumber(dates.end) < t) {
    // Pregnancy steps can't be overdue once the baby is born.
    if (step.window.anchor == Anchor.pregnancy && profile.birthDate != null) {
      return make(StepStatus.past);
    }
    // Steps that closed before the family joined were probably done elsewhere.
    if (!step.custom &&
        toDayNumber(dates.end) < toDayNumber(profile.createdAt)) {
      return make(StepStatus.catchup);
    }
    return make(StepStatus.overdue);
  }
  if (toDayNumber(dates.start) <= t) return make(StepStatus.due);
  return make(StepStatus.upcoming);
}

/// Every step for this family: the general steps (with their country's rules) and their own.
List<JourneyStep> familySteps(
  FamilyProfile profile, [
  List<CustomStep> custom = const [],
]) => [
  ...stepsForCountry(profile.country),
  for (final c in custom) customToStep(c),
];

/// The family's own step, shown and tracked like any other step.
JourneyStep customToStep(CustomStep c) => JourneyStep(
  id: c.id,
  stage: c.stage,
  title: c.title,
  summary: c.notes?.split('\n').first ?? 'Your own step',
  why: c.notes ?? '',
  window: const StepWindow(Anchor.planning, TimeUnit.day, 0, 0),
  priority: Priority.recommended,
  tasks: const [],
  fixedStart: c.date,
  fixedEnd: c.date,
  custom: true,
);

JourneyStep? findStep(
  String id,
  FamilyProfile profile, [
  List<CustomStep> custom = const [],
]) {
  for (final s in familySteps(profile, custom)) {
    if (s.id == id) return s;
  }
  return stepById(id);
}

List<ResolvedStep> resolveAll(
  FamilyProfile profile,
  Map<String, StepProgress> progressMap,
  IsoDate today, {
  List<JourneyStep>? steps,
  List<CustomStep> custom = const [],
}) => [
  for (final s in steps ?? familySteps(profile, custom))
    resolveStep(s, profile, progressMap, today),
];

int _statusRank(ResolvedStep r) => switch (r.status) {
  StepStatus.overdue => 0,
  StepStatus.due => 1,
  _ => 2,
};

int _byUrgency(ResolvedStep a, ResolvedStep b) {
  final s = _statusRank(a) - _statusRank(b);
  if (s != 0) return s;
  final p = a.step.priority.index - b.step.priority.index;
  if (p != 0) return p;
  if (a.end != null && b.end != null) {
    return toDayNumber(a.end!) - toDayNumber(b.end!);
  }
  return 0;
}

/// The parent's to-do list for now: overdue steps, steps whose window is open,
/// and steps that open within the next [lookaheadDays].
List<ResolvedStep> thisWeek(
  FamilyProfile profile,
  Map<String, StepProgress> progressMap,
  IsoDate today, {
  int lookaheadDays = 7,
  List<CustomStep> custom = const [],
}) {
  final horizon = toDayNumber(today) + lookaheadDays;
  return resolveAll(profile, progressMap, today, custom: custom)
      .where(
        (r) =>
            r.status == StepStatus.overdue ||
            r.status == StepStatus.due ||
            (r.status == StepStatus.upcoming &&
                r.start != null &&
                toDayNumber(r.start!) <= horizon),
      )
      .toList()
    ..sort(_byUrgency);
}

const _hidden = {
  StepStatus.done,
  StepStatus.past,
  StepStatus.unavailable,
  StepStatus.catchup,
};

/// Steps that open in the next [days] days, soonest first (for the calendar).
List<ResolvedStep> upcoming(
  FamilyProfile profile,
  Map<String, StepProgress> progressMap,
  IsoDate today, {
  int days = 365,
  List<CustomStep> custom = const [],
}) {
  final t = toDayNumber(today);
  IsoDate key(ResolvedStep r) => r.progress.scheduledFor ?? r.start!;
  return resolveAll(profile, progressMap, today, custom: custom)
      .where((r) => !_hidden.contains(r.status))
      .where((r) => r.start != null && toDayNumber(r.start!) <= t + days)
      .toList()
    ..sort((a, b) => toDayNumber(key(a)) - toDayNumber(key(b)));
}

/// Steps from before the family joined that they haven't ticked off yet.
List<ResolvedStep> catchUp(
  FamilyProfile profile,
  Map<String, StepProgress> progressMap,
  IsoDate today,
) => resolveAll(
  profile,
  progressMap,
  today,
).where((r) => r.status == StepStatus.catchup).toList();

List<ResolvedStep> stageSteps(
  StageId stage,
  FamilyProfile profile,
  Map<String, StepProgress> progressMap,
  IsoDate today, {
  List<CustomStep> custom = const [],
}) => resolveAll(
  profile,
  progressMap,
  today,
  steps: familySteps(profile, custom).where((s) => s.stage == stage).toList(),
);

({int done, int total}) stageCompletion(
  StageId stage,
  Map<String, StepProgress> progressMap, {
  FamilyProfile? profile,
  List<CustomStep> custom = const [],
}) {
  final all = profile == null ? journeySteps : familySteps(profile, custom);
  final steps = all.where((s) => s.stage == stage);
  return (
    done: steps.where((s) => progressMap[s.id]?.done ?? false).length,
    total: steps.length,
  );
}
