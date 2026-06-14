import '../models/vault_snapshot.dart';

abstract interface class SyncService {
  Future<RemoteVaultMetadata?> readRemoteMetadata();
  Future<void> uploadEncryptedVault(VaultSnapshot snapshot);
  Future<VaultSnapshot> downloadEncryptedVault();
}

class RemoteVaultMetadata {
  const RemoteVaultMetadata({
    required this.fileId,
    required this.vaultVersion,
    required this.lastModified,
  });

  final String fileId;
  final int vaultVersion;
  final DateTime lastModified;
}
