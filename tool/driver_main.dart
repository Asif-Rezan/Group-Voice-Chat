// Isolated UI review fixture. Never connects to Firebase or modifies saved data.
import 'package:flutter/widgets.dart';
import 'package:flutter_driver/driver_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:group_voice_chat/app/app.dart';
import 'package:group_voice_chat/core/storage/key_value_store.dart';
import 'package:group_voice_chat/features/lounge/data/local_lounge_repository.dart';
import 'package:group_voice_chat/features/lounge/domain/models.dart';

class ReviewStore implements KeyValueStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}

Future<void> main() async {
  enableFlutterDriverExtension();
  final store = ReviewStore();
  await LocalLoungeRepository(store).save(
    seedState().copyWith(
      user: const UserProfile(name: 'Reference review', registered: true),
      signedIn: true,
      balance: 50000,
      lastCheckIn: DateTime.now().toIso8601String().substring(0, 10),
    ),
  );
  runApp(
    ProviderScope(
      overrides: [keyValueStoreProvider.overrideWithValue(store)],
      child: const VoiceChatApp(),
    ),
  );
}
