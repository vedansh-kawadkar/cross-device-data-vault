# Data Vault Progress Log

This file tracks project progress before formal commits/releases are established.
Add new entries at the top.

## 2026-06-14

### Local encrypted vault backend

- Added a runtime unlock flow that asks for a master password.
- Added encrypted local vault persistence at `%APPDATA%\DataVault\vault.enc` on Windows.
- Added Argon2id key derivation and AES-256-GCM encryption.
- Added a versioned encrypted vault file format with KDF/cipher metadata.
- Added JSON serialization/deserialization for vault models.
- Added repository support for saving snapshots.
- Added tests for encrypted vault creation, reload, and wrong-password rejection.
- Added `scripts/inspect_vault.py` to decrypt and inspect the local vault file during development.

Verification:

```powershell
flutter analyze
flutter test
flutter build windows
python -m py_compile scripts\inspect_vault.py
```

### Dashboard UI update

- Removed the descriptive MVP header text from the dashboard.
- Moved global search to the top of the main page.
- Removed the separate "MVP modules" card.
- Added main dashboard cards for passwords, secure notes, important IDs, and payments.
- Kept upcoming payments visible on the main dashboard.
- Added a compact vault status section.

Verification:

```powershell
flutter analyze
flutter test
```

### Windows/IDE setup

- Configured VS Code launch targets for Windows and Chrome.
- Added recommended VS Code extensions for Flutter, Dart, C++, and CMake.
- Installed/verified Visual Studio desktop C++ tooling for Windows Flutter builds.
- Upgraded Flutter to `3.44.2` so it recognizes the installed Visual Studio toolchain.
- Cleaned stale CMake cache from the earlier Visual Studio generator mismatch.

Verification:

```powershell
flutter doctor -v
flutter build windows
```

## Notes

- Current Android Doctor warnings are not blocking the Windows desktop MVP.
- Master passwords are not stored by the app; they are used only at unlock time.
- The Python inspection script intentionally prints plaintext and should be used only for local development checks.
