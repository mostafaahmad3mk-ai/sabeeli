import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:path_provider/path_provider.dart';

class VaultService {
  VaultService._();

  static final VaultService instance = VaultService._();

  static const int _iterations = 10000;

  Future<File> _file() async {
    final Directory base = await getApplicationDocumentsDirectory();
    return File('${base.path}/vault.md');
  }

  Uint8List _randomBytes(int length) {
    final Random random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => random.nextInt(256)),
    );
  }

  Uint8List _deriveKey(String password, Uint8List salt) {
    Uint8List block = Uint8List.fromList([...salt, ...utf8.encode(password)]);
    for (int i = 0; i < _iterations; i++) {
      block = Uint8List.fromList(sha256.convert(block).bytes);
    }
    return block;
  }

  String generateRecoveryKey() {
    const String chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final Random random = Random.secure();
    final String raw = List<String>.generate(
      24,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
    return [
      raw.substring(0, 6),
      raw.substring(6, 12),
      raw.substring(12, 18),
      raw.substring(18, 24),
    ].join('-');
  }

  Future<bool> exists() async {
    final File file = await _file();
    return file.exists();
  }

  Future<void> save({
    required String password,
    required String plainText,
  }) async {
    final Uint8List salt = _randomBytes(16);
    final Uint8List key = _deriveKey(password, salt);
    final enc.IV iv = enc.IV.fromSecureRandom(16);

    final enc.Encrypter encrypter = enc.Encrypter(
      enc.AES(enc.Key(key), mode: enc.AESMode.cbc),
    );
    final enc.Encrypted encrypted = encrypter.encrypt(plainText, iv: iv);

    final String content = [
      '# Sabeeli vault',
      '',
      'salt: ${base64Encode(salt)}',
      'iv: ${iv.base64}',
      'data: ${encrypted.base64}',
      '',
    ].join('\n');

    final File file = await _file();
    await file.writeAsString(content);
  }

  Future<String?> open(String password) async {
    final File file = await _file();
    if (!await file.exists()) return null;

    final List<String> lines = await file.readAsLines();
    String salt = '';
    String iv = '';
    String data = '';

    for (final String line in lines) {
      if (line.startsWith('salt: ')) salt = line.substring(6);
      if (line.startsWith('iv: ')) iv = line.substring(4);
      if (line.startsWith('data: ')) data = line.substring(6);
    }

    if (salt.isEmpty || iv.isEmpty || data.isEmpty) return null;

    try {
      final Uint8List key = _deriveKey(password, base64Decode(salt));
      final enc.Encrypter encrypter = enc.Encrypter(
        enc.AES(enc.Key(key), mode: enc.AESMode.cbc),
      );
      return encrypter.decrypt(
        enc.Encrypted.fromBase64(data),
        iv: enc.IV.fromBase64(iv),
      );
    } catch (_) {
      return null;
    }
  }
}
