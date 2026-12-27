import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/firebase/firebase_runtime.dart';
import '../../domain/people.dart';

final remotePeopleProvider = StreamProvider<List<DemoPerson>>((ref) {
  if (!ref.watch(cloudBackendActiveProvider)) return Stream.value(demoPeople);
  ref.watch(firebaseAuthStateProvider);
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return Stream.value([]);
  return FirebaseFirestore.instance
      .collection('profiles')
      .where('registered', isEqualTo: true)
      .limit(100)
      .snapshots()
      .map(
        (s) => s.docs.where((d) => d.id != uid).map((doc) {
          final d = doc.data();
          return DemoPerson(
            doc.id,
            d['name'] as String,
            d['avatar'] as String,
            d['country'] as String,
            d['signature'] as String,
          );
        }).toList(),
      );
});
final peopleListProvider = Provider<List<DemoPerson>>(
  (ref) => ref.watch(remotePeopleProvider).value ?? [],
);
final familyDirectoryProvider = StreamProvider<List<Map<String, dynamic>>>((
  ref,
) {
  if (!ref.watch(cloudBackendActiveProvider)) {
    return Stream.value([
      for (var i = 0; i < 5; i++)
        {
          'id': 'demo$i',
          'name': [
            'Golden Hearts',
            'Moonlight',
            'Voice Friends',
            'Dream House',
            'Together',
          ][i],
          'honor': (5 - i) * 12400,
        },
    ]);
  }
  ref.watch(firebaseAuthStateProvider);
  if (FirebaseAuth.instance.currentUser == null) return Stream.value([]);
  return FirebaseFirestore.instance
      .collection('families')
      .orderBy('honor', descending: true)
      .limit(50)
      .snapshots()
      .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
});
