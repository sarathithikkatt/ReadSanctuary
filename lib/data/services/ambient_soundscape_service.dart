import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ambient reading soundscape channels available in the Focus Timer mixer.
enum AmbientSoundscape {
  rain(
    id: 'rain',
    label: 'Gentle Rain',
    assetPath: 'audio/rain.wav',
    icon: Icons.water_drop_outlined,
    isPro: false,
  ),
  fireplace(
    id: 'fireplace',
    label: 'Crackling Hearth',
    assetPath: 'audio/fireplace.wav',
    icon: Icons.fireplace_outlined,
    isPro: true,
  ),
  library(
    id: 'library',
    label: 'Midnight Library',
    assetPath: 'audio/library.wav',
    icon: Icons.local_library_outlined,
    isPro: true,
  ),
  forestWind(
    id: 'forest_wind',
    label: 'Forest Breeze',
    assetPath: 'audio/forest_wind.wav',
    icon: Icons.air,
    isPro: true,
  );

  final String id;
  final String label;
  final String assetPath;
  final IconData icon;
  final bool isPro;

  const AmbientSoundscape({
    required this.id,
    required this.label,
    required this.assetPath,
    required this.icon,
    required this.isPro,
  });
}

/// Manages looping multi-track ambient soundscape playback using `audioplayers`.
class AmbientSoundscapeService {
  final AudioPlayer Function() _playerFactory;
  final Map<AmbientSoundscape, AudioPlayer> _players = {};
  final Map<AmbientSoundscape, double> _volumes = {
    for (final track in AmbientSoundscape.values) track: 0.0,
  };

  AmbientSoundscapeService({AudioPlayer Function()? playerFactory})
      : _playerFactory = playerFactory ?? AudioPlayer.new;

  double volumeFor(AmbientSoundscape track) => _volumes[track] ?? 0.0;
  bool isPlaying(AmbientSoundscape track) => (_volumes[track] ?? 0.0) > 0.0;

  /// Updates the volume `[0.0, 1.0]` for [track], starting or pausing its loop as needed.
  Future<void> setVolume(AmbientSoundscape track, double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    _volumes[track] = clamped;

    try {
      if (clamped <= 0.01) {
        final existing = _players[track];
        if (existing != null) {
          await existing.pause();
        }
        return;
      }

      final player = _players.putIfAbsent(track, _playerFactory);
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(clamped);
      await player.play(AssetSource(track.assetPath));
    } catch (_) {
      // Gracefully ignore missing native audio backends in headless tests
    }
  }

  /// Stops and releases all active players.
  Future<void> stopAll() async {
    for (final track in AmbientSoundscape.values) {
      _volumes[track] = 0.0;
    }
    for (final player in _players.values) {
      try {
        await player.stop();
        await player.dispose();
      } catch (_) {}
    }
    _players.clear();
  }
}

final ambientSoundscapeServiceProvider =
    Provider.autoDispose<AmbientSoundscapeService>((ref) {
  final service = AmbientSoundscapeService();
  ref.onDispose(() {
    service.stopAll();
  });
  return service;
});
