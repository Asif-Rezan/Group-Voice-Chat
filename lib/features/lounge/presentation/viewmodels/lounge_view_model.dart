import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/storage/key_value_store.dart';
import '../../data/local_lounge_repository.dart';
import '../../domain/lounge_actions.dart';
import '../../domain/lounge_command.dart';
import '../../domain/lounge_repository.dart';
import '../../domain/models.dart';

final loungeActionsProvider = Provider<LoungeActions>((ref) => LoungeActions());
final loungeRepositoryProvider = Provider<LoungeRepository>(
  (ref) => LocalLoungeRepository(
    ref.watch(keyValueStoreProvider),
    actions: ref.watch(loungeActionsProvider),
  ),
);
final loungeProvider = AsyncNotifierProvider<LoungeViewModel, LoungeState>(
  LoungeViewModel.new,
);

class LoungeViewModel extends AsyncNotifier<LoungeState> {
  Future<void> _pending = Future.value();
  @override
  Future<LoungeState> build() => ref.watch(loungeRepositoryProvider).load();

  // Serialize commands; publish only after persistence succeeds.
  Future<void> _run(Future<LoungeState> Function(LoungeRepository) request) {
    final operation = _pending.then((_) async {
      final next = await request(ref.read(loungeRepositoryProvider));
      if (ref.mounted) state = AsyncData(next);
    });
    _pending = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace stack) {},
    );
    return operation;
  }

  Future<void> _execute(LoungeCommand command) =>
      _run((repository) => repository.execute(command));
  Future<void> refresh() => _run((repository) => repository.load());
  Future<void> signIn(UserProfile user) => _execute(SignIn(user));
  Future<void> signOut() => _execute(const SignOut());
  Future<void> updateProfile(UserProfile user) => _execute(UpdateProfile(user));
  Future<void> toggleFollow(String id) => _execute(ToggleFollow(id));
  Future<void> visit(String id) => _execute(VisitRoom(id));
  Future<void> createRoom(String name, String description, String emoji) =>
      _execute(CreateRoom(name, description, emoji));
  Future<void> postMoment(String content, String topic, String illustration) =>
      _execute(PublishMoment(content, topic, illustration));
  Future<void> toggleLike(String id) => _execute(ToggleLike(id));
  Future<void> deleteMoment(String id) => _execute(DeleteMoment(id));
  Future<void> sendMessage(String conversation, String text) =>
      _execute(SendMessage(conversation, text));
  Future<void> addDemoCoins(int amount) => _execute(AddDemoCoins(amount));
  Future<void> buy(ShopItem item) => _execute(PurchaseItem(item));
  Future<void> equip(ShopItem item) => _execute(EquipItem(item));
  Future<void> sendGift(String roomId, ShopItem gift, int quantity) =>
      _execute(SendGift(roomId, gift, quantity));
  Future<void> claimWelcomePack() => _execute(const ClaimWelcomePack());
  Future<void> checkIn() => _execute(const CheckIn());
  Future<void> claimQuest(String id) => _execute(ClaimQuest(id));
  Future<void> settings({
    bool? giftNotice,
    bool? relationshipDisplay,
    String? language,
  }) => _execute(
    UpdateSettings(
      giftNotice: giftNotice,
      relationshipDisplay: relationshipDisplay,
      language: language,
    ),
  );
  Future<void> saveActivity(String key, String value) =>
      _execute(SaveActivity(key, value));
  Future<void> subscribe(String membership, int level) =>
      _execute(ActivateMembership(membership, level));
  Future<void> resetLocalAccount() => _run((repository) => repository.reset());
}
