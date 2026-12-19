import 'dart:async';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/book_formats.dart';
import '../../../core/constants/reading_statuses.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/image_storage_helper.dart';
import '../../../data/local/database.dart';
import '../../../data/services/ambient_soundscape_service.dart';
import '../../../data/services/audiobook_player_service.dart';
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
  int? _sleepRemainingSeconds;
  int? _selectedSleepMinutes;
  bool _audioInitAttempted = false;
  late int _startPage;
  int? _sessionStartTimeMs;

  @override
  void initState() {
    super.initState();
    _startPage = widget.initialStartPage;
    _restoreTimerState();
    _initAttachedAudio();
  }

  Future<void> _initAttachedAudio() async {
    final relPath = widget.book.audioPath;
    if (_audioInitAttempted || relPath == null || relPath.isEmpty) return;
    _audioInitAttempted = true;
    try {
      final storage = ref.read(imageStorageHelperProvider);
      final absPath = await storage.resolveAbsolutePath(relPath);
      final initialMins = widget.book.listenedDurationMinutes ?? 0;
      await ref.read(audiobookPlayerServiceProvider).loadFile(
            absPath,
            initialPosition: Duration(minutes: initialMins),
          );
    } catch (_) {}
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
      bool sleepExpired = false;
      setState(() {
        if (_isRunning) {
          _elapsedSeconds++;
        }
        if (_sleepRemainingSeconds != null) {
          if (_sleepRemainingSeconds! <= 1) {
            _sleepRemainingSeconds = null;
            _selectedSleepMinutes = null;
            sleepExpired = true;
          } else {
            _sleepRemainingSeconds = _sleepRemainingSeconds! - 1;
          }
        }
      });
      if (sleepExpired) {
        unawaited(_handleSleepTimerExpired());
      } else if (_isRunning && _elapsedSeconds % 10 == 0) {
        _persistState();
      }
    });
  }

  Future<void> _handleSleepTimerExpired() async {
    _pauseTimer();
    final soundService = ref.read(ambientSoundscapeServiceProvider);
    final audioPlayer = ref.read(audiobookPlayerServiceProvider);
    await Future.wait([
      soundService.fadeOutAndPause(duration: const Duration(seconds: 2)),
      audioPlayer.fadeOutAndPause(duration: const Duration(seconds: 2)),
    ]);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sleep timer completed — playback & timer paused 🌙'),
        ),
      );
    }
  }

  void _setSleepTimer(int? minutes, {int? exactSeconds}) {
    if (minutes == null && exactSeconds == null) {
      setState(() {
        _selectedSleepMinutes = null;
        _sleepRemainingSeconds = null;
      });
      if (!_isRunning) {
        _periodicTimer?.cancel();
      }
      return;
    }
    final secs = exactSeconds ?? (minutes! * 60);
    if (secs <= 0) return;
    setState(() {
      _selectedSleepMinutes = minutes;
      _sleepRemainingSeconds = secs;
    });
    if (_periodicTimer == null || !_periodicTimer!.isActive) {
      _startPeriodicTicker();
    }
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
    if (_sleepRemainingSeconds == null) {
      _periodicTimer?.cancel();
    }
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

        if (isFinished &&
            widget.book.status != ReadingStatus.finished.id &&
            widget.book.finishedAt != null) {
          final cycles = await db.sessionDao.getReadCyclesForBook(widget.book.id);
          final nextCycle = cycles.isEmpty
              ? 2
              : cycles.map((c) => c.cycleNumber).reduce((a, b) => a > b ? a : b) +
                  1;
          await db.sessionDao.insertReadCycle(
            ReadCyclesCompanion.insert(
              id: _uuid.v4(),
              bookId: widget.book.id,
              cycleNumber: drift.Value(nextCycle),
              startedAt: drift.Value(_sessionStartTimeMs ?? now),
              finishedAt: drift.Value(now),
              createdAt: now,
            ),
          );
        }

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
        if (widget.book.status != ReadingStatus.finished.id &&
            widget.book.finishedAt != null) {
          final cycles =
              await db.sessionDao.getReadCyclesForBook(widget.book.id);
          final nextCycle = cycles.isEmpty
              ? 2
              : cycles
                      .map((c) => c.cycleNumber)
                      .reduce((a, b) => a > b ? a : b) +
                  1;
          await db.sessionDao.insertReadCycle(
            ReadCyclesCompanion.insert(
              id: _uuid.v4(),
              bookId: widget.book.id,
              cycleNumber: drift.Value(nextCycle),
              startedAt: drift.Value(_sessionStartTimeMs ?? now),
              finishedAt: drift.Value(now),
              createdAt: now,
            ),
          );
        }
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
    final audioService = ref.watch(audiobookPlayerServiceProvider);
    final audioState = audioService.state;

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
              // Sleep Timer Countdown Controls (for audio & reading sessions)
              _buildSleepTimerCard(audioState),
              if (audioState.isLoaded ||
                  (widget.book.audioPath != null &&
                      widget.book.audioPath!.isNotEmpty)) ...[
                const SizedBox(height: 16),
                _buildAudiobookControlsCard(audioService, audioState, color),
              ],
              const SizedBox(height: 16),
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

  Widget _buildSleepTimerCard(AudiobookPlaybackState audioState) {
    final remaining = _sleepRemainingSeconds;
    final remainingAudioSecs = audioState.isLoaded &&
            audioState.duration > audioState.position
        ? (audioState.duration - audioState.position).inSeconds
        : null;

    return Card(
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
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bedtime_outlined, size: 18),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Sleep Timer',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                  ],
                ),
                if (remaining != null)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      'Stops in ${Formatters.formatDuration(remaining)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onDeleted: () => _setSleepTimer(null),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Off'),
                  selected: remaining == null,
                  onSelected: (_) => _setSleepTimer(null),
                ),
                for (final mins in [15, 30, 45, 60])
                  ChoiceChip(
                    label: Text('${mins}m'),
                    selected:
                        remaining != null && _selectedSleepMinutes == mins,
                    onSelected: (_) => _setSleepTimer(mins),
                  ),
                if (remainingAudioSecs != null && remainingAudioSecs > 0)
                  ChoiceChip(
                    label: const Text('End of Track'),
                    selected:
                        remaining != null && _selectedSleepMinutes == -1,
                    onSelected: (_) =>
                        _setSleepTimer(-1, exactSeconds: remainingAudioSecs),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudiobookControlsCard(
    AudiobookPlayerService audioService,
    AudiobookPlaybackState audioState,
    Color accentColor,
  ) {
    final totalMs = audioState.duration.inMilliseconds;
    final posMs = audioState.position.inMilliseconds.clamp(
      0,
      totalMs > 0 ? totalMs : 1,
    );

    return Card(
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
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.headphones, size: 18),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Audiobook Player',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                  ],
                ),
                PopupMenuButton<double>(
                  initialValue: audioState.playbackRate,
                  tooltip: 'Playback speed',
                  onSelected: (rate) => audioService.setPlaybackRate(rate),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 0.75, child: Text('0.75×')),
                    PopupMenuItem(value: 1.0, child: Text('1.0×')),
                    PopupMenuItem(value: 1.25, child: Text('1.25×')),
                    PopupMenuItem(value: 1.5, child: Text('1.5×')),
                    PopupMenuItem(value: 2.0, child: Text('2.0×')),
                  ],
                  child: Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text('${audioState.playbackRate}×'),
                  ),
                ),
              ],
            ),
            Slider(
              value: totalMs > 0 ? posMs / totalMs : 0.0,
              onChanged: totalMs > 0
                  ? (v) => audioService.seek(
                        Duration(milliseconds: (v * totalMs).round()),
                      )
                  : null,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  Formatters.formatDuration(audioState.position.inSeconds),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
                Text(
                  Formatters.formatDuration(audioState.duration.inSeconds),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Rewind 15 seconds',
                  icon: const Icon(Icons.replay_10),
                  onPressed: audioState.isLoaded
                      ? () => audioService.skipBy(const Duration(seconds: -15))
                      : null,
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                  ),
                  icon: Icon(
                    audioState.isPlaying ? Icons.pause : Icons.play_arrow,
                  ),
                  label: Text(audioState.isPlaying ? 'Pause' : 'Play'),
                  onPressed: audioState.isLoaded
                      ? () => audioService.togglePlayPause()
                      : null,
                ),
                const SizedBox(width: 12),
                IconButton(
                  tooltip: 'Forward 30 seconds',
                  icon: const Icon(Icons.forward_30),
                  onPressed: audioState.isLoaded
                      ? () => audioService.skipBy(const Duration(seconds: 30))
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
