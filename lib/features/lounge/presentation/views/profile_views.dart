import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/reference_art.dart';
import '../../domain/models.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';
import 'auth_views.dart';
import 'home_view.dart';
import 'moments_views.dart';
import 'room_view.dart';
import '../../../../core/widgets/local_media_art.dart';

class MeView extends ConsumerWidget {
  const MeView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(loungeProvider).requireValue;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 38, 18, 10),
      children: [
        GestureDetector(
          onTap: () => context.push('/profile'),
          child: Row(
            children: [
              Avatar(
                s.user.avatar,
                size: 78,
                round: true,
                framed: s.equipped.containsKey('Frame'),
                frameId: s.equipped['Frame'],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.user.name,
                      style: const TextStyle(
                        fontSize: 21,
                        color: Color(0xFF3E7A91),
                      ),
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () => copyText(context, s.user.id),
                      child: Text(
                        '${s.user.id} ⧉',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6F674F),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 30,
                color: Color(0xFF6F674F),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (final stat in [
              ('${s.followedRooms.length}', 'Follow'),
              ('0', 'Fans'),
              ('0', 'Visitor'),
            ])
              GestureDetector(
                onTap: () => context.push('/connections/${stat.$2}'),
                child: Column(
                  children: [
                    Text(stat.$1, style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 5),
                    Text(
                      stat.$2,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OrnateBanner(
                title: 'SVIP',
                referenceAsset: 'bg_mine_svip.webp',
                subtitle: 'Subscribe Now ⦿',
                height: 140,
                artwork: true,
                onTap: () => context.push('/membership/SVIP'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: [
                  OrnateBanner(
                    title: 'Family',
                    referenceAsset: 'bg_mine_family.webp',
                    subtitle: 'A glorious group',
                    height: 66,
                    emoji: '🏰',
                    colors: const [Color(0xFFAA7BCF), Color(0xFFDDC2F8)],
                    onTap: () => context.push('/activity/Family'),
                  ),
                  const SizedBox(height: 8),
                  OrnateBanner(
                    title: 'VIP',
                    referenceAsset: 'bg_mine_vip.webp',
                    subtitle: 'Having esteemed privileges',
                    height: 66,
                    emoji: '👑',
                    colors: const [Color(0xFFECCB76), Color(0xFFFFEAB2)],
                    onTap: () => context.push('/membership/VIP'),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, c) => Wrap(
            runSpacing: 22,
            children: [
              for (final item in [
                ('👛', 'Wallet', '/wallet'),
                ('🔶', 'Level', '/level'),
                ('🛋️', 'Store', '/store'),
                ('👚', 'Dress-up', '/dress-up'),
                ('🎖️', 'Medal', '/activity/Medal'),
                ('💗', 'CP', '/activity/CP'),
                ('🎙️', 'Verify', '/activity/Verify'),
              ])
                SizedBox(
                  width: c.maxWidth / 4,
                  child: InkWell(
                    onTap: () => context.push(item.$3),
                    child: Column(
                      children: [
                        _shortcutArt(item.$2, item.$1),
                        const SizedBox(height: 7),
                        Text(item.$2, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        for (final item in [
          ('👥', 'Friend Relationships', '/connections/Relationships'),
          ('📋', 'Daily Quests', '/quests'),
          ('💬', 'Feedback', '/feedback'),
          ('🌐', 'Language', '/language'),
          ('⚙️', 'Settings', '/settings'),
        ])
          MenuRow(item.$2, emoji: item.$1, onTap: () => context.push(item.$3)),
      ],
    );
  }
}

class ProfileView extends ConsumerStatefulWidget {
  const ProfileView({super.key});
  @override
  ConsumerState<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends ConsumerState<ProfileView> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue;
    return Scaffold(
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Stack(
              children: [
                Container(
                  height: 360,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFF0B8),
                        Color(0xFFFCE8ED),
                        Color(0xFFF0E9FF),
                      ],
                    ),
                  ),
                  child: Center(
                    child: LocalMediaArt(s.user.avatar, fontSize: 150),
                  ),
                ),
                Positioned(
                  top: 30,
                  left: 8,
                  child: IconButton.filledTonal(
                    tooltip: 'Back',
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.chevron_left),
                  ),
                ),
                Positioned(
                  top: 30,
                  right: 8,
                  child: IconButton.filledTonal(
                    tooltip: 'Edit profile',
                    onPressed: () => context.push('/edit-profile'),
                    icon: const Icon(Icons.tune),
                  ),
                ),
                Positioned(
                  bottom: 16,
                  left: 18,
                  child: Avatar(
                    s.user.avatar,
                    size: 82,
                    round: true,
                    framed: s.equipped.containsKey('Frame'),
                    frameId: s.equipped['Frame'],
                  ),
                ),
              ],
            ),
            Row(
              children: [
                for (var i = 0; i < 3; i++)
                  TextButton(
                    onPressed: () => setState(() => tab = i),
                    child: Text(
                      ['Profile', 'Props', 'Moments'][i],
                      style: TextStyle(
                        color: tab == i ? orange : ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            if (tab == 0)
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${s.user.name} ${s.user.gender == 'Male' ? '♂' : '♀'} ${countryFlag(s.user.country)}',
                      style: const TextStyle(
                        color: Color(0xFF3486A7),
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${s.user.id} ⧉   🏅 0   💎 0   👑 VIP1',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      '0 Visitor    ${s.followedRooms.length} Follow    0 Fans',
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 22),
                    GestureDetector(
                      onTap: () => context.push('/edit-profile'),
                      child: Text(
                        '♧ ${s.user.signature}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (s.relationshipDisplay)
                      OrnateBanner(
                        title: s.activityData['CP'] == null
                            ? 'Together is better'
                            : '${s.user.name} 💗 ${s.activityData['CP']}',
                        subtitle: s.activityData['CP'] == null
                            ? 'Your story starts with a connection'
                            : '${s.activityData['cp.points'] ?? '0'} intimacy',
                        emoji: '💞',
                        colors: const [Color(0xFFD88BB4), Color(0xFFF5D4E6)],
                        height: 135,
                        onTap: () => context.push('/activity/CP'),
                      ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Relationship',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              context.push('/connections/Relationships'),
                          child: const Text('go to ›'),
                        ),
                      ],
                    ),
                    OutlinedButton(
                      onPressed: () =>
                          context.push('/connections/Relationships'),
                      child: const Padding(
                        padding: EdgeInsets.all(18),
                        child: Icon(Icons.add, size: 32, color: orange),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Album',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      children: [
                        for (final p in s.moments.where(
                          (p) => p.illustration.isNotEmpty,
                        ))
                          Container(
                            width: 80,
                            height: 80,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: cream,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: LocalMediaArt(p.illustration, fontSize: 40),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            if (tab == 1)
              s.inventory.isEmpty
                  ? const SizedBox(
                      height: 300,
                      child: EmptyState(label: 'Your props will appear here'),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(20),
                      child: Wrap(
                        spacing: 20,
                        runSpacing: 20,
                        children: [
                          for (final item in shopItems.where(
                            (p) => s.inventory.contains(p.id),
                          ))
                            Column(
                              children: [
                                Avatar(item.emoji, size: 80),
                                const SizedBox(height: 8),
                                Text(
                                  item.name,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
            if (tab == 2) ...[
              if (s.moments.isEmpty)
                const SizedBox(height: 300, child: EmptyState())
              else
                for (final p in s.moments) MomentCard(moment: p),
            ],
          ],
        ),
      ),
    );
  }
}

class EditProfileView extends ConsumerWidget {
  const EditProfileView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(loungeProvider).requireValue.user;
    final vm = ref.read(loungeProvider.notifier);
    return LoungeScaffold(
      title: 'Personal Info',
      body: Column(
        children: [
          Container(
            color: const Color(0xFFF4F4F4),
            child: Column(
              children: [
                MenuRow(
                  'Avatar',
                  trailing: Avatar(u.avatar, size: 38, round: true),
                  onTap: () async {
                    final avatar = await chooseAvatar(context);
                    if (avatar != null && context.mounted) {
                      perform(
                        context,
                        () => vm.updateProfile(u.copyWith(avatar: avatar)),
                      );
                    }
                  },
                ),
                MenuRow(
                  'UserName',
                  trailing: Text('${u.name} ›'),
                  onTap: () => _edit(
                    context,
                    'UserName',
                    u.name,
                    (v) => vm.updateProfile(u.copyWith(name: v)),
                    max: 24,
                  ),
                ),
                MenuRow(
                  'Gender',
                  trailing: Text('${u.gender.toUpperCase()} ›'),
                  onTap: () async {
                    final selected = await showModalBottomSheet<String>(
                      context: context,
                      showDragHandle: true,
                      builder: (context) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final g in ['Male', 'Female'])
                            ListTile(
                              title: Text(g),
                              onTap: () => Navigator.pop(context, g),
                            ),
                        ],
                      ),
                    );
                    if (selected != null && context.mounted) {
                      perform(
                        context,
                        () => vm.updateProfile(u.copyWith(gender: selected)),
                      );
                    }
                  },
                ),
                MenuRow(
                  'Birthday',
                  trailing: Text('${displayBirthday(u.birthday)} ›'),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.parse(u.birthday),
                      firstDate: DateTime(1920),
                      lastDate: DateTime.now(),
                    );
                    if (date != null && context.mounted) {
                      perform(
                        context,
                        () => vm.updateProfile(
                          u.copyWith(
                            birthday: date.toIso8601String().substring(0, 10),
                          ),
                        ),
                      );
                    }
                  },
                ),
                MenuRow(
                  'Country/Region',
                  trailing: Text('${countryCode(u.country)} ›'),
                  onTap: () async {
                    final country = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(builder: (_) => const CountryView()),
                    );
                    if (country != null && context.mounted) {
                      perform(
                        context,
                        () => vm.updateProfile(u.copyWith(country: country)),
                      );
                    }
                  },
                ),
                MenuRow(
                  'Signature',
                  trailing: SizedBox(
                    width: 150,
                    child: Text(
                      '${u.signature} ›',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  onTap: () => _edit(
                    context,
                    'Signature',
                    u.signature,
                    (v) => vm.updateProfile(u.copyWith(signature: v)),
                    max: 120,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _edit(
    BuildContext context,
    String title,
    String initial,
    Future<void> Function(String) save, {
    required int max,
  }) async {
    final controller = TextEditingController(text: initial);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFFFAFAFA),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 66),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
              child: Text(
                title == 'UserName' ? 'Set UserName' : title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: controller,
                maxLength: max,
                autofocus: true,
                style: const TextStyle(fontSize: 15),
                decoration: const InputDecoration(
                  counterText: '',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: Color(0xFFBBBBBB)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Divider(height: 1),
            SizedBox(
              height: 50,
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        if (controller.text.trim().isNotEmpty) {
                          Navigator.pop(context, controller.text.trim());
                        }
                      },
                      child: const Text(
                        'Confirm',
                        style: TextStyle(color: orange),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (value != null && context.mounted) {
      await perform(context, () => save(value));
    }
    Future<void>.delayed(const Duration(milliseconds: 400), controller.dispose);
  }
}

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(loungeProvider).requireValue;
    return LoungeScaffold(
      title: 'Settings',
      body: ListView(
        children: [
          MenuRow(
            'Gift Ribbon Notice',
            height: 60,
            trailing: Transform.scale(
              scale: .55,
              child: Switch(
                value: s.giftNotice,
                activeThumbColor: Colors.white,
                activeTrackColor: orange,
                onChanged: (v) => perform(
                  context,
                  () =>
                      ref.read(loungeProvider.notifier).settings(giftNotice: v),
                ),
              ),
            ),
            onTap: () => perform(
              context,
              () => ref
                  .read(loungeProvider.notifier)
                  .settings(giftNotice: !s.giftNotice),
            ),
          ),
          MenuRow(
            'Blacklist',
            height: 60,
            onTap: () => context.push('/inbox/Blacklist'),
          ),
          MenuRow(
            'Security',
            height: 60,
            onTap: () => context.push('/security'),
          ),
          MenuRow(
            'Relationship Display',
            height: 60,
            onTap: () => context.push('/relationship-display'),
          ),
          MenuRow(
            'Invite Friends',
            height: 60,
            onTap: () =>
                copyText(context, 'Join my local YoSo room! ID: ${s.user.id}'),
          ),
          const SizedBox(height: 14),
          MenuRow(
            'Policy',
            height: 60,
            onTap: () => context.push('/info/Privacy%20Policy'),
          ),
          MenuRow(
            'Clear the cache',
            height: 60,
            trailing: const Text(
              '0B  ›',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            onTap: () => toast(
              context,
              'No temporary cache to clear. Your local data is preserved.',
            ),
          ),
          MenuRow(
            'Contact us',
            height: 60,
            onTap: () => context.push('/chat/Contact%20us'),
          ),
          MenuRow(
            'About us',
            height: 60,
            onTap: () => context.push('/info/About%20YoSo'),
          ),
          MenuRow(
            'Upload log',
            height: 60,
            onTap: () => copyText(
              context,
              'YoSo local preview\nRooms: ${s.rooms.length}\nMoments: ${s.moments.length}\nCoins: ${s.balance}',
            ),
          ),
          MenuRow(
            'Delete Account',
            height: 60,
            onTap: () async {
              final ok = await _confirm(
                context,
                'Delete local account?',
                'This removes the profile, posts, messages and demo wallet saved on this device.',
              );
              if (!ok || !context.mounted) return;
              final reset = await perform(
                context,
                () => ref.read(loungeProvider.notifier).resetLocalAccount(),
              );
              if (reset && context.mounted) {
                ref.read(activeRoomProvider.notifier).leave();
                ref.read(homeTabProvider.notifier).select(0);
                context.go('/');
              }
            },
          ),
          const SizedBox(height: 72),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: SizedBox(
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFA7A7A7),
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final ok = await _confirm(
                    context,
                    'Sign out?',
                    'If you log out, you will not receive any notifications.',
                  );
                  if (!ok || !context.mounted) return;
                  final signedOut = await perform(
                    context,
                    () => ref.read(loungeProvider.notifier).signOut(),
                  );
                  if (signedOut && context.mounted) {
                    ref.read(activeRoomProvider.notifier).leave();
                    ref.read(homeTabProvider.notifier).select(0);
                    context.go('/');
                  }
                },
                child: const Text('Sign out', style: TextStyle(fontSize: 17)),
              ),
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Future<bool> _confirm(
    BuildContext context,
    String title,
    String text,
  ) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: const Color(0xFFFAFAFA),
          insetPadding: const EdgeInsets.symmetric(horizontal: 66),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 42,
                ),
                child: Text(
                  title == 'Sign out?' ? text : '$title\n\n$text',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, height: 1.6),
                ),
              ),
              const Divider(height: 1),
              SizedBox(
                height: 50,
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          'OK',
                          style: TextStyle(color: orange),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ) ??
      false;
}

class RelationshipDisplayView extends ConsumerWidget {
  const RelationshipDisplayView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(loungeProvider).requireValue.relationshipDisplay;
    return LoungeScaffold(
      title: 'Relationship Display',
      body: SwitchListTile(
        title: const Text('Display relationships on profile'),
        value: value,
        activeThumbColor: orange,
        onChanged: (v) => perform(
          context,
          () => ref
              .read(loungeProvider.notifier)
              .settings(relationshipDisplay: v),
        ),
      ),
    );
  }
}

class ConnectionsView extends ConsumerWidget {
  const ConnectionsView({required this.title, super.key});
  final String title;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(loungeProvider).requireValue;
    final rooms = s.rooms.where((r) => s.followedRooms.contains(r.id)).toList();
    return LoungeScaffold(
      title: title,
      golden: true,
      body: title != 'Follow' || rooms.isEmpty
          ? const EmptyState(label: 'No connections yet')
          : ListView(
              children: [
                for (final r in rooms)
                  ListTile(
                    leading: Avatar(r.avatar, size: 46, round: true),
                    title: Text(r.name),
                    subtitle: const Text('Following this room'),
                    trailing: TextButton(
                      onPressed: () => perform(
                        context,
                        () => ref
                            .read(loungeProvider.notifier)
                            .toggleFollow(r.id),
                      ),
                      child: const Text('Unfollow'),
                    ),
                    onTap: () => context.push('/room/${r.id}'),
                  ),
              ],
            ),
    );
  }
}

Widget _shortcutArt(String label, String fallback) {
  final file = switch (label) {
    'Wallet' => 'ic_wallet.png',
    'Store' => 'ic_store.png',
    'Dress-up' => 'ic_backpack.png',
    'Medal' => 'ic_medal.png',
    'CP' => 'ic_mine_cp.png',
    'Verify' => 'ic_mine_verify.png',
    _ => null,
  };
  if (file != null) return ReferenceArt(file, width: 34, height: 34);
  if (label == 'Level') {
    return Container(
      width: 32,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFCC63), Color(0xFFFF9D36)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'LV',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 16,
        ),
      ),
    );
  }
  return Text(fallback, style: const TextStyle(fontSize: 31));
}
