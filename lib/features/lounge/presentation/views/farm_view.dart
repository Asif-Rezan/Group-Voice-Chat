import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/farm.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';

class FarmView extends ConsumerStatefulWidget {
  const FarmView({super.key});
  @override
  ConsumerState<FarmView> createState() => _FarmViewState();
}

class _FarmViewState extends ConsumerState<FarmView> {
  Timer? timer;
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

  FarmState get farm => FarmState.decode(
    ref.read(loungeProvider).requireValue.activityData['farm.v1'],
  );
  Future<void> act(String action, {int plot = 0, String crop = 'wheat'}) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await ref
          .read(loungeProvider.notifier)
          .farmAction(action, plot: plot, crop: crop);
    } catch (e) {
      if (mounted) toast(context, e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void panel(String title, {int? plot}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFE8B5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => Consumer(
        builder: (context, ref, _) {
          final s = ref.watch(loungeProvider).requireValue;
          final f = FarmState.decode(s.activityData['farm.v1']);
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .78,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF774016),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    Text(
                      '🌱 ${f.coins} farm coins',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    if (title == 'Backpack' ||
                        title == 'Shop' ||
                        title == 'Storehouse') ...[
                      Text(
                        title == 'Backpack'
                            ? 'Seeds · Choose a seed to plant'
                            : title == 'Shop'
                            ? 'Seeds · Local growth times'
                            : 'Harvested crops',
                      ),
                      const SizedBox(height: 10),
                      for (final c in farmCrops)
                        Card(
                          color: const Color(0xFFFFF6DD),
                          child: ListTile(
                            leading: Text(
                              c.emoji,
                              style: const TextStyle(fontSize: 32),
                            ),
                            title: Text(c.name),
                            subtitle: Text(
                              title == 'Storehouse'
                                  ? '×${f.storage[c.id] ?? 0} · ${c.sale} coins each'
                                  : '×${f.seeds[c.id] ?? 0} owned · ${c.seconds ~/ 60} min',
                            ),
                            trailing: FilledButton(
                              onPressed: () async {
                                if (title == 'Shop') {
                                  await act('buy', crop: c.id);
                                } else if (title == 'Storehouse') {
                                  await act('sell', crop: c.id);
                                } else {
                                  final target =
                                      plot ??
                                      List.generate(f.plots, (i) => i)
                                          .where(
                                            (i) => !f.growing.containsKey('$i'),
                                          )
                                          .firstOrNull;
                                  if (target == null) {
                                    toast(
                                      context,
                                      'All unlocked plots are growing.',
                                    );
                                    return;
                                  }
                                  await act('plant', plot: target, crop: c.id);
                                }
                              },
                              child: Text(
                                title == 'Shop'
                                    ? '${c.cost} 🪙'
                                    : title == 'Storehouse'
                                    ? 'Sell all'
                                    : 'Plant',
                              ),
                            ),
                          ),
                        ),
                    ] else if (title == 'Expand') ...[
                      const Text(
                        'More room to grow',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('${f.plots} of 9 plots unlocked'),
                      const SizedBox(height: 22),
                      FilledButton(
                        onPressed: f.plots >= 9 ? null : () => act('expand'),
                        child: Text(
                          'Unlock plot · ${(f.plots - 2) * 30} farm coins',
                        ),
                      ),
                    ] else if (title == 'Order') ...[
                      const Text('🚚', style: TextStyle(fontSize: 65)),
                      const Text('Bakery delivery · 3 Wheat → 45 farm coins'),
                      Text('In store: ${f.storage['wheat'] ?? 0}/3'),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: () => act('order'),
                        child: const Text('Deliver order'),
                      ),
                    ] else if (title == 'Award') ...[
                      const Text('🎁', style: TextStyle(fontSize: 65)),
                      const Text('Daily supply · 3 Wheat seeds'),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed:
                            f.awardDay ==
                                DateTime.now().toIso8601String().substring(
                                  0,
                                  10,
                                )
                            ? null
                            : () => act('award'),
                        child: const Text('Collect daily seeds'),
                      ),
                    ] else if (title == 'Badge') ...[
                      for (final milestone in [1, 10, 50])
                        ListTile(
                          leading: Icon(
                            Icons.workspace_premium,
                            color: f.harvests >= milestone
                                ? Colors.orange
                                : Colors.grey,
                            size: 40,
                          ),
                          title: Text('$milestone harvests'),
                          trailing: Text(
                            f.harvests >= milestone
                                ? 'Unlocked'
                                : '${f.harvests}/$milestone',
                          ),
                        ),
                    ] else if (title == 'List') ...[
                      const Text(
                        'Local harvest record',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      ListTile(
                        leading: const Text(
                          '🏆',
                          style: TextStyle(fontSize: 35),
                        ),
                        title: Text(s.user.name),
                        trailing: Text('${f.harvests} harvests'),
                      ),
                      const Text(
                        'Global rankings need a connected game service.',
                      ),
                    ] else if (title == 'Steal') ...[
                      const Text('🏡', style: TextStyle(fontSize: 65)),
                      const Text('Demo neighbor · collect 1 Wheat once a day'),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed:
                            f.stealDay ==
                                DateTime.now().toIso8601String().substring(
                                  0,
                                  10,
                                )
                            ? null
                            : () => act('steal'),
                        child: const Text('Visit demo neighbor'),
                      ),
                    ],
                    const SizedBox(height: 20),
                    const Text(
                      'Local farm simulation · separate from your wallet',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: Color(0xFF886848)),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget menu(String emoji, String label) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      onTap: busy ? null : () => panel(label),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFF9B3), Color(0xFFFFB820)],
                ),
                border: Border.all(color: const Color(0xFFFFF4C4), width: 3),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x664B3012),
                    offset: Offset(0, 3),
                    blurRadius: 3,
                  ),
                ],
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 29)),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white,
                fontWeight: FontWeight.w900,
                shadows: [
                  Shadow(
                    color: Color(0xFF623913),
                    blurRadius: 4,
                    offset: Offset(1, 2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loungeProvider).requireValue;
    final f = FarmState.decode(state.activityData['farm.v1']);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Farm'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Refresh farm',
            onPressed: () => perform(
              context,
              () => ref.read(loungeProvider.notifier).refresh(),
            ),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final height = math.max(constraints.maxHeight, 680.0);
              return SingleChildScrollView(
                child: SizedBox(
                  height: height,
                  width: constraints.maxWidth,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(painter: _FarmLandscape()),
                      ),
                      Positioned(
                        top: 15,
                        left: 12,
                        right: 75,
                        child: Row(
                          children: [
                            Expanded(
                              child: _wood(
                                '${state.user.avatar} ${state.user.name}',
                              ),
                            ),
                            const SizedBox(width: 12),
                            _wood('🌱 ${f.coins}'),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 7,
                        right: 12,
                        child: Column(
                          children: [menu('🏆', 'List'), menu('🤚', 'Steal')],
                        ),
                      ),
                      Positioned(
                        top: height * .39,
                        left: 18,
                        right: 18,
                        child: Column(
                          children: [
                            const Text(
                              'Tap a plot to plant or harvest',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(color: Colors.black45, blurRadius: 4),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: 9,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    childAspectRatio: 1.3,
                                    crossAxisSpacing: 5,
                                    mainAxisSpacing: 4,
                                  ),
                              itemBuilder: (context, i) {
                                final crop = f.cropAt(i),
                                    remaining = f.remaining(i, DateTime.now());
                                final locked = i >= f.plots;
                                final label = locked
                                    ? 'Expand'
                                    : crop == null
                                    ? 'Plant'
                                    : remaining == 0
                                    ? 'Harvest'
                                    : '${remaining ~/ 60}:${(remaining % 60).toString().padLeft(2, '0')}';
                                return Semantics(
                                  button: true,
                                  label: 'Plot ${i + 1} $label',
                                  child: InkWell(
                                    onTap: busy
                                        ? null
                                        : () {
                                            if (locked) {
                                              panel('Expand');
                                            } else if (crop == null) {
                                              panel('Backpack', plot: i);
                                            } else if (remaining == 0) {
                                              act('harvest', plot: i);
                                            } else {
                                              toast(
                                                context,
                                                '${crop.name} will be ready in $label',
                                              );
                                            }
                                          },
                                    child: CustomPaint(
                                      painter: _PlotPainter(locked),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            locked
                                                ? '🔒'
                                                : crop == null
                                                ? '＋'
                                                : remaining == 0
                                                ? crop.emoji
                                                : '🌱',
                                            style: const TextStyle(
                                              fontSize: 28,
                                              color: Colors.white,
                                            ),
                                          ),
                                          Text(
                                            label,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              shadows: [
                                                Shadow(
                                                  color: Colors.black,
                                                  blurRadius: 3,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 16,
                        bottom: 116,
                        child: menu('🎖️', 'Badge'),
                      ),
                      Positioned(
                        left: 6,
                        right: 6,
                        bottom: 33,
                        child: Row(
                          children: [
                            for (final entry in [
                              ('🎒', 'Backpack'),
                              ('🏠', 'Storehouse'),
                              ('🚚', 'Order'),
                              ('🏪', 'Shop'),
                              ('🎁', 'Award'),
                            ])
                              Expanded(child: menu(entry.$1, entry.$2)),
                          ],
                        ),
                      ),
                      const Positioned(
                        left: 0,
                        right: 0,
                        bottom: 8,
                        child: Text(
                          'LOCAL FARM · PROGRESS SAVES AUTOMATICALLY',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 9,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (busy)
                        const Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: LinearProgressIndicator(minHeight: 2),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _wood(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFF86451E),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xFFFFDA72), width: 3),
    ),
    child: Text(
      text,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: Color(0xFFFFEAB4),
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

class _PlotPainter extends CustomPainter {
  _PlotPainter(this.locked);
  final bool locked;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(3, 8, size.width - 6, size.height - 13),
      const Radius.circular(18),
    );
    canvas.drawRRect(
      rect.shift(const Offset(0, 4)),
      Paint()..color = const Color(0xFF53612C),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = locked ? const Color(0xFF85B643) : const Color(0xFFA76B31),
    );
    for (var i = 0; i < 4; i++) {
      canvas.drawLine(
        Offset(17 + i * (size.width - 34) / 4, 17),
        Offset(12 + i * (size.width - 34) / 4, size.height - 15),
        Paint()
          ..color = locked ? const Color(0xFFA4CB61) : const Color(0xFFC18C4B)
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(_PlotPainter oldDelegate) => oldDelegate.locked != locked;
}

class _FarmLandscape extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF397D40), Color(0xFFA5CC4D), Color(0xFF6B9F38)],
        ).createShader(Offset.zero & size),
    );
    final river = Path()
      ..moveTo(w * .6, 0)
      ..cubicTo(w * .15, h * .2, w * 1.5, h * .25, w * .8, h * .4)
      ..cubicTo(w * .4, h * .6, w * .1, h * .75, w * .7, h)
      ..lineTo(w * .95, h)
      ..cubicTo(w * .3, h * .7, w * .6, h * .6, w, h * .4)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(river, Paint()..color = const Color(0xFF52BFC1));
    // Orchard trees and a bright clearing around the crop plots.
    for (var i = 0; i < 14; i++) {
      final x = (i * 73.0) % w, y = 35.0 + (i % 3) * 30;
      canvas.drawRect(
        Rect.fromLTWH(x, y, 9, 65),
        Paint()..color = const Color(0xFF79552E),
      );
      canvas.drawCircle(
        Offset(x + 5, y),
        32,
        Paint()
          ..color = i.isEven
              ? const Color(0xFF4A932F)
              : const Color(0xFF76B839),
      );
    }
    canvas.drawOval(
      Rect.fromLTWH(-w * .15, h * .34, w * 1.3, h * .48),
      Paint()..color = const Color(0xFF8BBE43),
    );
    final barn = Rect.fromLTWH(w * .08, h * .16, w * .40, h * .19);
    canvas.drawRRect(
      RRect.fromRectAndRadius(barn, const Radius.circular(8)),
      Paint()..color = const Color(0xFFC84835),
    );
    final roof = Path()
      ..moveTo(w * .03, h * .17)
      ..lineTo(w * .28, h * .075)
      ..lineTo(w * .54, h * .17)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFF5BB42));
    canvas.drawRect(
      Rect.fromLTWH(w * .20, h * .24, w * .16, h * .11),
      Paint()..color = const Color(0xFF754525),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * .20, h * .24, w * .16, h * .11),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0xFFFFE8B4),
    );
    for (var i = 0; i < 9; i++) {
      final x = i * w / 8;
      canvas.drawLine(
        Offset(x, h * .365),
        Offset(x, h * .41),
        Paint()
          ..color = const Color(0xFFB27E45)
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawLine(
      Offset(0, h * .39),
      Offset(w, h * .39),
      Paint()
        ..color = const Color(0xFFE3B779)
        ..strokeWidth = 5,
    );
    final rand = math.Random(8);
    for (var i = 0; i < 100; i++) {
      final x = rand.nextDouble() * w, y = h * .70 + rand.nextDouble() * h * .3;
      canvas.drawCircle(
        Offset(x, y),
        2,
        Paint()
          ..color = i.isEven
              ? const Color(0xFFFFE7A0)
              : const Color(0xFFCAE57A),
      );
    }
  }

  @override
  bool shouldRepaint(_FarmLandscape oldDelegate) => false;
}
