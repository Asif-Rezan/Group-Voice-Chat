import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/people.dart';
import '../../data/firebase/community_directory.dart';
import '../../../../core/firebase/firebase_runtime.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';

class PeopleView extends ConsumerStatefulWidget {
  const PeopleView({super.key});
  @override
  ConsumerState<PeopleView> createState() => _PeopleViewState();
}

class _PeopleViewState extends ConsumerState<PeopleView> {
  String query = '';
  @override
  Widget build(BuildContext context) => LoungeScaffold(
    title: 'Find friends',
    golden: true,
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search name or ID',
            ),
            onChanged: (v) => setState(() => query = v.toLowerCase()),
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              for (final p
                  in ref
                      .watch(peopleListProvider)
                      .where(
                        (p) =>
                            '${p.name} ${p.id}'.toLowerCase().contains(query),
                      ))
                PersonTile(person: p),
            ],
          ),
        ),
      ],
    ),
  );
}

class PersonTile extends ConsumerWidget {
  const PersonTile({required this.person, super.key});
  final DemoPerson person;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(loungeProvider).requireValue.activityData;
    return ListTile(
      leading: Avatar(person.avatar, size: 48, round: true),
      title: Text(person.name),
      subtitle: Text(
        'ID: ${person.id} · ${d['friend:${person.id}'] == 'friend'
            ? 'Friend'
            : cloudBackendActive
            ? 'Profile'
            : 'Demo profile'}',
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/person/${person.id}'),
    );
  }
}

class PersonView extends ConsumerStatefulWidget {
  const PersonView({required this.id, super.key});
  final String id;
  @override
  ConsumerState<PersonView> createState() => _PersonViewState();
}

class _PersonViewState extends ConsumerState<PersonView> {
  bool busy = false;
  Future<void> action(
    String name, [
    Map<String, String> fields = const {},
  ]) async {
    if (busy) return;
    setState(() => busy = true);
    await perform(
      context,
      () => ref.read(loungeProvider.notifier).communityAction('person.$name', {
        'id': widget.id,
        ...fields,
      }),
    );
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final p = ref
        .watch(peopleListProvider)
        .where((p) => p.id == widget.id)
        .firstOrNull;
    if (p == null) {
      return const LoungeScaffold(
        title: 'Profile',
        body: EmptyState(label: 'Profile not found'),
      );
    }
    final d = ref.watch(loungeProvider).requireValue.activityData;
    final friend = d['friend:${p.id}'],
        blocked = d['blocked:${p.id}'] == 'yes',
        followed = d['follow:${p.id}'] == 'yes';
    return LoungeScaffold(
      title: p.name,
      golden: true,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: Avatar(p.avatar, size: 110, round: true, framed: true)),
          const SizedBox(height: 18),
          Text(
            p.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'ID: ${p.id} · ${p.country}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Text(p.signature, textAlign: TextAlign.center),
          const SizedBox(height: 25),
          Text(
            cloudBackendActive ? 'Community profile' : 'Local sample profile',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          if (blocked)
            const Center(child: Chip(label: Text('Blocked')))
          else ...[
            GoldButton(
              label: followed ? 'Following' : 'Follow',
              onTap: busy ? null : () => action('follow'),
            ),
            const SizedBox(height: 12),
            GoldButton(
              label: 'Message',
              onTap: () => context.push(
                cloudBackendActive ? '/chat/user:${p.id}' : '/chat/${p.name}',
              ),
            ),
            const SizedBox(height: 12),
            if (friend == 'incoming')
              Row(
                children: [
                  Expanded(
                    child: GoldButton(
                      label: 'Accept request',
                      onTap: busy ? null : () => action('accept'),
                    ),
                  ),
                  TextButton(
                    onPressed: busy ? null : () => action('remove'),
                    child: const Text('Decline'),
                  ),
                ],
              )
            else
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () => action(
                        friend == 'friend' || friend == 'outgoing'
                            ? 'remove'
                            : 'invite',
                      ),
                child: Text(
                  friend == 'friend'
                      ? 'Remove friend'
                      : friend == 'outgoing'
                      ? 'Cancel request'
                      : 'Add friend',
                ),
              ),
            if (!cloudBackendActive && friend != 'friend')
              TextButton(
                onPressed: busy ? null : () => action('simulate'),
                child: const Text('Simulate incoming invitation'),
              ),
          ],
          const Divider(height: 30),
          ListTile(
            leading: const Icon(Icons.block),
            title: Text(blocked ? 'Unblock' : 'Block'),
            onTap: busy ? null : () => action('block'),
          ),
          ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: const Text('Report'),
            subtitle: d.containsKey('report:${p.id}')
                ? const Text('Local report saved')
                : null,
            onTap: () async {
              final reason = await showModalBottomSheet<String>(
                context: context,
                builder: (c) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ListTile(title: Text('Report reason')),
                      for (final reason in [
                        'Spam',
                        'Harassment',
                        'Inappropriate profile',
                        'Other',
                      ])
                        ListTile(
                          title: Text(reason),
                          onTap: () => Navigator.pop(c, reason),
                        ),
                    ],
                  ),
                ),
              );
              if (reason != null && mounted) {
                action('report', {'reason': reason});
              }
            },
          ),
        ],
      ),
    );
  }
}

class ApplicationsView extends ConsumerWidget {
  const ApplicationsView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(loungeProvider).requireValue.activityData;
    final pending = ref
        .watch(peopleListProvider)
        .where((p) => {'incoming', 'outgoing'}.contains(d['friend:${p.id}']))
        .toList();
    return LoungeScaffold(
      title: 'Application',
      golden: true,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (pending.isEmpty)
            const SizedBox(
              height: 250,
              child: EmptyState(label: 'No friend requests'),
            ),
          for (final p in pending)
            Card(
              child: Column(
                children: [
                  PersonTile(person: p),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          d['friend:${p.id}'] == 'incoming'
                              ? 'Incoming request'
                              : 'Request pending',
                        ),
                        const Spacer(),
                        if (d['friend:${p.id}'] == 'incoming')
                          TextButton(
                            onPressed: () => perform(
                              context,
                              () => ref
                                  .read(loungeProvider.notifier)
                                  .communityAction('person.accept', {
                                    'id': p.id,
                                  }),
                            ),
                            child: const Text('Accept'),
                          ),
                        TextButton(
                          onPressed: () => perform(
                            context,
                            () => ref
                                .read(loungeProvider.notifier)
                                .communityAction('person.remove', {'id': p.id}),
                          ),
                          child: Text(
                            d['friend:${p.id}'] == 'incoming'
                                ? 'Decline'
                                : 'Cancel',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          GoldButton(
            label: 'Find friends',
            onTap: () => context.push('/people'),
          ),
        ],
      ),
    );
  }
}

class FriendsList extends ConsumerWidget {
  const FriendsList({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(loungeProvider).requireValue;
    final friends = ref
        .watch(peopleListProvider)
        .where((p) => s.activityData['friend:${p.id}'] == 'friend')
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text('${friends.length} friends'),
              const Spacer(),
              TextButton.icon(
                onPressed: () => context.push('/people'),
                icon: const Icon(Icons.person_add_alt),
                label: const Text('Find friends'),
              ),
            ],
          ),
        ),
        Expanded(
          child: friends.isEmpty
              ? const EmptyState(
                  label: 'No friends yet. Find people to connect.',
                )
              : ListView(
                  children: [for (final p in friends) PersonTile(person: p)],
                ),
        ),
      ],
    );
  }
}
