import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/reference_art.dart';
import '../../domain/models.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';

class MomentsView extends ConsumerStatefulWidget {
  const MomentsView({super.key});
  @override
  ConsumerState<MomentsView> createState() => _MomentsViewState();
}

class _MomentsViewState extends ConsumerState<MomentsView> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final moments = [...ref.watch(loungeProvider).requireValue.moments];
    if (tab == 0) moments.sort((a, b) => b.likes.compareTo(a.likes));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 16, 0),
          child: Row(
            children: [
              for (var i = 0; i < 2; i++)
                TextButton(
                  onPressed: () => setState(() => tab = i),
                  child: Text(
                    ['Hot', 'New'][i],
                    style: TextStyle(
                      color: tab == i ? ink : const Color(0xFFAA914A),
                      fontSize: tab == i ? 21 : 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              const Spacer(),
              IconButton(
                tooltip: 'Create moment',
                onPressed: () => context.push('/compose'),
                icon: const Icon(Icons.edit_square, color: Color(0xFFC49B1E)),
              ),
            ],
          ),
        ),
        Expanded(
          child: moments.isEmpty
              ? const EmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 16, bottom: 20),
                  itemCount: moments.length,
                  itemBuilder: (context, index) =>
                      MomentCard(moment: moments[index]),
                ),
        ),
      ],
    );
  }
}

class MomentCard extends ConsumerWidget {
  const MomentCard({required this.moment, super.key});
  final Moment moment;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFF3E8CB)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Avatar(moment.avatar, size: 42, round: true),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    moment.author,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${moment.createdAt.month}/${moment.createdAt.day} · Local moment',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (_) => perform(
                context,
                () => ref.read(loungeProvider.notifier).deleteMoment(moment.id),
              ),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'delete', child: Text('Delete moment')),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(moment.content, style: const TextStyle(height: 1.5)),
        if (moment.illustration.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            height: 160,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [cream, Color(0xFFFFE8ED)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              moment.illustration,
              style: const TextStyle(fontSize: 75),
            ),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                '# ${moment.topic}',
                style: const TextStyle(fontSize: 12, color: Color(0xFFDDA12B)),
              ),
            ),
            IconButton(
              tooltip: 'Like moment',
              onPressed: () => perform(
                context,
                () => ref.read(loungeProvider.notifier).toggleLike(moment.id),
              ),
              icon: Icon(
                moment.liked ? Icons.favorite : Icons.favorite_border,
                size: 20,
                color: moment.liked ? Colors.pinkAccent : Colors.grey,
              ),
            ),
            Text('${moment.likes}', style: const TextStyle(fontSize: 12)),
          ],
        ),
      ],
    ),
  );
}

class ComposeView extends ConsumerStatefulWidget {
  const ComposeView({super.key});
  @override
  ConsumerState<ComposeView> createState() => _ComposeViewState();
}

class _ComposeViewState extends ConsumerState<ComposeView> {
  final content = TextEditingController();
  String topic = 'Daily life', illustration = '';
  bool saving = false;
  static const topics = [
    'Daily life',
    'Me and YoSo',
    'My Farm',
    'Romantic',
    'travel',
    'gourmet food',
  ];
  @override
  void dispose() {
    content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LoungeScaffold(
    title: 'Post',
    actions: [
      TextButton(
        onPressed: saving ? null : _post,
        child: Text(saving ? '…' : 'Post'),
      ),
    ],
    body: Container(
      color: const Color(0xFFF7F7F7),
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const SizedBox(height: 16),
          const Text(
            'Add Content',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [cream, Colors.white],
              ),
              borderRadius: BorderRadius.circular(9),
            ),
            child: TextField(
              controller: content,
              maxLength: 200,
              maxLines: 7,
              decoration: InputDecoration(
                hintText:
                    'Adding a relevant topic makes your post more likely to be featured.',
                hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFFB39B68)),
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Add a topic',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final t in topics)
                ChoiceChip(
                  showCheckmark: false,
                  label: Text('# $t', style: const TextStyle(fontSize: 11)),
                  selected: topic == t,
                  selectedColor: const Color(0xFFFFD86A),
                  backgroundColor: const Color(0xFFF9EDC7),
                  side: BorderSide.none,
                  padding: EdgeInsets.zero,
                  onSelected: (_) => setState(() => topic = t),
                ),
            ],
          ),
          const SizedBox(height: 28),
          const Text(
            'Add Pictures',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () async {
                final choice = await showModalBottomSheet<String>(
                  context: context,
                  showDragHandle: true,
                  builder: (context) => Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Choose a local illustration',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            for (final e in [
                              '🌅',
                              '🌸',
                              '🌴',
                              '☕',
                              '🎉',
                              '💖',
                              '🦋',
                              '🌈',
                            ])
                              GestureDetector(
                                onTap: () => Navigator.pop(context, e),
                                child: Avatar(e, size: 65),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
                if (choice != null) setState(() => illustration = choice);
              },
              child: Container(
                width: 116,
                height: 116,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFAE9355)),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFEBC0), Colors.white],
                  ),
                ),
                child: illustration.isEmpty
                    ? const Icon(
                        Icons.add_photo_alternate_outlined,
                        color: Color(0xFFA68C44),
                        size: 36,
                      )
                    : Center(
                        child: Text(
                          illustration,
                          style: const TextStyle(fontSize: 54),
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Pictures use local illustrations in this preview.',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    ),
  );
  Future<void> _post() async {
    setState(() => saving = true);
    final ok = await perform(
      context,
      () => ref
          .read(loungeProvider.notifier)
          .postMoment(content.text, topic, illustration),
    );
    if (!mounted) return;
    setState(() => saving = false);
    if (ok) context.pop();
  }
}

class MessagesView extends ConsumerStatefulWidget {
  const MessagesView({super.key});
  @override
  ConsumerState<MessagesView> createState() => _MessagesViewState();
}

class _MessagesViewState extends ConsumerState<MessagesView> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue;
    final chats = s.chats.entries
        .where((c) => !s.rooms.any((r) => r.id == c.key))
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Row(
            children: [
              for (var i = 0; i < 2; i++)
                TextButton(
                  onPressed: () => setState(() => tab = i),
                  child: Text(
                    ['Message', 'Friend'][i],
                    style: TextStyle(
                      fontSize: tab == i ? 23 : 18,
                      color: tab == i ? ink : const Color(0xFFA58A3E),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (tab == 0) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final item in [
                  ('🔮', 'Moments'),
                  ('📣', 'Notice'),
                  ('👥', 'Application'),
                ])
                  InkWell(
                    onTap: () => context.push('/inbox/${item.$2}'),
                    child: Column(
                      children: [
                        ReferenceArt(
                          switch (item.$2) {
                            'Moments' => 'ic_message_moment.webp',
                            'Notice' => 'ic_message_system_notice.webp',
                            _ => 'ic_message_friend_apply.webp',
                          },
                          width: 48,
                          height: 48,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.$2,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          ListTile(
            leading: const Avatar('🌻', size: 45, round: true),
            title: const Text(
              'Contact us',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            subtitle: const Text('Contact us for problem feedback'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/chat/Contact%20us'),
          ),
          Expanded(
            child: chats.isEmpty
                ? const EmptyState(label: 'No Conversation for All')
                : ListView(
                    children: [
                      for (final c in chats)
                        ListTile(
                          leading: const Avatar('💬', size: 44, round: true),
                          title: Text(c.key),
                          subtitle: Text(
                            c.value.last.text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => context.push(
                            '/chat/${Uri.encodeComponent(c.key)}',
                          ),
                        ),
                    ],
                  ),
          ),
        ] else
          Expanded(
            child: s.followedRooms.isEmpty
                ? const EmptyState(
                    label: 'No friends yet. Follow a room to connect.',
                  )
                : ListView(
                    children: [
                      for (final r in s.rooms.where(
                        (r) => s.followedRooms.contains(r.id),
                      ))
                        ListTile(
                          leading: Avatar(r.avatar, size: 46, round: true),
                          title: Text(r.name),
                          subtitle: const Text('Following'),
                          trailing: const Icon(Icons.chat_bubble_outline),
                          onTap: () => context.push(
                            '/chat/${Uri.encodeComponent(r.name)}',
                          ),
                        ),
                    ],
                  ),
          ),
      ],
    );
  }
}

class ChatView extends ConsumerStatefulWidget {
  const ChatView({required this.name, super.key});
  final String name;
  @override
  ConsumerState<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends ConsumerState<ChatView> {
  final message = TextEditingController();
  @override
  void dispose() {
    message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages =
        ref.watch(loungeProvider).requireValue.chats[widget.name] ?? [];
    return LoungeScaffold(
      title: widget.name,
      golden: true,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            color: cream,
            child: const Text(
              'Local conversation · Messages stay on this device',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Color(0xFF96752A)),
            ),
          ),
          Expanded(
            child: messages.isEmpty
                ? const EmptyState(label: 'Say hello to start a conversation')
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, i) {
                      final m = messages[messages.length - 1 - i];
                      return Align(
                        alignment: m.mine
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          constraints: const BoxConstraints(maxWidth: 280),
                          decoration: BoxDecoration(
                            color: m.mine
                                ? const Color(0xFFFFE488)
                                : const Color(0xFFF1F1F1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(m.text),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: message,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      hintText: 'Message…',
                      counterText: '',
                      filled: true,
                      fillColor: Color(0xFFF5F5F5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(30)),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: ink,
                  ),
                  tooltip: 'Send message',
                  onPressed: () async {
                    final text = message.text;
                    final ok = await perform(
                      context,
                      () => ref
                          .read(loungeProvider.notifier)
                          .sendMessage(widget.name, text),
                    );
                    if (ok) message.clear();
                  },
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
