import '../models/vault_snapshot.dart';

abstract interface class VaultRepository {
  Future<VaultSnapshot> loadSnapshot();
  Future<void> saveSnapshot(VaultSnapshot snapshot);
}
