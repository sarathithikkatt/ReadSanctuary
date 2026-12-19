import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'diagnostic_log_service.dart';

/// Immutable playback snapshot exposed by [AudiobookPlayerService].
class AudiobookPlaybackState {
  final String? loadedPath;
  final bool isLoaded;
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final double playbackRate;

  const AudiobookPlaybackState({
    this.loadedPath,
    this.isLoaded = false,
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.playbackRate = 1.0,
  });

  AudiobookPlaybackState copyWith({
    String? loadedPath,
    bool? isLoaded,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    double? playbackRate,
  }) {
    return AudiobookPlaybackState(
      loadedPath: loadedPath ?? this.loadedPath,
      isLoaded: isLoaded ?? this.isLoaded,
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      playbackRate: playbackRate ?? this.playbackRate,
    );
  }
}

/// Wrapper over `audioplayers` providing local audiobook playback, seek/skip,
/// variable speed control (`0.75x` - `2.0x`), and sleep-timer fade-out support.
class AudiobookPlayerService extends ChangeNotifier {
  final AudioPlayer Function() _playerFactory;
  final DiagnosticLogService? _logger;

  AudioPlayer? _player;
  final List<StreamSubscription<dynamic>> _subs = [];
  AudiobookPlaybackState _state = const AudiobookPlaybackState();
  bool _disposed = false;

  AudiobookPlayerService({
    AudioPlayer Function()? playerFactory,
    DiagnosticLogService? logger,
  })  : _playerFactory = playerFactory ?? AudioPlayer.new,
        _logger = logger;

  AudiobookPlaybackState get state => _state;

  AudioPlayer _ensurePlayer() {
    if (_player != null) return _player!;
    final player = _playerFactory();
    _player = player;

    _subs.add(
      player.onPositionChanged.listen((pos) {
        if (_disposed) return;
        _state = _state.copyWith(position: pos);
        notifyListeners();
      }),
    );
    _subs.add(
      player.onDurationChanged.listen((dur) {
        if (_disposed) return;
        _state = _state.copyWith(duration: dur);
        notifyListeners();
      }),
    );
    _subs.add(
      player.onPlayerStateChanged.listen((playerState) {
        if (_disposed) return;
        _state = _state.copyWith(
          isPlaying: playerState == PlayerState.playing,
        );
        notifyListeners();
      }),
    );
    _subs.add(
      player.onPlayerComplete.listen((_) {
        if (_disposed) return;
        _state = _state.copyWith(
          isPlaying: false,
          position: _state.duration,
        );
        notifyListeners();
      }),
    );
    return player;
  }

  /// Loads a local audio file at [absolutePath] and optionally seeks to [initialPosition].
  Future<bool> loadFile(
    String absolutePath, {
    Duration initialPosition = Duration.zero,
  }) async {
    try {
      final file = File(absolutePath);
      if (!await file.exists()) {
        return false;
      }

      final player = _ensurePlayer();
      await player.setSourceDeviceFile(absolutePath);
      await player.setVolume(1.0);
      await player.setPlaybackRate(_state.playbackRate);
      if (initialPosition > Duration.zero) {
        await player.seek(initialPosition);
      }
      _state = _state.copyWith(
        loadedPath: absolutePath,
        isLoaded: true,
        position: initialPosition,
      );
      notifyListeners();
      return true;
    } catch (e, st) {
      _logger?.warning(
        'AudiobookPlayerService',
        'Failed loading local audiobook file',
        error: e,
        stackTrace: st,
      );
      return false;
    }
  }

  Future<void> play() async {
    if (!_state.isLoaded) return;
    try {
      final player = _ensurePlayer();
      await player.setVolume(1.0);
      await player.resume();
      _state = _state.copyWith(isPlaying: true);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> pause() async {
    try {
      await _player?.pause();
      _state = _state.copyWith(isPlaying: false);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> togglePlayPause() async {
    if (_state.isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> seek(Duration target) async {
    if (!_state.isLoaded) return;
    final clampedMs = _state.duration > Duration.zero
        ? target.inMilliseconds.clamp(0, _state.duration.inMilliseconds)
        : target.inMilliseconds.clamp(0, 1 << 30);
    final clamped = Duration(milliseconds: clampedMs);
    try {
      await _player?.seek(clamped);
      _state = _state.copyWith(position: clamped);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> skipBy(Duration delta) async {
    await seek(_state.position + delta);
  }

  Future<void> setPlaybackRate(double rate) async {
    final clamped = rate.clamp(0.5, 2.5);
    _state = _state.copyWith(playbackRate: clamped);
    notifyListeners();
    try {
      await _player?.setPlaybackRate(clamped);
    } catch (_) {}
  }

  /// Smoothly fades out audio volume and pauses playback (for sleep timer).
  Future<void> fadeOutAndPause({
    Duration duration = const Duration(seconds: 3),
    int steps = 6,
  }) async {
    if (!_state.isPlaying || _player == null) return;
    final stepDelay = Duration(
      milliseconds: (duration.inMilliseconds / steps).round().clamp(50, 1000),
    );
    for (int i = steps - 1; i >= 0; i--) {
      try {
        await _player?.setVolume(i / steps);
      } catch (_) {}
      if (i > 0) {
        await Future<void>.delayed(stepDelay);
      }
    }
    await pause();
    try {
      await _player?.setVolume(1.0);
    } catch (_) {}
  }

  @override
  void dispose() {
    _disposed = true;
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
    final player = _player;
    _player = null;
    if (player != null) {
      unawaited(player.stop().catchError((_) {}));
      unawaited(player.dispose().catchError((_) {}));
    }
    super.dispose();
  }
}

final audiobookPlayerServiceProvider =
    ChangeNotifierProvider.autoDispose<AudiobookPlayerService>((ref) {
  return AudiobookPlayerService(
    logger: ref.watch(diagnosticLogServiceProvider),
  );
});
