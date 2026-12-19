import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/services/diagnostic_log_service.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('readsanctuary_diag_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('DiagnosticLogService', () {
    test('redacts signed vouchers, bearer tokens, SDK keys, and api keys', () {
      const raw =
          'Failed with RS1.eyJpZCI6InRlc3QifQ.sig1234567890 Bearer ya29.secretToken123 goog_AbCdEfGhIjKlMnOp appl_QrStUvWxYz123456 api_key=supersecret123';
      final sanitized = DiagnosticLogService.sanitize(raw);

      expect(sanitized, contains('RS1.<redacted>'));
      expect(sanitized, contains('Bearer <redacted>'));
      expect(sanitized, contains('goog_<redacted>'));
      expect(sanitized, contains('appl_<redacted>'));
      expect(sanitized, contains('api_key=<redacted>'));
      expect(sanitized, isNot(contains('sig1234567890')));
      expect(sanitized, isNot(contains('ya29.secretToken123')));
      expect(sanitized, isNot(contains('AbCdEfGhIjKlMnOp')));
      expect(sanitized, isNot(contains('QrStUvWxYz123456')));
      expect(sanitized, isNot(contains('supersecret123')));
    });

    test(
        'persists, reloads across instances, filters by level, exports, and clears',
        () async {
      var tick = 0;
      final service = DiagnosticLogService(
        baseDirProvider: () async => tempDir,
        clock: () => DateTime.utc(2026, 12, 19, 10, 0, tick++),
      );

      await service.info('AppBootstrap', 'Started cleanly');
      await service.warning('BackupService', 'Transient retry');
      await service.error(
        'Billing',
        'Purchase error with token RS1.abc.xyz123',
        error: StateError('store unavailable'),
        stackTrace: StackTrace.current,
      );

      final all = await service.getEntries();
      expect(all.length, 3);
      expect(all.first.level, LogSeverity.error);
      expect(all.first.message, contains('RS1.<redacted>'));
      expect(all.last.level, LogSeverity.info);

      final errorsOnly =
          await service.getEntries(levelFilter: LogSeverity.error);
      expect(errorsOnly.length, 1);
      expect(errorsOnly.single.source, 'Billing');

      // Reload from disk with a brand-new DiagnosticLogService instance
      final reloaded = DiagnosticLogService(
        baseDirProvider: () async => tempDir,
      );
      final diskEntries = await reloaded.getEntries();
      expect(diskEntries.length, 3);
      expect(await reloaded.getLogSizeBytes(), greaterThan(0));

      final report = await reloaded.exportAsText(appVersion: '1.3.0');
      expect(report, contains('ReadSanctuary Diagnostic Report'));
      expect(report, contains('App Version: 1.3.0'));
      expect(report, contains('[ERROR] [Billing]'));
      expect(report, isNot(contains('xyz123')));

      await reloaded.clearLogs();
      expect(await reloaded.getEntries(), isEmpty);
      expect(await reloaded.getLogSizeBytes(), 0);
    });

    test('enforces maxEntries ring buffer and compacts oversized files',
        () async {
      final service = DiagnosticLogService(
        baseDirProvider: () async => tempDir,
        maxEntries: 5,
        maxFileBytes: 400,
      );

      for (int i = 0; i < 12; i++) {
        await service.info('LoopTest', 'Entry number $i with padding payload');
      }

      final entries = await service.getEntries();
      expect(entries.length, 5);
      expect(entries.first.message, contains('Entry number 11'));
      expect(entries.last.message, contains('Entry number 7'));
    });
  });
}
