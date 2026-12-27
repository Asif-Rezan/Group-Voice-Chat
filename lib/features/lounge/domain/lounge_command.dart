import 'lounge_actions.dart';
import 'models.dart';

/// Typed requests are the future remote API boundary. A remote repository maps
/// each command to an endpoint and returns authoritative server state.
sealed class LoungeCommand {
  const LoungeCommand();
  LoungeState apply(LoungeActions actions, LoungeState current);
}

class SignIn extends LoungeCommand {
  const SignIn(this.user);
  final UserProfile user;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) => a.signIn(s, user);
}

class SignOut extends LoungeCommand {
  const SignOut();
  @override
  LoungeState apply(LoungeActions a, LoungeState s) => a.signOut(s);
}

class UpdateProfile extends LoungeCommand {
  const UpdateProfile(this.user);
  final UserProfile user;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) => a.updateProfile(s, user);
}

class ToggleFollow extends LoungeCommand {
  const ToggleFollow(this.id);
  final String id;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) => a.toggleFollow(s, id);
}

class VisitRoom extends LoungeCommand {
  const VisitRoom(this.id);
  final String id;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) => a.visit(s, id);
}

class CreateRoom extends LoungeCommand {
  const CreateRoom(this.name, this.description, this.emoji);
  final String name, description, emoji;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) =>
      a.createRoom(s, name, description, emoji);
}

class PublishMoment extends LoungeCommand {
  const PublishMoment(this.content, this.topic, this.illustration);
  final String content, topic, illustration;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) =>
      a.postMoment(s, content, topic, illustration);
}

class ToggleLike extends LoungeCommand {
  const ToggleLike(this.id);
  final String id;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) => a.toggleLike(s, id);
}

class DeleteMoment extends LoungeCommand {
  const DeleteMoment(this.id);
  final String id;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) => a.deleteMoment(s, id);
}

class SendMessage extends LoungeCommand {
  const SendMessage(this.conversation, this.text);
  final String conversation, text;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) =>
      a.sendMessage(s, conversation, text);
}

class AddDemoCoins extends LoungeCommand {
  const AddDemoCoins(this.amount);
  final int amount;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) =>
      a.addDemoCoins(s, amount);
}

class PurchaseItem extends LoungeCommand {
  const PurchaseItem(this.item);
  final ShopItem item;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) => a.buy(s, item);
}

class EquipItem extends LoungeCommand {
  const EquipItem(this.item);
  final ShopItem item;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) => a.equip(s, item);
}

class SendGift extends LoungeCommand {
  const SendGift(this.roomId, this.gift, this.quantity);
  final String roomId;
  final ShopItem gift;
  final int quantity;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) =>
      a.sendGift(s, roomId, gift, quantity);
}

class CheckIn extends LoungeCommand {
  const CheckIn();
  @override
  LoungeState apply(LoungeActions a, LoungeState s) => a.checkIn(s);
}

class ClaimQuest extends LoungeCommand {
  const ClaimQuest(this.id);
  final String id;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) => a.claimQuest(s, id);
}

class UpdateSettings extends LoungeCommand {
  const UpdateSettings({
    this.giftNotice,
    this.relationshipDisplay,
    this.language,
  });
  final bool? giftNotice, relationshipDisplay;
  final String? language;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) => a.settings(
    s,
    giftNotice: giftNotice,
    relationshipDisplay: relationshipDisplay,
    language: language,
  );
}

class SaveActivity extends LoungeCommand {
  const SaveActivity(this.key, this.value);
  final String key, value;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) =>
      a.saveActivity(s, key, value);
}

class ActivateMembership extends LoungeCommand {
  const ActivateMembership(this.membership, this.level);
  final String membership;
  final int level;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) =>
      a.subscribe(s, membership, level);
}

class ClaimWelcomePack extends LoungeCommand {
  const ClaimWelcomePack();
  @override
  LoungeState apply(LoungeActions a, LoungeState s) => a.claimWelcomePack(s);
}

class FarmAction extends LoungeCommand {
  const FarmAction(this.action, {this.plot = 0, this.crop = 'wheat'});
  final String action, crop;
  final int plot;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) =>
      a.farmAction(s, action, plot: plot, crop: crop);
}

class CommunityAction extends LoungeCommand {
  const CommunityAction(this.action, this.fields);
  final String action;
  final Map<String, String> fields;
  @override
  LoungeState apply(LoungeActions a, LoungeState s) =>
      a.communityAction(s, action, fields);
}
