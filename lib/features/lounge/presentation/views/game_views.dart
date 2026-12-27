import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/reference_art.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';

const localGames = [
  ('🎲', 'Dice'),
  ('✊', 'Rock Paper Scissors'),
  ('🎲', 'Triple Dice'),
  ('🎡', 'Turntable'),
  ('🍓', 'Fruit'),
  ('🌾', 'Farm'),
];

class GameCenterView extends ConsumerWidget {
  const GameCenterView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => LoungeScaffold(
    title: 'Game Center',
    golden: true,
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const OrnateBanner(
          title: 'Game',
          subtitle: 'Play together · local rounds',
          emoji: '🎮',
          height: 150,
        ),
        const SizedBox(height: 22),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: localGames.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            mainAxisSpacing: 16,
            crossAxisSpacing: 7,
            mainAxisExtent: 120,
          ),
          itemBuilder: (context, i) {
            final g = localGames[i];
            return InkWell(
              onTap: () => context.push(
                g.$2 == 'Farm' ? '/farm' : '/game/${Uri.encodeComponent(g.$2)}',
              ),
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.amber.shade100,
                            Colors.orange.shade200,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(g.$1, style: const TextStyle(fontSize: 29)),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    g.$2,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 10),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 22),
        const Text(
          'Local games use simulated opponents and no stakes. Game Center layout follows the installed reference; remote game content is recreated locally.',
          style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.5),
        ),
        const SizedBox(height: 22),
        const Text(
          'Recent rounds',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        for (final r in _history(
          ref.watch(loungeProvider).requireValue.activityData['Local Games'],
        ).reversed.take(10))
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.sports_esports, color: orange),
            title: Text(r['game'] ?? ''),
            subtitle: Text(r['result'] ?? ''),
          ),
      ],
    ),
  );
}

List<Map<String, String>> _history(String? raw) {
  if (raw == null || !raw.startsWith('[')) return [];
  return (jsonDecode(raw) as List)
      .map((e) => Map<String, String>.from(e as Map))
      .toList();
}

class LocalGameView extends ConsumerStatefulWidget {
  const LocalGameView({required this.title, super.key});
  final String title;
  @override
  ConsumerState<LocalGameView> createState() => _LocalGameViewState();
}

class _LocalGameViewState extends ConsumerState<LocalGameView>
    with SingleTickerProviderStateMixin {
  final random = Random();
  late final animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  final players = TextEditingController(text: 'You, Maya, Rafi, Arif');
  String result = 'Ready to play', visual = '🎲';
  List<int> dice = [];
  bool busy = false;
  int choice = 0;
  @override
  void dispose() {
    animation.dispose();
    players.dispose();
    super.dispose();
  }

  Future<void> play() async {
    if (busy) return;
    final names = players.text
        .split(',')
        .map((n) => n.trim())
        .where((n) => n.isNotEmpty)
        .toSet()
        .toList();
    if (widget.title == 'Turntable' && (names.length < 2 || names.length > 8)) {
      toast(context, 'Enter 2–8 distinct players separated by commas.');
      return;
    }
    setState(() {
      busy = true;
      result = 'Playing…';
      dice = [];
    });
    await animation.forward(from: 0);
    if (!mounted) return;
    String output, emoji;
    switch (widget.title) {
      case 'Dice':
      case 'Triple Dice':
        dice = List.generate(
          widget.title == 'Dice' ? 1 : 3,
          (_) => random.nextInt(6) + 1,
        );
        output =
            'Rolled ${dice.join(' + ')}${dice.length > 1 ? ' = ${dice.reduce((a, b) => a + b)}' : ''}';
        emoji = '🎲';
      case 'Rock Paper Scissors':
        final other = random.nextInt(3), outcome = (choice - other + 3) % 3;
        final names = ['Rock', 'Paper', 'Scissors'];
        output =
            'You: ${names[choice]} · Demo: ${names[other]}\n${outcome == 0
                ? 'Draw'
                : outcome == 1
                ? 'You win!'
                : 'Demo opponent wins'}';
        emoji = ['✊', '✋', '✌️'][other];
      case 'Turntable':
        output = '${names[random.nextInt(names.length)]} is selected!';
        emoji = '🎡';
      case 'Fruit':
        final drawn = random.nextInt(6);
        emoji = ['🍓', '🍋', '🍇', '🍉', '🍊', '🍒'][drawn];
        output = drawn == choice ? '$emoji Match!' : '$emoji Try another round';
      default:
        output = 'Round complete';
        emoji = '🎮';
    }
    final history = _history(
      ref.read(loungeProvider).requireValue.activityData['Local Games'],
    );
    history.add({
      'game': widget.title,
      'result': output,
      'time': DateTime.now().toIso8601String(),
    });
    final ok = await perform(
      context,
      () => ref
          .read(loungeProvider.notifier)
          .saveActivity(
            'Local Games',
            jsonEncode(
              history.length > 30
                  ? history.sublist(history.length - 30)
                  : history,
            ),
          ),
    );
    if (mounted) {
      setState(() {
        busy = false;
        result = ok ? output : 'Could not save round. Try again.';
        visual = emoji;
      });
    }
  }

  @override
  Widget build(BuildContext context) => LoungeScaffold(
    title: widget.title,
    golden: true,
    body: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF271A54), Color(0xFF101330)],
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Column(
            children: [
              const Text(
                'LOCAL ROUND',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 22),
              if (dice.isNotEmpty)
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    for (final n in dice)
                      ReferenceArt(
                        'ic_game_dice_n$n.webp',
                        width: 65,
                        height: 65,
                      ),
                  ],
                )
              else
                AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) => Transform.rotate(
                    angle: busy ? animation.value * pi * 4 : 0,
                    child: child,
                  ),
                  child: Text(
                    busy ? '🎲' : visual,
                    style: const TextStyle(fontSize: 90),
                  ),
                ),
              const SizedBox(height: 25),
              Text(
                result,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
        const SizedBox(height: 28),
        if (widget.title == 'Rock Paper Scissors')
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            children: [
              for (var i = 0; i < 3; i++)
                ChoiceChip(
                  label: Text(['✊ Rock', '✋ Paper', '✌️ Scissors'][i]),
                  selected: choice == i,
                  onSelected: busy ? null : (_) => setState(() => choice = i),
                ),
            ],
          ),
        if (widget.title == 'Fruit')
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            children: [
              for (var i = 0; i < 6; i++)
                ChoiceChip(
                  label: Text(
                    ['🍓', '🍋', '🍇', '🍉', '🍊', '🍒'][i],
                    style: const TextStyle(fontSize: 28),
                  ),
                  selected: choice == i,
                  onSelected: busy ? null : (_) => setState(() => choice = i),
                ),
            ],
          ),
        if (widget.title == 'Turntable')
          TextField(
            controller: players,
            maxLength: 120,
            enabled: !busy,
            decoration: const InputDecoration(
              labelText: 'Players',
              helperText: '2–8 names, separated by commas',
            ),
          ),
        const SizedBox(height: 24),
        GoldButton(
          label: busy
              ? 'Playing…'
              : widget.title.contains('Dice')
              ? 'Roll dice'
              : widget.title == 'Turntable'
              ? 'Spin'
              : 'Play',
          onTap: busy ? null : play,
        ),
        const SizedBox(height: 18),
        const Text(
          'Demo opponents · No wallet charges or prizes',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    ),
  );
}

class RoomPkView extends ConsumerStatefulWidget {
  const RoomPkView({super.key});
  @override
  ConsumerState<RoomPkView> createState() => _RoomPkViewState();
}

class _RoomPkViewState extends ConsumerState<RoomPkView> {
  Timer? timer;
  String? opponent;
  int duration = 60;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Map<String, dynamic>? get session {
    final raw = ref
        .read(loungeProvider)
        .requireValue
        .activityData['pk.session'];
    return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> save(Map<String, dynamic> value) async {
    if (busy) return;
    setState(() => busy = true);
    await perform(
      context,
      () => ref
          .read(loungeProvider.notifier)
          .saveActivity('pk.session', jsonEncode(value)),
    );
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue, p = session;
    final active = p != null && p['finished'] != true;
    final elapsed = p == null
        ? 0
        : DateTime.now()
              .difference(DateTime.parse(p['start'] as String))
              .inSeconds;
    final remaining = p == null
        ? duration
        : ((p['duration'] as int) - elapsed).clamp(0, p['duration'] as int);
    final theirs = p == null ? 0 : min(elapsed, p['duration'] as int) * 3;
    final ours = p?['score'] as int? ?? 0;
    return LoungeScaffold(
      title: 'Room PK',
      golden: true,
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const OrnateBanner(
            title: 'ROOM PK',
            subtitle: 'Local team challenge',
            emoji: '⚔️',
            height: 160,
          ),
          const SizedBox(height: 24),
          if (active) ...[
            Text(
              '${remaining ~/ 60}:${(remaining % 60).toString().padLeft(2, '0')}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 35, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    const Text('🔵', style: TextStyle(fontSize: 45)),
                    const Text('Your team'),
                    Text('$ours', style: const TextStyle(fontSize: 24)),
                  ],
                ),
                const Text(
                  'VS',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: orange,
                  ),
                ),
                Column(
                  children: [
                    const Text('🔴', style: TextStyle(fontSize: 45)),
                    Text(p['opponent'] as String),
                    Text('$theirs', style: const TextStyle(fontSize: 24)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            LinearProgressIndicator(
              value: (ours + 1) / (ours + theirs + 2),
              minHeight: 12,
              color: Colors.blue,
              backgroundColor: Colors.red,
              borderRadius: BorderRadius.circular(10),
            ),
            const SizedBox(height: 25),
            GoldButton(
              label: remaining == 0 ? 'Round finished' : 'Cheer +10',
              onTap: busy || remaining == 0
                  ? null
                  : () => save({...p, 'score': ours + 10}),
            ),
            const SizedBox(height: 15),
            OutlinedButton(
              onPressed: busy || remaining > 0
                  ? null
                  : () async {
                      setState(() => busy = true);
                      final ok = await perform(
                        context,
                        () => ref
                            .read(loungeProvider.notifier)
                            .saveActivity(
                              'Room PK',
                              jsonEncode({
                                'result': ours == theirs
                                    ? 'Draw'
                                    : ours > theirs
                                    ? 'Your team wins'
                                    : 'Demo team wins',
                                'score': ours,
                                'opponentScore': theirs,
                              }),
                            ),
                      );
                      if (ok && context.mounted) {
                        await perform(
                          context,
                          () => ref
                              .read(loungeProvider.notifier)
                              .saveActivity(
                                'pk.session',
                                jsonEncode({...p, 'finished': true}),
                              ),
                        );
                      }
                      if (mounted) setState(() => busy = false);
                    },
              child: const Text('View result'),
            ),
            TextButton(
              onPressed: busy ? null : () => save({...p, 'finished': true}),
              child: const Text('Cancel local challenge'),
            ),
          ] else ...[
            const Text(
              'Choose a demo opponent',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: opponent,
              decoration: const InputDecoration(labelText: 'Room'),
              items: [
                for (final r in s.rooms.take(5))
                  DropdownMenuItem(
                    value: r.name,
                    child: Text(r.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) => setState(() => opponent = value),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              children: [
                for (final seconds in [30, 60, 180])
                  ChoiceChip(
                    label: Text('$seconds sec'),
                    selected: duration == seconds,
                    onSelected: (_) => setState(() => duration = seconds),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            GoldButton(
              label: 'Start local PK',
              onTap: busy
                  ? null
                  : () {
                      if (opponent == null) {
                        toast(context, 'Choose an opponent.');
                        return;
                      }
                      save({
                        'opponent': opponent,
                        'start': DateTime.now().toIso8601String(),
                        'duration': duration,
                        'score': 0,
                        'finished': false,
                      });
                    },
            ),
            if (s.activityData['Room PK']?.startsWith('{') ?? false) ...[
              const SizedBox(height: 25),
              const Text(
                'Last result',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                (jsonDecode(s.activityData['Room PK']!) as Map)['result']
                    .toString(),
                style: const TextStyle(fontSize: 23, color: orange),
              ),
            ],
          ],
          const SizedBox(height: 24),
          const Text(
            'Simulated opponents and cheering · No stakes\nA completed challenge updates Daily Quests.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.6),
          ),
        ],
      ),
    );
  }
}
