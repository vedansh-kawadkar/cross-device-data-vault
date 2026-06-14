import 'dart:convert';
import 'dart:io';

import 'package:data_vault/src/infrastructure/local/argon2id_encryption_service.dart';
import 'package:data_vault/src/infrastructure/local/encrypted_file_vault_repository.dart';
import 'package:data_vault/src/infrastructure/local/in_memory_vault_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('data_vault_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('creates and reloads an encrypted local vault file', () async {
    final vaultFile = File('${tempDir.path}${Platform.pathSeparator}vault.enc');
    final initialSnapshot = InMemoryVaultRepository.seededSnapshot();
    final repository = EncryptedFileVaultRepository(
      vaultFile: vaultFile,
      masterPassword: 'correct horse battery staple',
      initialSnapshot: initialSnapshot,
      encryptionService: Argon2idEncryptionService(memory: 32, iterations: 1),
    );

    final created = await repository.loadSnapshot();

    expect(created.totalEntries, initialSnapshot.totalEntries);
    expect(await vaultFile.exists(), isTrue);

    final rawFile = await vaultFile.readAsString();
    expect(rawFile, isNot(contains('Primary email')));
    expect(rawFile, isNot(contains('Recovery checklist')));
    expect(jsonDecode(rawFile), isA<Map<String, Object?>>());

    final reloadedRepository = EncryptedFileVaultRepository(
      vaultFile: vaultFile,
      masterPassword: 'correct horse battery staple',
      encryptionService: Argon2idEncryptionService(memory: 32, iterations: 1),
    );
    final reloaded = await reloadedRepository.loadSnapshot();

    expect(reloaded.passwords.single.title, 'Primary email');
    expect(reloaded.notes.single.title, 'Recovery checklist');
    expect(reloaded.upcomingPayments, hasLength(2));
  });

  test('rejects the wrong master password', () async {
    final vaultFile = File('${tempDir.path}${Platform.pathSeparator}vault.enc');
    final encryptionService = Argon2idEncryptionService(
      memory: 32,
      iterations: 1,
    );
    final repository = EncryptedFileVaultRepository(
      vaultFile: vaultFile,
      masterPassword: 'right password',
      initialSnapshot: InMemoryVaultRepository.seededSnapshot(),
      encryptionService: encryptionService,
    );
    await repository.loadSnapshot();

    final wrongPasswordRepository = EncryptedFileVaultRepository(
      vaultFile: vaultFile,
      masterPassword: 'wrong password',
      encryptionService: encryptionService,
    );

    expect(wrongPasswordRepository.loadSnapshot(), throwsException);
  });
}
