import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';

class RoomSettingsView extends ConsumerStatefulWidget {
  const RoomSettingsView({required this.id, super.key});
  final String id;
  @override
  ConsumerState<RoomSettingsView> createState() => _RoomSettingsViewState();
}

class _RoomSettingsViewState extends ConsumerState<RoomSettingsView> {
  final name = TextEditingController(), description = TextEditingController();
  bool initialized = false, games = true, invite = true, busy = false;
  @override
  void dispose() {
    name.dispose();
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue;
    final room = s.rooms.where((r) => r.id == widget.id).firstOrNull;
    if (room == null || !room.owner) {
      return const LoungeScaffold(
        title: 'Room settings',
        body: EmptyState(
          label: 'Only the room owner can change these settings.',
        ),
      );
    }
    if (!initialized) {
      name.text = room.name;
      description.text = room.description;
      games = s.activityData['room:${room.id}:games'] != 'no';
      invite = s.activityData['room:${room.id}:invite'] != 'no';
      initialized = true;
    }
    return LoungeScaffold(
      title: 'Room settings',
      golden: true,
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextField(
            controller: name,
            maxLength: 30,
            decoration: const InputDecoration(labelText: 'Room name'),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: description,
            maxLength: 200,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Room announcement'),
          ),
          const SizedBox(height: 22),
          const Text(
            'Permissions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Enable local games'),
            value: games,
            onChanged: busy ? null : (v) => setState(() => games = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Allow room invitations'),
            value: invite,
            onChanged: busy ? null : (v) => setState(() => invite = v),
          ),
          const SizedBox(height: 20),
          GoldButton(
            label: busy ? 'Saving…' : 'Save settings',
            onTap: busy
                ? null
                : () async {
                    setState(() => busy = true);
                    await perform(
                      context,
                      () => ref
                          .read(loungeProvider.notifier)
                          .communityAction('room.settings', {
                            'id': room.id,
                            'name': name.text,
                            'description': description.text,
                            'games': games ? 'yes' : 'no',
                            'invite': invite ? 'yes' : 'no',
                          }),
                      success: 'Room settings saved',
                    );
                    if (mounted) setState(() => busy = false);
                  },
          ),
        ],
      ),
    );
  }
}
