import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/local/database.dart';
import '../../../../data/local/mappers/entity_mappers.dart';
import '../../../../domain/models/reading_challenge_progress.dart';

/// Displays and manages user-created custom reading challenges on StatsScreen.
class CustomChallengesSection extends ConsumerWidget {
  final List<Book> books;
  final List<ReadingSession> sessions;
  final List<ReadCycle> readCycles;

  const CustomChallengesSection({
    super.key,
    required this.books,
    required this.sessions,
    required this.readCycles,
  });

  static const _uuid = Uuid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionDao = ref.watch(sessionDaoProvider);
    final shelfDao = ref.watch(shelfDaoProvider);
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    return StreamBuilder<List<ReadingChallenge>>(
      stream: sessionDao.watchAllReadingChallenges(),
      builder: (context, challengeSnap) {
        final challenges = challengeSnap.data ?? const <ReadingChallenge>[];
        return StreamBuilder<List<ShelfItem>>(
          stream: shelfDao.watchAllShelfItems(),
          builder: (context, shelfItemsSnap) {
            final shelfItems = shelfItemsSnap.data ?? const <ShelfItem>[];
            final booksByShelf = <String, Set<String>>{};
            for (final item in shelfItems) {
              if (item.bookId != null) {
                booksByShelf
                    .putIfAbsent(item.shelfId, () => {})
                    .add(item.bookId!);
              }
            }

            final bookRecords = books
                .map(
                  (b) => ChallengeBookRecord(
                    id: b.id,
                    format: b.format,
                    status: b.status,
                    finishedAt: b.finishedAt,
                    updatedAt: b.updatedAt,
                  ),
                )
                .toList();
            final sessionRecords = sessions
                .map(
                  (s) => ChallengeSessionRecord(
                    bookId: s.bookId,
                    startTime: s.startTime,
                    durationSeconds: s.durationSeconds,
                    startPage: s.startPage,
                    endPage: s.endPage,
                  ),
                )
                .toList();
            final cycleEntities = readCycles.map((c) => c.toEntity()).toList();

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black.withOpacity(0.06)),
              ),
              child: Column(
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
                          'Custom Reading Challenges',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          icon: const Icon(Icons.add_task, size: 18),
                          label: const Text('New Challenge'),
                          onPressed: () => _showChallengeDialog(
                            context,
                            sessionDao: sessionDao,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (challenges.isEmpty)
                    _buildEmptyState(context, sessionDao)
                  else
                    for (final c in challenges)
                      _ChallengeProgressCard(
                        evaluation: ReadingChallengeProgressHelper.evaluate(
                          challenge: c.toEntity(),
                          books: bookRecords,
                          sessions: sessionRecords,
                          cycles: cycleEntities,
                          shelfBookIds: c.filterShelfId != null
                              ? booksByShelf[c.filterShelfId!] ?? const {}
                              : null,
                        ),
                        nowMs: nowMs,
                        onEdit: () => _showChallengeDialog(
                          context,
                          sessionDao: sessionDao,
                          existing: c,
                        ),
                        onDelete: () =>
                            sessionDao.softDeleteReadingChallenge(c.id),
                      ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, SessionDao sessionDao) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create personalized goals by books, pages, or listening minutes.',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.auto_stories_outlined, size: 16),
              label: const Text('Beat the Backlist (10 Books)'),
              onPressed: () => _createPreset(
                sessionDao,
                title: 'Beat the Backlist',
                metricType: 'books',
                targetValue: 10,
                durationDays: 90,
              ),
            ),
            ActionChip(
              avatar: const Icon(Icons.menu_book_outlined, size: 16),
              label: const Text('30-Day 1,000 Pages'),
              onPressed: () => _createPreset(
                sessionDao,
                title: '30-Day Page Sprint',
                metricType: 'pages',
                targetValue: 1000,
                durationDays: 30,
              ),
            ),
            ActionChip(
              avatar: const Icon(Icons.headphones_outlined, size: 16),
              label: const Text('600 Audio Minutes'),
              onPressed: () => _createPreset(
                sessionDao,
                title: 'Audiobook Marathon',
                metricType: 'minutes',
                targetValue: 600,
                durationDays: 30,
                filterFormat: 'audiobook',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _createPreset(
    SessionDao sessionDao, {
    required String title,
    required String metricType,
    required int targetValue,
    required int durationDays,
    String? filterFormat,
  }) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start
        .add(Duration(days: durationDays))
        .subtract(const Duration(milliseconds: 1));
    final nowMs = now.millisecondsSinceEpoch;

    await sessionDao.upsertReadingChallenge(
      ReadingChallengesCompanion.insert(
        id: _uuid.v4(),
        title: title,
        metricType: drift.Value(metricType),
        targetValue: targetValue,
        startDateMs: start.millisecondsSinceEpoch,
        endDateMs: end.millisecondsSinceEpoch,
        filterFormat: drift.Value(filterFormat),
        createdAt: nowMs,
        updatedAt: nowMs,
      ),
    );
  }

  Future<void> _showChallengeDialog(
    BuildContext context, {
    required SessionDao sessionDao,
    ReadingChallenge? existing,
  }) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final targetCtrl = TextEditingController(
      text: '${existing?.targetValue ?? 12}',
    );
    String metricType = existing?.metricType ?? 'books';
    String? filterFormat = existing?.filterFormat;

    final now = DateTime.now();
    DateTime startDate = existing != null
        ? DateTime.fromMillisecondsSinceEpoch(existing.startDateMs)
        : DateTime(now.year, now.month, now.day);
    DateTime endDate = existing != null
        ? DateTime.fromMillisecondsSinceEpoch(existing.endDateMs)
        : DateTime(now.year, 12, 31, 23, 59, 59);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final fmt = DateFormat.yMMMd();
          return AlertDialog(
            title: Text(
              existing == null
                  ? 'New Reading Challenge'
                  : 'Edit Reading Challenge',
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Challenge Title',
                      hintText: 'e.g. Summer Sci-Fi Sprint',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Notes (Optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: metricType,
                    decoration: const InputDecoration(
                      labelText: 'Metric',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'books', child: Text('Books Completed')),
                      DropdownMenuItem(
                          value: 'pages', child: Text('Pages Read')),
                      DropdownMenuItem(
                        value: 'minutes',
                        child: Text('Minutes Read / Listened'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setDialogState(() => metricType = val);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: targetCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Target Value',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String?>(
                    value: filterFormat,
                    decoration: const InputDecoration(
                      labelText: 'Format Filter',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text('All Formats'),
                      ),
                      DropdownMenuItem<String?>(
                        value: 'physical',
                        child: Text('Physical Books Only'),
                      ),
                      DropdownMenuItem<String?>(
                        value: 'ebook',
                        child: Text('eBooks Only'),
                      ),
                      DropdownMenuItem<String?>(
                        value: 'audiobook',
                        child: Text('Audiobooks Only'),
                      ),
                    ],
                    onChanged: (val) =>
                        setDialogState(() => filterFormat = val),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: startDate,
                              firstDate: DateTime(2010),
                              lastDate: DateTime(2040),
                            );
                            if (picked != null) {
                              setDialogState(() => startDate = picked);
                            }
                          },
                          child: Text('From: ${fmt.format(startDate)}'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: endDate.isBefore(startDate)
                                  ? startDate
                                  : endDate,
                              firstDate: startDate,
                              lastDate: DateTime(2040),
                            );
                            if (picked != null) {
                              setDialogState(
                                () => endDate = DateTime(
                                  picked.year,
                                  picked.month,
                                  picked.day,
                                  23,
                                  59,
                                  59,
                                ),
                              );
                            }
                          },
                          child: Text('To: ${fmt.format(endDate)}'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final parsed = int.tryParse(targetCtrl.text.trim()) ?? 0;
                  if (titleCtrl.text.trim().isEmpty || parsed <= 0) return;
                  Navigator.pop(ctx, true);
                },
                child: Text(existing == null ? 'Create' : 'Save'),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed == true) {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final normalizedEnd = endDate.isBefore(startDate)
          ? startDate.add(const Duration(days: 30))
          : endDate;
      await sessionDao.upsertReadingChallenge(
        ReadingChallengesCompanion.insert(
          id: existing?.id ?? _uuid.v4(),
          title: titleCtrl.text.trim(),
          description: drift.Value(
            descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
          ),
          metricType: drift.Value(metricType),
          targetValue: int.parse(targetCtrl.text.trim()),
          startDateMs: startDate.millisecondsSinceEpoch,
          endDateMs: normalizedEnd.millisecondsSinceEpoch,
          filterFormat: drift.Value(filterFormat),
          createdAt: existing?.createdAt ?? nowMs,
          updatedAt: nowMs,
        ),
      );
    }

    titleCtrl.dispose();
    descCtrl.dispose();
    targetCtrl.dispose();
  }
}

class _ChallengeProgressCard extends StatelessWidget {
  final ChallengeEvaluation evaluation;
  final int nowMs;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ChallengeProgressCard({
    required this.evaluation,
    required this.nowMs,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = evaluation.challenge;
    final fmt = DateFormat.yMMMd();
    final start = DateTime.fromMillisecondsSinceEpoch(c.startDateMs);
    final end = DateTime.fromMillisecondsSinceEpoch(c.endDateMs);
    final daysLeft = evaluation.daysRemaining(nowMs);
    final unit = c.metricType == 'pages'
        ? 'pages'
        : c.metricType == 'minutes'
            ? 'min'
            : 'books';

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primaryBurgundy.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  c.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18),
                tooltip: 'Edit Challenge',
                visualDensity: VisualDensity.compact,
                onPressed: onEdit,
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: Colors.redAccent,
                ),
                tooltip: 'Delete Challenge',
                visualDensity: VisualDensity.compact,
                onPressed: onDelete,
              ),
            ],
          ),
          if (c.description != null && c.description!.isNotEmpty) ...[
            Text(
              c.description!,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 6),
          ],
          LinearProgressIndicator(
            value: evaluation.ratio,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            color: evaluation.isCompleted
                ? Colors.green.shade600
                : AppColors.primaryBurgundy,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              Text(
                '${evaluation.currentValue} / ${evaluation.targetValue} $unit',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              Text(
                evaluation.isCompleted
                    ? 'Completed!'
                    : (daysLeft == 0 ? 'Ended' : '$daysLeft days left'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: evaluation.isCompleted
                      ? Colors.green.shade700
                      : Colors.grey.shade700,
                ),
              ),
              Text(
                '${fmt.format(start)} – ${fmt.format(end)}',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
              if (c.filterFormat != null)
                Text(
                  c.filterFormat!.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryBurgundy,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
