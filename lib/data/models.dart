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
  });

  final List<String> parentNames;

  /// The child's name or nickname. Defaults to "Baby".
  final String childName;
  final IsoDate? planningStart;
  final IsoDate? dueDate;
  final IsoDate? birthDate;
  final IsoDate createdAt;

  FamilyProfile copyWith({
    List<String>? parentNames,
    String? childName,
    IsoDate? planningStart,
    IsoDate? dueDate,
    IsoDate? birthDate,
  }) =>
      FamilyProfile(
        parentNames: parentNames ?? this.parentNames,
        childName: childName ?? this.childName,
        planningStart: planningStart ?? this.planningStart,
        dueDate: dueDate ?? this.dueDate,
        birthDate: birthDate ?? this.birthDate,
        createdAt: createdAt,
      );

  Map<String, Object?> toJson() => {
        'parentNames': parentNames,
        'childName': childName,
        'planningStart': planningStart,
        'dueDate': dueDate,
        'birthDate': birthDate,
        'createdAt': createdAt,
      };

  factory FamilyProfile.fromJson(Map<String, Object?> j) => FamilyProfile(
        parentNames: (j['parentNames'] as List).cast<String>(),
        childName: j['childName'] as String,
        planningStart: j['planningStart'] as String?,
        dueDate: j['dueDate'] as String?,
        birthDate: j['birthDate'] as String?,
        createdAt: j['createdAt'] as String,
      );
}

class StepProgress {
  const StepProgress({this.tasks = const {}, this.done = false, this.doneAt, this.scheduledFor});

  static const empty = StepProgress();

  final Map<String, bool> tasks;
  final bool done;
  final IsoDate? doneAt;

  /// Appointment or planned date the parent picked for this step.
  final IsoDate? scheduledFor;

  bool isTaskDone(String id) => tasks[id] ?? false;

  Map<String, Object?> toJson() => {
        'tasks': tasks,
        'done': done,
        'doneAt': doneAt,
        'scheduledFor': scheduledFor,
      };

  factory StepProgress.fromJson(Map<String, Object?> j) => StepProgress(
        tasks: (j['tasks'] as Map? ?? {}).map((k, v) => MapEntry(k as String, v as bool)),
        done: j['done'] as bool? ?? false,
        doneAt: j['doneAt'] as String?,
        scheduledFor: j['scheduledFor'] as String?,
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

class ResolvedStep {
  const ResolvedStep({
    required this.step,
    required this.status,
    required this.progress,
    required this.tasksDone,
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
}
