import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../engine/engine.dart';
import 'providers.dart';
import 'subscriptions.dart';

/// How much data went through one server (config) on this device.
class ProfileUsage {
  const ProfileUsage({this.up = 0, this.down = 0, this.since, this.days = const {}});

  final int up;
  final int down;

  /// When counting started (the first byte), for "since …" text.
  final DateTime? since;

  /// Bytes in both directions per day ([dayKey]), for about two months back.
  final Map<String, int> days;

  int get total => up + down;

  int onDay(DateTime day) => days[dayKey(day)] ?? 0;

  int inMonth(DateTime day) {
    final month = dayKey(day).substring(0, 7);
    var sum = 0;
    for (final e in days.entries) {
      if (e.key.startsWith(month)) sum += e.value;
    }
    return sum;
  }

  /// The use a [limit] counts at [now].
  int inPeriod(LimitPeriod period, DateTime now) => period == LimitPeriod.day ? onDay(now) : inMonth(now);

  Map<String, dynamic> toJson() => {'up': up, 'down': down, if (since != null) 'since': since!.toIso8601String()};

  factory ProfileUsage.fromJson(Map<String, dynamic> j) => ProfileUsage(
    up: (j['up'] as num?)?.toInt() ?? 0,
    down: (j['down'] as num?)?.toInt() ?? 0,
    since: DateTime.tryParse(j['since'] as String? ?? ''),
  );

  /// All of [parts] together.
  static ProfileUsage sum(Iterable<ProfileUsage> parts) {
    var up = 0, down = 0;
    final days = <String, int>{};
    for (final p in parts) {
      up += p.up;
      down += p.down;
      p.days.forEach((day, n) => days[day] = (days[day] ?? 0) + n);
    }
    return ProfileUsage(up: up, down: down, days: days);
  }
}

/// A calendar day as the core writes it: 2026-12-27.
String dayKey(DateTime d) =>
    '${'${d.year}'.padLeft(4, '0')}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

/// Data used per server. The core counts and saves it (core/usage), so it is right too when the VPN ran without
/// the app; this keeps the app's copy up to date. What versions before that counted themselves is still in the
/// app's store and is added to the total.
class UsageController extends Notifier<Map<String, ProfileUsage>> {
  static const _key = 'usage';

  Map<String, ProfileUsage> _old = const {};

  @override
  Map<String, ProfileUsage> build() {
    // Not connectionProvider: connecting looks at the limits, which look at this.
    ConnStatus? before;
    final sub = ref.watch(engineProvider).states.listen((next) {
      final now = next.usage;
      if (now != null) {
        final days = {...?state[now.id]?.days, now.date: now.today.total};
        state = {...state, now.id: _with(now.id, now.total, state[now.id]?.since ?? DateTime.now(), days)};
      }
      if (before != next.status && (next.status == ConnStatus.connected || before == ConnStatus.connected)) {
        unawaited(refresh());
      }
      before = next.status;
    });
    ref.onDispose(sub.cancel);
    final saved = ref.read(storeProvider).read<Map<String, dynamic>>(_key) ?? const {};
    _old = {
      for (final e in saved.entries)
        if (e.value is Map) e.key: ProfileUsage.fromJson(Map<String, dynamic>.from(e.value as Map)),
    };
    unawaited(Future.microtask(refresh));
    return _old;
  }

  ProfileUsage _with(String id, DataAmount total, DateTime? since, Map<String, int> days) {
    final old = _old[id];
    return ProfileUsage(
      up: (old?.up ?? 0) + total.up,
      down: (old?.down ?? 0) + total.down,
      since: old?.since ?? since,
      days: days,
    );
  }

  /// Asks the core for everything it has counted.
  Future<void> refresh() async {
    try {
      final report = await ref.read(engineProvider).usage();
      if (ref.mounted) _apply(report);
    } catch (_) {
      // No core right now: what is known stays, and the next connection asks again.
    }
  }

  void _apply(UsageReport report) {
    state = {
      ..._old,
      for (final e in report.servers.entries) e.key: _with(e.key, e.value.total, e.value.since, e.value.days),
    };
  }

  /// Starts counting servers from zero again.
  Future<void> reset(Set<String> ids) async {
    if (_old.keys.any(ids.contains)) {
      _old = {
        for (final e in _old.entries)
          if (!ids.contains(e.key)) e.key: e.value,
      };
      ref.read(storeProvider).write(_key, {for (final e in _old.entries) e.key: e.value.toJson()});
    }
    state = {
      for (final e in state.entries)
        if (!ids.contains(e.key)) e.key: e.value,
    };
    try {
      final report = await ref.read(engineProvider).resetUsage([...ids]);
      if (ref.mounted) _apply(report);
    } catch (_) {
      await refresh();
    }
  }
}

final profileUsageProvider = NotifierProvider<UsageController, Map<String, ProfileUsage>>(UsageController.new);

/// Bytes counted for one server (0 when nothing yet).
final usageOfProvider = Provider.family<int, String>(
  (ref, id) => ref.watch(profileUsageProvider.select((m) => m[id]?.total ?? 0)),
);

/// The user's own data limits, by server. The core holds them to it; it gets every change, and all of them again
/// before each connection.
class LimitsController extends Notifier<Map<String, DataLimit>> {
  static const _key = 'limits';

  @override
  Map<String, DataLimit> build() {
    final saved = ref.read(storeProvider).read<Map<String, dynamic>>(_key) ?? const {};
    final limits = <String, DataLimit>{};
    for (final e in saved.entries) {
      final limit = e.value is Map ? DataLimit.fromJson(Map<String, dynamic>.from(e.value as Map)) : null;
      if (limit != null) limits[e.key] = limit;
    }
    Future.microtask(sync).ignore();
    return limits;
  }

  /// Sets the limit of a server, or removes it (null).
  void set(String id, DataLimit? limit) =>
      _save({...state, id: ?limit}..removeWhere((k, _) => k == id && limit == null));

  /// The servers were deleted.
  void forget(Set<String> ids) {
    if (state.keys.any(ids.contains)) _save({...state}..removeWhere((id, _) => ids.contains(id)));
  }

  void _save(Map<String, DataLimit> next) {
    state = next;
    ref.read(storeProvider).write(_key, {for (final e in state.entries) e.key: e.value.toJson()});
    sync().ignore();
  }

  /// Lifts the limit of a server until its period ends ("connect anyway").
  void pause(String id, DateTime now) {
    final limit = state[id];
    if (limit != null) set(id, limit.pausedTill(limit.resetsAt(now)));
  }

  /// An edit gave a server another ID: its limit goes with it.
  void moved(String from, String to) {
    final limit = state[from];
    if (from == to || limit == null) return;
    state = {...state}..remove(from);
    set(to, limit);
  }

  Future<void> sync() => ref.read(engineProvider).setLimits(state);
}

final limitsProvider = NotifierProvider<LimitsController, Map<String, DataLimit>>(LimitsController.new);

/// Whether [limit] is used up and ends the use of the server.
bool limitBlocks(DataLimit? limit, ProfileUsage? usage, DateTime now) =>
    limit != null &&
    limit.stop &&
    !(limit.pausedUntil?.isAfter(now) ?? false) &&
    (usage?.inPeriod(limit.period, now) ?? 0) >= limit.bytes;

/// The servers Automatic and a country should not start on while there are others: over the user's limit, or the
/// provider says its allowance is used up or has expired.
class SpentServers extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final now = DateTime.now();
    final limits = ref.watch(limitsProvider);
    final usage = ref.watch(profileUsageProvider);
    final spentSubs = {
      for (final s in ref.watch(subscriptionsProvider))
        if ((s.info.total > 0 && s.info.used >= s.info.total) || (s.info.expire?.isBefore(now) ?? false)) s.id,
    };
    return {
      for (final e in limits.entries)
        if (limitBlocks(e.value, usage[e.key], now)) e.key,
      if (spentSubs.isNotEmpty)
        for (final p in ref.watch(profilesProvider))
          if (spentSubs.contains(p.group)) p.id,
    };
  }

  /// Usage changes every second, this set hardly ever.
  @override
  bool updateShouldNotify(Set<String> previous, Set<String> next) => !setEquals(previous, next);
}

final spentServersProvider = NotifierProvider<SpentServers, Set<String>>(SpentServers.new);
