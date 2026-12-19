import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/backup/backup_diff_preview.dart';
import '../../../../data/backup/restore_backup_service.dart';

/// User choices returned from [RsbkConflictReviewSheet].
class RsbkReviewDecision {
  final RestoreMode mode;
  final Map<String, ConflictResolution> bookDecisions;

  const RsbkReviewDecision({
    required this.mode,
    required this.bookDecisions,
  });
}

/// Interactive diff preview & per-book conflict resolution sheet displayed
/// before applying `.rsbk` snapshots from local storage or Google Drive.
class RsbkConflictReviewSheet extends StatefulWidget {
  final BackupDiffPreview preview;
  final RestoreMode initialMode;

  const RsbkConflictReviewSheet({
    super.key,
    required this.preview,
    this.initialMode = RestoreMode.smartMerge,
  });

  static Future<RsbkReviewDecision?> show(
    BuildContext context, {
    required BackupDiffPreview preview,
    RestoreMode initialMode = RestoreMode.smartMerge,
  }) {
    return showModalBottomSheet<RsbkReviewDecision>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => RsbkConflictReviewSheet(
        preview: preview,
        initialMode: initialMode,
      ),
    );
  }

  @override
  State<RsbkConflictReviewSheet> createState() =>
      _RsbkConflictReviewSheetState();
}

class _RsbkConflictReviewSheetState extends State<RsbkConflictReviewSheet> {
  late RestoreMode _mode;
  late Map<String, ConflictResolution> _decisions;
  bool _conflictsOnly = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _decisions = widget.preview.defaultDecisions();
  }

  void _applyBulkDecision(ConflictResolution? resolution) {
    setState(() {
      if (resolution == null) {
        _decisions = widget.preview.defaultDecisions();
      } else {
        _decisions = {
          for (final item in widget.preview.bookChanges)
            item.decisionKey: resolution,
        };
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.preview;
    final exportedLabel = p.exportedAt > 0
        ? DateFormat.yMMMd().add_jm().format(
              DateTime.fromMillisecondsSinceEpoch(p.exportedAt),
            )
        : 'Unknown date';

    final visibleChanges = _conflictsOnly
        ? p.bookChanges.where((c) => c.isConflict).toList()
        : p.bookChanges;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'Review Backup Diff & Conflicts',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Schema v${p.schemaVersion} • From ${p.deviceId} • $exportedLabel',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        ChoiceChip(
                          label: const Text('Smart Merge (Selective)'),
                          selected: _mode == RestoreMode.smartMerge,
                          onSelected: (_) =>
                              setState(() => _mode = RestoreMode.smartMerge),
                        ),
                        ChoiceChip(
                          label: const Text('Overwrite Local Library'),
                          selected: _mode == RestoreMode.overwrite,
                          selectedColor: Colors.red.withOpacity(0.18),
                          onSelected: (_) =>
                              setState(() => _mode = RestoreMode.overwrite),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text('+${p.newBooksCount} New Books'),
                        ),
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text('${p.modifiedBooksCount} Updated'),
                        ),
                        if (p.localNewerConflictsCount > 0)
                          Chip(
                            visualDensity: VisualDensity.compact,
                            backgroundColor: Colors.amber.withOpacity(0.18),
                            label: Text(
                              '${p.localNewerConflictsCount} Local Newer',
                            ),
                          ),
                        if (p.readCyclesToAdd > 0)
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text('+${p.readCyclesToAdd} Read Cycles'),
                          ),
                        if (p.challengesToAddOrUpdate > 0)
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              '+${p.challengesToAddOrUpdate} Challenges',
                            ),
                          ),
                        if (p.notesToAdd > 0)
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text('+${p.notesToAdd} Notes'),
                          ),
                        if (p.sessionsToAdd > 0)
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text('+${p.sessionsToAdd} Sessions'),
                          ),
                      ],
                    ),
                    if (_mode == RestoreMode.overwrite) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.3),
                          ),
                        ),
                        child: const Text(
                          'Overwrite replaces all local books, shelves, sessions, notes, read cycles, and challenges with the contents of this snapshot.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ] else if (p.bookChanges.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          FilterChip(
                            label: Text(
                              'Conflicts Only (${p.modifiedBooksCount})',
                            ),
                            selected: _conflictsOnly,
                            onSelected: (v) =>
                                setState(() => _conflictsOnly = v),
                          ),
                          ActionChip(
                            label: const Text('LWW Defaults'),
                            onPressed: () => _applyBulkDecision(null),
                          ),
                          ActionChip(
                            label: const Text('Use All Backup'),
                            onPressed: () => _applyBulkDecision(
                              ConflictResolution.useBackup,
                            ),
                          ),
                          ActionChip(
                            label: const Text('Keep All Local'),
                            onPressed: () => _applyBulkDecision(
                              ConflictResolution.keepLocal,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (visibleChanges.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: Text(
                              p.hasAnyChanges
                                  ? 'No book conflicts match the current filter.'
                                  : 'Local library is already up to date with this snapshot.',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ),
                        )
                      else
                        for (final item in visibleChanges)
                          _ConflictItemCard(
                            item: item,
                            selected: _decisions[item.decisionKey] ??
                                item.defaultResolution,
                            onChanged: (val) {
                              setState(() {
                                _decisions[item.decisionKey] = val;
                              });
                            },
                          ),
                    ] else ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: Text(
                            p.hasAnyChanges
                                ? 'Metadata additions ready to merge.'
                                : 'Local library is already up to date with this snapshot.',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: Text(
                      _mode == RestoreMode.overwrite
                          ? 'Overwrite & Restore'
                          : 'Apply Restore',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _mode == RestoreMode.overwrite
                          ? Colors.red.shade700
                          : AppColors.primaryBurgundy,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => Navigator.of(context).pop(
                      RsbkReviewDecision(
                        mode: _mode,
                        bookDecisions: _decisions,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConflictItemCard extends StatelessWidget {
  final BookConflictItem item;
  final ConflictResolution selected;
  final ValueChanged<ConflictResolution> onChanged;

  const _ConflictItemCard({
    required this.item,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: item.isNew
                        ? Colors.green.withOpacity(0.14)
                        : (item.isLocalNewer
                            ? Colors.amber.withOpacity(0.2)
                            : Colors.blue.withOpacity(0.14)),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.isNew
                        ? 'NEW IN BACKUP'
                        : (item.isLocalNewer ? 'LOCAL NEWER' : 'BACKUP NEWER'),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final diff in item.fieldDiffs)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  '${diff.fieldLabel}: "${diff.localValue}" -> "${diff.incomingValue}"',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Use Backup'),
                  selected: selected == ConflictResolution.useBackup,
                  onSelected: (_) => onChanged(ConflictResolution.useBackup),
                ),
                ChoiceChip(
                  label: const Text('Keep Local'),
                  selected: selected == ConflictResolution.keepLocal,
                  onSelected: (_) => onChanged(ConflictResolution.keepLocal),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
