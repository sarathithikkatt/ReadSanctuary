import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'offline_voucher_verifier.dart';

/// State notifier managing Pro subscription / lifetime unlock state,
/// persistent SharedPreferences caching, Ed25519 offline voucher verification,
/// and RevenueCat cloud entitlements.
class ProUserNotifier extends StateNotifier<bool> {
  static const String proEntitlementId = 'pro_access';

  // SharedPreferences Keys
  static const String spKeyProUnlocked = 'shelfcraft_is_pro_unlocked';
  static const String spKeyProSource = 'shelfcraft_pro_unlock_source';
  static const String spKeyRedeemedCode = 'shelfcraft_pro_redeemed_code';
  static const String spKeyVoucherExp = 'shelfcraft_pro_voucher_exp';

  final OfflineVoucherVerifier _voucherVerifier;

  String? _unlockSource;
  String? _redeemedCode;

  String? get unlockSource => _unlockSource;
  String? get redeemedCode => _redeemedCode;

  ProUserNotifier({
    bool initialPro = false,
    OfflineVoucherVerifier? voucherVerifier,
  })  : _voucherVerifier = voucherVerifier ?? OfflineVoucherVerifier(),
        super(initialPro) {
    _loadSavedProStatus();
  }

  /// Restores persistent Pro status from SharedPreferences on launch.
  Future<void> _loadSavedProStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isUnlocked = prefs.getBool(spKeyProUnlocked) ?? false;
      if (!isUnlocked) return;

      final savedSource = prefs.getString(spKeyProSource);
      final savedCode = prefs.getString(spKeyRedeemedCode);
      final expSec = prefs.getInt(spKeyVoucherExp);

      if (expSec != null) {
        final nowSec = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
        if (expSec < nowSec) {
          await _persistProStatus(false);
          state = false;
          return;
        }
      }

      _unlockSource ??= savedSource;
      _redeemedCode ??= savedCode;
      state = true;
    } catch (_) {}
  }

  /// Validates and redeems an Ed25519-signed offline voucher token (`RS1.<payload>.<sig>`).
  /// Returns `true` and persists Pro status if valid and unexpired.
  Future<bool> redeemGiftCode(String rawToken) async {
    final payload = await _voucherVerifier.verify(rawToken);
    if (payload == null) return false;

    await _persistProStatus(
      true,
      source: 'ed25519_voucher',
      code: payload.id,
      expSeconds: payload.exp,
    );
    state = true;
    return true;
  }

  /// Alias for [redeemGiftCode].
  Future<bool> redeemVoucher(String rawToken) => redeemGiftCode(rawToken);

  /// Persists Pro status into SharedPreferences.
  Future<void> _persistProStatus(
    bool isPro, {
    String source = 'in_app_purchase',
    String? code,
    int? expSeconds,
  }) async {
    if (isPro) {
      _unlockSource = source;
      _redeemedCode = code;
    } else {
      _unlockSource = null;
      _redeemedCode = null;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(spKeyProUnlocked, isPro);
      if (isPro) {
        await prefs.setString(spKeyProSource, source);
        if (code != null) {
          await prefs.setString(spKeyRedeemedCode, code);
        }
        if (expSeconds != null) {
          await prefs.setInt(spKeyVoucherExp, expSeconds);
        } else {
          await prefs.remove(spKeyVoucherExp);
        }
      } else {
        await prefs.remove(spKeyProSource);
        await prefs.remove(spKeyRedeemedCode);
        await prefs.remove(spKeyVoucherExp);
      }
    } catch (_) {}
  }

  /// Initializes RevenueCat with the platform API key.
  Future<void> initialize({required String apiKey}) async {
    try {
      await Purchases.configure(PurchasesConfiguration(apiKey));
      await checkProStatus();

      Purchases.addCustomerInfoUpdateListener((customerInfo) {
        _updateFromCustomerInfo(customerInfo);
      });
    } catch (_) {}
  }

  /// Checks active entitlements from RevenueCat CustomerInfo.
  Future<bool> checkProStatus() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      return _updateFromCustomerInfo(customerInfo);
    } catch (_) {
      return state;
    }
  }

  /// Applies a RevenueCat [CustomerInfo] update (useful both from listener and unit tests).
  bool applyCustomerInfo(CustomerInfo customerInfo) =>
      _updateFromCustomerInfo(customerInfo);

  /// Purchases a selected offering package via RevenueCat.
  Future<bool> purchasePackage(Package package) async {
    try {
      final purchaseResult =
          await Purchases.purchase(PurchaseParams.package(package));
      return _updateFromCustomerInfo(purchaseResult.customerInfo);
    } on PlatformException catch (e) {
      final errorCode = PurchasesErrorHelper.getErrorCode(e);
      if (errorCode != PurchasesErrorCode.purchaseCancelledError) {
        // Log or handle error
      }
      return state;
    } catch (_) {
      return state;
    }
  }

  /// Restores previous App Store / Google Play purchases.
  Future<bool> restorePurchases() async {
    try {
      final customerInfo = await Purchases.restorePurchases();
      return _updateFromCustomerInfo(customerInfo);
    } catch (_) {
      return state;
    }
  }

  /// Debug or test override to toggle Pro status with persistence.
  Future<void> setDebugProOverride(
    bool isPro, {
    String source = 'debug_override',
  }) async {
    await _persistProStatus(isPro, source: source);
    state = isPro;
  }

  /// Completely resets Pro status back to free tier.
  Future<void> resetProStatus() async {
    await _persistProStatus(false);
    state = false;
  }

  bool _updateFromCustomerInfo(CustomerInfo customerInfo) {
    final hasPro =
        customerInfo.entitlements.active.containsKey(proEntitlementId);
    if (hasPro) {
      _persistProStatus(true, source: 'revenuecat');
      state = true;
      return true;
    }
    // If not in RevenueCat, preserve valid verified voucher unlock if present
    return state;
  }
}

final isProUserProvider = StateNotifierProvider<ProUserNotifier, bool>((ref) {
  return ProUserNotifier();
});

/// Helper defining non-hostile free vs Pro feature gating rules.
class ProFeatureGate {
  /// Default background wall themes included free.
  static const freeWallThemes = {
    'warm_cream',
    'classic_white',
    'soft_sage',
    'misty_grey',
    'warm_terracotta',
    'cozy_linen',
    'botanical',
    'light_grey',
  };

  /// Default shelf props included free (almost the entire collection is free).
  static const freeProps = {
    'gap',
    'bookend_brass',
    'plant_monstera',
    'plant_succulent',
    'candle_amber',
    'cup_coffee',
    'cat_sleeping',
    'reading_glasses',
    'globe_antique',
    'quill_inkpot',
    'crystal_prism',
  };

  /// Soundscape track IDs included free (Gentle Rain).
  static const freeSoundscapes = {
    'rain',
  };

  /// Shelf lighting overlay IDs included free (Natural Daylight / none).
  static const freeShelfLightings = {
    'none',
  };

  /// Wrap-Up Card theme IDs included free (Classic Cream).
  static const freeWrapUpThemes = {
    'classic_cream',
    'classicCream',
  };

  /// Checks if a wall background theme requires Pro membership.
  static bool requiresProForWallTheme(String wallThemeId, bool isProUser) {
    if (isProUser) return false;
    return !freeWallThemes.contains(wallThemeId);
  }

  /// Checks if a decorative prop requires Pro membership.
  /// All user-created custom props are 100% free!
  static bool requiresProForProp(String propId, bool isProUser) {
    if (propId.startsWith('custom_') || propId.startsWith('custom:')) {
      return false;
    }
    if (isProUser) return false;
    return !freeProps.contains(propId);
  }

  /// Checks if an ambient reading soundscape track requires Pro membership.
  static bool requiresProForSoundscape(String soundscapeId, bool isProUser) {
    if (isProUser) return false;
    return !freeSoundscapes.contains(soundscapeId);
  }

  /// Checks if a shelf lighting overlay requires Pro membership.
  static bool requiresProForShelfLighting(String lightingId, bool isProUser) {
    if (isProUser) return false;
    return !freeShelfLightings.contains(lightingId);
  }

  /// Checks if a Monthly/Yearly Wrap-Up theme requires Pro membership.
  static bool requiresProForWrapUpTheme(String themeId, bool isProUser) {
    if (isProUser) return false;
    return !freeWrapUpThemes.contains(themeId);
  }

  /// Google Drive cloud backup is a Pro feature.
  /// (Local .zip, .rsbk and CSV export/import remain 100% free for everyone).
  static bool canUseGoogleDriveSync(bool isProUser) {
    return isProUser;
  }
}
