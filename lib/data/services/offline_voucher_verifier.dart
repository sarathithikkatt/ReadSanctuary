import 'dart:convert';

import 'package:cryptography/cryptography.dart';

/// Decoded payload of a cryptographically verified ReadSanctuary Pro voucher.
class VoucherPayload {
  final String id;
  final String tier;
  final int? exp; // Unix epoch seconds expiration; null = lifetime
  final String? note;

  const VoucherPayload({
    required this.id,
    required this.tier,
    this.exp,
    this.note,
  });

  bool isExpiredAt(DateTime now) {
    if (exp == null) return false;
    final nowSec = now.toUtc().millisecondsSinceEpoch ~/ 1000;
    return exp! < nowSec;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'tier': tier,
        if (exp != null) 'exp': exp,
        if (note != null) 'note': note,
      };

  factory VoucherPayload.fromJson(Map<String, dynamic> json) {
    final rawExp = json['exp'];
    return VoucherPayload(
      id: json['id']?.toString() ?? '',
      tier: json['tier']?.toString() ?? '',
      exp: rawExp is num ? rawExp.toInt() : null,
      note: json['note']?.toString(),
    );
  }
}

/// Offline Ed25519 signature verifier for `RS1.<payload>.<signature>` voucher tokens.
///
/// Only the Ed25519 public key is shipped in the application bundle; private signing
/// keys remain strictly offline in the operator CLI (`tool/voucher_cli.dart`).
class OfflineVoucherVerifier {
  /// Default production Ed25519 public key (base64-encoded 32 bytes).
  static const String defaultPublicKeyBase64 =
      '8bf6HpCdzDZ0PbMq8Me/NL/2LAKwvZnbMFnQm88mfK8=';

  final Ed25519 _algorithm;
  final SimplePublicKey _publicKey;
  final DateTime Function() _clock;

  OfflineVoucherVerifier({
    List<int>? publicKeyBytes,
    String? publicKeyBase64,
    DateTime Function()? clock,
    Ed25519? algorithm,
  })  : _algorithm = algorithm ?? Ed25519(),
        _clock = clock ?? DateTime.now,
        _publicKey = SimplePublicKey(
          publicKeyBytes ??
              base64Decode(publicKeyBase64 ?? defaultPublicKeyBase64),
          type: KeyPairType.ed25519,
        );

  /// Verifies [rawToken] against the configured Ed25519 public key and expiration clock.
  /// Returns a [VoucherPayload] when authentic and unexpired; returns `null` otherwise.
  Future<VoucherPayload?> verify(String rawToken) async {
    final trimmed = rawToken.trim();
    if (trimmed.isEmpty) return null;

    final parts = trimmed.split('.');
    if (parts.length != 3 || parts[0] != 'RS1') return null;

    final payloadPart = parts[1];
    final sigPart = parts[2];
    if (payloadPart.isEmpty || sigPart.isEmpty) return null;

    try {
      final payloadBytes = _decodeBase64Url(payloadPart);
      final sigBytes = _decodeBase64Url(sigPart);
      if (sigBytes.length != 64) return null;

      final messageBytes = utf8.encode('${parts[0]}.$payloadPart');
      final isValid = await _algorithm.verify(
        messageBytes,
        signature: Signature(sigBytes, publicKey: _publicKey),
      );
      if (!isValid) return null;

      final decoded = jsonDecode(utf8.decode(payloadBytes));
      if (decoded is! Map<String, dynamic>) return null;

      final payload = VoucherPayload.fromJson(decoded);
      if (payload.id.trim().isEmpty || payload.tier.trim().isEmpty) {
        return null;
      }
      if (payload.isExpiredAt(_clock())) {
        return null;
      }

      return payload;
    } catch (_) {
      return null;
    }
  }

  /// Signs a [VoucherPayload] using [keyPair] into an `RS1.<payload>.<signature>` token.
  static Future<String> signPayload(
    VoucherPayload payload,
    KeyPair keyPair, {
    Ed25519? algorithm,
  }) async {
    final algo = algorithm ?? Ed25519();
    final payloadB64 =
        _encodeBase64UrlNoPad(utf8.encode(jsonEncode(payload.toJson())));
    final signingInput = 'RS1.$payloadB64';
    final sig = await algo.sign(utf8.encode(signingInput), keyPair: keyPair);
    final sigB64 = _encodeBase64UrlNoPad(sig.bytes);
    return '$signingInput.$sigB64';
  }

  static String _encodeBase64UrlNoPad(List<int> bytes) {
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  static List<int> _decodeBase64Url(String input) {
    final mod = input.length % 4;
    final padded = mod == 0 ? input : '$input${'=' * (4 - mod)}';
    return base64Url.decode(padded);
  }
}
