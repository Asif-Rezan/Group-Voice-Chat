import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/firebase/firebase_runtime.dart';
import '../../data/firebase/firebase_lounge_repository.dart';
import '../../data/firebase/firebase_identity_local_repository.dart';
import '../../../calling/data/firebase_room_audio.dart';
import '../../../../core/storage/key_value_store.dart';
import '../../data/local_lounge_repository.dart';
import '../../domain/lounge_actions.dart';
import '../../domain/lounge_command.dart';
import '../../domain/lounge_repository.dart';
import '../../domain/models.dart';

final loungeActionsProvider = Provider<LoungeActions>((ref) => LoungeActions());
final loungeRepositoryProvider = Provider<LoungeRepository>((ref) {
  if (ref.watch(firebaseActiveProvider)) {
    ref.watch(firebaseAuthStateProvider);
    if (!cloudBackendActive) {
      return FirebaseIdentityLocalRepository(ref.watch(keyValueStoreProvider));
    }
    final repository = FirebaseLoungeRepository();
    ref.onDispose(() {
      unawaited(repository.dispose());
    });
    return repository;
  }
  return LocalLoungeRepository(
    ref.watch(keyValueStoreProvider),
    actions: ref.watch(loungeActionsProvider),
  );
});
final loungeProvider = AsyncNotifierProvider<LoungeViewModel, LoungeState>(
  LoungeViewModel.new,
);

class LoungeViewModel extends AsyncNotifier<LoungeState> {
  Future<void> _pending = Future.value();
  @override
  Future<LoungeState> build() async {
    final repository = ref.watch(loungeRepositoryProvider);
    final initial = await repository.load();
    if (repository is RealtimeLoungeRepository && ref.mounted) {
      final subscription = repository.watch().listen(
        (next) {
          if (ref.mounted) state = AsyncData(next);
        },
        onError: (Object error, StackTrace stack) {
          if (ref.mounted) state = AsyncError(error, stack);
        },
      );
      ref.onDispose(() => unawaited(subscription.cancel()));
    }
    return initial;
  }

  Future<void> focusRoom(String? roomId) async {
    final repository = ref.read(loungeRepositoryProvider);
    if (repository is RealtimeLoungeRepository) {
      await repository.focusRoom(roomId);
    }
  }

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
  Future<void> signOut() async {
    if (cloudBackendActive) await ref.read(roomAudioProvider.notifier).leave();
    await _execute(const SignOut());
  }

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
  Future<void> farmAction(
    String action, {
    int plot = 0,
    String crop = 'wheat',
  }) => _execute(FarmAction(action, plot: plot, crop: crop));
  Future<void> communityAction(
    String action, [
    Map<String, String> fields = const {},
  ]) => _execute(CommunityAction(action, fields));
  Future<void> subscribe(String membership, int level) =>
      _execute(ActivateMembership(membership, level));
  Future<void> resetLocalAccount() => _run((repository) => repository.reset());
}
