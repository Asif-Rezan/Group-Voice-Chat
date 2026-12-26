import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/widgets/reference_art.dart';

const gold = Color(0xFFFFCF24);
const orange = Color(0xFFFF9B26);
const ink = Color(0xFF3B2C1A);
const cream = Color(0xFFFFF7DA);
const goldGradient = LinearGradient(
  colors: [Color(0xFFFFA32A), Color(0xFFFFD465)],
);

Future<bool> perform(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
}) async {
  try {
    await action();
    if (context.mounted && success != null) toast(context, success);
    return true;
  } catch (error) {
    if (context.mounted) {
      toast(
        context,
        error is AppException
            ? error.message
            : 'Could not save. Please try again.',
      );
    }
    return false;
  }
}

void toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
  );
}

class GoldButton extends StatelessWidget {
  const GoldButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.height = 48,
    this.foreground = ink,
    this.reverse = false,
    super.key,
  });
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final double height;
  final Color foreground;
  final bool reverse;
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: 1,
    child: Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: onTap == null
              ? null
              : reverse
              ? const LinearGradient(
                  colors: [Color(0xFFFFD465), Color(0xFFFFA32A)],
                )
              : goldGradient,
          color: onTap == null ? const Color(0xFFEFEFEF) : null,
          borderRadius: BorderRadius.circular(30),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: SizedBox(
            height: height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Center(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: onTap == null ? Colors.white : foreground,
                    ),
                  ),
                ),
                if (icon != null)
                  Positioned(
                    left: 16,
                    child: icon == Icons.g_mobiledata_rounded
                        ? const ReferenceArt(
                            'ic_login_google.png',
                            width: 24,
                            height: 24,
                          )
                        : Icon(icon, size: 22, color: foreground),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class GoldBackdrop extends StatelessWidget {
  const GoldBackdrop({
    required this.child,
    this.height = 200,
    this.subtle = false,
    super.key,
  });
  final Widget child;
  final double height;
  final bool subtle;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      if (height > 0)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: subtle
                    ? const [Color(0xFFFFF3D5), Color(0xFFFFFAED), Colors.white]
                    : const [
                        Color(0xFFFFDF48),
                        Color(0xFFFFF1B0),
                        Colors.white,
                      ],
              ),
            ),
            child: subtle
                ? const Opacity(
                    opacity: .14,
                    child: ReferenceArt(
                      'background_splash.png',
                      fit: BoxFit.fill,
                    ),
                  )
                : const ReferenceArt(
                    'ic_main_background.png',
                    fit: BoxFit.fill,
                  ),
          ),
        ),
      child,
    ],
  );
}

class FestivePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFCD9D24).withValues(alpha: .24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 17; i++) {
      final x = i * size.width / 16;
      final y = 15 + (i % 3) * 8.0;
      canvas.drawCircle(Offset(x, y), 16, paint);
      canvas.drawCircle(Offset(x, y), 9, paint);
      canvas.drawLine(Offset(x, 0), Offset(x, y + 30), paint);
      if (i % 3 == 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y + 42), width: 12, height: 23),
            const Radius.circular(4),
          ),
          paint,
        );
        canvas.drawLine(Offset(x - 5, y + 30), Offset(x + 5, y + 54), paint);
      }
    }
    for (var i = 0; i < 22; i++) {
      final x = (i * 73.0) % size.width;
      final y = 22.0 + (i * 31.0) % 95;
      final path = Path();
      for (var p = 0; p < 10; p++) {
        final a = -math.pi / 2 + p * math.pi / 5;
        final r = p.isEven ? 5.0 : 2.2;
        if (p == 0) {
          path.moveTo(x + math.cos(a) * r, y + math.sin(a) * r);
        } else {
          path.lineTo(x + math.cos(a) * r, y + math.sin(a) * r);
        }
      }
      canvas.drawPath(path..close(), paint);
    }
    canvas.drawArc(
      Rect.fromLTWH(size.width - 72, 28, 34, 34),
      .7,
      4.8,
      false,
      paint..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class LoungeScaffold extends StatelessWidget {
  const LoungeScaffold({
    required this.title,
    required this.body,
    this.actions,
    this.bottom,
    this.golden = false,
    this.centerTitle = true,
    this.titleSize = 17,
    super.key,
  });
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? bottom;
  final bool golden, centerTitle;
  final double titleSize;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: GoldBackdrop(
      height: golden ? 240 : 0,
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: centerTitle
                          ? TextAlign.center
                          : TextAlign.left,
                      style: TextStyle(
                        fontSize: titleSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (actions != null)
                    ...actions!
                  else
                    const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(child: body),
            ?bottom,
          ],
        ),
      ),
    ),
  );
}

class Avatar extends StatelessWidget {
  const Avatar(
    this.emoji, {
    this.size = 60,
    this.color = const Color(0xFFFFE5A1),
    this.round = false,
    this.framed = false,
    super.key,
  });
  final String emoji;
  final double size;
  final Color color;
  final bool round, framed;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [color, Color.lerp(color, Colors.white, .75)!],
      ),
      borderRadius: BorderRadius.circular(round ? size : 8),
      border: Border.all(
        color: framed ? gold : Colors.white.withValues(alpha: .8),
        width: framed ? 4 : 2,
      ),
    ),
    child: Text(emoji, style: TextStyle(fontSize: size * .48)),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    this.label = 'There is no data',
    this.action,
    this.onTap,
    super.key,
  });
  final String label;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 170,
            height: 145,
            child: const ReferenceArt('empty_icon.png'),
          ),
          const SizedBox(height: 28),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF999999), fontSize: 13),
          ),
          if (action != null) ...[
            const SizedBox(height: 24),
            SizedBox(
              width: 180,
              child: GoldButton(label: action!, onTap: onTap),
            ),
          ],
        ],
      ),
    ),
  );
}

class EmptyBoxPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final shadow = Paint()
      ..color = const Color(0xFFEDEDF2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawOval(const Rect.fromLTWH(25, 112, 120, 15), shadow);
    final left = Path()
      ..moveTo(38, 63)
      ..lineTo(89, 77)
      ..lineTo(89, 126)
      ..lineTo(38, 110)
      ..close();
    final right = Path()
      ..moveTo(89, 77)
      ..lineTo(140, 63)
      ..lineTo(140, 111)
      ..lineTo(89, 126)
      ..close();
    canvas.drawPath(left, Paint()..color = const Color(0xFFE2E1E8));
    canvas.drawPath(right, Paint()..color = const Color(0xFFCDCCD7));
    canvas.drawPath(
      Path()
        ..moveTo(38, 63)
        ..lineTo(89, 49)
        ..lineTo(140, 63)
        ..lineTo(89, 77)
        ..close(),
      Paint()..color = const Color(0xFFB9B8C5),
    );
    canvas.drawPath(
      Path()
        ..moveTo(38, 63)
        ..lineTo(89, 77)
        ..lineTo(71, 94)
        ..lineTo(23, 78)
        ..close(),
      Paint()..color = const Color(0xFFF0F0F5),
    );
    canvas.drawPath(
      Path()
        ..moveTo(89, 77)
        ..lineTo(140, 63)
        ..lineTo(152, 81)
        ..lineTo(102, 96)
        ..close(),
      Paint()..color = const Color(0xFFE8E7EE),
    );
    canvas.drawPath(
      Path()
        ..moveTo(88, 44)
        ..quadraticBezierTo(125, 17, 107, 13)
        ..quadraticBezierTo(87, 16, 117, 26)
        ..quadraticBezierTo(131, 28, 138, 3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFE9C9A0),
    );
    final text = TextPainter(
      text: const TextSpan(
        text: 'YoSo',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w900,
          color: Color(0xFFB3B1C1),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, const Offset(44, 87));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MenuRow extends StatelessWidget {
  const MenuRow(
    this.label, {
    required this.onTap,
    this.emoji,
    this.trailing,
    this.height = 56,
    super.key,
  });
  final String label;
  final String? emoji;
  final Widget? trailing;
  final double height;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: ListTile(
      minTileHeight: height,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: menuArt(label) != null
          ? ReferenceArt(menuArt(label)!, width: 22, height: 22)
          : emoji == null
          ? null
          : Text(emoji!, style: const TextStyle(fontSize: 22)),
      title: Text(label, style: const TextStyle(fontSize: 14)),
      trailing: trailing ?? const Icon(Icons.chevron_right, size: 19),
      onTap: onTap,
    ),
  );
}

class OrnateBanner extends StatelessWidget {
  const OrnateBanner({
    required this.title,
    required this.subtitle,
    this.emoji = '👑',
    this.colors = const [Color(0xFF49244E), Color(0xFF993BC4)],
    this.height = 110,
    this.onTap,
    this.artwork = false,
    this.referenceAsset,
    super.key,
  });
  final String title, subtitle, emoji;
  final List<Color> colors;
  final double height;
  final VoidCallback? onTap;
  final bool artwork;
  final String? referenceAsset;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFEAC15D), width: 2),
        gradient: LinearGradient(colors: colors),
      ),
      child: Stack(
        children: [
          if (referenceAsset != null)
            Positioned.fill(
              child: ReferenceArt(referenceAsset!, fit: BoxFit.fill),
            ),
          if (artwork && referenceAsset == null)
            Positioned.fill(
              child: Image.asset(
                'assets/images/royal_banner.png',
                fit: BoxFit.cover,
              ),
            ),
          if (referenceAsset == null)
            Positioned.fill(child: CustomPaint(painter: OrnatePainter())),
          Padding(
            padding: EdgeInsets.all(height < 80 ? 8 : 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: referenceAsset != null
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        maxLines: height > 100 ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          height: 1.05,
                          fontFamily: 'serif',
                          fontSize: height > 100 ? 25 : 19,
                          color:
                              !artwork && colors.first.computeLuminance() > .35
                              ? const Color(0xFF976623)
                              : const Color(0xFFFFDC7A),
                          fontWeight: FontWeight.w900,
                          shadows:
                              !artwork && colors.first.computeLuminance() > .35
                              ? null
                              : const [
                                  Shadow(color: Colors.black54, blurRadius: 3),
                                ],
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color:
                                !artwork &&
                                    colors.first.computeLuminance() > .35
                                ? const Color(0xFF8F641F)
                                : const Color(0xFFFFEDB1),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!artwork && referenceAsset == null)
                  Text(emoji, style: TextStyle(fontSize: height * .44)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class OrnatePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFFFFD66B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset(4, 4) & Size(size.width - 8, size.height - 8),
        const Radius.circular(6),
      ),
      p,
    );
    for (final x in [8.0, size.width - 8]) {
      for (final y in [8.0, size.height - 8]) {
        canvas.drawCircle(Offset(x, y), 5, p..strokeWidth = 2);
        canvas.drawCircle(Offset(x, y), 9, p..strokeWidth = 1);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Future<void> copyText(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) toast(context, 'Copied to clipboard');
}

String? menuArt(String label) => switch (label) {
  'Friend Relationships' => 'ic_friend_relationship.png',
  'Daily Quests' => 'ic_daily_quests.png',
  'Feedback' => 'ic_feedback.png',
  'Language' => 'ic_language.png',
  'Settings' => 'ic_settings.png',
  _ => null,
};
