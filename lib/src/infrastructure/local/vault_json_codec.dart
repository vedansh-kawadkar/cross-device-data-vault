import 'dart:convert';

import '../../domain/models/identifier.dart';
import '../../domain/models/password_entry.dart';
import '../../domain/models/payment.dart';
import '../../domain/models/secure_note.dart';
import '../../domain/models/vault_snapshot.dart';

class VaultJsonCodec {
  const VaultJsonCodec();

  String encode(VaultSnapshot snapshot) {
    return jsonEncode({
      'schemaVersion': 1,
      'vaultVersion': snapshot.vaultVersion,
      'createdAt': snapshot.createdAt.toIso8601String(),
      'lastModified': snapshot.lastModified.toIso8601String(),
      'lastSyncStatus': snapshot.lastSyncStatus,
      'passwords': snapshot.passwords.map(_passwordToJson).toList(),
      'notes': snapshot.notes.map(_noteToJson).toList(),
      'payments': snapshot.payments.map(_paymentToJson).toList(),
      'identifiers': snapshot.identifiers.map(_identifierToJson).toList(),
    });
  }

  VaultSnapshot decode(String json) {
    final root = jsonDecode(json);
    if (root is! Map<String, Object?>) {
      throw const VaultJsonFormatException(
        'Vault JSON root must be an object.',
      );
    }

    final schemaVersion = _readInt(root, 'schemaVersion');
    if (schemaVersion != 1) {
      throw VaultJsonFormatException(
        'Unsupported vault schema version: $schemaVersion',
      );
    }

    return VaultSnapshot(
      vaultVersion: _readInt(root, 'vaultVersion'),
      createdAt: _readDateTime(root, 'createdAt'),
      lastModified: _readDateTime(root, 'lastModified'),
      lastSyncStatus: _readString(root, 'lastSyncStatus'),
      passwords: _readList(root, 'passwords').map(_passwordFromJson).toList(),
      notes: _readList(root, 'notes').map(_noteFromJson).toList(),
      payments: _readList(root, 'payments').map(_paymentFromJson).toList(),
      identifiers: _readList(
        root,
        'identifiers',
      ).map(_identifierFromJson).toList(),
    );
  }

  Map<String, Object?> _passwordToJson(PasswordEntry password) => {
    'id': password.id,
    'title': password.title,
    'username': password.username,
    'password': password.password,
    'url': password.url,
    'notes': password.notes,
    'createdAt': password.createdAt.toIso8601String(),
    'updatedAt': password.updatedAt.toIso8601String(),
  };

  PasswordEntry _passwordFromJson(Object? value) {
    final json = _asMap(value, 'password');
    return PasswordEntry(
      id: _readString(json, 'id'),
      title: _readString(json, 'title'),
      username: _readString(json, 'username'),
      password: _readString(json, 'password'),
      url: _readOptionalString(json, 'url'),
      notes: _readOptionalString(json, 'notes'),
      createdAt: _readDateTime(json, 'createdAt'),
      updatedAt: _readDateTime(json, 'updatedAt'),
    );
  }

  Map<String, Object?> _noteToJson(SecureNote note) => {
    'id': note.id,
    'title': note.title,
    'content': note.content,
    'createdAt': note.createdAt.toIso8601String(),
    'updatedAt': note.updatedAt.toIso8601String(),
  };

  SecureNote _noteFromJson(Object? value) {
    final json = _asMap(value, 'note');
    return SecureNote(
      id: _readString(json, 'id'),
      title: _readString(json, 'title'),
      content: _readString(json, 'content'),
      createdAt: _readDateTime(json, 'createdAt'),
      updatedAt: _readDateTime(json, 'updatedAt'),
    );
  }

  Map<String, Object?> _paymentToJson(Payment payment) => {
    'id': payment.id,
    'name': payment.name,
    'category': payment.category.name,
    'amount': payment.amount,
    'frequency': payment.frequency.name,
    'nextDueDate': payment.nextDueDate.toIso8601String(),
    'autoPayEnabled': payment.autoPayEnabled,
    'notes': payment.notes,
  };

  Payment _paymentFromJson(Object? value) {
    final json = _asMap(value, 'payment');
    return Payment(
      id: _readString(json, 'id'),
      name: _readString(json, 'name'),
      category: _readEnum(
        PaymentCategory.values,
        _readString(json, 'category'),
        'payment category',
      ),
      amount: _readNum(json, 'amount').toDouble(),
      frequency: _readEnum(
        PaymentFrequency.values,
        _readString(json, 'frequency'),
        'payment frequency',
      ),
      nextDueDate: _readDateTime(json, 'nextDueDate'),
      autoPayEnabled: _readBool(json, 'autoPayEnabled'),
      notes: _readOptionalString(json, 'notes'),
    );
  }

  Map<String, Object?> _identifierToJson(Identifier identifier) => {
    'id': identifier.id,
    'name': identifier.name,
    'value': identifier.value,
    'notes': identifier.notes,
  };

  Identifier _identifierFromJson(Object? value) {
    final json = _asMap(value, 'identifier');
    return Identifier(
      id: _readString(json, 'id'),
      name: _readString(json, 'name'),
      value: _readString(json, 'value'),
      notes: _readOptionalString(json, 'notes'),
    );
  }

  Map<String, Object?> _asMap(Object? value, String label) {
    if (value is Map<String, Object?>) {
      return value;
    }
    throw VaultJsonFormatException('Invalid $label entry.');
  }

  List<Object?> _readList(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is List<Object?>) {
      return value;
    }
    throw VaultJsonFormatException('Missing or invalid list: $key');
  }

  String _readString(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is String) {
      return value;
    }
    throw VaultJsonFormatException('Missing or invalid string: $key');
  }

  String _readOptionalString(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value == null) {
      return '';
    }
    if (value is String) {
      return value;
    }
    throw VaultJsonFormatException('Invalid string: $key');
  }

  int _readInt(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is int) {
      return value;
    }
    throw VaultJsonFormatException('Missing or invalid integer: $key');
  }

  num _readNum(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is num) {
      return value;
    }
    throw VaultJsonFormatException('Missing or invalid number: $key');
  }

  bool _readBool(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is bool) {
      return value;
    }
    throw VaultJsonFormatException('Missing or invalid boolean: $key');
  }

  DateTime _readDateTime(Map<String, Object?> json, String key) {
    return DateTime.parse(_readString(json, key));
  }

  T _readEnum<T extends Enum>(List<T> values, String name, String label) {
    for (final value in values) {
      if (value.name == name) {
        return value;
      }
    }
    throw VaultJsonFormatException('Unknown $label: $name');
  }
}

class VaultJsonFormatException implements Exception {
  const VaultJsonFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}
