import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/royal_ui.dart';
import '../../../../core/firebase/firebase_runtime.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';

class RoyalWalletView extends ConsumerStatefulWidget {
  const RoyalWalletView({super.key});
  @override
  ConsumerState<RoyalWalletView> createState() => _RoyalWalletViewState();
}

class _RoyalWalletViewState extends ConsumerState<RoyalWalletView> {
  int tab = 0, selected = 0, diamondTab = 1;
  bool busy = false;
  final amount = TextEditingController();
  static const packages = [(25000, '1 \$'), (50000, '2 \$'), (250000, '10 \$')];
  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  int withdrawalTab = 0;
  bool sellerProcess = false;
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue;
    final diamonds =
        int.tryParse(s.activityData['wallet.diamonds'] ?? '0') ?? 0;
    return ReferenceViewport(
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/generated/wallet_reference.png',
                fit: BoxFit.fill,
              ),
            ),
            SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 20),
                children: [
                  SizedBox(
                    height: 68,
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Back',
                          onPressed: () => context.pop(),
                          icon: const Icon(Icons.chevron_left),
                        ),
                        const Expanded(
                          child: Text(
                            'Recharge coins',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF614323),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _topSellers,
                          child: const Text(
                            'Top',
                            style: TextStyle(color: Color(0xFF6D4C21)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _switch(
                    ['My Coins', 'Diamond'],
                    tab,
                    (i) => setState(() => tab = i),
                  ),
                  const SizedBox(height: 12),
                  ReferencePanel(
                    padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                tab == 0 ? 'My Coins' : 'Diamond',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 32,
                              child: OutlinedButton(
                                onPressed: () => context.push('/transactions'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF614323),
                                  side: const BorderSide(
                                    color: Color(0xFFDFC59B),
                                  ),
                                  backgroundColor: const Color(0xFFFFEDD4),
                                ),
                                child: const Text(
                                  'Record ›',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Text(
                              tab == 0 ? '🪙' : '💎',
                              style: const TextStyle(fontSize: 35),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${tab == 0 ? s.balance : diamonds}',
                              style: const TextStyle(
                                fontSize: 35,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 62,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            tab == 0 ? 'Recharge' : 'Recharge using',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Text(
                          '──── ◆ ────',
                          style: TextStyle(fontSize: 12, color: royalGold),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Refresh balance',
                          onPressed: () => perform(
                            context,
                            () => ref.read(loungeProvider.notifier).refresh(),
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: royalGreen,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(32, 32),
                          ),
                          icon: const Icon(Icons.sync, size: 20),
                        ),
                      ],
                    ),
                  ),
                  if (tab == 0) ...[
                    ReferencePanel(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: InkWell(
                        onTap: _topSellers,
                        child: const Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: royalGreen,
                              child: Icon(
                                Icons.account_balance_wallet,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Seller',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'bKash · Nagad · Bank transfer',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF9B8B7A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ReferencePanel(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        children: [
                          const Padding(
                            padding: EdgeInsets.all(8),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.payments_outlined,
                                  color: Color(0xFF1C7DB4),
                                  size: 30,
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    'Google Pay',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.check_circle,
                                  color: royalGreen,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              '────────── ◆ ──────────',
                              style: TextStyle(color: royalGold, fontSize: 12),
                            ),
                          ),
                          Row(
                            children: [
                              for (var i = 0; i < packages.length; i++)
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _package(i),
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 3,
                                      ),
                                      padding: const EdgeInsets.all(5),
                                      height: 126,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF9F8),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: selected == i
                                              ? royalGreen
                                              : const Color(0xFFE0C5A1),
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            '🪙',
                                            style: TextStyle(fontSize: 28),
                                          ),
                                          Text(
                                            '${packages[i].$1}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          Container(
                                            alignment: Alignment.center,
                                            width: double.infinity,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              color: royalGreen,
                                              borderRadius:
                                                  BorderRadius.circular(18),
                                            ),
                                            child: Text(
                                              packages[i].$2,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Seller',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ReferencePanel(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        minTileHeight: 40,
                        leading: const CircleAvatar(
                          backgroundColor: royalGreen,
                          child: Icon(Icons.support_agent, color: Colors.white),
                        ),
                        title: const Text(
                          'Coin seller support',
                          style: TextStyle(fontSize: 13),
                        ),
                        subtitle: const Text(
                          'Contact the app team',
                          style: TextStyle(fontSize: 11),
                        ),
                        trailing: const Icon(
                          Icons.chat_bubble,
                          color: royalGreen,
                        ),
                        onTap: () => context.push('/chat/Contact%20us'),
                      ),
                    ),
                  ] else ...[
                    _switch(
                      ['Withdrawal', 'Exchange'],
                      diamondTab,
                      (i) => setState(() => diamondTab = i),
                    ),
                    const SizedBox(height: 18),
                    if (diamondTab == 0) ...[
                      _switch(
                        ['Withdraw', 'Payment Methods', 'History'],
                        withdrawalTab,
                        (i) => setState(() => withdrawalTab = i),
                      ),
                      const SizedBox(height: 16),
                      if (withdrawalTab == 1)
                        ReferencePanel(
                          child: Column(
                            children: [
                              const Text('No payment methods yet'),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () => _status(
                                  'Payment methods require the deferred payment backend.',
                                ),
                                child: const Text('Add payment method'),
                              ),
                            ],
                          ),
                        )
                      else if (withdrawalTab == 2)
                        const ReferencePanel(
                          child: Text('No withdrawal requests yet.'),
                        )
                      else ...[
                        const Text(
                          'Saved Payment Method',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          height: 48,
                          padding: const EdgeInsets.all(12),
                          color: royalPaper,
                          child: const Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Select a saved payment method',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Icon(Icons.arrow_drop_down, color: Colors.grey),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const ReferencePanel(
                          child: Text(
                            'No payment methods yet\nAdd one from the Payment Methods tab.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ],
                    if (diamondTab == 1 || withdrawalTab == 0) ...[
                      const SizedBox(height: 18),
                      Text(
                        diamondTab == 1 ? 'Enter diamonds amount' : 'Amount',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: amount,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: diamondTab == 1
                              ? 'Enter diamonds amount'
                              : 'Enter earned coins',
                          filled: true,
                          fillColor: royalPaper,
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (diamondTab == 0) ...[
                        const Text(
                          'Process With',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _switch(
                          ['✓ Admin', 'Coin Seller'],
                          sellerProcess ? 1 : 0,
                          (i) => setState(() => sellerProcess = i == 1),
                        ),
                        const SizedBox(height: 18),
                      ] else
                        Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Text(
                            'You will receive     🪙 ${((int.tryParse(amount.text) ?? 0) * .5).floor()}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      RoyalAction(
                        label: diamondTab == 1
                            ? '✦  Exchange Now  ✦'
                            : 'Withdraw',
                        onTap: () {
                          final n = int.tryParse(amount.text);
                          if (n == null || n <= 0) {
                            toast(context, 'Enter a valid diamond amount.');
                            return;
                          }
                          if (n > diamonds) {
                            toast(context, 'Not enough diamonds.');
                            return;
                          }
                          _status(
                            diamondTab == 1
                                ? 'Cloud diamond exchange is pending backend deployment.'
                                : 'Withdrawals require the payment backend. No request has been sent.',
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      if (diamondTab == 1)
                        const Text(
                          'Exchange Rate: 1 Diamond = 0.5 Coin',
                          style: TextStyle(color: royalGreen, fontSize: 11),
                        ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _switch(List<String> labels, int selected, ValueChanged<int> change) =>
      Container(
        height: 42,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF5F3),
          border: Border.all(color: const Color(0xFFDFC5A1)),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: GestureDetector(
                  onTap: () => change(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected == i ? royalGreen : Colors.transparent,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: selected == i
                          ? const [
                              BoxShadow(
                                color: Color(0x4400654E),
                                blurRadius: 4,
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: labels.length > 2 ? 11 : 14,
                        fontWeight: FontWeight.w700,
                        color: selected == i
                            ? Colors.white
                            : const Color(0xFF5C4637),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
  Future<void> _package(int i) async {
    setState(() => selected = i);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${packages[i].$1} coins'),
        content: const Text('Preview package. No payment is made.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: busy
                ? null
                : () async {
                    if (cloudBackendActive) {
                      Navigator.pop(context);
                      _status(
                        'Payments are not connected yet. No charge has been made.',
                      );
                      return;
                    }
                    setState(() => busy = true);
                    await perform(
                      context,
                      () => ref
                          .read(loungeProvider.notifier)
                          .addDemoCoins(packages[i].$1),
                      success: 'Preview coins added. No payment was made.',
                    );
                    if (mounted) {
                      setState(() => busy = false);
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
            child: const Text('Add preview coins'),
          ),
        ],
      ),
    );
  }

  void _status(String message) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Wallet'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
  void _topSellers() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => ListTile(
      leading: const Icon(Icons.support_agent, color: royalGreen),
      title: const Text('Coin seller support'),
      subtitle: const Text('No verified sellers are connected yet.'),
      onTap: () {
        Navigator.pop(context);
        this.context.push('/chat/Contact%20us');
      },
    ),
  );
}
