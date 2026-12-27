import '../../../core/errors/app_exception.dart';
import 'models.dart';
import 'farm.dart';
import 'community_actions.dart';
import 'people.dart';

/// Pure Dart application use cases. Inject a clock for deterministic reward tests.
class LoungeActions {
  LoungeActions({DateTime Function()? clock}) : clock = clock ?? DateTime.now;
  final DateTime Function() clock;
  LoungeState signIn(LoungeState s, UserProfile user) {
    _validateProfile(user);
    return s.copyWith(user: user.copyWith(registered: true), signedIn: true);
  }

  void _validateProfile(UserProfile user) {
    if (user.name.trim().isEmpty || user.name.length > 24) {
      throw const AppException('Nickname must be 1 to 24 characters.');
    }
    if (user.country.isEmpty) throw const AppException('Choose a country.');
  }

  LoungeState signOut(LoungeState s) => s.copyWith(signedIn: false);
  LoungeState updateProfile(LoungeState s, UserProfile user) {
    _validateProfile(user);
    return s.copyWith(user: user);
  }

  LoungeState toggleFollow(LoungeState s, String id) => s.copyWith(
    followedRooms: s.followedRooms.contains(id)
        ? s.followedRooms.where((r) => r != id).toList()
        : [...s.followedRooms, id],
  );
  LoungeState visit(LoungeState s, String id) => s.copyWith(
    visitedRooms: [id, ...s.visitedRooms.where((r) => r != id)],
    activityData: {...s.activityData, 'lastVisitDate': _day(clock())},
  );
  LoungeState createRoom(
    LoungeState s,
    String name,
    String description,
    String emoji,
  ) {
    if (name.trim().isEmpty) throw const AppException('Enter a room name.');
    if (s.rooms.any((r) => r.owner)) {
      throw const AppException('You already have a room. Open it from Mine.');
    }
    return s.copyWith(
      rooms: [
        ChatRoom(
          id: clock().microsecondsSinceEpoch.toString(),
          name: name.trim(),
          description: description.trim(),
          avatar: emoji,
          owner: true,
          people: 1,
          style: 3,
        ),
        ...s.rooms,
      ],
    );
  }

  LoungeState postMoment(
    LoungeState s,
    String content,
    String topic,
    String illustration,
  ) {
    if (content.trim().isEmpty || content.trim().length > 200) {
      throw const AppException('Write between 1 and 200 characters.');
    }
    return s.copyWith(
      moments: [
        Moment(
          id: clock().microsecondsSinceEpoch.toString(),
          author: s.user.name,
          content: content.trim(),
          topic: topic,
          avatar: s.user.avatar,
          illustration: illustration,
          createdAt: clock(),
        ),
        ...s.moments,
      ],
    );
  }

  LoungeState toggleLike(LoungeState s, String id) => s.copyWith(
    moments: [for (final p in s.moments) p.id == id ? p.toggleLike() : p],
    activityData: {...s.activityData, 'lastLikeDate': _day(clock())},
  );
  LoungeState deleteMoment(LoungeState s, String id) =>
      s.copyWith(moments: s.moments.where((p) => p.id != id).toList());
  LoungeState sendMessage(LoungeState s, String conversation, String text) {
    if (text.trim().isEmpty) return s;
    final person = demoPeople.where((p) => p.name == conversation).firstOrNull;
    if (person != null && s.activityData['blocked:${person.id}'] == 'yes') {
      throw const AppException('Unblock this profile before messaging.');
    }
    if (text.length > 2000) {
      throw const AppException('Messages can contain up to 2000 characters.');
    }

    return s.copyWith(
      chats: {
        ...s.chats,
        conversation: [
          ...?s.chats[conversation],
          ChatMessage(text: text.trim(), mine: true, time: clock()),
        ],
      },
    );
  }

  LoungeState addDemoCoins(LoungeState s, int amount) {
    if (!{
      25000,
      50000,
      250000,
      100000,
      500000,
      1000000,
      3000000,
      5000000,
      10000000,
    }.contains(amount)) {
      throw const AppException('Choose a coin package.');
    }
    return _credit(s, amount, 'Demo recharge');
  }

  LoungeState buy(LoungeState s, ShopItem item) {
    if (s.inventory.contains(item.id)) {
      throw const AppException('This item is already in your dress-up bag.');
    }
    if (s.balance < item.price) {
      throw const AppException('Not enough coins. Add demo coins in Wallet.');
    }
    return _credit(
      s,
      -item.price,
      'Purchased ${item.name}',
    ).copyWith(inventory: [...s.inventory, item.id]);
  }

  LoungeState equip(LoungeState s, ShopItem item) {
    if (!s.inventory.contains(item.id)) {
      throw const AppException('Purchase this item first.');
    }
    return s.copyWith(equipped: {...s.equipped, item.category: item.id});
  }

  LoungeState sendGift(
    LoungeState s,
    String roomId,
    ShopItem gift,
    int quantity,
  ) {
    if (quantity < 1 || quantity > 99) {
      throw const AppException('Choose 1 to 99 gifts.');
    }
    final cost = gift.price * quantity;
    if (s.balance < cost) {
      throw const AppException('Not enough coins. Add demo coins in Wallet.');
    }
    final next = _credit(s, -cost, 'Gift · ${gift.name} ×$quantity');
    return next.copyWith(
      chats: {
        ...next.chats,
        roomId: [
          ...?next.chats[roomId],
          ChatMessage(
            text: 'sent ${gift.emoji} ${gift.name} ×$quantity',
            mine: true,
            time: clock(),
          ),
        ],
      },
    );
  }

  LoungeState checkIn(LoungeState s) {
    final now = clock();
    final today = _day(now);
    if (s.lastCheckIn == today) {
      throw const AppException('You have already signed in today.');
    }
    final streak = s.lastCheckIn == _day(now.subtract(const Duration(days: 1)))
        ? s.checkInDays % 7 + 1
        : 1;
    final reward = streak == 2
        ? 1000
        : streak == 7
        ? 5000
        : 0;
    final itemId = switch (streak) {
      1 => 'crown',
      3 => 'bubble',
      4 => 'wings',
      5 => 'rainbow',
      6 => 'phoenix',
      _ => null,
    };
    final next = reward > 0
        ? _credit(s, reward, 'Daily sign-in · day $streak')
        : s;
    return next.copyWith(
      lastCheckIn: today,
      checkInDays: streak,
      inventory: itemId == null || s.inventory.contains(itemId)
          ? s.inventory
          : [...s.inventory, itemId],
    );
  }

  LoungeState claimQuest(LoungeState s, String id) {
    final key = '${_day(clock())}:$id';
    if (s.claimedQuests.contains(key)) {
      throw const AppException('Reward already claimed today.');
    }
    final complete = switch (id) {
      'visit' => s.activityData['lastVisitDate'] == _day(clock()),
      'post' => s.moments.any((p) => _day(p.createdAt) == _day(clock())),
      'like' =>
        s.activityData['lastLikeDate'] == _day(clock()) &&
            s.moments.where((p) => p.liked).length >= 5,
      'mic' =>
        (int.tryParse(s.activityData['mic:${_day(clock())}'] ?? '') ?? 0) >= 15,
      'game' =>
        (int.tryParse(s.activityData['games:${_day(clock())}'] ?? '') ?? 0) >=
            3,
      'pk' => s.activityData['pkDate'] == _day(clock()),
      'speaker' => s.activityData['speakerDate'] == _day(clock()),
      'gift' =>
        s.transactions
                .where(
                  (t) =>
                      t.label.startsWith('Gift ·') &&
                      _day(t.time) == _day(clock()),
                )
                .fold<int>(0, (total, t) => total - t.amount) >=
            10000,
      _ => false,
    };
    if (!complete) {
      throw const AppException(
        'Complete this task first to claim your reward.',
      );
    }
    return _credit(
      s,
      id == 'gift'
          ? 500
          : {'mic', 'pk'}.contains(id)
          ? 200
          : 100,
      'Quest reward',
    ).copyWith(claimedQuests: [...s.claimedQuests, key]);
  }

  LoungeState settings(
    LoungeState s, {
    bool? giftNotice,
    bool? relationshipDisplay,
    String? language,
  }) => s.copyWith(
    giftNotice: giftNotice,
    relationshipDisplay: relationshipDisplay,
    language: language,
  );
  LoungeState communityAction(
    LoungeState s,
    String action,
    Map<String, String> fields,
  ) => updateCommunity(s, action, fields, clock());

  LoungeState farmAction(
    LoungeState s,
    String action, {
    int plot = 0,
    String crop = 'wheat',
  }) {
    final farm = FarmState.decode(s.activityData['farm.v1']);
    final next = farm.act(action, plot: plot, crop: crop, now: clock());
    final data = {...s.activityData, 'farm.v1': next.encode()};
    if (action == 'harvest') {
      final key = 'games:${_day(clock())}';
      data[key] = '${(int.tryParse(data[key] ?? '') ?? 0) + 1}';
    }
    return s.copyWith(activityData: data);
  }

  LoungeState saveActivity(LoungeState s, String key, String value) {
    final data = {...s.activityData, key: value};
    final today = _day(clock());
    if (key == 'World Speaker') data['speakerDate'] = today;
    if (key == 'Room PK') data['pkDate'] = today;
    if (key == 'Local Games') {
      data['games:$today'] =
          '${(int.tryParse(data['games:$today'] ?? '') ?? 0) + 1}';
    }
    if (key == 'Mic Minute') {
      data['mic:$today'] =
          '${(int.tryParse(data['mic:$today'] ?? '') ?? 0) + 1}';
    }
    return s.copyWith(activityData: data);
  }

  LoungeState subscribe(LoungeState s, String membership, int level) {
    if (!{'VIP', 'SVIP'}.contains(membership) || level < 1 || level > 8) {
      throw const AppException('Choose a valid membership tier.');
    }
    if (s.activityData[membership] == '$level') {
      throw const AppException('This membership tier is already active.');
    }
    final cost = level * 10000;
    if (s.balance < cost) {
      throw const AppException('Not enough coins. Add demo coins in Wallet.');
    }
    return _credit(
      s,
      -cost,
      '$membership$level membership',
    ).copyWith(activityData: {...s.activityData, membership: '$level'});
  }

  LoungeState claimWelcomePack(LoungeState s) {
    if (s.activityData['newcomer'] == 'claimed') {
      throw const AppException('Newcomer gifts already claimed.');
    }
    return s.copyWith(
      inventory: {...s.inventory, 'crown', 'wings', 'phoenix'}.toList(),
      activityData: {...s.activityData, 'newcomer': 'claimed', 'VIP': '1'},
    );
  }

  LoungeState _credit(LoungeState s, int amount, String label) => s.copyWith(
    balance: s.balance + amount,
    transactions: [
      CoinTransaction(label: label, amount: amount, time: clock()),
      ...s.transactions,
    ],
  );
  String _day(DateTime date) => date.toIso8601String().substring(0, 10);
}
