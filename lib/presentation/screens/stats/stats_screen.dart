import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/utils/streak_calculator.dart';
import '../../../data/local/database.dart';
import '../../../data/local/mappers/entity_mappers.dart';
import '../../../data/services/revenuecat_service.dart';
import '../../../domain/models/read_cycle_stats.dart';
import '../bookshelf/dialogs/tbr_roulette_sheet.dart';
import '../settings_backup/dialogs/pro_paywall_sheet.dart';
import '../timer/dialogs/log_manual_session_dialog.dart';
import 'widgets/custom_challenges_section.dart';
import 'widgets/format_distribution_pie_chart.dart';
import 'widgets/monthly_pages_bar_chart.dart';
import 'widgets/monthly_wrap_up_card.dart';
import 'widgets/reading_metrics_row.dart';
import 'widgets/streak_cards_row.dart';
import 'widgets/wrap_up_exporter.dart';
import 'widgets/yearly_goal_card.dart';

/// Analytics & Reading Statistics Screen displaying daily reading streak cards,
/// pages-read per month bar chart, physical format distribution pie chart, and yearly goal progress.
class StatsScreen extends ConsumerStatefulWidget {
  final int yearlyGoal;

  const StatsScreen({
    super.key,
    this.yearlyGoal = 25,
  });

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  static const String _spKeyYearlyGoal = 'shelfcraft_yearly_goal';
  final GlobalKey _wrapUpExportKey = GlobalKey();
  late int _yearlyGoal;
  WrapUpThemeStyle _wrapUpTheme = WrapUpThemeStyle.classicCream;
  WrapUpAspectRatio _wrapUpRatio = WrapUpAspectRatio.portrait4x5;
  bool _isYearlyWrapUp = false;

  @override
  void initState() {
    super.initState();
    _yearlyGoal = widget.yearlyGoal;
    _loadYearlyGoal();
  }

  Future<void> _loadYearlyGoal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getInt(_spKeyYearlyGoal);
      if (saved != null && saved > 0 && mounted) {
        setState(() => _yearlyGoal = saved);
      }
    } catch (_) {}
  }

  Future<void> _editYearlyGoal() async {
    final ctrl = TextEditingController(text: '$_yearlyGoal');
    final newGoal = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Yearly Reading Challenge'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Target Books for This Year',
            hintText: 'e.g. 25, 52, 100',
            prefixIcon: Icon(Icons.flag_outlined),
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final parsed = int.tryParse(ctrl.text.trim());
              if (parsed != null && parsed > 0) {
                Navigator.of(ctx).pop(parsed);
              }
            },
            child: const Text('Save Goal'),
          ),
        ],
      ),
    );

    if (newGoal != null && mounted) {
      setState(() => _yearlyGoal = newGoal);
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(_spKeyYearlyGoal, newGoal);
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionDao = ref.watch(sessionDaoProvider);
    final bookDao = ref.watch(bookDaoProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reading Insights & Stats'),
        actions: [
          IconButton(
            icon: const Icon(Icons.casino_outlined),
            tooltip: 'Pick Next Read (TBR Roulette)',
            onPressed: () => TbrRouletteSheet.show(context),
          ),
          IconButton(
            icon: const Icon(Icons.edit_calendar_outlined),
            tooltip: 'Log Past Session (Fix Streak)',
            onPressed: () => LogManualSessionDialog.show(context),
          ),
        ],
      ),
      body: StreamBuilder<List<ReadingSession>>(
        stream: sessionDao.watchAllSessions(),
        builder: (context, sessionSnap) {
          final sessions = sessionSnap.data ?? [];
          return StreamBuilder<List<Book>>(
            stream: bookDao.watchAllBooks(),
            builder: (context, bookSnap) {
              if (sessionSnap.connectionState == ConnectionState.waiting &&
                  bookSnap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final books = bookSnap.data ?? [];
              final streak = StreakCalculator.calculate(
                sessionEpochMs: sessions.map((s) => s.startTime),
              );

              return StreamBuilder<List<ReadCycle>>(
                stream: sessionDao.watchAllReadCycles(),
                builder: (context, cycleSnap) {
                  final readCycles = cycleSnap.data ?? const <ReadCycle>[];
                  return ListView(
                    padding: const EdgeInsets.all(16.0),
                    children: [
                      // 1. Streak Cards Row
                      StreakCardsRow(streak: streak),
                      const SizedBox(height: 20),

                      // 2. Yearly Reading Goal Card with Edit capability
                      YearlyGoalCard(
                        books: books,
                        readCycles: readCycles,
                        yearlyGoal: _yearlyGoal,
                        onEditGoal: _editYearlyGoal,
                      ),
                      const SizedBox(height: 20),

                      // 2b. Custom Reading Challenges
                      CustomChallengesSection(
                        books: books,
                        sessions: sessions,
                        readCycles: readCycles,
                      ),
                      const SizedBox(height: 24),

                      // 3. Overall Metric Summary
                      ReadingMetricsRow(sessions: sessions, books: books),
                      const SizedBox(height: 28),

                      // 4. Monthly Pages Read Bar Chart
                      MonthlyPagesBarChart(sessions: sessions),
                      const SizedBox(height: 28),

                      // 5. Book Format Distribution Pie Chart
                      FormatDistributionPieChart(books: books),
                      const SizedBox(height: 28),

                      // 6. Monthly / Yearly Reading Wrap-Up Card & 3.0x Exporter
                      _buildWrapUpSection(
                        books: books,
                        readCycles: readCycles,
                        sessions: sessions,
                        currentStreak: streak.currentStreak,
                      ),
                      const SizedBox(height: 32),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildWrapUpSection({
    required List<Book> books,
    required List<ReadCycle> readCycles,
    required List<ReadingSession> sessions,
    required int currentStreak,
  }) {
    final isPro = ref.watch(isProUserProvider);
    final now = DateTime.now();
    final periodStart = _isYearlyWrapUp
        ? DateTime(now.year, 1, 1)
        : DateTime(now.year, now.month, 1);
    final periodLabel = _isYearlyWrapUp
        ? '${now.year} Year in Books'
        : DateFormat.yMMMM().format(now);

    final periodSummary = ReadCycleStatsHelper.summarizePeriod(
      books: books.map(
        (b) => BookCompletionRecord(
          id: b.id,
          status: b.status,
          finishedAt: b.finishedAt,
          updatedAt: b.updatedAt,
        ),
      ),
      cycles: readCycles.map((c) => c.toEntity()),
      startMs: periodStart.millisecondsSinceEpoch,
    );
    final finishedInPeriod = books
        .where((b) => periodSummary.finishedBookIds.contains(b.id))
        .toList();

    final periodSessions = sessions.where((s) {
      final dt = DateTime.fromMillisecondsSinceEpoch(s.startTime);
      return !dt.isBefore(periodStart);
    }).toList();

    final totalPages = periodSessions.fold<int>(
      0,
      (sum, s) =>
          sum + ((s.endPage - s.startPage) > 0 ? s.endPage - s.startPage : 0),
    );
    final totalMinutes =
        periodSessions.fold<int>(0, (sum, s) => sum + s.durationSeconds) ~/ 60;

    final effectiveTheme =
        ProFeatureGate.requiresProForWrapUpTheme(_wrapUpTheme.id, isPro)
            ? WrapUpThemeStyle.classicCream
            : _wrapUpTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Shareable Wrap-Up',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            TextButton.icon(
              icon: const Icon(Icons.ios_share, size: 18),
              label: const Text('Export 3× PNG'),
              onPressed: () => WrapUpExporter.exportAndShare(
                repaintBoundaryKey: _wrapUpExportKey,
                periodLabel: periodLabel,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            ChoiceChip(
              label: const Text('This Month'),
              selected: !_isYearlyWrapUp,
              onSelected: (_) => setState(() => _isYearlyWrapUp = false),
            ),
            ChoiceChip(
              label: Text('${now.year}'),
              selected: _isYearlyWrapUp,
              onSelected: (_) => setState(() => _isYearlyWrapUp = true),
            ),
            for (final ratio in WrapUpAspectRatio.values)
              ChoiceChip(
                label: Text(ratio.label),
                selected: _wrapUpRatio == ratio,
                onSelected: (_) => setState(() => _wrapUpRatio = ratio),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: WrapUpThemeStyle.values.map((style) {
            final locked =
                ProFeatureGate.requiresProForWrapUpTheme(style.id, isPro);
            return ChoiceChip(
              avatar: locked
                  ? const Icon(Icons.lock, size: 14, color: Colors.amber)
                  : null,
              label: Text(style.label),
              selected: effectiveTheme == style,
              onSelected: (_) {
                if (locked) {
                  ProPaywallSheet.show(
                      context, 'Wrap-Up Theme "${style.label}"');
                } else {
                  setState(() => _wrapUpTheme = style);
                }
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        RepaintBoundary(
          key: _wrapUpExportKey,
          child: MonthlyWrapUpCard(
            periodLabel: periodLabel,
            finishedBooks: finishedInPeriod,
            totalPagesRead: totalPages,
            totalMinutesRead: totalMinutes,
            currentStreak: currentStreak,
            themeStyle: effectiveTheme,
            aspectRatio: _wrapUpRatio,
          ),
        ),
      ],
    );
  }
}
