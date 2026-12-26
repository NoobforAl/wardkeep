import '../engine/engine.dart';
import 'app_localizations.dart';
import 'form_text.dart';
import 'l10n.dart' show errorCodeText;

/// The translation of a failure the core reported by [code], or null for a code
/// that has none (the core's English message is shown instead).
String? translateCode(AppLocalizations l, String code, Map<String, String> args) {
  String label() => formLabel(l, args['label'] ?? '');
  return switch (code) {
    'FORM_REQUIRED' => l.formRequired(label()),
    'FORM_NOT_NUMBER' => l.formNotNumber(label()),
    'FORM_NOT_BOOL' => l.formNotBool(label()),
    'FORM_BAD_CHOICE' => l.formBadChoice(label(), args['value'] ?? '', args['choices'] ?? ''),
    'FORM_REALITY_ONLY_VLESS' => l.formRealityOnlyVless,
    'FORM_UNKNOWN_SECURITY' => l.formUnknownSecurity(args['value'] ?? ''),
    'FORM_RESERVED_BYTES' => l.formReservedBytes,
    'FORM_REALITY_KEY_REQUIRED' => l.formRealityKeyRequired,
    'IMPORT_UNSUPPORTED' =>
      (args['scheme'] ?? '').isEmpty ? l.importUnsupported : l.importUnsupportedScheme(args['scheme']!),
    'IMPORT_NOTHING' => l.importNoServer,
    'IMPORT_XRAY_SERVER' => l.importXrayServer,
    'IMPORT_JSON_SYNTAX' => l.importJsonSyntax(args['found'] ?? '', _int(args['line']), _int(args['column'])),
    'IMPORT_JSON_END' => l.importJsonEnd(_int(args['line']), _int(args['column'])),
    'IMPORT_JSON_NO_SERVER' =>
      (args['found'] ?? '').isEmpty ? l.importJsonNoServer : l.importJsonNoServerFound(args['found']!),
    'IMPORT_TOO_LARGE' => l.importTooLarge(_int(args['limit'], 8)),
    'IMPORT_RVPN_NEEDS_SERVER' => l.importRvpnNeedsServer,
    'AUTH_FAILED' => l.subAuthFailed,
    'SUB_HTTP' => l.subHttp(args['status'] ?? ''),
    // The download failed; the core says how (refused, timed out, no such host, ...) in `reason`.
    'SUBSCRIPTION_FAILED' => errorCodeText(l, args['reason'] ?? ''),
    'SUB_TOO_LARGE' => l.subTooLarge,
    'SUB_BAD_URL' => l.subBadUrl,
    'SUB_UNSIGNED' => l.subUnsigned,
    'SUB_BAD_SIGNATURE' => l.subBadSignature,
    'SUB_STALE' => l.subStale,
    'SUB_INSECURE_REDIRECT' => l.subInsecureRedirect,
    'SCAN_CONNECTED' => l.scanConnected,
    'SUB_BAD_KEY' => l.subErrKey,
    'MESH_FAILED' => l.errMeshExit,
    _ => null,
  };
}

int _int(String? s, [int fallback = 0]) => int.tryParse(s ?? '') ?? fallback;

/// What to tell the user about an error from the core, in their language.
String describeError(AppLocalizations l, Object e) {
  if (e is EngineException) return translateCode(l, e.code, e.args) ?? e.message;
  return e.toString().replaceFirst(RegExp(r'^(Bad state|[A-Za-z]*Exception|[A-Z_]+): '), '');
}

/// Why a line of a bypass list cannot be used, in the user's language.
String bypassIssueText(AppLocalizations l, BypassIssue i) => switch (i.code) {
  'EMPTY_EXPRESSION' => l.bypassIssueEmptyExpression,
  'BAD_EXPRESSION' => l.bypassIssueBadExpression,
  'BAD_NAME' => l.bypassIssueBadName,
  'GEO_UNSUPPORTED' => l.bypassIssueGeo,
  'BAD_ENTRY' => l.bypassIssueBadEntry,
  'TOO_MANY' => l.bypassIssueTooMany(i.limit),
  _ => i.message,
};

/// The finer-grained connection status (Tor's steps) in the user's language, or null when there is none.
String? progressDetail(AppLocalizations l, ConnectProgress p) => switch (p.detailCode) {
  'TOR_STARTING' => l.torStarting,
  'TOR_BOOTSTRAP' => l.torBootstrap(p.detailN),
  'TOR_CIRCUIT' => l.torCircuit,
  'TOR_RETRY' => l.torRetry(p.detailN, p.detailM),
  _ => p.detail,
};

/// What a log record that tells the user of a failure says, in their language: the translation of its
/// `code` where the app has one, else the record's own (English) message.
String logRecordText(AppLocalizations l, LogRecord record) {
  if (record.code.isNotEmpty) {
    final translated = errorCodeText(l, record.code) ?? translateCode(l, record.code, const {});
    if (translated != null) return translated;
  }
  return record.msg.isNotEmpty ? record.msg : record.err;
}
