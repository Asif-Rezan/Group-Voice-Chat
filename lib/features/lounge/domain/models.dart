class UserProfile {
  const UserProfile({
    this.name = 'New friend',
    this.id = '20170001',
    this.gender = 'Male',
    this.birthday = '1998-03-07',
    this.country = 'Bangladesh',
    this.signature = 'welcome home',
    this.avatar = '🧑',
    this.registered = false,
  });
  final String name, id, gender, birthday, country, signature, avatar;
  final bool registered;
  UserProfile copyWith({
    String? name,
    String? gender,
    String? birthday,
    String? country,
    String? signature,
    String? avatar,
    bool? registered,
  }) => UserProfile(
    name: name ?? this.name,
    id: id,
    gender: gender ?? this.gender,
    birthday: birthday ?? this.birthday,
    country: country ?? this.country,
    signature: signature ?? this.signature,
    avatar: avatar ?? this.avatar,
    registered: registered ?? this.registered,
  );
}

class ChatRoom {
  const ChatRoom({
    required this.id,
    required this.name,
    this.description = 'welcome home',
    this.country = '🇧🇩',
    this.people = 5,
    this.avatar = '🌿',
    this.style = 0,
    this.owner = false,
  });
  final String id, name, description, country, avatar;
  final int people, style;
  final bool owner;
}

class Moment {
  const Moment({
    required this.id,
    required this.author,
    required this.content,
    required this.createdAt,
    this.topic = 'Daily life',
    this.avatar = '🧑',
    this.likes = 0,
    this.liked = false,
    this.illustration = '',
  });
  final String id, author, content, topic, avatar, illustration;
  final DateTime createdAt;
  final int likes;
  final bool liked;
  Moment toggleLike() => Moment(
    id: id,
    author: author,
    content: content,
    createdAt: createdAt,
    topic: topic,
    avatar: avatar,
    illustration: illustration,
    likes: likes + (liked ? -1 : 1),
    liked: !liked,
  );
}

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.mine,
    required this.time,
  });
  final String text;
  final bool mine;
  final DateTime time;
}

class CoinTransaction {
  const CoinTransaction({
    required this.label,
    required this.amount,
    required this.time,
  });
  final String label;
  final int amount;
  final DateTime time;
}

class ShopItem {
  const ShopItem(this.id, this.name, this.emoji, this.price, this.category);
  final String id, name, emoji, category;
  final int price;
}

const shopItems = [
  ShopItem('phoenix', 'Golden phoenix', '🐦‍🔥', 23999, 'Cars'),
  ShopItem('eagle', 'Celestial eagle', '🦅', 23999, 'Cars'),
  ShopItem('lion', 'Royal guardian', '🦁', 23999, 'Cars'),
  ShopItem('castle', 'Dream palace', '🏰', 23999, 'Cars'),
  ShopItem('crown', 'Royal crown', '👑', 12000, 'Frame'),
  ShopItem('wings', 'Angel wings', '🪽', 16000, 'Frame'),
  ShopItem('rose', 'Rose garden', '🌹', 8000, 'Relationship'),
  ShopItem('heart', 'Sweetheart', '💖', 8000, 'Relationship'),
  ShopItem('galaxy', 'Midnight galaxy', '🌌', 6000, 'Theme'),
  ShopItem('palace', 'Golden palace', '✨', 6000, 'Theme'),
  ShopItem('bubble', 'Cloud nine', '☁️', 2000, 'Bubble'),
  ShopItem('rainbow', 'Rainbow dream', '🌈', 2000, 'Bubble'),
  ShopItem('room', 'Royal room', '💎', 10000, 'Room Capacity'),
];
const giftItems = [
  ShopItem('peach', 'Sweet peach', '🍑', 10, 'Gift'),
  ShopItem('moon', 'Eid wishes', '🌙', 9999, 'Gift'),
  ShopItem('carriage', 'Royal carriage', '🎠', 12999, 'Gift'),
  ShopItem('mosque', 'Golden palace', '🕌', 19999, 'Gift'),
  ShopItem('coffee', 'Coffee', '☕', 20, 'Gift'),
  ShopItem('cola', 'Cola', '🥤', 20, 'Gift'),
  ShopItem('juice', 'Fresh juice', '🧃', 30, 'Gift'),
  ShopItem('melon', 'Watermelon', '🍉', 50, 'Gift'),
];

class LoungeState {
  const LoungeState({
    this.user = const UserProfile(),
    this.signedIn = false,
    this.balance = 0,
    this.rooms = const [],
    this.followedRooms = const [],
    this.visitedRooms = const [],
    this.moments = const [],
    this.chats = const {},
    this.transactions = const [],
    this.inventory = const [],
    this.equipped = const {},
    this.claimedQuests = const [],
    this.lastCheckIn = '',
    this.checkInDays = 0,
    this.giftNotice = true,
    this.relationshipDisplay = true,
    this.language = 'English',
    this.activityData = const {},
  });
  final Map<String, String> activityData;
  final UserProfile user;
  final bool signedIn, giftNotice, relationshipDisplay;
  final int balance, checkInDays;
  final List<ChatRoom> rooms;
  final List<String> followedRooms, visitedRooms, inventory, claimedQuests;
  final List<Moment> moments;
  final Map<String, List<ChatMessage>> chats;
  final List<CoinTransaction> transactions;
  final Map<String, String> equipped;
  final String lastCheckIn, language;
  LoungeState copyWith({
    UserProfile? user,
    bool? signedIn,
    int? balance,
    List<ChatRoom>? rooms,
    List<String>? followedRooms,
    List<String>? visitedRooms,
    List<Moment>? moments,
    Map<String, List<ChatMessage>>? chats,
    List<CoinTransaction>? transactions,
    List<String>? inventory,
    Map<String, String>? equipped,
    List<String>? claimedQuests,
    String? lastCheckIn,
    int? checkInDays,
    bool? giftNotice,
    bool? relationshipDisplay,
    String? language,
    Map<String, String>? activityData,
  }) => LoungeState(
    user: user ?? this.user,
    signedIn: signedIn ?? this.signedIn,
    balance: balance ?? this.balance,
    rooms: rooms ?? this.rooms,
    followedRooms: followedRooms ?? this.followedRooms,
    visitedRooms: visitedRooms ?? this.visitedRooms,
    moments: moments ?? this.moments,
    chats: chats ?? this.chats,
    transactions: transactions ?? this.transactions,
    inventory: inventory ?? this.inventory,
    equipped: equipped ?? this.equipped,
    claimedQuests: claimedQuests ?? this.claimedQuests,
    lastCheckIn: lastCheckIn ?? this.lastCheckIn,
    checkInDays: checkInDays ?? this.checkInDays,
    giftNotice: giftNotice ?? this.giftNotice,
    relationshipDisplay: relationshipDisplay ?? this.relationshipDisplay,
    language: language ?? this.language,
    activityData: activityData ?? this.activityData,
  );
}
