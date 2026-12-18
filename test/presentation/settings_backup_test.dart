import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/services/revenuecat_service.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/dialogs/gift_redeem_dialog.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/settings_backup_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SettingsBackupScreen 7-Tap Footer Debug Guard Tests', () {
    testWidgets('7 taps on version footer opens only GiftRedeemDialog and hides debug menu when debugModeOverride is false', (tester) async {
      final proNotifier = ProUserNotifier(initialPro: true);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            isProUserProvider.overrideWith((_) => proNotifier),
          ],
          child: const MaterialApp(
            home: SettingsBackupScreen(debugModeOverride: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll down until version footer is visible
      final footer = find.text('ReadSanctuary v1.2.0');
      await tester.scrollUntilVisible(
        footer,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(footer, findsOneWidget);

      // Tap footer 7 times
      for (int i = 0; i < 7; i++) {
        await tester.tap(footer);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();

      // Debug menu must remain hidden even though Pro is active; only GiftRedeemDialog opens
      expect(find.text('Creator Debug Menu 🛠️'), findsNothing);
      expect(find.text('Reset to Free'), findsNothing);
      expect(find.byType(GiftRedeemDialog), findsOneWidget);
    });

    testWidgets('7 taps on version footer opens Creator Debug Menu when debugModeOverride is true and Pro is active', (tester) async {
      final proNotifier = ProUserNotifier(initialPro: true);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            isProUserProvider.overrideWith((_) => proNotifier),
          ],
          child: const MaterialApp(
            home: SettingsBackupScreen(debugModeOverride: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final footer = find.text('ReadSanctuary v1.2.0');
      await tester.scrollUntilVisible(
        footer,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      for (int i = 0; i < 7; i++) {
        await tester.tap(footer);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();

      expect(find.text('Creator Debug Menu 🛠️'), findsOneWidget);
      expect(find.byType(GiftRedeemDialog), findsNothing);
    });
  });
}
