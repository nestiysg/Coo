import 'package:coo/data/country_rules.dart';
import 'package:coo/data/dates.dart';
import 'package:coo/data/engine.dart';
import 'package:coo/data/feeding.dart';
import 'package:coo/data/models.dart';
import 'package:coo/data/store.dart';
import 'package:coo/services/api_client.dart';
import 'package:coo/services/auth_service.dart';
import 'package:coo/services/sync_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_nestiy.dart';

const today = '2026-11-14';
final now = DateTime(2026, 11, 14, 10, 0);

FamilyProfile born(String? country, {IsoDate birth = '2026-09-01'}) =>
    FamilyProfile(
      parentNames: const ['A'],
      childName: 'Pip',
      birthDate: birth,
      createdAt: '2026-08-01',
      country: country,
    );

Future<CooStore> newStore([Map<String, Object> saved = const {}]) async {
  SharedPreferences.setMockInitialValues(saved);
  return CooStore(
    await SharedPreferences.getInstance(),
    clock: () => today,
    now: () => now,
  );
}

void main() {
  group('country rules', () {
    test('each pack replaces the general vaccine steps with its own, with a source', () {
      for (final pack in countryPacks.values) {
        final ids = stepsForCountry(pack.code).map((s) => s.id).toSet();
        expect(
          ids.intersection(pack.replaces.toSet()),
          isEmpty,
          reason: pack.code,
        );
        expect(
          ids.containsAll(pack.vaccineSteps.map((s) => s.id)),
          isTrue,
          reason: pack.code,
        );
        for (final s in pack.vaccineSteps) {
          expect(s.sourceUrl, startsWith('https://'), reason: s.id);
          expect(s.window.to >= s.window.from, isTrue, reason: s.id);
        }
        // Patches only touch steps that exist.
        for (final id in pack.patches.keys) {
          expect(
            stepsForCountry(pack.code).any((s) => s.id == id),
            isTrue,
            reason: '${pack.code} $id',
          );
        }
      }
    });

    test('unknown countries keep the general guidance', () {
      expect(stepsForCountry('FR').map((s) => s.id), contains('baby-vacc-2m'));
      expect(stepsForCountry(null).length, stepsForCountry('FR').length);
    });

    test('Singapore: birth vaccines and P1 registration timing', () {
      final p = born('SG');
      final r = resolveAll(p, {}, today);
      expect(r.any((x) => x.step.id == 'sg-vacc-birth'), isTrue);
      expect(r.any((x) => x.step.id == 'baby-vacc-2m'), isFalse);
      final reg = stepDates(findStep('sch-register', p)!, p)!;
      expect(
        calendarMonthsBetween(p.birthDate!, reg.start),
        greaterThanOrEqualTo(65),
        reason: 'P1 at about 7',
      );
      expect(findStep('baby-register', p)!.localNote, contains('42 days'));
    });

    test(
      'United Kingdom: Reception at 4 moves school registration earlier',
      () {
        final p = born('GB');
        final reg = stepDates(findStep('sch-register', p)!, p)!;
        expect(calendarMonthsBetween(p.birthDate!, reg.start), lessThan(40));
      },
    );
  });

  group('own steps and tasks', () {
    test('an own step has fixed dates and shows this week when due', () {
      final p = born(null);
      final c = CustomStep(
        id: 'own-1',
        title: 'Buy a pram',
        date: addDays(today, 3),
        stage: StageId.baby,
      );
      final week = thisWeek(p, {}, today, custom: [c]);
      final r = week.firstWhere((x) => x.step.id == 'own-1');
      expect(
        (r.start, r.end, r.status),
        (addDays(today, 3), addDays(today, 3), StepStatus.upcoming),
      );
      expect(
        upcoming(p, {}, today, custom: [c]).any((x) => x.step.id == 'own-1'),
        isTrue,
      );
    });

    test('own tasks count towards completing a step', () async {
      final store = await newStore();
      store.loadDemo();
      const id = 'preg-glucose'; // 2 of 4 built-in tasks done, plus one own task in the sample
      final builtIn = findStep(
        id,
        store.profile!,
      )!.tasks.map((t) => t.id).toList();
      for (final t in ['book', 'save']) {
        store.toggleTask(id, t, builtIn);
      }
      expect(
        store.progressFor(id).done,
        isFalse,
        reason: 'the own task is still open',
      );
      store.toggleTask(id, 'own-demo-1', builtIn);
      expect(store.progressFor(id).done, isTrue);
      store.addCustomTask(id, 'Another');
      expect(
        store.progressFor(id).done,
        isFalse,
        reason: 'a new task reopens the step',
      );
      final r = resolveStep(
        findStep(id, store.profile!)!,
        store.profile!,
        store.progress,
        today,
      );
      expect((r.tasksDone, r.taskTotal), (5, 6));
    });
  });

  group('feeding', () {
    test('suggested gaps grow with age and the parent can override them', () {
      expect(suggestedInterval(5).minutes, 150);
      expect(suggestedInterval(42).minutes, 180);
      expect(suggestedInterval(100).minutes, 210);
      expect(suggestedInterval(200).minutes, 240);
      expect(intervalFor(const FeedSettings(intervalMinutes: 200), 5, []), 200);
    });

    test('next side, next feed and daily totals', () async {
      final store = await newStore();
      store.completeOnboarding(born(null));
      store.logFeed(
        type: FeedType.breast,
        side: BreastSide.left,
        minutes: 15,
        startedAt: now.subtract(const Duration(hours: 3)),
      );
      store.logFeed(
        type: FeedType.bottle,
        amountMl: 90,
        startedAt: now.subtract(const Duration(hours: 1)),
      );
      expect(
        nextSide(store.feeds),
        BreastSide.right,
        reason: 'bottles don’t change the side',
      );
      expect(nextFeedDue(store.feeds, 180), now.add(const Duration(hours: 2)));
      final days = feedsByDay(store.feeds, now);
      expect(
        (days.last.count, days.last.bottleMl, days.last.breastMinutes),
        (2, 90, 15),
      );
      expect(describeFeed(store.feeds.first), 'Bottle · 90 ml');
    });

    test('the breastfeed timer logs the side and length', () async {
      var clock = now;
      SharedPreferences.setMockInitialValues({});
      final store = CooStore(
        await SharedPreferences.getInstance(),
        clock: () => today,
        now: () => clock,
      );
      store.completeOnboarding(born(null));
      store.startFeed(BreastSide.left);
      clock = clock.add(const Duration(minutes: 9));
      store.switchActiveSide();
      clock = clock.add(const Duration(minutes: 8));
      final f = store.stopFeed()!;
      expect((f.side, f.minutes, f.startedAt), (BreastSide.both, 17, now));
      expect(store.activeFeed, isNull);
    });
  });

  group('cloud copies', () {
    test('merging keeps both sides’ items and never brings back deletions', () {
      final local = {
        'profile': {'childName': 'Pip'},
        'feeds': [
          {'id': 'a'},
          {'id': 'b'},
        ],
        'deleted': ['c'],
        'progress': {
          'x': {'done': true},
        },
      };
      final remote = {
        'profile': {'childName': 'Old'},
        'feeds': [
          {'id': 'b'},
          {'id': 'c'},
          {'id': 'd'},
        ],
        'deleted': <String>[],
        'progress': {
          'x': {'done': false},
          'y': {'done': true},
        },
      };
      final m = mergeDocs(local, remote);
      expect((m['feeds'] as List).map((f) => (f as Map)['id']).toSet(), {
        'a',
        'b',
        'd',
      });
      expect((m['profile'] as Map)['childName'], 'Pip');
      expect(((m['progress'] as Map)['x'] as Map)['done'], isTrue);
      expect((m['progress'] as Map).containsKey('y'), isTrue);
    });

    test(
      'empty sections that arrive as [] instead of {} are still read',
      () async {
        final store = await newStore();
        store.applyDoc({
          'profile': {
            'parentNames': [],
            'childName': 'Pip',
            'createdAt': today,
            'birthDate': '2026-10-01',
          },
          'progress': <Object>[],
          'records': <Object>[],
          'feeds': <Object>[],
        });
        expect(
          store.profile?.childName,
          'Pip',
          reason: 'the cloud copy is not ignored',
        );
        final m = mergeDocs(store.toDoc(), {
          'profile': {},
          'progress': <Object>[],
        });
        expect(m['progress'], isA<Map>());
        store.applyDoc({
          'profile': {
            'parentNames': [],
            'childName': 'Pip',
            'createdAt': today,
          },
          'progress': {
            'x': {'tasks': <Object>[], 'done': true},
          },
        });
        expect(store.progressFor('x').done, isTrue);
      },
    );

    test('a store survives a round trip through its document', () async {
      final a = await newStore();
      a.loadDemo(born: true);
      a.addCustomTask('baby-6-week', 'Bring the red book');
      final b = await newStore();
      b.applyDoc(a.toDoc());
      expect(b.toDoc().toString(), a.toDoc().toString());
    });

    test(
      'sync: sign in uploads, another phone’s save is merged, not lost',
      () async {
        final server = FakeNestiy();
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final store = CooStore(prefs, clock: () => today, now: () => now);
        final api = ApiClient(httpClient: server.client);
        final auth = AuthService(api, tokens: MemoryTokenStore());
        final sync = SyncService(
          store: store,
          auth: auth,
          api: api,
          prefs: prefs,
          debounce: Duration.zero,
        );
        store.loadDemo(born: true);

        await auth.register(
          name: 'Nesti',
          email: 'n@example.com',
          password: 'Sunny-Nest-2026',
          country: 'SG',
        );
        await sync.connect();
        expect(server.cooData?['profile']['childName'], 'Pip');
        expect(sync.state, SyncState.saved);

        // Another phone adds a feed; this phone, not knowing, logs one too.
        final other = Map<String, dynamic>.from(server.cooData!);
        other['feeds'] = [
          ...(other['feeds'] as List),
          {
            'id': 'feed-other-phone',
            'startedAt': '2026-11-14T09:30:00',
            'type': 'bottle',
            'amountMl': 60,
          },
        ];
        server.saveFromOtherPhone(other);
        store.logFeed(
          type: FeedType.breast,
          side: BreastSide.right,
          minutes: 10,
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await sync.push();

        final ids = (server.cooData!['feeds'] as List)
            .map((f) => (f as Map)['id'])
            .toSet();
        expect(
          ids.contains('feed-other-phone'),
          isTrue,
          reason: 'the other phone’s feed is kept',
        );
        expect(
          ids.contains(store.feeds.first.id),
          isTrue,
          reason: 'this phone’s feed is saved',
        );
        expect(
          store.feeds.any((f) => f.id == 'feed-other-phone'),
          isTrue,
          reason: 'and it now shows here too',
        );
      },
    );

    test('sync: signing in on a new phone loads the saved journey', () async {
      final server = FakeNestiy();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final api = ApiClient(httpClient: server.client);
      // First phone.
      final s1 = CooStore(prefs, clock: () => today, now: () => now)
        ..loadDemo();
      final a1 = AuthService(api, tokens: MemoryTokenStore());
      final y1 = SyncService(
        store: s1,
        auth: a1,
        api: api,
        prefs: prefs,
        debounce: Duration.zero,
      );
      await a1.register(
        name: '',
        email: 'x@example.com',
        password: 'Sunny-Nest-2026',
        country: 'US',
      );
      await y1.connect();

      // New phone, empty.
      SharedPreferences.setMockInitialValues({});
      final prefs2 = await SharedPreferences.getInstance();
      final s2 = CooStore(prefs2, clock: () => today, now: () => now);
      final api2 = ApiClient(httpClient: server.client);
      final a2 = AuthService(api2, tokens: MemoryTokenStore());
      final y2 = SyncService(
        store: s2,
        auth: a2,
        api: api2,
        prefs: prefs2,
        debounce: Duration.zero,
      );
      await a2.login('x@example.com', 'Sunny-Nest-2026');
      await y2.connect();
      expect(s2.profile?.childName, 'Pip');
      expect(s2.records.length, s1.records.length);
    });
  });
}
