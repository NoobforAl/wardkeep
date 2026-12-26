import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardkeep/engine/mock_engine.dart';
import 'package:wardkeep/l10n/l10n.dart';
import 'package:wardkeep/main.dart';
import 'package:wardkeep/state/providers.dart';
import 'package:wardkeep/state/store.dart';
import 'package:wardkeep/ui/screens/import_screen.dart';
import 'package:wardkeep/ui/screens/location_screen.dart';
import 'package:wardkeep/ui/screens/profiles_screen.dart';
import 'package:wardkeep/ui/screens/settings_screen.dart';
import 'package:wardkeep/ui/theme.dart';

/// Logical size, text scale and whether the screen is expected to keep the status in view.
const _screens = <(String, Size, double)>[
  ('phone', Size(412, 915), 1.0),
  ('small phone', Size(320, 568), 1.0),
  ('small phone, large text', Size(320, 568), 1.3),
  ('short', Size(360, 427), 1.3),
  ('tablet', Size(800, 1280), 1.0),
  ('phone, largest text', Size(412, 915), 2.0),
  ('small phone, largest text', Size(360, 640), 2.0),
];

void main() {
  // The app's own font: the test font is much wider, and lines would wrap that do not in the app.
  setUpAll(() async {
    final inter = FontLoader('Inter');
    for (final weight in [400, 500, 600, 700]) {
      inter.addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter-$weight.ttf').readAsBytesSync())));
    }
    await inter.load();
  });

  for (final (name, size, scale) in _screens) {
    testWidgets('home screen on a $name: nothing overflows, status and button are in view', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final store = AppStore.memory({
        'onboarded': true,
        'profiles': [
          {
            'id': 'a',
            'name': 'A server with a rather long name',
            'protocol': 'trojan',
            'server': 'a.example.com',
            'port': 443,
            'password': 'pw',
          },
        ],
      });
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            storeProvider.overrideWithValue(store),
            engineProvider.overrideWithValue(MockEngine(connectDelay: Duration.zero)),
          ],
          child: const WardkeepApp(),
        ),
      );
      await tester.pumpAndSettle();

      void check(String state) {
        expect(tester.takeException(), isNull, reason: '$state: layout overflow');
        final screen = Offset.zero & size;
        final status = tester.getRect(find.textContaining(RegExp('Not connected|Connected')).first);
        final button = tester.getRect(find.byType(InkWell).last);
        expect(screen.contains(button.center), isTrue, reason: '$state: the button is off screen');
        expect(
          status.bottom <= button.top,
          isTrue,
          reason: '$state: the status is behind the panel ($status vs $button)',
        );
        expect(status.top >= 0, isTrue, reason: '$state: the status is above the screen');
      }

      check('not connected');
      await tester.tap(find.text('Connect'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      // Connected, the Earth animates for as long as it lasts, so the screen never "settles": let the
      // flight and a few frames of the animation go by and check the layout with it running.
      await tester.pump(const Duration(seconds: 3));
      check('connected');
      await tester.tap(find.text('Disconnect'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpWidget(const SizedBox());
    });
  }

  // With a DNS server of the user's own, the connected screen has one line more: the speed must not end up behind the
  // panel. (A page taller than the screen scrolls, so there it only has to be reachable.)
  for (final (name, size, scale) in _screens) {
    testWidgets('connected with a custom DNS server on a $name: the speed is not cut off', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final store = AppStore.memory({
        'onboarded': true,
        'settings': {'remote_dns': 'tls://1.1.1.1'},
        'profiles': [
          {
            'id': 'a',
            'name': 'A server',
            'protocol': 'trojan',
            'server': 'a.example.com',
            'port': 443,
            'password': 'pw',
          },
        ],
      });
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            storeProvider.overrideWithValue(store),
            engineProvider.overrideWithValue(MockEngine(connectDelay: Duration.zero)),
          ],
          child: const WardkeepApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Connect'));
      // Frame by frame: the lines appear one after the other, each with its animation.
      for (var i = 0; i < 50; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.textContaining('DNS: '), findsOneWidget);
      final scroll = find.ancestor(of: find.textContaining('DNS: '), matching: find.byType(Scrollable)).first;
      // Not a drag: a finger on the globe turns it.
      final position = tester.state<ScrollableState>(scroll).position;
      // With large text a wider number can move to a second line, which appears softly: wait until the size is settled.
      double hidden() {
        position.jumpTo(position.maxScrollExtent);
        return tester.getRect(find.textContaining('B/s').last).bottom - (tester.getRect(scroll).bottom - 6);
      }

      for (var i = 0; i < 40 && hidden() > 0; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(hidden(), lessThanOrEqualTo(0));
      await tester.tap(find.text('Disconnect'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1)); // the store's delayed write
    });
  }

  // The numbers change every second; the block they are in changes its size softly, and must not cut them off meanwhile.
  testWidgets('the speed is never cut off while its numbers change', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppStore.memory({
      'onboarded': true,
      'profiles': [
        {'id': 'a', 'name': 'A server', 'protocol': 'trojan', 'server': 'a.example.com', 'port': 443, 'password': 'pw'},
      ],
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storeProvider.overrideWithValue(store),
          engineProvider.overrideWithValue(MockEngine(connectDelay: Duration.zero)),
        ],
        child: const WardkeepApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Connect'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    final widths = <double>{};
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final speed = find.byType(Wrap).last;
      final clip = tester.getRect(find.ancestor(of: speed, matching: find.byType(AnimatedSize)).first);
      final pills = tester
          .getRect(find.textContaining('B/s').first)
          .expandToInclude(tester.getRect(find.textContaining('B/s').last));
      widths.add(pills.width);
      // 32 before the first number (padding, icon, gap), 10 after the last.
      expect(pills.left - 32, greaterThanOrEqualTo(clip.left - 0.5));
      expect(pills.right + 10, lessThanOrEqualTo(clip.right + 0.5));
    }
    expect(widths.length, greaterThan(1), reason: 'the numbers never changed their width: nothing was tested');
    await tester.tap(find.text('Disconnect'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  // The other screens, on the screens most likely to overflow.
  for (final (name, size, scale) in _screens.where((s) => s.$2.width < 400)) {
    for (final (screenName, screen) in <(String, Widget)>[
      ('settings', const SettingsScreen()),
      ('manage servers', const ProfilesScreen()),
      ('locations', const LocationScreen()),
    ]) {
      testWidgets('$screenName on a $name: nothing overflows', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final store = AppStore.memory({
          'onboarded': true,
          'profiles': [
            {
              'id': 'a',
              'name': 'A server with a rather long name',
              'protocol': 'trojan',
              'server': 'a.example.com',
              'port': 443,
              'password': 'pw',
            },
            {
              'id': 't',
              'name': 'Tor (snowflake)',
              'protocol': 'tor',
              'server': '',
              'port': 0,
              'tor': {'builtin': 'snowflake'},
            },
          ],
        });
        await tester.pumpWidget(
          ProviderScope(
            overrides: [storeProvider.overrideWithValue(store), engineProvider.overrideWithValue(MockEngine())],
            child: MaterialApp(
              theme: buildTheme(Brightness.dark),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: screen,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('import screen on a $name: nothing overflows, the button can be reached', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            storeProvider.overrideWithValue(AppStore.memory()),
            engineProvider.overrideWithValue(MockEngine()),
          ],
          child: MaterialApp(
            theme: buildTheme(Brightness.dark),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Consumer(
              builder: (context, _, _) => TextButton(onPressed: () => showImport(context), child: const Text('open')),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // The page scrolls instead of overflowing, and the Import button is pinned under it.
      await tester.scrollUntilVisible(
        find.byKey(const Key('importFormats')),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.getRect(find.widgetWithText(FilledButton, 'Import')).bottom <= size.height, isTrue);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
