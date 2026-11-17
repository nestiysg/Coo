import 'package:coo/data/content.dart';
import 'package:coo/data/dates.dart';
import 'package:coo/data/demo.dart';
import 'package:coo/data/engine.dart';
import 'package:coo/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

const today = '2026-11-14';

JourneyStep step(String id) => stepById(id)!;

void main() {
  group('dates', () {
    test('validates real calendar dates only', () {
      expect(isValidIsoDate('2027-02-28'), isTrue);
      expect(isValidIsoDate('2027-02-29'), isFalse);
      expect(isValidIsoDate('2028-02-29'), isTrue);
      expect(isValidIsoDate('2027-13-01'), isFalse);
      expect(isValidIsoDate('27-1-1'), isFalse);
    });

    test('round-trips day numbers and crosses month and year boundaries', () {
      expect(fromDayNumber(toDayNumber('2026-12-31')), '2026-12-31');
      expect(addDays('2026-12-31', 1), '2027-01-01');
      expect(addDays('2027-03-01', -1), '2027-02-28');
      expect(daysBetween('2026-11-14', '2027-03-03'), 109);
    });

    test('formats ages using calendar months', () {
      expect(formatAge('2026-11-10', today), '4 days');
      expect(formatAge('2026-10-03', today), '6 weeks');
      expect(formatAge('2026-02-14', today), '9 months');
      expect(formatAge('2026-02-15', today), '8 months');
      expect(formatAge('2024-07-14', today), '2 yrs 4 m');
    });
  });

  group('content', () {
    test('has unique step ids and unique task ids within each step', () {
      final ids = journeySteps.map((s) => s.id).toList();
      expect(ids.toSet().length, ids.length);
      for (final s in journeySteps) {
        final t = s.tasks.map((x) => x.id).toList();
        expect(t.toSet().length, t.length, reason: s.id);
        expect(s.tasks, isNotEmpty);
      }
    });

    test('has valid windows and at least one step per stage', () {
      for (final s in journeySteps) {
        expect(s.window.to >= s.window.from, isTrue, reason: s.id);
      }
      for (final stage in StageId.values) {
        expect(journeySteps.any((s) => s.stage == stage), isTrue);
      }
    });
  });

  group('stages', () {
    const base = FamilyProfile(
      parentNames: ['A'],
      childName: 'Pip',
      createdAt: today,
    );

    test('derives the stage from the family timeline', () {
      expect(
        currentStage(base.copyWith(planningStart: today), today),
        StageId.planning,
      );
      expect(
        currentStage(base.copyWith(dueDate: '2027-03-01'), today),
        StageId.pregnancy,
      );
      expect(
        currentStage(base.copyWith(birthDate: '2026-06-01'), today),
        StageId.baby,
      );
      expect(
        currentStage(base.copyWith(birthDate: '2025-06-01'), today),
        StageId.toddler,
      );
      expect(
        currentStage(base.copyWith(birthDate: '2025-11-14'), today),
        StageId.toddler,
      );
      expect(
        currentStage(base.copyWith(birthDate: '2025-11-15'), today),
        StageId.baby,
      );
      expect(
        currentStage(base.copyWith(birthDate: '2022-06-01'), today),
        StageId.preschool,
      );
      expect(
        currentStage(base.copyWith(birthDate: '2021-06-01'), today),
        StageId.school,
      );
    });

    test('computes pregnancy week from the due date', () {
      final w = pregnancyWeek(
        base.copyWith(dueDate: addDays(today, 112)),
        today,
      )!;
      expect((w.weeks, w.days), (24, 0));
      final w2 = pregnancyWeek(
        base.copyWith(dueDate: addDays(today, 110)),
        today,
      )!;
      expect((w2.weeks, w2.days), (24, 2));
    });
  });

  group('step timing', () {
    final pregnant = FamilyProfile(
      parentNames: const ['A'],
      childName: 'Pip',
      dueDate: addDays(today, 112), // week 24 today
      createdAt: addDays(today, -120), // joined early in pregnancy
    );

    test('places pregnancy steps by gestational week', () {
      final d = stepDates(step('preg-glucose'), pregnant)!;
      expect(d.start, today);
      expect(d.end, addDays(today, 28));
      expect(d.estimated, isFalse);
    });

    test('estimates baby steps from the due date before birth', () {
      final d = stepDates(step('baby-register'), pregnant)!;
      expect(d.start, pregnant.dueDate);
      expect(d.estimated, isTrue);
      expect(anchorDate(pregnant, Anchor.planning), isNull);
    });

    test('resolves statuses: due, upcoming, overdue, done', () {
      expect(
        resolveStep(step('preg-glucose'), pregnant, {}, today).status,
        StepStatus.due,
      );
      expect(
        resolveStep(step('preg-bag'), pregnant, {}, today).status,
        StepStatus.upcoming,
      );
      expect(
        resolveStep(step('preg-anatomy'), pregnant, {}, today).status,
        StepStatus.overdue,
      );
      expect(
        resolveStep(step('preg-anatomy'), pregnant, {
          'preg-anatomy': const StepProgress(done: true),
        }, today).status,
        StepStatus.done,
      );
    });

    test('asks about steps that closed before the family joined instead of nagging', () {
      final joinedLate = FamilyProfile(
        parentNames: const ['A'],
        childName: 'Pip',
        dueDate: pregnant.dueDate,
        createdAt: today,
      );
      expect(
        resolveStep(step('preg-anatomy'), joinedLate, {}, today).status,
        StepStatus.catchup,
      );
      expect(
        thisWeek(
          joinedLate,
          {},
          today,
        ).any((r) => r.status == StepStatus.catchup),
        isFalse,
      );
      expect(catchUp(joinedLate, {}, today), isNotEmpty);
    });

    test('marks planning steps as past once pregnant', () {
      expect(
        resolveStep(step('plan-folic'), pregnant, {}, today).status,
        StepStatus.past,
      );
    });

    test('stops pregnancy steps from being overdue after birth', () {
      final born = pregnant.copyWith(birthDate: '2026-10-01');
      expect(
        resolveStep(step('preg-bag'), born, {}, today).status,
        StepStatus.past,
      );
      expect(
        resolveStep(step('baby-register'), born, {}, today).status,
        StepStatus.overdue,
      );
      expect(
        resolveStep(step('baby-6-week'), born, {}, today).status,
        StepStatus.due,
      );
    });

    test('builds this week’s list with overdue first', () {
      final list = thisWeek(pregnant, {}, today);
      expect(list, isNotEmpty);
      final firstNonOverdue = list.indexWhere(
        (r) => r.status != StepStatus.overdue,
      );
      if (firstNonOverdue > 0) {
        expect(
          list.skip(firstNonOverdue).any((r) => r.status == StepStatus.overdue),
          isFalse,
        );
      }
      expect(list.any((r) => r.step.id == 'preg-glucose'), isTrue);
      expect(
        list.every(
          (r) => r.status != StepStatus.done && r.status != StepStatus.past,
        ),
        isTrue,
      );
    });

    test('lists upcoming steps in date order, honouring scheduled dates', () {
      final progress = {
        'preg-bag': StepProgress(scheduledFor: addDays(today, 1)),
      };
      final keys = upcoming(
        pregnant,
        progress,
        today,
        days: 120,
      ).map((r) => r.progress.scheduledFor ?? r.start!).toList();
      expect([...keys]..sort(), keys);
    });
  });

  test('demo family is 24 weeks pregnant with the glucose test due', () {
    final demo = demoFamily(today);
    expect(pregnancyWeek(demo.profile, today)!.weeks, 24);
    expect(
      thisWeek(
        demo.profile,
        demo.progress,
        today,
      ).any((r) => r.step.id == 'preg-glucose'),
      isTrue,
    );
  });
}
