import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/reference_art.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';

class RewardShortcut extends StatelessWidget {
  const RewardShortcut({
    required this.emoji,
    required this.label,
    required this.onTap,
    super.key,
  });
  final String emoji, label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    button: true,
    child: GestureDetector(
      onTap: onTap,
      child: label == 'First Charge'
          ? const ReferenceArt(
              'ic_home_first_recharge.webp',
              width: 60,
              height: 70,
            )
          : SizedBox(
              width: 60,
              height: 70,
              child: Column(
                children: [
                  Text(
                    emoji,
                    style: const TextStyle(
                      fontSize: 38,
                      height: 1,
                      shadows: [
                        Shadow(color: Color(0x997438BA), blurRadius: 8),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFD98BFF), Color(0xFF9451D6)],
                      ),
                      border: Border.all(color: const Color(0xFFFFE39C)),
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    ),
  );
}

Future<void> showRechargeOffer(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => Dialog(
    backgroundColor: Colors.transparent,
    insetPadding: const EdgeInsets.symmetric(horizontal: 28),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              const Positioned.fill(
                child: ReferenceArt(
                  'bg_dialog_first_recharge.webp',
                  fit: BoxFit.fill,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 160, 32, 26),
                child: Column(
                  children: [
                    const Text(
                      'RECHARGE TO GET AN EXTRA\n10000 GOLD COINS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFA04ACA),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, c) => Wrap(
                        spacing: 9,
                        runSpacing: 14,
                        children: [
                          for (final gift in [
                            ('🪙', '100000'),
                            ('🪙', '10000'),
                            ('🏅', 'BADGE'),
                            ('👑', 'VIP1'),
                            ('🪽', 'Frame'),
                            ('🏎️', 'Car'),
                          ])
                            SizedBox(
                              width: (c.maxWidth - 18) / 3,
                              child: Column(
                                children: [
                                  Container(
                                    height: 76,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      gradient: const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0xFFF6EAFB),
                                          Color(0xFFEAD2F5),
                                        ],
                                      ),
                                    ),
                                    child: Text(
                                      gift.$1,
                                      style: const TextStyle(fontSize: 36),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    gift.$2,
                                    style: const TextStyle(
                                      color: Color(0xFFA04BCA),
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
                    const SizedBox(height: 22),
                    SizedBox(
                      width: 180,
                      height: 44,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFC245F5),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          context.push('/wallet');
                        },
                        child: const Text('Demo · \$0.99'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Preview only · No real payment',
                      style: TextStyle(fontSize: 9, color: Colors.grey),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        showNewcomerPack(context);
                      },
                      child: const Text(
                        'Newcomer Gift Pack',
                        style: TextStyle(
                          color: Color(0xFF9A47BC),
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          IconButton(
            tooltip: 'Close offer',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.cancel_outlined,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
      ),
    ),
  ),
);

Future<void> showNewcomerPack(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => Consumer(
    builder: (context, ref, _) {
      final claimed =
          ref.watch(loungeProvider).requireValue.activityData['newcomer'] ==
          'claimed';
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 30),
        child: SizedBox(
          height: 350,
          child: Stack(
            children: [
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                bottom: 20,
                child: ReferenceArt(
                  'bg_dialog_user_register.webp',
                  fit: BoxFit.fill,
                ),
              ),
              Positioned(
                top: 145,
                left: 24,
                right: 24,
                child: Row(
                  children: [
                    for (final gift in [
                      ('👑', 'VIP1*3D'),
                      ('🪽', 'Frame*7D'),
                      ('🏎️', 'Car*3D'),
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(
                            children: [
                              Container(
                                height: 82,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFCE8D1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  gift.$1,
                                  style: const TextStyle(fontSize: 36),
                                ),
                              ),
                              const SizedBox(height: 9),
                              Text(
                                gift.$2,
                                style: const TextStyle(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Positioned(
                bottom: 0,
                left: 50,
                right: 50,
                child: GoldButton(
                  label: claimed ? 'Taken ✓' : 'Take it',
                  foreground: Colors.white,
                  onTap: claimed
                      ? null
                      : () => perform(
                          context,
                          () => ref
                              .read(loungeProvider.notifier)
                              .claimWelcomePack(),
                          success: 'Newcomer items added to your local bag',
                        ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  ),
);
