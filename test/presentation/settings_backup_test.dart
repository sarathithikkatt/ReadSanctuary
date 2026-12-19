import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:readsanctuary/data/services/diagnostic_log_service.dart';
import 'package:readsanctuary/data/services/revenuecat_service.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/diagnostic_logs_screen.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/dialogs/gift_redeem_dialog.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/dialogs/pro_paywall_sheet.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/settings_backup_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockGateway extends Mock implements RevenueCatGateway {}

class _MockCustomerInfo extends Mock implements CustomerInfo {}

class _MockEntitlementInfos extends Mock implements EntitlementInfos {}

class _MockEntitlementInfo extends Mock implements EntitlementInfo {}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SettingsBackupScreen 7-Tap Footer Debug Guard Tests', () {
    testWidgets(
        '7 taps on version footer opens only GiftRedeemDialog and hides debug menu when debugModeOverride is false',
        (tester) async {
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
      final footer = find.text('ReadSanctuary v1.3.0');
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

    testWidgets(
        '7 taps on version footer opens Creator Debug Menu when debugModeOverride is true and Pro is active',
        (tester) async {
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

      final footer = find.text('ReadSanctuary v1.3.0');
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

  group('DiagnosticLogsScreen & ProPaywallSheet Tests', () {
    testWidgets(
        'navigates from SettingsBackupScreen to DiagnosticLogsScreen and filters logs',
        (tester) async {
      final logger = DiagnosticLogService(persistToDisk: false);
      await logger.info('Bootstrap', 'App started');
      await logger.error('Sync', 'Drive unreachable');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            diagnosticLogServiceProvider.overrideWithValue(logger),
            isProUserProvider.overrideWith((_) => ProUserNotifier()),
          ],
          child: const MaterialApp(
            home: SettingsBackupScreen(debugModeOverride: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final diagTile = find.text('Diagnostic Error Logs');
      await tester.scrollUntilVisible(
        diagTile,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(diagTile);
      await tester.pumpAndSettle();

      expect(find.byType(DiagnosticLogsScreen), findsOneWidget);
      expect(find.text('Drive unreachable'), findsOneWidget);
      expect(find.text('App started'), findsOneWidget);

      await tester.tap(find.text('Errors'));
      await tester.pumpAndSettle();
      expect(find.text('Drive unreachable'), findsOneWidget);
      expect(find.text('App started'), findsNothing);
    });

    testWidgets(
        'ProPaywallSheet renders store offerings when configured and purchases selected package',
        (tester) async {
      final gateway = _MockGateway();
      const lifetime = Package(
        'lifetime',
        PackageType.lifetime,
        StoreProduct(
          'rs_pro_lifetime',
          'Lifetime unlock',
          'ReadSanctuary Lifetime Pro',
          9.99,
          r'$9.99',
          'USD',
        ),
        PresentedOfferingContext('default', null, null),
      );
      const offering = Offering('default', 'Default', {}, [lifetime]);

      final freeInfo = _MockCustomerInfo();
      final freeEnts = _MockEntitlementInfos();
      when(() => freeInfo.entitlements).thenReturn(freeEnts);
      when(() => freeEnts.active).thenReturn(const {});

      final proInfo = _MockCustomerInfo();
      final proEnts = _MockEntitlementInfos();
      final proEnt = _MockEntitlementInfo();
      when(() => proInfo.entitlements).thenReturn(proEnts);
      when(() => proEnts.active)
          .thenReturn({ProUserNotifier.proEntitlementId: proEnt});

      when(() => gateway.configure(any())).thenAnswer((_) async {});
      when(() => gateway.addCustomerInfoUpdateListener(any())).thenReturn(null);
      when(() => gateway.getCustomerInfo()).thenAnswer((_) async => freeInfo);
      when(() => gateway.getOfferings()).thenAnswer((_) async =>
          const Offerings({'default': offering}, current: offering));
      when(() => gateway.purchasePackage(lifetime))
          .thenAnswer((_) async => proInfo);

      final notifier = ProUserNotifier(gateway: gateway);
      await notifier.initialize(apiKey: 'goog_test_key_ui');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            isProUserProvider.overrideWith((_) => notifier),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: ProPaywallSheet(
                featureName: 'Google Drive Sync',
                debugModeOverride: false,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lifetime Pro Unlock'), findsOneWidget);
      expect(find.text(r'Unlock Pro ($9.99)'), findsOneWidget);
      expect(find.text('Restore Previous Purchase'), findsOneWidget);

      await tester.tap(find.text(r'Unlock Pro ($9.99)'));
      await tester.pumpAndSettle();

      expect(notifier.state, isTrue);
      expect(notifier.unlockSource, 'revenuecat');
    });
  });
}
