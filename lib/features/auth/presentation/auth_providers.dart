import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/storage/key_value_store.dart';
import '../data/local_auth_repository.dart';
import '../domain/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => LocalAuthRepository(ref.watch(keyValueStoreProvider)),
);

class AuthUiState {
  const AuthUiState({this.busy = false, this.error});
  final bool busy;
  final Object? error;
}

final authViewModelProvider = NotifierProvider<AuthViewModel, AuthUiState>(
  AuthViewModel.new,
);

class AuthViewModel extends Notifier<AuthUiState> {
  @override
  AuthUiState build() => const AuthUiState();
  Future<T> _run<T>(Future<T> Function(AuthRepository) action) async {
    state = const AuthUiState(busy: true);
    try {
      final result = await action(ref.read(authRepositoryProvider));
      if (ref.mounted) state = const AuthUiState();
      return result;
    } catch (error) {
      if (ref.mounted) state = AuthUiState(error: error);
      rethrow;
    }
  }

  Future<void> setPassword(String id, String password) =>
      _run((r) => r.setPassword(id, password));
  Future<bool> verifyPassword(String id, String password) =>
      _run((r) => r.verifyPassword(id, password));
  Future<RecoveryChallenge> requestRecovery(String id) =>
      _run((r) => r.requestRecovery(id));
  Future<void> resetPassword(String id, String code, String password) =>
      _run((r) => r.resetPassword(id, code, password));
}
