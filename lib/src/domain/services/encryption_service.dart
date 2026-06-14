abstract interface class EncryptionService {
  Future<EncryptedPayload> encryptVaultJson({
    required String plaintextJson,
    required String masterPassword,
  });

  Future<String> decryptVaultJson({
    required EncryptedPayload payload,
    required String masterPassword,
  });
}

class EncryptedPayload {
  const EncryptedPayload({
    required this.cipherText,
    required this.nonce,
    required this.authenticationTag,
    required this.kdfSalt,
    required this.kdfName,
    required this.kdfParameters,
    required this.cipherName,
  });

  final List<int> cipherText;
  final List<int> nonce;
  final List<int> authenticationTag;
  final List<int> kdfSalt;
  final String kdfName;
  final Map<String, Object?> kdfParameters;
  final String cipherName;
}
