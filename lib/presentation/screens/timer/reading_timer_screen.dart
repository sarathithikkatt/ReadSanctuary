import 'dart:async';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/book_formats.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/local/database.dart';
import '../../../data/services/ambient_soundscape_service.dart';
import '../../../data/services/revenuecat_service.dart';
import '../../../domain/models/audiobook_progress.dart';
import '../settings_backup/dialogs/pro_paywall_sheet.dart';

/// Reading focus timer screen with background-kill resilient SharedPreferences state persistence,
/// pages-per-minute speed calculation, and reading session database logging.
class ReadingTimerScreen extends ConsumerStatefulWidget {
  final Book book;
  final int initialStartPage;

  const ReadingTimerScreen({
    super.key,
    required this.book,
    this.initialStartPage = 1,
  });

  @override
  ConsumerState<ReadingTimerScreen> createState() => _ReadingTimerScreenState();
}

class _ReadingTimerScreenState extends ConsumerState<ReadingTimerScreen> {
  static const _spPrefix = 'shelfcraft_reading_timer_';
  static const _uuid = Uuid();

  Timer? _periodicTimer;
  bool _isRunning = false;
  bool _showSoundscapeMixer = false;
  int _elapsedSeconds = 0;
  late int _startPage;
  int? _sessionStartTimeMs;

  @override
  void initState() {
    super.initState();
    _startPage = widget.initialStartPage;
    _restoreTimerState();
  }

  @override
  void dispose() {
    _periodicTimer?.cancel();
    super.dispose();
  }

  Future<void> _restoreTimerState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedBookId = prefs.getString('${_spPrefix}book_id');

    if (savedBookId == widget.book.id) {
      final isRunning = prefs.getBool('${_spPrefix}is_running') ?? false;
      final lastTickMs = prefs.getInt('${_spPrefix}last_tick_ms') ??
          prefs.getInt('${_spPrefix}start_ms');
      final accumulated = prefs.getInt('${_spPrefix}accumulated_seconds') ?? 0;
      final savedStartPage = prefs.getInt('${_spPrefix}start_page');

      if (savedStartPage != null) {
        _startPage = savedStartPage;
      }

      if (isRunning && lastTickMs != null) {
        final now = DateTime.now().millisecondsSinceEpoch;
        final elapsedSinceLastTick =
            ((now - lastTickMs) / 1000).round().clamp(0, 86400 * 7);
        setState(() {
          _isRunning = true;
          _elapsedSeconds = accumulated + elapsedSinceLastTick;
          _sessionStartTimeMs =
              prefs.getInt('${_spPrefix}start_ms') ?? lastTickMs;
        });
        _startPeriodicTicker();
      } else {
        setState(() {
          _elapsedSeconds = accumulated;
          _sessionStartTimeMs = prefs.getInt('${_spPrefix}start_ms');
        });
      }
    }
  }

  Future<void> _persistState() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    await prefs.setString('${_spPrefix}book_id', widget.book.id);
    await prefs.setBool('${_spPrefix}is_running', _isRunning);
    await prefs.setInt('${_spPrefix}accumulated_seconds', _elapsedSeconds);
    await prefs.setInt('${_spPrefix}start_page', _startPage);
    await prefs.setInt('${_spPrefix}last_tick_ms', now);
    if (_sessionStartTimeMs != null) {
      await prefs.setInt('${_spPrefix}start_ms', _sessionStartTimeMs!);
    }
  }

  Future<void> _clearPersistedState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('${_spPrefix}book_id');
    await prefs.remove('${_spPrefix}is_running');
    await prefs.remove('${_spPrefix}accumulated_seconds');
    await prefs.remove('${_spPrefix}last_tick_ms');
    await prefs.remove('${_spPrefix}start_ms');
    await prefs.remove('${_spPrefix}start_page');
  }

  void _startPeriodicTicker() {
    _periodicTimer?.cancel();
    _periodicTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _elapsedSeconds++;
      });
      if (_elapsedSeconds % 10 == 0) {
        _persistState();
      }
    });
  }

  void _startTimer() {
    setState(() {
      _isRunning = true;
      _sessionStartTimeMs ??= DateTime.now().millisecondsSinceEpoch;
    });
    _startPeriodicTicker();
    _persistState();
  }

  void _pauseTimer() {
    _periodicTimer?.cancel();
    setState(() {
      _isRunning = false;
    });
    _persistState();
  }

  bool get _isAudiobook =>
      widget.book.format.toLowerCase() == BookFormat.audiobook.id;

  Future<void> _finishSession() async {
    _periodicTimer?.cancel();
    setState(() => _isRunning = false);

    final startListenedMins = widget.book.listenedDurationMinutes ?? 0;
    final addedMins = (_elapsedSeconds / 60).round();
    final suggestedListened = Formatters.formatHhMm(startListenedMins + addedMins);

    final endController = TextEditingController(
      text: _isAudiobook ? suggestedListened : '${_startPage + 10}',
    );
    final completed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(_isAudiobook ? 'Log Listening Session' : 'Log Reading Session'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Book: ${widget.book.title}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Time: ${_formatDuration(_elapsedSeconds)}'),
            const SizedBox(height: 16),
            TextField(
              controller: endController,
              keyboardType:
                  _isAudiobook ? TextInputType.datetime : TextInputType.number,
              decoration: InputDecoration(
                labelText: _isAudiobook
                    ? 'Listened Position (hh:mm, started at ${Formatters.formatHhMm(startListenedMins)})'
                    : 'Ending Page (Started at $_startPage)',
                border: const OutlineInputBorder(),
                suffixText: _isAudiobook
                    ? '/ ${Formatters.formatHhMm(widget.book.totalDurationMinutes ?? 0)}'
                    : '/ ${widget.book.pageCount}',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Resume Timer'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Save Session'),
          ),
        ],
      ),
    );

    if (completed == true && mounted) {
      final db = ref.read(appDatabaseProvider);
      final now = DateTime.now().millisecondsSinceEpoch;
      final duration = _elapsedSeconds > 0 ? _elapsedSeconds : 1;

      if (_isAudiobook) {
        final parsedMins = Formatters.parseHhMm(endController.text) ??
            (startListenedMins + addedMins);
        final totalMins = widget.book.totalDurationMinutes ?? 0;
        final clampedEnd = parsedMins < 0 ? 0 : parsedMins;

        await db.sessionDao.insertSession(
          ReadingSessionsCompanion.insert(
            id: _uuid.v4(),
            bookId: widget.book.id,
            startTime: _sessionStartTimeMs ?? now,
            durationSeconds: duration,
            startPage: startListenedMins,
            endPage: clampedEnd,
          ),
        );

        final isFinished = totalMins > 0 && clampedEnd >= totalMins;
        await db.bookDao.updateBook(
          widget.book.copyWith(
            listenedDurationMinutes: drift.Value(clampedEnd),
            lastReadAt: drift.Value(now),
            status: isFinished
                ? 'finished'
                : (widget.book.status == 'tbr' ? 'reading' : widget.book.status),
            finishedAt: isFinished
                ? drift.Value(widget.book.finishedAt ?? now)
                : drift.Value(widget.book.finishedAt),
            updatedAt: now,
          ),
        );

        await _clearPersistedState();

        if (mounted) {
          final pct = AudiobookProgress.calculatePercent(
            listenedDurationMinutes: clampedEnd,
            totalDurationMinutes: totalMins,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Listening saved! ${Formatters.formatHhMm(clampedEnd)} / ${Formatters.formatHhMm(totalMins)} ($pct%) 🎧',
              ),
            ),
          );
          Navigator.of(context).pop(true);
        }
        return;
      }

      final endPage = int.tryParse(endController.text) ?? _startPage;
      final pagesRead = (endPage - _startPage).clamp(0, widget.book.pageCount);
      final speedPpm = (pagesRead / (duration / 60.0)).toStringAsFixed(1);

      // 1. Insert session
      await db.sessionDao.insertSession(
        ReadingSessionsCompanion.insert(
          id: _uuid.v4(),
          bookId: widget.book.id,
          startTime: _sessionStartTimeMs ?? now,
          durationSeconds: duration,
          startPage: _startPage,
          endPage: endPage,
        ),
      );

      // 2. Update book status if reached the end
      if (endPage >= widget.book.pageCount) {
        await db.bookDao.updateBook(
          widget.book.copyWith(
            status: 'finished',
            finishedAt: drift.Value(widget.book.finishedAt ?? now),
            updatedAt: now,
          ),
        );
      } else if (widget.book.status == 'tbr') {
        await db.bookDao.updateBook(
          widget.book.copyWith(
            status: 'reading',
            updatedAt: now,
          ),
        );
      }

      await _clearPersistedState();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Session saved! $pagesRead pages read ($speedPpm pages/min) 🎉',
            ),
          ),
        );
        Navigator.of(context).pop(true);
      }
    } else {
      _startTimer();
    }
  }

  String _formatDuration(int totalSeconds) =>
      Formatters.formatDuration(totalSeconds);

  @override
  Widget build(BuildContext context) {
    final color = Color(widget.book.spineColorHex);
    final isPro = ref.watch(isProUserProvider);
    final soundService = ref.watch(ambientSoundscapeServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Reading Timer'),
        actions: [
          IconButton(
            icon: Icon(
              _showSoundscapeMixer
                  ? Icons.music_note
                  : Icons.music_note_outlined,
            ),
            tooltip: 'Ambient Soundscapes',
            onPressed: () =>
                setState(() => _showSoundscapeMixer = !_showSoundscapeMixer),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Book Title & Author
              Text(
                widget.book.title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                _isAudiobook
                    ? 'Listened ${Formatters.formatHhMm(widget.book.listenedDurationMinutes ?? 0)} of ${Formatters.formatHhMm(widget.book.totalDurationMinutes ?? 0)} (${AudiobookProgress.calculatePercent(listenedDurationMinutes: widget.book.listenedDurationMinutes, totalDurationMinutes: widget.book.totalDurationMinutes)}%)'
                    : 'Starting from page $_startPage of ${widget.book.pageCount}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
              const SizedBox(height: 48),

              // Timer Display
              Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.08),
                  border: Border.all(color: color, width: 4.0),
                ),
                child: Center(
                  child: Text(
                    _formatDuration(_elapsedSeconds),
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w300,
                      color: color,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),

              // Control Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isRunning)
                    FloatingActionButton.large(
                      heroTag: 'pause_btn',
                      elevation: 2,
                      backgroundColor: Colors.amber.shade700,
                      onPressed: _pauseTimer,
                      child: const Icon(Icons.pause,
                          size: 36, color: Colors.white),
                    )
                  else
                    FloatingActionButton.large(
                      heroTag: 'play_btn',
                      elevation: 2,
                      backgroundColor: color,
                      onPressed: _startTimer,
                      child: const Icon(Icons.play_arrow,
                          size: 36, color: Colors.white),
                    ),
                  if (_elapsedSeconds > 0) ...[
                    const SizedBox(width: 24),
                    FloatingActionButton(
                      heroTag: 'stop_btn',
                      elevation: 2,
                      backgroundColor: Colors.red.shade600,
                      onPressed: _finishSession,
                      child: const Icon(Icons.stop, color: Colors.white),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 28),
              OutlinedButton.icon(
                icon: Icon(
                  _showSoundscapeMixer
                      ? Icons.expand_less
                      : Icons.graphic_eq_outlined,
                ),
                label: Text(_showSoundscapeMixer
                    ? 'Hide Ambient Soundscapes'
                    : 'Ambient Soundscapes Mixer'),
                onPressed: () => setState(
                    () => _showSoundscapeMixer = !_showSoundscapeMixer),
              ),
              if (_showSoundscapeMixer) ...[
                const SizedBox(height: 16),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: Colors.black.withOpacity(0.08)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ambient Audio Mixer',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        for (final track in AmbientSoundscape.values) ...[
                          Builder(builder: (context) {
                            final locked =
                                ProFeatureGate.requiresProForSoundscape(
                                    track.id, isPro);
                            final vol = soundService.volumeFor(track);
                            return Row(
                              children: [
                                Icon(track.icon, size: 18),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 112,
                                  child: Text(
                                    track.label,
                                    style: const TextStyle(fontSize: 12.5),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (locked)
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton.icon(
                                        icon: const Icon(Icons.lock,
                                            size: 14, color: Colors.amber),
                                        label: const Text('Pro'),
                                        onPressed: () => ProPaywallSheet.show(
                                            context,
                                            'Soundscape "${track.label}"'),
                                      ),
                                    ),
                                  )
                                else
                                  Expanded(
                                    child: Slider(
                                      value: vol,
                                      onChanged: (v) async {
                                        await soundService.setVolume(track, v);
                                        if (mounted) setState(() {});
                                      },
                                    ),
                                  ),
                              ],
                            );
                          }),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
