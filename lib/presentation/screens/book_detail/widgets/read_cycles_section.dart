import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/reading_statuses.dart';
import '../../../../data/local/database.dart';

/// Displays dated read-through / reread cycles for a book and lets users
/// start a reread or log historical completions without overwriting original finish dates.
class ReadCyclesSection extends ConsumerWidget {
  final Book book;
  final Stream<List<ReadCycle>> cyclesStream;

  const ReadCyclesSection({
    super.key,
    required this.book,
    required this.cyclesStream,
  });

  static const _uuid = Uuid();

  Future<void> _startReread(
    BuildContext context,
    WidgetRef ref,
    List<ReadCycle> existingCycles,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Start a Reread?'),
        content: Text(
          'Your previous finish date will be preserved in Read History while "${book.title}" moves back to Reading at page 1.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Start Reread'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final db = ref.read(appDatabaseProvider);
    final now = DateTime.now().millisecondsSinceEpoch;
    final originalFinish = book.finishedAt ?? book.updatedAt;

    await db.transaction(() async {
      // Preserve initial finish if no cycle has recorded it yet
      final alreadyRecorded = existingCycles.any(
        (c) => c.finishedAt == originalFinish,
      );
      if (!alreadyRecorded) {
        final nextCycleNum = existingCycles.isEmpty
            ? 1
            : existingCycles
                    .map((c) => c.cycleNumber)
                    .reduce((a, b) => a > b ? a : b) +
                1;
        await db.sessionDao.insertReadCycle(
          ReadCyclesCompanion.insert(
            id: _uuid.v4(),
            bookId: book.id,
            cycleNumber: drift.Value(nextCycleNum),
            startedAt: drift.Value(book.createdAt),
            finishedAt: drift.Value(originalFinish),
            rating: drift.Value(book.rating),
            createdAt: now,
          ),
        );
      }

      await db.bookDao.updateBook(
        book.copyWith(
          status: ReadingStatus.reading.id,
          lastReadPage: 1,
          lastReadParagraphIndex: const drift.Value(null),
          listenedDurationMinutes: book.format == 'audiobook'
              ? const drift.Value(0)
              : drift.Value(book.listenedDurationMinutes),
          updatedAt: now,
        ),
      );
    });

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Started reread for "${book.title}"! Original finish preserved.'),
        ),
      );
    }
  }

  Future<void> _showLogCycleDialog(
    BuildContext context,
    WidgetRef ref,
    List<ReadCycle> existingCycles,
  ) async {
    DateTime finishedDate = DateTime.now();
    final noteCtrl = TextEditingController();
    double? rating = book.rating;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: const Text('Log Completed Read Cycle'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_available),
                    title: const Text('Finished Date'),
                    subtitle: Text(DateFormat.yMMMd().format(finishedDate)),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: finishedDate,
                        firstDate: DateTime(1950),
                        lastDate: DateTime.now().add(const Duration(days: 1)),
                      );
                      if (picked != null) {
                        setDialogState(() => finishedDate = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Cycle Rating:'),
                      Text(
                        rating != null
                            ? '${rating!.toStringAsFixed(2)} ★'
                            : 'Unrated',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Slider(
                    value: rating ?? 0.0,
                    min: 0.0,
                    max: 5.0,
                    divisions: 20,
                    onChanged: (v) => setDialogState(
                      () => rating = v == 0.0 ? null : v,
                    ),
                  ),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Reflection / Reread Note (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Save Cycle'),
              ),
            ],
          );
        },
      ),
    );

    if (saved != true || !context.mounted) {
      noteCtrl.dispose();
      return;
    }

    final db = ref.read(appDatabaseProvider);
    final now = DateTime.now().millisecondsSinceEpoch;
    final nextCycleNum = existingCycles.isEmpty
        ? 1
        : existingCycles
                .map((c) => c.cycleNumber)
                .reduce((a, b) => a > b ? a : b) +
            1;

    await db.sessionDao.insertReadCycle(
      ReadCyclesCompanion.insert(
        id: _uuid.v4(),
        bookId: book.id,
        cycleNumber: drift.Value(nextCycleNum),
        finishedAt: drift.Value(finishedDate.millisecondsSinceEpoch),
        rating: drift.Value(rating),
        notes: drift.Value(
          noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
        ),
        createdAt: now,
      ),
    );

    // Ensure book status reflects finished if not already finished, preserving earliest finishedAt
    if (book.status != ReadingStatus.finished.id) {
      await db.bookDao.updateBook(
        book.copyWith(
          status: ReadingStatus.finished.id,
          finishedAt: drift.Value(
            book.finishedAt ?? finishedDate.millisecondsSinceEpoch,
          ),
          updatedAt: now,
        ),
      );
    }
    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<List<ReadCycle>>(
      stream: cyclesStream,
      builder: (context, snapshot) {
        final cycles = snapshot.data ?? const <ReadCycle>[];
        final isFinished = book.status == ReadingStatus.finished.id;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  const Text(
                    'Read History & Rereads',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isFinished)
                        TextButton.icon(
                          icon: const Icon(Icons.replay, size: 16),
                          label: const Text('Start Reread',
                              style: TextStyle(fontSize: 12)),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: () => _startReread(context, ref, cycles),
                        ),
                      TextButton.icon(
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Log Read',
                            style: TextStyle(fontSize: 12)),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () =>
                            _showLogCycleDialog(context, ref, cycles),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (cycles.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black.withOpacity(0.06)),
                ),
                child: Text(
                  isFinished && book.finishedAt != null
                      ? 'Initial finish: ${DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(book.finishedAt!))}. Tap "Start Reread" anytime without losing this date.'
                      : 'No reread cycles logged yet. Log past read-throughs or start a reread anytime.',
                  style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cycles.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final cycle = cycles[idx];
                  final statusLabel = cycle.finishedAt != null
                      ? 'Finished ${DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(cycle.finishedAt!))}'
                      : 'In progress';
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black.withOpacity(0.06)),
                    ),
                    child: ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 15,
                        backgroundColor: const Color(0xFFF2ECE4),
                        child: Text(
                          '#${cycle.cycleNumber}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4A3E38),
                          ),
                        ),
                      ),
                      title: Text(
                        'Read #${cycle.cycleNumber} • $statusLabel',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      subtitle: cycle.notes != null && cycle.notes!.isNotEmpty
                          ? Text(
                              cycle.notes!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            )
                          : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (cycle.rating != null)
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    cycle.rating!.toStringAsFixed(1),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Color(0xFFB45309),
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 15,
                                    color: Color(0xFFB45309),
                                  ),
                                ],
                              ),
                            ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                size: 18, color: Colors.redAccent),
                            tooltip: 'Delete read cycle',
                            onPressed: () => ref
                                .read(sessionDaoProvider)
                                .deleteReadCycle(cycle.id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
