import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:readsanctuary/data/services/offline_voucher_verifier.dart';
import 'package:readsanctuary/data/services/revenuecat_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockCustomerInfo extends Mock implements CustomerInfo {}

class _MockEntitlementInfos extends Mock implements EntitlementInfos {}

class _MockEntitlementInfo extends Mock implements EntitlementInfo {}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ProFeatureGate Soundscapes, Shelf Lighting, and Wrap-Up Themes Tests', () {
    test('blocks Pro perks for free users while allowing free defaults', () {
      const isPro = false;

      // Soundscapes: rain is free, others Pro
      expect(ProFeatureGate.requiresProForSoundscape('rain', isPro), isFalse);
      expect(
          ProFeatureGate.requiresProForSoundscape('fireplace', isPro), isTrue);
      expect(ProFeatureGate.requiresProForSoundscape('library', isPro), isTrue);
      expect(ProFeatureGate.requiresProForSoundscape('forest_wind', isPro),
          isTrue);

      // Shelf Lighting: none is free, overlays Pro
      expect(
          ProFeatureGate.requiresProForShelfLighting('none', isPro), isFalse);
      expect(
          ProFeatureGate.requiresProForShelfLighting('warm_sconce', isPro),
          isTrue);
      expect(
          ProFeatureGate.requiresProForShelfLighting('fairy_lights', isPro),
          isTrue);
      expect(ProFeatureGate.requiresProForShelfLighting('moonlight', isPro),
          isTrue);

      // Wrap-Up Themes: classic_cream is free, midnight_academia & gilded_library Pro
      expect(
          ProFeatureGate.requiresProForWrapUpTheme('classic_cream', isPro),
          isFalse);
      expect(
          ProFeatureGate.requiresProForWrapUpTheme('midnight_academia', isPro),
          isTrue);
      expect(
          ProFeatureGate.requiresProForWrapUpTheme('gilded_library', isPro),
          isTrue);
    });

    test('unlocks all Pro perks when ProUserNotifier holds a verified RevenueCat entitlement', () {
      final notifier = ProUserNotifier();
      expect(notifier.state, isFalse);

      final mockCustomerInfo = _MockCustomerInfo();
      final mockEntitlements = _MockEntitlementInfos();
      final mockProEntitlement = _MockEntitlementInfo();

      when(() => mockCustomerInfo.entitlements).thenReturn(mockEntitlements);
      when(() => mockEntitlements.active)
          .thenReturn({ProUserNotifier.proEntitlementId: mockProEntitlement});

      final unlocked = notifier.applyCustomerInfo(mockCustomerInfo);
      expect(unlocked, isTrue);
      expect(notifier.state, isTrue);
      expect(notifier.unlockSource, 'revenuecat');

      expect(
        ProFeatureGate.requiresProForSoundscape('fireplace', notifier.state),
        isFalse,
      );
      expect(
        ProFeatureGate.requiresProForShelfLighting(
            'warm_sconce', notifier.state),
        isFalse,
      );
      expect(
        ProFeatureGate.requiresProForWrapUpTheme(
            'midnight_academia', notifier.state),
        isFalse,
      );
    });

    test('unlocks all Pro perks when ProUserNotifier redeems a verified Ed25519 voucher', () async {
      final algo = Ed25519();
      final keyPair = await algo.newKeyPair();
      final pubKey = await keyPair.extractPublicKey();
      final verifier = OfflineVoucherVerifier(publicKeyBytes: pubKey.bytes);
      final token = await OfflineVoucherVerifier.signPayload(
        const VoucherPayload(id: 'club-pro-2026', tier: 'pro'),
        keyPair,
      );

      final notifier = ProUserNotifier(voucherVerifier: verifier);
      expect(notifier.state, isFalse);

      final redeemed = await notifier.redeemVoucher(token);
      expect(redeemed, isTrue);
      expect(notifier.state, isTrue);
      expect(notifier.unlockSource, 'ed25519_voucher');

      expect(
        ProFeatureGate.requiresProForSoundscape('library', notifier.state),
        isFalse,
      );
      expect(
        ProFeatureGate.requiresProForShelfLighting(
            'fairy_lights', notifier.state),
        isFalse,
      );
      expect(
        ProFeatureGate.requiresProForWrapUpTheme(
            'gilded_library', notifier.state),
        isFalse,
      );
    });
  });
}
