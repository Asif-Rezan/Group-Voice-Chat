import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/lounge_command.dart';
import '../../domain/lounge_repository.dart';
import '../../domain/models.dart';
import '../local_lounge_repository.dart' show LoungeSnapshot;

abstract interface class RealtimeLoungeRepository implements LoungeRepository {
  Stream<LoungeState> watch();
  Future<void> focusRoom(String? roomId);
  Future<void> dispose();
}

class FirebaseLoungeRepository implements RealtimeLoungeRepository {
  FirebaseLoungeRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
    FirebaseStorage? storage,
  }) : auth = auth ?? FirebaseAuth.instance,
       db = firestore ?? FirebaseFirestore.instance,
       functions =
           functions ?? FirebaseFunctions.instanceFor(region: 'asia-south1'),
       storage = storage ?? FirebaseStorage.instance;
  final FirebaseAuth auth;
  final FirebaseFirestore db;
  final FirebaseFunctions functions;
  final FirebaseStorage storage;
  final controller = StreamController<LoungeState>.broadcast();
  final subscriptions = <StreamSubscription<dynamic>>[];
  final channelSubscriptions = <String, StreamSubscription<dynamic>>{};
  StreamSubscription<dynamic>? roomMessages;
  Map<String, dynamic>? account;
  List<Map<String, dynamic>> rooms = [], moments = [];
  final chats = <String, List<ChatMessage>>{};
  String? activeRoom;
  bool started = false, disposed = false;
  String get uid => auth.currentUser!.uid;
  Future<void> call(String name, Map<String, dynamic> payload) async {
    try {
      await functions.httpsCallable(name).call<void>(payload);
    } on FirebaseFunctionsException catch (e) {
      throw AppException(e.message ?? 'Could not reach the server. Try again.');
    } on FirebaseException {
      throw const AppException('Check your connection and try again.');
    }
  }

  @override
  Future<LoungeState> load() async {
    if (auth.currentUser == null) return const LoungeState();
    final ref = db.doc('accounts/$uid');
    var doc = await ref.get();
    if (!doc.exists) {
      await call('bootstrapAccount', {});
      doc = await ref.get(const GetOptions(source: Source.server));
    }
    account = doc.data();
    final result = await Future.wait([
      db.collection('rooms').limit(100).get(),
      db
          .collection('moments')
          .orderBy('createdAt', descending: true)
          .limit(100)
          .get(),
    ]);
    rooms = result[0].docs.map((d) => {'id': d.id, ...d.data()}).toList();
    moments = result[1].docs.map((d) => {'id': d.id, ...d.data()}).toList();
    return compose();
  }

  LoungeState compose() {
    if (account == null || auth.currentUser == null) return const LoungeState();
    final own = uid;
    final a = {
      ...account!,
      'signedIn': true,
      'rooms': [
        for (final room in rooms)
          {
            'id': room['id'],
            'name': room['name'],
            'description': room['description'] ?? '',
            'country': room['country'] ?? '',
            'avatar': room['avatar'] ?? '🎙️',
            'style': room['style'] ?? 0,
            'people': room['people'] ?? 0,
            'owner': room['ownerUid'] == own,
          },
      ],
      'moments': [
        for (final post in moments)
          {
            ...post,
            'own': post['authorUid'] == own,
            'liked': (account!['likedMomentIds'] as List? ?? []).contains(
              post['id'],
            ),
          },
      ],
      'chats': <String, dynamic>{},
    };
    return LoungeSnapshot.decode(jsonEncode(a)).copyWith(chats: {...chats});
  }

  void publish() {
    if (!disposed && !controller.isClosed && account != null) {
      controller.add(compose());
    }
  }

  void error(Object e, StackTrace st) {
    if (!disposed && !controller.isClosed) {
      controller.addError(
        const AppException(
          'Live updates disconnected. Check your connection and retry.',
        ),
        st,
      );
    }
  }

  @override
  Stream<LoungeState> watch() {
    if (started || auth.currentUser == null) return controller.stream;
    started = true;
    subscriptions.add(
      db.doc('accounts/$uid').snapshots().listen((doc) {
        account = doc.data();
        publish();
      }, onError: error),
    );
    subscriptions.add(
      db.collection('rooms').limit(100).snapshots().listen((snap) {
        rooms = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
        publish();
      }, onError: error),
    );
    subscriptions.add(
      db
          .collection('moments')
          .orderBy('createdAt', descending: true)
          .limit(100)
          .snapshots()
          .listen((snap) {
            moments = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
            publish();
          }, onError: error),
    );
    subscriptions.add(
      db
          .collection('channels')
          .where('members', arrayContains: uid)
          .orderBy('updatedAt', descending: true)
          .limit(30)
          .snapshots()
          .listen((snap) {
            final ids = snap.docs.map((d) => d.id).toSet();
            for (final id in channelSubscriptions.keys.toList()) {
              if (!ids.contains(id)) {
                channelSubscriptions.remove(id)?.cancel();
              }
            }
            final allowedKeys = <String>{};
            for (final doc in snap.docs) {
              final data = doc.data();
              final members = List<String>.from(data['members'] as List);
              final key = data['kind'] == 'family'
                  ? 'family:${data['familyId']}'
                  : 'user:${members.firstWhere((id) => id != uid, orElse: () => uid)}';
              allowedKeys.add(key);
              if (channelSubscriptions.containsKey(doc.id)) continue;
              channelSubscriptions[doc.id] = doc.reference
                  .collection('messages')
                  .orderBy('time', descending: true)
                  .limit(50)
                  .snapshots()
                  .listen((messages) {
                    chats[key] = decodeMessages(messages);
                    publish();
                  }, onError: error);
            }
            chats.removeWhere(
              (key, _) => key != activeRoom && !allowedKeys.contains(key),
            );
            publish();
          }, onError: error),
    );
    return controller.stream;
  }

  List<ChatMessage> decodeMessages(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) => snapshot.docs.reversed.map((doc) {
    final d = doc.data();
    return ChatMessage(
      text: d['text'] as String,
      mine: d['senderUid'] == uid,
      time: DateTime.parse(d['time'] as String),
    );
  }).toList();
  @override
  Future<void> focusRoom(String? roomId) async {
    await roomMessages?.cancel();
    roomMessages = null;
    if (activeRoom != null) chats.remove(activeRoom);
    activeRoom = roomId;
    if (roomId != null) {
      roomMessages = db
          .collection('rooms/$roomId/messages')
          .orderBy('time', descending: true)
          .limit(80)
          .snapshots()
          .listen((snap) {
            chats[roomId] = decodeMessages(snap);
            publish();
          }, onError: error);
    }
  }

  Future<String> upload(String value) async {
    if (!value.startsWith('data:image/')) return value;
    final bytes = base64Decode(value.split(',').last);
    if (bytes.length > 1024 * 1024) {
      throw const AppException('Choose a photo smaller than 1 MB.');
    }
    final type = value.substring(5, value.indexOf(';'));
    final ref = storage.ref(
      'users/$uid/${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 30)}',
    );
    try {
      await ref.putData(bytes, SettableMetadata(contentType: type));
      return ref.getDownloadURL();
    } on FirebaseException {
      throw const AppException(
        'Could not upload this photo. Check storage setup and your connection.',
      );
    }
  }

  Map<String, dynamic> profile(UserProfile u) => {
    'name': u.name,
    'gender': u.gender,
    'birthday': u.birthday,
    'country': u.country,
    'signature': u.signature,
    'avatar': u.avatar,
  };
  @override
  Future<LoungeState> execute(LoungeCommand command) async {
    if (command is SignOut) {
      await auth.signOut();
      return const LoungeState();
    }
    if (auth.currentUser == null) {
      throw const AppException('Sign in to continue.');
    }
    final (type, payload) = switch (command) {
      SignOut() => throw StateError('Sign-out was already handled.'),
      SignIn(:final user) || UpdateProfile(:final user) => (
        'profile',
        {
          'user': {...profile(user), 'avatar': await upload(user.avatar)},
        },
      ),
      ToggleFollow(:final id) => ('follow', {'id': id}),
      VisitRoom(:final id) => ('visit', {'id': id}),
      CreateRoom(:final name, :final description, :final emoji) => (
        'createRoom',
        {'name': name, 'description': description, 'emoji': emoji},
      ),
      PublishMoment(:final content, :final topic, :final illustration) => (
        'publish',
        {
          'content': content,
          'topic': topic,
          'illustration': await upload(illustration),
        },
      ),
      ToggleLike(:final id) => ('like', {'id': id}),
      DeleteMoment(:final id) => ('deleteMoment', {'id': id}),
      SendMessage(:final conversation, :final text) => (
        'message',
        {'conversation': conversation, 'text': text},
      ),
      AddDemoCoins(:final amount) => ('demoCoins', {'amount': amount}),
      PurchaseItem(:final item) => ('buy', {'id': item.id}),
      EquipItem(:final item) => ('equip', {'id': item.id}),
      SendGift(:final roomId, :final gift, :final quantity) => (
        'gift',
        {'roomId': roomId, 'id': gift.id, 'quantity': quantity},
      ),
      CheckIn() => ('checkIn', <String, dynamic>{}),
      ClaimQuest(:final id) => ('quest', {'id': id}),
      UpdateSettings(
        :final giftNotice,
        :final relationshipDisplay,
        :final language,
      ) =>
        (
          'settings',
          {
            'giftNotice': ?giftNotice,
            'relationshipDisplay': ?relationshipDisplay,
            'language': ?language,
          },
        ),
      SaveActivity(:final key, :final value) => (
        'activity',
        {'key': key, 'value': value},
      ),
      ActivateMembership(:final membership, :final level) => (
        'membership',
        {'membership': membership, 'level': level},
      ),
      ClaimWelcomePack() => ('welcome', <String, dynamic>{}),
      FarmAction(:final action, :final plot, :final crop) => (
        'farm',
        {'action': action, 'plot': plot, 'crop': crop},
      ),
      CommunityAction(:final action, :final fields) => (
        'community',
        {'action': action, 'fields': fields},
      ),
    };
    final id =
        '${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 30)}';
    await call('loungeCommand', {
      'type': type,
      'payload': payload,
      'requestId': id,
    });
    return load();
  }

  @override
  Future<LoungeState> reset() async {
    throw const AppException(
      'Account deletion requires a recent sign-in. Contact support until the deletion service is configured.',
    );
  }

  @override
  Future<void> clear() => dispose();
  @override
  Future<void> dispose() async {
    disposed = true;
    await Future.wait([
      ...subscriptions.map((s) => s.cancel()),
      ...channelSubscriptions.values.map((s) => s.cancel()),
      if (roomMessages != null) roomMessages!.cancel(),
    ]);
    await controller.close();
  }
}
