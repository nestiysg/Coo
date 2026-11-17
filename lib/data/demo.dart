import 'dart:math';

import 'dates.dart';
import 'models.dart';

typedef DemoData = ({
  FamilyProfile profile,
  Map<String, StepProgress> progress,
  List<VaultRecord> records,
  List<Feed> feeds,
  List<CustomStep> customSteps,
});

/// Sample families so people can explore Coo before entering their own details:
/// Nesti and Bo with "Pip", either 24 weeks pregnant or ([born]) 6 weeks old.
DemoData demoFamily(IsoDate today, {bool born = false, DateTime? now}) =>
    born ? _newborn(today, now ?? DateTime.now()) : _expecting(today);

Map<String, bool> _all(List<String> ids) => {for (final id in ids) id: true};

DemoData _expecting(IsoDate today) {
  // 24 weeks + 2 days pregnant → due date is 16 weeks − 2 days from today.
  final dueDate = addDays(today, 16 * 7 - 2);
  final lmp = addDays(dueDate, -pregnancyDays);
  IsoDate at(int weeks) => addDays(lmp, weeks * 7);

  final progress = <String, StepProgress>{
    'preg-confirm': StepProgress(
      tasks: _all(['test', 'book', 'lmp']),
      done: true,
      doneAt: at(6),
    ),
    'preg-warning': StepProgress(
      tasks: _all(['read', 'number']),
      done: true,
      doneAt: at(7),
    ),
    'preg-provider': StepProgress(
      tasks: _all(['options', 'choose']),
      done: true,
      doneAt: at(10),
    ),
    'preg-first-scan': StepProgress(
      tasks: _all(['book', 'screening', 'save']),
      done: true,
      doneAt: at(12),
    ),
    'preg-work': StepProgress(
      tasks: _all(['tell', 'dates']),
      done: true,
      doneAt: at(16),
    ),
    'preg-anatomy': StepProgress(
      tasks: _all(['book', 'save']),
      done: true,
      doneAt: at(20),
    ),
    'preg-glucose': StepProgress(
      tasks: _all(['why', 'fasting']),
      customTasks: const [StepTask('own-demo-1', 'Ask Bo to drive me there')],
    ),
    'preg-vaccines': StepProgress(tasks: _all(['ask'])),
  };

  var i = 0;
  VaultRecord rec(
    RecordCategory c,
    String title,
    IsoDate date, {
    String? notes,
    String? stepId,
  }) => VaultRecord(
    id: 'demo-${++i}',
    category: c,
    title: title,
    date: date,
    notes: notes,
    stepId: stepId,
    createdAt: '${date}T09:00:00.000Z',
  );

  return (
    profile: FamilyProfile(
      parentNames: const ['Nesti', 'Bo'],
      childName: 'Pip',
      dueDate: dueDate,
      createdAt: at(6),
      country: 'SG',
    ),
    progress: progress,
    records: [
      rec(
        RecordCategory.health,
        'Anatomy scan: all normal',
        at(20),
        notes: 'Placenta high, growth on track.',
        stepId: 'preg-anatomy',
      ),
      rec(
        RecordCategory.health,
        'Dating scan',
        at(12),
        notes: 'Due date confirmed.',
        stepId: 'preg-first-scan',
      ),
      rec(
        RecordCategory.health,
        'First pregnancy appointment',
        at(8),
        notes: 'Blood tests taken. Blood pressure 112/70.',
      ),
      rec(
        RecordCategory.documents,
        'Maternity leave letter to employer',
        at(16),
        stepId: 'preg-work',
      ),
      rec(
        RecordCategory.milestones,
        'First kicks felt',
        at(19),
        notes: 'Bo felt them too!',
      ),
      rec(RecordCategory.vaccines, 'Flu vaccine (in pregnancy)', at(22)),
    ],
    feeds: const <Feed>[],
    customSteps: [
      CustomStep(
        id: 'own-demo-tour',
        title: 'Hospital maternity tour',
        date: addDays(today, 5),
        stage: StageId.pregnancy,
        notes: 'Bring questions about parking and visiting hours.',
      ),
    ],
  );
}

DemoData _newborn(IsoDate today, DateTime now) {
  // Pip is 6 weeks old.
  final birth = addDays(today, -42);
  final rnd = Random(7);

  // A week of feeds, about every 3 hours, alternating sides with a few bottles.
  final feeds = <Feed>[];
  var t = now.subtract(const Duration(days: 7));
  var side = BreastSide.left;
  var n = 0;
  final lastStart = now.subtract(const Duration(minutes: 150));
  while (t.isBefore(lastStart)) {
    n++;
    final bottle = n % 6 == 0;
    feeds.add(
      Feed(
        id: 'feed-demo-$n',
        startedAt: t,
        type: bottle ? FeedType.bottle : FeedType.breast,
        side: bottle ? null : side,
        minutes: bottle ? null : 12 + rnd.nextInt(10),
        amountMl: bottle ? 90 + 10 * rnd.nextInt(3) : null,
        milk: bottle ? BottleMilk.breastMilk : null,
      ),
    );
    if (!bottle) {
      side = side == BreastSide.left ? BreastSide.right : BreastSide.left;
    }
    t = t.add(Duration(minutes: 160 + rnd.nextInt(50)));
  }
  feeds.add(
    Feed(
      id: 'feed-demo-last',
      startedAt: lastStart,
      type: FeedType.breast,
      side: BreastSide.left,
      minutes: 16,
    ),
  );
  feeds.sort((a, b) => b.startedAt.compareTo(a.startedAt));

  VaultRecord growth(int day, double kg, double cm) => VaultRecord(
    id: 'demo-g$day',
    category: RecordCategory.growth,
    title: day == 0 ? 'Birth' : 'Growth check',
    date: addDays(birth, day),
    weightKg: kg,
    heightCm: cm,
    createdAt: '${addDays(birth, day)}T09:00:00.000Z',
  );

  return (
    profile: FamilyProfile(
      parentNames: const ['Nesti', 'Bo'],
      childName: 'Pip',
      dueDate: addDays(birth, 3),
      birthDate: birth,
      createdAt: addDays(birth, -150),
      country: 'SG',
    ),
    progress: {
      'baby-screening': StepProgress(
        tasks: _all(['heel', 'hearing', 'save']),
        done: true,
        doneAt: addDays(birth, 3),
      ),
      'baby-sleep': StepProgress(
        tasks: _all(['back', 'clear', 'room']),
        done: true,
        doneAt: addDays(birth, 2),
      ),
      'baby-first-check': StepProgress(
        tasks: _all(['book', 'weight']),
        done: true,
        doneAt: addDays(birth, 7),
      ),
      'baby-register': StepProgress(
        tasks: _all(['deadline', 'register', 'save']),
        done: true,
        doneAt: addDays(birth, 20),
      ),
      'baby-insurance': StepProgress(
        tasks: _all(['insurance', 'benefits', 'id']),
        done: true,
        doneAt: addDays(birth, 18),
      ),
      'baby-tummy': StepProgress(
        tasks: _all(['daily']),
        done: true,
        doneAt: addDays(birth, 10),
      ),
      'baby-6-week': StepProgress(
        tasks: _all(['parent']),
        customTasks: const [
          StepTask('own-demo-booklet', 'Bring the health booklet'),
          StepTask('own-demo-sleep', 'Ask about night-time sleep'),
        ],
      ),
      'sg-vacc-birth': StepProgress(
        tasks: _all(['book', 'record']),
        done: true,
        doneAt: birth,
      ),
      'sg-vacc-1m': StepProgress(
        tasks: _all(['book', 'record']),
        done: true,
        doneAt: addDays(birth, 31),
      ),
    },
    records: [
      growth(0, 3.2, 50),
      growth(7, 3.3, 51),
      growth(14, 3.6, 52.5),
      growth(28, 4.2, 54.5),
      growth(42, 4.9, 57),
    ],
    feeds: feeds,
    customSteps: const <CustomStep>[],
  );
}
