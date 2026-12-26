import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/storage/key_value_store.dart';
import '../domain/auth_repository.dart';

/// Local demonstration only. A server must own real authentication and recovery.
/// Passwords are never stored; only a salted PBKDF2 verifier is persisted.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this.store, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;
  static const storageKey = 'auth.credentials.v1';
  final KeyValueStore store;
  final DateTime Function() clock;
  final _random = Random.secure();
  final _kdf = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 600000,
    bits: 256,
  );
  RecoveryChallenge? _challenge;

  @override
  Future<void> setPassword(String userId, String password) async {
    if (password.length < 8 || password.length > 16) {
      throw const AppException('Password must be 8 to 16 characters.');
    }
    final salt = List<int>.generate(16, (_) => _random.nextInt(256));
    final key = await _kdf.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
    await store.write(
      storageKey,
      jsonEncode({
        'version': 1,
        'userId': userId,
        'salt': base64Encode(salt),
        'verifier': base64Encode(await key.extractBytes()),
      }),
    );
  }

  @override
  Future<bool> verifyPassword(String userId, String password) async {
    final raw = await store.read(storageKey);
    if (raw == null) {
      throw const AppException(
        'Set a local login password in Settings → Security first, or use the local Google preview.',
      );
    }
    final record = jsonDecode(raw) as Map<String, dynamic>;
    if (record['userId'] != userId) return false;
    final key = await _kdf.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: base64Decode(record['salt'] as String),
    );
    final actual = await key.extractBytes();
    final expected = base64Decode(record['verifier'] as String);
    var difference = actual.length ^ expected.length;
    for (var i = 0; i < actual.length && i < expected.length; i++) {
      difference |= actual[i] ^ expected[i];
    }
    return difference == 0;
  }

  @override
  Future<RecoveryChallenge> requestRecovery(String userId) async {
    // This is deliberately an on-device demonstration, not email/SMS recovery.
    _challenge = RecoveryChallenge(
      userId: userId,
      demoCode: '${100000 + _random.nextInt(900000)}',
      expiresAt: clock().add(const Duration(minutes: 5)),
    );
    return _challenge!;
  }

  @override
  Future<void> resetPassword(
    String userId,
    String code,
    String password,
  ) async {
    final challenge = _challenge;
    if (challenge == null ||
        challenge.userId != userId ||
        !clock().isBefore(challenge.expiresAt) ||
        challenge.demoCode != code) {
      throw const AppException(
        'Code is incorrect or expired. Request a new code.',
      );
    }
    await setPassword(userId, password);
    _challenge = null;
  }
}
