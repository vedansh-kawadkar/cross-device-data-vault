import 'dart:convert';
import 'dart:io';

import '../../domain/models/vault_snapshot.dart';
import '../../domain/repositories/vault_repository.dart';
import '../../domain/services/encryption_service.dart';
import 'argon2id_encryption_service.dart';
import 'vault_json_codec.dart';

class EncryptedFileVaultRepository implements VaultRepository {
  EncryptedFileVaultRepository({
    required this.vaultFile,
    required this.masterPassword,
    VaultSnapshot? initialSnapshot,
    EncryptionService? encryptionService,
    VaultJsonCodec codec = const VaultJsonCodec(),
  }) : _initialSnapshot = initialSnapshot,
       _encryptionService = encryptionService ?? Argon2idEncryptionService(),
       _codec = codec;

  final File vaultFile;
  final String masterPassword;
  final VaultSnapshot? _initialSnapshot;
  final EncryptionService _encryptionService;
  final VaultJsonCodec _codec;

  @override
  Future<VaultSnapshot> loadSnapshot() async {
    if (!await vaultFile.exists()) {
      final snapshot = _initialSnapshot;
      if (snapshot == null) {
        throw VaultFileNotFoundException(vaultFile.path);
      }
      await saveSnapshot(snapshot);
      return snapshot;
    }

    final payload = await _readPayload();
    final clearText = await _encryptionService.decryptVaultJson(
      payload: payload,
      masterPassword: masterPassword,
    );
    return _codec.decode(clearText);
  }

  @override
  Future<void> saveSnapshot(VaultSnapshot snapshot) async {
    final clearText = _codec.encode(snapshot);
    final payload = await _encryptionService.encryptVaultJson(
      plaintextJson: clearText,
      masterPassword: masterPassword,
    );
    await vaultFile.parent.create(recursive: true);
    await vaultFile.writeAsString(jsonEncode(_payloadToJson(payload)));
  }

  Future<EncryptedPayload> _readPayload() async {
    final text = await vaultFile.readAsString();
    final root = jsonDecode(text);
    if (root is! Map<String, Object?>) {
      throw const EncryptedVaultFormatException(
        'Encrypted vault file must contain a JSON object.',
      );
    }

    final formatVersion = _readInt(root, 'formatVersion');
    if (formatVersion != 1) {
      throw EncryptedVaultFormatException(
        'Unsupported encrypted vault format version: $formatVersion',
      );
    }

    return EncryptedPayload(
      cipherText: _readBase64(root, 'cipherText'),
      nonce: _readBase64(root, 'nonce'),
      authenticationTag: _readBase64(root, 'authenticationTag'),
      kdfSalt: _readBase64(root, 'kdfSalt'),
      kdfName: _readString(root, 'kdfName'),
      kdfParameters: _readMap(root, 'kdfParameters'),
      cipherName: _readString(root, 'cipherName'),
    );
  }

  Map<String, Object?> _payloadToJson(EncryptedPayload payload) => {
    'formatVersion': 1,
    'kdfName': payload.kdfName,
    'kdfParameters': payload.kdfParameters,
    'kdfSalt': base64Encode(payload.kdfSalt),
    'cipherName': payload.cipherName,
    'nonce': base64Encode(payload.nonce),
    'authenticationTag': base64Encode(payload.authenticationTag),
    'cipherText': base64Encode(payload.cipherText),
  };

  String _readString(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is String) {
      return value;
    }
    throw EncryptedVaultFormatException('Missing or invalid string: $key');
  }

  int _readInt(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is int) {
      return value;
    }
    throw EncryptedVaultFormatException('Missing or invalid integer: $key');
  }

  Map<String, Object?> _readMap(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is Map<String, Object?>) {
      return value;
    }
    throw EncryptedVaultFormatException('Missing or invalid object: $key');
  }

  List<int> _readBase64(Map<String, Object?> json, String key) {
    return base64Decode(_readString(json, key));
  }
}

class VaultFileLocation {
  static File defaultVaultFile() {
    final basePath = Platform.isWindows
        ? Platform.environment['APPDATA']
        : Platform.environment['HOME'];
    if (basePath == null || basePath.isEmpty) {
      return File('vault.enc');
    }

    final directory = Platform.isWindows
        ? Directory('$basePath\\DataVault')
        : Directory('$basePath/.data_vault');
    return File('${directory.path}${Platform.pathSeparator}vault.enc');
  }
}

class VaultFileNotFoundException implements Exception {
  const VaultFileNotFoundException(this.path);

  final String path;

  @override
  String toString() => 'Vault file not found: $path';
}

class EncryptedVaultFormatException implements Exception {
  const EncryptedVaultFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}
