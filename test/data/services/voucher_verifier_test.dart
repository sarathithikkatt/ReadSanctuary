import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/services/offline_voucher_verifier.dart';

void main() {
  late Ed25519 algo;
  late SimpleKeyPair testKeyPair;
  late SimpleKeyPair wrongKeyPair;
  late OfflineVoucherVerifier verifier;
  late DateTime fixedNow;

  setUp(() async {
    algo = Ed25519();
    testKeyPair = await algo.newKeyPair();
    wrongKeyPair = await algo.newKeyPair();
    final pubKey = await testKeyPair.extractPublicKey();
    fixedNow = DateTime.utc(2027, 6, 1, 12, 0, 0);

    verifier = OfflineVoucherVerifier(
      publicKeyBytes: pubKey.bytes,
      clock: () => fixedNow,
      algorithm: algo,
    );
  });

  group('OfflineVoucherVerifier (Ed25519) Tests', () {
    test(
        'accepts valid signed lifetime and future-dated vouchers and returns VoucherPayload',
        () async {
      final lifetimeToken = await OfflineVoucherVerifier.signPayload(
        const VoucherPayload(
          id: 'club-grant-01',
          tier: 'pro',
          note: 'Book Club Lifetime',
        ),
        testKeyPair,
        algorithm: algo,
      );

      final decodedLifetime = await verifier.verify(lifetimeToken);
      expect(decodedLifetime, isNotNull);
      expect(decodedLifetime!.id, 'club-grant-01');
      expect(decodedLifetime.tier, 'pro');
      expect(decodedLifetime.exp, isNull);
      expect(decodedLifetime.note, 'Book Club Lifetime');

      final futureExp =
          fixedNow.add(const Duration(days: 30)).millisecondsSinceEpoch ~/ 1000;
      final timedToken = await OfflineVoucherVerifier.signPayload(
        VoucherPayload(id: 'pass-30d', tier: 'pro', exp: futureExp),
        testKeyPair,
        algorithm: algo,
      );

      final decodedTimed = await verifier.verify(timedToken);
      expect(decodedTimed, isNotNull);
      expect(decodedTimed!.exp, futureExp);
    });

    test('rejects tampered payloads', () async {
      final token = await OfflineVoucherVerifier.signPayload(
        const VoucherPayload(id: 'v-1', tier: 'pro'),
        testKeyPair,
        algorithm: algo,
      );

      final parts = token.split('.');
      final forgedPayload = base64UrlEncode(
        utf8.encode(jsonEncode({'id': 'v-999', 'tier': 'pro'})),
      ).replaceAll('=', '');
      final tampered = '${parts[0]}.$forgedPayload.${parts[2]}';

      expect(await verifier.verify(tampered), isNull);
    });

    test('rejects tokens signed with wrong private key or corrupted signatures',
        () async {
      final wrongKeyToken = await OfflineVoucherVerifier.signPayload(
        const VoucherPayload(id: 'v-wrong', tier: 'pro'),
        wrongKeyPair,
        algorithm: algo,
      );
      expect(await verifier.verify(wrongKeyToken), isNull);

      final validToken = await OfflineVoucherVerifier.signPayload(
        const VoucherPayload(id: 'v-corrupt', tier: 'pro'),
        testKeyPair,
        algorithm: algo,
      );
      final parts = validToken.split('.');
      final flippedFirst = parts[2][0] == 'A' ? 'B' : 'A';
      final badSig = '$flippedFirst${parts[2].substring(1)}';
      expect(await verifier.verify('${parts[0]}.${parts[1]}.$badSig'), isNull);
    });

    test('rejects malformed strings and legacy hardcoded promo patterns',
        () async {
      for (final bad in [
        '',
        'GIFT-READSANCTUARY',
        'GIFT-123456',
        'PRO-LIFETIME',
        'RS1.onlytwo',
        'RS2.abc.def',
        'RS1.!!!.???',
      ]) {
        expect(await verifier.verify(bad), isNull, reason: 'Failed for "$bad"');
      }
    });

    test('rejects expired timestamps (exp < now)', () async {
      final expiredSec = fixedNow
              .subtract(const Duration(seconds: 1))
              .millisecondsSinceEpoch ~/
          1000;
      final expiredToken = await OfflineVoucherVerifier.signPayload(
        VoucherPayload(id: 'expired-1', tier: 'pro', exp: expiredSec),
        testKeyPair,
        algorithm: algo,
      );

      expect(await verifier.verify(expiredToken), isNull);
    });
  });
}
