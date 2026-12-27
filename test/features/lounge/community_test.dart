import 'package:flutter_test/flutter_test.dart';
import 'package:group_voice_chat/core/errors/app_exception.dart';
import 'package:group_voice_chat/features/lounge/domain/lounge_actions.dart';
import 'package:group_voice_chat/features/lounge/domain/lounge_command.dart';
import 'package:group_voice_chat/features/lounge/data/local_lounge_repository.dart';
import '../../support/memory_store.dart';

void main() {
  final a = LoungeActions(clock: () => DateTime(2026, 12, 27));
  test('Family validates balance and membership; survives reload', () async {
    final store = MemoryStore();
    final repo = LocalLoungeRepository(store, actions: a);
    await repo.load();
    await expectLater(
      repo.execute(
        const CommunityAction('family.create', {
          'name': 'Family',
          'announcement': 'Welcome',
        }),
      ),
      throwsA(isA<AppException>()),
    );
    await repo.execute(const AddDemoCoins(500000));
    final created = await repo.execute(
      const CommunityAction('family.create', {
        'name': 'Family',
        'announcement': 'Welcome',
      }),
    );
    expect(created.balance, 300000);
    expect(created.transactions.first.amount, -200000);
    await expectLater(
      repo.execute(const CommunityAction('family.join', {'name': 'Other'})),
      throwsA(isA<AppException>()),
    );
    expect(
      (await LocalLoungeRepository(store).load()).activityData['Family'],
      'Family',
    );
    await repo.execute(const CommunityAction('family.leave', {}));
    await repo.execute(const CommunityAction('family.join', {'name': 'Other'}));
    await expectLater(
      repo.execute(
        const CommunityAction('family.edit', {'announcement': 'Changed'}),
      ),
      throwsA(isA<AppException>()),
    );
  });
  test('CP acceptance and gift accounting', () {
    var s = seedState().copyWith(balance: 100);
    expect(
      () => a.communityAction(s, 'cp.accept', {}),
      throwsA(isA<AppException>()),
    );
    s = a.communityAction(s, 'cp.invite', {'name': 'Maya'});
    expect(s.activityData['CP'], isNull);
    s = a.communityAction(s, 'cp.accept', {});
    expect(s.activityData['CP'], 'Maya');
    expect(s.activityData['cp.invite'], isNull);
    s = a.communityAction(s, 'cp.gift', {});
    expect(s.balance, 0);
    expect(s.activityData['cp.points'], '100');
    expect(
      () => a.communityAction(s, 'cp.gift', {}),
      throwsA(isA<AppException>()),
    );
    s = a.communityAction(s, 'cp.unlink', {});
    expect(s.activityData['CP'], isNull);
    expect(s.activityData['cp.points'], isNull);
  });
  test('Host and agency applications validate fields and withdraw', () {
    var s = seedState();
    expect(
      () => a.communityAction(s, 'verification.submit', {'role': 'Admin'}),
      throwsA(isA<AppException>()),
    );
    s = a.communityAction(s, 'verification.submit', {
      'role': 'Host',
      'name': 'Test',
      'contact': 'test@example.com',
      'introduction': 'Hello',
    });
    expect(s.activityData['verification.Host.status'], 'Pending');
    s = a.communityAction(s, 'verification.cancel', {'role': 'Host'});
    expect(s.activityData['verification.Host.status'], isNull);
  });
}
