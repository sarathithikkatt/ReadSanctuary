import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'diagnostic_log_service.dart';
import 'offline_voucher_verifier.dart';

/// Resolves platform-specific RevenueCat public SDK keys supplied at build time via `--dart-define`.
class RevenueCatConfig {
  static const String androidApiKey =
      String.fromEnvironment('REVENUECAT_ANDROID_KEY');
  static const String iosApiKey = String.fromEnvironment('REVENUECAT_IOS_KEY');
  static const String macosApiKey =
      String.fromEnvironment('REVENUECAT_MACOS_KEY');
  static const String sharedApiKey =
      String.fromEnvironment('REVENUECAT_API_KEY');

  /// Resolves the RevenueCat public SDK key for [platform] (or [defaultTargetPlatform]),
  /// returning `null` when running on unsupported desktop/web targets or when unconfigured.
  static String? resolveApiKey({
    TargetPlatform? platform,
    bool? isWeb,
    String? androidKeyOverride,
    String? iosKeyOverride,
    String? macosKeyOverride,
    String? sharedKeyOverride,
  }) {
    if (isWeb ?? kIsWeb) return null;

    final target = platform ?? defaultTargetPlatform;
    final shared = _normalizeKey(sharedKeyOverride ?? sharedApiKey);

    switch (target) {
      case TargetPlatform.android:
        return _normalizeKey(androidKeyOverride ?? androidApiKey) ?? shared;
      case TargetPlatform.iOS:
        return _normalizeKey(iosKeyOverride ?? iosApiKey) ?? shared;
      case TargetPlatform.macOS:
        return _normalizeKey(macosKeyOverride ?? macosApiKey) ?? shared;
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return null;
    }
  }

  static bool get isConfiguredForCurrentPlatform => resolveApiKey() != null;

  static String? _normalizeKey(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final upper = trimmed.toUpperCase();
    if (upper.startsWith('YOUR_') ||
        upper.startsWith('REPLACE_') ||
        upper == 'PLACEHOLDER') {
      return null;
    }
    return trimmed;
  }
}

/// Outcome returned by live purchase and restore operations.
class ProActionResult {
  final bool unlocked;
  final bool cancelled;
  final String message;

  const ProActionResult({
    required this.unlocked,
    this.cancelled = false,
    required this.message,
  });
}

/// Abstraction over `purchases_flutter`'s static [Purchases] SDK for unit testing.
abstract class RevenueCatGateway {
  Future<void> configure(String apiKey);
  void addCustomerInfoUpdateListener(CustomerInfoUpdateListener listener);
  Future<CustomerInfo> getCustomerInfo();
  Future<Offerings> getOfferings();
  Future<CustomerInfo> purchasePackage(Package package);
  Future<CustomerInfo> restorePurchases();
}

class _DefaultRevenueCatGateway implements RevenueCatGateway {
  const _DefaultRevenueCatGateway();

  @override
  Future<void> configure(String apiKey) =>
      Purchases.configure(PurchasesConfiguration(apiKey));

  @override
  void addCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) =>
      Purchases.addCustomerInfoUpdateListener(listener);

  @override
  Future<CustomerInfo> getCustomerInfo() => Purchases.getCustomerInfo();

  @override
  Future<Offerings> getOfferings() => Purchases.getOfferings();

  @override
  Future<CustomerInfo> purchasePackage(Package package) async {
    final result = await Purchases.purchase(PurchaseParams.package(package));
    return result.customerInfo;
  }

  @override
  Future<CustomerInfo> restorePurchases() => Purchases.restorePurchases();
}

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
  final RevenueCatGateway _gateway;
  final DiagnosticLogService? _logger;

  String? _unlockSource;
  String? _redeemedCode;
  bool _isConfigured = false;
  bool _listenerRegistered = false;

  String? get unlockSource => _unlockSource;
  String? get redeemedCode => _redeemedCode;
  bool get isStoreConfigured => _isConfigured;

  ProUserNotifier({
    bool initialPro = false,
    OfflineVoucherVerifier? voucherVerifier,
    RevenueCatGateway? gateway,
    DiagnosticLogService? logger,
  })  : _voucherVerifier = voucherVerifier ?? OfflineVoucherVerifier(),
        _gateway = gateway ?? const _DefaultRevenueCatGateway(),
        _logger = logger,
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
    } catch (e, st) {
      _logger?.warning(
        'ProUserNotifier',
        'Failed loading saved Pro status',
        error: e,
        stackTrace: st,
      );
    }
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
    _logger?.info(
        'ProUserNotifier', 'Redeemed offline Pro voucher ${payload.id}');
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
    } catch (e, st) {
      _logger?.warning(
        'ProUserNotifier',
        'Failed persisting Pro status',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Initializes RevenueCat using `--dart-define` platform API keys if present.
  Future<bool> initializeFromEnvironment({
    TargetPlatform? platform,
    bool? isWeb,
  }) async {
    final key = RevenueCatConfig.resolveApiKey(
      platform: platform,
      isWeb: isWeb,
    );
    if (key == null) return false;
    await initialize(apiKey: key);
    return _isConfigured;
  }

  /// Initializes RevenueCat with the platform API key.
  Future<void> initialize({required String apiKey}) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty || _isConfigured) return;

    try {
      await _gateway.configure(trimmed);
      _isConfigured = true;
      if (!_listenerRegistered) {
        _gateway.addCustomerInfoUpdateListener(_updateFromCustomerInfo);
        _listenerRegistered = true;
      }
      await checkProStatus();
    } catch (e, st) {
      _isConfigured = false;
      _logger?.error(
        'ProUserNotifier',
        'RevenueCat initialization failed',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Checks active entitlements from RevenueCat CustomerInfo.
  Future<bool> checkProStatus() async {
    if (!_isConfigured) return state;
    try {
      final customerInfo = await _gateway.getCustomerInfo();
      return _updateFromCustomerInfo(customerInfo);
    } catch (e, st) {
      _logger?.warning(
        'ProUserNotifier',
        'Failed checking RevenueCat entitlement status',
        error: e,
        stackTrace: st,
      );
      return state;
    }
  }

  /// Fetches available packages from RevenueCat's current offering,
  /// prioritizing Lifetime -> Annual -> Monthly -> others.
  Future<List<Package>> fetchAvailablePackages() async {
    if (!_isConfigured) return const [];
    try {
      final offerings = await _gateway.getOfferings();
      final packages = List<Package>.from(
        offerings.current?.availablePackages ?? const <Package>[],
      );
      packages.sort((a, b) => _packagePriority(a.packageType)
          .compareTo(_packagePriority(b.packageType)));
      return packages;
    } catch (e, st) {
      _logger?.warning(
        'ProUserNotifier',
        'Failed loading store offerings',
        error: e,
        stackTrace: st,
      );
      return const [];
    }
  }

  static int _packagePriority(PackageType type) {
    switch (type) {
      case PackageType.lifetime:
        return 0;
      case PackageType.annual:
        return 1;
      case PackageType.sixMonth:
        return 2;
      case PackageType.threeMonth:
        return 3;
      case PackageType.twoMonth:
        return 4;
      case PackageType.monthly:
        return 5;
      case PackageType.weekly:
        return 6;
      case PackageType.custom:
      case PackageType.unknown:
        return 7;
    }
  }

  /// Applies a RevenueCat [CustomerInfo] update (useful both from listener and unit tests).
  bool applyCustomerInfo(CustomerInfo customerInfo) =>
      _updateFromCustomerInfo(customerInfo);

  /// Purchases a selected offering package via RevenueCat with structured feedback.
  Future<ProActionResult> purchasePackageDetailed(Package package) async {
    if (!_isConfigured) {
      return const ProActionResult(
        unlocked: false,
        message: 'Store billing is not configured in this build.',
      );
    }

    try {
      final customerInfo = await _gateway.purchasePackage(package);
      final unlocked = _updateFromCustomerInfo(customerInfo);
      return ProActionResult(
        unlocked: unlocked,
        message: unlocked
            ? 'Pro unlocked! Thank you for supporting ReadSanctuary!'
            : 'Purchase completed, awaiting store entitlement confirmation.',
      );
    } on PlatformException catch (e, st) {
      final errorCode = PurchasesErrorHelper.getErrorCode(e);
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        return const ProActionResult(
          unlocked: false,
          cancelled: true,
          message: 'Purchase cancelled.',
        );
      }
      _logger?.error(
        'ProUserNotifier',
        'Store purchase failed (${errorCode.name})',
        error: e,
        stackTrace: st,
      );
      return ProActionResult(
        unlocked: state,
        message: 'Purchase failed (${errorCode.name}). Please try again.',
      );
    } catch (e, st) {
      _logger?.error(
        'ProUserNotifier',
        'Unexpected purchase error',
        error: e,
        stackTrace: st,
      );
      return ProActionResult(
        unlocked: state,
        message: 'Unable to complete purchase right now.',
      );
    }
  }

  /// Purchases a selected offering package via RevenueCat.
  Future<bool> purchasePackage(Package package) async {
    final res = await purchasePackageDetailed(package);
    return res.unlocked;
  }

  /// Restores previous App Store / Google Play purchases with structured feedback.
  Future<ProActionResult> restorePurchasesDetailed() async {
    if (!_isConfigured) {
      return ProActionResult(
        unlocked: state,
        message: state
            ? 'Pro is active on this device.'
            : 'Store billing unavailable in this build. Use a signed voucher or store build.',
      );
    }

    try {
      final customerInfo = await _gateway.restorePurchases();
      final unlocked = _updateFromCustomerInfo(customerInfo);
      return ProActionResult(
        unlocked: unlocked,
        message: unlocked
            ? 'Pro entitlement restored!'
            : 'No active Pro purchase found for this store account.',
      );
    } catch (e, st) {
      _logger?.error(
        'ProUserNotifier',
        'Restore purchases failed',
        error: e,
        stackTrace: st,
      );
      return ProActionResult(
        unlocked: state,
        message: 'Could not restore store purchases. Check your connection.',
      );
    }
  }

  /// Restores previous App Store / Google Play purchases.
  Future<bool> restorePurchases() async {
    final res = await restorePurchasesDetailed();
    return res.unlocked;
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
  return ProUserNotifier(
    logger: ref.watch(diagnosticLogServiceProvider),
  );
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
