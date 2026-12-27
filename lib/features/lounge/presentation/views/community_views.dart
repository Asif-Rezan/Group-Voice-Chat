import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/reference_art.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';
import '../../data/firebase/community_directory.dart';
import '../../../../core/firebase/firebase_runtime.dart';

const _night = Color(0xFF15111A);

class FamilyView extends ConsumerStatefulWidget {
  const FamilyView({super.key});
  @override
  ConsumerState<FamilyView> createState() => _FamilyViewState();
}

class _FamilyViewState extends ConsumerState<FamilyView> {
  int period = 0, tab = 0;
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue;
    return Scaffold(
      backgroundColor: _night,
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Stack(
              children: [
                const AspectRatio(
                  aspectRatio: 1127 / 1497,
                  child: ReferenceArt(
                    'bg_family_rank_center.webp',
                    fit: BoxFit.fill,
                  ),
                ),
                SafeArea(
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.amberAccent,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Family rules',
                        onPressed: () => _info(
                          context,
                          'Family honor',
                          'Create or join a family, chat with members and visit family rooms. Rankings in this build use local sample data.',
                        ),
                        icon: const Icon(
                          Icons.help_outline,
                          color: Colors.amberAccent,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 100,
                  child: TextButton.icon(
                    onPressed: () => context.push('/family/create'),
                    icon: const Text('🏰', style: TextStyle(fontSize: 26)),
                    label: const Text(
                      'Create',
                      style: TextStyle(color: Color(0xFFFFDB84)),
                    ),
                  ),
                ),
                if ((s.activityData['Family'] ?? '').isNotEmpty)
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 28,
                    child: GoldButton(
                      label: 'My family · ${s.activityData['Family']}',
                      onTap: () => context.push('/family/details'),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  for (var i = 0; i < 2; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: _rankTab(
                          ['Weekly List', 'Monthly List'][i],
                          period == i,
                          () => setState(() => period = i),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  for (var i = 0; i < 3; i++)
                    Expanded(
                      child: _rankTab(
                        [
                          period == 0 ? 'This Week' : 'This Month',
                          period == 0 ? 'Last Week' : 'Last Month',
                          'Award',
                        ][i],
                        tab == i,
                        () => setState(() => tab = i),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (tab == 2) ...[
              for (var i = 0; i < 3; i++)
                ListTile(
                  leading: Text(
                    ['🥇', '🥈', '🥉'][i],
                    style: const TextStyle(fontSize: 32),
                  ),
                  title: Text(
                    'Top ${i + 1} family',
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: const Text(
                    'Exclusive frame · Family honor',
                    style: TextStyle(color: Colors.amber),
                  ),
                ),
            ] else ...[
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  cloudBackendActive ? 'FAMILIES' : 'LOCAL SAMPLE FAMILIES',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white54, fontSize: 10),
                ),
              ),
              for (final family
                  in ref.watch(familyDirectoryProvider).value ??
                      <Map<String, dynamic>>[])
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF644099),
                    child: Text('🏰'),
                  ),
                  title: Text(
                    family['name'] as String,
                    style: const TextStyle(color: Color(0xFFFFE6AF)),
                  ),
                  subtitle: Text(
                    '${family['honor']} honor',
                    style: const TextStyle(color: Colors.white54),
                  ),
                  trailing: TextButton(
                    onPressed: () => _join(
                      family['name'] as String,
                      id: cloudBackendActive ? family['id'] as String : null,
                    ),
                    child: const Text('Join'),
                  ),
                ),
            ],
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  Future<void> _join(String name, {String? id}) async {
    final ok = await perform(
      context,
      () => ref.read(loungeProvider.notifier).communityAction('family.join', {
        'name': name,
        'id': ?id,
      }),
    );
    if (ok && mounted) context.push('/family/details');
  }

  Widget _rankTab(String label, bool selected, VoidCallback tap) => InkWell(
    onTap: tap,
    child: Container(
      margin: const EdgeInsets.all(3),
      height: 46,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
            'assets/reference/${selected ? 'bg_family_rank_tab_selected.webp' : 'bg_family_rank_tab_unselect.webp'}',
          ),
          fit: BoxFit.fill,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 12,
          color: selected ? Colors.yellow : Colors.white,
        ),
      ),
    ),
  );
}

class CreateFamilyView extends ConsumerStatefulWidget {
  const CreateFamilyView({super.key});
  @override
  ConsumerState<CreateFamilyView> createState() => _CreateFamilyViewState();
}

class _CreateFamilyViewState extends ConsumerState<CreateFamilyView> {
  final name = TextEditingController(), announcement = TextEditingController();
  String cover = '🏰';
  bool busy = false;
  @override
  void dispose() {
    name.dispose();
    announcement.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF29180E),
    appBar: AppBar(
      title: const Text('Start Family'),
      backgroundColor: const Color(0xFF29180E),
      foregroundColor: Colors.white,
    ),
    body: Theme(
      data: Theme.of(context).copyWith(
        colorScheme: Theme.of(
          context,
        ).colorScheme.copyWith(onSurface: Colors.white),
      ),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Family cover',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () => showModalBottomSheet<void>(
                context: context,
                builder: (sheet) => SafeArea(
                  child: Wrap(
                    children: [
                      for (final e in ['🏰', '👑', '🌟', '🌙', '🦁', '🌸'])
                        IconButton(
                          iconSize: 42,
                          onPressed: () {
                            setState(() => cover = e);
                            Navigator.pop(sheet);
                          },
                          icon: Text(e, style: const TextStyle(fontSize: 38)),
                        ),
                    ],
                  ),
                ),
              ),
              child: Container(
                width: 100,
                height: 100,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(cover, style: const TextStyle(fontSize: 52)),
              ),
            ),
          ),
          const SizedBox(height: 25),
          TextField(
            controller: name,
            maxLength: 20,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Family Name',
              hintText: 'Create a name for your family',
              filled: true,
              fillColor: Colors.black26,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: announcement,
            maxLength: 500,
            minLines: 5,
            maxLines: 8,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Family announcement',
              hintText: 'Input an announcement for your family',
              filled: true,
              fillColor: Colors.black26,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Tips\nCreating a local family uses 200,000 demo wallet coins. You will become its owner.',
            style: TextStyle(color: Colors.white60, height: 1.6),
          ),
          const SizedBox(height: 24),
          GoldButton(
            label: busy ? 'Creating…' : 'Create with 200000 coins',
            onTap: busy
                ? null
                : () async {
                    setState(() => busy = true);
                    final ok = await perform(
                      context,
                      () => ref
                          .read(loungeProvider.notifier)
                          .communityAction('family.create', {
                            'name': name.text,
                            'announcement': announcement.text,
                            'cover': cover,
                          }),
                    );
                    if (!context.mounted) return;
                    setState(() => busy = false);
                    if (ok) context.pushReplacement('/family/details');
                  },
          ),
          TextButton(
            onPressed: () => context.push('/wallet'),
            child: const Text('Open Wallet'),
          ),
        ],
      ),
    ),
  );
}

class FamilyDetailsView extends ConsumerStatefulWidget {
  const FamilyDetailsView({super.key});
  @override
  ConsumerState<FamilyDetailsView> createState() => _FamilyDetailsViewState();
}

class _FamilyDetailsViewState extends ConsumerState<FamilyDetailsView> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue, d = s.activityData;
    if ((d['Family'] ?? '').isEmpty) {
      return LoungeScaffold(
        title: 'Family',
        body: Center(
          child: GoldButton(
            label: 'Find a family',
            onTap: () => context.push('/activity/Family'),
          ),
        ),
      );
    }
    return LoungeScaffold(
      title: d['Family']!,
      golden: true,
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          OrnateBanner(
            title: d['Family']!,
            subtitle: 'Lv.1 · ${d['family.role'] ?? 'Member'}',
            emoji: d['family.cover'] ?? '🏰',
            height: 170,
            referenceAsset: 'bg_family_main_top_1.webp',
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Family introduction',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
              ),
              if (d['family.role'] == 'Owner')
                IconButton(
                  tooltip: 'Edit announcement',
                  onPressed: () async {
                    final value = await _edit(
                      context,
                      'Family announcement',
                      d['family.announcement'] ?? '',
                      500,
                    );
                    if (value != null && context.mounted) {
                      perform(
                        context,
                        () => ref.read(loungeProvider.notifier).communityAction(
                          'family.edit',
                          {'announcement': value},
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.edit_outlined),
                ),
            ],
          ),
          Text(
            d['family.announcement'] ?? 'Welcome to the family.',
            style: const TextStyle(height: 1.6, color: Colors.grey),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: TextButton(
                    onPressed: () => setState(() => tab = i),
                    child: Text(
                      ['Members', 'Rooms', 'Level'][i],
                      style: TextStyle(
                        fontWeight: tab == i
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: tab == i ? orange : Colors.grey,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (tab == 0) ...[
            ListTile(
              leading: Avatar(s.user.avatar, size: 45, round: true),
              title: Text(s.user.name),
              subtitle: Text(d['family.role'] ?? 'Member'),
              trailing: const Text(
                'Online',
                style: TextStyle(color: Colors.green),
              ),
            ),
            if (d['family.role'] != 'Owner')
              for (final p in [('👩', 'Maya'), ('🧑', 'Arif'), ('👨', 'Rafi')])
                ListTile(
                  leading: Avatar(p.$1, size: 45, round: true),
                  title: Text(p.$2),
                  subtitle: const Text('Demo member'),
                  onTap: () => context.push('/chat/${p.$2}'),
                ),
            GoldButton(
              label: 'Family chat',
              onTap: () => context.push(
                cloudBackendActive
                    ? '/chat/family:${d['family.id']}'
                    : '/chat/${Uri.encodeComponent('Family · ${d['Family']}')}',
              ),
            ),
          ] else if (tab == 1) ...[
            for (final room in s.rooms.take(3))
              ListTile(
                leading: Avatar(room.avatar, size: 45),
                title: Text(room.name),
                subtitle: Text('${room.people} people · Demo room'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/room/${room.id}'),
              ),
          ] else ...[
            for (var level = 1; level <= 5; level++)
              ListTile(
                leading: Text(
                  '🏅 $level',
                  style: const TextStyle(fontSize: 25),
                ),
                title: Text('Family level $level'),
                subtitle: Text(
                  [
                    'Family badge',
                    'Exclusive frame',
                    'Exclusive room theme',
                    'Expanded member capacity',
                    'Royal family honors',
                  ][level - 1],
                ),
                trailing: Text(level == 1 ? 'Current' : 'Locked'),
              ),
          ],
          const SizedBox(height: 30),
          OutlinedButton(
            onPressed: () async {
              final confirmed = await _confirm(
                context,
                'Leave family?',
                'Your local family membership will be removed.',
              );
              if (confirmed && context.mounted) {
                final ok = await perform(
                  context,
                  () => ref
                      .read(loungeProvider.notifier)
                      .communityAction('family.leave'),
                );
                if (ok && context.mounted) context.pop();
              }
            },
            child: const Text('Leave family'),
          ),
        ],
      ),
    );
  }
}

class CpCenterView extends ConsumerStatefulWidget {
  const CpCenterView({super.key});
  @override
  ConsumerState<CpCenterView> createState() => _CpCenterViewState();
}

class _CpCenterViewState extends ConsumerState<CpCenterView> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue, d = s.activityData;
    final partner = d['CP'], invite = d['cp.invite'];
    final since = DateTime.tryParse(d['cp.since'] ?? '');
    final days = since == null
        ? 0
        : DateTime.now().difference(since).inDays + 1;
    return Scaffold(
      backgroundColor: const Color(0xFFFFD1E6),
      appBar: AppBar(
        title: const Text('CP Center'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'CP rules',
            onPressed: () => _info(
              context,
              'CP Center',
              'Send an invitation, simulate its acceptance, and grow your local relationship with gifts. This does not send another user an invitation.',
            ),
            icon: const Icon(Icons.help_outline),
          ),
        ],
      ),
      body: ListView(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(22, 25, 22, 30),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF98DDFA), Color(0xFFFFB3D6)],
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Avatar(
                            s.user.avatar,
                            size: 78,
                            round: true,
                            framed: true,
                          ),
                          const SizedBox(height: 8),
                          Text(s.user.name, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        const Text('💗', style: TextStyle(fontSize: 40)),
                        Text(
                          '${days}D',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Text(
                          'Fall in love',
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Avatar(
                            partner == null ? '＋' : '👩',
                            size: 78,
                            round: true,
                            framed: true,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            partner ?? 'Waiting for you',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                LinearProgressIndicator(
                  value:
                      ((int.tryParse(d['cp.points'] ?? '') ?? 0) % 1000) / 1000,
                  backgroundColor: Colors.white54,
                  color: Colors.pinkAccent,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 7),
                Text('Intimacy · ${d['cp.points'] ?? '0'}'),
                const SizedBox(height: 12),
                const Text('🏰', style: TextStyle(fontSize: 140)),
                if (partner == null && invite == null)
                  GoldButton(
                    label: 'Invite a partner',
                    onTap: () async {
                      if (cloudBackendActive) {
                        final people = ref.read(peopleListProvider);
                        final selected = await showModalBottomSheet<String>(
                          context: context,
                          builder: (c) => SafeArea(
                            child: ListView(
                              shrinkWrap: true,
                              children: [
                                const ListTile(title: Text('Choose a partner')),
                                for (final person in people)
                                  ListTile(
                                    leading: Avatar(
                                      person.avatar,
                                      size: 40,
                                      round: true,
                                    ),
                                    title: Text(person.name),
                                    onTap: () => Navigator.pop(c, person.id),
                                  ),
                              ],
                            ),
                          ),
                        );
                        if (selected != null && context.mounted) {
                          perform(
                            context,
                            () => ref
                                .read(loungeProvider.notifier)
                                .communityAction('cp.invite', {'id': selected}),
                          );
                        }
                      } else {
                        final value = await _edit(
                          context,
                          'Partner nickname',
                          '',
                          24,
                        );
                        if (value != null && context.mounted) {
                          perform(
                            context,
                            () => ref
                                .read(loungeProvider.notifier)
                                .communityAction('cp.invite', {'name': value}),
                          );
                        }
                      }
                    },
                  ),
                if (cloudBackendActive && d['cp.incomingId'] != null) ...[
                  Text('${d['cp.incomingName']} invited you'),
                  GoldButton(
                    label: 'Accept invitation',
                    onTap: () => perform(
                      context,
                      () => ref
                          .read(loungeProvider.notifier)
                          .communityAction('cp.accept'),
                    ),
                  ),
                  TextButton(
                    onPressed: () => perform(
                      context,
                      () => ref
                          .read(loungeProvider.notifier)
                          .communityAction('cp.decline'),
                    ),
                    child: const Text('Decline'),
                  ),
                ],
                if (invite != null) ...[
                  Text('Invitation pending · $invite'),
                  const SizedBox(height: 10),
                  if (!cloudBackendActive)
                    GoldButton(
                      label: 'Simulate acceptance',
                      onTap: () => perform(
                        context,
                        () => ref
                            .read(loungeProvider.notifier)
                            .communityAction('cp.accept'),
                      ),
                    ),
                  TextButton(
                    onPressed: () => perform(
                      context,
                      () => ref
                          .read(loungeProvider.notifier)
                          .communityAction('cp.cancel'),
                    ),
                    child: const Text('Cancel invitation'),
                  ),
                ],
              ],
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < 2; i++)
                Expanded(
                  child: TextButton(
                    onPressed: () => setState(() => tab = i),
                    child: Text(
                      ['Ring', 'Gift'][i],
                      style: TextStyle(
                        fontSize: 20,
                        color: tab == i ? Colors.pink : Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                if (tab == 0) ...[
                  const Text('💍', style: TextStyle(fontSize: 75)),
                  const Text(
                    'A special connection',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    partner == null
                        ? 'Invite a partner to begin your local story.'
                        : '$days days together · ${d['cp.points'] ?? '0'} intimacy',
                    textAlign: TextAlign.center,
                  ),
                ] else ...[
                  const Text('🌹', style: TextStyle(fontSize: 75)),
                  const Text('Rose · +100 intimacy'),
                  const SizedBox(height: 16),
                  GoldButton(
                    label: 'Send · 100 demo coins',
                    onTap: () => perform(
                      context,
                      () => ref
                          .read(loungeProvider.notifier)
                          .communityAction('cp.gift'),
                    ),
                  ),
                ],
                if (partner != null) ...[
                  const SizedBox(height: 24),
                  OutlinedButton(
                    onPressed: () async {
                      if (await _confirm(
                            context,
                            'End relationship?',
                            'Remove this local relationship and its intimacy?',
                          ) &&
                          context.mounted) {
                        perform(
                          context,
                          () => ref
                              .read(loungeProvider.notifier)
                              .communityAction('cp.unlink'),
                        );
                      }
                    },
                    child: const Text('End relationship'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ValidationCenterView extends ConsumerStatefulWidget {
  const ValidationCenterView({super.key});
  @override
  ConsumerState<ValidationCenterView> createState() =>
      _ValidationCenterViewState();
}

class _ValidationCenterViewState extends ConsumerState<ValidationCenterView> {
  int offset = 0;
  @override
  Widget build(BuildContext context) => LoungeScaffold(
    title: 'Validation Center',
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 15,
          childAspectRatio: .88,
          children: [
            for (final item in [
              ('Host Center', '🎙️', 0xFFEAF3FF),
              ('Agency Center', '🟠', 0xFFFFF3E7),
              ('Admin Center', '⚙️', 0xFFF3EEFF),
              ('Be host', '📝', 0xFFE3FCFF),
              ('Be agency', '👥', 0xFFDCF8EE),
              ('Invite message', '💌', 0xFFFCE2F0),
            ])
              InkWell(
                onTap: () =>
                    context.push('/validation/${Uri.encodeComponent(item.$1)}'),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Color(item.$3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(item.$2, style: const TextStyle(fontSize: 38)),
                      const SizedBox(height: 10),
                      Text(
                        item.$1,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            const Expanded(
              child: Text('🔥Popular Agents', style: TextStyle(fontSize: 20)),
            ),
            TextButton.icon(
              onPressed: () => setState(() => offset = (offset + 1) % 3),
              icon: const Icon(Icons.refresh),
              label: const Text('Change'),
            ),
          ],
        ),
        for (var i = 0; i < 6; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Avatar(
              ['👩', '👨', '🧑'][(i + offset) % 3],
              size: 48,
              round: true,
            ),
            title: Text(
              [
                'Maya Agency',
                'Golden Voice',
                'Dream Team',
                'Voice House',
                'Star Hosts',
                'Friends Hub',
              ][(i + offset) % 6],
            ),
            subtitle: Text('ID: ${220100 + i + offset} · Demo agent'),
            trailing: Text(
              '👥 ${537 - i * 61}',
              style: const TextStyle(color: orange),
            ),
            onTap: () => context.push('/validation/Be%20host'),
          ),
      ],
    ),
  );
}

class ValidationDetailView extends ConsumerStatefulWidget {
  const ValidationDetailView({required this.title, super.key});
  final String title;
  @override
  ConsumerState<ValidationDetailView> createState() =>
      _ValidationDetailViewState();
}

class _ValidationDetailViewState extends ConsumerState<ValidationDetailView> {
  final name = TextEditingController(),
      contact = TextEditingController(),
      intro = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    name.dispose();
    contact.dispose();
    intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(loungeProvider).requireValue.activityData;
    final role = widget.title.toLowerCase().contains('agency')
        ? 'Agency'
        : 'Host';
    final status = d['verification.$role.status'];
    final form = widget.title.startsWith('Be ');
    return LoungeScaffold(
      title: widget.title,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (widget.title == 'Invite message') ...[
            const EmptyState(label: 'No local agency invitations yet'),
          ] else if (widget.title == 'Admin Center') ...[
            const Icon(
              Icons.admin_panel_settings,
              size: 80,
              color: Colors.deepPurpleAccent,
            ),
            const SizedBox(height: 18),
            const Text(
              'Admin Center',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'This local profile has no administrator role.',
              textAlign: TextAlign.center,
            ),
          ] else if (form) ...[
            Text(
              'Become a ${role.toLowerCase()}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Complete an application saved on this device. No documents are uploaded.',
            ),
            const SizedBox(height: 20),
            TextField(
              controller: name,
              maxLength: 40,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: contact,
              maxLength: 80,
              decoration: const InputDecoration(
                labelText: 'Contact information',
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: intro,
              maxLength: 500,
              minLines: 4,
              maxLines: 7,
              decoration: InputDecoration(
                labelText: role == 'Host'
                    ? 'Introduce yourself'
                    : 'Agency introduction',
              ),
            ),
            const SizedBox(height: 20),
            GoldButton(
              label: busy ? 'Saving…' : 'Submit local application',
              onTap: busy
                  ? null
                  : () async {
                      setState(() => busy = true);
                      final ok = await perform(
                        context,
                        () => ref
                            .read(loungeProvider.notifier)
                            .communityAction('verification.submit', {
                              'role': role,
                              'name': name.text,
                              'contact': contact.text,
                              'introduction': intro.text,
                            }),
                        success: 'Local application saved',
                      );
                      if (context.mounted) {
                        setState(() => busy = false);
                        if (ok) context.pop();
                      }
                    },
            ),
          ] else ...[
            Icon(
              role == 'Host' ? Icons.mic : Icons.groups,
              size: 80,
              color: orange,
            ),
            const SizedBox(height: 18),
            Text(
              '$role Center',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            if (status != null) ...[
              ListTile(
                title: const Text('Application status'),
                trailing: Chip(label: Text(status)),
              ),
              ListTile(
                title: Text(d['verification.$role.name'] ?? ''),
                subtitle: Text(d['verification.$role.introduction'] ?? ''),
              ),
              const Text(
                'Awaiting review · local application only',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: () => perform(
                  context,
                  () => ref.read(loungeProvider.notifier).communityAction(
                    'verification.cancel',
                    {'role': role},
                  ),
                ),
                child: const Text('Withdraw application'),
              ),
            ] else ...[
              const Text(
                'Start your journey with a local application.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              GoldButton(
                label: 'Be ${role.toLowerCase()}',
                onTap: () =>
                    context.push('/validation/Be%20${role.toLowerCase()}'),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

Future<void> _info(BuildContext context, String title, String body) =>
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('OK'),
          ),
        ],
      ),
    );
Future<bool> _confirm(BuildContext context, String title, String body) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    ) ??
    false;
Future<String?> _edit(
  BuildContext context,
  String title,
  String value,
  int max,
) async {
  final controller = TextEditingController(text: value);
  final result = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        maxLength: max,
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(c, controller.text),
          child: const Text('Confirm'),
        ),
      ],
    ),
  );
  // Dispose after the closing route has removed its text field.
  await Future<void>.delayed(const Duration(milliseconds: 300));
  controller.dispose();
  return result;
}
