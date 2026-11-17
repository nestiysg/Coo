import 'dates.dart';

enum StageId { planning, pregnancy, baby, toddler, preschool, school }

enum RecordCategory { health, vaccines, growth, milestones, documents }

/// What a step's timing window is measured from.
/// - planning:  days since the family started planning
/// - pregnancy: weeks of pregnancy (counted from the last period; due date = week 40)
/// - birth:     age of the child
enum Anchor { planning, pregnancy, birth }

enum TimeUnit { day, week, month }

enum Priority { must, recommended, optional }

enum StepStatus {
  done,

  /// Its window is open right now.
  due,

  /// The window has closed and the step is not done.
  overdue,

  /// The window closed before the family started using Coo: ask, don't nag.
  catchup,
  upcoming,

  /// Belongs to a stage the family has already moved past.
  past,

  /// The family's timeline doesn't include this anchor.
  unavailable,
}

class StepWindow {
  const StepWindow(this.anchor, this.unit, this.from, this.to);
  final Anchor anchor;
  final TimeUnit unit;
  final num from;
  final num to;
}

class StepTask {
  const StepTask(this.id, this.label);
  final String id;
  final String label;

  Map<String, Object?> toJson() => {'id': id, 'label': label};
  factory StepTask.fromJson(Map<String, Object?> j) =>
      StepTask(j['id'] as String, j['label'] as String);
}

class JourneyStep {
  const JourneyStep({
    required this.id,
    required this.stage,
    required this.title,
    required this.summary,
    required this.why,
    required this.window,
    required this.priority,
    required this.tasks,
    this.record,
    this.localNote,
    this.sourceName,
    this.sourceUrl,
    this.fixedStart,
    this.fixedEnd,
    this.custom = false,
  });

  final String id;
  final StageId stage;
  final String title;

  /// One line shown on cards.
  final String summary;

  /// Short explanation shown on the step screen.
  final String why;
  final StepWindow window;
  final Priority priority;
  final List<StepTask> tasks;

  /// Where the outcome of this step belongs in the Vault.
  final RecordCategory? record;

  /// Shown when rules differ by country, so parents confirm locally.
  final String? localNote;

  /// Where a country's rule comes from (shown as a link on the step).
  final String? sourceName;
  final String? sourceUrl;

  /// Steps the family added themselves have fixed dates instead of a window.
  final IsoDate? fixedStart;
  final IsoDate? fixedEnd;
  final bool custom;

  JourneyStep copyWith({
    String? title,
    String? summary,
    String? why,
    StepWindow? window,
    List<StepTask>? tasks,
    String? localNote,
    String? sourceName,
    String? sourceUrl,
  }) => JourneyStep(
    id: id,
    stage: stage,
    title: title ?? this.title,
    summary: summary ?? this.summary,
    why: why ?? this.why,
    window: window ?? this.window,
    priority: priority,
    tasks: tasks ?? this.tasks,
    record: record,
    localNote: localNote ?? this.localNote,
    sourceName: sourceName ?? this.sourceName,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    fixedStart: fixedStart,
    fixedEnd: fixedEnd,
    custom: custom,
  );
}

class Stage {
  const Stage(this.id, this.label, this.tagline);
  final StageId id;
  final String label;
  final String tagline;
}

class FamilyProfile {
  const FamilyProfile({
    required this.parentNames,
    required this.childName,
    required this.createdAt,
    this.planningStart,
    this.dueDate,
    this.birthDate,
    this.country,
  });

  final List<String> parentNames;

  /// The child's name or nickname. Defaults to "Baby".
  final String childName;
  final IsoDate? planningStart;
  final IsoDate? dueDate;
  final IsoDate? birthDate;
  final IsoDate createdAt;

  /// ISO 3166 country code (e.g. "SG"). Chooses the country's vaccine schedule and rules.
  final String? country;

  FamilyProfile copyWith({
    List<String>? parentNames,
    String? childName,
    IsoDate? planningStart,
    IsoDate? dueDate,
    IsoDate? birthDate,
    String? country,
  }) => FamilyProfile(
    parentNames: parentNames ?? this.parentNames,
    childName: childName ?? this.childName,
    planningStart: planningStart ?? this.planningStart,
    dueDate: dueDate ?? this.dueDate,
    birthDate: birthDate ?? this.birthDate,
    country: country ?? this.country,
    createdAt: createdAt,
  );

  Map<String, Object?> toJson() => {
    'parentNames': parentNames,
    'childName': childName,
    'planningStart': planningStart,
    'dueDate': dueDate,
    'birthDate': birthDate,
    'createdAt': createdAt,
    'country': country,
  };

  factory FamilyProfile.fromJson(Map<String, Object?> j) => FamilyProfile(
    parentNames: (j['parentNames'] as List).cast<String>(),
    childName: j['childName'] as String,
    planningStart: j['planningStart'] as String?,
    dueDate: j['dueDate'] as String?,
    birthDate: j['birthDate'] as String?,
    createdAt: j['createdAt'] as String,
    country: j['country'] as String?,
  );
}

class StepProgress {
  const StepProgress({
    this.tasks = const {},
    this.done = false,
    this.doneAt,
    this.scheduledFor,
    this.customTasks = const [],
  });

  static const empty = StepProgress();

  final Map<String, bool> tasks;
  final bool done;
  final IsoDate? doneAt;

  /// Appointment or planned date the parent picked for this step.
  final IsoDate? scheduledFor;

  /// Tasks the family added to this step themselves.
  final List<StepTask> customTasks;

  bool isTaskDone(String id) => tasks[id] ?? false;

  StepProgress copyWith({
    Map<String, bool>? tasks,
    bool? done,
    IsoDate? Function()? doneAt,
    IsoDate? Function()? scheduledFor,
    List<StepTask>? customTasks,
  }) => StepProgress(
    tasks: tasks ?? this.tasks,
    done: done ?? this.done,
    doneAt: doneAt != null ? doneAt() : this.doneAt,
    scheduledFor: scheduledFor != null ? scheduledFor() : this.scheduledFor,
    customTasks: customTasks ?? this.customTasks,
  );

  Map<String, Object?> toJson() => {
    'tasks': tasks,
    'done': done,
    'doneAt': doneAt,
    'scheduledFor': scheduledFor,
    if (customTasks.isNotEmpty)
      'customTasks': customTasks.map((t) => t.toJson()).toList(),
  };

  factory StepProgress.fromJson(Map<String, Object?> j) => StepProgress(
    tasks: (j['tasks'] is Map ? j['tasks'] as Map : const {}).map(
      (k, v) => MapEntry(k as String, v as bool),
    ),
    done: j['done'] as bool? ?? false,
    doneAt: j['doneAt'] as String?,
    scheduledFor: j['scheduledFor'] as String?,
    customTasks: ((j['customTasks'] as List?) ?? [])
        .map((t) => StepTask.fromJson((t as Map).cast<String, Object?>()))
        .toList(),
  );
}

/// A step the family added themselves (e.g. "Hospital tour", "Buy a pram").
class CustomStep {
  const CustomStep({
    required this.id,
    required this.title,
    required this.date,
    required this.stage,
    this.notes,
  });

  final String id;
  final String title;
  final IsoDate date;

  /// The stage it was added in, so it appears in that stage's list.
  final StageId stage;
  final String? notes;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'date': date,
    'stage': stage.name,
    'notes': notes,
  };

  factory CustomStep.fromJson(Map<String, Object?> j) => CustomStep(
    id: j['id'] as String,
    title: j['title'] as String,
    date: j['date'] as String,
    stage: StageId.values.byName(j['stage'] as String),
    notes: j['notes'] as String?,
  );
}

class VaultRecord {
  const VaultRecord({
    required this.id,
    required this.category,
    required this.title,
    required this.date,
    required this.createdAt,
    this.notes,
    this.weightKg,
    this.heightCm,
    this.headCm,
    this.stepId,
  });

  final String id;
  final RecordCategory category;
  final String title;
  final IsoDate date;
  final String? notes;

  /// Growth measurements (only for the growth category).
  final double? weightKg;
  final double? heightCm;
  final double? headCm;

  /// The journey step this record came from, if any.
  final String? stepId;
  final String createdAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'category': category.name,
    'title': title,
    'date': date,
    'notes': notes,
    'weightKg': weightKg,
    'heightCm': heightCm,
    'headCm': headCm,
    'stepId': stepId,
    'createdAt': createdAt,
  };

  factory VaultRecord.fromJson(Map<String, Object?> j) => VaultRecord(
    id: j['id'] as String,
    category: RecordCategory.values.byName(j['category'] as String),
    title: j['title'] as String,
    date: j['date'] as String,
    notes: j['notes'] as String?,
    weightKg: (j['weightKg'] as num?)?.toDouble(),
    heightCm: (j['heightCm'] as num?)?.toDouble(),
    headCm: (j['headCm'] as num?)?.toDouble(),
    stepId: j['stepId'] as String?,
    createdAt: j['createdAt'] as String,
  );
}

/* ───────────── Feeding ───────────── */

enum FeedType { breast, bottle }

enum BreastSide { left, right, both }

enum BottleMilk { breastMilk, formula }

/// One feed. Times are the phone's local time ("2026-11-17T14:05").
class Feed {
  const Feed({
    required this.id,
    required this.startedAt,
    required this.type,
    this.side,
    this.minutes,
    this.amountMl,
    this.milk,
    this.note,
  });

  final String id;
  final DateTime startedAt;
  final FeedType type;

  /// Breast feeds: which side (for "start on the other side next time").
  final BreastSide? side;
  final int? minutes;

  /// Bottle feeds.
  final int? amountMl;
  final BottleMilk? milk;
  final String? note;

  Map<String, Object?> toJson() => {
    'id': id,
    'startedAt': localIso(startedAt),
    'type': type.name,
    if (side != null) 'side': side!.name,
    if (minutes != null) 'minutes': minutes,
    if (amountMl != null) 'amountMl': amountMl,
    if (milk != null) 'milk': milk!.name,
    if (note != null) 'note': note,
  };

  factory Feed.fromJson(Map<String, Object?> j) => Feed(
    id: j['id'] as String,
    startedAt: DateTime.parse(j['startedAt'] as String),
    type: FeedType.values.byName(j['type'] as String),
    side: j['side'] == null
        ? null
        : BreastSide.values.byName(j['side'] as String),
    minutes: (j['minutes'] as num?)?.toInt(),
    amountMl: (j['amountMl'] as num?)?.toInt(),
    milk: j['milk'] == null
        ? null
        : BottleMilk.values.byName(j['milk'] as String),
    note: j['note'] as String?,
  );
}

/// A breastfeed that is happening now (the timer on the Baby tab).
class ActiveFeed {
  const ActiveFeed({required this.side, required this.startedAt});
  final BreastSide side;
  final DateTime startedAt;

  Map<String, Object?> toJson() => {
    'side': side.name,
    'startedAt': localIso(startedAt),
  };
  factory ActiveFeed.fromJson(Map<String, Object?> j) => ActiveFeed(
    side: BreastSide.values.byName(j['side'] as String),
    startedAt: DateTime.parse(j['startedAt'] as String),
  );
}

class FeedSettings {
  const FeedSettings({
    this.intervalMinutes,
    this.reminders = true,
    this.remindBeforeMinutes = 15,
  });

  /// The parent's chosen gap between feeds; null = use Coo's suggestion for the baby's age.
  final int? intervalMinutes;
  final bool reminders;
  final int remindBeforeMinutes;

  FeedSettings copyWith({
    int? Function()? intervalMinutes,
    bool? reminders,
    int? remindBeforeMinutes,
  }) => FeedSettings(
    intervalMinutes: intervalMinutes != null
        ? intervalMinutes()
        : this.intervalMinutes,
    reminders: reminders ?? this.reminders,
    remindBeforeMinutes: remindBeforeMinutes ?? this.remindBeforeMinutes,
  );

  Map<String, Object?> toJson() => {
    'intervalMinutes': intervalMinutes,
    'reminders': reminders,
    'remindBeforeMinutes': remindBeforeMinutes,
  };

  factory FeedSettings.fromJson(Map<String, Object?> j) => FeedSettings(
    intervalMinutes: (j['intervalMinutes'] as num?)?.toInt(),
    reminders: j['reminders'] as bool? ?? true,
    remindBeforeMinutes: (j['remindBeforeMinutes'] as num?)?.toInt() ?? 15,
  );
}

/// "2026-11-17T14:05:00" in the phone's local time (no time zone, like a wall clock).
String localIso(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year.toString().padLeft(4, '0')}-${two(t.month)}-${two(t.day)}T${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
}

class ResolvedStep {
  const ResolvedStep({
    required this.step,
    required this.status,
    required this.progress,
    required this.tasksDone,
    required this.taskTotal,
    required this.estimated,
    this.start,
    this.end,
  });

  final JourneyStep step;
  final StepStatus status;
  final IsoDate? start;
  final IsoDate? end;

  /// True when dates are estimated (e.g. baby steps calculated from the due date).
  final bool estimated;
  final StepProgress progress;
  final int tasksDone;

  /// Built-in tasks plus the family's own.
  final int taskTotal;
}
