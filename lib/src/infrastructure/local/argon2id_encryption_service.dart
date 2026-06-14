import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../../domain/services/encryption_service.dart';

class Argon2idEncryptionService implements EncryptionService {
  Argon2idEncryptionService({
    this.memory = 19456,
    this.iterations = 2,
    this.parallelism = 1,
    Random? random,
  }) : _random = random ?? Random.secure();

  static const kdfName = 'Argon2id';
  static const cipherName = 'AES-256-GCM';
  static const saltLength = 16;

  final int memory;
  final int iterations;
  final int parallelism;
  final Random _random;

  final AesGcm _cipher = AesGcm.with256bits();

  @override
  Future<EncryptedPayload> encryptVaultJson({
    required String plaintextJson,
    required String masterPassword,
  }) async {
    final salt = _randomBytes(saltLength);
    final secretKey = await _deriveKey(
      masterPassword: masterPassword,
      salt: salt,
      kdfParameters: _defaultKdfParameters,
    );
    final box = await _cipher.encrypt(
      utf8.encode(plaintextJson),
      secretKey: secretKey,
    );

    return EncryptedPayload(
      cipherText: box.cipherText,
      nonce: box.nonce,
      authenticationTag: box.mac.bytes,
      kdfSalt: salt,
      kdfName: kdfName,
      kdfParameters: _defaultKdfParameters,
      cipherName: cipherName,
    );
  }

  @override
  Future<String> decryptVaultJson({
    required EncryptedPayload payload,
    required String masterPassword,
  }) async {
    if (payload.kdfName != kdfName) {
      throw UnsupportedEncryptedPayloadException(
        'Unsupported KDF: ${payload.kdfName}',
      );
    }
    if (payload.cipherName != cipherName) {
      throw UnsupportedEncryptedPayloadException(
        'Unsupported cipher: ${payload.cipherName}',
      );
    }

    final secretKey = await _deriveKey(
      masterPassword: masterPassword,
      salt: payload.kdfSalt,
      kdfParameters: payload.kdfParameters,
    );
    final clearText = await _cipher.decrypt(
      SecretBox(
        payload.cipherText,
        nonce: payload.nonce,
        mac: Mac(payload.authenticationTag),
      ),
      secretKey: secretKey,
    );

    return utf8.decode(clearText);
  }

  Map<String, Object?> get _defaultKdfParameters => {
    'memory': memory,
    'iterations': iterations,
    'parallelism': parallelism,
    'hashLength': 32,
    'version': 19,
  };

  Future<SecretKey> _deriveKey({
    required String masterPassword,
    required List<int> salt,
    required Map<String, Object?> kdfParameters,
  }) {
    final kdf = Argon2id(
      memory: _readInt(kdfParameters, 'memory'),
      iterations: _readInt(kdfParameters, 'iterations'),
      parallelism: _readInt(kdfParameters, 'parallelism'),
      hashLength: _readInt(kdfParameters, 'hashLength'),
    );

    return kdf.deriveKeyFromPassword(password: masterPassword, nonce: salt);
  }

  int _readInt(Map<String, Object?> values, String key) {
    final value = values[key];
    if (value is int) {
      return value;
    }
    throw UnsupportedEncryptedPayloadException(
      'Missing or invalid KDF parameter: $key',
    );
  }

  List<int> _randomBytes(int length) {
    return List<int>.generate(length, (_) => _random.nextInt(256));
  }
}

class UnsupportedEncryptedPayloadException implements Exception {
  const UnsupportedEncryptedPayloadException(this.message);

  final String message;

  @override
  String toString() => message;
}
