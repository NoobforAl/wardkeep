import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardkeep/engine/engine.dart';
import 'package:wardkeep/engine/mock_engine.dart';
import 'package:wardkeep/l10n/app_localizations.dart';
import 'package:wardkeep/state/providers.dart';
import 'package:wardkeep/state/store.dart';
import 'package:wardkeep/ui/screens/dns_screen.dart';
import 'package:wardkeep/ui/screens/onboarding_screen.dart';
import 'package:wardkeep/ui/screens/profile_editor_screen.dart';
import 'package:wardkeep/ui/widgets/ltr_text.dart';
import 'package:wardkeep/ui/widgets/profile_subtitle.dart';

/// Pages in a right-to-left language: mirrored, with addresses still readable.
void main() {
  Future<void> open(WidgetTester tester, Widget page, {String language = 'fa', double scale = 1}) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storeProvider.overrideWithValue(AppStore.memory()),
          engineProvider.overrideWithValue(MockEngine(connectDelay: Duration.zero)),
        ],
        child: MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Skip is in the corner where the language ends', (tester) async {
    await open(tester, const OnboardingScreen(), language: 'en');
    expect(tester.getCenter(find.byType(TextButton)).dx, greaterThan(180));
    await tester.pumpWidget(const SizedBox());
    await open(tester, const OnboardingScreen());
    expect(tester.getCenter(find.byType(TextButton)).dx, lessThan(180));
  });

  testWidgets('a resolver has its name and its address on the same side', (tester) async {
    await open(tester, const DnsScreen());
    final address = tester.widget<Text>(find.text('tls://1.1.1.1'));
    expect(address.textDirection, TextDirection.ltr);
    expect(address.textAlign, TextAlign.right);
  });

  testWidgets("a server's address is cut at its end, on the side of its name", (tester) async {
    const profile = ProfileInfo(id: 'a', name: 'A', protocol: 'trojan', server: 'a-long-name.example.com', port: 443);
    await open(tester, const Scaffold(body: SizedBox(width: 100, child: ProfileSubtitle(profile))));
    final address = tester.widget<Text>(find.text('a-long-name.example.com:443'));
    expect(address.textDirection, TextDirection.ltr);
    expect(address.textAlign, TextAlign.right);
  });

  testWidgets('LtrText follows the page: start or end', (tester) async {
    for (final (language, start, end) in const [
      ('en', TextAlign.left, TextAlign.right),
      ('fa', TextAlign.right, TextAlign.left),
    ]) {
      await open(tester, const Column(children: [LtrText('start'), LtrText('end', atEnd: true)]), language: language);
      expect(tester.widget<Text>(find.text('start')).textAlign, start, reason: language);
      expect(tester.widget<Text>(find.text('end')).textAlign, end, reason: language);
    }
  });

  testWidgets("the editor's first label is not cut off by the title bar, also with large text", (tester) async {
    const profile = ProfileInfo(
      id: 'a',
      name: 'A',
      protocol: 'trojan',
      server: 'a.example.com',
      port: 443,
      raw: {'name': 'A'},
    );
    await open(tester, const ProfileEditorScreen(profile: profile), language: 'en', scale: 1.3);
    expect(tester.getRect(find.text('Name')).top, greaterThanOrEqualTo(tester.getRect(find.byType(AppBar)).bottom));
  });
}
