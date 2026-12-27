import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/royal_ui.dart';
import '../../data/firebase/community_directory.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';

class RoyalRelationView extends ConsumerStatefulWidget {
  const RoyalRelationView({super.key});
  @override
  ConsumerState<RoyalRelationView> createState() => _RoyalRelationViewState();
}

class _RoyalRelationViewState extends ConsumerState<RoyalRelationView> {
  int tab = 0, level = 1;
  static const tabs = ['CP', 'Best Friend', 'Sister', 'Brother'];
  @override
  Widget build(BuildContext context) {
    ref.watch(peopleListProvider);
    final s = ref.watch(loungeProvider).requireValue;
    final color = [
      const Color(0xFFF2419E),
      const Color(0xFF159CDC),
      const Color(0xFFF43ABA),
      const Color(0xFFECA039),
    ][tab];
    final rawPartner = tab == 0
        ? s.activityData['CP']
        : s.activityData['relation.${tabs[tab]}'];
    final partner = rawPartner == null || rawPartner.isEmpty
        ? null
        : rawPartner;
    final cp = tab == 0;
    return ReferenceViewport(
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 50,
          backgroundColor: royalPaper,
          title: const Text(
            'Intimate Space',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: 692,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: (tab == 0 || tab == 3)
                        ? ReferenceMotion(
                            key: ValueKey(tab),
                            name: 'relation_$tab',
                          )
                        : SuppliedArt('relation_$tab', fit: BoxFit.fill),
                  ),
                  Positioned(
                    top: 9,
                    left: 10,
                    right: 10,
                    height: 38,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDF4FC),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          for (var i = 0; i < 4; i++)
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() {
                                  tab = i;
                                  level = 1;
                                }),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 230),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: tab == i
                                        ? color
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    tabs[i],
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: tab == i
                                          ? Colors.white
                                          : const Color(0xFF765166),
                                      fontWeight: tab == i
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: cp ? 316 : 307,
                    left: 94,
                    width: 59,
                    height: 59,
                    child: CircleAvatar(
                      backgroundColor: const Color(0xFF967568),
                      foregroundColor: Colors.white,
                      child: s.user.avatar == '🧑'
                          ? Text(
                              s.user.name.characters.first.toUpperCase(),
                              style: const TextStyle(fontSize: 35),
                            )
                          : Avatar(s.user.avatar, size: 57, round: true),
                    ),
                  ),
                  Positioned(
                    top: cp ? 316 : 307,
                    left: 215,
                    width: 59,
                    height: 59,
                    child: GestureDetector(
                      onTap: () =>
                          tab == 0 ? context.push('/cp-manage') : _bind(),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color.withValues(alpha: .15),
                          border: Border.all(color: Colors.white70, width: 2),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          partner?.characters.first ?? '+',
                          style: const TextStyle(
                            fontSize: 33,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: cp ? 397 : 389,
                    left: 81,
                    right: 77,
                    height: 27,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(
                          colors: [
                            color.withValues(alpha: .25),
                            color.withValues(alpha: .85),
                            color.withValues(alpha: .25),
                          ],
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            s.user.id,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            partner ?? '?',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: cp ? 439 : 421,
                    left: 109,
                    width: 151,
                    height: 40,
                    child: GestureDetector(
                      key: const ValueKey('relation-bind'),
                      onTap: () =>
                          tab == 0 ? context.push('/cp-manage') : _bind(),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(23),
                          border: Border.all(
                            color: const Color(0xFFFFE6A4),
                            width: 2,
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color.lerp(color, Colors.white, .25)!,
                              color,
                              Color.lerp(color, Colors.black, .18)!,
                            ],
                          ),
                        ),
                        child: Text(
                          partner == null ? 'Bind Now' : 'Manage relation',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (!cp)
                    const Positioned(
                      top: 489,
                      left: 100,
                      right: 100,
                      height: 28,
                      child: Center(
                        child: Text(
                          'Level',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                color: Color(0xFF876129),
                                blurRadius: 2,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: cp ? 512 : 575,
                    left: 8,
                    right: 8,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          tooltip: 'Previous level',
                          onPressed: level == 1
                              ? null
                              : () => setState(() => level--),
                          icon: const Icon(
                            Icons.chevron_left,
                            color: Colors.white38,
                          ),
                        ),
                        const Icon(Icons.lock, color: Colors.white, size: 28),
                        IconButton(
                          tooltip: 'Next level',
                          onPressed: level == 10
                              ? null
                              : () => setState(() => level++),
                          icon: const Icon(
                            Icons.chevron_right,
                            color: Colors.white38,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: cp ? 594 : 656,
                    left: 164,
                    width: 40,
                    height: 18,
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        'Lv $level',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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

  Future<void> _bind() async {
    final people = ref.read(peopleListProvider);
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          const ListTile(title: Text('Choose a friend')),
          for (final p in people)
            ListTile(
              leading: Avatar(p.avatar, size: 40, round: true),
              title: Text(p.name),
              onTap: () => Navigator.pop(context, p.name),
            ),
        ],
      ),
    );
    if (selected != null && mounted) {
      await perform(
        context,
        () => ref
            .read(loungeProvider.notifier)
            .saveActivity('relation.${tabs[tab]}', selected),
        success: 'Relation preview saved',
      );
    }
  }
}
