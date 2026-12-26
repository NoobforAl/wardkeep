import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardkeep/engine/engine.dart';
import 'package:wardkeep/engine/mock_engine.dart';
import 'package:wardkeep/l10n/l10n.dart';
import 'package:wardkeep/state/providers.dart';
import 'package:wardkeep/state/store.dart';
import 'package:wardkeep/ui/screens/import_screen.dart';
import 'package:wardkeep/ui/screens/profile_editor_screen.dart';
import 'package:wardkeep/ui/theme.dart';

const _plain = WarningSpec(code: 'SS_PLAIN', text: 'general');
const _none = WarningSpec(code: 'NO_ENCRYPTION', text: 'own');
const _insecure = WarningSpec(code: 'TLS_INSECURE', text: 'switch');

class _Engine extends MockEngine {
  @override
  Future<List<ProtocolFormSpec>> forms() async => const [
    ProtocolFormSpec(
      protocol: 'shadowsocks',
      label: 'Shadowsocks',
      warnings: [_plain],
      fields: [FormFieldSpec(key: 'tls.insecure', label: 'Insecure', kind: 'bool', warning: _insecure)],
    ),
  ];
  @override
  Future<Map<String, String>> profileValues(ProfileInfo profile) async => {'tls.insecure': 'true'};
  @override
  Future<List<WarningSpec>> warnings(ProfileInfo profile) async => const [_none, _insecure];
}

Widget _app(Widget home) => ProviderScope(
  overrides: [storeProvider.overrideWithValue(AppStore.memory()), engineProvider.overrideWithValue(_Engine())],
  child: MaterialApp(
    theme: buildTheme(Brightness.dark),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  ),
);

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter-400.ttf').readAsBytesSync())));
    await inter.load();
  });

  testWidgets('the editor shows the warnings of this server, not only those of its protocol', (tester) async {
    final server = ProfileInfo.fromJson(const {
      'id': 'a',
      'name': 'A',
      'protocol': 'shadowsocks',
      'server': 'a.example.com',
      'port': 1,
    });
    await tester.pumpWidget(_app(ProfileEditorScreen(profile: server)));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('warning-NO_ENCRYPTION')), findsOneWidget);
    expect(find.byKey(const Key('warning-SS_PLAIN')), findsNothing, reason: 'the core left it out for this server');
    expect(find.byKey(const Key('warning-TLS_INSECURE')), findsOneWidget, reason: 'once, though both name it');
    // A switch's warning follows the switch, saved or not.
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('warning-TLS_INSECURE')), findsNothing);
    expect(find.byKey(const Key('warning-NO_ENCRYPTION')), findsOneWidget);
  });

  testWidgets('the list of file types is not broken inside a word', (tester) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        Consumer(
          builder: (context, _, _) => TextButton(onPressed: () => showImport(context), child: const Text('open')),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final hint = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.textContaining('.ovpn').first, matching: find.byType(RichText)),
    );
    final text = hint.text.toPlainText();
    for (final word in RegExp('[a-z]+').allMatches(text)) {
      final boxes = hint.getBoxesForSelection(TextSelection(baseOffset: word.start, extentOffset: word.end));
      expect(boxes.map((b) => b.top).toSet(), hasLength(1), reason: '"${word[0]}" is on two lines');
    }
  });
}
