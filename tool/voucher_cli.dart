import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';

/// Local CLI for generating Ed25519 voucher keypairs, signing vouchers, and verifying tokens.
///
/// Usage:
///   dart run tool/voucher_cli.dart keygen
///   dart run tool/voucher_cli.dart sign --private-key <b64_seed> --id <id> [--tier pro] [--days 365] [--note "..."]
///   dart run tool/voucher_cli.dart verify --public-key <b64_pub> <token>
Future<void> main(List<String> args) async {
  if (args.isEmpty || args.first == '--help' || args.first == '-h') {
    _printUsage();
    return;
  }

  final command = args.first;
  final algo = Ed25519();

  switch (command) {
    case 'keygen':
      final keyPair = await algo.newKeyPair();
      final extracted = await keyPair.extract();
      final pub = await keyPair.extractPublicKey();
      stdout.writeln('Ed25519 Public Key (embed ONLY this in app):');
      stdout.writeln(base64Encode(pub.bytes));
      stdout.writeln('');
      stdout.writeln('Ed25519 Private Seed (KEEP SECRET OFFLINE):');
      stdout.writeln(base64Encode(extracted.bytes));
      break;

    case 'sign':
      final opts = _parseFlags(args.skip(1).toList());
      final privB64 = opts['private-key'];
      final id =
          opts['id'] ?? 'voucher-${DateTime.now().millisecondsSinceEpoch}';
      final tier = opts['tier'] ?? 'pro';
      final note = opts['note'];
      final daysStr = opts['days'];

      if (privB64 == null || privB64.isEmpty) {
        stderr
            .writeln('Error: --private-key <base64_32byte_seed> is required.');
        exitCode = 64;
        return;
      }

      final seed = base64Decode(privB64.trim());
      if (seed.length != 32) {
        stderr.writeln('Error: private key seed must decode to 32 bytes.');
        exitCode = 64;
        return;
      }

      int? expSeconds;
      if (daysStr != null && daysStr.isNotEmpty) {
        final days = int.tryParse(daysStr);
        if (days == null || days <= 0) {
          stderr.writeln('Error: --days must be a positive integer.');
          exitCode = 64;
          return;
        }
        expSeconds = DateTime.now()
                .toUtc()
                .add(Duration(days: days))
                .millisecondsSinceEpoch ~/
            1000;
      }

      final keyPair = await algo.newKeyPairFromSeed(seed);
      final payloadMap = <String, dynamic>{
        'id': id,
        'tier': tier,
        if (expSeconds != null) 'exp': expSeconds,
        if (note != null && note.isNotEmpty) 'note': note,
      };
      final payloadB64 =
          _encodeBase64UrlNoPad(utf8.encode(jsonEncode(payloadMap)));
      final signingInput = 'RS1.$payloadB64';
      final sig = await algo.sign(utf8.encode(signingInput), keyPair: keyPair);
      final sigB64 = _encodeBase64UrlNoPad(sig.bytes);
      stdout.writeln('$signingInput.$sigB64');
      break;

    case 'verify':
      final opts = _parseFlags(args.skip(1).toList());
      final pubB64 = opts['public-key'];
      final positional =
          args.skip(1).where((a) => !a.startsWith('--')).toList();
      final token = positional.isNotEmpty ? positional.last : opts['token'];
      if (pubB64 == null || token == null) {
        stderr.writeln('Error: --public-key <b64> and <token> are required.');
        exitCode = 64;
        return;
      }
      final parts = token.trim().split('.');
      if (parts.length != 3 || parts[0] != 'RS1') {
        stderr.writeln('Invalid voucher token format.');
        exitCode = 1;
        return;
      }
      final pubKey = SimplePublicKey(
        base64Decode(pubB64.trim()),
        type: KeyPairType.ed25519,
      );
      final sigBytes = _decodeBase64Url(parts[2]);
      final valid = await algo.verify(
        utf8.encode('${parts[0]}.${parts[1]}'),
        signature: Signature(sigBytes, publicKey: pubKey),
      );
      if (!valid) {
        stderr.writeln('Signature verification FAILED.');
        exitCode = 1;
        return;
      }
      final payloadJson = utf8.decode(_decodeBase64Url(parts[1]));
      stdout.writeln('VALID: $payloadJson');
      break;

    default:
      stderr.writeln('Unknown command: $command');
      _printUsage();
      exitCode = 64;
  }
}

Map<String, String> _parseFlags(List<String> args) {
  final map = <String, String>{};
  for (int i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg.startsWith('--')) {
      final eq = arg.indexOf('=');
      if (eq != -1) {
        map[arg.substring(2, eq)] = arg.substring(eq + 1);
      } else if (i + 1 < args.length && !args[i + 1].startsWith('--')) {
        map[arg.substring(2)] = args[i + 1];
        i++;
      } else {
        map[arg.substring(2)] = 'true';
      }
    }
  }
  return map;
}

String _encodeBase64UrlNoPad(List<int> bytes) {
  return base64UrlEncode(bytes).replaceAll('=', '');
}

List<int> _decodeBase64Url(String input) {
  final mod = input.length % 4;
  final padded = mod == 0 ? input : '$input${'=' * (4 - mod)}';
  return base64Url.decode(padded);
}

void _printUsage() {
  stdout.writeln('''
ReadSanctuary Ed25519 Voucher CLI
Commands:
  keygen
  sign --private-key <b64_seed> --id <voucher_id> [--tier pro] [--days 365] [--note "..."]
  verify --public-key <b64_pub> --token <RS1...>
''');
}
