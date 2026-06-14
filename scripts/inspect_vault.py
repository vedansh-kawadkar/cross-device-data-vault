#!/usr/bin/env python3
"""Decrypt and print the local Data Vault file for development checks.

This intentionally prints plaintext vault contents. Use it only on your own
development machine and close the terminal output when you are done.

Install dependencies:
    python -m pip install argon2-cffi cryptography

Usage:
    python scripts/inspect_vault.py
    python scripts/inspect_vault.py --file path\\to\\vault.enc
    python scripts/inspect_vault.py --metadata-only
"""

from __future__ import annotations

import argparse
import base64
import getpass
import json
import os
from pathlib import Path
from typing import Any

try:
    from argon2.low_level import Type, hash_secret_raw
    from cryptography.exceptions import InvalidTag
    from cryptography.hazmat.primitives.ciphers.aead import AESGCM
except ImportError as error:
    raise SystemExit(
        "Missing dependency. Install with:\n"
        "    python -m pip install argon2-cffi cryptography"
    ) from error


def default_vault_path() -> Path:
    if os.name == "nt":
        appdata = os.environ.get("APPDATA")
        if appdata:
            return Path(appdata) / "DataVault" / "vault.enc"
    return Path.home() / ".data_vault" / "vault.enc"


def read_base64(payload: dict[str, Any], key: str) -> bytes:
    value = payload.get(key)
    if not isinstance(value, str):
        raise ValueError(f"Missing or invalid base64 field: {key}")
    return base64.b64decode(value)


def read_int(payload: dict[str, Any], key: str) -> int:
    value = payload.get(key)
    if not isinstance(value, int):
        raise ValueError(f"Missing or invalid integer field: {key}")
    return value


def decrypt_vault(path: Path, master_password: str) -> dict[str, Any]:
    payload = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(payload, dict):
        raise ValueError("Vault file must contain a JSON object.")

    if payload.get("formatVersion") != 1:
        raise ValueError(f"Unsupported formatVersion: {payload.get('formatVersion')}")
    if payload.get("kdfName") != "Argon2id":
        raise ValueError(f"Unsupported kdfName: {payload.get('kdfName')}")
    if payload.get("cipherName") != "AES-256-GCM":
        raise ValueError(f"Unsupported cipherName: {payload.get('cipherName')}")

    kdf_parameters = payload.get("kdfParameters")
    if not isinstance(kdf_parameters, dict):
        raise ValueError("Missing or invalid kdfParameters object.")

    salt = read_base64(payload, "kdfSalt")
    key = hash_secret_raw(
        secret=master_password.encode("utf-8"),
        salt=salt,
        time_cost=read_int(kdf_parameters, "iterations"),
        memory_cost=read_int(kdf_parameters, "memory"),
        parallelism=read_int(kdf_parameters, "parallelism"),
        hash_len=read_int(kdf_parameters, "hashLength"),
        type=Type.ID,
        version=read_int(kdf_parameters, "version"),
    )

    nonce = read_base64(payload, "nonce")
    cipher_text = read_base64(payload, "cipherText")
    authentication_tag = read_base64(payload, "authenticationTag")

    try:
        clear_text = AESGCM(key).decrypt(
            nonce,
            cipher_text + authentication_tag,
            associated_data=None,
        )
    except InvalidTag as error:
        raise ValueError("Unable to decrypt vault. Check the master password.") from error

    decoded = json.loads(clear_text.decode("utf-8"))
    if not isinstance(decoded, dict):
        raise ValueError("Decrypted vault JSON must contain an object.")
    return decoded


def read_metadata(path: Path) -> dict[str, Any]:
    payload = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(payload, dict):
        raise ValueError("Vault file must contain a JSON object.")
    return {
        "path": str(path),
        "formatVersion": payload.get("formatVersion"),
        "kdfName": payload.get("kdfName"),
        "kdfParameters": payload.get("kdfParameters"),
        "cipherName": payload.get("cipherName"),
    }


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Decrypt and print the local Data Vault file."
    )
    parser.add_argument(
        "--file",
        type=Path,
        default=default_vault_path(),
        help="Path to vault.enc. Defaults to the app's local vault path.",
    )
    parser.add_argument(
        "--metadata-only",
        action="store_true",
        help="Print the encrypted file header without asking for the password.",
    )
    args = parser.parse_args()

    vault_path = args.file.expanduser()
    if not vault_path.exists():
        raise SystemExit(f"Vault file not found: {vault_path}")

    if args.metadata_only:
        print(json.dumps(read_metadata(vault_path), indent=2))
        return

    master_password = getpass.getpass("Master password: ")
    vault_json = decrypt_vault(vault_path, master_password)
    print(json.dumps(vault_json, indent=2))


if __name__ == "__main__":
    main()
