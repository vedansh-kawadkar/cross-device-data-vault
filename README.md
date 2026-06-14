# Data Vault

Data Vault is a local-first, privacy-first Flutter application for storing sensitive personal information: credentials, secure notes, important identifiers, recurring payments, and reminders.

The current target is a Windows Desktop MVP. The repository is scaffolded with Android and iOS platform folders so the Dart domain, repository, service, and UI layers can stay portable as mobile support is added later.

## Prompt Analysis

The source product brief lives in `prompt.json`. The key implementation constraints are:

- Backendless and zero server cost.
- All vault operations must work offline.
- Plaintext must never be uploaded to cloud storage.
- Local storage should use an encrypted database, planned as SQLCipher.
- Cloud sync should use Google Drive `appDataFolder` only.
- The master password must never be stored.
- Exported vault payloads should use JSON encrypted with Argon2id-derived AES-256-GCM keys.
- Sync is manual for Phase 1, with version checks to avoid silent overwrites.

## Current Scaffold

- `lib/src/domain`: platform-agnostic models, repository interfaces, and service contracts.
- `lib/src/infrastructure`: replaceable adapters. It currently includes an in-memory repository for development.
- `lib/src/features`: Flutter UI feature shells, starting with the dashboard.
- `windows`, `android`, `ios`: Flutter platform projects generated up front.

The app is intentionally runnable before the security-critical adapters are implemented. Sample data is in memory only and should not be treated as production storage.

## Development Commands

```powershell
flutter pub get
flutter test
flutter analyze
flutter run -d windows
```

## Implementation Roadmap

1. Add SQLCipher-backed local storage behind `VaultRepository`.
2. Implement vault JSON serialization and migration/version handling.
3. Implement Argon2id and AES-256-GCM in `EncryptionService`.
4. Add Google OAuth and Drive `appDataFolder` sync behind `AuthService` and `SyncService`.
5. Build CRUD screens for credentials, notes, identifiers, and payments.
6. Add vault lock timeout, clipboard auto-clear, and plaintext logging safeguards.
7. Add conflict detection and backup upload flow for `vault.enc` and `vault.backup.enc`.
