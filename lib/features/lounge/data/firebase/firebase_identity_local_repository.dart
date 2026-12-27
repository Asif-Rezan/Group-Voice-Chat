import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/storage/key_value_store.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/lounge_repository.dart';
import '../../domain/lounge_command.dart';
import '../../domain/lounge_actions.dart';
import '../../domain/models.dart';
import '../local_lounge_repository.dart';

/// Real Firebase identity with per-account device data while paid backend
/// deployment is pending. Never substitutes for server-authoritative operations.
class FirebaseIdentityLocalRepository implements LoungeRepository {
  FirebaseIdentityLocalRepository(this.store);
  final KeyValueStore store;
  FirebaseAuth get auth => FirebaseAuth.instance;
  LocalLoungeRepository get local =>
      LocalLoungeRepository(_AccountStore(store, auth.currentUser!.uid));
  @override
  Future<LoungeState> load() async {
    final user = auth.currentUser;
    if (user == null) return const LoungeState();
    final s = await local.load();
    final u = s.user;
    return s.copyWith(
      signedIn: true,
      user: UserProfile(
        id: user.uid,
        name: u.registered ? u.name : user.displayName ?? 'New friend',
        gender: u.gender,
        birthday: u.birthday,
        country: u.country,
        signature: u.signature,
        avatar: u.avatar,
        registered: u.registered,
      ),
    );
  }

  @override
  Future<LoungeState> execute(LoungeCommand command) async {
    if (command is SignOut) {
      await auth.signOut();
      return const LoungeState();
    }
    if (auth.currentUser == null) {
      throw const AppException('Sign in to continue.');
    }
    final current = await load();
    final next = command.apply(LoungeActions(), current);
    await local.save(next);
    return next;
  }

  @override
  Future<LoungeState> reset() async {
    throw const AppException(
      'Account deletion will be available after the cloud backend is connected.',
    );
  }

  @override
  Future<void> clear() async {
    if (auth.currentUser != null) await local.clear();
  }
}

class _AccountStore implements KeyValueStore {
  _AccountStore(this.base, this.uid);
  final KeyValueStore base;
  final String uid;
  String key(String value) => 'firebase.$uid.$value';
  @override
  Future<String?> read(String value) => base.read(key(value));
  @override
  Future<void> write(String value, String data) => base.write(key(value), data);
  @override
  Future<void> remove(String value) => base.remove(key(value));
}
