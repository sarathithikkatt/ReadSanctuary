import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Severity levels for local privacy-preserving diagnostic logs.
enum LogSeverity {
  info('INFO'),
  warning('WARN'),
  error('ERROR');

  final String label;
  const LogSeverity(this.label);

  static LogSeverity fromString(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'ERROR':
        return LogSeverity.error;
      case 'WARN':
      case 'WARNING':
        return LogSeverity.warning;
      default:
        return LogSeverity.info;
    }
  }
}

/// Immutable single event stored in the local diagnostic log.
class DiagnosticLogEntry {
  final DateTime timestamp;
  final LogSeverity level;
  final String source;
  final String message;
  final String? stackTrace;

  const DiagnosticLogEntry({
    required this.timestamp,
    required this.level,
    required this.source,
    required this.message,
    this.stackTrace,
  });

  Map<String, dynamic> toJson() => {
        'ts': timestamp.toUtc().toIso8601String(),
        'level': level.label,
        'source': source,
        'message': message,
        if (stackTrace != null && stackTrace!.isNotEmpty) 'stack': stackTrace,
      };

  factory DiagnosticLogEntry.fromJson(Map<String, dynamic> json) {
    return DiagnosticLogEntry(
      timestamp: DateTime.tryParse(json['ts']?.toString() ?? '')?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      level: LogSeverity.fromString(json['level']?.toString()),
      source: json['source']?.toString() ?? 'App',
      message: json['message']?.toString() ?? '',
      stackTrace: json['stack']?.toString(),
    );
  }

  String toFormattedText() {
    final ts = timestamp.toUtc().toIso8601String();
    final base = '[$ts] [${level.label}] [$source] $message';
    if (stackTrace == null || stackTrace!.isEmpty) return base;
    return '$base\n$stackTrace';
  }
}

/// Privacy-preserving, 100% local diagnostic error and event logger.
///
/// - Zero third-party analytics/telemetry SDKs.
/// - Stores bounded JSON-lines logs under `<AppDocs>/logs/diagnostics.jsonl`.
/// - Automatically redacts tokens, voucher signatures, and API keys before persistence.
class DiagnosticLogService {
  static final DiagnosticLogService instance = DiagnosticLogService();

  static const int defaultMaxEntries = 200;
  static const int defaultMaxFileBytes = 256 * 1024;
  static const int maxStackLines = 12;
  static const int maxStackChars = 1200;

  final Future<Directory> Function()? _baseDirProvider;
  final bool persistToDisk;
  final int maxEntries;
  final int maxFileBytes;
  final DateTime Function() _clock;

  final ListQueue<DiagnosticLogEntry> _memoryBuffer = ListQueue();
  bool _hydrated = false;
  int _lastKnownSizeBytes = 0;
  Future<void> _ioChain = Future<void>.value();

  DiagnosticLogService({
    Future<Directory> Function()? baseDirProvider,
    this.persistToDisk = true,
    this.maxEntries = defaultMaxEntries,
    this.maxFileBytes = defaultMaxFileBytes,
    DateTime Function()? clock,
  })  : _baseDirProvider = baseDirProvider,
        _clock = clock ?? DateTime.now;

  /// Redacts tokens, signed vouchers, bearer secrets, and API keys from log text.
  static String sanitize(String raw) {
    var output = raw;
    // Signed ReadSanctuary vouchers: RS1.<payload>.<signature>
    output = output.replaceAll(
      RegExp(r'RS1\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+'),
      'RS1.<redacted>',
    );
    // Bearer / OAuth headers
    output = output.replaceAllMapped(
      RegExp(r'(Bearer\s+)[A-Za-z0-9._~+/-]+=*', caseSensitive: false),
      (m) => '${m.group(1)}<redacted>',
    );
    // RevenueCat public/private SDK keys (goog_..., appl_..., rcb_...)
    output = output.replaceAllMapped(
      RegExp(r'\b(goog|appl|rcb)_[A-Za-z0-9]{8,}\b'),
      (m) => '${m.group(1)}_<redacted>',
    );
    // Query/form key=value parameters for tokens, keys, passwords
    output = output.replaceAllMapped(
      RegExp(
        r'((?:api_?key|access_?token|refresh_?token|password|secret|key)\s*[=:]\s*)([^\s&;,]+)',
        caseSensitive: false,
      ),
      (m) => '${m.group(1)}<redacted>',
    );
    return output;
  }

  static String? _truncateStackTrace(StackTrace? stackTrace) {
    if (stackTrace == null) return null;
    final sanitized = sanitize(stackTrace.toString().trim());
    if (sanitized.isEmpty) return null;
    final lines = sanitized.split('\n').take(maxStackLines).join('\n');
    if (lines.length <= maxStackChars) return lines;
    return '${lines.substring(0, maxStackChars)}...';
  }

  Future<File?> _resolveLogFile() async {
    try {
      final Directory baseDir;
      if (_baseDirProvider != null) {
        baseDir = await _baseDirProvider();
      } else {
        baseDir = await getApplicationDocumentsDirectory();
      }
      final logDir = Directory(p.join(baseDir.path, 'logs'));
      if (!await logDir.exists()) {
        await logDir.create(recursive: true);
      }
      return File(p.join(logDir.path, 'diagnostics.jsonl'));
    } catch (_) {
      return null;
    }
  }

  Future<void> _ensureHydrated() async {
    if (_hydrated) return;
    _hydrated = true;
    if (!persistToDisk) return;

    final file = await _resolveLogFile();
    if (file == null || !await file.exists()) {
      _lastKnownSizeBytes = 0;
      return;
    }

    try {
      _lastKnownSizeBytes = await file.length();
      final lines = await file.readAsLines();
      final loaded = <DiagnosticLogEntry>[];
      for (final line in lines) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) continue;
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is Map<String, dynamic>) {
            loaded.add(DiagnosticLogEntry.fromJson(decoded));
          }
        } catch (_) {
          // Ignore malformed log line rather than failing log inspection.
        }
      }

      // Preserve any events already logged in-memory before hydration finished.
      final existing = _memoryBuffer.toList();
      _memoryBuffer.clear();
      final combined = [...loaded, ...existing];
      final start =
          combined.length > maxEntries ? combined.length - maxEntries : 0;
      for (final entry in combined.sublist(start)) {
        _memoryBuffer.addLast(entry);
      }
    } catch (_) {}
  }

  /// Appends an entry to the in-memory ring buffer and schedules serialized disk persistence.
  Future<void> log(
    LogSeverity level,
    String source,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    final fullMessage = error == null
        ? sanitize(message)
        : sanitize('$message (${error.runtimeType}: $error)');
    final entry = DiagnosticLogEntry(
      timestamp: _clock().toUtc(),
      level: level,
      source: sanitize(source),
      message: fullMessage,
      stackTrace: _truncateStackTrace(stackTrace),
    );

    _memoryBuffer.addLast(entry);
    while (_memoryBuffer.length > maxEntries) {
      _memoryBuffer.removeFirst();
    }

    if (!persistToDisk) {
      _hydrated = true;
      _lastKnownSizeBytes +=
          utf8.encode('${jsonEncode(entry.toJson())}\n').length;
      return Future<void>.value();
    }

    _ioChain = _ioChain.then((_) => _persistEntry(entry));
    return _ioChain;
  }

  Future<void> _persistEntry(DiagnosticLogEntry entry) async {
    await _ensureHydrated();
    final file = await _resolveLogFile();
    if (file == null) return;

    try {
      await file.writeAsString(
        '${jsonEncode(entry.toJson())}\n',
        mode: FileMode.append,
        flush: true,
      );
      _lastKnownSizeBytes = await file.length();
      await _trimFileIfNeeded(file);
    } catch (_) {}
  }

  Future<void> _trimFileIfNeeded(File file) async {
    try {
      final length = await file.length();
      _lastKnownSizeBytes = length;
      if (length <= maxFileBytes) return;
      final serialized =
          _memoryBuffer.map((e) => '${jsonEncode(e.toJson())}\n').join();
      await file.writeAsString(serialized, flush: true);
      _lastKnownSizeBytes = await file.length();
    } catch (_) {}
  }

  Future<void> info(String source, String message) =>
      log(LogSeverity.info, source, message);

  Future<void> warning(
    String source,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) =>
      log(LogSeverity.warning, source, message,
          error: error, stackTrace: stackTrace);

  Future<void> error(
    String source,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) =>
      log(LogSeverity.error, source, message,
          error: error, stackTrace: stackTrace);

  /// Returns stored diagnostic entries newest-first, optionally filtered by [levelFilter].
  Future<List<DiagnosticLogEntry>> getEntries({
    LogSeverity? levelFilter,
  }) async {
    if (persistToDisk) {
      await _ioChain;
      await _ensureHydrated();
    }
    final iterable = levelFilter == null
        ? _memoryBuffer
        : _memoryBuffer.where((e) => e.level == levelFilter);
    return iterable.toList().reversed.toList();
  }

  /// Returns current diagnostic log size in bytes.
  Future<int> getLogSizeBytes() async {
    if (persistToDisk) {
      await _ioChain;
      await _ensureHydrated();
    }
    return _lastKnownSizeBytes;
  }

  /// Formats all diagnostic entries into a plain-text report suitable for sharing or bug reports.
  Future<String> exportAsText({
    String appVersion = '1.3.0',
    LogSeverity? levelFilter,
  }) async {
    final entries = await getEntries(levelFilter: levelFilter);
    final platformSummary = kIsWeb
        ? 'web'
        : '${Platform.operatingSystem} (${Platform.operatingSystemVersion})';
    final buffer = StringBuffer()
      ..writeln('ReadSanctuary Diagnostic Report')
      ..writeln('App Version: $appVersion')
      ..writeln('Platform: $platformSummary')
      ..writeln('Generated (UTC): ${_clock().toUtc().toIso8601String()}')
      ..writeln('Entries: ${entries.length}')
      ..writeln(
          'Privacy Notice: Generated locally; tokens and keys are redacted.')
      ..writeln('=' * 60);

    if (entries.isEmpty) {
      buffer.writeln('(No diagnostic entries recorded.)');
    } else {
      for (final entry in entries.reversed) {
        buffer.writeln(entry.toFormattedText());
        buffer.writeln('-' * 40);
      }
    }
    return buffer.toString();
  }

  /// Clears both the in-memory ring buffer and the on-disk log file.
  Future<void> clearLogs() async {
    _memoryBuffer.clear();
    _lastKnownSizeBytes = 0;
    _hydrated = true;
    if (!persistToDisk) return;
    _ioChain = _ioChain.then((_) async {
      final file = await _resolveLogFile();
      if (file != null && await file.exists()) {
        try {
          await file.delete();
        } catch (_) {}
      }
    });
    return _ioChain;
  }
}

/// Installs global Flutter and platform async error handlers feeding [logger].
void installGlobalErrorHandlers(DiagnosticLogService logger) {
  final previousFlutterError = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    logger.error(
      details.library ?? 'FlutterFramework',
      details.exceptionAsString(),
      stackTrace: details.stack,
    );
    if (previousFlutterError != null) {
      previousFlutterError(details);
    } else {
      FlutterError.presentError(details);
    }
  };

  final previousPlatformError = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    logger.error(
      'PlatformDispatcher',
      'Unhandled async error',
      error: error,
      stackTrace: stack,
    );
    if (previousPlatformError != null) {
      return previousPlatformError(error, stack);
    }
    return true;
  };
}

final diagnosticLogServiceProvider = Provider<DiagnosticLogService>((ref) {
  return DiagnosticLogService.instance;
});
