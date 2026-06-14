import 'identifier.dart';
import 'password_entry.dart';
import 'payment.dart';
import 'secure_note.dart';

class VaultSnapshot {
  const VaultSnapshot({
    required this.vaultVersion,
    required this.createdAt,
    required this.lastModified,
    required this.passwords,
    required this.notes,
    required this.payments,
    required this.identifiers,
    required this.lastSyncStatus,
  });

  final int vaultVersion;
  final DateTime createdAt;
  final DateTime lastModified;
  final List<PasswordEntry> passwords;
  final List<SecureNote> notes;
  final List<Payment> payments;
  final List<Identifier> identifiers;
  final String lastSyncStatus;

  int get totalEntries =>
      passwords.length + notes.length + payments.length + identifiers.length;

  List<Payment> get upcomingPayments {
    final sorted = List<Payment>.of(payments)
      ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));
    return sorted.take(5).toList(growable: false);
  }
}
