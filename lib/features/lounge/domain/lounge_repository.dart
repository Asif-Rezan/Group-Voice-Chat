import 'models.dart';
import 'lounge_command.dart';

/// Backend boundary. Remote adapters can replace local persistence without UI changes.
abstract interface class LoungeRepository {
  Future<LoungeState> load();
  Future<LoungeState> execute(LoungeCommand command);
  Future<LoungeState> reset();
  Future<void> clear();
}
