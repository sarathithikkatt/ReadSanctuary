import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/services/revenuecat_service.dart';

/// Modal dialog for redeeming promotional vouchers or gift keys to unlock Pro features.
class GiftRedeemDialog extends ConsumerStatefulWidget {
  const GiftRedeemDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => const GiftRedeemDialog(),
    );
  }

  @override
  ConsumerState<GiftRedeemDialog> createState() => _GiftRedeemDialogState();
}

class _GiftRedeemDialogState extends ConsumerState<GiftRedeemDialog> {
  final TextEditingController _codeCtrl = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleRedeem() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) {
      setState(() => _errorMessage = 'Please enter a gift code.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final success =
        await ref.read(isProUserProvider.notifier).redeemGiftCode(code);

    if (!mounted) return;

    if (success) {
      HapticFeedback.heavyImpact();
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.amber,
          content: Text(
            '🎉 Gift Code Accepted! ReadSanctuary Pro is now unlocked for life!',
            style:
                TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
          ),
          duration: Duration(seconds: 4),
        ),
      );
    } else {
      HapticFeedback.vibrate();
      setState(() {
        _isSubmitting = false;
        _errorMessage =
            'Invalid, tampered, or expired voucher token. Please check and try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child:
                const Icon(Icons.card_giftcard, color: Colors.amber, size: 28),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Redeem Voucher',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Have a signed ReadSanctuary Pro voucher token from a book club, gift pass, or supporter grant? Paste it below to unlock Pro offline.',
              style: TextStyle(
                  fontSize: 13.5, color: Colors.grey.shade700, height: 1.4),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _codeCtrl,
              textCapitalization: TextCapitalization.none,
              autocorrect: false,
              enableSuggestions: false,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Signed Voucher Token',
                hintText: 'RS1.<payload>.<signature>',
                prefixIcon: const Icon(Icons.vpn_key_outlined),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                errorText: _errorMessage,
              ),
              onSubmitted: (_) => _handleRedeem(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed:
              _isSubmitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6B1D2F),
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: _isSubmitting ? null : _handleRedeem,
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : const Text('Unlock Pro'),
        ),
      ],
    );
  }
}
