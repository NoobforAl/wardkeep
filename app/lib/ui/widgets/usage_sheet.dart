import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engine/engine.dart';
import '../../l10n/l10n.dart';
import '../../state/providers.dart';
import '../../state/subscriptions.dart';
import '../../state/usage.dart';
import '../motion.dart';

/// How far an allowance is used. Always shown with words and an icon, never by its colour alone.
enum UsageLevel { fine, near, reached }

UsageLevel usageLevel(int used, int total) => used >= total
    ? UsageLevel.reached
    : used >= total * 0.8
    ? UsageLevel.near
    : UsageLevel.fine;

Color usageColor(UsageLevel level, ColorScheme scheme) => switch (level) {
  UsageLevel.fine => scheme.primary,
  UsageLevel.near => scheme.tertiary,
  UsageLevel.reached => scheme.error,
};

/// An allowance to show: the user's own limit, or what the subscription's provider reports.
class Allowance {
  const Allowance(this.used, this.total, {this.limit});

  final int used, total;

  /// The user's limit; null for the provider's.
  final DataLimit? limit;

  UsageLevel get level => usageLevel(used, total);
  double get share => (used / total).clamp(0, 1).toDouble();
  int get left => math.max(0, total - used);
  String get percent => '${(share * 100).floor()}%';
}

Subscription? _subscriptionOf(WidgetRef ref, ProfileInfo profile) =>
    ref.watch(subscriptionsProvider).where((s) => s.id == profile.group).firstOrNull;

Allowance? _ownAllowance(WidgetRef ref, String id, DateTime now) {
  final limit = ref.watch(limitsProvider.select((m) => m[id]));
  if (limit == null) return null;
  return Allowance(ref.watch(profileUsageProvider)[id]?.inPeriod(limit.period, now) ?? 0, limit.bytes, limit: limit);
}

Allowance? _providerAllowance(WidgetRef ref, ProfileInfo profile) {
  final info = _subscriptionOf(ref, profile)?.info;
  return info == null || info.total <= 0 ? null : Allowance(info.used, info.total);
}

bool _isPaused(DataLimit limit, DateTime now) => limit.pausedUntil?.isAfter(now) ?? false;

String _resets(BuildContext context, DataLimit limit, DateTime now) => limit.period == LimitPeriod.day
    ? context.l10n.limitResetsMidnight
    : context.l10n.limitResetsOn(MaterialLocalizations.of(context).formatShortMonthDay(limit.resetsAt(now)));

/// Used data on the connection page: a ring with the share of the limit (or the provider's allowance), today and
/// this month, and the last seven days as small bars. A tap opens the details and the limit.
class UsageCard extends ConsumerWidget {
  const UsageCard({super.key, required this.state});

  final EngineState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    // Connected: the server the traffic goes through. Otherwise the one picked, or all of them for Automatic.
    final id = state.status == ConnStatus.connected || state.status == ConnStatus.noInternet
        ? state.usage?.id ?? state.activeProfileId
        : ref.watch(selectedProfileIdProvider);
    final profile = ref.watch(profilesProvider).where((p) => p.id == id).firstOrNull;
    final all = ref.watch(profileUsageProvider);
    final usage = profile == null ? ProfileUsage.sum(all.values) : all[profile.id] ?? const ProfileUsage();
    final allowance = profile == null ? null : _ownAllowance(ref, profile.id, now) ?? _providerAllowance(ref, profile);

    final today = '${l.usageToday}: ${_size(context, usage.onDay(now))}';
    final month = '${l.usageMonth}: ${_size(context, usage.inMonth(now))}';
    final String title, detail;
    if (allowance == null) {
      (title, detail) = (today, month);
    } else {
      title = l.subUsageOf(_size(context, allowance.used), _size(context, allowance.total));
      final period = switch (allowance.limit?.period) {
        LimitPeriod.day => l.usageToday,
        LimitPeriod.month => l.usageMonth,
        null => l.usageProvider,
      };
      detail = switch (allowance.level) {
        _ when allowance.limit != null && _isPaused(allowance.limit!, now) => l.limitPaused,
        UsageLevel.reached => '$period · ${l.limitReached}',
        UsageLevel.near => '$period · ${l.limitNear}',
        UsageLevel.fine => '$period · ${l.limitLeft(_size(context, allowance.left))}',
      };
    }
    return Material(
      key: const Key('usage-card'),
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showUsage(context, profile: profile),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              UsageRing(allowance: allowance, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        letterSpacing: 0,
                        fontWeight: FontWeight.w600,
                        fontFeatures: _tabular,
                      ),
                    ),
                    Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: _tabular,
                      ),
                    ),
                  ],
                ),
              ),
              // Large text needs the room: the words matter more than the bars.
              if (MediaQuery.textScalerOf(context).scale(1) < 1.2) ...[
                const SizedBox(width: 12),
                ExcludeSemantics(
                  child: SizedBox(
                    width: 54,
                    height: 30,
                    child: CustomPaint(
                      painter: _BarsPainter(_lastDays(usage, 7, now), scheme.primary, scheme.outlineVariant),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// An amount that keeps its order ("1.0 GB") inside a sentence that runs from right to left.
String _size(BuildContext context, int bytes) =>
    Directionality.of(context) == TextDirection.rtl ? '\u2066${formatBytes(bytes)}\u2069' : formatBytes(bytes);

const _tabular = [FontFeature.tabularFigures()];

List<int> _lastDays(ProfileUsage usage, int count, DateTime now) => [
  for (var i = count - 1; i >= 0; i--) usage.onDay(DateTime(now.year, now.month, now.day - i)),
];

/// The share of an allowance as a ring with an icon or the percent in it; without an allowance a quiet ring.
class UsageRing extends StatelessWidget {
  const UsageRing({super.key, required this.allowance, required this.size});

  final Allowance? allowance;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final a = allowance;
    final color = a == null ? scheme.primary : usageColor(a.level, scheme);
    final big = size > 80;
    final Widget inner = a == null
        ? Icon(Icons.data_usage_rounded, size: size * 0.5, color: color)
        : big
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (a.level != UsageLevel.fine) Icon(Icons.warning_amber_rounded, size: size * 0.16, color: color),
              Text(a.percent, style: theme.textTheme.headlineSmall?.copyWith(fontFeatures: _tabular)),
            ],
          )
        : a.level == UsageLevel.fine
        ? Text(a.percent, style: theme.textTheme.labelSmall?.copyWith(fontFeatures: _tabular))
        : Icon(Icons.warning_amber_rounded, size: size * 0.48, color: color);
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: a?.share ?? 0),
        duration: soft(context, 900),
        curve: softCurve,
        builder: (context, share, child) => CustomPaint(
          painter: _RingPainter(share, color, color.withValues(alpha: 0.18), size * 0.09),
          child: child,
        ),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(size * 0.17),
            child: FittedBox(fit: BoxFit.scaleDown, child: inner),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.share, this.color, this.track, this.width);

  final double share, width;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, paint..color = track);
    if (share > 0) canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * share, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.share != share || old.color != color || old.track != track;
}

/// Bars from the oldest day to today, in one colour; [limit] draws the daily limit as a line, [picked] is the
/// bar the numbers above the chart are about.
class _BarsPainter extends CustomPainter {
  const _BarsPainter(this.values, this.color, this.base, {this.limit, this.limitColor, this.picked, this.rtl = false});

  final List<int> values;
  final Color color, base;
  final int? limit, picked;
  final Color? limitColor;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final top = math.max(values.fold(0, math.max), limit ?? 0);
    final step = size.width / values.length;
    final width = math.min(math.max(2.0, step * 0.62), 24.0);
    final radius = Radius.circular(math.min(4, width / 2));
    for (var i = 0; i < values.length; i++) {
      final x = step * (rtl ? values.length - 1 - i : i) + (step - width) / 2;
      final v = values[i];
      final h = top == 0 || v == 0 ? 0.0 : math.max(2.0, v / top * (size.height - 1));
      if (h > 0) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(Rect.fromLTWH(x, size.height - h, width, h), topLeft: radius, topRight: radius),
          Paint()..color = picked == null || picked == i ? color : color.withValues(alpha: 0.45),
        );
      } else {
        canvas.drawRect(Rect.fromLTWH(x, size.height - 1, width, 1), Paint()..color = base);
      }
    }
    if (limit != null && top > 0) {
      final y = size.height - limit! / top * (size.height - 1);
      final line = Paint()
        ..color = limitColor ?? base
        ..strokeWidth = 1.5;
      for (var x = 0.0; x < size.width; x += 8) {
        canvas.drawLine(Offset(x, y), Offset(math.min(x + 4, size.width), y), line);
      }
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}

/// Opens what a server has used (or, without one, all servers) with its limit.
Future<void> showUsage(BuildContext context, {ProfileInfo? profile}) => showModalBottomSheet<void>(
  context: context,
  sheetAnimationStyle: softAnimation,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 560),
  builder: (_) => _UsageSheet(profile: profile),
);

class _UsageSheet extends ConsumerWidget {
  const _UsageSheet({this.profile});

  final ProfileInfo? profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final now = DateTime.now();
    final p = profile;
    final all = ref.watch(profileUsageProvider);
    final usage = p == null ? ProfileUsage.sum(all.values) : all[p.id] ?? const ProfileUsage();
    final own = p == null ? null : _ownAllowance(ref, p.id, now);
    final provider = p == null ? null : _providerAllowance(ref, p);
    final paused = own != null && _isPaused(own.limit!, now);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.usageTitle, style: theme.textTheme.titleLarge),
            Text(p?.name ?? l.usageAllServers, maxLines: 2, overflow: TextOverflow.ellipsis, style: muted),
            const SizedBox(height: 16),
            if (own != null) ...[
              _OwnLimit(allowance: own, paused: paused, now: now),
              const SizedBox(height: 16),
            ],
            if (provider != null) ...[_ProviderMeter(allowance: provider), const SizedBox(height: 16)],
            _Stats([
              (l.usageToday, _size(context, usage.onDay(now))),
              (l.usageMonth, _size(context, usage.inMonth(now))),
              (l.usageTotal, _size(context, usage.total)),
            ]),
            const SizedBox(height: 16),
            _DaysChart(usage: usage, limit: own?.limit?.period == LimitPeriod.day ? own!.total : null, now: now),
            const SizedBox(height: 8),
            Text(l.usageNote, style: muted),
            if (p == null) ..._servers(context, ref, all, now),
            if (p != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => showLimitEditor(context, p),
                icon: const Icon(Icons.speed_rounded),
                label: Text(own == null ? l.limitSet : l.limitChange),
              ),
              if (usage.total > 0) ...[
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () => ref.read(profileUsageProvider.notifier).reset({p.id}),
                  child: Text(l.menuResetUsage),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  /// The servers that carried something this month, the busiest first.
  List<Widget> _servers(BuildContext context, WidgetRef ref, Map<String, ProfileUsage> all, DateTime now) {
    final used = [
      for (final p in ref.watch(profilesProvider))
        if ((all[p.id]?.inMonth(now) ?? 0) > 0) (p, all[p.id]!.inMonth(now)),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    if (used.isEmpty) return const [];
    final theme = Theme.of(context);
    return [
      const SizedBox(height: 16),
      Text(context.l10n.usageMonth, style: theme.textTheme.titleSmall),
      for (final (p, bytes) in used)
        InkWell(
          onTap: () => showUsage(context, profile: p),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    const SizedBox(width: 12),
                    Text(_size(context, bytes), style: const TextStyle(fontFeatures: _tabular)),
                  ],
                ),
                const SizedBox(height: 6),
                _Meter(share: bytes / used.first.$2, color: theme.colorScheme.primary),
              ],
            ),
          ),
        ),
    ];
  }
}

class _OwnLimit extends StatelessWidget {
  const _OwnLimit({required this.allowance, required this.paused, required this.now});

  final Allowance allowance;
  final bool paused;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final limit = allowance.limit!;
    return Row(
      children: [
        UsageRing(allowance: allowance, size: 112),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(limit.period == LimitPeriod.day ? l.usageToday : l.usageMonth, style: muted),
              Text(
                l.subUsageOf(_size(context, allowance.used), _size(context, allowance.total)),
                style: theme.textTheme.titleLarge?.copyWith(fontFeatures: _tabular),
              ),
              const SizedBox(height: 4),
              Text(
                switch (allowance.level) {
                  _ when paused => l.limitPaused,
                  UsageLevel.reached => l.limitReached,
                  UsageLevel.near => '${l.limitNear} · ${l.limitLeft(_size(context, allowance.left))}',
                  UsageLevel.fine => l.limitLeft(_size(context, allowance.left)),
                },
              ),
              if (!paused) Text(_resets(context, limit, now), style: muted),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProviderMeter extends StatelessWidget {
  const _ProviderMeter({required this.allowance});

  final Allowance allowance;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.usageProvider, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        _Meter(share: allowance.share, color: usageColor(allowance.level, scheme)),
        const SizedBox(height: 6),
        Text(
          '${l.subUsageOf(_size(context, allowance.used), _size(context, allowance.total))} · '
          '${allowance.level == UsageLevel.reached ? l.limitReached : l.limitLeft(_size(context, allowance.left))}',
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _Meter extends StatelessWidget {
  const _Meter({required this.share, required this.color});

  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LinearProgressIndicator(
      value: share,
      minHeight: 8,
      borderRadius: BorderRadius.circular(4),
      color: color,
      backgroundColor: color.withValues(alpha: 0.18),
    ),
  );
}

/// Three figures side by side, or under each other where the words would not fit.
class _Stats extends StatelessWidget {
  const _Stats(this.figures);

  final List<(String, String)> figures;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final theme = Theme.of(context);
      if (box.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 270) {
        return Column(
          children: [
            for (final (label, value) in figures)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(value, style: theme.textTheme.titleMedium),
                  ],
                ),
              ),
          ],
        );
      }
      return Row(
        children: [
          for (final (i, (label, value)) in figures.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: _Stat(label: label, value: value),
            ),
          ],
        ],
      );
    },
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label, value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: theme.textTheme.titleMedium),
          ),
        ],
      ),
    );
  }
}

/// The last two weeks, a bar a day. The line above names one day and its amount: the one under the finger or the
/// mouse, else today.
class _DaysChart extends StatefulWidget {
  const _DaysChart({required this.usage, required this.now, this.limit});

  final ProfileUsage usage;
  final DateTime now;
  final int? limit;

  static const days = 14;

  @override
  State<_DaysChart> createState() => _DaysChartState();
}

class _DaysChartState extends State<_DaysChart> {
  int? _picked;

  DateTime _day(int i) => DateTime(widget.now.year, widget.now.month, widget.now.day - (_DaysChart.days - 1 - i));

  void _pick(double x, double width, bool rtl) {
    final i = (x / width * _DaysChart.days).floor().clamp(0, _DaysChart.days - 1);
    setState(() => _picked = rtl ? _DaysChart.days - 1 - i : i);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dates = MaterialLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final values = _lastDays(widget.usage, _DaysChart.days, widget.now);
    final shown = _picked ?? _DaysChart.days - 1;
    final small = theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    String name(int i) => i == _DaysChart.days - 1 ? l.usageToday : dates.formatShortMonthDay(_day(i));
    return Semantics(
      label:
          '${l.usageLastDays(_DaysChart.days)}: '
          '${[for (var i = 0; i < values.length; i++) '${name(i)} ${_size(context, values[i])}'].join(', ')}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.usageLastDays(_DaysChart.days),
                  style: theme.textTheme.titleSmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${name(shown)}: ${_size(context, values[shown])}',
                key: const Key('usage-day'),
                style: small?.copyWith(fontFeatures: _tabular),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, box) => MouseRegion(
              onHover: (e) => _pick(e.localPosition.dx, box.maxWidth, rtl),
              onExit: (_) => setState(() => _picked = null),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (e) => _pick(e.localPosition.dx, box.maxWidth, rtl),
                onHorizontalDragUpdate: (e) => _pick(e.localPosition.dx, box.maxWidth, rtl),
                child: SizedBox(
                  key: const Key('usage-chart'),
                  height: 96,
                  child: CustomPaint(
                    painter: _BarsPainter(
                      values,
                      scheme.primary,
                      scheme.outline,
                      limit: widget.limit,
                      limitColor: scheme.error,
                      picked: _picked,
                      rtl: rtl,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name(0), style: small),
              Text(l.usageToday, style: small),
            ],
          ),
        ],
      ),
    );
  }
}

/// Asks before connecting to a server that is over the user's limit. True: go on.
Future<bool> confirmOverLimit(BuildContext context, WidgetRef ref, ProfileInfo profile) async {
  final now = DateTime.now();
  final limit = ref.read(limitsProvider)[profile.id];
  final usage = ref.read(profileUsageProvider)[profile.id];
  if (!limitBlocks(limit, usage, now)) return true;
  final l = context.l10n;
  final choice = await showDialog<String>(
    context: context,
    animationStyle: softAnimation,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.data_usage_rounded),
      title: Text(l.limitReached),
      content: Text(
        l.limitReachedText(
          profile.name,
          _size(context, usage!.inPeriod(limit!.period, now)),
          _size(context, limit.bytes),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.actionCancel)),
        TextButton(onPressed: () => Navigator.pop(context, 'change'), child: Text(l.limitChange)),
        TextButton(onPressed: () => Navigator.pop(context, 'go'), child: Text(l.limitConnectAnyway)),
      ],
    ),
  );
  if (choice == 'go') {
    ref.read(limitsProvider.notifier).pause(profile.id, now);
    return true;
  }
  if (choice == 'change' && context.mounted) await showLimitEditor(context, profile);
  return false;
}

/// Sets, changes or removes the data limit of a server.
Future<void> showLimitEditor(BuildContext context, ProfileInfo profile) => showDialog<void>(
  context: context,
  animationStyle: softAnimation,
  builder: (_) => _LimitEditor(profile: profile),
);

/// A number as people type it: "1.5", "1,5", or with Persian, Arabic or Hindi digits.
double? parseAmount(String text) {
  final plain = text.trim().replaceAll(RegExp('[,٫]'), '.').replaceAllMapped(RegExp('[٠-٩۰-۹०-९]'), (m) {
    final c = m[0]!.codeUnitAt(0);
    return '${c - (c >= 0x966
            ? 0x966
            : c >= 0x6F0
            ? 0x6F0
            : 0x660)}';
  });
  final value = double.tryParse(plain);
  return value == null || !value.isFinite || value <= 0 ? null : value;
}

class _LimitEditor extends ConsumerStatefulWidget {
  const _LimitEditor({required this.profile});

  final ProfileInfo profile;

  @override
  ConsumerState<_LimitEditor> createState() => _LimitEditorState();
}

class _LimitEditorState extends ConsumerState<_LimitEditor> {
  static const _mb = 1 << 20, _gb = 1 << 30;

  late final DataLimit? _old = ref.read(limitsProvider)[widget.profile.id];
  late int _unit = (_old?.bytes ?? _gb) >= _gb ? _gb : _mb;
  late LimitPeriod _period = _old?.period ?? LimitPeriod.month;
  late bool _stop = _old?.stop ?? true;
  late final _amount = TextEditingController(
    text: _old == null ? '' : (_old.bytes / _unit).toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), ''),
  );
  bool _bad = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final amount = parseAmount(_amount.text);
    final bytes = amount == null ? 0 : (amount * _unit).round();
    // Above a petabyte it is a slip of the finger, and near the end of a 64-bit number the core refuses it.
    if (bytes <= 0 || bytes > 1 << 50) {
      setState(() => _bad = true);
      return;
    }
    ref.read(limitsProvider.notifier).set(widget.profile.id, DataLimit(bytes: bytes, period: _period, stop: _stop));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(_old == null ? l.limitSet : l.limitChange),
      content: SizedBox(
        width: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _amount,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => _bad ? setState(() => _bad = false) : null,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: l.limitAmount,
                errorText: _bad ? l.limitBadAmount : null,
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: _mb, label: Text('MB')),
                ButtonSegment(value: _gb, label: Text('GB')),
              ],
              selected: {_unit},
              onSelectionChanged: (s) => setState(() => _unit = s.first),
            ),
            const SizedBox(height: 12),
            SegmentedButton<LimitPeriod>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: LimitPeriod.day, label: Text(l.limitPerDay)),
                ButtonSegment(value: LimitPeriod.month, label: Text(l.limitPerMonth)),
              ],
              selected: {_period},
              onSelectionChanged: (s) => setState(() => _period = s.first),
            ),
            const SizedBox(height: 20),
            Text(l.limitWhenReached, style: theme.textTheme.titleSmall),
            RadioGroup<bool>(
              groupValue: _stop,
              onChanged: (v) => setState(() => _stop = v ?? true),
              child: Column(
                children: [
                  RadioListTile<bool>(
                    contentPadding: EdgeInsets.zero,
                    horizontalTitleGap: 4,
                    value: true,
                    title: Text(l.limitStop),
                    subtitle: Text(l.limitStopHint),
                  ),
                  RadioListTile<bool>(
                    contentPadding: EdgeInsets.zero,
                    horizontalTitleGap: 4,
                    value: false,
                    title: Text(l.limitWarn),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (_old != null)
          TextButton(
            onPressed: () {
              ref.read(limitsProvider.notifier).set(widget.profile.id, null);
              Navigator.pop(context);
            },
            child: Text(l.limitRemove, style: TextStyle(color: theme.colorScheme.error)),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.actionCancel)),
        TextButton(onPressed: _save, child: Text(l.actionSave)),
      ],
    );
  }
}
