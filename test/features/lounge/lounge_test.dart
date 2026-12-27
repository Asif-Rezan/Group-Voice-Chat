import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:group_voice_chat/core/errors/app_exception.dart';
import 'package:group_voice_chat/core/storage/key_value_store.dart';
import 'package:group_voice_chat/features/lounge/data/local_lounge_repository.dart';
import 'package:group_voice_chat/features/lounge/domain/lounge_actions.dart';
import 'package:group_voice_chat/features/lounge/domain/models.dart';
import 'package:group_voice_chat/features/lounge/presentation/viewmodels/lounge_view_model.dart';
import '../../support/memory_store.dart';

void main() {
  test(
    'Profile, posts, chat, inventory and balance survive repository recreation',
    () async {
      final store = MemoryStore();
      final container = ProviderContainer(
        overrides: [keyValueStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      await container.read(loungeProvider.future);
      final vm = container.read(loungeProvider.notifier);
      await vm.signIn(const UserProfile(name: 'Test friend'));
      await vm.createRoom('Our room', 'Good vibes', '🌙');
      await vm.postMoment('Hello community', 'Daily life', '🌸');
      await vm.sendMessage('Contact us', 'Feedback');
      await vm.addDemoCoins(100000);
      await vm.buy(shopItems.first);
      await vm.equip(shopItems.first);
      await vm.saveActivity('Family', 'Flutter family');
      final restored = await LocalLoungeRepository(store).load();
      expect(restored.user.name, 'Test friend');
      expect(restored.signedIn, isTrue);
      expect(restored.rooms.first.owner, isTrue);
      expect(restored.moments.single.content, 'Hello community');
      expect(restored.chats['Contact us']!.single.text, 'Feedback');
      expect(restored.balance, 76001);
      expect(restored.inventory, contains('phoenix'));
      expect(restored.equipped['Cars'], 'phoenix');
      expect(restored.activityData['Family'], 'Flutter family');
    },
  );

  test(
    'Concurrent purchases serialize and reject duplicate spending',
    () async {
      final container = ProviderContainer(
        overrides: [keyValueStoreProvider.overrideWithValue(MemoryStore())],
      );
      addTearDown(container.dispose);
      await container.read(loungeProvider.future);
      final vm = container.read(loungeProvider.notifier);
      await vm.addDemoCoins(100000);
      final first = vm.buy(shopItems.first);
      final duplicate = vm.buy(shopItems.first);
      await expectLater(duplicate, throwsA(isA<AppException>()));
      await first;
      expect(container.read(loungeProvider).requireValue.balance, 76001);
      expect(container.read(loungeProvider).requireValue.inventory, [
        'phoenix',
      ]);
    },
  );

  test(
    'Failed write leaves published state unchanged and later operations recover',
    () async {
      final store = MemoryStore();
      final container = ProviderContainer(
        overrides: [keyValueStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      await container.read(loungeProvider.future);
      final vm = container.read(loungeProvider.notifier);
      store.failWrites = true;
      await expectLater(vm.addDemoCoins(100000), throwsStateError);
      expect(container.read(loungeProvider).requireValue.balance, 0);
      store.failWrites = false;
      await vm.addDemoCoins(100000);
      expect(container.read(loungeProvider).requireValue.balance, 100000);
    },
  );

  test('Gift costs are validated and recorded atomically', () {
    final actions = LoungeActions();
    expect(
      () => actions.sendGift(
        seedState(),
        'room',
        giftItems.firstWhere((g) => g.id == 'peach'),
        1,
      ),
      throwsA(isA<AppException>()),
    );
    final funded = seedState().copyWith(balance: 100);
    final sent = actions.sendGift(
      funded,
      'room',
      giftItems.firstWhere((g) => g.id == 'peach'),
      9,
    );
    expect(sent.balance, 10);
    expect(sent.chats['room']!.single.text, contains('×9'));
    expect(sent.transactions.single.amount, -90);
    expect(
      () => actions.sendGift(
        funded,
        'room',
        giftItems.firstWhere((g) => g.id == 'peach'),
        0,
      ),
      throwsA(isA<AppException>()),
    );
  });

  test(
    'Daily reward cannot repeat; streak advances and resets after a gap',
    () {
      var now = DateTime(2026, 12, 26, 12);
      final actions = LoungeActions(clock: () => now);
      var state = actions.checkIn(seedState());
      expect(state.balance, 0);
      expect(state.inventory, contains('crown'));
      expect(() => actions.checkIn(state), throwsA(isA<AppException>()));
      now = now.add(const Duration(days: 1));
      state = actions.checkIn(state);
      expect(state.checkInDays, 2);
      expect(state.balance, 1000);
      now = now.add(const Duration(days: 2));
      state = actions.checkIn(state);
      expect(state.checkInDays, 1);
      expect(state.balance, 1000);
    },
  );

  test('Incomplete quests and duplicate claims are rejected', () {
    final actions = LoungeActions();
    expect(
      () => actions.claimQuest(seedState(), 'post'),
      throwsA(isA<AppException>()),
    );
    var state = actions.postMoment(
      seedState(),
      'A local story',
      'Daily life',
      '',
    );
    state = actions.claimQuest(state, 'post');
    expect(state.balance, 100);
    expect(
      () => actions.claimQuest(state, 'post'),
      throwsA(isA<AppException>()),
    );
  });

  test('Only one owned room is allowed and follow toggles correctly', () {
    final actions = LoungeActions();
    final own = actions.createRoom(seedState(), 'Our room', '', '🎧');
    expect(
      () => actions.createRoom(own, 'Second room', '', '🎧'),
      throwsA(isA<AppException>()),
    );
    final followed = actions.toggleFollow(own, 'test');
    expect(followed.followedRooms, ['test']);
    expect(actions.toggleFollow(followed, 'test').followedRooms, isEmpty);
  });
  test(
    'Daily quests require today’s activity and membership is not a gift',
    () {
      var now = DateTime(2026, 12, 26, 12);
      final actions = LoungeActions(clock: () => now);
      var state = actions.visit(seedState(), '20016024');
      state = actions.claimQuest(state, 'visit');
      now = now.add(const Duration(days: 1));
      expect(
        () => actions.claimQuest(state, 'visit'),
        throwsA(isA<AppException>()),
      );
      state = actions.addDemoCoins(state, 100000);
      state = actions.subscribe(state, 'VIP', 1);
      expect(
        () => actions.claimQuest(state, 'gift'),
        throwsA(isA<AppException>()),
      );
      expect(
        () => actions.subscribe(state, 'VIP', -1),
        throwsA(isA<AppException>()),
      );
      expect(
        () => actions.subscribe(state, 'VIP', 1),
        throwsA(isA<AppException>()),
      );
    },
  );

  test(
    'Unknown snapshot schemas are rejected without discarding stored data',
    () async {
      final store = MemoryStore();
      await store.write(LocalLoungeRepository.storageKey, '{"version":99}');
      await expectLater(
        LocalLoungeRepository(store).load(),
        throwsFormatException,
      );
      expect(
        await store.read(LocalLoungeRepository.storageKey),
        '{"version":99}',
      );
    },
  );
}
