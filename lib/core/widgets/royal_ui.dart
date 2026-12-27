import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

const royalPaper = Color(0xFFFFFAFF);
const royalGreen = Color(0xFF00654E);
const royalGold = Color(0xFFCAA55D);
const royalNight = Color(0xFF161020);

class SuppliedArt extends StatelessWidget {
  const SuppliedArt(
    this.name, {
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    super.key,
  });
  final String name;
  final double? width, height;
  final BoxFit fit;
  @override
  Widget build(BuildContext context) {
    if (name.startsWith('game_')) {
      return RoyalAtlasIcon(
        atlas: 'games_reference_hd',
        index: int.parse(name.split('_').last),
        size: height ?? 92,
      );
    }
    if (name.startsWith('nav_')) {
      return RoyalAtlasIcon(
        atlas: 'navigation_reference_hd',
        index: int.parse(name.split('_').last),
        size: height ?? 36,
      );
    }
    if (name == 'svip_banner' ||
        name == 'vip_banner' ||
        name == 'recharge_banner') {
      return SizedBox(
        width: width,
        height: height,
        child: ReferenceMembershipCard(kind: name),
      );
    }
    if (name.startsWith('menu_')) {
      return ReferenceMenuGlyph(
        index: int.parse(name.split('_').last),
        size: height ?? 26,
      );
    }
    if (name == 'daily_reward') return const ReferenceRewardBook();
    if (name.endsWith('_event')) {
      return SizedBox(
        width: width,
        height: height,
        child: ReferenceBannerArt(name: name),
      );
    }
    if (name.startsWith('food_') && name != 'food_centre') {
      return ReferenceFoodTile(index: int.parse(name.split('_').last));
    }
    if (name == 'food_centre') {
      return Center(
        child: Transform.scale(
          scaleX: 2.2,
          child: ReferenceGridSprite(
            atlas: 'food_reference_hd',
            index: 8,
            columns: 3,
            rows: 3,
            size: height ?? 33,
          ),
        ),
      );
    }
    final hd = name.endsWith('_event')
        ? '${name}_hd'
        : name.startsWith('svip_stage_')
        ? '${name}_hd'
        : name.startsWith('featured_')
        ? '${name}_hd'
        : name.startsWith('relation_')
        ? 'relation_${['cp', 'friend', 'sister', 'brother'][int.parse(name.split('_').last)]}_hd'
        : null;
    return Image.asset(
      hd == null
          ? 'assets/supplied/${name.startsWith('gift_') ? 'art' : 'exact'}/$name.png'
          : 'assets/generated/$hd.png',
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.high,
    );
  }
}

/// Measures the reference UI on its original 368 logical-pixel canvas.
class ReferenceViewport extends StatelessWidget {
  const ReferenceViewport({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final scale = c.maxWidth / 368;
      final media = MediaQuery.of(context);
      return FittedBox(
        fit: BoxFit.fill,
        child: SizedBox(
          width: 368,
          height: c.maxHeight / scale,
          child: MediaQuery(
            data: media.copyWith(
              size: Size(368, c.maxHeight / scale),
              padding: media.padding / scale,
              viewPadding: media.viewPadding / scale,
              viewInsets: media.viewInsets / scale,
            ),
            child: child,
          ),
        ),
      );
    },
  );
}

class RoyalBackdrop extends StatelessWidget {
  const RoyalBackdrop({
    required this.child,
    this.headerHeight = 156,
    super.key,
  });
  final Widget child;
  final double headerHeight;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned.fill(child: ColoredBox(color: royalPaper)),
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        height: MediaQuery.paddingOf(context).top,
        child: const ColoredBox(color: Colors.black),
      ),
      Positioned(
        top: MediaQuery.paddingOf(context).top,
        left: 0,
        right: 0,
        height: headerHeight,
        child: Image.asset(
          'assets/generated/palace_reference_hd.png',
          fit: BoxFit.fill,
          filterQuality: FilterQuality.high,
        ),
      ),
      child,
    ],
  );
}

/// Original decorative edge, with live Flutter content in the center.
class ReferencePanel extends StatelessWidget {
  const ReferencePanel({
    required this.child,
    this.padding = const EdgeInsets.all(12),
    super.key,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFBF4), Color(0xFFFFEADB)],
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x22AC7E3B),
          blurRadius: 4,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: CustomPaint(
      foregroundPainter: ReferenceGoldFrame(),
      child: Padding(padding: padding, child: child),
    ),
  );
}

class ReferenceGoldFrame extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final rect = Offset.zero & s;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFBA8E3D),
          Color(0xFFFFECC2),
          Color(0xFFD2AF67),
          Color(0xFFAA853C),
        ],
      ).createShader(rect);
    c.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(1.5), const Radius.circular(15)),
      stroke,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(4), const Radius.circular(12)),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFEAD2A2)
        ..strokeWidth = .7,
    );
    for (final corner in [
      Offset.zero,
      Offset(s.width, 0),
      Offset(0, s.height),
      Offset(s.width, s.height),
    ]) {
      c.save();
      c.translate(corner.dx, corner.dy);
      c.scale(corner.dx == 0 ? 1 : -1, corner.dy == 0 ? 1 : -1);
      final p = Paint()
        ..color = const Color(0xFFC8A866)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      c.drawPath(
        Path()
          ..moveTo(5, 28)
          ..cubicTo(6, 12, 17, 7, 29, 7)
          ..cubicTo(20, 8, 15, 17, 13, 14)
          ..cubicTo(10, 10, 18, 11, 17, 15)
          ..moveTo(7, 24)
          ..cubicTo(13, 26, 14, 19, 11, 20),
        p,
      );
      c.restore();
    }
    for (final x in [2.0, s.width - 2]) {
      final q = Offset(x, s.height * .65);
      c.drawPath(
        Path()
          ..moveTo(q.dx, q.dy - 4)
          ..lineTo(q.dx + 3, q.dy)
          ..lineTo(q.dx, q.dy + 4)
          ..lineTo(q.dx - 3, q.dy)
          ..close(),
        Paint()..color = const Color(0xFF398467),
      );
    }
  }

  @override
  bool shouldRepaint(ReferenceGoldFrame oldDelegate) => false;
}

class ReferenceMembershipCard extends StatelessWidget {
  const ReferenceMembershipCard({required this.kind, super.key});
  final String kind;
  @override
  Widget build(BuildContext context) {
    final svip = kind == 'svip_banner', recharge = kind == 'recharge_banner';
    final contents = Row(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                svip
                    ? 'SVIP'
                    : recharge
                    ? 'Recharge'
                    : 'VIP',
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: svip ? 25 : 20,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w900,
                  color: svip
                      ? const Color(0xFFF5D47D)
                      : const Color(0xFF61472E),
                  height: 1,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                svip
                    ? 'Become VIP to give exclusive gifts.  ›'
                    : recharge
                    ? 'Top up  ⊕'
                    : 'check now  ⊕',
                maxLines: 1,
                style: TextStyle(
                  fontSize: svip ? 11 : 12,
                  height: 1,
                  color: svip
                      ? const Color(0xFFBFCDC5)
                      : const Color(0xFFB59B7D),
                ),
              ),
            ],
          ),
        ),
        RoyalAtlasIcon(
          atlas: 'profile_badges_hd',
          index: recharge ? 1 : 0,
          size: svip ? 44 : 40,
        ),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: svip
              ? const [Color(0xFF113D2E), Color(0xFF001D11), Color(0xFF11150C)]
              : const [Color(0xFFFFFCF7), Color(0xFFFFF5F3)],
        ),
      ),
      child: CustomPaint(
        foregroundPainter: ReferenceGoldFrame(),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: svip ? 22 : 16,
            vertical: 10,
          ),
          child: contents,
        ),
      ),
    );
  }
}

class ReferenceMenuGlyph extends StatelessWidget {
  const ReferenceMenuGlyph({required this.index, this.size = 26, super.key});
  final int index;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _MenuGlyphPainter(index)),
  );
}

class _MenuGlyphPainter extends CustomPainter {
  _MenuGlyphPainter(this.index);
  final int index;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 26, size.height / 26);
    final ink = Paint()
      ..color = const Color(0xFF57515E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final gold = Paint()..color = const Color(0xFFD6BA5D);
    final pale = Paint()..color = const Color(0xFFFFF2A9);
    final paper = Paint()..color = royalPaper;
    Path heart(double x, double y, double w, double h) => Path()
      ..moveTo(x + w / 2, y + h)
      ..cubicTo(x - w * .15, y + h * .55, x, y - h * .12, x + w / 2, y + h * .2)
      ..cubicTo(x + w, y - h * .12, x + w * 1.15, y + h * .55, x + w / 2, y + h)
      ..close();
    switch (index % 8) {
      case 0:
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(4, 3, 19, 20),
            const Radius.circular(4),
          ),
          ink,
        );
        for (var i = 0; i < 3; i++) {
          c.drawLine(
            Offset(10, 8 + i * 5),
            Offset(19, 8 + i * 5),
            Paint()
              ..color = gold.color
              ..strokeWidth = 1.1,
          );
          c.drawCircle(Offset(7, 8 + i * 5), .7, gold);
        }
        break;
      case 1:
        final p = Path()
          ..moveTo(13, 2)
          ..lineTo(22, 7)
          ..lineTo(21, 20)
          ..lineTo(13, 24)
          ..lineTo(4, 20)
          ..lineTo(3, 7)
          ..close();
        c.drawPath(p, paper);
        c.drawPath(p, ink);
        final star = Path();
        for (var i = 0; i < 10; i++) {
          final a = -math.pi / 2 + i * math.pi / 5;
          final r = i.isEven ? 5.3 : 2.6;
          final q = Offset(13 + math.cos(a) * r, 13 + math.sin(a) * r);
          if (i == 0) {
            star.moveTo(q.dx, q.dy);
          } else {
            star.lineTo(q.dx, q.dy);
          }
        }
        star.close();
        c.drawPath(star, pale);
        c.drawPath(
          star,
          Paint()
            ..color = gold.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = .7,
        );
        break;
      case 2:
        c.drawCircle(const Offset(9, 7), 4, ink);
        c.drawPath(
          Path()
            ..moveTo(1, 24)
            ..cubicTo(2, 11, 16, 11, 17, 24),
          ink,
        );
        c.drawCircle(
          const Offset(18, 8),
          3.2,
          Paint()
            ..color = gold.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        c.drawPath(
          Path()
            ..moveTo(17, 15)
            ..cubicTo(23, 14, 25, 19, 25, 24),
          Paint()
            ..color = gold.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        break;
      case 3:
        c.drawPath(
          Path()
            ..moveTo(8, 3)
            ..lineTo(11, 7)
            ..lineTo(10, 10)
            ..lineTo(6, 6)
            ..close(),
          pale,
        );
        c.drawPath(
          Path()
            ..moveTo(18, 3)
            ..lineTo(15, 7)
            ..lineTo(16, 10)
            ..lineTo(20, 6)
            ..close(),
          pale,
        );
        final p = Path()
          ..moveTo(5, 10)
          ..lineTo(21, 10)
          ..lineTo(20, 18)
          ..quadraticBezierTo(18, 23, 13, 25)
          ..quadraticBezierTo(6, 22, 6, 18)
          ..close();
        c.drawPath(p, pale);
        c.drawPath(p, ink);
        c.drawLine(const Offset(13, 11), const Offset(13, 21), ink);
        c.drawPath(
          Path()
            ..moveTo(10, 14)
            ..lineTo(13, 12)
            ..lineTo(16, 14),
          ink,
        );
        break;
      case 4:
        c.drawPath(heart(1, 3, 20, 20), paper);
        c.drawPath(heart(1, 3, 20, 20), ink);
        c.drawPath(heart(12, 12, 12, 12), gold);
        c.drawPath(heart(12, 12, 12, 12), ink);
        break;
      case 5:
        c.drawPath(
          Path()
            ..moveTo(2, 12)
            ..lineTo(13, 3)
            ..lineTo(24, 12)
            ..moveTo(5, 11)
            ..lineTo(5, 24)
            ..lineTo(21, 24)
            ..lineTo(21, 11),
          ink,
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(9, 14, 8, 9),
            const Radius.circular(1),
          ),
          pale,
        );
        c.drawRect(const Rect.fromLTWH(9, 14, 8, 9), ink);
        c.drawLine(const Offset(13, 14), const Offset(13, 23), ink);
        c.drawLine(const Offset(9, 18), const Offset(17, 18), ink);
        break;
      case 6:
        c.drawPath(
          Path()
            ..moveTo(5, 11)
            ..quadraticBezierTo(4, 0, 13, 2)
            ..quadraticBezierTo(23, 2, 22, 12),
          gold,
        );
        c.drawCircle(const Offset(13, 12), 6, paper);
        c.drawCircle(const Offset(13, 12), 6, ink);
        c.drawPath(
          Path()
            ..moveTo(4, 25)
            ..quadraticBezierTo(4, 17, 13, 19)
            ..quadraticBezierTo(22, 17, 22, 25)
            ..close(),
          pale,
        );
        c.drawPath(
          Path()
            ..moveTo(4, 25)
            ..quadraticBezierTo(4, 17, 13, 19)
            ..quadraticBezierTo(22, 17, 22, 25),
          ink,
        );
        c.drawArc(
          const Rect.fromLTWH(4, 5, 18, 16),
          math.pi,
          math.pi,
          false,
          ink,
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(4, 11, 3, 6),
            const Radius.circular(1),
          ),
          ink,
        );
        c.drawLine(const Offset(21, 15), const Offset(17, 17), ink);
        c.drawCircle(const Offset(16, 17), 1.2, gold);
        break;
      case 7:
        final gear = Path();
        for (var i = 0; i < 32; i++) {
          final a = i * math.pi / 16;
          final r = (i % 4 == 0 || i % 4 == 3) ? 11.7 : 9.3;
          final p = Offset(13 + math.cos(a) * r, 13 + math.sin(a) * r);
          if (i == 0) {
            gear.moveTo(p.dx, p.dy);
          } else {
            gear.lineTo(p.dx, p.dy);
          }
        }
        gear.close();
        c.drawPath(gear, paper);
        c.drawPath(gear, ink);
        c.drawCircle(const Offset(13, 13), 4.4, gold);
        c.drawCircle(const Offset(13, 13), 4.4, ink);
        break;
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_MenuGlyphPainter oldDelegate) =>
      oldDelegate.index != index;
}

class ReferenceRewardBook extends StatelessWidget {
  const ReferenceRewardBook({super.key});
  @override
  Widget build(BuildContext context) => Center(
    child: Transform.rotate(
      angle: .22,
      child: Container(
        width: 40,
        height: 53,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          gradient: const LinearGradient(
            colors: [Color(0xFFB59036), Color(0xFFFFEBA2), Color(0xFF7E5C22)],
          ),
          border: Border.all(color: const Color(0xFF795F28), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 3,
              offset: Offset(1, 3),
            ),
          ],
        ),
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFE9),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: const Color(0xFFD1AE4C)),
          ),
          child: const Column(
            children: [
              SizedBox(
                height: 10,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Icon(Icons.more_vert, size: 8, color: Color(0xFF416037)),
                    Icon(Icons.more_vert, size: 8, color: Color(0xFF416037)),
                    Icon(Icons.more_vert, size: 8, color: Color(0xFF416037)),
                  ],
                ),
              ),
              Icon(Icons.check, size: 26, color: Color(0xFFC49B24)),
            ],
          ),
        ),
      ),
    ),
  );
}

class ReferenceGridSprite extends StatelessWidget {
  const ReferenceGridSprite({
    required this.atlas,
    required this.index,
    required this.columns,
    required this.rows,
    required this.size,
    super.key,
  });
  final String atlas;
  final int index, columns, rows;
  final double size;
  @override
  Widget build(BuildContext context) => ClipRect(
    child: SizedBox(
      width: size,
      height: size,
      child: OverflowBox(
        alignment: Alignment(
          columns == 1 ? 0 : -1 + (index % columns) * 2 / (columns - 1),
          rows == 1 ? 0 : -1 + (index ~/ columns) * 2 / (rows - 1),
        ),
        minWidth: size * columns,
        maxWidth: size * columns,
        minHeight: size * rows,
        maxHeight: size * rows,
        child: Image.asset(
          'assets/generated/$atlas.png',
          width: size * columns,
          height: size * rows,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.high,
        ),
      ),
    ),
  );
}

/// Source recording motion with a source still while the native decoder starts.
class ReferenceMotion extends StatefulWidget {
  const ReferenceMotion({required this.name, super.key});
  final String name;
  @override
  State<ReferenceMotion> createState() => _ReferenceMotionState();
}

class _ReferenceMotionState extends State<ReferenceMotion> {
  late final VideoPlayerController video = VideoPlayerController.asset(
    'assets/supplied/exact/${widget.name}.mp4',
  );
  bool ready = false, active = true;
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      await video.initialize();
      await video.setVolume(0);
      await video.setLooping(true);
      if (!mounted) return;
      setState(() => ready = true);
      if (active) await video.play();
    } catch (_) {
      /* Static source art remains visible on unsupported platforms. */
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    active =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (ready) {
      if (active) {
        video.play();
      } else {
        video.pause();
      }
    }
  }

  @override
  void dispose() {
    video.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      SuppliedArt(
        widget.name == 'family_banner' ? 'family_event' : widget.name,
        fit: BoxFit.fill,
      ),
      if (ready)
        Opacity(
          opacity: .22,
          child: ClipPath(
            clipper: _DecorativeMotionEdge(),
            child: FittedBox(
              fit: BoxFit.fill,
              child: SizedBox(
                width: video.value.size.width,
                height: video.value.size.height,
                child: VideoPlayer(video),
              ),
            ),
          ),
        ),
    ],
  );
}

class ReferenceBannerArt extends StatelessWidget {
  const ReferenceBannerArt({required this.name, super.key});
  final String name;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final crop = switch (name) {
        'family_event' => (0.0, .884),
        'cp_event' => (.096, .808),
        'recharge_event' => (0.0, .90),
        'support_event' => (0.0, .93),
        _ => (0.0, 1.0),
      };
      return ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minWidth: c.maxWidth,
          maxWidth: c.maxWidth,
          minHeight: c.maxHeight / crop.$2,
          maxHeight: c.maxHeight / crop.$2,
          child: Transform.translate(
            offset: Offset(0, -c.maxHeight * crop.$1 / crop.$2),
            child: Image.asset(
              'assets/generated/${name}_hd.png',
              fit: BoxFit.fill,
              width: c.maxWidth,
              height: c.maxHeight / crop.$2,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      );
    },
  );
}

class ReferenceFoodTile extends StatelessWidget {
  const ReferenceFoodTile({required this.index, super.key});
  final int index;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFFF5), Color(0xFFE0EBD7)],
      ),
      border: Border.all(color: const Color(0xFF72807A), width: 1.5),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ReferenceGridSprite(
          atlas: 'food_reference_hd',
          index: index,
          columns: 3,
          rows: 3,
          size: 29,
        ),
        Container(height: .5, width: 46, color: const Color(0xFF899982)),
        const SizedBox(height: 3),
        Text(
          'with ${[45, 25, 15, 10, 5, 5, 5, 5][index]} times',
          maxLines: 1,
          style: const TextStyle(
            fontSize: 7,
            height: 1,
            color: Color(0xFF6E7E66),
          ),
        ),
      ],
    ),
  );
}

class ReferenceMicBadge extends StatelessWidget {
  const ReferenceMicBadge({this.locked = false, super.key});
  final bool locked;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 52,
    height: 52,
    child: CustomPaint(
      painter: _MicBadgePainter(),
      child: Center(
        child: Icon(
          locked ? Icons.lock_outline : Icons.mic,
          size: 30,
          color: const Color(0xFFFFE78F),
          shadows: const [Shadow(color: Colors.white70, blurRadius: 2)],
        ),
      ),
    ),
  );
}

class _MicBadgePainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final center = Offset(s.width / 2, s.height / 2);
    c.drawCircle(
      center,
      23,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFC64BAE), Color(0xFF650C78), Color(0xFF210028)],
        ).createShader(Offset.zero & s),
    );
    final gold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.3
      ..shader = const SweepGradient(
        colors: [
          Color(0xFFF9DB8E),
          Color(0xFFB48333),
          Color(0xFFFFFFDC),
          Color(0xFFBD913D),
          Color(0xFFF9DB8E),
        ],
      ).createShader(Offset.zero & s);
    c.drawCircle(center, 23, gold);
    c.drawCircle(
      center,
      20,
      Paint()
        ..color = const Color(0xFFEEB868)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .6,
    );
    for (var j = 0; j < 10; j++) {
      final a = j * math.pi / 5;
      final p = center + Offset(math.cos(a) * 24, math.sin(a) * 24);
      c.drawOval(
        Rect.fromCenter(center: p, width: 3, height: 5),
        Paint()..color = const Color(0xFFD3B05B),
      );
    }
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(center.dx, 49), width: 18, height: 3),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFF5D37B),
    );
  }

  @override
  bool shouldRepaint(_MicBadgePainter oldDelegate) => false;
}

class _DecorativeMotionEdge extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..addRect(Rect.fromLTWH(0, s.height * .20, s.width * .07, s.height * .76))
    ..addRect(
      Rect.fromLTWH(
        s.width * .93,
        s.height * .20,
        s.width * .07,
        s.height * .76,
      ),
    )
    ..addRect(Rect.fromLTWH(0, s.height * .94, s.width, s.height * .06));
  @override
  bool shouldReclip(_DecorativeMotionEdge oldClipper) => false;
}

class RoyalPanel extends StatelessWidget {
  const RoyalPanel({
    required this.child,
    this.dark = false,
    this.padding = const EdgeInsets.all(16),
    super.key,
  });
  final Widget child;
  final bool dark;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: royalGold.withValues(alpha: .8)),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: dark
            ? const [Color(0xFF044D3C), Color(0xFF001E17)]
            : const [Color(0xFFFFFCF6), Color(0xFFFFEAD7)],
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x22B78C36),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: CustomPaint(
      foregroundPainter: _Scrollwork(),
      child: Padding(padding: padding, child: child),
    ),
  );
}

class _Scrollwork extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = royalGold.withValues(alpha: .75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final corner in [
      Offset.zero,
      Offset(s.width, 0),
      Offset(0, s.height),
      Offset(s.width, s.height),
    ]) {
      c.save();
      c.translate(corner.dx, corner.dy);
      c.scale(corner.dx == 0 ? 1 : -1, corner.dy == 0 ? 1 : -1);
      c.drawPath(
        Path()
          ..moveTo(4, 27)
          ..quadraticBezierTo(6, 5, 27, 4)
          ..moveTo(7, 24)
          ..quadraticBezierTo(18, 28, 17, 18)
          ..quadraticBezierTo(12, 12, 11, 20)
          ..moveTo(24, 7)
          ..quadraticBezierTo(28, 18, 19, 17),
        p,
      );
      c.restore();
    }
    for (final x in [0.0, s.width]) {
      c.drawCircle(Offset(x, s.height / 2), 3, Paint()..color = royalGreen);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RoyalAction extends StatelessWidget {
  const RoyalAction({
    required this.label,
    required this.onTap,
    this.purple = false,
    super.key,
  });
  final String label;
  final VoidCallback? onTap;
  final bool purple;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: Ink(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: royalGold),
        gradient: LinearGradient(
          colors: purple
              ? const [Color(0xFFAB44FA), Color(0xFF12C6FF)]
              : const [Color(0xFF22876B), Color(0xFF004C3C)],
        ),
        boxShadow: const [BoxShadow(color: Color(0x448B6A2C), blurRadius: 5)],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFFFE8B2),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    ),
  );
}

class AnimatedFrame extends StatefulWidget {
  const AnimatedFrame({
    required this.index,
    this.size = 100,
    this.child,
    this.animate = true,
    super.key,
  });
  final int index;
  final double size;
  final Widget? child;
  final bool animate;
  @override
  State<AnimatedFrame> createState() => _AnimatedFrameState();
}

class _AnimatedFrameState extends State<AnimatedFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );
  @override
  void initState() {
    super.initState();
    if (widget.animate) motion.repeat();
  }

  @override
  void didUpdateWidget(covariant AnimatedFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate != oldWidget.animate) {
      if (widget.animate) {
        motion.repeat();
      } else {
        motion.stop();
      }
    }
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: motion,
        builder: (context, _) => Stack(
          alignment: Alignment.center,
          children: [
            if (widget.child != null)
              SizedBox(
                width: widget.size * .59,
                height: widget.size * .59,
                child: ClipOval(child: widget.child!),
              ),
            Transform.scale(
              scale: widget.animate
                  ? 1 + math.sin(motion.value * math.pi * 2) * .012
                  : 1,
              child: ColorFiltered(
                // The supplied JPEG artwork has a black matte. Remove it while composing the UI.
                colorFilter: const ColorFilter.matrix([
                  1,
                  0,
                  0,
                  0,
                  0,
                  0,
                  1,
                  0,
                  0,
                  0,
                  0,
                  0,
                  1,
                  0,
                  0,
                  1,
                  1,
                  1,
                  0,
                  0,
                ]),
                child: Image.asset(
                  'assets/supplied/frames/frame_${(widget.index % 45).toString().padLeft(2, '0')}.jpg',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            if (widget.animate)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _FrameSparkles(motion.value)),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _FrameSparkles extends CustomPainter {
  _FrameSparkles(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    for (var i = 0; i < 6; i++) {
      final phase = (t + i / 6) % 1;
      final a = i * math.pi / 3 + .3;
      final r = s.width * (.38 + .025 * math.sin(phase * math.pi * 2));
      final center = Offset(
        s.width / 2 + math.cos(a) * r,
        s.height / 2 + math.sin(a) * r,
      );
      final opacity = math.pow(math.sin(phase * math.pi), 6).toDouble();
      final p = Paint()..color = Colors.white.withValues(alpha: opacity);
      final d = s.width * .025 * opacity;
      c.drawPath(
        Path()
          ..moveTo(center.dx - d, center.dy)
          ..quadraticBezierTo(
            center.dx,
            center.dy,
            center.dx,
            center.dy - d * 2,
          )
          ..quadraticBezierTo(center.dx, center.dy, center.dx + d, center.dy)
          ..quadraticBezierTo(
            center.dx,
            center.dy,
            center.dx,
            center.dy + d * 2,
          )
          ..close(),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_FrameSparkles oldDelegate) => oldDelegate.t != t;
}

/// Plays only the silent visual effect extracted from the supplied recording.
class GiftEffectPlayer extends StatefulWidget {
  const GiftEffectPlayer({
    required this.asset,
    required this.onFinished,
    this.loop = false,
    this.showClose = true,
    super.key,
  });
  final String asset;
  final VoidCallback onFinished;
  final bool loop, showClose;
  @override
  State<GiftEffectPlayer> createState() => _GiftEffectPlayerState();
}

class _GiftEffectPlayerState extends State<GiftEffectPlayer> {
  late final VideoPlayerController video = VideoPlayerController.asset(
    widget.asset,
  );
  bool completed = false;
  String? error;
  @override
  void initState() {
    super.initState();
    video.addListener(_tick);
    _start();
  }

  Future<void> _start() async {
    try {
      await video.initialize();
      await video.setVolume(0);
      await video.setLooping(widget.loop);
      if (!mounted) return;
      setState(() {});
      await video.play();
    } catch (_) {
      if (mounted) setState(() => error = 'Animation could not load.');
    }
  }

  void _tick() {
    if (!widget.loop &&
        !completed &&
        video.value.isInitialized &&
        video.value.position >= video.value.duration) {
      completed = true;
      widget.onFinished();
    }
  }

  @override
  void dispose() {
    video.removeListener(_tick);
    video.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (video.value.isInitialized)
        FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: video.value.size.width,
            height: video.value.size.height,
            child: VideoPlayer(video),
          ),
        )
      else
        Center(
          child: error == null
              ? const CircularProgressIndicator(color: royalGold)
              : Text(error!, style: const TextStyle(color: Colors.white)),
        ),
      if (widget.showClose)
        Positioned(
          top: 8,
          right: 8,
          child: IconButton(
            tooltip: 'Close animation',
            onPressed: widget.onFinished,
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ),
    ],
  );
}

class GiftBurst extends StatefulWidget {
  const GiftBurst({required this.emoji, required this.onFinished, super.key});
  final String emoji;
  final VoidCallback onFinished;
  @override
  State<GiftBurst> createState() => _GiftBurstState();
}

class _GiftBurstState extends State<GiftBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController animation =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 2400),
        )
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) widget.onFinished();
        })
        ..forward();
  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: animation,
      builder: (context, _) => Opacity(
        opacity: (math.sin(animation.value * math.pi) * 1.8).clamp(0, 1),
        child: Stack(
          alignment: Alignment.center,
          children: [
            for (var i = 0; i < 10; i++)
              Transform.translate(
                offset: Offset(
                  math.cos(i * math.pi / 5) * animation.value * 140,
                  math.sin(i * math.pi / 5) * animation.value * 200,
                ),
                child: Text(
                  '✦',
                  style: TextStyle(
                    fontSize: 15 + 12 * math.sin(animation.value * math.pi),
                    color: royalGold,
                  ),
                ),
              ),
            Transform.scale(
              scale: .6 + math.sin(animation.value * math.pi) * .7,
              child: Text(widget.emoji, style: const TextStyle(fontSize: 130)),
            ),
          ],
        ),
      ),
    ),
  );
}

class RoyalAtlasIcon extends StatelessWidget {
  const RoyalAtlasIcon({
    required this.atlas,
    required this.index,
    required this.size,
    super.key,
  });
  final String atlas;
  final int index;
  final double size;
  @override
  Widget build(BuildContext context) => ClipRect(
    child: SizedBox(
      width: size,
      height: size,
      child: OverflowBox(
        alignment: Alignment(-1 + (index % 5) * .5, 0),
        minWidth: size * 5,
        maxWidth: size * 5,
        minHeight: size * 5 / 3,
        maxHeight: size * 5 / 3,
        child: Image.asset(
          'assets/generated/$atlas.png',
          width: size * 5,
          height: size * 5 / 3,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.high,
        ),
      ),
    ),
  );
}

class RoyalGiftIcon extends StatelessWidget {
  const RoyalGiftIcon({required this.index, required this.size, super.key});
  final int index;
  final double size;
  @override
  Widget build(BuildContext context) => ReferenceGridSprite(
    atlas: 'lucky_gifts',
    index: index,
    columns: 4,
    rows: 2,
    size: size,
  );
}

class ReferenceSvipTile extends StatelessWidget {
  const ReferenceSvipTile({
    required this.tier,
    required this.index,
    required this.color,
    super.key,
  });
  final int tier, index;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final atlasTier = tier == 6
        ? 6
        : tier == 8
        ? 8
        : 1;
    final line = tier == 6
        ? const Color(0xFF6FE7B3)
        : tier == 8
        ? const Color(0xFFFF784E)
        : const Color(0xFFE9A2BA);
    final labels = [
      'Svip$tier',
      'Bubbel Frame ...',
      tier == 1 ? 'V' : 'SVIP $tier Entry',
      'Svip$tier',
      'Svip${tier == 8 ? 12 : tier}',
      'Svip$tier',
      'Svip$tier',
      'Svip Svga Med...',
      'Svip$tier',
    ];
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: line, width: 2),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(color, Colors.black, .3)!,
            Color.lerp(color, Colors.black, .8)!,
          ],
        ),
        boxShadow: [
          BoxShadow(color: line.withValues(alpha: .35), blurRadius: 3),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: ReferenceGridSprite(
                    atlas: 'svip_benefits_${atlasTier}_hd',
                    index: index,
                    columns: 3,
                    rows: 3,
                    size: 85,
                  ),
                ),
                const Positioned(
                  top: 4,
                  right: 4,
                  child: CircleAvatar(
                    radius: 6,
                    backgroundColor: Colors.black26,
                    child: Icon(
                      Icons.play_arrow,
                      color: Colors.white,
                      size: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 3),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: line, width: 1.5)),
            ),
            child: Text(
              labels[index],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                height: 1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
