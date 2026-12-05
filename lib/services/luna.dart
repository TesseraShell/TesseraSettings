import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Privileged LS2 (Luna) bus client driven via `/usr/bin/luna-send`.
///
/// Key invariants verified on LG webOS 25 (10.3.1):
/// - `luna-send` exits silently if stdin is a pipe/socket -> must pass `< /dev/null`.
/// - `workingDirectory: '/'` avoids holding bind-mount cwd busy (`EBUSY`) on deploy.
class Luna {
  Luna._();

  static const String _lunaSend = '/usr/bin/luna-send';

  static bool? _cachedIsWebOs;

  static bool get isWebOs {
    _cachedIsWebOs ??= File(_lunaSend).existsSync();
    return _cachedIsWebOs!;
  }

  static Future<Map<String, Object?>?> call(
    String uri,
    Map<String, Object?> payload, {
    Duration timeout = const Duration(seconds: 4),
  }) async {
    if (!isWebOs) return null;

    final String encoded = jsonEncode(payload).replaceAll("'", "'\\''");
    final String cmd = "$_lunaSend -n 1 '$uri' '$encoded' < /dev/null";

    final Process process;
    try {
      process = await Process.start(
        '/bin/sh',
        <String>['-c', cmd],
        workingDirectory: '/',
      );
    } on ProcessException {
      return null;
    }

    final Future<String> stdoutFuture =
        process.stdout.transform(utf8.decoder).join();
    unawaited(process.stderr.drain<void>());

    final String out;
    try {
      out = await stdoutFuture.timeout(timeout);
    } on TimeoutException {
      process.kill(ProcessSignal.sigkill);
      return null;
    }

    final String trimmed = out.trim();
    if (trimmed.isEmpty) return null;

    try {
      final Object? decoded = jsonDecode(trimmed);
      return decoded is Map<String, Object?> ? decoded : null;
    } on FormatException {
      return null;
    }
  }
}
