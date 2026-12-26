import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardkeep/engine/engine.dart';
import 'package:wardkeep/engine/mock_engine.dart';
import 'package:wardkeep/l10n/l10n.dart';
import 'package:wardkeep/state/location.dart';
import 'package:wardkeep/state/providers.dart';
import 'package:wardkeep/state/store.dart';
import 'package:wardkeep/state/usage.dart';
import 'package:wardkeep/ui/widgets/profile_subtitle.dart';
import 'package:wardkeep/ui/widgets/usage_sheet.dart';

EngineState _on(String id, {int today = 0, int total = 0, ConnStatus status = ConnStatus.connected}) => EngineState(
  status: status,
  activeProfileId: id,
  usage: UsageNow(id: id, date: dayKey(DateTime.now()), today: DataAmount(0, today), total: DataAmount(0, total)),
);

final _profile = ProfileInfo.fromJson({
  'id': 'a',
  'name': 'A',
  'protocol': 'trojan',
  'server': 'a.example',
  'port': 443,
});

/// Lets a test hand the app any engine state.
class _Feeder extends MockEngine {
  _Feeder() : super(connectDelay: Duration.zero);

  final controller = StreamController<EngineState>.broadcast();

  @override
  Stream<EngineState> get states => controller.stream;

  @override
  void dispose() {
    unawaited(controller.close());
    super.dispose();
  }
}

void main() {
  ProviderContainer make(AppStore store, _Feeder engine) {
    final c = ProviderContainer(
      overrides: [
        storeProvider.overrideWithValue(store),
        engineProvider.overrideWithValue(engine),
      ],
    );
    addTearDown(c.dispose);
    c.read(connectionProvider);
    c.read(profileUsageProvider);
    return c;
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('the count', () {
    test(
      'comes from the core, also for what went through while the app was closed, on top of what old versions counted',
      () async {
        final yesterday = dayKey(DateTime.now().subtract(const Duration(days: 1)));
        final store = AppStore.memory({
          'usage': {
            'a': {'up': 1000, 'down': 2000},
          },
        });
        final engine = _Feeder()..carried['a'] = ServerUsage(total: const DataAmount(10, 90), days: {yesterday: 100});
        final c = make(store, engine);
        expect(c.read(usageOfProvider('a')), 3000);
        await settle();
        expect(c.read(usageOfProvider('a')), 3100);

        engine.carried['a'] = ServerUsage(
          total: const DataAmount(10, 140),
          days: {yesterday: 100, dayKey(DateTime.now()): 50},
        );
        engine.controller.add(_on('a', today: 50, total: 150));
        await settle();
        expect(c.read(usageOfProvider('a')), 3150);
        final a = c.read(profileUsageProvider)['a']!;
        expect(a.onDay(DateTime.now()), 50);
        expect(a.days[yesterday], 100);

        await c.read(profileUsageProvider.notifier).reset({'a'});
        expect(c.read(usageOfProvider('a')), 0);
        expect(engine.carried, isEmpty);
        expect(store.read<Map<String, dynamic>>('usage'), isEmpty, reason: 'and the reset is remembered');
      },
    );

    test('a month is the calendar month', () {
      const u = ProfileUsage(days: {'2026-11-30': 1, '2026-12-01': 10, '2026-12-27': 100});
      expect(u.inMonth(DateTime(2026, 12, 27)), 110);
      expect(u.onDay(DateTime(2026, 12, 27)), 100);
      expect(u.inMonth(DateTime(2027)), 0);
    });
  });

  group('limits', () {
    const limit = DataLimit(bytes: 100, period: LimitPeriod.day);

    test('are saved, given to the core, and follow an edited server', () async {
      final store = AppStore.memory({});
      final engine = _Feeder();
      final c = make(store, engine);
      c.read(limitsProvider.notifier).set('a', limit);
      expect(engine.limits['a']!.toJson(), {'bytes': 100, 'period': 'day', 'action': 'stop'});
      c.read(limitsProvider.notifier).moved('a', 'b');
      expect(engine.limits.keys, ['b']);
      final again = make(store, _Feeder());
      expect(again.read(limitsProvider)['b']!.bytes, 100);
      c.read(limitsProvider.notifier).set('b', null);
      expect(engine.limits, isEmpty);
      expect(store.read<Map<String, dynamic>>('limits'), isEmpty);
    });

    test('and the count go when the user deletes the server', () async {
      final engine = _Feeder()..carried['a'] = const ServerUsage(total: DataAmount(1, 1));
      final c = make(
        AppStore.memory({
          'profiles': [_profile.raw],
        }),
        engine,
      );
      await settle();
      c.read(limitsProvider.notifier).set('a', limit);
      c.read(profilesProvider.notifier).remove('a');
      await settle();
      expect(engine.limits, isEmpty);
      expect(engine.carried, isEmpty);
      expect(c.read(profileUsageProvider), isEmpty);
    });

    test('a used-up one blocks until its period ends or it is paused; one that only warns never does', () {
      final now = DateTime(2026, 12, 31, 12);
      const used = ProfileUsage(days: {'2026-12-31': 100});
      expect(limitBlocks(limit, used, now), isTrue);
      expect(limitBlocks(limit, const ProfileUsage(days: {'2026-12-31': 99}), now), isFalse);
      expect(limitBlocks(limit, used, DateTime(2027)), isFalse);
      expect(limitBlocks(const DataLimit(bytes: 100, period: LimitPeriod.day, stop: false), used, now), isFalse);
      final paused = limit.pausedTill(limit.resetsAt(now));
      expect(paused.pausedUntil, DateTime(2027));
      expect(limitBlocks(paused, used, now), isFalse);
      expect(const DataLimit(bytes: 1).resetsAt(now), DateTime(2027));
    });

    test('Automatic starts on a server with data left, when there is one', () {
      ProfileInfo p(String id, int ms) =>
          ProfileInfo.fromJson({'id': id, 'name': id, 'protocol': 'trojan', 'server': '$id.example', 'port': 443})
              .copyWith(latencyMs: ms);
      final plan = planConnection([p('fast', 10), p('slow', 90)], null, (_) => null, spent: {'fast'})!;
      expect(plan.primary.id, 'slow');
      expect(plan.fallbacks.single.id, 'fast');
      expect(
        planConnection([p('fast', 10), p('slow', 90)], 'fast', (_) => null, spent: {'fast'})!.primary.id,
        'fast',
        reason: 'the user picked it',
      );
    });

    test('amounts are read as people type them', () {
      expect(parseAmount('1.5'), 1.5);
      expect(parseAmount(' 1,5 '), 1.5);
      expect(parseAmount('۲٫۵'), 2.5);
      expect(parseAmount('٣'), 3);
      expect(parseAmount('४'), 4);
      for (final bad in ['', '0', '-1', 'x', '1.2.3', 'Infinity', 'NaN']) {
        expect(parseAmount(bad), isNull, reason: bad);
      }
    });
  });

  group('under the server name', () {
    Widget app(ProviderContainer c, {Locale locale = const Locale('en')}) => UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ProfileSubtitle(_profile)),
      ),
    );

    testWidgets('shows the address alone until data went through, then how much, in KB, MB or GB', (tester) async {
      final store = AppStore.memory({
        'usage': {
          'a': {'up': 1, 'down': 1},
        },
      });
      final c = ProviderContainer(
        overrides: [storeProvider.overrideWithValue(store), engineProvider.overrideWithValue(_Feeder())],
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(app(c));
      expect(find.text('a.example:443'), findsOneWidget);
      expect(find.text('2 B used'), findsOneWidget);

      Future<void> set(int bytes) async {
        c.read(profileUsageProvider.notifier).state = {'a': ProfileUsage(down: bytes)};
        await tester.pump();
      }

      await set(1536 * 1024);
      expect(find.text('1.5 MB used'), findsOneWidget);
      await set(5 * 1024 * 1024 * 1024);
      expect(find.text('5.0 GB used'), findsOneWidget);
      await set(0);
      expect(find.byKey(const Key('profile-usage')), findsNothing);
      expect(find.text('a.example:443'), findsOneWidget);
    });

    testWidgets('is worded in the language of the app', (tester) async {
      final store = AppStore.memory({
        'usage': {
          'a': {'up': 0, 'down': 3 * 1024 * 1024},
        },
      });
      final c = ProviderContainer(
        overrides: [storeProvider.overrideWithValue(store), engineProvider.overrideWithValue(_Feeder())],
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(app(c, locale: const Locale('ru')));
      expect(find.textContaining('3.0 MB'), findsOneWidget);
      expect(find.text('Использовано 3.0 MB'), findsOneWidget);
    });
  });
}
