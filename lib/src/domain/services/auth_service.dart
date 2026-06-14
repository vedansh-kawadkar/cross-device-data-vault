abstract interface class AuthService {
  Future<AuthSession?> currentSession();
  Future<AuthSession> signIn();
  Future<void> signOut();
}

class AuthSession {
  const AuthSession({
    required this.accountEmail,
    required this.driveAppDataScopeGranted,
  });

  final String accountEmail;
  final bool driveAppDataScopeGranted;
}
