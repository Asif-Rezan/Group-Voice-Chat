import 'package:flutter_test/flutter_test.dart';
import 'package:group_voice_chat/core/errors/app_exception.dart';
import 'package:group_voice_chat/features/lounge/domain/farm.dart';
import 'package:group_voice_chat/features/lounge/domain/lounge_command.dart';
import 'package:group_voice_chat/features/lounge/domain/lounge_actions.dart';
import 'package:group_voice_chat/features/lounge/data/local_lounge_repository.dart';
import '../../support/memory_store.dart';

void main() {
  final now = DateTime(2026, 12, 27, 12);
  test(
    'Plant, restart, maturity, harvest and sale preserve inventory',
    () async {
      var clock = now;
      final store = MemoryStore();
      final repo = LocalLoungeRepository(
        store,
        actions: LoungeActions(clock: () => clock),
      );
      await repo.load();
      await repo.execute(const FarmAction('plant'));
      var restored = FarmState.decode(
        (await LocalLoungeRepository(store).load()).activityData['farm.v1'],
      );
      expect(restored.seeds['wheat'], 2);
      expect(restored.remaining(0, clock), 60);
      await expectLater(
        repo.execute(const FarmAction('harvest')),
        throwsA(isA<AppException>()),
      );
      clock = clock.add(const Duration(seconds: 60));
      await repo.execute(const FarmAction('harvest'));
      final state = await repo.execute(const FarmAction('sell'));
      restored = FarmState.decode(state.activityData['farm.v1']);
      expect(restored.coins, 12);
      expect(restored.storage['wheat'], 0);
      expect(restored.growing, isEmpty);
      expect(state.activityData['games:2026-12-27'], '1');
    },
  );
  test('Locked and occupied plots reject planting without consuming seeds', () {
    final f = FarmState().act('plant', now: now);
    expect(() => f.act('plant', now: now), throwsA(isA<AppException>()));
    expect(
      () => f.act('plant', plot: 3, now: now),
      throwsA(isA<AppException>()),
    );
    expect(
      () => f.act('plant', plot: -1, now: now),
      throwsA(isA<AppException>()),
    );
    expect(f.seeds['wheat'], 2);
  });
  test('Daily reward and neighbor are single claims; orders consume crops', () {
    var f = FarmState().act('award', now: now).act('steal', now: now);
    expect(() => f.act('award', now: now), throwsA(isA<AppException>()));
    expect(() => f.act('steal', now: now), throwsA(isA<AppException>()));
    f = f.act('award', now: now.add(const Duration(days: 1)));
    expect(f.seeds['wheat'], 9);
    expect(() => f.act('order', now: now), throwsA(isA<AppException>()));
    final delivery = FarmState(storage: {'wheat': 3}).act('order', now: now);
    expect(delivery.coins, 45);
    expect(delivery.storage['wheat'], 0);
    expect(() => delivery.act('order', now: now), throwsA(isA<AppException>()));
  });
  test('Farm purchases and expansions never overdraw farm currency', () {
    var f = FarmState(coins: 30).act('expand', now: now);
    expect(f.plots, 4);
    expect(f.coins, 0);
    expect(() => f.act('buy', now: now), throwsA(isA<AppException>()));
    expect(() => f.act('expand', now: now), throwsA(isA<AppException>()));
    f = FarmState(coins: 30).act('buy', crop: 'carrot', now: now);
    expect(f.coins, 20);
    expect(f.seeds['carrot'], 1);
  });
}
