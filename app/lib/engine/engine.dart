/// Contract between the UI and the native core (Go libcore).
///
/// The real implementation talks to libcore over FFI (desktop) or a platform
/// channel to the Android VpnService. [MockEngine] lets the UI run without it.
library;

import 'log_record.dart';
import 'mesh.dart';

export 'log_record.dart';
export 'mesh.dart';

/// Thrown for typed failures reported by the core; [message] is fit to show.
class EngineException implements Exception {
  EngineException(this.code, this.message, [this.args = const {}]);

  final String code;
  final String message;

  /// Values a translated message needs (a field label, an HTTP status).
  final Map<String, String> args;

  @override
  String toString() => '$code: $message';
}

enum ConnStatus { disconnected, connecting, connected, disconnecting, error, noInternet }

class ProfileInfo {
  const ProfileInfo({
    required this.id,
    required this.name,
    required this.protocol,
    required this.server,
    required this.port,
    this.group = defaultGroup,
    this.latencyMs,
    this.raw = const {},
  });

  /// Group of manually imported profiles; subscriptions use their own ID.
  static const defaultGroup = 'default';

  final String id;
  final String name;
  final String protocol;
  final String server;
  final int port;

  /// What to show as the profile's address (Tor has no server).
  String get address => switch (protocol) {
    'tor' => 'Tor network',
    'tailscale' => meshControlHost ?? 'Tailscale',
    _ => '$server:$port',
  };

  /// A Tailscale / Headscale profile: it joins a mesh of the user's own devices and has no server of its own.
  bool get isMesh => protocol == 'tailscale';

  /// The host of the mesh's control server (a Headscale), null for Tailscale's own.
  String? get meshControlHost {
    final url = (raw['tailscale'] as Map?)?['control_url'] as String? ?? '';
    final host = Uri.tryParse(url)?.host ?? '';
    return host.isEmpty ? null : host;
  }

  /// [defaultGroup] or the ID of the subscription the profile came from.
  final String group;

  /// Last measured latency; null = not tested, -1 = unreachable.
  final int? latencyMs;

  /// The full profile as produced by the core; sent back verbatim on connect.
  final Map<String, dynamic> raw;

  ProfileInfo copyWith({int? latencyMs}) => ProfileInfo(
        id: id,
        name: name,
        protocol: protocol,
        server: server,
        port: port,
        group: group,
        latencyMs: latencyMs ?? this.latencyMs,
        raw: raw,
      );

  /// OpenVPN profiles with `auth-user-pass` need a username and password.
  bool get needsCredentials => (raw['openvpn'] as Map?)?['needs_auth'] == true;

  bool get hasCredentials =>
      (raw['username'] as String? ?? '').isNotEmpty && (raw['password'] as String? ?? '').isNotEmpty;

  /// The same profile with sign-in credentials (kept in [raw] so they are persisted).
  ProfileInfo withCredentials(String username, String password) =>
      ProfileInfo.fromJson({...raw, 'username': username, 'password': password}).copyWith(latencyMs: latencyMs);

  /// The same profile assigned to [group] (kept in [raw] so it is persisted).
  ProfileInfo inGroup(String group) => ProfileInfo.fromJson({...raw, 'group': group});

  factory ProfileInfo.fromJson(Map<String, dynamic> j) => ProfileInfo(
        id: j['id'] as String,
        name: (j['name'] as String?)?.isNotEmpty == true ? j['name'] as String : '${j['server']}:${j['port']}',
        protocol: j['protocol'] as String,
        server: j['server'] as String,
        port: j['port'] as int,
        group: j['group'] as String? ?? defaultGroup,
        raw: j,
      );
}

/// How a connection should be made.
class ConnectOptions {
  const ConnectOptions({
    this.tunMode = false,
    this.systemProxy = true,
    this.listenPort = 2080,
    this.dns = '',
    this.dnsRelay = '',
    this.autoFailover = true,
    this.bypassLan = true,
    this.includePackages = const [],
    this.excludePackages = const [],
    this.bypass = '',
    this.bypassOnly = false,
    this.killSwitch = false,
    this.killSwitchEarly = false,
    this.ipv6 = true,
    this.mtu = 0,
  });

  /// Capture all traffic (needs VPN permission / admin). Otherwise proxy mode.
  final bool tunMode;

  /// In proxy mode, point the OS proxy settings at the local port.
  final bool systemProxy;
  final int listenPort;

  /// Remote resolver: a URL (https://, tls://, tcp://, udp://) or a DNS stamp (sdns://). Empty = core default.
  final String dns;

  /// Anonymized DNSCrypt: a relay stamp (or `ip:port`); only used when [dns] is a DNSCrypt stamp.
  final String dnsRelay;

  /// Switch to the next working profile when the selected one stops responding.
  final bool autoFailover;

  /// Keep local networks (LAN, link-local, multicast) out of the VPN.
  final bool bypassLan;

  /// Android split tunneling: only these apps use the VPN (wins over [excludePackages]).
  final List<String> includePackages;

  /// Android split tunneling: these apps bypass the VPN.
  final List<String> excludePackages;

  /// Text of the enabled bypass lists (one entry per line): these destinations go around the VPN.
  final String bypass;

  /// With [bypass]: only the listed destinations use the VPN, everything else goes direct.
  final bool bypassOnly;

  /// Windows service, VPN mode: block all traffic outside the tunnel while
  /// connected ([killSwitchEarly]: also while connecting).
  final bool killSwitch;
  final bool killSwitchEarly;

  /// Off keeps IPv6 out of the VPN (connections to IPv6 addresses are refused).
  final bool ipv6;

  /// The tunnel's packet size in VPN mode; 0 is the core's default.
  final int mtu;
}

/// Where the tunnel exits, as a public service sees it.
class ExitInfo {
  const ExitInfo(this.ip, [this.country]);

  final String ip;

  /// ISO 3166-1 alpha-2 code, or null when the service did not say.
  final String? country;

  factory ExitInfo.fromJson(Map<String, dynamic> j) {
    final country = j['country'] as String?;
    return ExitInfo(j['ip'] as String, country == null || country.isEmpty ? null : country);
  }
}

/// One line of a bypass list that cannot be used.
class BypassIssue {
  const BypassIssue(this.line, this.text, this.message, {this.code = '', this.limit = 0});

  final int line;
  final String text;
  final String message;

  /// Names [message] for translation (see l10n/errors.dart); empty from an older core.
  final String code;
  final int limit;
}

/// What a bypass list holds, as counted by the core.
class BypassReport {
  const BypassReport({this.entries = 0, this.domains = 0, this.ranges = 0, this.issues = const []});

  final int entries;
  final int domains;
  final int ranges;
  final List<BypassIssue> issues;

  factory BypassReport.fromJson(Map<String, dynamic> j) => BypassReport(
    entries: (j['entries'] as num?)?.toInt() ?? 0,
    domains: (j['domains'] as num?)?.toInt() ?? 0,
    ranges: (j['ranges'] as num?)?.toInt() ?? 0,
    issues: [
      for (final i in (j['issues'] as List? ?? const []).cast<Map<String, dynamic>>())
        BypassIssue(
          (i['line'] as num).toInt(),
          i['text'] as String,
          i['message'] as String,
          code: i['code'] as String? ?? '',
          limit: (i['limit'] as num?)?.toInt() ?? 0,
        ),
    ],
  );
}

/// One connection stage. [percent] runs 0-100.
class ConnectProgress {
  const ConnectProgress(this.stage, this.percent, {this.profile, this.detail, this.detailCode, this.detailN = 0, this.detailM = 0});

  final String stage;
  final int percent;

  /// Display name of the profile being tried, when relevant.
  final String? profile;

  /// Finer-grained status that replaces the stage label, e.g. "Connecting to Tor 40%".
  final String? detail;

  /// Names [detail] for translation, with its numbers (percent; attempt of attempts).
  final String? detailCode;
  final int detailN;
  final int detailM;

  factory ConnectProgress.fromJson(Map<String, dynamic> j) => ConnectProgress(
        j['stage'] as String,
        (j['percent'] as num).toInt(),
        profile: j['profile'] as String?,
        detail: j['detail'] as String?,
        detailCode: j['detail_code'] as String?,
        detailN: (j['detail_n'] as num?)?.toInt() ?? 0,
        detailM: (j['detail_m'] as num?)?.toInt() ?? 0,
      );
}

/// An automatic switch made by the core.
class FailoverInfo {
  const FailoverInfo({required this.from, required this.to, required this.reason, required this.at, this.code = ''});

  final String from;
  final String to;
  final String reason;
  final DateTime at;

  /// DATA_LIMIT when the switch was made for a data limit; empty for a failure.
  final String code;
}

/// Data sent and received, in bytes.
class DataAmount {
  const DataAmount([this.up = 0, this.down = 0]);

  factory DataAmount.fromJson(Map<String, dynamic>? j) =>
      DataAmount((j?['up'] as num?)?.toInt() ?? 0, (j?['down'] as num?)?.toInt() ?? 0);

  final int up, down;

  int get total => up + down;
}

/// What the server in use has carried, sent with the state while connected.
class UsageNow {
  const UsageNow({required this.id, required this.date, this.today = const DataAmount(), this.total = const DataAmount()});

  factory UsageNow.fromJson(Map<String, dynamic> j) => UsageNow(
        id: j['id'] as String,
        date: j['date'] as String,
        today: DataAmount.fromJson(j['today'] as Map<String, dynamic>?),
        total: DataAmount.fromJson(j['total'] as Map<String, dynamic>?),
      );

  /// The server: with "auto", the one the traffic goes through.
  final String id;

  /// Today in the device's calendar, 2026-12-27.
  final String date;
  final DataAmount today, total;
}

/// Everything the core has counted, by server.
class UsageReport {
  const UsageReport([this.servers = const {}]);

  factory UsageReport.fromJson(Map<String, dynamic> j) => UsageReport({
        for (final e in (j['servers'] as Map<String, dynamic>? ?? const {}).entries)
          e.key: ServerUsage.fromJson(e.value as Map<String, dynamic>),
      });

  final Map<String, ServerUsage> servers;
}

class ServerUsage {
  const ServerUsage({this.total = const DataAmount(), this.since, this.days = const {}});

  factory ServerUsage.fromJson(Map<String, dynamic> j) => ServerUsage(
        total: DataAmount.fromJson(j['total'] as Map<String, dynamic>?),
        since: DateTime.tryParse(j['since'] as String? ?? ''),
        days: {
          for (final e in (j['days'] as Map<String, dynamic>? ?? const {}).entries)
            e.key: DataAmount.fromJson(e.value as Map<String, dynamic>).total,
        },
      );

  final DataAmount total;
  final DateTime? since;

  /// Bytes in both directions per day.
  final Map<String, int> days;
}

enum LimitPeriod { day, month }

/// How much data the user allows through one server per calendar day or month.
class DataLimit {
  const DataLimit({required this.bytes, this.period = LimitPeriod.month, this.stop = true, this.pausedUntil});

  final int bytes;
  final LimitPeriod period;

  /// Stop using the server at the limit; otherwise the app only shows it.
  final bool stop;

  /// The limit does not count until then ("connect anyway").
  final DateTime? pausedUntil;

  /// When the period that [now] is in ends.
  DateTime resetsAt(DateTime now) =>
      period == LimitPeriod.day ? DateTime(now.year, now.month, now.day + 1) : DateTime(now.year, now.month + 1);

  DataLimit pausedTill(DateTime t) => DataLimit(bytes: bytes, period: period, stop: stop, pausedUntil: t);

  Map<String, dynamic> toJson() => {
        'bytes': bytes,
        'period': period.name,
        'action': stop ? 'stop' : 'warn',
        if (pausedUntil != null) 'paused_until': pausedUntil!.toUtc().toIso8601String(),
      };

  /// Null when it is not a limit.
  static DataLimit? fromJson(Map<String, dynamic> j) {
    final bytes = (j['bytes'] as num?)?.toInt() ?? 0;
    if (bytes <= 0) return null;
    return DataLimit(
      bytes: bytes,
      period: j['period'] == 'day' ? LimitPeriod.day : LimitPeriod.month,
      stop: j['action'] != 'warn',
      pausedUntil: DateTime.tryParse(j['paused_until'] as String? ?? '')?.toLocal(),
    );
  }
}

/// One relay of the Tor circuit that carries the traffic.
class TorHop {
  const TorHop({required this.role, this.country});

  /// `bridge` or `guard` (the first hop), `middle` or `exit`.
  final String role;

  /// Upper-case ISO code of where the relay is; null when it is not known (a bridge behind Snowflake).
  final String? country;

  @override
  bool operator ==(Object other) => other is TorHop && other.role == role && other.country == country;

  @override
  int get hashCode => Object.hash(role, country);
}

class EngineState {
  const EngineState({
    this.status = ConnStatus.disconnected,
    this.activeProfileId,
    this.connectedSince,
    this.error,
    this.errorCode,
    this.upBps = 0,
    this.downBps = 0,
    this.upTotal = 0,
    this.downTotal = 0,
    this.failover,
    this.progress,
    this.torPath = const [],
    this.usage,
  });

  final ConnStatus status;
  final String? activeProfileId;
  final DateTime? connectedSince;
  final String? error;

  /// The kind of failure [error] describes (TIMEOUT, AUTH_FAILED, ...), for wording it
  /// in the user's language; null for something unusual.
  final String? errorCode;
  final int upBps;
  final int downBps;

  /// Bytes sent and received since this tunnel started (the counters restart with every connection).
  final int upTotal;
  final int downTotal;

  /// The most recent automatic switch during this connection, if any.
  final FailoverInfo? failover;

  /// Current connection stage; on error, the stage that failed.
  final ConnectProgress? progress;

  /// The Tor circuit the traffic rides, relay by relay (bridge or guard, middle, exit), once known; empty
  /// for anything but a connected Tor profile.
  final List<TorHop> torPath;

  /// What the server in use has carried (while connected).
  final UsageNow? usage;

  EngineState copyWith({
    ConnStatus? status,
    String? activeProfileId,
    DateTime? connectedSince,
    String? error,
    String? errorCode,
    int? upBps,
    int? downBps,
    int? upTotal,
    int? downTotal,
  }) =>
      EngineState(
        status: status ?? this.status,
        activeProfileId: activeProfileId ?? this.activeProfileId,
        connectedSince: connectedSince ?? this.connectedSince,
        error: error ?? this.error,
        errorCode: errorCode ?? this.errorCode,
        upBps: upBps ?? this.upBps,
        downBps: downBps ?? this.downBps,
        upTotal: upTotal ?? this.upTotal,
        downTotal: downTotal ?? this.downTotal,
        failover: failover,
        progress: progress,
        torPath: torPath,
        usage: usage,
      );
}

class ImportResult {
  const ImportResult(this.profiles, this.errors, {this.failure});
  final List<ProfileInfo> profiles;
  final List<String> errors;

  /// Why nothing could be imported, with the core's code, so it can be shown in the user's language.
  final EngineException? failure;
}

/// Provider metadata from a subscription response (all optional).
class SubscriptionInfo {
  const SubscriptionInfo({
    this.upload = 0,
    this.download = 0,
    this.total = 0,
    this.expire,
    this.updateIntervalHours = 0,
    this.title = '',
    this.verified = false,
    this.signedAt = 0,
    this.protocolOrder = const {},
  });

  /// When the verified answer was signed (Unix seconds), 0 when it was not verified. The next answer must not
  /// be older, or it is a replay.
  final int signedAt;

  /// The same figures with nothing verified: used when the provider's key changes or its clock was set back.
  SubscriptionInfo unsigned() => SubscriptionInfo(
        upload: upload,
        download: download,
        total: total,
        expire: expire,
        updateIntervalHours: updateIntervalHours,
        title: title,
      );

  /// The answer carried a valid signature from the provider's key.
  final bool verified;

  /// The order of protocols the provider asks for (signed): the default under '', and each country by code.
  final Map<String, List<String>> protocolOrder;

  final int upload;
  final int download;

  /// Data cap in bytes; 0 = unlimited/unknown.
  final int total;
  final DateTime? expire;
  final int updateIntervalHours;
  final String title;

  int get used => upload + download;

  factory SubscriptionInfo.fromJson(Map<String, dynamic> j) {
    final expire = (j['expire'] as num?)?.toInt() ?? 0;
    return SubscriptionInfo(
      upload: (j['upload'] as num?)?.toInt() ?? 0,
      download: (j['download'] as num?)?.toInt() ?? 0,
      total: (j['total'] as num?)?.toInt() ?? 0,
      expire: expire > 0 ? DateTime.fromMillisecondsSinceEpoch(expire * 1000) : null,
      updateIntervalHours: (j['update_interval_hours'] as num?)?.toInt() ?? 0,
      title: j['title'] as String? ?? '',
      verified: j['verified'] as bool? ?? false,
      signedAt: (j['signed_at'] as num?)?.toInt() ?? 0,
      protocolOrder: {
        for (final e in (j['protocol_order'] as Map? ?? const {}).entries)
          '${e.key}': [for (final p in (e.value as List? ?? const [])) '$p'],
      },
    );
  }

  Map<String, dynamic> toJson() => {
        'upload': upload,
        'download': download,
        'total': total,
        if (expire != null) 'expire': expire!.millisecondsSinceEpoch ~/ 1000,
        'update_interval_hours': updateIntervalHours,
        'title': title,
        if (verified) 'verified': true,
        if (signedAt > 0) 'signed_at': signedAt,
        if (protocolOrder.isNotEmpty) 'protocol_order': protocolOrder,
      };
}

class SubscriptionResult {
  const SubscriptionResult(this.profiles, this.errors, this.info);
  final List<ProfileInfo> profiles;
  final List<String> errors;
  final SubscriptionInfo info;
}

/// One input of a protocol's profile editor (see core/profile/form.go).
class FormFieldSpec {
  const FormFieldSpec({
    required this.key,
    required this.label,
    required this.kind,
    this.help = '',
    this.required = false,
    this.choices = const [],
    this.defaultValue = '',
    this.advanced = false,
    this.warning,
  });

  final String key;
  final String label;

  /// text, secret, int, bool, choice, multiline or list.
  final String kind;
  final String help;
  final bool required;
  final List<String> choices;
  final String defaultValue;

  /// Shown only after "More options".
  final bool advanced;

  /// What to tell the user while this setting is on (a weakness the setting brings).
  final WarningSpec? warning;

  factory FormFieldSpec.fromJson(Map<String, dynamic> j) => FormFieldSpec(
    key: j['key'] as String,
    label: j['label'] as String,
    kind: j['kind'] as String,
    help: j['help'] as String? ?? '',
    required: j['required'] as bool? ?? false,
    choices: [for (final c in (j['choices'] as List? ?? const [])) c as String],
    defaultValue: j['default'] as String? ?? '',
    advanced: j['advanced'] as bool? ?? false,
    warning: j['warning'] == null ? null : WarningSpec.fromJson(j['warning'] as Map<String, dynamic>),
  );
}

/// The editor of one protocol.
class ProtocolFormSpec {
  const ProtocolFormSpec({required this.protocol, required this.label, required this.fields, this.warnings = const []});

  final String protocol;
  final String label;
  final List<FormFieldSpec> fields;

  /// What is true of the protocol whatever its settings are (see core/profile/warning.go).
  final List<WarningSpec> warnings;

  factory ProtocolFormSpec.fromJson(Map<String, dynamic> j) => ProtocolFormSpec(
    protocol: j['protocol'] as String,
    label: j['label'] as String,
    fields: [for (final f in (j['fields'] as List? ?? const [])) FormFieldSpec.fromJson(f as Map<String, dynamic>)],
    warnings: [for (final w in (j['warnings'] as List? ?? const [])) WarningSpec.fromJson(w as Map<String, dynamic>)],
  );
}

/// How one candidate resolver did when a DNS tunnel was tested through it.
class ResolverScanResult {
  const ResolverScanResult({required this.resolver, this.ms = 0, this.error = ''});

  final String resolver;

  /// The time the tunnel's handshake took, in milliseconds; 0 when it did not work.
  final int ms;
  final String error;

  bool get works => ms > 0;

  factory ResolverScanResult.fromJson(Map<String, dynamic> j) => ResolverScanResult(
        resolver: j['resolver'] as String,
        ms: (j['ms'] as num?)?.toInt() ?? 0,
        error: j['error'] as String? ?? '',
      );
}

/// A weakness of a protocol or setting the user should know about: easy to recognise, not encrypted, slow.
/// [code] is stable and translated by the app; [text] is the core's English fallback.
class WarningSpec {
  const WarningSpec({required this.code, required this.text, this.risk = true});

  final String code;
  final String text;

  /// A "risk" weakens privacy or is easy to recognise; otherwise it is only good to know ("info").
  final bool risk;

  factory WarningSpec.fromJson(Map<String, dynamic> j) =>
      WarningSpec(code: j['code'] as String, text: j['text'] as String? ?? '', risk: (j['level'] as String?) != 'info');
}

abstract class VpnEngine {
  /// Status, traffic and failover updates.
  Stream<EngineState> get states;

  /// Log records from the core (and the engine's own, with source `app`).
  Stream<LogRecord> get logs;

  /// What the core logs now (`logging.get`, docs/logging.md §3).
  Future<LoggingMode> loggingMode();

  /// Keeps records down to [level] (`info`, `debug`, `trace`; '' = the build's default) until [until], when
  /// the core goes back to its default by itself (`logging.set`).
  Future<void> setLogging(String level, {DateTime? until});

  /// Human-readable engine name for the settings screen.
  String get name;

  Future<void> connect(
    ProfileInfo profile, {
    List<ProfileInfo> fallbacks = const [],
    ConnectOptions options = const ConnectOptions(),
  });
  Future<void> disconnect();
  Future<ImportResult> importText(String text);

  /// Returns latency in ms, or -1 if unreachable.
  Future<int> testLatency(ProfileInfo profile);

  /// Downloads a subscription. [request] is {"url", "auth": {...}, "user_agent"}
  /// (see core/subscription). Throws an exception with a user-facing message on failure.
  Future<SubscriptionResult> fetchSubscription(Map<String, dynamic> request);

  /// "Stop VPN when app is closed". Used where the OS reports app closure (Android).
  Future<void> setStopOnClose(bool value);

  /// The profile editor of every protocol the core can build by hand.
  Future<List<ProtocolFormSpec>> forms();

  /// Builds a profile from the editor's [values] ([protocol] for a new one), or
  /// applies them to a copy of [profile] when editing. Throws [EngineException]
  /// with a message for the user when a value is wrong.
  Future<ProfileInfo> buildProfile(Map<String, String> values, {String? protocol, ProfileInfo? profile});

  /// Asks a public service, through the running tunnel, which address and country it sees.
  /// Throws [EngineException] when no tunnel can carry the request or the service fails.
  Future<ExitInfo> exitInfo();

  /// What every server has carried, day by day. The core counts it, with or without the app.
  Future<UsageReport> usage();

  /// Starts the count of servers again.
  Future<UsageReport> resetUsage(List<String> ids);

  /// Replaces all data limits, by server. The core holds the connection to them.
  Future<void> setLimits(Map<String, DataLimit> limits);

  /// Checks the text of a bypass list: what it holds and which lines cannot be used.
  Future<BypassReport> parseBypass(String text);

  /// The devices of the mesh a connected Tailscale / Headscale profile has joined.
  /// Throws [EngineException] (NOT_RUNNING) when no mesh profile is connected.
  Future<MeshStatus> meshStatus();

  /// Uses the device [id] as the exit for all traffic, or the normal connection again when [id] is empty.
  /// Returns the mesh as it is afterwards. Throws [EngineException] when the device is not an exit.
  Future<MeshStatus> setMeshExit(String id);

  /// What the editor shows for [profile].
  Future<Map<String, String>> profileValues(ProfileInfo profile);

  /// The weaknesses of [profile]: its protocol's and the ones its settings cause.
  Future<List<WarningSpec>> warnings(ProfileInfo profile);

  /// Tests a DNS tunnel ([domain], the server's [pubKey] in hex) through each of [resolvers] (none: a list of
  /// well-known ones) and returns them, the working ones first. Throws [EngineException] (SCAN_CONNECTED) while
  /// the VPN is on: the scan has to use the network directly.
  Future<List<ResolverScanResult>> scanResolvers({
    required String domain,
    required String pubKey,
    List<String> resolvers = const [],
  });

  /// The share link of [profile]. Throws [EngineException] when the protocol has none.
  Future<String> exportLink(ProfileInfo profile);

  void dispose();
}
