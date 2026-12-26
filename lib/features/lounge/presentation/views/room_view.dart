import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';

class RoomSession {
  const RoomSession(
    this.room, {
    this.seat,
    this.muted = true,
    this.locked = const {0, 3, 4},
  });
  final ChatRoom room;
  final int? seat;
  final bool muted;
  final Set<int> locked;
}

final roomSessionProvider =
    NotifierProvider<RoomSessionController, RoomSession?>(
      RoomSessionController.new,
    );

class RoomSessionController extends Notifier<RoomSession?> {
  @override
  RoomSession? build() => null;
  void enter(ChatRoom room) {
    if (state?.room.id != room.id) state = RoomSession(room);
  }

  void seat(int index) {
    final s = state!;
    state = RoomSession(
      s.room,
      seat: s.seat == index ? null : index,
      muted: s.muted,
      locked: s.locked,
    );
  }

  void mute() {
    final s = state!;
    state = RoomSession(
      s.room,
      seat: s.seat,
      muted: !s.muted,
      locked: s.locked,
    );
  }

  void lock(int index) {
    final s = state!;
    final locked = {...s.locked};
    if (!locked.add(index)) locked.remove(index);
    state = RoomSession(
      s.room,
      seat: s.seat == index ? null : s.seat,
      muted: s.muted,
      locked: locked,
    );
  }

  void leave() => state = null;
}

final activeRoomProvider = NotifierProvider<ActiveRoom, ChatRoom?>(
  ActiveRoom.new,
);

class ActiveRoom extends Notifier<ChatRoom?> {
  @override
  ChatRoom? build() => null;
  void minimize(ChatRoom room) => state = room;
  void leave() {
    state = null;
    ref.read(roomSessionProvider.notifier).leave();
  }
}

class RoomView extends ConsumerStatefulWidget {
  const RoomView({required this.id, super.key});
  final String id;
  @override
  ConsumerState<RoomView> createState() => _RoomViewState();
}

class _RoomViewState extends ConsumerState<RoomView> {
  int chatTab = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final room = ref
          .read(loungeProvider)
          .requireValue
          .rooms
          .where((r) => r.id == widget.id)
          .firstOrNull;
      if (room != null) {
        ref.read(roomSessionProvider.notifier).enter(room);
        perform(
          context,
          () => ref.read(loungeProvider.notifier).visit(room.id),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue;
    final room = s.rooms.where((r) => r.id == widget.id).firstOrNull;
    final session = ref.watch(roomSessionProvider);
    if (room == null) {
      return const LoungeScaffold(
        title: 'Room',
        body: EmptyState(label: 'Room not found'),
      );
    }
    final messages = s.chats[room.id] ?? [];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _exit(room);
        },
        child: Scaffold(
          backgroundColor: const Color(0xFF08051E),
          body: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: GalaxyPainter(
                    style: s.equipped['Theme'] == 'palace' ? 1 : room.style,
                  ),
                ),
              ),
              Positioned(
                top: 90,
                left: -20,
                right: -20,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: .13,
                    child: Column(
                      children: [
                        const Text(
                          'WELCOME',
                          style: TextStyle(
                            color: gold,
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 5,
                          ),
                        ),
                        const SizedBox(height: 26),
                        Text(
                          room.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 46,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'A place to\nbelong.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 60,
                            height: 1.2,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF75E4F6),
                          ),
                        ),
                        const SizedBox(height: 30),
                        const Text(
                          '✦',
                          style: TextStyle(fontSize: 170, color: gold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 8, 0),
                      child: Row(
                        children: [
                          Avatar(room.avatar, size: 42, round: true),
                          const SizedBox(width: 7),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _roomInfo(room),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    room.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'ID: ${room.id}',
                                    style: const TextStyle(
                                      color: Color(0xFFFFDB68),
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Follow room',
                            onPressed: () => perform(
                              context,
                              () => ref
                                  .read(loungeProvider.notifier)
                                  .toggleFollow(room.id),
                            ),
                            icon: Icon(
                              s.followedRooms.contains(room.id)
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: gold,
                              size: 23,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Room members',
                            onPressed: () => _members(room),
                            icon: const Icon(
                              Icons.people_outline,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Exit room',
                            onPressed: () => _exit(room),
                            icon: const Icon(
                              Icons.power_settings_new,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 9, 20, 14),
                      child: Row(
                        children: [
                          const Text(
                            '🏆 635.90M ›',
                            style: TextStyle(color: gold, fontSize: 12),
                          ),
                          const Spacer(),
                          Text(
                            '♫ ${room.people}  ·  Local room',
                            style: const TextStyle(
                              color: Color(0xFFE4D9B3),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (MediaQuery.sizeOf(context).height >= 800)
                      const SizedBox(height: 40),
                    LayoutBuilder(
                      builder: (context, c) => Wrap(
                        children: [
                          for (var i = 0; i < 15; i++)
                            SizedBox(
                              width: c.maxWidth / 5,
                              height: MediaQuery.sizeOf(context).height < 800
                                  ? 77
                                  : 110,
                              child: GestureDetector(
                                onTap: () => _seat(i, room, session),
                                onLongPress: room.owner
                                    ? () => ref
                                          .read(roomSessionProvider.notifier)
                                          .lock(i)
                                    : null,
                                child: Column(
                                  children: [
                                    Container(
                                      width: 46,
                                      height: 46,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: session?.seat == i
                                              ? const [
                                                  Color(0xFFAC7E24),
                                                  Color(0xFF5D3A8A),
                                                ]
                                              : const [
                                                  Color(0xFF736785),
                                                  Color(0xFF342B48),
                                                ],
                                        ),
                                        border: Border.all(
                                          color: session?.seat == i
                                              ? gold
                                              : Colors.white24,
                                          width: 2,
                                        ),
                                        boxShadow: session?.seat == i
                                            ? const [
                                                BoxShadow(
                                                  color: Color(0x66FFC924),
                                                  blurRadius: 12,
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: session?.seat == i
                                          ? Text(
                                              s.user.avatar,
                                              style: const TextStyle(
                                                fontSize: 25,
                                              ),
                                            )
                                          : Icon(
                                              session?.locked.contains(i) ==
                                                      true
                                                  ? Icons.lock_rounded
                                                  : Icons.chair_outlined,
                                              color: Colors.white54,
                                              size: 23,
                                            ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      session?.seat == i
                                          ? s.user.name
                                          : 'no.${i + 1}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        const SizedBox(width: 12),
                        for (var i = 0; i < 3; i++)
                          TextButton(
                            onPressed: () => setState(() => chatTab = i),
                            child: Text(
                              ['All Chat', 'Gifts', 'Notify'][i],
                              style: TextStyle(
                                color: chatTab == i ? gold : Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black38,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      width: double.infinity,
                      child: Text(
                        room.description,
                        style: const TextStyle(
                          color: Color(0xFFFFE087),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        reverse: true,
                        padding: const EdgeInsets.all(14),
                        children: [
                          for (final m in messages.reversed.where(
                            (m) =>
                                chatTab == 0 ||
                                (chatTab == 1 && m.text.startsWith('sent ')),
                          ))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 7),
                              child: Wrap(
                                children: [
                                  Text(
                                    '${s.user.name}: ',
                                    style: const TextStyle(
                                      color: Color(0xFFB4D4FF),
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    m.text,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (chatTab != 1)
                            Text(
                              '${s.user.name} enters the room',
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 11,
                              ),
                            ),
                          if (chatTab == 2)
                            const Padding(
                              padding: EdgeInsets.only(bottom: 8),
                              child: Text(
                                'Local simulation. Microphone and live audio are not connected.',
                                style: TextStyle(color: gold, fontSize: 11),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton.icon(
                            onPressed: () => _chat(room),
                            icon: const Icon(
                              Icons.chat_outlined,
                              size: 18,
                              color: gold,
                            ),
                            label: const Text(
                              'Say Hi',
                              style: TextStyle(color: gold, fontSize: 11),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Emoji',
                            onPressed: () => _emojis(room),
                            icon: const Icon(
                              Icons.sentiment_satisfied_alt,
                              color: gold,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _gifts(room),
                            child: Container(
                              width: 58,
                              height: 58,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: gold),
                                gradient: const RadialGradient(
                                  colors: [
                                    Color(0xFFE6BE3B),
                                    Color(0xFF8F5E20),
                                  ],
                                ),
                              ),
                              child: const Text(
                                '🎁',
                                style: TextStyle(fontSize: 36),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: session?.muted == false
                                ? 'Mute simulated mic'
                                : 'Unmute simulated mic',
                            onPressed: () {
                              if (session?.seat == null) {
                                toast(context, 'Choose an open seat first.');
                              } else {
                                ref.read(roomSessionProvider.notifier).mute();
                              }
                            },
                            icon: Icon(
                              session?.muted == false
                                  ? Icons.mic
                                  : Icons.mic_off,
                              color: gold,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Room tools',
                            onPressed: () => _tools(room),
                            icon: const Icon(
                              Icons.grid_view_rounded,
                              color: gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _seat(int i, ChatRoom room, RoomSession? session) {
    if (session?.locked.contains(i) == true) {
      toast(
        context,
        room.owner
            ? 'Long press this seat to unlock it.'
            : 'This seat is locked by the host.',
      );
      return;
    }
    ref.read(roomSessionProvider.notifier).seat(i);
  }

  Future<void> _roomInfo(ChatRoom room) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Avatar(room.avatar, size: 80),
          const SizedBox(height: 15),
          Text(
            room.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('ID: ${room.id}'),
          const SizedBox(height: 18),
          Text(room.description),
          const SizedBox(height: 20),
          GoldButton(
            label: 'Copy room ID',
            onTap: () => copyText(context, room.id),
          ),
        ],
      ),
    ),
  );
  Future<void> _members(ChatRoom room) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Room members · ${room.people}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: Avatar(
              ref.read(loungeProvider).requireValue.user.avatar,
              size: 44,
              round: true,
            ),
            title: Text(ref.read(loungeProvider).requireValue.user.name),
            subtitle: const Text('You · local preview'),
          ),
          const Text(
            'Other participants are demo room metadata.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    ),
  );
  Future<void> _exit(ChatRoom room) async {
    final exit = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Room exit',
      barrierColor: Colors.black87,
      pageBuilder: (context, a, b) => Material(
        color: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final option in [
              ('Minimize', Icons.open_in_full),
              ('Exit', Icons.power_settings_new),
            ])
              GestureDetector(
                onTap: () => Navigator.pop(context, option.$1),
                child: Column(
                  children: [
                    Container(
                      width: 86,
                      height: 86,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: goldGradient,
                      ),
                      child: Icon(option.$2, size: 40, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      option.$1,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
    if (!mounted || exit == null) return;
    if (exit == 'Minimize') {
      ref.read(activeRoomProvider.notifier).minimize(room);
    } else {
      ref.read(activeRoomProvider.notifier).leave();
    }
    // PopScope deliberately prevents system exits; explicit router pop leaves once.
    context.pop();
  }

  Future<void> _chat(ChatRoom room) async {
    final controller = TextEditingController();
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                autofocus: true,
                maxLength: 200,
                decoration: const InputDecoration(
                  hintText: 'Say something nice…',
                  counterText: '',
                ),
              ),
            ),
            IconButton(
              tooltip: 'Send room message',
              onPressed: () => Navigator.pop(context, controller.text),
              icon: const Icon(Icons.send, color: orange),
            ),
          ],
        ),
      ),
    );
    // Let the sheet finish its exit animation before disposing its controller.
    if (text != null && mounted) {
      await perform(
        context,
        () => ref.read(loungeProvider.notifier).sendMessage(room.id, text),
      );
    }
    Future<void>.delayed(const Duration(milliseconds: 400), controller.dispose);
  }

  Future<void> _emojis(ChatRoom room) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.all(24),
      child: Wrap(
        spacing: 20,
        runSpacing: 20,
        children: [
          for (final e in ['😊', '💛', '👋', '🎉', '😂', '😍', '🔥', '👏'])
            GestureDetector(
              onTap: () async {
                await perform(
                  context,
                  () =>
                      ref.read(loungeProvider.notifier).sendMessage(room.id, e),
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(e, style: const TextStyle(fontSize: 35)),
            ),
        ],
      ),
    ),
  );
  Future<void> _gifts(ChatRoom room) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF080622),
    builder: (context) => GiftPanel(roomId: room.id),
  );
  Future<void> _tools(ChatRoom room) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.all(20),
      child: Wrap(
        spacing: 20,
        runSpacing: 20,
        children: [
          for (final tool in [
            ('📋', 'Room info'),
            ('🔗', 'Copy link'),
            ('🎨', 'Themes'),
            ('🎮', 'Games'),
          ])
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                switch (tool.$2) {
                  case 'Room info':
                    _roomInfo(room);
                  case 'Copy link':
                    copyText(this.context, 'yoso-local://room/${room.id}');
                  case 'Themes':
                    this.context.push('/store');
                  case 'Games':
                    this.context.push('/activity/Local%20Games');
                }
              },
              child: SizedBox(
                width: 64,
                child: Column(
                  children: [
                    Text(tool.$1, style: const TextStyle(fontSize: 32)),
                    const SizedBox(height: 6),
                    Text(tool.$2, style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class GiftPanel extends ConsumerStatefulWidget {
  const GiftPanel({required this.roomId, super.key});
  final String roomId;
  @override
  ConsumerState<GiftPanel> createState() => _GiftPanelState();
}

class _GiftPanelState extends ConsumerState<GiftPanel> {
  int selected = 0, quantity = 1, tab = 0;
  bool sending = false;
  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(loungeProvider).requireValue.balance;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'All Mic  ⌄',
              style: TextStyle(color: gold, fontSize: 13),
            ),
            const SizedBox(height: 18),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < 6; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: GestureDetector(
                        onTap: () => setState(() => tab = i),
                        child: Text(
                          [
                            'Gift',
                            'Lucky',
                            'CP',
                            'National',
                            'Exclusive',
                            'Bag',
                          ][i],
                          style: TextStyle(
                            color: tab == i ? gold : Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (tab != 0)
              const SizedBox(
                height: 190,
                child: Center(
                  child: Text(
                    'No gifts in this category yet',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, c) => Wrap(
                  children: [
                    for (var i = 0; i < giftItems.length; i++)
                      GestureDetector(
                        onTap: () => setState(() => selected = i),
                        child: Container(
                          width: c.maxWidth / 4,
                          height: 94,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: selected == i ? gold : Colors.transparent,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                giftItems[i].emoji,
                                style: const TextStyle(fontSize: 34),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '🪙 ${giftItems[i].price}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      this.context.push('/wallet');
                    },
                    child: Text(
                      '🪙 $balance  › Recharge',
                      style: const TextStyle(color: gold, fontSize: 12),
                    ),
                  ),
                ),
                DropdownButton<int>(
                  dropdownColor: const Color(0xFF171134),
                  value: quantity,
                  underline: const SizedBox.shrink(),
                  style: const TextStyle(color: gold),
                  items: [
                    for (final n in [1, 9, 10, 99])
                      DropdownMenuItem(value: n, child: Text('$n')),
                  ],
                  onChanged: (v) => setState(() => quantity = v!),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 80,
                  child: GoldButton(
                    height: 34,
                    label: sending ? '…' : 'Send',
                    onTap: sending || tab != 0
                        ? null
                        : () async {
                            setState(() => sending = true);
                            final ok = await perform(
                              context,
                              () => ref
                                  .read(loungeProvider.notifier)
                                  .sendGift(
                                    widget.roomId,
                                    giftItems[selected],
                                    quantity,
                                  ),
                              success:
                                  '${giftItems[selected].emoji} Gift sent locally',
                            );
                            if (mounted) {
                              setState(() => sending = false);
                              if (ok && context.mounted) Navigator.pop(context);
                            }
                          },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class GalaxyPainter extends CustomPainter {
  GalaxyPainter({required this.style});
  final int style;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: style == 1
              ? const [Color(0xFF301407), Color(0xFF0D0811), Color(0xFF34200C)]
              : const [Color(0xFF170922), Color(0xFF030619), Color(0xFF180C33)],
        ).createShader(Offset.zero & size),
    );
    final random = math.Random(42);
    for (var i = 0; i < 120; i++) {
      final p = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      canvas.drawCircle(
        p,
        random.nextDouble() * 1.3,
        Paint()
          ..color = Colors.white.withValues(alpha: random.nextDouble() * .5),
      );
    }
    for (final origin in [
      Offset(size.width * .15, size.height * .68),
      Offset(size.width * .85, size.height * .64),
    ]) {
      canvas.drawCircle(
        origin,
        95,
        Paint()
          ..color = const Color(0xFFAA49C2).withValues(alpha: .1)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 35),
      );
      canvas.drawCircle(
        origin,
        82,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xFFD3A845).withValues(alpha: .25),
      );
    }
  }

  @override
  bool shouldRepaint(covariant GalaxyPainter oldDelegate) =>
      style != oldDelegate.style;
}
