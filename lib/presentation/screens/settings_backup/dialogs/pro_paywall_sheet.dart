import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../../data/services/revenuecat_service.dart';
import 'gift_redeem_dialog.dart';

/// Modal bottom sheet displaying the Pro upgrade paywall with store offerings,
/// purchase restoration, and offline voucher redemption.
class ProPaywallSheet extends ConsumerStatefulWidget {
  final String featureName;
  final bool? debugModeOverride;

  const ProPaywallSheet({
    super.key,
    required this.featureName,
    this.debugModeOverride,
  });

  static void show(
    BuildContext context,
    String featureName, {
    bool? debugModeOverride,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (_) => ProPaywallSheet(
        featureName: featureName,
        debugModeOverride: debugModeOverride,
      ),
    );
  }

  @override
  ConsumerState<ProPaywallSheet> createState() => _ProPaywallSheetState();
}

class _ProPaywallSheetState extends ConsumerState<ProPaywallSheet> {
  List<Package> _packages = const [];
  Package? _selectedPackage;
  bool _isLoadingOfferings = false;
  bool _isProcessing = false;

  bool get _isDebugEnabled => widget.debugModeOverride ?? kDebugMode;

  @override
  void initState() {
    super.initState();
    _loadOfferings();
  }

  Future<void> _loadOfferings() async {
    final notifier = ref.read(isProUserProvider.notifier);
    if (!notifier.isStoreConfigured) return;

    setState(() => _isLoadingOfferings = true);
    final packages = await notifier.fetchAvailablePackages();
    if (!mounted) return;
    setState(() {
      _packages = packages;
      _selectedPackage = packages.isNotEmpty ? packages.first : null;
      _isLoadingOfferings = false;
    });
  }

  String _packageTitle(Package pkg) {
    switch (pkg.packageType) {
      case PackageType.lifetime:
        return 'Lifetime Pro Unlock';
      case PackageType.annual:
        return 'Annual Supporter Pass';
      case PackageType.monthly:
        return 'Monthly Supporter Pass';
      case PackageType.sixMonth:
        return '6-Month Supporter Pass';
      case PackageType.threeMonth:
        return '3-Month Supporter Pass';
      case PackageType.twoMonth:
        return '2-Month Supporter Pass';
      case PackageType.weekly:
        return 'Weekly Supporter Pass';
      case PackageType.custom:
      case PackageType.unknown:
        return pkg.storeProduct.title;
    }
  }

  Future<void> _handlePrimaryPurchase() async {
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(isProUserProvider.notifier);

    if (_selectedPackage != null) {
      setState(() => _isProcessing = true);
      final result = await notifier.purchasePackageDetailed(_selectedPackage!);
      if (!mounted) return;
      setState(() => _isProcessing = false);

      if (result.unlocked) {
        Navigator.of(context).pop();
        messenger.showSnackBar(
          SnackBar(content: Text(result.message)),
        );
      } else if (!result.cancelled) {
        messenger.showSnackBar(
          SnackBar(content: Text(result.message)),
        );
      }
      return;
    }

    if (_isDebugEnabled) {
      setState(() => _isProcessing = true);
      await notifier.setDebugProOverride(
        true,
        source: 'debug_purchase',
      );
      if (!mounted) return;
      setState(() => _isProcessing = false);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Pro unlocked! Thank you for supporting ReadSanctuary! 🌟',
          ),
        ),
      );
      return;
    }

    // Release build without loaded offerings: attempt store restore
    await _handleRestorePurchases();
  }

  Future<void> _handleRestorePurchases() async {
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(isProUserProvider.notifier);

    setState(() => _isProcessing = true);
    final result = await notifier.restorePurchasesDetailed();
    if (!mounted) return;
    setState(() => _isProcessing = false);

    if (result.unlocked) {
      Navigator.of(context).pop();
    }
    messenger.showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedPackage;
    final String primaryLabel;
    if (selected != null) {
      primaryLabel = 'Unlock Pro (${selected.storeProduct.priceString})';
    } else if (_isDebugEnabled) {
      primaryLabel = r'Unlock Lifetime Pro ($9.99)';
    } else {
      primaryLabel = 'Restore Store Purchases';
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.star, size: 48, color: Colors.amber),
            ),
            const SizedBox(height: 12),
            Text(
              'Unlock ReadSanctuary Pro',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.featureName} is a Pro feature.\nSupport independent local-first software with a fair, low one-time lifetime unlock or annual pass.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13.5),
            ),
            const SizedBox(height: 16),

            // Feature list preview
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildFeatureRow(Icons.cloud_sync_outlined,
                      'Automated Google Drive Sync & Media Diffing'),
                  const SizedBox(height: 8),
                  _buildFeatureRow(Icons.lightbulb_outline,
                      'Warm Shelf Lighting & Dark Wall Themes'),
                  const SizedBox(height: 8),
                  _buildFeatureRow(Icons.music_note_outlined,
                      'Cozy Ambient Soundscapes & Wrap-Up Themes'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (_isLoadingOfferings)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              )
            else if (_packages.isNotEmpty) ...[
              for (final pkg in _packages)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _isProcessing
                        ? null
                        : () => setState(() => _selectedPackage = pkg),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedPackage == pkg
                              ? const Color(0xFF6B1D2F)
                              : Colors.grey.shade300,
                          width: _selectedPackage == pkg ? 2 : 1,
                        ),
                        color: _selectedPackage == pkg
                            ? const Color(0xFF6B1D2F).withOpacity(0.06)
                            : Colors.white,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _selectedPackage == pkg
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: _selectedPackage == pkg
                                ? const Color(0xFF6B1D2F)
                                : Colors.grey.shade600,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _packageTitle(pkg),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Text(
                            pkg.storeProduct.priceString,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF6B1D2F),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
            ] else if (!_isDebugEnabled) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Store offerings are unavailable in this build or while offline. You can restore an existing purchase or redeem a signed voucher.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ),
            ],

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B1D2F),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isProcessing ? null : _handlePrimaryPurchase,
              child: _isProcessing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      primaryLabel,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Roboto',
                      ),
                    ),
            ),
            const SizedBox(height: 10),

            // Gift Redemption Option
            OutlinedButton.icon(
              icon: const Icon(Icons.card_giftcard,
                  size: 18, color: Colors.amber),
              label: const Text(
                'Have a Gift Code? Redeem Here',
                style: TextStyle(fontFamily: 'Roboto'),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 44),
                foregroundColor: Colors.amber.shade900,
                side: BorderSide(color: Colors.amber.shade300),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isProcessing
                  ? null
                  : () async {
                      final navigator = Navigator.of(context);
                      final hostContext = navigator.context;
                      navigator.pop();
                      if (hostContext.mounted) {
                        await GiftRedeemDialog.show(hostContext);
                      }
                    },
            ),

            if (selected != null) ...[
              const SizedBox(height: 4),
              TextButton(
                onPressed: _isProcessing ? null : _handleRestorePurchases,
                child: const Text('Restore Previous Purchase'),
              ),
            ] else
              const SizedBox(height: 4),

            TextButton(
              onPressed:
                  _isProcessing ? null : () => Navigator.of(context).pop(),
              child: const Text('Maybe Later'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.amber.shade800),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
        const Icon(Icons.check, size: 16, color: Colors.green),
      ],
    );
  }
}
