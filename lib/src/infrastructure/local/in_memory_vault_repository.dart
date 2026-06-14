import '../../domain/models/identifier.dart';
import '../../domain/models/password_entry.dart';
import '../../domain/models/payment.dart';
import '../../domain/models/secure_note.dart';
import '../../domain/models/vault_snapshot.dart';
import '../../domain/repositories/vault_repository.dart';

class InMemoryVaultRepository implements VaultRepository {
  InMemoryVaultRepository(this._snapshot);

  factory InMemoryVaultRepository.seeded() {
    return InMemoryVaultRepository(seededSnapshot());
  }

  static VaultSnapshot seededSnapshot() {
    final now = DateTime.now();
    return VaultSnapshot(
      vaultVersion: 1,
      createdAt: now.subtract(const Duration(days: 3)),
      lastModified: now,
      lastSyncStatus: 'Not synced yet',
      passwords: [
        PasswordEntry(
          id: 'password-1',
          title: 'Primary email',
          username: 'user@example.com',
          password: 'stored-after-encryption',
          url: 'https://mail.example.com',
          createdAt: now.subtract(const Duration(days: 2)),
          updatedAt: now.subtract(const Duration(hours: 4)),
        ),
      ],
      notes: [
        SecureNote(
          id: 'note-1',
          title: 'Recovery checklist',
          content: 'Keep recovery codes in the vault only.',
          createdAt: now.subtract(const Duration(days: 1)),
          updatedAt: now.subtract(const Duration(hours: 6)),
        ),
      ],
      payments: [
        Payment(
          id: 'payment-1',
          name: 'Home loan EMI',
          category: PaymentCategory.emi,
          amount: 42500,
          frequency: PaymentFrequency.monthly,
          nextDueDate: now.add(const Duration(days: 5)),
          autoPayEnabled: true,
        ),
        Payment(
          id: 'payment-2',
          name: 'Index fund SIP',
          category: PaymentCategory.sip,
          amount: 10000,
          frequency: PaymentFrequency.monthly,
          nextDueDate: now.add(const Duration(days: 12)),
          autoPayEnabled: true,
        ),
      ],
      identifiers: const [
        Identifier(
          id: 'identifier-1',
          name: 'Insurance policy',
          value: 'POLICY-0000',
          notes: 'Replace sample data before real use.',
        ),
      ],
    );
  }

  final VaultSnapshot _snapshot;

  @override
  Future<VaultSnapshot> loadSnapshot() async => _snapshot;

  @override
  Future<void> saveSnapshot(VaultSnapshot snapshot) async {}
}
