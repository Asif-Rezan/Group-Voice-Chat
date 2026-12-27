import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../firebase_options.dart';

bool get firebaseActive => Firebase.apps.isNotEmpty;
bool get cloudBackendActive =>
    firebaseActive && const bool.fromEnvironment('USE_CLOUD_BACKEND');
final cloudBackendActiveProvider = Provider<bool>((ref) => cloudBackendActive);
final firebaseActiveProvider = Provider<bool>((ref) => firebaseActive);
final firebaseAuthStateProvider = StreamProvider<User?>(
  (ref) => firebaseActive
      ? FirebaseAuth.instance.authStateChanges()
      : Stream.value(null),
);
Future<void> initializeFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  const host = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
  if (host.isNotEmpty) {
    await FirebaseAuth.instance.useAuthEmulator(host, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(host, 8180);
    FirebaseFunctions.instanceFor(
      region: 'asia-south1',
    ).useFunctionsEmulator(host, 5001);
    await FirebaseStorage.instance.useStorageEmulator(host, 9199);
  }
}
