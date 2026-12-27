import 'dart:convert';
import '../../auth/data/local_auth_repository.dart';
import '../../../core/storage/key_value_store.dart';
import '../domain/lounge_repository.dart';
import '../domain/models.dart';
import '../domain/lounge_command.dart';
import '../domain/lounge_actions.dart';

class LocalLoungeRepository implements LoungeRepository {
  LocalLoungeRepository(this.store, {LoungeActions? actions})
    : actions = actions ?? LoungeActions();
  final LoungeActions actions;
  final KeyValueStore store;
  static const storageKey = 'lounge.snapshot.v1';
  @override
  Future<LoungeState> load() async {
    final raw = await store.read(storageKey);
    return raw == null ? seedState() : LoungeSnapshot.decode(raw);
  }

  Future<void> save(LoungeState state) =>
      store.write(storageKey, LoungeSnapshot.encode(state));
  @override
  Future<LoungeState> execute(LoungeCommand command) async {
    final next = command.apply(actions, await load());
    await save(next);
    return next;
  }

  @override
  Future<LoungeState> reset() async {
    final next = seedState();
    await store.remove(LocalAuthRepository.storageKey);
    await save(next);
    return next;
  }

  @override
  Future<void> clear() => store.remove(storageKey);
}

LoungeState seedState() => LoungeState(
  rooms: const [
    ChatRoom(
      id: '20010001',
      name: 'বাংলাদেশ অফিসিয়াল',
      description: 'আড্ডা, বন্ধুত্ব আর নতুন গল্প…',
      people: 1889,
      avatar: '👑',
      style: 1,
    ),
    ChatRoom(id: '20016024', name: 'rempmX', people: 5, avatar: '🌿'),
    ChatRoom(
      id: '20015986',
      name: 'Sk RaSeL',
      people: 10,
      avatar: '🎧',
      style: 2,
    ),
    ChatRoom(
      id: '20015953',
      name: '👸 🦋 M-33 🦋 👸',
      description: '🦋🌈🎶🦋',
      people: 21,
      avatar: '🦋',
      style: 3,
    ),
    ChatRoom(
      id: '20015940',
      name: 'ST ULxv',
      people: 3,
      avatar: '🌊',
      style: 4,
    ),
    ChatRoom(
      id: '20015888',
      name: 'Midnight friends',
      description: 'Good vibes. Great conversations.',
      people: 16,
      avatar: '🌙',
      style: 2,
    ),
  ],
);

/// DTO mapping is isolated from domain entities and presentation.
abstract final class LoungeSnapshot {
  static String encode(LoungeState s) => jsonEncode({
    'version': 1,
    'activityData': s.activityData,
    'user': {
      'name': s.user.name,
      'id': s.user.id,
      'gender': s.user.gender,
      'birthday': s.user.birthday,
      'country': s.user.country,
      'signature': s.user.signature,
      'avatar': s.user.avatar,
      'registered': s.user.registered,
    },
    'signedIn': s.signedIn,
    'balance': s.balance,
    'rooms': [
      for (final r in s.rooms)
        {
          'id': r.id,
          'name': r.name,
          'description': r.description,
          'country': r.country,
          'people': r.people,
          'avatar': r.avatar,
          'style': r.style,
          'owner': r.owner,
        },
    ],
    'followed': s.followedRooms,
    'visited': s.visitedRooms,
    'moments': [
      for (final p in s.moments)
        {
          'id': p.id,
          'author': p.author,
          'content': p.content,
          'createdAt': p.createdAt.toIso8601String(),
          'topic': p.topic,
          'avatar': p.avatar,
          'likes': p.likes,
          'liked': p.liked,
          'own': p.own,
          'illustration': p.illustration,
        },
    ],
    'chats': s.chats.map(
      (key, messages) => MapEntry(key, [
        for (final m in messages)
          {'text': m.text, 'mine': m.mine, 'time': m.time.toIso8601String()},
      ]),
    ),
    'transactions': [
      for (final t in s.transactions)
        {
          'label': t.label,
          'amount': t.amount,
          'time': t.time.toIso8601String(),
        },
    ],
    'inventory': s.inventory,
    'equipped': s.equipped,
    'quests': s.claimedQuests,
    'lastCheckIn': s.lastCheckIn,
    'checkInDays': s.checkInDays,
    'giftNotice': s.giftNotice,
    'relationshipDisplay': s.relationshipDisplay,
    'language': s.language,
  });

  static LoungeState decode(String raw) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    if (j['version'] != 1) {
      throw const FormatException('Unsupported local snapshot version');
    }
    final u = j['user'] as Map<String, dynamic>;
    return LoungeState(
      activityData: Map<String, String>.from(j['activityData'] as Map? ?? {}),
      user: UserProfile(
        name: u['name'] as String,
        id: u['id'] as String,
        gender: u['gender'] as String,
        birthday: u['birthday'] as String,
        country: u['country'] as String,
        signature: u['signature'] as String,
        avatar: u['avatar'] as String,
        registered: u['registered'] as bool,
      ),
      signedIn: j['signedIn'] as bool,
      balance: j['balance'] as int,
      rooms: [
        for (final r in j['rooms'] as List)
          ChatRoom(
            id: r['id'] as String,
            name: r['name'] as String,
            description: r['description'] as String,
            country: r['country'] as String,
            people: r['people'] as int,
            avatar: r['avatar'] as String,
            style: r['style'] as int,
            owner: r['owner'] as bool,
          ),
      ],
      followedRooms: List<String>.from(j['followed'] as List),
      visitedRooms: List<String>.from(j['visited'] as List),
      moments: [
        for (final p in j['moments'] as List)
          Moment(
            id: p['id'] as String,
            author: p['author'] as String,
            content: p['content'] as String,
            createdAt: DateTime.parse(p['createdAt'] as String),
            topic: p['topic'] as String,
            avatar: p['avatar'] as String,
            likes: p['likes'] as int,
            liked: p['liked'] as bool,
            own: p['own'] as bool? ?? true,
            illustration: p['illustration'] as String,
          ),
      ],
      chats: (j['chats'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, [
          for (final m in value as List)
            ChatMessage(
              text: m['text'] as String,
              mine: m['mine'] as bool,
              time: DateTime.parse(m['time'] as String),
            ),
        ]),
      ),
      transactions: [
        for (final t in j['transactions'] as List)
          CoinTransaction(
            label: t['label'] as String,
            amount: t['amount'] as int,
            time: DateTime.parse(t['time'] as String),
          ),
      ],
      inventory: List<String>.from(j['inventory'] as List),
      equipped: Map<String, String>.from(j['equipped'] as Map),
      claimedQuests: List<String>.from(j['quests'] as List),
      lastCheckIn: j['lastCheckIn'] as String,
      checkInDays: j['checkInDays'] as int,
      giftNotice: j['giftNotice'] as bool,
      relationshipDisplay: j['relationshipDisplay'] as bool,
      language: j['language'] as String,
    );
  }
}
