import 'package:flutter_test/flutter_test.dart';
import 'package:group_voice_chat/core/errors/app_exception.dart';
import 'package:group_voice_chat/features/auth/data/local_auth_repository.dart';
import 'package:group_voice_chat/features/lounge/data/local_lounge_repository.dart';
import '../../support/memory_store.dart';

void main() {
  test(
    'Local passwords persist as salted verifiers and can be reset once',
    () async {
      final store = MemoryStore();
      final auth = LocalAuthRepository(store);
      await auth.setPassword('local-id', 'demo1234');
      final stored = await store.read(LocalAuthRepository.storageKey);
      expect(stored, isNot(contains('demo1234')));
      expect(
        await LocalAuthRepository(store).verifyPassword('local-id', 'demo1234'),
        isTrue,
      );
      expect(await auth.verifyPassword('local-id', 'incorrect'), isFalse);
      final challenge = await auth.requestRecovery('local-id');
      await expectLater(
        auth.resetPassword('local-id', 'wrong', 'updated123'),
        throwsA(isA<AppException>()),
      );
      await auth.resetPassword('local-id', challenge.demoCode, 'updated123');
      expect(await auth.verifyPassword('local-id', 'updated123'), isTrue);
      await expectLater(
        auth.resetPassword('local-id', challenge.demoCode, 'again1234'),
        throwsA(isA<AppException>()),
      );
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test('Recovery codes expire and short passwords are rejected', () async {
    var now = DateTime(2026, 12, 26);
    final auth = LocalAuthRepository(MemoryStore(), clock: () => now);
    await expectLater(
      auth.setPassword('id', 'short'),
      throwsA(isA<AppException>()),
    );
    final code = await auth.requestRecovery('id');
    now = now.add(const Duration(minutes: 6));
    await expectLater(
      auth.resetPassword('id', code.demoCode, 'updated123'),
      throwsA(isA<AppException>()),
    );
  });

  test('Local reset also removes the password verifier', () async {
    final store = MemoryStore();
    await store.write(LocalAuthRepository.storageKey, 'test verifier');
    await LocalLoungeRepository(store).reset();
    expect(await store.read(LocalAuthRepository.storageKey), isNull);
  });
}
