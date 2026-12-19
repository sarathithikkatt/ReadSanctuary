import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../data/services/diagnostic_log_service.dart';

/// Privacy-preserving local diagnostic log viewer, filter, and exporter.
class DiagnosticLogsScreen extends ConsumerStatefulWidget {
  const DiagnosticLogsScreen({super.key});

  @override
  ConsumerState<DiagnosticLogsScreen> createState() =>
      _DiagnosticLogsScreenState();
}

class _DiagnosticLogsScreenState extends ConsumerState<DiagnosticLogsScreen> {
  LogSeverity? _selectedLevel;
  List<DiagnosticLogEntry> _entries = const [];
  int _logSizeBytes = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    if (!_loading && mounted) {
      setState(() => _loading = true);
    }
    final service = ref.read(diagnosticLogServiceProvider);
    final entries = await service.getEntries(levelFilter: _selectedLevel);
    final sizeBytes = await service.getLogSizeBytes();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _logSizeBytes = sizeBytes;
      _loading = false;
    });
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _copyReport() async {
    final service = ref.read(diagnosticLogServiceProvider);
    final text = await service.exportAsText(levelFilter: _selectedLevel);
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Diagnostic report copied to clipboard.')),
    );
  }

  Future<void> _exportReport() async {
    try {
      final service = ref.read(diagnosticLogServiceProvider);
      final report = await service.exportAsText(levelFilter: _selectedLevel);
      final filename =
          'readsanctuary_diagnostics_${DateTime.now().millisecondsSinceEpoch}.log';

      File targetFile;
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        final tempDir = await getTemporaryDirectory();
        targetFile = File(p.join(tempDir.path, filename));
        await targetFile.writeAsString(report);
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(targetFile.path, mimeType: 'text/plain')],
            text: 'ReadSanctuary Local Diagnostic Report',
          ),
        );
      } else {
        final saveLocation = await getSaveLocation(suggestedName: filename);
        if (saveLocation == null) return;
        targetFile = File(saveLocation.path);
        await targetFile.writeAsString(report);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Exported diagnostic log to ${targetFile.path}')),
        );
      }
    } catch (e, st) {
      await ref.read(diagnosticLogServiceProvider).error(
            'DiagnosticLogsScreen',
            'Failed exporting diagnostic report',
            error: e,
            stackTrace: st,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  Future<void> _clearLogs() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Diagnostic Logs?'),
        content: const Text(
          'This removes all locally recorded errors and events from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(diagnosticLogServiceProvider).clearLogs();
    await _loadLogs();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Diagnostic logs cleared.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnostic Error Logs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_outlined),
            tooltip: 'Copy diagnostic report',
            onPressed: _copyReport,
          ),
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'Export diagnostic log',
            onPressed: _exportReport,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear diagnostic logs',
            onPressed: _clearLogs,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EFEA),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD6CEC3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.shield_outlined,
                  color: Color(0xFF3E2723),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '100% local diagnostics (${_entries.length} entries • ${_formatBytes(_logSizeBytes)}). Zero tracking SDKs; keys and voucher tokens are redacted.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF2B211E),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _selectedLevel == null,
                  onSelected: (_) {
                    setState(() => _selectedLevel = null);
                    _loadLogs();
                  },
                ),
                ChoiceChip(
                  label: const Text('Errors'),
                  selected: _selectedLevel == LogSeverity.error,
                  onSelected: (_) {
                    setState(() => _selectedLevel = LogSeverity.error);
                    _loadLogs();
                  },
                ),
                ChoiceChip(
                  label: const Text('Warnings'),
                  selected: _selectedLevel == LogSeverity.warning,
                  onSelected: (_) {
                    setState(() => _selectedLevel = LogSeverity.warning);
                    _loadLogs();
                  },
                ),
                ChoiceChip(
                  label: const Text('Info'),
                  selected: _selectedLevel == LogSeverity.info,
                  onSelected: (_) {
                    setState(() => _selectedLevel = LogSeverity.info);
                    _loadLogs();
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _entries.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                size: 48,
                                color: Colors.green.shade700,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'No diagnostic events recorded yet.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Unexpected errors or backup/sync warnings appear here locally.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadLogs,
                        child: ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: _entries.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) =>
                              _DiagnosticEntryCard(entry: _entries[index]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _DiagnosticEntryCard extends StatelessWidget {
  final DiagnosticLogEntry entry;

  const _DiagnosticEntryCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final Color badgeBg;
    final Color badgeFg;
    switch (entry.level) {
      case LogSeverity.error:
        badgeBg = const Color(0xFFFEE2E2);
        badgeFg = const Color(0xFF991B1B);
      case LogSeverity.warning:
        badgeBg = const Color(0xFFFEF3C7);
        badgeFg = const Color(0xFF92400E);
      case LogSeverity.info:
        badgeBg = const Color(0xFFDBEAFE);
        badgeFg = const Color(0xFF1E40AF);
    }

    final localTime = entry.timestamp.toLocal().toString().split('.').first;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        title: Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                entry.level.label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: badgeFg,
                ),
              ),
            ),
            Text(
              entry.source,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.message,
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                localTime,
                style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700),
              ),
            ],
          ),
        ),
        children: [
          if (entry.stackTrace != null && entry.stackTrace!.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                entry.stackTrace!,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11.5,
                ),
              ),
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'No stack trace attached to this event.',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ),
        ],
      ),
    );
  }
}
