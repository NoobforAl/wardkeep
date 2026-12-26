import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engine/engine.dart';
import '../../l10n/errors.dart';
import '../../l10n/l10n.dart';
import '../../state/dns_state.dart';
import '../../state/geo_data.dart';
import '../../state/location.dart';
import '../../state/providers.dart';
import '../layout.dart';
import '../motion.dart';
import '../theme.dart';
import '../widgets/country_flag.dart';
import '../widgets/credentials_dialog.dart';
import '../widgets/earth_globe.dart';
import '../widgets/hop_info.dart';
import '../widgets/star_field.dart';
import '../widgets/usage_sheet.dart';
import 'devices_screen.dart';
import 'dns_screen.dart';
import 'import_screen.dart';
import 'location_screen.dart';
import 'profiles_screen.dart';
import 'settings_screen.dart';

/// The one screen of the app: how safe you are, where you exit, one button.
/// Locations and settings open from here and close with Back; there is no
/// navigation bar.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conn = ref.watch(connectionProvider);
    final scheme = Theme.of(context).colorScheme;

    // Tell the user when the core switched profiles on its own, and why.
    ref.listen(connectionProvider.select((s) => s.failover), (prev, next) {
      if (next == null || next.at == prev?.at) return;
      final profiles = ref.read(profilesProvider);
      String name(String id) => profiles.where((p) => p.id == id).firstOrNull?.name ?? id;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          content: Text(
            next.code == 'DATA_LIMIT'
                ? context.l10n.limitSwitchedToast(name(next.to), name(next.from))
                : context.l10n.failoverToast(name(next.to), name(next.from)),
          ),
        ),
      );
    });

    final wide = isWide(context);
    return Scaffold(
      body: AnimatedContainer(
        duration: soft(context, 900),
        curve: softCurve,
        // A wash of the status colour fading into the page: calm when off, green when safe.
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(
                statusColor(conn.status, scheme).withValues(alpha: 0.14),
                scheme.surface,
              ),
              scheme.surface,
            ],
            stops: const [0, 0.7],
          ),
        ),
        child: CustomPaint(
          painter: const StarFieldPainter(),
          child: LayoutBuilder(
            builder: (context, box) {
              if (wide) return _WideBody(scheme: scheme);
              final geometry = _Geometry(
                box,
                MediaQuery.paddingOf(context).top,
                MediaQuery.textScalerOf(context),
                connected: conn.status == ConnStatus.connected,
                route: conn.status == ConnStatus.connected && conn.torPath.isNotEmpty,
                dns: !isDefaultDns(ref.watch(settingsProvider.select((s) => s.remoteDns))),
              );
              // The globe and the status sit at fixed places. Where they do not fit (a short screen,
              // a landscape phone, large text) the page scrolls instead of hiding behind the panel. It is as
              // tall as the status really is: a long country name takes two lines, which no estimate knows.
              final page = ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: box.maxWidth,
                  minHeight: math.max(box.maxHeight, geometry.bottom),
                ),
                child: Stack(
                  children: [
                    // The Earth is the picture; the status hangs under it.
                    // The status block grows when connected, so the globe and the block glide to their
                    // new places instead of jumping.
                    AnimatedPositioned(
                      duration: soft(context, 800),
                      curve: softCurve,
                      left: geometry.left,
                      top: geometry.top,
                      width: geometry.diameter,
                      height: geometry.diameter,
                      child: _Earth(state: conn),
                    ),
                    AnimatedPadding(
                      duration: soft(context, 800),
                      curve: softCurve,
                      padding: EdgeInsets.only(top: geometry.contentTop, bottom: 12),
                      child: Center(
                        heightFactor: 1,
                        child: ConstrainedBox(
                          // On a wide window the same screen stays one narrow column.
                          constraints: const BoxConstraints(maxWidth: _columnWidth),
                          child: _Hero(state: conn),
                        ),
                      ),
                    ),
                  ],
                ),
              );
              return Stack(
                children: [
                  SingleChildScrollView(child: page),
                  SafeArea(
                    bottom: false,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: _columnWidth),
                        child: const _TopBar(),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      // In the footer slot so that toasts appear above the panel, not over the button.
      // It is not navigation: nothing here switches pages.
      bottomNavigationBar: wide
          ? null
          : SafeArea(
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _columnWidth),
                  // A long error, large text or a small screen must not push the page off: the panel
                  // takes at most half the height and scrolls.
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.5),
                    child: SingleChildScrollView(
                      child: _BottomPanel(state: conn, scheme: scheme),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

const _columnWidth = 480.0;

/// Connects, cancels or disconnects, asking for a password first when the
/// server needs one.
Future<void> _toggle(BuildContext context, WidgetRef ref) async {
  final ctrl = ref.read(connectionProvider.notifier);
  if (ref.read(connectionPlanProvider) == null || ref.read(connectionProvider).status == ConnStatus.disconnecting) {
    return;
  }
  final profile = ref.read(selectedProfileProvider);
  if (!ctrl.isActive && profile != null && profile.needsCredentials && !profile.hasCredentials) {
    if (!await askCredentials(context, ref, profile)) return;
  }
  if (!ctrl.isActive && profile != null && context.mounted && !await confirmOverLimit(context, ref, profile)) return;
  unawaited(ctrl.toggle());
}

/// The country the connection exits in: what the service saw, else the guess from
/// the server's name; null for Tor, when not connected, or when unknown.
String? _exitCode(WidgetRef ref, EngineState conn) {
  if (conn.status != ConnStatus.connected) return null;
  final active = ref.watch(profilesProvider).where((p) => p.id == conn.activeProfileId).firstOrNull;
  if (active == null || active.protocol == 'tor' || active.isMesh) return null;
  return ref.watch(exitProvider)?.country ?? ref.watch(profileCountryProvider)(active);
}

/// Where things sit: the globe and the status block under it form one group, centred (a little
/// above the middle) between the top bar and the bottom panel.
class _Geometry {
  factory _Geometry(
    BoxConstraints box,
    double safeTop,
    TextScaler text, {
    required bool connected,
    bool route = false,
    bool dns = false,
  }) {
    // The status block: a title and a chip, or (connected) also the clock, the speed and a DNS server
    // of the user's own; as large as the text is.
    const topBar = 54.0, minGlobe = 56.0;
    final status =
        ((connected ? 192.0 : 100.0) + (route ? _TorRoute.height + 40 : 0) + (connected && dns ? 32 : 0)) *
        math.min(text.scale(1), 1.6);
    final region = box.maxHeight - safeTop - topBar;
    final gap = region < 330 ? 10.0 : 22.0; // on a short screen the globe and its status huddle
    final diameter = math.max(minGlobe, math.min(math.min(box.maxWidth * 0.74, 400.0), region - gap - status));
    final free = math.max(0.0, region - (diameter + gap + status));
    final top = safeTop + topBar + free * 0.38;
    return _Geometry._(diameter, (box.maxWidth - diameter) / 2, top, gap, top + diameter + gap + status + 12);
  }

  _Geometry._(this.diameter, this.left, this.top, this._gap, this.bottom);

  final double diameter, left, top;
  final double _gap;

  /// Where the status block ends: the page is at least this tall.
  final double bottom;

  /// Below the globe: nothing is written on the Earth.
  double get contentTop => top + diameter + _gap;
}

/// The computer layout: a rail of destinations on the left (the connection, the servers, the settings, so
/// the settings need no button to find) and, beside it, the page. The page has a Navigator of its own, so a
/// page opened from it (the list of locations, an editor) fills that part and the rail stays in view.
/// The connection page is a column of controls beside the Earth, as large as the window allows.
class _WideBody extends StatefulWidget {
  const _WideBody({required this.scheme});

  final ColorScheme scheme;

  @override
  State<_WideBody> createState() => _WideBodyState();
}

class _WideBodyState extends State<_WideBody> {
  /// 0 the connection, 1 the servers, 2 the settings.
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = widget.scheme;
    return Row(
      children: [
        NavigationRail(
          selectedIndex: _page,
          onDestinationSelected: (i) => setState(() => _page = i),
          labelType: NavigationRailLabelType.all,
          minWidth: 88,
          groupAlignment: -1,
          backgroundColor: scheme.surface.withValues(alpha: 0.8),
          leading: Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 20),
            child: Tooltip(
              message: l.appName,
              child: Icon(Icons.shield_rounded, color: scheme.primary, size: 28),
            ),
          ),
          destinations: [
            NavigationRailDestination(
              icon: const Icon(Icons.public_outlined),
              selectedIcon: const Icon(Icons.public_rounded),
              label: Text(l.buttonConnect),
            ),
            NavigationRailDestination(
              icon: const Icon(Icons.dns_outlined),
              selectedIcon: const Icon(Icons.dns_rounded),
              label: Text(l.settingsServers),
            ),
            NavigationRailDestination(
              icon: const Icon(Icons.tune_outlined),
              selectedIcon: const Icon(Icons.tune_rounded),
              label: Text(l.settingsTitle),
            ),
          ],
        ),
        VerticalDivider(width: 1, color: scheme.outlineVariant),
        Expanded(
          // A new Navigator for each destination: choosing one in the rail goes back to its first page.
          child: _PageNavigator(
            key: ValueKey(_page),
            // A function: this build runs every second, and a route made here and not used would never be disposed.
            first: switch (_page) {
              1 => () => AppRoute<void>(builder: (_) => const ProfilesScreen()),
              2 => () => AppRoute<void>(builder: (_) => const SettingsScreen()),
              _ => () => MaterialPageRoute<void>(builder: (_) => _ConnectionPage(scheme: scheme)),
            },
          ),
        ),
      ],
    );
  }
}

/// The Navigator of the content beside the rail. Escape goes back a page.
class _PageNavigator extends StatefulWidget {
  const _PageNavigator({super.key, required this.first});

  /// Makes the page the Navigator starts with; called once.
  final Route<void> Function() first;

  @override
  State<_PageNavigator> createState() => _PageNavigatorState();
}

class _PageNavigatorState extends State<_PageNavigator> {
  final _key = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return ShellScope(
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): () => _key.currentState?.maybePop()},
        child: Focus(
          autofocus: true,
          child: Navigator(key: _key, onGenerateRoute: (_) => widget.first()),
        ),
      ),
    );
  }
}

/// The connection on a computer: the status, where to connect and the button in a column, the Earth beside it.
class _ConnectionPage extends ConsumerWidget {
  const _ConnectionPage({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(connectionProvider);
    return LayoutBuilder(
      builder: (context, box) {
        // The column grows a little with the window; the column and the Earth are one group in the middle.
        final side = (box.maxWidth * 0.3).clamp(400.0, 480.0);
        final globe = math.max(180.0, math.min(math.min(box.maxWidth - side - 72, box.maxHeight * 0.88), 1100.0));
        return Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: side,
                height: box.maxHeight,
                child: LayoutBuilder(
                  builder: (context, col) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: col.maxHeight),
                      // The status and the card to connect from are one group in the middle of the column.
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _Hero(state: state),
                              const SizedBox(height: 28),
                              _BottomPanel(state: state, scheme: scheme, floating: true),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 24),
              SizedBox(
                width: globe,
                height: globe,
                child: _Earth(state: state),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The Earth. Not connected: it shows where you really are (red). Connecting and connected:
/// it flies to the exit country (gold, then teal) with an arc from where you are.
class _Earth extends ConsumerWidget {
  const _Earth({required this.state});

  final EngineState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    (double, double)? centerOf(String? code) => code == null ? null : countryCenters[code];

    // Where you are: only when address lookups are allowed (Settings).
    final allowed = ref.watch(settingsProvider.select((s) => s.showExit));
    final home = allowed ? centerOf(ref.watch(homeProvider)?.country) : null;

    // Where the connection exits: what the service saw once connected; while connecting, the
    // country of the server about to be used (a guess from its name or address).
    String? exitCode;
    if (state.status == ConnStatus.connected) {
      exitCode = _exitCode(ref, state);
    } else if (state.status == ConnStatus.connecting) {
      final primary = ref.watch(connectionPlanProvider)?.primary;
      if (primary != null && primary.protocol != 'tor' && !primary.isMesh) {
        exitCode = ref.watch(profileCountryProvider)(primary);
      }
    }

    // A Tor circuit: the route runs through its relays (bridge or entry, middle) to the exit relay.
    final hops = state.status == ConnStatus.connected ? state.torPath : const <TorHop>[];
    // The relays in between that can be placed on the map, and which hop of the circuit each one is.
    final viaHop = [
      for (var i = 0; i < hops.length - 1; i++)
        if (centerOf(hops[i].country) != null) i,
    ];
    final via = [for (final i in viaHop) centerOf(hops[i].country)!];
    final exitAt = hops.isEmpty ? centerOf(exitCode) : centerOf(hops.last.country);

    // The marker's colour (gold, then teal) melts from one to the next instead of switching.
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: statusColor(state.status, scheme)),
      duration: soft(context, 900),
      curve: softCurve,
      builder: (context, exitColor, _) => EarthBackdrop(
        home: home,
        exit: exitAt,
        via: via,
        // Touch a dot: what it is, where, and what it does with the traffic.
        onSpotTap: (spot, index) {
          switch (spot) {
            case GlobeSpot.home:
              unawaited(showHopInfo(context, ref, HopKind.you));
            case GlobeSpot.via:
              final hop = hops[viaHop[index]];
              unawaited(showHopInfo(context, ref, hopKindOfRole(hop.role), country: hop.country));
            case GlobeSpot.exit:
              if (hops.isEmpty) {
                unawaited(showHopInfo(context, ref, HopKind.server));
              } else {
                unawaited(showHopInfo(context, ref, HopKind.exit, country: hops.last.country));
              }
          }
        },
        homeColor: disconnectRed,
        exitColor: exitColor ?? statusColor(state.status, scheme),
        connecting: state.status == ConnStatus.connecting,
        connected: state.status == ConnStatus.connected,
        upBps: state.upBps,
        downBps: state.downBps,
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 10, 8, 0),
      child: Row(children: [Spacer(), _SettingsButton()]),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.tooltipSettings,
      onPressed: () => Navigator.of(context).push(AppRoute<void>(builder: (_) => const SettingsScreen())),
      icon: const Icon(Icons.tune_rounded),
    );
  }
}

/// The status under the globe: what is happening, where you are or exit, and — once connected — the clock and speed.
class _Hero extends ConsumerStatefulWidget {
  const _Hero({required this.state});

  final EngineState state;

  @override
  ConsumerState<_Hero> createState() => _HeroState();
}

class _HeroState extends ConsumerState<_Hero> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (widget.state.connectedSince != null && mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _elapsed(DateTime since) {
    final elapsed = DateTime.now().difference(since);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(elapsed.inHours)}:${two(elapsed.inMinutes % 60)}:${two(elapsed.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final conn = widget.state;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // Not protected is red, like the marker of where you are on the globe.
    final color = conn.status == ConnStatus.disconnected ? scheme.error : statusColor(conn.status, scheme);
    final countryOf = ref.watch(profileCountryProvider);
    final profiles = ref.watch(profilesProvider);
    final active = profiles.where((p) => p.id == conn.activeProfileId).firstOrNull;
    final connected = conn.status == ConnStatus.connected;
    final exit = ref.watch(exitProvider);
    final tor = active?.protocol == 'tor';
    // The country the service saw is the truth; the guess is the fallback.
    final mesh = active?.isMesh ?? false;
    final code = tor || mesh ? null : exit?.country ?? (active == null ? null : countryOf(active));
    // Where you appear to be: the country, or Tor; null when it is not known.
    final place = tor ? context.l10n.torNetwork : (code == null ? null : context.countryName(code));
    // Where you really are, while not protected (only when address lookups are allowed).
    final allowed = ref.watch(settingsProvider.select((s) => s.showExit));
    final homeCode = allowed ? ref.watch(homeProvider)?.country : null;
    final idle = conn.status == ConnStatus.disconnected || conn.status == ConnStatus.error;
    final progress = conn.progress;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SoftText(
            connected && place != null ? context.l10n.connectedTo(place) : statusLabel(context.l10n, conn.status),
            style: text.titleLarge?.copyWith(color: color),
            textAlign: TextAlign.center,
          ),
          // While connecting: the step, and a slim bar with the real progress.
          SoftAppear(
            show: conn.status == ConnStatus.connecting && progress != null,
            child: progress == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: SoftText(
                      [
                        progressDetail(context.l10n, progress) ?? stageLabel(context.l10n, progress.stage),
                        ?progress.profile,
                      ].join(' · '),
                      ms: 350,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
          ),
          // Not connected: where you are right now.
          SoftAppear(
            show: idle && homeCode != null,
            child: homeCode == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: _ExitChip(
                      code: homeCode,
                      tor: false,
                      title: context.countryName(homeCode),
                      accent: disconnectRed,
                    ),
                  ),
          ),
          SoftAppear(
            show: connected && active != null,
            ms: 700,
            child: active == null
                ? const SizedBox.shrink()
                : SizedBox(
                    width: double.infinity, // only the height changes softly: a wider number would be cut off meanwhile
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 16),
                        _ExitChip(
                          code: code,
                          tor: tor,
                          mesh: mesh,
                          title: active.name,
                          ip: mesh ? null : exit?.ip,
                          accent: color,
                          // A mesh profile opens the list of its devices.
                          onDevices: mesh
                              ? () => Navigator.of(context).push(
                                  AppRoute<void>(
                                    builder: (_) => const DevicesScreen(),
                                  ),
                                )
                              : null,
                        ),
                        const DnsLine(),
                      ],
                    ),
                  ),
          ),
          // A Tor circuit: where its three relays are.
          SoftAppear(
            show: connected && tor && conn.torPath.isNotEmpty,
            ms: 700,
            child: conn.torPath.isEmpty
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _TorRoute(hops: conn.torPath),
                  ),
          ),
          SoftAppear(
            show: connected && conn.connectedSince != null,
            ms: 700,
            child: conn.connectedSince == null
                ? const SizedBox.shrink()
                : SizedBox(
                    width: double.infinity, // only the height changes softly: a wider number would be cut off meanwhile
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 16),
                        Text(
                          _elapsed(conn.connectedSince!),
                          style: text.titleLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 10),
                        _TrafficRow(up: conn.upBps, down: conn.downBps),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// The relays of a Tor circuit in order, side by side: a flag over its role and the country it is in. Three
/// columns that always fit one line, however narrow the screen; touch one for what it is and what it knows.
class _TorRoute extends ConsumerWidget {
  const _TorRoute({required this.hops});

  final List<TorHop> hops;

  /// How tall the row is (for the room the page leaves for it).
  static const height = 70.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l = context.l10n;
    Widget hop(TorHop h) {
      final kind = hopKindOfRole(h.role);
      // A bridge behind Snowflake or a front has no place to show: it is hidden, not unknown.
      final place = h.country == null
          ? (kind == HopKind.bridge ? l.torHopHidden : l.torHopUnknown)
          : context.countryName(h.country!);
      return InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => showHopInfo(context, ref, kind, country: h.country),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CountryFlag(h.country, size: 30, icon: hopIcon(kind), label: '${hopLabel(l, kind)}: $place'),
              const SizedBox(height: 4),
              Text(
                hopLabel(l, kind),
                style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                place,
                style: text.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: scheme.onSurface),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < hops.length; i++) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.only(top: 9),
              child: Icon(Icons.arrow_forward_rounded, size: 16, color: scheme.onSurfaceVariant),
            ),
          Expanded(child: hop(hops[i])),
        ],
      ],
    );
  }
}

/// An address shown in part only: `147.78.x.x`, `2a07:d883:…`. Enough to recognise, not to track.
String maskIp(String ip) {
  if (ip.contains(':')) return '${ip.split(':').take(2).join(':')}:…';
  final octets = ip.split('.');
  return octets.length == 4 ? '${octets[0]}.${octets[1]}.x.x' : ip;
}

/// The flag of the exit country with the server's name and, when known, the exit address.
class _ExitChip extends StatelessWidget {
  const _ExitChip({
    required this.code,
    required this.tor,
    this.mesh = false,
    required this.title,
    this.ip,
    required this.accent,
    this.onDevices,
  });

  final String? code;
  final bool tor;

  /// A Tailscale / Headscale profile: the chip shows a devices icon and opens [onDevices].
  final bool mesh;
  final String title;
  final String? ip;
  final VoidCallback? onDevices;

  /// Colour of the chip's outline: red where you are unprotected, the status colour when connected.
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final chip = Container(
      padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 14, 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CountryFlag(
            code,
            size: 30,
            icon: tor ? Icons.security : (mesh ? Icons.devices_other_rounded : Icons.public),
            label: tor ? context.l10n.torNetwork : null,
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: text.titleSmall?.copyWith(letterSpacing: 0, fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
                if (ip != null)
                  Text(
                    context.l10n.exitIpLabel(maskIp(ip!)),
                    textDirection: TextDirection.ltr,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                if (onDevices != null)
                  Text(
                    context.l10n.devicesTitle,
                    style: text.bodySmall?.copyWith(color: scheme.primary),
                  ),
              ],
            ),
          ),
          if (onDevices != null) Icon(Icons.chevron_right, size: 20, color: scheme.primary),
        ],
      ),
    );
    if (onDevices == null) return chip;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(borderRadius: BorderRadius.circular(40), onTap: onDevices, child: chip),
    );
  }
}

class _TrafficRow extends StatelessWidget {
  const _TrafficRow({required this.up, required this.down});

  final int up;
  final int down;

  static String _fmt(int bps) {
    if (bps >= 1 << 20) return '${(bps / (1 << 20)).toStringAsFixed(1)} MB/s';
    if (bps >= 1 << 10) return '${(bps / (1 << 10)).toStringAsFixed(0)} KB/s';
    return '$bps B/s';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget pill(IconData icon, int bps) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 6),
          Text(
            _fmt(bps),
            textDirection: TextDirection.ltr,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
    // Wraps onto two lines where the two pills do not fit side by side (narrow screen, large text).
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 6,
      children: [
        pill(Icons.south_rounded, down),
        pill(Icons.north_rounded, up),
      ],
    );
  }
}

/// Where you connect to, and the button.
class _BottomPanel extends ConsumerWidget {
  const _BottomPanel({required this.state, required this.scheme, this.floating = false});

  final EngineState state;
  final ColorScheme scheme;

  /// A card of its own (the computer layout's side column) instead of a sheet rising from the bottom edge.
  final bool floating;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    // On a short screen the panel keeps only what is needed to connect: the choice and the button.
    final compact = MediaQuery.sizeOf(context).height < 560;
    final profiles = ref.watch(profilesProvider);
    final plan = ref.watch(connectionPlanProvider);
    final choice = ref.watch(selectedProfileIdProvider);
    final countryOf = ref.watch(profileCountryProvider);

    final active = switch (state.status) {
      ConnStatus.connected || ConnStatus.connecting || ConnStatus.noInternet => true,
      _ => false,
    };
    final connected = state.status == ConnStatus.connected || state.status == ConnStatus.noInternet;
    final busy = state.status == ConnStatus.disconnecting;

    // What the row says: the choice, not the server it ended up on.
    final code = countryOfChoice(choice);
    final specific = profiles.where((p) => p.id == choice).firstOrNull;
    final (flagCode, title, subtitle) = plan == null
        ? (null, context.l10n.noServers, context.l10n.noServersHint)
        : specific != null
        ? (
            countryOf(specific),
            specific.name,
            profileAddress(context, specific),
          )
        : code != null
        ? (code, context.countryName(code), context.l10n.anyServerInCountry)
        : (null, context.l10n.automatic, context.l10n.automaticHint);
    final rowIcon = specific == null
        ? Icons.bolt_rounded
        : (specific.protocol == 'tor' ? Icons.security : Icons.public);

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: floating ? BorderRadius.circular(24) : const BorderRadius.vertical(top: Radius.circular(32)),
        border: floating
            ? Border.all(color: scheme.outlineVariant)
            : Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      padding: EdgeInsets.fromLTRB(16, compact ? 10 : 14, 16, compact ? 10 : 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SoftAppear(
            show: state.status == ConnStatus.error && state.error != null,
            child: state.error == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(
                      localizedError(context.l10n, state) ?? state.error!,
                      style: text.bodyMedium?.copyWith(color: scheme.error),
                      textAlign: TextAlign.center,
                    ),
                  ),
          ),
          if (plan == null)
            _EmptyHint(onImport: () => showImport(context))
          else ...[
            Material(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => Navigator.of(context).push(
                  AppRoute<void>(
                    builder: (_) => const LocationScreen(),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      CountryFlag(
                        flagCode,
                        size: 30,
                        icon: rowIcon,
                        label: title,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!compact)
                              Text(
                                context.l10n.locationLabel,
                                style: text.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            Text(
                              title,
                              style: text.titleSmall?.copyWith(letterSpacing: 0, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (!compact)
                              Text(
                                subtitle,
                                style: text.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // A short screen has no room for it; a server's menu shows the same.
            if (!compact) ...[const SizedBox(height: 10), UsageCard(state: state)],
            const SizedBox(height: 10),
            _MainButton(
              label: connected
                  ? context.l10n.buttonDisconnect
                  : (active ? context.l10n.buttonCancel : context.l10n.buttonConnect),
              kind: connected ? _ButtonKind.stop : (active ? _ButtonKind.cancel : _ButtonKind.go),
              onPressed: busy ? null : () => _toggle(context, ref),
              progress: state.status == ConnStatus.connecting ? state.progress?.percent : null,
            ),
          ],
        ],
      ),
    );
  }
}

enum _ButtonKind { go, stop, cancel }

/// The one big button: a gradient to connect, a red tint to disconnect, and while connecting it IS the
/// progress: it fills from the start side as the core reports its steps, with the percent in it; tapping cancels.
class _MainButton extends StatelessWidget {
  const _MainButton({required this.label, required this.kind, required this.onPressed, this.progress});

  final String label;
  final _ButtonKind kind;
  final VoidCallback? onPressed;

  /// 0-100 while connecting, otherwise null.
  final int? progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (fill, fg) = switch (kind) {
      _ButtonKind.go => (null, Colors.white),
      _ButtonKind.stop => (disconnectRed.withValues(alpha: 0.16), disconnectRed),
      _ButtonKind.cancel => (scheme.surfaceContainerHighest, scheme.onSurface),
    };
    final percent = progress;
    final duration = soft(context, 500);
    // Connect, cancel and disconnect melt into one another: the gradient fades, the tint and the text
    // colour glide.
    return AnimatedOpacity(
      opacity: onPressed == null ? 0.5 : 1,
      duration: duration,
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: fg),
        duration: duration,
        curve: softCurve,
        builder: (context, fgNow, _) => TweenAnimationBuilder<Color?>(
          tween: ColorTween(
            end: fill ?? scheme.surfaceContainerHighest.withValues(alpha: 0),
          ),
          duration: duration,
          curve: softCurve,
          builder: (context, fillNow, _) => TweenAnimationBuilder<double>(
            tween: Tween(end: fill == null ? 1 : 0),
            duration: duration,
            curve: softCurve,
            builder: (context, goNow, _) => _buttonBody(context, fillNow, fgNow ?? fg, goNow, percent),
          ),
        ),
      ),
    );
  }

  Widget _buttonBody(
    BuildContext context,
    Color? fill,
    Color fg,
    double go,
    int? percent,
  ) {
    return Material(
      color: fill ?? Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: go == 0
              ? null
              : LinearGradient(
                  colors: [
                    brandIndigo.withValues(alpha: go),
                    brandViolet.withValues(alpha: go),
                  ],
                ),
        ),
        child: Stack(
          children: [
            if (percent != null)
              Positioned.fill(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: percent / 100),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => FractionallySizedBox(
                      key: const Key('connect-progress'),
                      widthFactor: value.clamp(0.0, 1.0),
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              brandIndigo.withValues(alpha: 0.55),
                              brandViolet.withValues(alpha: 0.55),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            InkWell(
              onTap: onPressed,
              child: SizedBox(
                height: 48,
                child: Center(
                  child: Text(
                    percent == null ? label : '$label · $percent%',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.onImport});

  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          context.l10n.emptyTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(context.l10n.emptyHint, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: onImport,
          icon: const Icon(Icons.add),
          label: Text(context.l10n.importConfig),
        ),
      ],
    );
  }
}
