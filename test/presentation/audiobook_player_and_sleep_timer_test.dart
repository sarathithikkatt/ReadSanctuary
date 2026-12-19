import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:readsanctuary/core/utils/image_storage_helper.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/data/services/ambient_soundscape_service.dart';
import 'package:readsanctuary/data/services/audiobook_player_service.dart';
import 'package:readsanctuary/data/services/revenuecat_service.dart';
import 'package:readsanctuary/presentation/screens/timer/reading_timer_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAudioPlayer extends Mock implements AudioPlayer {}

void main() {
  setUpAll(() {
    registerFallbackValue(Duration.zero);
    registerFallbackValue(ReleaseMode.loop);
    registerFallbackValue(AssetSource('audio/rain.wav'));
  });

  group('AudiobookPlayerService & AmbientSoundscapeService Fade Tests', () {
    late _MockAudioPlayer mockPlayer;
    late StreamController<Duration> posCtrl;
    late StreamController<Duration> durCtrl;
    late StreamController<PlayerState> stateCtrl;
    late StreamController<void> completeCtrl;

    setUp(() {
      mockPlayer = _MockAudioPlayer();
      posCtrl = StreamController<Duration>.broadcast();
      durCtrl = StreamController<Duration>.broadcast();
      stateCtrl = StreamController<PlayerState>.broadcast();
      completeCtrl = StreamController<void>.broadcast();

      when(() => mockPlayer.onPositionChanged)
          .thenAnswer((_) => posCtrl.stream);
      when(() => mockPlayer.onDurationChanged)
          .thenAnswer((_) => durCtrl.stream);
      when(() => mockPlayer.onPlayerStateChanged)
          .thenAnswer((_) => stateCtrl.stream);
      when(() => mockPlayer.onPlayerComplete)
          .thenAnswer((_) => completeCtrl.stream);
      when(() => mockPlayer.setSourceDeviceFile(any()))
          .thenAnswer((_) async {});
      when(() => mockPlayer.setVolume(any())).thenAnswer((_) async {});
      when(() => mockPlayer.setPlaybackRate(any())).thenAnswer((_) async {});
      when(() => mockPlayer.setReleaseMode(any())).thenAnswer((_) async {});
      when(() => mockPlayer.play(any())).thenAnswer((_) async {});
      when(() => mockPlayer.resume()).thenAnswer((_) async {});
      when(() => mockPlayer.pause()).thenAnswer((_) async {});
      when(() => mockPlayer.seek(any())).thenAnswer((_) async {});
      when(() => mockPlayer.stop()).thenAnswer((_) async {});
      when(() => mockPlayer.dispose()).thenAnswer((_) async {});
    });

    tearDown(() async {
      await posCtrl.close();
      await durCtrl.close();
      await stateCtrl.close();
      await completeCtrl.close();
    });

    test(
        'loads local audio file, controls playback/speed/seek, and fades out cleanly',
        () async {
      final tempDir =
          await Directory.systemTemp.createTemp('readsanctuary_audio_test_');
      addTearDown(() async {
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });
      final audioFile = File('${tempDir.path}/sample.mp3')
        ..writeAsBytesSync([1, 2, 3, 4]);

      final service = AudiobookPlayerService(playerFactory: () => mockPlayer);

      final loaded = await service.loadFile(
        audioFile.path,
        initialPosition: const Duration(minutes: 2),
      );
      expect(loaded, isTrue);
      expect(service.state.isLoaded, isTrue);

      durCtrl.add(const Duration(minutes: 10));
      await Future<void>.delayed(Duration.zero);

      await service.play();
      expect(service.state.isPlaying, isTrue);

      await service.setPlaybackRate(1.5);
      expect(service.state.playbackRate, 1.5);
      verify(() => mockPlayer.setPlaybackRate(1.5))
          .called(greaterThanOrEqualTo(1));

      await service.skipBy(const Duration(seconds: 30));
      verify(() => mockPlayer.seek(const Duration(minutes: 2, seconds: 30)))
          .called(1);

      await service.fadeOutAndPause(
        duration: const Duration(milliseconds: 50),
        steps: 2,
      );
      expect(service.state.isPlaying, isFalse);
      verify(() => mockPlayer.pause()).called(1);

      service.dispose();
    });

    test(
        'AmbientSoundscapeService.fadeOutAndPause ramps volume down and pauses',
        () async {
      final soundService =
          AmbientSoundscapeService(playerFactory: () => mockPlayer);
      await soundService.setVolume(AmbientSoundscape.rain, 0.8);
      expect(soundService.isPlaying(AmbientSoundscape.rain), isTrue);

      await soundService.fadeOutAndPause(
        duration: const Duration(milliseconds: 50),
        steps: 2,
      );
      expect(soundService.isPlaying(AmbientSoundscape.rain), isFalse);
      verify(() => mockPlayer.pause()).called(1);

      await soundService.stopAll();
    });
  });

  group('ReadingTimerScreen Sleep Timer & Audiobook Player Widget Tests', () {
    late AppDatabase db;
    late Directory tempDir;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase(NativeDatabase.memory());
      await db.customSelect('SELECT 1').get();
      tempDir =
          await Directory.systemTemp.createTemp('readsanctuary_timer_ui_');
    });

    tearDown(() async {
      await db.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    testWidgets(
        'configures sleep timer countdown and renders audiobook player controls at 2.0x text scale without overflow',
        (tester) async {
      final storage = ImageStorageHelper(baseDirProvider: () async => tempDir);
      final mockPlayer = _MockAudioPlayer();
      when(() => mockPlayer.onPositionChanged)
          .thenAnswer((_) => const Stream.empty());
      when(() => mockPlayer.onDurationChanged)
          .thenAnswer((_) => const Stream.empty());
      when(() => mockPlayer.onPlayerStateChanged)
          .thenAnswer((_) => const Stream.empty());
      when(() => mockPlayer.onPlayerComplete)
          .thenAnswer((_) => const Stream.empty());
      when(() => mockPlayer.setSourceDeviceFile(any()))
          .thenAnswer((_) async {});
      when(() => mockPlayer.setVolume(any())).thenAnswer((_) async {});
      when(() => mockPlayer.setPlaybackRate(any())).thenAnswer((_) async {});
      when(() => mockPlayer.stop()).thenAnswer((_) async {});
      when(() => mockPlayer.dispose()).thenAnswer((_) async {});

      final audioService =
          AudiobookPlayerService(playerFactory: () => mockPlayer);

      final now = DateTime.now().millisecondsSinceEpoch;
      final book = Book(
        id: 'audio-timer-1',
        title: 'Project Hail Mary',
        authors: '["Andy Weir"]',
        pageCount: 496,
        format: 'audiobook',
        status: 'reading',
        audioPath: 'audiobooks/phm.mp3',
        totalDurationMinutes: 970,
        listenedDurationMinutes: 120,
        lastReadPage: 1,
        spineColorHex: 0xFF1F4E5F,
        spineTextHex: 0xFFFFFFFF,
        createdAt: now,
        updatedAt: now,
      );

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final errors = <FlutterErrorDetails>[];
      final oldError = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(d);
      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              imageStorageHelperProvider.overrideWithValue(storage),
              audiobookPlayerServiceProvider.overrideWith((_) => audioService),
              isProUserProvider.overrideWith((_) => ProUserNotifier()),
            ],
            child: MaterialApp(
              builder: (ctx, child) => MediaQuery(
                data: MediaQuery.of(ctx).copyWith(
                  textScaler: const TextScaler.linear(2.0),
                ),
                child: child!,
              ),
              home: ReadingTimerScreen(book: book),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Sleep Timer'), findsOneWidget);
        expect(find.text('Audiobook Player'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('15m'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('15m'));
        await tester.pump();

        expect(find.text('Stops in 15:00'), findsOneWidget);
      } finally {
        FlutterError.onError = oldError;
      }

      expect(errors.map((e) => e.toString()).join('\n'), isEmpty);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });
  });
}
