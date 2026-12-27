import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../../../../core/widgets/reference_art.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';
import 'home_view.dart';
import 'farm_view.dart';
import 'community_views.dart';
import 'game_views.dart';

class QuestsView extends ConsumerWidget {
  const QuestsView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(loungeProvider).requireValue;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final mic = int.tryParse(s.activityData['mic:$today'] ?? '') ?? 0;
    final games = int.tryParse(s.activityData['games:$today'] ?? '') ?? 0;
    final giftTotal = s.transactions
        .where(
          (t) =>
              t.label.startsWith('Gift ·') &&
              t.time.toIso8601String().startsWith(today),
        )
        .fold<int>(0, (total, t) => total - t.amount);
    final likes = s.activityData['lastLikeDate'] == today
        ? s.moments.where((p) => p.liked).length
        : 0;
    final tasks = [
      (
        'mic',
        '🎙️',
        '15 minutes on the microphone',
        mic.clamp(0, 15),
        15,
        200,
        '/',
      ),
      (
        'gift',
        '🎁',
        'Give a 10,000 gold gift',
        giftTotal >= 10000 ? 1 : 0,
        1,
        500,
        '/',
      ),
      (
        'game',
        '🎮',
        'Play a game',
        games.clamp(0, 3),
        3,
        100,
        '/activity/Local%20Games',
      ),
      (
        'pk',
        '⚔️',
        'Participate in a room PK',
        s.activityData['pkDate'] == today ? 1 : 0,
        1,
        200,
        '/activity/Room%20PK',
      ),
      (
        'speaker',
        '📣',
        'Send a speaker',
        s.activityData['speakerDate'] == today ? 1 : 0,
        1,
        100,
        '/activity/World%20Speaker',
      ),
      ('like', '👍', 'Like a status update', likes.clamp(0, 5), 5, 100, '/'),
      (
        'post',
        '🐤',
        'Post a status update',
        s.moments.any((p) => p.createdAt.toIso8601String().startsWith(today))
            ? 1
            : 0,
        1,
        100,
        '/compose',
      ),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF2FCFF),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.zero,
            children: [
              SizedBox(
                height: 385,
                child: Stack(
                  fit: StackFit.expand,
                  children: const [
                    ReferenceArt('bg_task_top.png', fit: BoxFit.fill),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(10, 12, 10, 20),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFFAFF),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(color: Color(0x224D9FB5), blurRadius: 16),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      '✨ Daily Quests ✨',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    for (final t in tasks)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Row(
                          children: [
                            ReferenceArt(
                              switch (t.$1) {
                                'mic' => 'ic_task_on_mic.webp',
                                'gift' => 'ic_task_gift.webp',
                                'game' => 'ic_task_game.webp',
                                'pk' => 'ic_task_room_pk.webp',
                                'speaker' => 'ic_task_speak.webp',
                                'like' => 'ic_task_post_like.webp',
                                _ => 'ic_task_dynamic.webp',
                              },
                              width: 44,
                              height: 44,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${t.$3}(${t.$4}/${t.$5})',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  Text(
                                    '🪙 +${t.$6}.0',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF7195A1),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 66,
                              height: 31,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF62D9EE),
                                  foregroundColor: Colors.black,
                                  padding: EdgeInsets.zero,
                                ),
                                onPressed:
                                    s.claimedQuests.contains('$today:${t.$1}')
                                    ? null
                                    : () {
                                        if (t.$4 >= t.$5) {
                                          perform(
                                            context,
                                            () => ref
                                                .read(loungeProvider.notifier)
                                                .claimQuest(t.$1),
                                            success: 'Quest reward added!',
                                          );
                                        } else if (t.$7 == '/') {
                                          ref
                                              .read(homeTabProvider.notifier)
                                              .select(t.$1 == 'like' ? 1 : 0);
                                          context.go('/');
                                        } else {
                                          context.push(t.$7);
                                        }
                                      },
                                child: Text(
                                  s.claimedQuests.contains('$today:${t.$1}')
                                      ? 'Claimed'
                                      : t.$4 >= t.$5
                                      ? 'Claim'
                                      : 'Go',
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    GoldButton(
                      label: 'Daily sign-in reward',
                      onTap: () => showDailyReward(context),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Progress uses local simulated activity only.',
                      style: TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 6,
            left: 6,
            child: IconButton(
              tooltip: 'Back',
              onPressed: () => context.pop(),
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 21,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RankingView extends ConsumerStatefulWidget {
  const RankingView({super.key});
  @override
  ConsumerState<RankingView> createState() => _RankingViewState();
}

class _RankingViewState extends ConsumerState<RankingView> {
  int tab = 0, period = 0;
  @override
  Widget build(BuildContext context) {
    final rooms = [...ref.watch(loungeProvider).requireValue.rooms]
      ..sort((a, b) => b.people.compareTo(a.people));
    return LoungeScaffold(
      title: 'Ranking',
      golden: true,
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                TextButton(
                  onPressed: () => setState(() => tab = i),
                  child: Text(
                    ['Wealth', 'Charm', 'Room'][i],
                    style: TextStyle(
                      color: tab == i ? orange : Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          Wrap(
            spacing: 12,
            children: [
              for (var i = 0; i < 3; i++)
                ChoiceChip(
                  label: Text(['Daily', 'Weekly', 'Monthly'][i]),
                  showCheckmark: false,
                  selected: period == i,
                  selectedColor: gold,
                  onSelected: (_) => setState(() => period = i),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final i in [1, 0, 2])
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        ['🥇', '🥈', '🥉'][i],
                        style: const TextStyle(fontSize: 36),
                      ),
                      Avatar(
                        rooms[i].avatar,
                        size: i == 0 ? 76 : 60,
                        round: true,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        rooms[i].name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: i == 0 ? 82 : 54,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFFD969), cream],
                          ),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                        ),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontSize: 30,
                            color: Color(0xFFAF7F1E),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Demo rankings · Sample community data',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (var i = 3; i < rooms.length; i++)
                  ListTile(
                    leading: Text(
                      '${i + 1}',
                      style: const TextStyle(fontSize: 20, color: orange),
                    ),
                    title: Text(rooms[i].name),
                    subtitle: Text(
                      '${rooms[i].people} ${tab == 2 ? 'participants' : 'demo points'}',
                    ),
                    trailing: Avatar(rooms[i].avatar, size: 42, round: true),
                    onTap: () => context.push('/room/${rooms[i].id}'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LevelView extends ConsumerWidget {
  const LevelView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(loungeProvider).requireValue;
    final points = s.transactions
        .where((t) => t.amount < 0)
        .fold<int>(0, (sum, t) => sum - t.amount);
    final level = points ~/ 10000;
    return LoungeScaffold(
      title: 'Level',
      golden: true,
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const SizedBox(height: 25),
          Center(child: Avatar('🔶', size: 105, round: true)),
          const SizedBox(height: 20),
          Text(
            'LV $level',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: Color(0xFFA16D16),
            ),
          ),
          const SizedBox(height: 25),
          LinearProgressIndicator(
            value: (points % 10000) / 10000,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: orange,
            backgroundColor: cream,
          ),
          const SizedBox(height: 12),
          Text(
            '${points % 10000} / 10000 to next level',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 36),
          const Text(
            'Level privileges',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          for (final item in [
            (
              '🏅',
              'A growing identity',
              'Your level grows as you use demo coins.',
            ),
            (
              '✨',
              'Shine in the room',
              'Discover frames, gifts and personal themes.',
            ),
            (
              '💎',
              'Made for your community',
              'All progress is stored locally for this preview.',
            ),
          ])
            ListTile(
              leading: Text(item.$1, style: const TextStyle(fontSize: 28)),
              title: Text(item.$2),
              subtitle: Text(item.$3, style: const TextStyle(fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

class MembershipView extends ConsumerStatefulWidget {
  const MembershipView({required this.type, super.key});
  final String type;
  @override
  ConsumerState<MembershipView> createState() => _MembershipViewState();
}

class _MembershipViewState extends ConsumerState<MembershipView> {
  int tier = 1;
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue;
    return LoungeScaffold(
      title: widget.type,
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          OrnateBanner(
            title: '${widget.type}$tier',
            subtitle: 'A little more extraordinary',
            height: 200,
            artwork: true,
          ),
          const SizedBox(height: 18),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 1; i <= 6; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('${widget.type}$i'),
                      selected: tier == i,
                      selectedColor: gold,
                      onSelected: (_) => setState(() => tier = i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '${widget.type} privileges',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 16,
            runSpacing: 22,
            children: [
              for (final p in [
                ('👑', 'Exclusive badge'),
                ('🪽', 'Avatar frame'),
                ('🏎️', 'Entrance effect'),
                ('💬', 'Chat bubble'),
                ('🌟', 'Profile style'),
                ('🎁', 'Special gifts'),
              ])
                SizedBox(
                  width: 94,
                  child: Column(
                    children: [
                      Avatar(p.$1, size: 64, round: true),
                      const SizedBox(height: 8),
                      Text(p.$2, style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 25),
          Text(
            s.activityData[widget.type] == null
                ? 'No membership active'
                : 'Active: ${widget.type}${s.activityData[widget.type]}',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          GoldButton(
            label: 'Activate locally · ${tier * 10000} 🪙',
            onTap: () => perform(
              context,
              () => ref
                  .read(loungeProvider.notifier)
                  .subscribe(widget.type, tier),
              success: 'Local membership activated',
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Preview membership uses demo coins. No subscription or payment is created. Visual privileges are preview items.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class ActivityView extends ConsumerStatefulWidget {
  const ActivityView({required this.title, super.key});
  final String title;
  @override
  ConsumerState<ActivityView> createState() => _ActivityViewState();
}

class _ActivityViewState extends ConsumerState<ActivityView> {
  final input = TextEditingController();
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue;
    switch (widget.title) {
      case 'YoSo Garden':
      case 'Farm':
        return const FarmView();
      case 'Local Games':
        return const GameCenterView();
      case 'Family':
        return const FamilyView();
      case 'CP':
        return const CpCenterView();
      case 'Verify':
        return const ValidationCenterView();
      case 'Room PK':
        return const RoomPkView();
    }
    final saved = s.activityData[widget.title];
    final isFamily = widget.title == 'Family',
        isCP = widget.title == 'CP',
        isGarden = widget.title == 'YoSo Garden',
        isVerify = widget.title == 'Verify',
        isSpeaker = widget.title == 'World Speaker';
    final emoji = isFamily
        ? '🏰'
        : isCP
        ? '💞'
        : isGarden
        ? '🌻'
        : isVerify
        ? '🎙️'
        : '🏆';
    return LoungeScaffold(
      title: widget.title,
      golden: true,
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          OrnateBanner(
            title: widget.title,
            subtitle: 'A world of little connections',
            emoji: emoji,
            height: 165,
            artwork: !isGarden,
          ),
          const SizedBox(height: 26),
          if (isFamily || isCP || isVerify || isSpeaker) ...[
            Text(
              isFamily
                  ? 'Find your family'
                  : isCP
                  ? 'A special connection'
                  : isVerify
                  ? 'Voice verification'
                  : 'Let the world hear you',
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(
              isFamily
                  ? 'Create a local family name and give your community a home.'
                  : isCP
                  ? 'Save a partner nickname for your local relationship preview.'
                  : isVerify
                  ? 'Submit a local verification request. No recording or identity documents are collected.'
                  : 'Write a local speaker message. It will be saved on this device.',
              style: const TextStyle(
                color: Colors.grey,
                height: 1.6,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            if (saved != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cream,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$emoji  $saved',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(height: 20),
            TextField(
              controller: input,
              maxLength: isSpeaker ? 100 : 30,
              decoration: InputDecoration(
                labelText: isFamily
                    ? 'Family name'
                    : isCP
                    ? 'Partner nickname'
                    : isVerify
                    ? 'Your voice introduction'
                    : 'Speaker message',
              ),
            ),
            const SizedBox(height: 20),
            GoldButton(
              label: isVerify ? 'Save local request' : 'Save locally',
              onTap: () {
                if (input.text.trim().isEmpty) {
                  toast(context, 'Enter some text first.');
                  return;
                }
                perform(
                  context,
                  () => ref
                      .read(loungeProvider.notifier)
                      .saveActivity(
                        widget.title,
                        isVerify
                            ? 'Pending · ${input.text.trim()}'
                            : input.text.trim(),
                      ),
                  success: 'Saved on this device',
                );
              },
            ),
          ] else if (widget.title == 'Room PK') ...[
            const Text(
              'Room PK',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            const Text(
              '🔵  ⚔️  🔴',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 56),
            ),
            const SizedBox(height: 20),
            const Text(
              'Try a local team challenge preview. No live opponents or stakes are involved.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, height: 1.5),
            ),
            const SizedBox(height: 25),
            GoldButton(
              label: 'Participate locally',
              onTap: () => perform(
                context,
                () => ref
                    .read(loungeProvider.notifier)
                    .saveActivity('Room PK', 'Participated'),
                success: 'Local PK participation recorded',
              ),
            ),
          ] else if (isGarden) ...[
            const Text(
              'Your little garden',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            Container(
              height: 190,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFE9F7DA),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                (int.tryParse(saved ?? '0') ?? 0) >= 5
                    ? '🌻 🌷 🌻'
                    : '🌱 🌱 🌱',
                style: const TextStyle(fontSize: 48),
              ),
            ),
            const SizedBox(height: 15),
            Text('Watered ${saved ?? '0'} times', textAlign: TextAlign.center),
            const SizedBox(height: 24),
            GoldButton(
              label: '💧 Water your garden',
              onTap: () => perform(
                context,
                () => ref
                    .read(loungeProvider.notifier)
                    .saveActivity(
                      widget.title,
                      '${(int.tryParse(saved ?? '0') ?? 0) + 1}',
                    ),
              ),
            ),
          ] else if (widget.title == 'Local Games') ...[
            const Text(
              'Find the sunshine',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tap the sun to brighten your day. No coins or prizes involved.',
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (var i = 0; i < 9; i++)
                  GestureDetector(
                    onTap: () {
                      if (i == 4) {
                        perform(
                          context,
                          () => ref
                              .read(loungeProvider.notifier)
                              .saveActivity(
                                widget.title,
                                '${(int.tryParse(saved ?? '0') ?? 0) + 1}',
                              ),
                          success: 'You found the sunshine!',
                        );
                      } else {
                        toast(context, 'Keep looking for the sun ☀️');
                      }
                    },
                    child: Avatar(i == 4 ? '☀️' : '☁️', size: 90),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Sunshine found: ${saved ?? '0'}'),
          ] else if (widget.title == 'Medal') ...[
            const Text(
              'Your medal collection',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 25),
            for (final medal in [
              ('🌟', 'First steps', s.visitedRooms.isNotEmpty),
              ('✍️', 'Storyteller', s.moments.isNotEmpty),
              (
                '💝',
                'Gift of friendship',
                s.transactions.any((t) => t.amount < 0),
              ),
            ])
              ListTile(
                leading: Opacity(
                  opacity: medal.$3 ? 1 : .25,
                  child: Text(medal.$1, style: const TextStyle(fontSize: 35)),
                ),
                title: Text(medal.$2),
                trailing: Text(
                  medal.$3 ? 'Unlocked' : 'Locked',
                  style: TextStyle(color: medal.$3 ? orange : Colors.grey),
                ),
              ),
          ] else ...[
            const Text(
              'Community highlights',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Explore the local demo community. Event standings and live results will be provided by the future backend.',
              style: TextStyle(color: Colors.grey, height: 1.6),
            ),
            const SizedBox(height: 20),
            for (final room in s.rooms.take(4))
              ListTile(
                leading: Avatar(room.avatar, size: 48, round: true),
                title: Text(room.name),
                subtitle: Text('${room.people} people'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/room/${room.id}'),
              ),
          ],
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

class LanguageView extends ConsumerWidget {
  const LanguageView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(loungeProvider).requireValue.language;
    return LoungeScaffold(
      title: 'Language',
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Language preference is saved locally. Full translated copy will be added with localization resources.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
          for (final language in [
            'English',
            'বাংলা',
            'العربية',
            'हिन्दी',
            'اردو',
            'Türkçe',
          ])
            MenuRow(
              language,
              trailing: Icon(
                current == language
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: current == language ? orange : Colors.grey,
              ),
              onTap: () => perform(
                context,
                () => ref
                    .read(loungeProvider.notifier)
                    .settings(language: language),
              ),
            ),
        ],
      ),
    );
  }
}

class FeedbackView extends ConsumerStatefulWidget {
  const FeedbackView({super.key});
  @override
  ConsumerState<FeedbackView> createState() => _FeedbackViewState();
}

class _FeedbackViewState extends ConsumerState<FeedbackView> {
  final content = TextEditingController(), contact = TextEditingController();
  bool saving = false;
  @override
  void dispose() {
    content.dispose();
    contact.dispose();
    super.dispose();
  }

  Widget _field(
    TextEditingController controller,
    String hint,
    int lines, {
    int? maxLength,
  }) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFEDC4), Colors.white],
      ),
    ),
    child: TextField(
      controller: controller,
      maxLines: lines,
      maxLength: maxLength,
      onChanged: (_) => setState(() {}),
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFFAAA18D), fontSize: 14),
        counterText: maxLength == null ? null : '${content.text.length}/200',
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFAA9865)),
        ),
        contentPadding: const EdgeInsets.all(18),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          const Text(
            'Event Description',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _field(
            content,
            'Please describe the problem you are experiencing (at least 6 characters)',
            5,
            maxLength: 200,
          ),
          const SizedBox(height: 22),
          const Text(
            'How to contact you',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _field(contact, 'Please leave your contact details', 2),
          const SizedBox(height: 24),
          SizedBox(
            height: 48,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: ink,
                disabledBackgroundColor: const Color(0xFFDEDEDE),
                disabledForegroundColor: Colors.white,
              ),
              onPressed:
                  saving ||
                      content.text.trim().length < 6 ||
                      contact.text.trim().isEmpty
                  ? null
                  : () async {
                      setState(() => saving = true);
                      final ok = await perform(
                        context,
                        () => ref
                            .read(loungeProvider.notifier)
                            .sendMessage(
                              'Feedback',
                              '${content.text.trim()}\nContact: ${contact.text.trim()}',
                            ),
                        success:
                            'Feedback saved locally. Nothing was sent to a server.',
                      );
                      if (mounted) {
                        setState(() => saving = false);
                        if (ok) {
                          content.clear();
                          contact.clear();
                        }
                      }
                    },
              child: Text(saving ? 'Saving…' : 'Submit'),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Local draft only · Your details stay on this device',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    ),
  );
}

class InfoView extends StatelessWidget {
  const InfoView({required this.title, super.key});
  final String title;
  @override
  Widget build(BuildContext context) => LoungeScaffold(
    title: title,
    body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: BrandLogo(size: 92)),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 22),
            const Text(
              'This is an independent local UI prototype of a group voice chat app. It is not affiliated with YoSo.',
              style: TextStyle(height: 1.7),
            ),
            const SizedBox(height: 18),
            const Text(
              'Profiles, rooms, posts, messages, preferences and demo coins are stored on this device. Google sign-in, microphone streaming, purchases and external messaging are not connected. Only a salted local password verifier is stored for demo account login. Recovery codes are displayed locally.',
              style: TextStyle(height: 1.7),
            ),
            const SizedBox(height: 18),
            const Text(
              'These are preview notes, not the original service’s legal policies. Production authentication, privacy disclosures and terms must be supplied before release.',
              style: TextStyle(height: 1.7, color: Colors.grey),
            ),
          ],
        ),
      ),
    ),
  );
}

class InboxView extends StatelessWidget {
  const InboxView({required this.title, super.key});
  final String title;
  @override
  Widget build(BuildContext context) => LoungeScaffold(
    title: title,
    golden: true,
    body: title == 'Notice'
        ? ListView(
            children: const [
              ListTile(
                leading: Avatar('📣', size: 44),
                title: Text('Welcome to your local community'),
                subtitle: Text(
                  'Create a room, share a moment and try the demo wallet.',
                ),
              ),
            ],
          )
        : const EmptyState(),
  );
}
