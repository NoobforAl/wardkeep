import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../engine/engine.dart';
import '../../l10n/l10n.dart';
import '../../state/ipdb_state.dart';
import '../../state/providers.dart';
import '../insets.dart';
import '../layout.dart';
import '../motion.dart';
import '../widgets/ltr_text.dart';
import '../widgets/notice.dart';
import 'bypass_screen.dart';
import 'dns_screen.dart';
import 'ipdb_screen.dart';
import 'logs_screen.dart';
import 'network_tiles.dart';
import 'privacy_screen.dart';
import 'profiles_screen.dart';
import 'split_tunnel_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final settings = ref.watch(settingsProvider);
    final ctrl = ref.read(settingsProvider.notifier);
    final bypassEntries = ref.watch(bypassListsProvider).where((b) => b.enabled).fold<int>(0, (n, b) => n + b.entries);
    void open(Widget page) => Navigator.of(context).push(AppRoute<void>(builder: (_) => page));
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: withBottomInset(context, const EdgeInsets.only(bottom: 32)),
            children: [
              _Header(l.settingsServers),
              _Group([
                ListTile(
                  leading: const Icon(Icons.dns_outlined),
                  title: Text(l.manageServers),
                  subtitle: Text(l.manageServersHint),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => open(const ProfilesScreen()),
                ),
              ]),
              _Header(l.settingsConnection),
              _Group([
                SwitchListTile(
                  secondary: const Icon(Icons.vpn_lock_rounded),
                  title: Text(l.vpnMode),
                  subtitle: Text(l.vpnModeHint),
                  value: settings.tunMode,
                  onChanged: (v) => ctrl.update((s) => s.copyWith(tunMode: v)),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.lan_outlined),
                  title: Text(l.systemProxy),
                  subtitle: Text(l.systemProxyHint),
                  value: settings.systemProxy,
                  onChanged: settings.tunMode ? null : (v) => ctrl.update((s) => s.copyWith(systemProxy: v)),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.autorenew_rounded),
                  title: Text(l.autoSwitch),
                  subtitle: Text(l.autoSwitchHint),
                  value: settings.autoFailover,
                  onChanged: (v) => ctrl.update((s) => s.copyWith(autoFailover: v)),
                ),
                if (Platform.isAndroid)
                  ListTile(
                    leading: const Icon(Icons.verified_user_outlined),
                    title: Text(l.alwaysOnTitle),
                    subtitle: Text(l.alwaysOnHint),
                    trailing: const Icon(Icons.open_in_new_rounded),
                    onTap: () => _openVpnSettings(context),
                  ),
              ]),
              _Header(l.settingsNetwork),
              _Group([
                ...networkTiles(context, ref, settings),
                ListTile(
                  leading: const Icon(Icons.hub_outlined),
                  title: Text(l.remoteDns),
                  subtitle: LtrText(dnsSummary(l, settings)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => open(const DnsScreen()),
                ),
              ]),
              _Header(l.settingsRouting),
              _Group([
                SwitchListTile(
                  secondary: const Icon(Icons.devices_other_rounded),
                  title: Text(l.bypassLan),
                  subtitle: Text(l.bypassLanHint),
                  value: settings.bypassLan,
                  onChanged: (v) => ctrl.update((s) => s.copyWith(bypassLan: v)),
                ),
                ListTile(
                  leading: const Icon(Icons.alt_route_rounded),
                  title: Text(l.bypassTitle),
                  subtitle: Text(bypassEntries == 0 ? l.bypassListsHint : l.bypassListsInUse(bypassEntries)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => open(const BypassScreen()),
                ),
                if (Platform.isAndroid)
                  ListTile(
                    leading: const Icon(Icons.call_split_rounded),
                    title: Text(l.splitTunneling),
                    subtitle: Text(switch (settings.splitMode) {
                      'include' => l.splitSummaryOnly(settings.splitApps.length),
                      'exclude' => l.splitSummaryBypass(settings.splitApps.length),
                      _ => l.splitSummaryOff,
                    }),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    enabled: settings.tunMode,
                    onTap: () => open(const SplitTunnelScreen()),
                  ),
              ]),
              _Header(l.settingsPrivacy),
              _Group([
                SwitchListTile(
                  secondary: const Icon(Icons.travel_explore_rounded),
                  title: Text(l.exitTitle),
                  subtitle: Text(l.exitHint),
                  value: settings.showExit,
                  onChanged: (v) => ctrl.update((s) => s.copyWith(showExit: v)),
                ),
                ListTile(
                  leading: const Icon(Icons.storage_rounded),
                  title: Text(l.ipdbTitle),
                  subtitle: Text(ipDbSubtitle(l, ref.watch(ipDbProvider))),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => open(const IpDbScreen()),
                ),
              ]),
              _Header(l.settingsApp),
              _Group([
                ListTile(
                  leading: const Icon(Icons.translate_rounded),
                  title: Text(l.language),
                  subtitle: Text(
                    settings.language.isEmpty
                        ? l.languageSystem
                        : supportedLanguages.where((e) => e.$1 == settings.language).map((e) => e.$2).firstOrNull ??
                              settings.language,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickLanguage(context, ref, settings.language),
                ),
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: Text(l.appearance),
                  // The choice sits under the title, so the title never has to wrap.
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<String>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: 'dark',
                                icon: const Icon(Icons.dark_mode_outlined),
                                tooltip: l.themeDark,
                              ),
                              ButtonSegment(
                                value: 'system',
                                icon: const Icon(Icons.brightness_auto_outlined),
                                tooltip: l.themeSystem,
                              ),
                              ButtonSegment(
                                value: 'light',
                                icon: const Icon(Icons.light_mode_outlined),
                                tooltip: l.themeLight,
                              ),
                            ],
                            selected: {settings.theme},
                            onSelectionChanged: (v) => ctrl.update((s) => s.copyWith(theme: v.first)),
                          ),
                        ),
                        // The icons alone do not say what "A" or the sun mean; tooltips need a long press.
                        Padding(
                          padding: const EdgeInsetsDirectional.only(top: 6, start: 4),
                          child: Text(
                            switch (settings.theme) {
                              'light' => l.themeLight,
                              'system' => l.themeSystem,
                              _ => l.themeDark,
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.power_settings_new_rounded),
                  title: Text(l.stopOnClose),
                  value: settings.stopOnClose,
                  onChanged: (v) => ctrl.update((s) => s.copyWith(stopOnClose: v)),
                ),
                if (Platform.isWindows)
                  SwitchListTile(
                    secondary: const Icon(Icons.web_asset_off_outlined),
                    title: Text(l.keepInTray),
                    subtitle: Text(l.keepInTrayHint),
                    value: settings.keepInTray,
                    onChanged: (v) => ctrl.update((s) => s.copyWith(keepInTray: v)),
                  ),
              ]),
              _Header(l.settingsLogging),
              _Group([
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text(l.tooltipLogs),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => open(const LogsScreen()),
                ),
                ListTile(
                  key: const Key('debug-logging'),
                  leading: const Icon(Icons.bug_report_outlined),
                  title: Text(l.debugLogging),
                  subtitle: Text(_loggingSummary(context, settings, ref.watch(loggingModeProvider).value)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickLogLevel(context, ref, settings.activeLogLevel()),
                ),
                SwitchListTile(
                  key: const Key('notify-errors'),
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: Text(l.notifyErrors),
                  subtitle: Text(l.notifyErrorsHint),
                  value: settings.notifyErrors,
                  onChanged: (v) => ctrl.update((s) => s.copyWith(notifyErrors: v)),
                ),
              ]),
              _About(ref.watch(appVersionProvider).value ?? '', onPrivacy: () => open(const PrivacyScreen())),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _openVpnSettings(BuildContext context) async {
  final l = context.l10n;
  final opened = await const MethodChannel('wardkeep/core').invokeMethod<bool>('openVpnSettings') ?? false;
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.openVpnSettingsFallback)));
  }
}

/// The name of a log level of "Debug logging" ('' is off).
String _logLevelName(AppLocalizations l, String level) => switch (level) {
  'info' => l.logLevelInfo,
  'debug' => l.logLevelDebug,
  'trace' => l.logLevelTrace,
  _ => l.debugLoggingOff,
};

/// "Debug logging" in a line or two: the level chosen and until when, and the level the core reports.
String _loggingSummary(BuildContext context, SettingsState settings, LoggingMode? core) {
  final l = context.l10n;
  final level = settings.activeLogLevel();
  final until = DateTime.tryParse(settings.logUntil)?.toLocal();
  final chosen = level.isEmpty || until == null
      ? l.debugLoggingOff
      : l.debugLoggingUntil(
          _logLevelName(l, level),
          DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag()).add_Hm().format(until),
        );
  if (core == null || core.effectiveLevel.isEmpty) return chosen;
  return '$chosen\n${l.debugLoggingCore(core.effectiveLevel, core.mode)}';
}

/// "Debug logging": off or a level, with what it costs said first.
Future<void> _pickLogLevel(BuildContext context, WidgetRef ref, String current) async {
  final l = context.l10n;
  final picked = await showDialog<String>(
    animationStyle: softAnimation,
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(l.debugLogging),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Notice(tone: NoticeTone.warning, message: l.debugLoggingWarning),
        ),
        RadioGroup<String>(
          groupValue: current,
          onChanged: (v) => Navigator.pop(context, v),
          child: Column(
            children: [
              for (final level in SettingsState.logLevels)
                RadioListTile<String>(value: level, title: Text(_logLevelName(l, level))),
            ],
          ),
        ),
      ],
    ),
  );
  if (picked != null && picked != current) ref.read(settingsProvider.notifier).setLogLevel(picked);
}

/// The language of the app: the system's, or one of the translations (each shown in its own language).
Future<void> _pickLanguage(BuildContext context, WidgetRef ref, String current) async {
  final l = context.l10n;
  final picked = await showDialog<String>(
    animationStyle: softAnimation,
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(l.language),
      children: [
        RadioGroup<String>(
          groupValue: current,
          onChanged: (v) => Navigator.pop(context, v),
          child: Column(
            children: [
              for (final option in [('', l.languageSystem), ...supportedLanguages])
                RadioListTile<String>(value: option.$1, title: Text(option.$2)),
            ],
          ),
        ),
      ],
    ),
  );
  if (picked != null) ref.read(settingsProvider.notifier).update((s) => s.copyWith(language: picked));
}

/// A rounded card holding one section's rows.
class _Group extends StatelessWidget {
  const _Group(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final divider = Divider(indent: 56, color: Theme.of(context).colorScheme.outlineVariant);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[if (i > 0) divider, children[i]],
          ],
        ),
      ),
    );
  }
}

/// The app's shield, name, version and license, centered at the end of the page (not a row in a card), with the
/// privacy policy under them.
class _About extends StatelessWidget {
  const _About(this.version, {required this.onPrivacy});

  /// '' while unknown: the version is left out.
  final String version;
  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      key: const Key('settings-about'),
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 8),
      child: Column(
        children: [
          Semantics(excludeSemantics: true, child: Image.asset('assets/shield.png', width: 64, height: 64)),
          const SizedBox(height: 12),
          Text(
            l.appName,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              if (version.isNotEmpty)
                DecoratedBox(
                  key: const Key('settings-version'),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    child: Text(
                      l.aboutVersion(version),
                      style: theme.textTheme.labelMedium?.copyWith(color: colors.onSecondaryContainer),
                    ),
                  ),
                ),
              Text(l.aboutLicense, style: theme.textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            key: const Key('settings-privacy'),
            onPressed: onPrivacy,
            icon: const Icon(Icons.privacy_tip_outlined, size: 18),
            label: Text(l.privacyTitle),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 22, 32, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}
