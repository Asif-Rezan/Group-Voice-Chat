import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';

class WalletView extends ConsumerStatefulWidget {
  const WalletView({super.key});
  @override
  ConsumerState<WalletView> createState() => _WalletViewState();
}

class _WalletViewState extends ConsumerState<WalletView> {
  int selected = 0;
  bool adding = false;
  static const packages = [
    (100000, '\$0.99'),
    (500000, '\$4.99'),
    (1000000, '\$9.99'),
    (3000000, '\$29.99'),
    (5000000, '\$49.99'),
    (10000000, '\$99.99'),
  ];
  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(loungeProvider).requireValue.balance;
    return LoungeScaffold(
      title: 'Wallet',
      golden: true,
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            height: 192,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF9E598),
                  Color(0xFFC98816),
                  Color(0xFFAC5900),
                ],
              ),
              border: Border.all(color: const Color(0xFFFFEBAA), width: 2),
            ),
            child: Stack(
              children: [
                const Positioned(
                  right: 16,
                  top: 30,
                  child: Opacity(
                    opacity: .1,
                    child: Text(
                      'YoSo',
                      style: TextStyle(
                        fontSize: 78,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'My Balance',
                              style: TextStyle(
                                fontSize: 27,
                                color: Color(0xFF4C2E00),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0x66FFF3C8),
                              foregroundColor: ink,
                              minimumSize: const Size(45, 26),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            onPressed: () => context.push('/transactions'),
                            child: const Text(
                              'Bill',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '$balance',
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const Text('🪙', style: TextStyle(fontSize: 33)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          LayoutBuilder(
            builder: (context, c) => Wrap(
              spacing: 9,
              runSpacing: 10,
              children: [
                for (var i = 0; i < packages.length; i++)
                  GestureDetector(
                    onTap: () => setState(() => selected = i),
                    child: Container(
                      width: (c.maxWidth - 18) / 3,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: selected == i
                              ? const Color(0xFFF8B832)
                              : const Color(0xFFF6E9C5),
                          width: 3,
                        ),
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),
                          const Text('🪙', style: TextStyle(fontSize: 21)),
                          const SizedBox(height: 5),
                          FittedBox(
                            child: Text(
                              '${packages[i].$1}',
                              style: const TextStyle(
                                fontSize: 20,
                                color: Color(0xFF654117),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(8),
                            color: selected == i
                                ? const Color(0xFFFDBF24)
                                : const Color(0xFFFBEAC0),
                            child: Text(
                              packages[i].$2,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: ink, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Demo wallet · Package prices are visual references only. No charge or payment is made.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.5),
          ),
          const SizedBox(height: 36),
          GoldButton(
            label: adding ? 'Adding…' : 'Add Demo Coins',
            onTap: adding
                ? null
                : () async {
                    setState(() => adding = true);
                    await perform(
                      context,
                      () => ref
                          .read(loungeProvider.notifier)
                          .addDemoCoins(packages[selected].$1),
                      success: 'Demo coins added. No payment was made.',
                    );
                    if (mounted) setState(() => adding = false);
                  },
          ),
          TextButton(
            onPressed: () => context.push('/chat/Contact%20us'),
            child: const Text('Or contact us', style: TextStyle(color: ink)),
          ),
        ],
      ),
    );
  }
}

class TransactionsView extends ConsumerWidget {
  const TransactionsView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(loungeProvider).requireValue.transactions;
    return LoungeScaffold(
      title: 'Bill',
      body: transactions.isEmpty
          ? const EmptyState(label: 'No transactions yet')
          : ListView.separated(
              itemCount: transactions.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final t = transactions[i];
                return ListTile(
                  leading: Text(
                    t.amount > 0 ? '🪙' : '🎁',
                    style: const TextStyle(fontSize: 28),
                  ),
                  title: Text(t.label, style: const TextStyle(fontSize: 14)),
                  subtitle: Text(
                    t.time.toLocal().toString().substring(0, 16),
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: Text(
                    '${t.amount > 0 ? '+' : ''}${t.amount}',
                    style: TextStyle(
                      color: t.amount > 0 ? Colors.green : orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class StoreView extends ConsumerStatefulWidget {
  const StoreView({this.dressUp = false, super.key});
  final bool dressUp;
  @override
  ConsumerState<StoreView> createState() => _StoreViewState();
}

class _StoreViewState extends ConsumerState<StoreView> {
  int category = 0;
  String? selected;
  bool buying = false;
  static const categories = [
    ('🏎️', 'Cars'),
    ('🤍', 'Frame'),
    ('💞', 'Relationship'),
    ('🌌', 'Theme'),
    ('☁️', 'Bubble'),
    ('💎', 'Room Capacity'),
  ];
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue;
    final items = shopItems
        .where(
          (p) =>
              p.category == categories[category].$2 &&
              (!widget.dressUp || s.inventory.contains(p.id)),
        )
        .toList();
    final current =
        items.where((p) => p.id == selected).firstOrNull ?? items.firstOrNull;
    return LoungeScaffold(
      title: widget.dressUp ? 'Dress-up' : 'Store',
      actions: [
        IconButton(
          tooltip: widget.dressUp ? 'Open store' : 'Dress-up bag',
          onPressed: () =>
              context.push(widget.dressUp ? '/store' : '/dress-up'),
          icon: Icon(
            widget.dressUp ? Icons.storefront : Icons.backpack,
            color: const Color(0xFFBA58E7),
          ),
        ),
      ],
      body: Container(
        color: const Color(0xFFF3F3F3),
        child: Column(
          children: [
            SizedBox(
              height: 85,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(14),
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () => setState(() {
                    category = i;
                    selected = null;
                  }),
                  child: Container(
                    width: 54,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: category == i ? gold : const Color(0xFF999999),
                        width: 2,
                      ),
                      gradient: LinearGradient(
                        colors: category == i
                            ? const [Color(0xFF9E0000), Color(0xFF562828)]
                            : const [Color(0xFF4A4A4A), Color(0xFF8B8B8B)],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          categories[i].$1,
                          style: const TextStyle(fontSize: 22),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          categories[i].$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'serif',
                            color: Colors.white,
                            fontSize: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? EmptyState(
                      label:
                          'Your ${categories[category].$2.toLowerCase()} collection is empty',
                      action: widget.dressUp ? 'Visit store' : null,
                      onTap: () => context.push('/store'),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 18),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: .92,
                          ),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final item = items[i];
                        final equipped = s.equipped[item.category] == item.id;
                        return GestureDetector(
                          onTap: () => setState(() => selected = item.id),
                          child: Container(
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: current?.id == item.id
                                    ? const Color(0xFFF0BD35)
                                    : const Color(0xFFB5A06F),
                                width: current?.id == item.id ? 3 : 1,
                              ),
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.white, cream],
                              ),
                            ),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 5,
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        equipped
                                            ? '✓ Equipped'
                                            : s.inventory.contains(item.id)
                                            ? 'Owned'
                                            : '◷ Permanent',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 10,
                                        ),
                                      ),
                                      const Spacer(),
                                      const Icon(
                                        Icons.play_circle_fill,
                                        color: Colors.grey,
                                        size: 15,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      item.emoji,
                                      style: const TextStyle(fontSize: 58),
                                    ),
                                  ),
                                ),
                                Text(
                                  item.name,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF8A6B37),
                                  ),
                                ),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  color: const Color(0xFFFFEDBD),
                                  child: Text(
                                    '🪙 ${item.price}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      color: Color(0xFFEC713B),
                                      fontWeight: FontWeight.w800,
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
      ),
      bottom: current == null
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF640E1B), Color(0xFF34091B)],
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${current.price} 🪙\n${s.balance} available',
                      style: const TextStyle(color: gold, fontSize: 12),
                    ),
                  ),
                  SizedBox(
                    width: 146,
                    child: GoldButton(
                      height: 38,
                      label: buying
                          ? '…'
                          : s.inventory.contains(current.id)
                          ? s.equipped[current.category] == current.id
                                ? 'Equipped ✓'
                                : 'Wear'
                          : 'Buy',
                      onTap: buying
                          ? null
                          : () async {
                              setState(() => buying = true);
                              if (s.inventory.contains(current.id)) {
                                await perform(
                                  context,
                                  () => ref
                                      .read(loungeProvider.notifier)
                                      .equip(current),
                                  success: '${current.name} equipped',
                                );
                              } else {
                                await perform(
                                  context,
                                  () => ref
                                      .read(loungeProvider.notifier)
                                      .buy(current),
                                  success: 'Added to your dress-up bag',
                                );
                              }
                              if (mounted) setState(() => buying = false);
                            },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
