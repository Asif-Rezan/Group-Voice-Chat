import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/royal_ui.dart';
import '../../domain/models.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';

class RoyalStoreView extends ConsumerStatefulWidget {
  const RoyalStoreView({this.dressUp = false, super.key});
  final bool dressUp;
  @override
  ConsumerState<RoyalStoreView> createState() => _RoyalStoreViewState();
}

class _RoyalStoreViewState extends ConsumerState<RoyalStoreView> {
  int category = 0;
  String? selected;
  bool busy = false;
  static const categories = [
    'Frames',
    'Entries',
    'Bubbles',
    'Themes',
    'Relationship',
  ];
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue;
    final kind = ['Frame', 'Cars', 'Bubble', 'Theme', 'Relationship'][category];
    final items = shopItems
        .where(
          (p) =>
              p.category == kind &&
              (!widget.dressUp || s.inventory.contains(p.id)) &&
              (kind != 'Frame' || p.id.startsWith('ref-frame-')),
        )
        .toList();
    final current =
        items.where((p) => p.id == selected).firstOrNull ?? items.firstOrNull;
    return Theme(
      data: Theme.of(context).copyWith(
        scaffoldBackgroundColor: const Color(0xFF100D20),
        colorScheme: const ColorScheme.dark(primary: Color(0xFFAE68F9)),
      ),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          title: Text(
            widget.dressUp ? 'My collection' : categories[category],
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          actions: [
            PopupMenuButton<int>(
              tooltip: 'Shop category',
              icon: const Icon(Icons.more_horiz),
              onSelected: (i) => setState(() {
                category = i;
                selected = null;
              }),
              itemBuilder: (context) => [
                for (var i = 0; i < categories.length; i++)
                  PopupMenuItem(value: i, child: Text(categories[i])),
              ],
            ),
            IconButton(
              tooltip: widget.dressUp ? 'Mall' : 'My collection',
              onPressed: () =>
                  context.push(widget.dressUp ? '/store' : '/dress-up'),
              icon: Icon(
                widget.dressUp ? Icons.storefront : Icons.inventory_2_outlined,
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: items.isEmpty
                  ? const Center(
                      child: Text(
                        'Your collection is empty',
                        style: TextStyle(color: Colors.white60),
                      ),
                    )
                  : GridView.builder(
                      padding: EdgeInsets.fromLTRB(
                        8,
                        MediaQuery.paddingOf(context).top + 4,
                        8,
                        16,
                      ),
                      itemCount: items.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: .83,
                          ),
                      itemBuilder: (context, i) {
                        final item = items[i];
                        return GestureDetector(
                          onTap: () => setState(() => selected = item.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(17),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF352168), Color(0xFF171020)],
                              ),
                              border: Border.all(
                                color: current?.id == item.id
                                    ? const Color(0xFF5CCDF8)
                                    : const Color(0xFF4B3E60),
                                width: current?.id == item.id ? 2 : 1,
                              ),
                              boxShadow: current?.id == item.id
                                  ? const [
                                      BoxShadow(
                                        color: Color(0x5548BCFF),
                                        blurRadius: 7,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 7,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0x557E378F),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          s.inventory.contains(item.id)
                                              ? 'Owned'
                                              : '∞',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Color(0xFFF0A2D8),
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      InkWell(
                                        onTap: () => _preview(context, item),
                                        child: const CircleAvatar(
                                          radius: 15,
                                          backgroundColor: Color(0xFF594585),
                                          child: Icon(
                                            Icons.play_arrow,
                                            size: 17,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Center(
                                    child: item.id.startsWith('ref-frame-')
                                        ? AnimatedFrame(
                                            index: int.parse(
                                              item.id.split('-').last,
                                            ),
                                            size: 122,
                                            animate: current?.id == item.id,
                                          )
                                        : Text(
                                            item.emoji,
                                            style: const TextStyle(
                                              fontSize: 70,
                                            ),
                                          ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Text(
                                    item.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  child: Text(
                                    '🪙 ${item.price}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFFFDB79),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF3820A0), Color(0xFF24105A)],
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => context.push('/wallet'),
                    child: Text(
                      '🪙 ${s.balance}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFFE081),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 136,
                  child: RoyalAction(
                    purple: true,
                    label: busy
                        ? 'Please wait…'
                        : current == null
                        ? 'Purchase'
                        : s.equipped[current.category] == current.id
                        ? 'Equipped ✓'
                        : s.inventory.contains(current.id)
                        ? 'Wear'
                        : 'Purchase',
                    onTap: busy || current == null
                        ? null
                        : () => _purchase(current, s),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _purchase(ShopItem item, LoungeState s) async {
    setState(() => busy = true);
    await perform(
      context,
      () => s.inventory.contains(item.id)
          ? ref.read(loungeProvider.notifier).equip(item)
          : ref.read(loungeProvider.notifier).buy(item),
      success: s.inventory.contains(item.id)
          ? '${item.name} equipped'
          : 'Added to your collection',
    );
    if (mounted) setState(() => busy = false);
  }

  void _preview(BuildContext context, ShopItem item) => showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: const Color(0xFF21102F),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFECA7D0), width: 3),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                tooltip: 'Close preview',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
            if (item.id.startsWith('ref-frame-'))
              AnimatedFrame(
                index: int.parse(item.id.split('-').last),
                size: 230,
                child: const ColoredBox(
                  color: Color(0xFF514657),
                  child: Icon(Icons.person, color: Colors.white, size: 90),
                ),
              )
            else
              SizedBox(
                height: 230,
                child: Center(
                  child: Text(
                    item.emoji,
                    style: const TextStyle(fontSize: 110),
                  ),
                ),
              ),
            const SizedBox(height: 24),
            Text(
              item.name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text('🪙 ${item.price}', style: const TextStyle(color: royalGold)),
          ],
        ),
      ),
    ),
  );
}

class RoyalMembershipView extends ConsumerStatefulWidget {
  const RoyalMembershipView({required this.type, super.key});
  final String type;
  @override
  ConsumerState<RoyalMembershipView> createState() =>
      _RoyalMembershipViewState();
}

class _RoyalMembershipViewState extends ConsumerState<RoyalMembershipView> {
  int tier = 1;
  bool busy = false;
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue;
    final colors = [
      const Color(0xFF523944),
      const Color(0xFF3F2E51),
      const Color(0xFF542B23),
      const Color(0xFF35254F),
      const Color(0xFF4A381C),
      const Color(0xFF1A3714),
      const Color(0xFF2E3050),
      const Color(0xFF4C2B2E),
    ];
    final color = colors[tier - 1];
    return Scaffold(
      backgroundColor: color,
      appBar: AppBar(
        backgroundColor: color,
        foregroundColor: Colors.white,
        toolbarHeight: 44,
        title: Text(widget.type),
        actions: [
          TextButton(
            onPressed: () => context.push('/dress-up'),
            child: const Text(
              'My privileges',
              style: TextStyle(color: royalGold),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          SizedBox(
            height: 40,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 1; i <= 8; i++)
                    InkWell(
                      onTap: () => setState(() => tier = i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Text(
                          '${widget.type} $i',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: tier == i
                                ? const Color(0xFFEEC983)
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: MediaQuery.sizeOf(context).width * 310 / 368,
            child: ReferenceMotion(
              key: ValueKey(tier),
              name: 'svip_stage_$tier',
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              '❧   Identification   ❧',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 21,
                color: Color(0xFFF9E5AF),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            '${tier == 1 ? 8 : 9} previews',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFBBA778), fontSize: 12),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(10),
            itemCount: tier == 1 ? 8 : 9,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 9,
              mainAxisSpacing: 12,
              childAspectRatio: .83,
            ),
            itemBuilder: (context, i) => InkWell(
              key: ValueKey('privilege-$i'),
              onTap: () => showDialog<void>(
                context: context,
                builder: (context) => Dialog(
                  backgroundColor: color,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (i == 4 && tier == 6)
                          SizedBox(
                            height: 240,
                            width: 240,
                            child: GiftEffectPlayer(
                              asset: 'assets/supplied/effects/svip_mic_6.mp4',
                              loop: true,
                              showClose: false,
                              onFinished: () {},
                            ),
                          )
                        else
                          ReferenceGridSprite(
                            atlas:
                                'svip_benefits_${tier == 6
                                    ? 6
                                    : tier == 8
                                    ? 8
                                    : 1}_hd',
                            index: i,
                            columns: 3,
                            rows: 3,
                            size: 240,
                          ),
                        Text(
                          '${widget.type}$tier · ${['Avatar frame', 'Chat bubble', 'Entry effect', 'Profile card', 'Microphone effect', 'Badge', 'Identity', 'Medal', 'Special gift'][i]}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              child: ReferenceSvipTile(tier: tier, index: i, color: color),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              'Preview benefits use local coins. No payment or recurring subscription is created.',
              style: TextStyle(color: Colors.white60, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.all(12),
          color: const Color(0xFF39362B),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Preview coins: ${tier * 10000}\nMy wallet: ${s.balance}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFE4D3A5),
                  ),
                ),
              ),
              RoyalAction(
                label: busy
                    ? '…'
                    : s.activityData[widget.type] == '$tier'
                    ? 'Active ✓'
                    : 'Activate',
                onTap: busy
                    ? null
                    : () async {
                        setState(() => busy = true);
                        await perform(
                          context,
                          () => ref
                              .read(loungeProvider.notifier)
                              .subscribe(widget.type, tier),
                        );
                        if (mounted) setState(() => busy = false);
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
