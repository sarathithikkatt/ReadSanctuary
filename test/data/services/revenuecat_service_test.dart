import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:readsanctuary/data/services/diagnostic_log_service.dart';
import 'package:readsanctuary/data/services/revenuecat_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockRevenueCatGateway extends Mock implements RevenueCatGateway {}

class _MockCustomerInfo extends Mock implements CustomerInfo {}

class _MockEntitlementInfos extends Mock implements EntitlementInfos {}

class _MockEntitlementInfo extends Mock implements EntitlementInfo {}

Package _makePackage(
  String id,
  PackageType type,
  String priceString,
) {
  return Package(
    id,
    type,
    StoreProduct(
      'product_$id',
      'ReadSanctuary Pro ($id)',
      'ReadSanctuary Pro',
      9.99,
      priceString,
      'USD',
    ),
    const PresentedOfferingContext('default', null, null),
  );
}

CustomerInfo _customerInfoWithPro(bool active) {
  final info = _MockCustomerInfo();
  final entitlements = _MockEntitlementInfos();
  final ent = _MockEntitlementInfo();
  when(() => info.entitlements).thenReturn(entitlements);
  when(() => entitlements.active).thenReturn(
    active ? {ProUserNotifier.proEntitlementId: ent} : const {},
  );
  return info;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('RevenueCatConfig.resolveApiKey', () {
    test(
        'resolves platform-specific keys and ignores unsupported/placeholder values',
        () {
      expect(
        RevenueCatConfig.resolveApiKey(
          platform: TargetPlatform.android,
          isWeb: false,
          androidKeyOverride: 'goog_live_android',
          iosKeyOverride: 'appl_live_ios',
        ),
        'goog_live_android',
      );
      expect(
        RevenueCatConfig.resolveApiKey(
          platform: TargetPlatform.iOS,
          isWeb: false,
          androidKeyOverride: 'goog_live_android',
          iosKeyOverride: 'appl_live_ios',
        ),
        'appl_live_ios',
      );
      expect(
        RevenueCatConfig.resolveApiKey(
          platform: TargetPlatform.android,
          isWeb: false,
          androidKeyOverride: 'YOUR_ANDROID_KEY',
          sharedKeyOverride: 'goog_fallback',
        ),
        'goog_fallback',
      );
      expect(
        RevenueCatConfig.resolveApiKey(
          platform: TargetPlatform.windows,
          isWeb: false,
          sharedKeyOverride: 'goog_fallback',
        ),
        isNull,
      );
      expect(
        RevenueCatConfig.resolveApiKey(
          platform: TargetPlatform.android,
          isWeb: true,
          androidKeyOverride: 'goog_live_android',
        ),
        isNull,
      );
    });
  });

  group('ProUserNotifier Store Billing & Error Logging', () {
    late _MockRevenueCatGateway gateway;
    late Directory tempDir;
    late DiagnosticLogService logger;

    setUpAll(() {
      registerFallbackValue(
        _makePackage('fallback', PackageType.lifetime, r'$9.99'),
      );
    });

    setUp(() async {
      gateway = _MockRevenueCatGateway();
      tempDir = await Directory.systemTemp.createTemp('readsanctuary_rc_test_');
      logger = DiagnosticLogService(baseDirProvider: () async => tempDir);
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
        'initializes once, fetches and sorts packages (lifetime before annual before monthly)',
        () async {
      final monthly = _makePackage('monthly', PackageType.monthly, r'$1.99');
      final annual = _makePackage('annual', PackageType.annual, r'$4.99');
      final lifetime = _makePackage('lifetime', PackageType.lifetime, r'$9.99');

      when(() => gateway.configure(any())).thenAnswer((_) async {});
      when(() => gateway.addCustomerInfoUpdateListener(any())).thenReturn(null);
      when(() => gateway.getCustomerInfo())
          .thenAnswer((_) async => _customerInfoWithPro(false));
      when(() => gateway.getOfferings()).thenAnswer(
        (_) async => Offerings(
          {
            'default': Offering(
              'default',
              'Default',
              const {},
              [monthly, annual, lifetime],
            ),
          },
          current: Offering(
            'default',
            'Default',
            const {},
            [monthly, annual, lifetime],
          ),
        ),
      );

      final notifier = ProUserNotifier(gateway: gateway, logger: logger);
      await notifier.initialize(apiKey: 'goog_test_key_12345');
      await notifier.initialize(apiKey: 'goog_test_key_12345');

      verify(() => gateway.configure('goog_test_key_12345')).called(1);
      expect(notifier.isStoreConfigured, isTrue);

      final packages = await notifier.fetchAvailablePackages();
      expect(
        packages.map((p) => p.packageType).toList(),
        [PackageType.lifetime, PackageType.annual, PackageType.monthly],
      );
    });

    test('purchases package, handles cancellation, and logs non-cancel errors',
        () async {
      final lifetime = _makePackage('lifetime', PackageType.lifetime, r'$9.99');

      when(() => gateway.configure(any())).thenAnswer((_) async {});
      when(() => gateway.addCustomerInfoUpdateListener(any())).thenReturn(null);
      when(() => gateway.getCustomerInfo())
          .thenAnswer((_) async => _customerInfoWithPro(false));

      final notifier = ProUserNotifier(gateway: gateway, logger: logger);
      await notifier.initialize(apiKey: 'goog_test_key_12345');

      // 1. User cancels purchase
      when(() => gateway.purchasePackage(any())).thenThrow(
        PlatformException(code: '1', message: 'Cancelled'),
      );
      final cancelResult = await notifier.purchasePackageDetailed(lifetime);
      expect(cancelResult.unlocked, isFalse);
      expect(cancelResult.cancelled, isTrue);
      expect(notifier.state, isFalse);

      // 2. Store error gets logged locally
      when(() => gateway.purchasePackage(any())).thenThrow(
        PlatformException(code: '2', message: 'Store problem'),
      );
      final errorResult = await notifier.purchasePackageDetailed(lifetime);
      expect(errorResult.unlocked, isFalse);
      expect(errorResult.cancelled, isFalse);
      final errorLogs = await logger.getEntries(levelFilter: LogSeverity.error);
      expect(errorLogs.length, 1);
      expect(errorLogs.single.source, 'ProUserNotifier');

      // 3. Successful purchase unlocks Pro
      when(() => gateway.purchasePackage(any()))
          .thenAnswer((_) async => _customerInfoWithPro(true));
      final okResult = await notifier.purchasePackageDetailed(lifetime);
      expect(okResult.unlocked, isTrue);
      expect(notifier.state, isTrue);
      expect(notifier.unlockSource, 'revenuecat');
    });

    test(
        'restores purchases cleanly when configured and handles unconfigured builds',
        () async {
      final notifierUnconfigured =
          ProUserNotifier(gateway: gateway, logger: logger);
      final unconfiguredRes =
          await notifierUnconfigured.restorePurchasesDetailed();
      expect(unconfiguredRes.unlocked, isFalse);
      expect(unconfiguredRes.message, contains('unavailable'));

      when(() => gateway.configure(any())).thenAnswer((_) async {});
      when(() => gateway.addCustomerInfoUpdateListener(any())).thenReturn(null);
      when(() => gateway.getCustomerInfo())
          .thenAnswer((_) async => _customerInfoWithPro(false));
      when(() => gateway.restorePurchases())
          .thenAnswer((_) async => _customerInfoWithPro(true));

      final notifier = ProUserNotifier(gateway: gateway, logger: logger);
      await notifier.initialize(apiKey: 'appl_test_key_12345');

      final restoreRes = await notifier.restorePurchasesDetailed();
      expect(restoreRes.unlocked, isTrue);
      expect(notifier.state, isTrue);
    });
  });
}
