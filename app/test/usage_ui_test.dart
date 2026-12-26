import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardkeep/engine/engine.dart';
import 'package:wardkeep/engine/mock_engine.dart';
import 'package:wardkeep/main.dart';
import 'package:wardkeep/state/providers.dart';
import 'package:wardkeep/state/store.dart';
import 'package:wardkeep/state/usage.dart';

const _gb = 1 << 30;

/// Set to a folder to save a picture of each step there, for looking at the design.
final _pictures = Platform.environment['USAGE_PICTURES'];

Future<void> _picture(WidgetTester tester, String name) async {
  if (_pictures == null) return;
  final view = tester.binding.renderViews.first;
  await tester.runAsync(() async {
    final image = await (view.debugLayer! as OffsetLayer).toImage(Offset.zero & view.size);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File('$_pictures/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<(MockEngine, AppStore)> _open(
  WidgetTester tester, {
  Size size = const Size(400, 860),
  double scale = 1,
  Map<String, dynamic> settings = const {},
  Map<String, dynamic> limits = const {},
  Map<String, dynamic>? info,
  String? selected = 'a',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final now = DateTime.now();
  final engine = MockEngine(connectDelay: Duration.zero);
  Map<String, int> days(int base) => {
    for (var i = 0; i < 14; i++) dayKey(DateTime(now.year, now.month, now.day - i)): base * ((i * 7) % 5 + 1) ~/ 5,
  };
  engine.carried['a'] = ServerUsage(total: const DataAmount(_gb, 41 * _gb), days: days(5 * _gb));
  engine.carried['b'] = ServerUsage(total: const DataAmount(0, 3 * _gb), days: days(_gb));
  final store = AppStore.memory({
    'onboarded': true,
    'settings': settings,
    'limits': limits,
    'selected': ?selected,
    'subscriptions': [
      if (info != null)
        {
          'id': 's',
          'name': 'Provider',
          'url': 'https://p.example/s',
          'info': info,
          'updated_at': now.toIso8601String(),
        },
    ],
    'profiles': [
      {
        'id': 'a',
        'name': 'Frankfurt, a rather long server name',
        'protocol': 'trojan',
        'server': 'a.example.com',
        'port': 443,
        'password': 'pw',
        if (info != null) 'group': 's',
      },
      {'id': 'b', 'name': 'Tokyo', 'protocol': 'trojan', 'server': 'b.example.com', 'port': 443, 'password': 'pw'},
    ],
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [storeProvider.overrideWithValue(store), engineProvider.overrideWithValue(engine)],
      child: const WardkeepApp(),
    ),
  );
  await tester.pumpAndSettle();
  return (engine, store);
}

/// Today is 1/5 of 5 GB (see _open): 1 GB.
Map<String, dynamic> _daily(num gb, {String action = 'stop'}) => {
  'a': {'bytes': (gb * _gb).round(), 'period': 'day', 'action': action},
};

final _card = find.byKey(const Key('usage-card'));

void main() {
  setUpAll(() async {
    for (final (family, files) in [
      (
        'Inter',
        [
          for (final w in [400, 500, 600, 700]) 'assets/fonts/Inter-$w.ttf',
        ],
      ),
      (
        'Vazirmatn',
        [
          for (final f in Directory('assets/fonts').listSync())
            if (f.path.contains('Vazirmatn') && f.path.endsWith('.ttf')) f.path,
        ],
      ),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
      }
      await loader.load();
    }
  });

  testWidgets('the connection page shows the use, or the limit with what is left', (tester) async {
    await _open(tester);
    expect(find.descendant(of: _card, matching: find.text('Today: 1.0 GB')), findsOneWidget);
    await _picture(tester, 'home-plain');
    await tester.pumpWidget(const SizedBox());
    await _open(tester, limits: _daily(4));
    expect(find.text('1.0 GB of 4.0 GB'), findsOneWidget);
    expect(find.text('Today · 3.0 GB left'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    await _picture(tester, 'home-limit');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a provider\'s allowance is shown when the user set no limit', (tester) async {
    await _open(tester, info: {'upload': 0, 'download': 45 * _gb, 'total': 50 * _gb});
    expect(find.text('45.0 GB of 50.0 GB'), findsOneWidget);
    expect(find.textContaining('Almost used up'), findsOneWidget);
    await tester.pump(const Duration(seconds: 30)); // the first check for a refresh of the subscription
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a limit is set from the card, saved and given to the core', (tester) async {
    final (engine, store) = await _open(tester);
    await tester.tap(_card);
    await tester.pumpAndSettle();
    await _picture(tester, 'sheet-plain');
    await tester.scrollUntilVisible(find.text('Set a data limit'), 100, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Set a data limit'));
    await tester.pumpAndSettle();
    await _picture(tester, 'editor');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter an amount greater than 0'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '1,5');
    await tester.tap(find.text('Per day'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(engine.limits['a']!.toJson(), {'bytes': _gb * 3 ~/ 2, 'period': 'day', 'action': 'stop'});
    expect((store.read<Map<String, dynamic>>('limits')!['a'] as Map)['bytes'], _gb * 3 ~/ 2);
    expect(find.text('1.0 GB of 1.5 GB'), findsWidgets);
    await _picture(tester, 'sheet-limit');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('connecting to a server over its limit asks first', (tester) async {
    final (engine, _) = await _open(tester, limits: _daily(0.5));
    expect(find.text('Today · Limit reached'), findsOneWidget);
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    expect(find.textContaining('has used 1.0 GB of 512 MB'), findsOneWidget);
    await _picture(tester, 'over-limit');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Not connected'), findsWidgets);

    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Connect anyway'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 2));
    expect(engine.limits['a']!.pausedUntil!.isAfter(DateTime.now()), isTrue);
    expect(find.text('Disconnect'), findsOneWidget);
    expect(find.text('Limit off until it resets'), findsOneWidget);
    await _picture(tester, 'home-connected');
    await tester.tap(find.text('Disconnect'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a bar of the chart names its day', (tester) async {
    await _open(tester);
    await tester.tap(_card);
    await tester.pumpAndSettle();
    String day() => tester.widget<Text>(find.byKey(const Key('usage-day'))).data!;
    expect(day(), 'Today: 1.0 GB');
    final chart = tester.getRect(find.byKey(const Key('usage-chart')));
    await tester.tapAt(chart.centerLeft + const Offset(4, 0));
    await tester.pump();
    expect(day(), isNot(startsWith('Today')));
    await tester.pumpWidget(const SizedBox());
  });

  // Every screen of the feature, where text is long, large or runs from right to left.
  for (final (name, size, scale, settings) in [
    ('small phone', const Size(320, 640), 1.3, {'language': 'ru'}),
    ('phone in Persian, light', const Size(360, 780), 1.0, {'language': 'fa', 'theme': 'light'}),
    ('phone with very large text', const Size(360, 780), 2.0, {'language': 'vi'}),
    ('computer', const Size(1280, 800), 1.0, <String, dynamic>{}),
  ]) {
    testWidgets('fits on a $name', (tester) async {
      await _open(
        tester,
        size: size,
        scale: scale,
        settings: settings,
        limits: _daily(1.1),
        info: {'upload': 0, 'download': 12 * _gb, 'total': 50 * _gb},
      );
      expect(tester.takeException(), isNull);
      await _picture(tester, '$name-home');
      await tester.ensureVisible(_card);
      await tester.tap(_card);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _picture(tester, '$name-sheet');
      final button = find.byIcon(Icons.speed_rounded);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _picture(tester, '$name-editor');
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Automatic shows all servers together', (tester) async {
    await _open(tester, selected: null);
    await tester.tap(_card);
    await tester.pumpAndSettle();
    expect(find.text('All servers'), findsOneWidget);
    expect(find.text('Tokyo'), findsOneWidget);
    await _picture(tester, 'sheet-all');
    await tester.pumpWidget(const SizedBox());
  });
}
