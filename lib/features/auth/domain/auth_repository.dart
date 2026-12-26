class RecoveryChallenge {
  const RecoveryChallenge({
    required this.userId,
    required this.demoCode,
    required this.expiresAt,
  });
  final String userId, demoCode;
  final DateTime expiresAt;
}

abstract interface class AuthRepository {
  Future<void> setPassword(String userId, String password);
  Future<bool> verifyPassword(String userId, String password);
  Future<RecoveryChallenge> requestRecovery(String userId);
  Future<void> resetPassword(String userId, String code, String password);
}
