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
    this.own = true,
  });
  final String id, author, content, topic, avatar, illustration;
  final DateTime createdAt;
  final int likes;
  final bool liked, own;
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
    own: own,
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
  ShopItem('ref-frame-00', 'Royal Peacock', '👑', 1000000, 'Frame'),
  ShopItem('ref-frame-01', 'Royal Crown', '👑', 1000000, 'Frame'),
  ShopItem('ref-frame-02', 'Top 3 Champion', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-03', 'Moonlight Swan', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-04', 'Blue Emperor', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-05', 'Top 10', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-06', 'Phoenix Fire', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-07', 'Owner Top 10', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-08', 'Owner Elite', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-09', 'Silver Crown', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-10', 'Nova Dragon', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-11', 'Aqua Laurel', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-12', 'Royal Motor', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-13', 'Diamond Peacock', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-14', 'King', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-15', 'Emerald Wings', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-16', 'Midnight Crown', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-17', 'Fire', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-18', 'Hero', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-19', 'Violet Flame', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-20', 'Dragon Night', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-21', 'Rose Peacock', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-22', 'Crystal Roses', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-23', 'Rose Wings', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-24', 'Ice Fire', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-25', 'Ruby Crown', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-26', 'VIP 5', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-27', 'Pro Silver', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-28', 'Pro', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-29', 'Supreme', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-30', 'Quantum', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-31', 'Silver Flame', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-32', 'Violet Wings', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-33', 'Nova', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-34', 'Ocean Dragon', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-35', 'Rose Gold', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-36', 'Ocean Peacock', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-37', 'Blue Peacock', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-38', 'Emerald Hero', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-39', 'Golden Fire', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-40', 'Silver Roses', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-41', 'Love', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-42', 'Ice Crystal', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-43', 'Amethyst Crown', '👑', 20000, 'Frame'),
  ShopItem('ref-frame-44', 'Black Crown', '👑', 20000, 'Frame'),
];
const giftItems = [
  ShopItem('royal-couple', 'Royal Couple Romance', '💞', 1000, 'Gift'),
  ShopItem('stardust-angel', 'Golden Stardust', '🧚', 1000, 'Gift'),
  ShopItem('peach', 'Sweet peach', '🍑', 10, 'Gift'),
  ShopItem('moon', 'Eid wishes', '🌙', 9999, 'Gift'),
  ShopItem('carriage', 'Royal carriage', '🎠', 12999, 'Gift'),
  ShopItem('mosque', 'Golden palace', '🕌', 19999, 'Gift'),
  ShopItem('coffee', 'Coffee', '☕', 20, 'Gift'),
  ShopItem('cola', 'Cola', '🥤', 20, 'Gift'),
  ShopItem('juice', 'Fresh juice', '🧃', 30, 'Gift'),
  ShopItem('melon', 'Watermelon', '🍉', 50, 'Gift'),
  ShopItem('ref-normal-00', 'Twin White Dove', '🕊️', 50000, 'Normal'),
  ShopItem('ref-normal-01', 'Starry Night Sky', '🌌', 50000, 'Normal'),
  ShopItem('ref-normal-02', 'Spotlit Romance', '💞', 50000, 'Normal'),
  ShopItem('ref-normal-03', 'Spooky Pumpkin', '🎃', 5000, 'Normal'),
  ShopItem('ref-normal-04', 'Spooky Haunted', '👻', 5000, 'Normal'),
  ShopItem('ref-normal-05', 'Sparkling Paris', '🗼', 5000, 'Normal'),
  ShopItem('ref-normal-06', 'Sparkling Diamond', '💎', 5000, 'Normal'),
  ShopItem('ref-normal-07', 'Royal King Emblem', '👑', 5000, 'Normal'),
  ShopItem('ref-normal-08', 'Palace Gazing Love', '🏰', 5000, 'Normal'),
  ShopItem('ref-normal-09', 'Bouquet Love', '💐', 1000, 'Normal'),
  ShopItem('ref-normal-10', 'Golden Treasure Cave', '🪙', 1000, 'Normal'),
  ShopItem('ref-normal-11', 'Flaming Ship', '⛵', 1000, 'Normal'),
  ShopItem('ref-normal-12', 'Treasure Chest Burst', '🎁', 1000, 'Normal'),
  ShopItem('ref-normal-13', 'Floating Balloons Night', '🎈', 1000, 'Normal'),
  ShopItem('ref-normal-14', 'Royal Couple', '💑', 50000, 'Normal'),
  ShopItem('ref-normal-15', 'Wedding Couple', '💍', 50000, 'Normal'),
  ShopItem('ref-normal-16', 'Bengali Golden Folk', '✨', 50000, 'Normal'),
  ShopItem('ref-normal-17', 'Ocean Couple Dream', '🌊', 5000, 'Normal'),
  ShopItem('ref-normal-18', 'Valentine Red', '🌹', 1000, 'Normal'),
  ShopItem('ref-normal-19', 'Crystal Golden Tree', '🌳', 1000, 'Normal'),
  ShopItem('ref-normal-20', 'Golden Coins', '🪙', 1000, 'Normal'),
  ShopItem('ref-normal-21', 'Fireworks Floral', '🎆', 1000, 'Normal'),
  ShopItem('ref-lucky-00', '001 Ruby Crown', '👑', 10, 'Lucky'),
  ShopItem('ref-lucky-01', '002 Winged Heart', '💖', 10, 'Lucky'),
  ShopItem('ref-lucky-02', '003 Emerald', '🪄', 10, 'Lucky'),
  ShopItem('ref-lucky-03', '004 Sapphire', '💎', 10, 'Lucky'),
  ShopItem('ref-lucky-04', '005 Velvet Throne', '🪑', 10, 'Lucky'),
  ShopItem('ref-lucky-05', '006 Imperial Orb', '🔮', 20, 'Lucky'),
  ShopItem('ref-lucky-06', '007 Sun Brooch', '☀️', 20, 'Lucky'),
  ShopItem('ref-lucky-07', '008 Royal Cape', '👘', 20, 'Lucky'),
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
