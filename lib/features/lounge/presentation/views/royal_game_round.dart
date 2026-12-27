import 'dart:math' as math;
import 'dart:convert';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';
import '../../../../core/widgets/royal_ui.dart';

class RoyalGameRound extends ConsumerStatefulWidget {
  const RoyalGameRound({required this.title, super.key});
  final String title;
  @override
  ConsumerState<RoyalGameRound> createState() => _RoyalGameRoundState();
}

class _RoyalGameRoundState extends ConsumerState<RoyalGameRound>
    with SingleTickerProviderStateMixin {
  late final AnimationController spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  final random = math.Random();
  int selected = 0, points = 100000, stake = 1000, winner = -1, round = 1;
  bool busy = false, sound = false;
  String message = 'Select a choice';
  final history = <int>[];
  static const food = ['🥩', '🦐', '🍗', '🥕', '🍅', '🥒', '🌽', '🫑'];
  bool get slots =>
      widget.title.contains('77') || widget.title.contains('Slots');
  bool get football => widget.title.contains('Football');
  bool get chest => widget.title.contains('Chest');
  bool get dragon => widget.title.contains('Dragon');
  @override
  void initState() {
    super.initState();
    final raw = ref
        .read(loungeProvider)
        .requireValue
        .activityData['Practice Games'];
    try {
      final all = raw == null
          ? <String, dynamic>{}
          : Map<String, dynamic>.from(jsonDecode(raw) as Map);
      final game = all[widget.title] as Map?;
      if (game != null) {
        points = (game['points'] as num).toInt().clamp(0, 1000000000000);
        round = (game['round'] as num).toInt().clamp(1, 1000000);
        sound = game['sound'] == true;
      }
    } catch (_) {
      /* Older previews have no practice snapshot. */
    }
  }

  Future<void> _persistPractice() async {
    final raw = ref
        .read(loungeProvider)
        .requireValue
        .activityData['Practice Games'];
    var all = <String, dynamic>{};
    try {
      if (raw != null) all = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {}
    all[widget.title] = {'points': points, 'round': round, 'sound': sound};
    await perform(
      context,
      () => ref
          .read(loungeProvider.notifier)
          .saveActivity('Practice Games', jsonEncode(all)),
    );
  }

  void _reset() {
    setState(() => points = 100000);
    unawaited(_persistPractice());
  }

  void _sounds() {
    setState(() => sound = !sound);
    if (sound) SystemSound.play(SystemSoundType.click);
    unawaited(_persistPractice());
  }

  @override
  void dispose() {
    spin.dispose();
    super.dispose();
  }

  Future<void> play() async {
    if (busy) return;
    if (points < stake) {
      toast(context, 'Not enough practice points. Restart the practice round.');
      return;
    }
    setState(() {
      busy = true;
      message = 'Select Time';
      points -= stake;
      winner = -1;
    });
    if (sound) unawaited(SystemSound.play(SystemSoundType.click));
    try {
      await spin.forward(from: 0).orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted) return;
    final count = football
        ? 3
        : dragon
        ? 2
        : slots
        ? 3
        : chest
        ? 9
        : 8;
    final result = random.nextInt(count);
    final won = result == selected;
    setState(() {
      winner = result;
      round++;
      busy = false;
      history.insert(0, result);
      if (history.length > 10) history.removeLast();
      if (won) {
        points +=
            stake *
            (football
                ? 3
                : dragon
                ? 2
                : count);
      }
      message = won
          ? 'You won this practice round!'
          : 'Round complete · Try again';
    });
    await _persistPractice();
    if (!mounted) return;
    final raw = ref
        .read(loungeProvider)
        .requireValue
        .activityData['Local Games'];
    var saved = <Map<String, dynamic>>[];
    try {
      if (raw != null && raw.startsWith('[')) {
        saved = (jsonDecode(raw) as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
    } catch (_) {}
    saved.add({
      'game': widget.title,
      'result': message,
      'time': DateTime.now().toIso8601String(),
    });
    if (saved.length > 30) saved = saved.sublist(saved.length - 30);
    await perform(
      context,
      () => ref
          .read(loungeProvider.notifier)
          .saveActivity('Local Games', jsonEncode(saved)),
    );
  }

  @override
  Widget build(BuildContext context) => !chest && !football && !dragon && !slots
      ? _foodGame(context)
      : _classicBuild(context);

  Widget _classicBuild(BuildContext context) => Theme(
    data: ThemeData.dark(),
    child: Scaffold(
      backgroundColor: const Color(0xFF07132D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF081632),
        title: Text(
          widget.title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Game rules',
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(widget.title),
                content: const Text(
                  'Choose a tile, select a practice amount and play. These standalone local rounds use practice points only. They do not use your wallet or real money. The remote game service is not connected.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('OK'),
                  ),
                ],
              ),
            ),
            icon: const Icon(Icons.help_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '🪙 $points',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: Color(0xFFFFD477),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Reset practice points',
                  onPressed: busy ? null : _reset,
                  icon: const Icon(Icons.add_circle_outline),
                ),
                IconButton(
                  tooltip: sound ? 'Disable game sounds' : 'Enable game sounds',
                  onPressed: _sounds,
                  icon: Icon(sound ? Icons.music_note : Icons.music_off),
                ),
              ],
            ),
            if (chest) ...[
              const Padding(
                padding: EdgeInsets.all(18),
                child: Text(
                  'Pick your treasure',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, color: Color(0xFFFFCD68)),
                ),
              ),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  for (var i = 0; i < 9; i++)
                    _choice(i, winner == i ? '💎' : '🎁'),
                ],
              ),
            ] else if (football) ...[
              const Padding(
                padding: EdgeInsets.all(25),
                child: Text(
                  'Choose your shot',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22),
                ),
              ),
              Container(
                height: 180,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF228C68),
                  border: Border.all(color: Colors.white, width: 5),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < 3; i++)
                      Expanded(child: _choice(i, ['↖', '↑', '↗'][i])),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(25),
                child: Text(
                  '⚽',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 70),
                ),
              ),
            ] else if (dragon) ...[
              const Padding(
                padding: EdgeInsets.all(30),
                child: Text(
                  'Dragon or Tiger?',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22),
                ),
              ),
              SizedBox(
                height: 260,
                child: Row(
                  children: [
                    for (var i = 0; i < 2; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: _choice(i, ['🐉', '🐅'][i]),
                        ),
                      ),
                  ],
                ),
              ),
            ] else if (slots) ...[
              const Padding(
                padding: EdgeInsets.all(30),
                child: Text(
                  'Choose a lucky reel',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22),
                ),
              ),
              SizedBox(
                height: 230,
                child: AnimatedBuilder(
                  animation: spin,
                  builder: (context, _) => Row(
                    children: [
                      for (var i = 0; i < 3; i++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: _choice(
                              i,
                              busy
                                  ? [
                                      '🍒',
                                      '🔔',
                                      '💎',
                                    ][(spin.value * 20 + i).floor() % 3]
                                  : [
                                      '🍒',
                                      '🔔',
                                      '💎',
                                    ][(winner < 0 ? i : winner + i) % 3],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ] else
              SizedBox(
                height: 380,
                child: LayoutBuilder(
                  builder: (context, c) => AnimatedBuilder(
                    animation: spin,
                    builder: (context, _) => Stack(
                      alignment: Alignment.center,
                      children: [
                        for (var i = 0; i < 8; i++)
                          Positioned(
                            left:
                                c.maxWidth / 2 +
                                math.cos(-math.pi / 2 + i * math.pi / 4) *
                                    c.maxWidth *
                                    .36 -
                                37,
                            top:
                                175 +
                                math.sin(-math.pi / 2 + i * math.pi / 4) * 139 -
                                37,
                            width: 74,
                            height: 74,
                            child: _choice(i, food[i]),
                          ),
                        Container(
                          width: 115,
                          height: 115,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const RadialGradient(
                              colors: [Color(0xFFFFBC48), Color(0xFFD77724)],
                            ),
                            border: Border.all(
                              color: const Color(0xFFFFE4A1),
                              width: 5,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Round: $round',
                                style: const TextStyle(fontSize: 12),
                              ),
                              Text(
                                busy
                                    ? '${(3 - spin.value * 3).ceil()}s'
                                    : 'Select Time',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Transform.rotate(
                          angle:
                              spin.value * math.pi * 8 +
                              (winner < 0 ? 0 : winner * math.pi / 4),
                          child: const Align(
                            alignment: Alignment(0, -.25),
                            child: Icon(
                              Icons.arrow_drop_up,
                              color: Color(0xFFFFD064),
                              size: 40,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                for (final n in [1000, 5000, 10000, 50000])
                  ChoiceChip(
                    label: Text('${n ~/ 1000}K'),
                    selected: stake == n,
                    onSelected: busy ? null : (_) => setState(() => stake = n),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            GoldButton(
              label: busy ? 'Playing…' : 'Play practice round',
              onTap: busy ? null : play,
            ),
            const SizedBox(height: 18),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFFFD783),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
            if (history.isNotEmpty)
              Text(
                'Result   ${history.map((i) => chest
                    ? '💎'
                    : football
                    ? '⚽'
                    : dragon
                    ? ['🐉', '🐅'][i]
                    : slots
                    ? ['🍒', '🔔', '💎'][i]
                    : food[i]).join('  ')}',
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 18),
            const Text(
              'Local practice · separate points · no real-money play',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ],
        ),
      ),
    ),
  );
  Widget _foodGame(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    body: Align(
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        height: math.min(
          MediaQuery.sizeOf(context).height,
          MediaQuery.sizeOf(context).width * 500 / 368,
        ),
        child: ReferenceViewport(
          child: Theme(
            data: ThemeData.dark(),
            child: ColoredBox(
              color: const Color(0xFF07142F),
              child: Stack(
                children: [
                  Positioned.fill(child: CustomPaint(painter: _GameSky())),
                  Column(
                    children: [
                      SizedBox(
                        height: 34,
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: 'Close game',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints.tightFor(
                                width: 36,
                                height: 34,
                              ),
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(
                                Icons.reply,
                                color: Color(0xFFFFCB65),
                                size: 27,
                              ),
                            ),
                            Container(
                              width: 124,
                              height: 27,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFEFE8),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: const Color(0xFFB2633B),
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Text(
                                    '🪙',
                                    style: TextStyle(fontSize: 20),
                                  ),
                                  Expanded(
                                    child: Text(
                                      '$points',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Color(0xFF5A382D),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: busy ? null : _reset,
                                    child: const Icon(
                                      Icons.add_circle,
                                      color: Color(0xFF805445),
                                      size: 19,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: 'Game sounds',
                              onPressed: _sounds,
                              icon: Icon(
                                sound ? Icons.music_note : Icons.music_off,
                                color: const Color(0xFFFFCC65),
                                size: 27,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Game rules',
                              onPressed: () => showDialog<void>(
                                context: context,
                                builder: (context) => const AlertDialog(
                                  title: Text('Practice game'),
                                  content: Text(
                                    'Select a choice and amount, then tap the center to play. Practice points are separate from the wallet.',
                                  ),
                                ),
                              ),
                              icon: const Icon(
                                Icons.help,
                                color: Color(0xFFFFCC65),
                                size: 27,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 270,
                        child: AnimatedBuilder(
                          animation: spin,
                          builder: (context, _) => Stack(
                            children: [
                              Positioned.fill(
                                child: CustomPaint(painter: _WheelStand()),
                              ),
                              for (var i = 0; i < 8; i++)
                                Positioned(
                                  left:
                                      184 +
                                      math.cos(-math.pi / 2 + i * math.pi / 4) *
                                          94 -
                                      28,
                                  top:
                                      130 +
                                      math.sin(-math.pi / 2 + i * math.pi / 4) *
                                          94 -
                                      28,
                                  width: 56,
                                  height: 56,
                                  child: GestureDetector(
                                    onTap: busy
                                        ? null
                                        : () => setState(() => selected = i),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        boxShadow:
                                            (winner == i ||
                                                (busy &&
                                                    (spin.value * 24).floor() %
                                                            8 ==
                                                        i))
                                            ? const [
                                                BoxShadow(
                                                  color: Colors.amber,
                                                  blurRadius: 14,
                                                  spreadRadius: 3,
                                                ),
                                              ]
                                            : null,
                                        border: selected == i
                                            ? Border.all(
                                                color: const Color(0xFFFFD16E),
                                                width: 2,
                                              )
                                            : null,
                                      ),
                                      child: ClipOval(
                                        child: SuppliedArt(
                                          'food_$i',
                                          fit: BoxFit.fill,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              const Positioned(
                                top: 91,
                                left: 143,
                                width: 82,
                                height: 33,
                                child: SuppliedArt(
                                  'food_centre',
                                  fit: BoxFit.fill,
                                ),
                              ),
                              Positioned(
                                top: 121,
                                left: 146,
                                width: 76,
                                height: 64,
                                child: GestureDetector(
                                  key: const ValueKey('play-practice-round'),
                                  onTap: busy ? null : play,
                                  child: Container(
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF39525),
                                      borderRadius: BorderRadius.circular(40),
                                      border: Border.all(
                                        color: const Color(0xFFFFD981),
                                        width: 3,
                                      ),
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Round: $round',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                          Text(
                                            'Select Time',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFFFFDF6C),
                                            ),
                                          ),
                                          Text(
                                            busy
                                                ? '${(3 - spin.value * 3).ceil()}s'
                                                : '2s',
                                            style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFFFFE25D),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 58),
                        height: 64,
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFDCB7),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFAA6B44),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (final n in [1000, 5000, 10000, 50000])
                              GestureDetector(
                                onTap: busy
                                    ? null
                                    : () => setState(() => stake = n),
                                child: Container(
                                  width: 41,
                                  decoration: BoxDecoration(
                                    color: stake == n
                                        ? const Color(0xFF1DAEF0)
                                        : const Color(0xFFFFEEE7),
                                    border: Border.all(
                                      color: const Color(0xFFA87563),
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          '🪙',
                                          style: TextStyle(fontSize: 25),
                                        ),
                                        Text(
                                          '${n ~/ 1000}K',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF815844),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Container(
                        height: 26,
                        margin: const EdgeInsets.fromLTRB(38, 5, 38, 4),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFFBC9C), Color(0xFFB16B9D)],
                          ),
                        ),
                        child: Row(
                          children: [
                            const Text(
                              'Total win today:',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF754D82),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '🪙 ${history.isEmpty
                                  ? 0
                                  : points > 100000
                                  ? points - 100000
                                  : 0}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF734CA0),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 34,
                        margin: const EdgeInsets.symmetric(horizontal: 18),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        color: const Color(0xFF3A4F77),
                        child: Row(
                          children: [
                            const Text(
                              'result',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                history.isEmpty
                                    ? '🌽  🥒  🥕  🦐  🍗  🥒  🥕'
                                    : history.map((i) => food[i]).join('  '),
                                maxLines: 1,
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        height: 37,
                        margin: const EdgeInsets.symmetric(horizontal: 18),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        color: const Color(0xFF34425E),
                        child: const Row(
                          children: [
                            SizedBox(
                              width: 80,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  "Today's\nRevenue Rank",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 10),
                            Text('👑', style: TextStyle(fontSize: 21)),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Practice round',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Text(
                              '🪙 25,000  ›',
                              style: TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          'Local practice points',
                          style: TextStyle(fontSize: 9, color: Colors.white54),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _choice(int i, String emoji) => InkWell(
    onTap: busy ? null : () => setState(() => selected = i),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(chest ? 14 : 40),
        color: winner == i ? const Color(0xFF608D37) : const Color(0xFFF3E8CB),
        border: Border.all(
          color: selected == i ? Colors.orangeAccent : const Color(0xFF94A0A9),
          width: selected == i ? 4 : 2,
        ),
        boxShadow: selected == i
            ? const [BoxShadow(color: Color(0x77FFAC32), blurRadius: 12)]
            : null,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: TextStyle(fontSize: chest ? 42 : 34)),
            if (!chest && !football && !dragon && !slots)
              const Text(
                'with 5 times',
                style: TextStyle(color: Color(0xFF5F5A45), fontSize: 8),
              ),
          ],
        ),
      ),
    ),
  );
}

class _WheelStand extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Path()
      ..moveTo(180, 126)
      ..lineTo(126, 268)
      ..lineTo(144, 268)
      ..lineTo(184, 172)
      ..lineTo(226, 268)
      ..lineTo(244, 268)
      ..lineTo(188, 126)
      ..close();
    c.drawPath(p, Paint()..color = const Color(0xFFFFAF49));
    c.drawPath(
      p,
      Paint()
        ..color = const Color(0xFF9B4A28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    final ring = Paint()
      ..color = const Color(0xFFE09335)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    c.drawCircle(const Offset(184, 130), 94, ring);
  }

  @override
  bool shouldRepaint(_WheelStand oldDelegate) => false;
}

class _GameSky extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF040D22), Color(0xFF12234A), Color(0xFF0B2B49)],
        ).createShader(Offset.zero & s),
    );
    final r = math.Random(7);
    for (var i = 0; i < 170; i++) {
      c.drawCircle(
        Offset(r.nextDouble() * s.width, r.nextDouble() * s.height * .65),
        r.nextDouble() * .8,
        Paint()..color = Colors.white.withValues(alpha: r.nextDouble() * .7),
      );
    }
    c.drawOval(
      Rect.fromLTWH(-110, 210, s.width + 180, 340),
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF415476), Color(0xFF172C50)],
        ).createShader(Offset.zero & s),
    );
  }

  @override
  bool shouldRepaint(_GameSky oldDelegate) => false;
}
