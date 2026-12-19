import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/reading_statuses.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/local/database.dart';
import '../../../data/services/lending_reminder_service.dart';
import '../../../domain/models/lending_status_helper.dart';
import '../../providers/library_filter_provider.dart';
import '../../widgets/cover_image_card.dart';
import '../book_detail/book_detail_screen.dart';

/// Shared helper to mark a lent-out book as returned, clearing reminder state.
Future<void> showMarkReturnedPrompt({
  required BuildContext context,
  required BookDao bookDao,
  required LendingReminderService reminderService,
  required Book book,
}) async {
  final targetStatus = await showDialog<String>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text('Return "${book.title}"'),
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 4),
          child: Text(
            'Choose which shelf status to restore this book to:',
            style: TextStyle(fontSize: 13),
          ),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.of(ctx).pop(ReadingStatus.tbr.id),
          child: const Row(
            children: [
              Icon(Icons.bookmark_outline, color: Colors.blueGrey),
              SizedBox(width: 10),
              Text('Want to Read (TBR)'),
            ],
          ),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.of(ctx).pop(ReadingStatus.finished.id),
          child: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.green),
              SizedBox(width: 10),
              Text('Finished'),
            ],
          ),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.of(ctx).pop(ReadingStatus.reading.id),
          child: const Row(
            children: [
              Icon(Icons.auto_stories, color: Colors.amber),
              SizedBox(width: 10),
              Text('Currently Reading'),
            ],
          ),
        ),
      ],
    ),
  );

  if (targetStatus == null) return;

  await bookDao.markBookReturned(book.id, returnedStatus: targetStatus);
  try {
    await reminderService.cancelReminder(book.id);
  } catch (_) {}

  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${book.title}" marked returned (${ReadingStatus.getLabel(targetStatus)}).',
        ),
      ),
    );
  }
}

/// Dashboard summarizing lent-out books with days-out counts, overdue alerts,
/// overdue filtering, and quick Mark Returned actions.
class LendingDashboardScreen extends ConsumerStatefulWidget {
  const LendingDashboardScreen({super.key});

  @override
  ConsumerState<LendingDashboardScreen> createState() =>
      _LendingDashboardScreenState();
}

class _LendingDashboardScreenState
    extends ConsumerState<LendingDashboardScreen> {
  bool _overdueOnly = false;

  @override
  Widget build(BuildContext context) {
    final bookDao = ref.watch(bookDaoProvider);
    final reminderService = ref.watch(lendingReminderServiceProvider);
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lending Dashboard'),
      ),
      body: StreamBuilder<List<Book>>(
        stream: bookDao.watchBooksByStatus(ReadingStatus.lent.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final books = snapshot.data ?? const <Book>[];
          final bookById = {for (final b in books) b.id: b};
          final summary = LendingStatusHelper.summarize(
            books.map(
              (b) => LendingBookRecord(
                id: b.id,
                title: b.title,
                status: b.status,
                borrowerName: b.subtitle,
                lentAt: b.lentAt,
                remindAfterDays: b.remindAfterDays,
              ),
            ),
            nowMs: nowMs,
          );

          final displayed = _overdueOnly
              ? summary.items.where((i) => i.isOverdue).toList()
              : summary.items;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSummaryHeader(context, summary),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text('All Lent (${summary.totalLent})'),
                    selected: !_overdueOnly,
                    onSelected: (_) => setState(() => _overdueOnly = false),
                  ),
                  ChoiceChip(
                    label: Text('Overdue (${summary.overdueCount})'),
                    selected: _overdueOnly,
                    selectedColor: Colors.red.withOpacity(0.18),
                    onSelected: (_) => setState(() => _overdueOnly = true),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (displayed.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.black.withOpacity(0.06)),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.handshake_outlined,
                        size: 40,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _overdueOnly
                            ? 'No overdue books right now!'
                            : 'No books are currently lent out.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (final item in displayed)
                  if (bookById[item.book.id] != null)
                    _buildLentBookCard(
                      context,
                      book: bookById[item.book.id]!,
                      status: item,
                      bookDao: bookDao,
                      reminderService: reminderService,
                    ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryHeader(
    BuildContext context,
    LendingDashboardSummary summary,
  ) {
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
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            children: [
              _MetricBadge(
                label: 'Total Lent Out',
                value: '${summary.totalLent}',
                color: Colors.purple.shade700,
              ),
              _MetricBadge(
                label: 'Overdue Returns',
                value: '${summary.overdueCount}',
                color: summary.overdueCount > 0
                    ? Colors.red.shade700
                    : Colors.green.shade700,
              ),
            ],
          ),
          if (summary.overdueCount > 0) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              icon: const Icon(Icons.filter_alt_outlined, size: 18),
              label: const Text('Apply Overdue Filter in Library'),
              onPressed: () {
                ref
                    .read(libraryFilterProvider.notifier)
                    .setOverdueLentOnly(true);
                Navigator.of(context).pop(true);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLentBookCard(
    BuildContext context, {
    required Book book,
    required LendingBookStatus status,
    required BookDao bookDao,
    required LendingReminderService reminderService,
  }) {
    final authors = Formatters.parseAuthors(book.authors);
    final fmt = DateFormat.yMMMd();
    final borrower = (book.subtitle != null && book.subtitle!.trim().isNotEmpty)
        ? book.subtitle!.trim()
        : 'Borrower not specified';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: status.isOverdue
              ? Colors.red.withOpacity(0.35)
              : Colors.black.withOpacity(0.06),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CoverImageCard(
                  coverPath: book.coverPath,
                  title: book.title,
                  author: authors.isEmpty ? 'Unknown' : authors.join(', '),
                  spineColorHex: book.spineColorHex,
                  spineTextHex: book.spineTextHex,
                  width: 56,
                  height: 84,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Lent to: $borrower',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text('${status.daysOut} days out'),
                          ),
                          if (status.isOverdue)
                            Chip(
                              visualDensity: VisualDensity.compact,
                              backgroundColor: Colors.red.withOpacity(0.14),
                              label: Text(
                                'Overdue ${status.daysOverdue}d',
                                style: TextStyle(
                                  color: Colors.red.shade900,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          else if (status.daysUntilDue != null)
                            Chip(
                              visualDensity: VisualDensity.compact,
                              backgroundColor: Colors.teal.withOpacity(0.12),
                              label: Text(
                                'Due in ${status.daysUntilDue}d',
                                style: TextStyle(color: Colors.teal.shade800),
                              ),
                            ),
                        ],
                      ),
                      if (book.lentAt != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Lent on ${fmt.format(DateTime.fromMillisecondsSinceEpoch(book.lentAt!))}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.assignment_return_outlined, size: 18),
                  label: const Text('Mark Returned'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBurgundy,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => showMarkReturnedPrompt(
                    context: context,
                    bookDao: bookDao,
                    reminderService: reminderService,
                    book: book,
                  ),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Open Book'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BookDetailScreen(bookId: book.id),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
        ),
      ],
    );
  }
}
