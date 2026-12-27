import 'dart:math' as math;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/royal_ui.dart';
import '../../domain/models.dart';
import '../../domain/people.dart';
import '../../../../core/firebase/firebase_runtime.dart';
import '../../../calling/data/firebase_room_audio.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';

class RoomSession {
  const RoomSession(
    this.room, {
    this.seat,
    this.muted = true,
    this.locked = const {},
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
  Timer? _micTimer;
  @override
  RoomSession? build() {
    ref.onDispose(() => _micTimer?.cancel());
    return null;
  }

  void _syncTimer() {
    _micTimer?.cancel();
    if (state?.seat != null && state?.muted == false) {
      _micTimer = Timer.periodic(const Duration(minutes: 1), (_) {
        ref
            .read(loungeProvider.notifier)
            .saveActivity('Mic Minute', '1')
            .catchError((Object error, StackTrace stack) {});
      });
    }
  }

  void enter(ChatRoom room) {
    if (state?.room.id != room.id) {
      _micTimer?.cancel();
      state = RoomSession(room);
    }
  }

  void seat(int index) {
    final s = state!;
    state = RoomSession(
      s.room,
      seat: s.seat == index ? null : index,
      muted: s.muted,
      locked: s.locked,
    );
    _syncTimer();
  }

  void mute() {
    final s = state!;
    state = RoomSession(
      s.room,
      seat: s.seat,
      muted: !s.muted,
      locked: s.locked,
    );
    _syncTimer();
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
    _syncTimer();
  }

  void leave() {
    _micTimer?.cancel();
    state = null;
  }
}

final activeRoomProvider = NotifierProvider<ActiveRoom, ChatRoom?>(
  ActiveRoom.new,
);

class ActiveRoom extends Notifier<ChatRoom?> {
  @override
  ChatRoom? build() => null;
  void minimize(ChatRoom room) => state = room;
  void leave() {
    if (cloudBackendActive) {
      unawaited(ref.read(roomAudioProvider.notifier).leave());
    }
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
  String? giftEffect;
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
        if (cloudBackendActive) {
          perform(context, () async {
            await ref.read(roomAudioProvider.notifier).join(room.id);
            await ref.read(loungeProvider.notifier).focusRoom(room.id);
          });
        }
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
    final localSession = ref.watch(roomSessionProvider);
    final voice = cloudBackendActive
        ? ref.watch(roomAudioProvider)
        : const VoiceRoomState();
    final session = cloudBackendActive && room != null
        ? RoomSession(
            room,
            seat: voice.seat,
            muted: voice.muted,
            locked: voice.locked,
          )
        : localSession;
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
                child: room.style == 1
                    ? Image.asset(
                        'assets/generated/headphone_room_reference.png',
                        fit: BoxFit.cover,
                      )
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(.3, -.4),
                            radius: 1.3,
                            colors: room.style == 1
                                ? const [Color(0xFF123E30), Colors.black]
                                : const [Color(0xFF465665), Color(0xFF101822)],
                          ),
                        ),
                      ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 8, 0),
                      child: Row(
                        children: [
                          Avatar(room.avatar, size: 34, round: true),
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
                            tooltip: room.style == 1
                                ? 'Share room'
                                : 'Room settings',
                            constraints: const BoxConstraints.tightFor(
                              width: 36,
                              height: 36,
                            ),
                            padding: EdgeInsets.zero,
                            onPressed: () => room.style == 1
                                ? copyText(
                                    context,
                                    'yoso-local://room/${room.id}',
                                  )
                                : _tools(room),
                            icon: Icon(
                              room.style == 1
                                  ? Icons.share
                                  : Icons.settings_outlined,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          IconButton(
                            tooltip: room.style == 1
                                ? 'Room tools'
                                : 'Share room',
                            constraints: const BoxConstraints.tightFor(
                              width: 36,
                              height: 36,
                            ),
                            padding: EdgeInsets.zero,
                            onPressed: () => room.style == 1
                                ? _tools(room)
                                : copyText(
                                    context,
                                    'yoso-local://room/${room.id}',
                                  ),
                            icon: Icon(
                              room.style == 1 ? Icons.more_horiz : Icons.share,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Exit room',
                            constraints: const BoxConstraints.tightFor(
                              width: 36,
                              height: 36,
                            ),
                            padding: EdgeInsets.zero,
                            onPressed: () => _exit(room),
                            icon: Icon(
                              room.style == 1
                                  ? Icons.close
                                  : Icons.power_settings_new,
                              color: Colors.white,
                              size: 22,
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
                            '🏆 0.0 ›',
                            style: TextStyle(color: gold, fontSize: 12),
                          ),
                          const Spacer(),
                          Text(
                            cloudBackendActive
                                ? '♫ ${voice.members.length} · ${voice.joining ? 'Connecting…' : '${voice.connected} audio links'}'
                                : '♫ ${room.people}',
                            style: const TextStyle(
                              color: Color(0xFFE4D9B3),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (cloudBackendActive && voice.error != null)
                      TextButton(
                        onPressed: () => perform(
                          context,
                          () => ref
                              .read(roomAudioProvider.notifier)
                              .join(room.id),
                        ),
                        child: Text(
                          '${voice.error} Tap to retry.',
                          style: const TextStyle(
                            color: Colors.orangeAccent,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    if (cloudBackendActive &&
                        !voice.joining &&
                        !voice.relayConfigured)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Direct audio · Network relay is not configured',
                          style: TextStyle(color: Colors.white54, fontSize: 10),
                        ),
                      ),
                    SizedBox(height: room.style == 1 ? 21 : 12),
                    LayoutBuilder(
                      builder: (context, c) => Wrap(
                        children: [
                          for (var i = 0; i < (room.style == 1 ? 9 : 15); i++)
                            SizedBox(
                              width: room.style == 1 && i == 0
                                  ? c.maxWidth
                                  : c.maxWidth / 4,
                              height: MediaQuery.sizeOf(context).height < 800
                                  ? 78
                                  : 90,
                              child: GestureDetector(
                                onTap: () => _seat(i, room, session),
                                onLongPress: room.owner
                                    ? () {
                                        if (cloudBackendActive) {
                                          perform(
                                            context,
                                            () => ref
                                                .read(
                                                  roomAudioProvider.notifier,
                                                )
                                                .lock(i),
                                          );
                                        } else {
                                          ref
                                              .read(
                                                roomSessionProvider.notifier,
                                              )
                                              .lock(i);
                                        }
                                      }
                                    : null,
                                child: Column(
                                  children: [
                                    _SeatBubble(
                                      heart: room.style == 1,
                                      locked:
                                          session?.locked.contains(i) == true,
                                      selected:
                                          session?.seat == i ||
                                          (cloudBackendActive &&
                                              voice.members.any(
                                                (m) => m.seat == i,
                                              )),
                                      avatar: cloudBackendActive
                                          ? voice.members
                                                    .where((m) => m.seat == i)
                                                    .firstOrNull
                                                    ?.avatar ??
                                                s.user.avatar
                                          : s.user.avatar,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      cloudBackendActive
                                          ? voice.members
                                                    .where((m) => m.seat == i)
                                                    .firstOrNull
                                                    ?.name ??
                                                '${i + 1}'
                                          : session?.seat == i
                                          ? s.user.name
                                          : room.style == 1 && i == 0
                                          ? 'HOST'
                                          : room.style == 1
                                          ? '$i'
                                          : '${i + 1}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        height: 1.0,
                                      ),
                                    ),
                                    if (room.style != 1)
                                      const Text(
                                        '💗 0',
                                        style: TextStyle(
                                          fontSize: 9,
                                          height: 1.0,
                                          color: Colors.white70,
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
                        for (var i = 0; i < (room.style == 1 ? 4 : 3); i++)
                          TextButton(
                            onPressed: () => room.style == 1 && i == 2
                                ? context.push('/games')
                                : setState(
                                    () => chatTab = room.style == 1 && i == 3
                                        ? 2
                                        : i,
                                  ),
                            child: Text(
                              (room.style == 1
                                  ? ['All', 'Chat', 'Games', 'Gift']
                                  : ['All', 'Chat', 'Gift'])[i],
                              style: TextStyle(
                                color:
                                    (room.style == 1
                                        ? (i == 3 ? chatTab == 2 : chatTab == i)
                                        : chatTab == i)
                                    ? (room.style == 1 ? Colors.white : gold)
                                    : Colors.white70,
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
                                (chatTab == 1 && !m.text.startsWith('sent ')) ||
                                (chatTab == 2 && m.text.startsWith('sent ')),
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
                          if (chatTab == 0)
                            Text(
                              '${s.user.name} enters the room',
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 50,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: () => _chat(room),
                              child: const Text(
                                'Say Hi',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            GestureDetector(
                              key: const ValueKey('room-gift-button'),
                              onTap: () => _gifts(room),
                              child: Container(
                                width: 43,
                                height: 43,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: royalGold),
                                  gradient: const RadialGradient(
                                    colors: [
                                      Color(0xFFFFD86F),
                                      Color(0xFF97602A),
                                    ],
                                  ),
                                ),
                                child: const Text(
                                  '🎁',
                                  style: TextStyle(fontSize: 30),
                                ),
                              ),
                            ),
                            IconButton(
                              constraints: const BoxConstraints.tightFor(
                                width: 32,
                                height: 40,
                              ),
                              padding: EdgeInsets.zero,
                              tooltip: 'Room members',
                              onPressed: () => _members(room),
                              icon: const Icon(
                                Icons.volume_up,
                                color: Colors.white,
                                size: 21,
                              ),
                            ),
                            IconButton(
                              constraints: const BoxConstraints.tightFor(
                                width: 32,
                                height: 40,
                              ),
                              padding: EdgeInsets.zero,
                              tooltip: 'Room tools',
                              onPressed: () => _tools(room),
                              icon: const Icon(
                                Icons.grid_view_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            IconButton(
                              constraints: const BoxConstraints.tightFor(
                                width: 32,
                                height: 40,
                              ),
                              padding: EdgeInsets.zero,
                              tooltip: 'Messages',
                              onPressed: () => context.push(
                                '/chat/${Uri.encodeComponent(room.name)}',
                              ),
                              icon: const Icon(
                                Icons.mail,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            IconButton(
                              constraints: const BoxConstraints.tightFor(
                                width: 32,
                                height: 40,
                              ),
                              padding: EdgeInsets.zero,
                              tooltip: 'Emoji',
                              onPressed: () => _emojis(room),
                              icon: const Icon(
                                Icons.sentiment_satisfied_alt,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            IconButton(
                              constraints: const BoxConstraints.tightFor(
                                width: 32,
                                height: 40,
                              ),
                              padding: EdgeInsets.zero,
                              tooltip: session?.muted == false
                                  ? 'Mute microphone'
                                  : 'Unmute microphone',
                              onPressed: () => cloudBackendActive
                                  ? perform(
                                      context,
                                      () => ref
                                          .read(roomAudioProvider.notifier)
                                          .mute(),
                                    )
                                  : ref
                                        .read(roomSessionProvider.notifier)
                                        .mute(),
                              icon: Icon(
                                session?.muted == false
                                    ? Icons.mic
                                    : Icons.mic_off,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (giftEffect != null)
                Positioned(
                  top: 95,
                  left: 8,
                  right: 8,
                  bottom: 72,
                  child: giftEffect!.startsWith('emoji:')
                      ? GiftBurst(
                          emoji: giftEffect!.substring(6),
                          onFinished: () {
                            if (mounted) setState(() => giftEffect = null);
                          },
                        )
                      : GiftEffectPlayer(
                          key: ValueKey(giftEffect),
                          asset: giftEffect!,
                          onFinished: () {
                            if (mounted) setState(() => giftEffect = null);
                          },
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
    if (cloudBackendActive) {
      perform(
        context,
        () => ref
            .read(roomAudioProvider.notifier)
            .seat(session?.seat == i ? null : i),
      );
    } else {
      ref.read(roomSessionProvider.notifier).seat(i);
    }
  }

  Future<void> _roomInfo(ChatRoom room) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SingleChildScrollView(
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
          TextButton.icon(
            key: const ValueKey('follow-room'),
            onPressed: () => perform(
              context,
              () => ref.read(loungeProvider.notifier).toggleFollow(room.id),
            ),
            icon: const Icon(Icons.favorite_border),
            label: const Text('Follow room'),
          ),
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
          for (final person in demoPeople.take(3))
            ListTile(
              leading: Avatar(person.avatar, size: 44, round: true),
              title: Text(person.name),
              subtitle: const Text('Demo participant'),
              onTap: () {
                Navigator.pop(context);
                this.context.push('/person/${person.id}');
              },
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
      if (cloudBackendActive) {
        await perform(
          context,
          () => ref.read(roomAudioProvider.notifier).leave(),
        );
        await ref.read(loungeProvider.notifier).focusRoom(null);
      }
      ref.read(activeRoomProvider.notifier).leave();
    }
    // PopScope deliberately prevents system exits; explicit router pop leaves once.
    if (mounted) context.pop();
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
  Future<void> _gifts(ChatRoom room) async {
    final effect = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (context) => GiftPanel(roomId: room.id),
    );
    if (mounted && effect != null) setState(() => giftEffect = effect);
  }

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
            if (room.owner) ('⚙️', 'Settings'),
            ('🔗', 'Copy link'),
            ('🎨', 'Themes'),
            ('⚔️', 'Room PK'),
            ('🎮', 'Games'),
          ])
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                switch (tool.$2) {
                  case 'Settings':
                    this.context.push('/room-settings/${room.id}');
                  case 'Room info':
                    _roomInfo(room);
                  case 'Copy link':
                    if (ref
                            .read(loungeProvider)
                            .requireValue
                            .activityData['room:${room.id}:invite'] ==
                        'no') {
                      toast(
                        this.context,
                        'Invitations are disabled for this room.',
                      );
                    } else {
                      copyText(this.context, 'yoso-local://room/${room.id}');
                    }
                  case 'Room PK':
                    this.context.push('/activity/Room%20PK');
                  case 'Themes':
                    this.context.push('/store');
                  case 'Games':
                    if (ref
                            .read(loungeProvider)
                            .requireValue
                            .activityData['room:${room.id}:games'] ==
                        'no') {
                      toast(this.context, 'Games are disabled for this room.');
                    } else {
                      this.context.push('/activity/Local%20Games');
                    }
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
  static const tabs = [
    'Hot',
    'Normal',
    'Famous gifts',
    'Lucky gifts',
    'Country',
    'Customise Gift',
    'CP',
    'SVIP',
    'Events',
  ];
  List<ShopItem> get items => switch (tab) {
    0 => giftItems,
    1 =>
      giftItems
          .where((g) => g.category == 'Normal' || g.category == 'Gift')
          .toList(),
    2 => giftItems.where((g) => g.category == 'Gift' && g.price <= 50).toList(),
    3 => giftItems.where((g) => g.category == 'Lucky').toList(),
    4 =>
      giftItems
          .where((g) => ['moon', 'mosque', 'ref-normal-16'].contains(g.id))
          .toList(),
    5 || 7 => giftItems.where((g) => g.price >= 9999).toList(),
    6 =>
      giftItems
          .where(
            (g) =>
                g.name.contains('Couple') ||
                g.name.contains('Love') ||
                g.id == 'royal-couple',
          )
          .toList(),
    _ =>
      giftItems
          .where(
            (g) => [
              'royal-couple',
              'stardust-angel',
              'ref-normal-21',
            ].contains(g.id),
          )
          .toList(),
  };
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue;
    final gifts = items;
    final gift = gifts[selected.clamp(0, gifts.length - 1)];
    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .51,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  const Text(
                    'Send',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  const SizedBox(width: 8),
                  Avatar(s.user.avatar, size: 28, round: true),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: gold,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text('All', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 42,
              child: ListView(
                key: const ValueKey('gift-category-tabs'),
                scrollDirection: Axis.horizontal,
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    InkWell(
                      onTap: () => setState(() {
                        tab = i;
                        selected = 0;
                      }),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Text(
                          tabs[i],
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
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: gifts.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisExtent: 111,
                ),
                itemBuilder: (context, i) => InkWell(
                  onTap: () => setState(() => selected = i),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: gift.id == gifts[i].id
                            ? royalGold
                            : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (gifts[i].category == 'Lucky')
                          RoyalGiftIcon(
                            index: int.parse(gifts[i].id.split('-').last),
                            size: 58,
                          )
                        else if ([
                          'royal-couple',
                          'stardust-angel',
                        ].contains(gifts[i].id))
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: SuppliedArt(
                              gifts[i].id == 'royal-couple'
                                  ? 'gift_couple'
                                  : 'gift_angel',
                              height: 58,
                              width: 42,
                              fit: BoxFit.cover,
                            ),
                          )
                        else
                          Text(
                            gifts[i].emoji,
                            style: const TextStyle(fontSize: 38),
                          ),
                        const SizedBox(height: 5),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Text(
                            gifts[i].name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                            ),
                          ),
                        ),
                        Text(
                          '🪙 ${gifts[i].price}',
                          style: const TextStyle(
                            color: Color(0xFFFFDB79),
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        this.context.push('/wallet');
                      },
                      child: Text(
                        '🪙 ${s.balance}  Recharge ›',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE6AA70),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  DropdownButton<int>(
                    value: quantity,
                    dropdownColor: Colors.black,
                    underline: const SizedBox.shrink(),
                    style: const TextStyle(color: Colors.white),
                    items: [
                      for (final n in [1, 9, 10, 99])
                        DropdownMenuItem(value: n, child: Text('$n')),
                    ],
                    onChanged: sending
                        ? null
                        : (v) => setState(() => quantity = v!),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 75,
                    child: GoldButton(
                      height: 33,
                      label: sending ? '…' : 'Send',
                      onTap: sending
                          ? null
                          : () async {
                              setState(() => sending = true);
                              final ok = await perform(
                                context,
                                () => ref
                                    .read(loungeProvider.notifier)
                                    .sendGift(widget.roomId, gift, quantity),
                              );
                              if (!mounted || !context.mounted) return;
                              setState(() => sending = false);
                              if (ok) {
                                Navigator.pop(
                                  context,
                                  gift.id == 'royal-couple' ||
                                          gift.id == 'stardust-angel'
                                      ? 'assets/supplied/effects/${gift.id == 'stardust-angel' ? 'stardust_angel' : 'royal_couple'}.mp4'
                                      : 'emoji:${gift.emoji}',
                                );
                              }
                            },
                    ),
                  ),
                ],
              ),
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

class _SeatBubble extends StatelessWidget {
  const _SeatBubble({
    required this.locked,
    required this.selected,
    required this.avatar,
    this.heart = false,
  });
  final bool locked, selected, heart;
  final String avatar;
  @override
  Widget build(BuildContext context) => selected
      ? AnimatedFrame(
          index: 23,
          size: 53,
          child: Avatar(avatar, size: 36, round: true),
        )
      : heart
      ? SizedBox(
          width: 52,
          height: 50,
          child: CustomPaint(painter: _HeartSeatPainter()),
        )
      : ReferenceMicBadge(locked: locked);
}

class _HeartSeatPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()
      ..moveTo(s.width * .5, s.height * .95)
      ..cubicTo(
        -s.width * .35,
        s.height * .43,
        s.width * .03,
        -s.height * .25,
        s.width * .5,
        s.height * .17,
      )
      ..cubicTo(
        s.width * .97,
        -s.height * .25,
        s.width * 1.35,
        s.height * .43,
        s.width * .5,
        s.height * .95,
      )
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x996E638D), Color(0xAA342D53)],
        ).createShader(Offset.zero & s),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xAAAC9EC6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    final p = Paint()
      ..color = const Color(0xFFDBD6EC)
      ..strokeWidth = 1.6;
    canvas.drawLine(
      Offset(s.width * .36, s.height * .44),
      Offset(s.width * .64, s.height * .44),
      p,
    );
    canvas.drawLine(
      Offset(s.width * .5, s.height * .30),
      Offset(s.width * .5, s.height * .58),
      p,
    );
  }

  @override
  bool shouldRepaint(_HeartSeatPainter oldDelegate) => false;
}
