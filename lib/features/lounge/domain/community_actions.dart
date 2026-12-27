import '../../../core/errors/app_exception.dart';
import 'models.dart';
import 'people.dart';

/// Validated local community transitions. Remote adapters replace these rules.
LoungeState updateCommunity(
  LoungeState s,
  String action,
  Map<String, String> fields,
  DateTime now,
) {
  final data = {...s.activityData};
  var balance = s.balance;
  var transactions = [...s.transactions];
  String requiredField(String name, int max) {
    final value = (fields[name] ?? '').trim();
    if (value.isEmpty || value.length > max) {
      throw AppException('Enter $name (1–$max characters).');
    }
    return value;
  }

  if (action.startsWith('person.')) {
    final id = fields['id'];
    if (!demoPeople.any((p) => p.id == id)) {
      throw const AppException('Choose a valid local profile.');
    }
    final key = 'friend:$id';
    if (data['blocked:$id'] == 'yes' &&
        !{'person.block', 'person.remove', 'person.report'}.contains(action)) {
      throw const AppException('Unblock this profile first.');
    }
    switch (action) {
      case 'person.follow':
        data['follow:$id'] = data['follow:$id'] == 'yes' ? 'no' : 'yes';
      case 'person.invite':
        if (data['blocked:$id'] == 'yes') {
          throw const AppException('Unblock this profile first.');
        }
        if (data[key] == 'friend') {
          throw const AppException('You are already friends.');
        }
        data[key] = 'outgoing';
      case 'person.simulate':
        data[key] = 'incoming';
      case 'person.accept':
        if (data[key] != 'incoming') {
          throw const AppException('No incoming invitation.');
        }
        data[key] = 'friend';
      case 'person.remove':
        data.remove(key);
      case 'person.block':
        data['blocked:$id'] = data['blocked:$id'] == 'yes' ? 'no' : 'yes';
        if (data['blocked:$id'] == 'yes') {
          data.remove(key);
          data.remove('follow:$id');
        }
      case 'person.report':
        data['report:$id'] = requiredField('reason', 200);
      default:
        throw const AppException('Unknown profile action.');
    }
    return s.copyWith(activityData: data);
  }
  switch (action) {
    case 'room.settings':
      final id = fields['id'];
      final room = s.rooms.where((r) => r.id == id).firstOrNull;
      if (room == null || !room.owner) {
        throw const AppException('Only the owner can change room settings.');
      }
      final name = requiredField('name', 30),
          description = requiredField('description', 200);
      data['room:$id:games'] = fields['games'] == 'yes' ? 'yes' : 'no';
      data['room:$id:invite'] = fields['invite'] == 'yes' ? 'yes' : 'no';
      return s.copyWith(
        activityData: data,
        rooms: [
          for (final r in s.rooms)
            r.id == id
                ? ChatRoom(
                    id: r.id,
                    name: name,
                    description: description,
                    country: r.country,
                    people: r.people,
                    avatar: r.avatar,
                    style: r.style,
                    owner: r.owner,
                  )
                : r,
        ],
      );
    case 'family.create':
      if ((data['Family'] ?? '').isNotEmpty) {
        throw const AppException('Leave your current family first.');
      }
      final name = requiredField('name', 20),
          announcement = requiredField('announcement', 500);
      if (balance < 200000) {
        throw const AppException(
          'You need 200,000 demo coins. Open Wallet to add coins.',
        );
      }
      balance -= 200000;
      transactions.insert(
        0,
        CoinTransaction(label: 'Family creation', amount: -200000, time: now),
      );
      data.addAll({
        'Family': name,
        'family.announcement': announcement,
        'family.cover': fields['cover'] ?? '🏰',
        'family.role': 'Owner',
        'family.joined': now.toIso8601String(),
      });
    case 'family.join':
      if ((data['Family'] ?? '').isNotEmpty) {
        throw const AppException('Leave your current family first.');
      }
      data.addAll({
        'Family': requiredField('name', 20),
        'family.announcement': 'Welcome to our local community.',
        'family.cover': '🏰',
        'family.role': 'Member',
        'family.joined': now.toIso8601String(),
      });
    case 'family.leave':
      for (final key in [
        'Family',
        'family.announcement',
        'family.cover',
        'family.role',
        'family.joined',
      ]) {
        data.remove(key);
      }
    case 'family.edit':
      if (data['family.role'] != 'Owner') {
        throw const AppException('Only the owner can edit the family.');
      }
      data['family.announcement'] = requiredField('announcement', 500);
    case 'cp.invite':
      if ((data['CP'] ?? '').isNotEmpty) {
        throw const AppException('You already have a relationship.');
      }
      data['cp.invite'] = requiredField('name', 24);
    case 'cp.accept':
      final invite = data.remove('cp.invite');
      if (invite == null) {
        throw const AppException('Send a local invitation first.');
      }
      data.addAll({
        'CP': invite,
        'cp.since': now.toIso8601String(),
        'cp.points': '0',
      });
    case 'cp.cancel':
      data.remove('cp.invite');
    case 'cp.unlink':
      for (final key in ['CP', 'cp.since', 'cp.points', 'cp.invite']) {
        data.remove(key);
      }
    case 'cp.gift':
      if ((data['CP'] ?? '').isEmpty) {
        throw const AppException('Create a local relationship first.');
      }
      if (balance < 100) {
        throw const AppException('Not enough demo coins.');
      }
      balance -= 100;
      transactions.insert(
        0,
        CoinTransaction(label: 'CP gift', amount: -100, time: now),
      );
      data['cp.points'] =
          '${(int.tryParse(data['cp.points'] ?? '') ?? 0) + 100}';
    case 'verification.submit':
      final role = requiredField('role', 12);
      if (!{'Host', 'Agency'}.contains(role)) {
        throw const AppException('Choose Host or Agency.');
      }
      final name = requiredField('name', 40),
          contact = requiredField('contact', 80),
          intro = requiredField('introduction', 500);
      data.addAll({
        'verification.$role.status': 'Pending',
        'verification.$role.name': name,
        'verification.$role.contact': contact,
        'verification.$role.introduction': intro,
        'verification.$role.date': now.toIso8601String(),
      });
    case 'verification.cancel':
      final role = requiredField('role', 12);
      data.remove('verification.$role.status');
    default:
      throw const AppException('Unknown community action.');
  }
  return s.copyWith(
    activityData: data,
    balance: balance,
    transactions: transactions,
  );
}
