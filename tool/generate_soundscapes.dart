import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Generates lightweight, seamless 16-bit PCM WAV ambient soundscape loops under `assets/audio/`.
Future<void> main() async {
  final dir = Directory('assets/audio');
  await dir.create(recursive: true);

  const sampleRate = 22050;
  const durationSeconds = 4;
  const totalSamples = sampleRate * durationSeconds;

  await _writeWav(
    File('assets/audio/rain.wav'),
    sampleRate,
    _generateRain(totalSamples, sampleRate),
  );
  await _writeWav(
    File('assets/audio/fireplace.wav'),
    sampleRate,
    _generateFireplace(totalSamples, sampleRate),
  );
  await _writeWav(
    File('assets/audio/library.wav'),
    sampleRate,
    _generateLibrary(totalSamples, sampleRate),
  );
  await _writeWav(
    File('assets/audio/forest_wind.wav'),
    sampleRate,
    _generateForestWind(totalSamples, sampleRate),
  );
  stdout.writeln('Generated 4 ambient WAV loops in assets/audio/.');
}

List<int> _generateRain(int n, int sr) {
  final rng = math.Random(42);
  final out = List<double>.filled(n, 0.0);
  double lp = 0.0;
  for (int i = 0; i < n; i++) {
    final white = rng.nextDouble() * 2.0 - 1.0;
    lp = lp * 0.85 + white * 0.15;
    out[i] = lp * 0.45;
  }
  return _crossfadeAndQuantize(out, sr);
}

List<int> _generateFireplace(int n, int sr) {
  final rng = math.Random(99);
  final out = List<double>.filled(n, 0.0);
  double brown = 0.0;
  for (int i = 0; i < n; i++) {
    final white = rng.nextDouble() * 2.0 - 1.0;
    brown = (brown * 0.97 + white * 0.03).clamp(-1.0, 1.0);
    final crackle = rng.nextDouble() > 0.996 ? (rng.nextDouble() * 0.5) : 0.0;
    out[i] = (brown * 0.8 + crackle).clamp(-0.9, 0.9);
  }
  return _crossfadeAndQuantize(out, sr);
}

List<int> _generateLibrary(int n, int sr) {
  final rng = math.Random(123);
  final out = List<double>.filled(n, 0.0);
  double warm = 0.0;
  for (int i = 0; i < n; i++) {
    final t = i / sr;
    final white = rng.nextDouble() * 2.0 - 1.0;
    warm = warm * 0.985 + white * 0.015;
    final hum = math.sin(2 * math.pi * 110 * t) * 0.03;
    out[i] = (warm * 0.65 + hum).clamp(-0.8, 0.8);
  }
  return _crossfadeAndQuantize(out, sr);
}

List<int> _generateForestWind(int n, int sr) {
  final rng = math.Random(777);
  final out = List<double>.filled(n, 0.0);
  double lp = 0.0;
  for (int i = 0; i < n; i++) {
    final t = i / sr;
    final lfo = 0.5 + 0.5 * math.sin(2 * math.pi * 0.25 * t);
    final white = rng.nextDouble() * 2.0 - 1.0;
    lp = lp * 0.94 + white * 0.06;
    out[i] = lp * (0.25 + 0.45 * lfo);
  }
  return _crossfadeAndQuantize(out, sr);
}

List<int> _crossfadeAndQuantize(List<double> samples, int sr) {
  final fadeLen = (sr * 0.1).round();
  final n = samples.length;
  final blended = List<double>.from(samples);
  for (int i = 0; i < fadeLen; i++) {
    final alpha = i / fadeLen;
    blended[i] = samples[i] * alpha + samples[n - fadeLen + i] * (1.0 - alpha);
  }
  return blended
      .map((s) => (s.clamp(-1.0, 1.0) * 32767.0).round())
      .toList();
}

Future<void> _writeWav(File file, int sampleRate, List<int> pcm16) async {
  final dataSize = pcm16.length * 2;
  final bytes = ByteData(44 + dataSize);

  void writeAscii(int offset, String s) {
    for (int i = 0; i < s.length; i++) {
      bytes.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  writeAscii(0, 'RIFF');
  bytes.setUint32(4, 36 + dataSize, Endian.little);
  writeAscii(8, 'WAVE');
  writeAscii(12, 'fmt ');
  bytes.setUint32(16, 16, Endian.little); // PCM chunk size
  bytes.setUint16(20, 1, Endian.little); // PCM format
  bytes.setUint16(22, 1, Endian.little); // Mono
  bytes.setUint32(24, sampleRate, Endian.little);
  bytes.setUint32(28, sampleRate * 2, Endian.little); // Byte rate
  bytes.setUint16(32, 2, Endian.little); // Block align
  bytes.setUint16(34, 16, Endian.little); // Bits per sample
  writeAscii(36, 'data');
  bytes.setUint32(40, dataSize, Endian.little);

  for (int i = 0; i < pcm16.length; i++) {
    bytes.setInt16(44 + i * 2, pcm16[i], Endian.little);
  }

  await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
}
