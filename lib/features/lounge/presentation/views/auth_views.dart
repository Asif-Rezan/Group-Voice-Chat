import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';

class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});
  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  bool accepted = true;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: GoldBackdrop(
      height: 210,
      subtle: true,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => context.push('/chat/Contact%20us'),
                        child: const Text(
                          "Can't log in?  Contact us ›",
                          style: TextStyle(color: ink, fontSize: 12),
                        ),
                      ),
                    ),
                    SizedBox(height: constraints.maxHeight * .10),
                    const Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: -28,
                          top: -12,
                          child: Text('🪐', style: TextStyle(fontSize: 23)),
                        ),
                        Positioned(
                          right: -12,
                          top: 30,
                          child: Text('✨', style: TextStyle(fontSize: 21)),
                        ),
                        Text(
                          'YoSo',
                          style: TextStyle(
                            fontSize: 94,
                            height: 1.15,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFF5B929),
                            fontStyle: FontStyle.italic,
                            letterSpacing: -9,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: -15,
                          child: Text(
                            '〰',
                            style: TextStyle(color: orange, fontSize: 26),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 33),
                    const Text(
                      'WELCOME TO YOSO',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF514B40),
                      ),
                    ),
                    SizedBox(height: constraints.maxHeight * .14),
                    GoldButton(
                      label: 'Sign in with Google',
                      icon: Icons.g_mobiledata_rounded,
                      onTap: accepted ? () => _googleDemo(context) : null,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFEDEDED),
                          foregroundColor: ink,
                        ),
                        onPressed: accepted
                            ? () => context.push('/account-login')
                            : null,
                        icon: const Icon(Icons.account_circle),
                        label: const Text('YoSo Account Login'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Local preview · No Google account is connected',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    SizedBox(height: constraints.maxHeight * .13),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Checkbox(
                          value: accepted,
                          activeColor: gold,
                          shape: const CircleBorder(),
                          onChanged: (v) => setState(() => accepted = v!),
                        ),
                        Flexible(
                          child: Column(
                            children: [
                              const Text(
                                'By logging in you agree to our',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11,
                                ),
                              ),
                              Wrap(
                                alignment: WrapAlignment.center,
                                children: [
                                  TextButton(
                                    onPressed: () =>
                                        context.push('/info/Privacy%20Policy'),
                                    child: const Text(
                                      'Privacy Policy',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => context.push(
                                      '/info/Terms%20of%20Service',
                                    ),
                                    child: const Text(
                                      '& Terms of Service',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                ],
                              ),
                            ],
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
    ),
  );
  Future<void> _googleDemo(BuildContext context) async {
    final proceed = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.g_mobiledata, size: 48, color: orange),
            const Text(
              'Continue to YoSo',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'This preview uses a local profile. It does not access Google or ask for your credentials.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            GoldButton(
              label: 'Continue with local profile',
              onTap: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || proceed != true) return;
    final user = ref.read(loungeProvider).requireValue.user;
    if (user.registered) {
      await perform(
        context,
        () => ref.read(loungeProvider.notifier).signIn(user),
      );
    } else {
      context.push('/signup');
    }
  }
}

class SignupView extends ConsumerStatefulWidget {
  const SignupView({super.key});
  @override
  ConsumerState<SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends ConsumerState<SignupView> {
  final name = TextEditingController();
  final invite = TextEditingController();
  String gender = 'Male', country = '', birthday = '1998-03-07', avatar = '🧑';
  bool saving = false;
  @override
  void dispose() {
    name.dispose();
    invite.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: GoldBackdrop(
      height: 380,
      subtle: true,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 6, 28, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () async {
                            final result = await chooseAvatar(context);
                            if (result != null) setState(() => avatar = result);
                          },
                          child: Avatar(avatar, size: 94, round: true),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 42),
                    _label('Gender'),
                    Row(
                      children: [
                        for (final g in ['Male', 'Female'])
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: g == 'Male' ? 12 : 0,
                              ),
                              child: ChoiceChip(
                                showCheckmark: false,
                                selected: gender == g,
                                selectedColor: g == 'Male'
                                    ? const Color(0xFF6AABF5)
                                    : const Color(0xFFFF93BE),
                                backgroundColor: const Color(0xFFF1F1F1),
                                side: BorderSide.none,
                                shape: const StadiumBorder(),
                                label: SizedBox(
                                  width: double.infinity,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        g == 'Male' ? Icons.male : Icons.female,
                                        color: gender == g
                                            ? Colors.white
                                            : Colors.pinkAccent,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        g,
                                        style: TextStyle(
                                          color: gender == g
                                              ? Colors.white
                                              : ink,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                onSelected: (_) => setState(() => gender = g),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _label('Nick name'),
                    TextField(
                      controller: name,
                      maxLength: 24,
                      decoration: _field(
                        'Enter your nickname',
                      ).copyWith(counterText: ''),
                    ),
                    const SizedBox(height: 16),
                    _label('Birthday'),
                    _picker(birthday, () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.parse(birthday),
                        firstDate: DateTime(1920),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        setState(
                          () => birthday = date.toIso8601String().substring(
                            0,
                            10,
                          ),
                        );
                      }
                    }),
                    const SizedBox(height: 16),
                    _label('countries/region'),
                    _picker(
                      country.isEmpty
                          ? 'Please select your country'
                          : '🇧🇩  $country',
                      () async {
                        final selected = await Navigator.push<String>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CountryView(),
                          ),
                        );
                        if (selected != null) {
                          setState(() => country = selected);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    _label('Invite Code'),
                    TextField(
                      controller: invite,
                      decoration: _field('Please enter text (optional)'),
                    ),
                    SizedBox(height: (c.maxHeight - 690).clamp(28, 180)),
                    GoldButton(
                      label: saving ? 'Saving…' : 'Login',
                      onTap: saving
                          ? null
                          : () async {
                              if (name.text.trim().isEmpty || country.isEmpty) {
                                toast(
                                  context,
                                  'Enter a nickname and choose your country.',
                                );
                                return;
                              }
                              setState(() => saving = true);
                              final ok = await perform(
                                context,
                                () => ref
                                    .read(loungeProvider.notifier)
                                    .signIn(
                                      UserProfile(
                                        name: name.text.trim(),
                                        country: country,
                                        birthday: birthday,
                                        gender: gender,
                                        avatar: avatar,
                                      ),
                                    ),
                              );
                              if (mounted) {
                                setState(() => saving = false);
                                if (ok && context.mounted) context.go('/');
                              }
                            },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    ),
  );
  InputDecoration _field(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: const Color(0xFFF1F1F1),
    contentPadding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
    border: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(30)),
      borderSide: BorderSide.none,
    ),
  );
  Widget _picker(String text, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(30),
    child: Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 25),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F1F1),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          const Icon(Icons.arrow_drop_down, color: Colors.grey),
        ],
      ),
    ),
  );
}

Future<String?> chooseAvatar(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Wrap(
          spacing: 18,
          runSpacing: 18,
          children: [
            for (final emoji in [
              '🧑',
              '👩',
              '👨',
              '👸',
              '🤴',
              '🦋',
              '🌸',
              '🎧',
              '🦁',
              '🐼',
              '🌙',
              '👑',
            ])
              GestureDetector(
                onTap: () => Navigator.pop(context, emoji),
                child: Avatar(emoji, round: true),
              ),
          ],
        ),
      ),
    );

class CountryView extends StatefulWidget {
  const CountryView({super.key});
  @override
  State<CountryView> createState() => _CountryViewState();
}

class _CountryViewState extends State<CountryView> {
  String query = '';
  static const countries = [
    ('🇸🇦', 'KSA', '+966'),
    ('🇪🇬', 'Egypt', '+20'),
    ('🇩🇿', 'Algeria', '+213'),
    ('🇯🇴', 'Jordan', '+962'),
    ('🇵🇰', 'Pakistan', '+92'),
    ('🇲🇦', 'Morocco', '+212'),
    ('🇧🇩', 'Bangladesh', '+880'),
    ('🇹🇷', 'Turkey', '+90'),
    ('🇮🇶', 'Iraq', '+964'),
    ('🇹🇼', 'Taiwan', '+886'),
    ('🇬🇭', 'Ghana', '+233'),
    ('🇳🇬', 'Nigeria', '+234'),
    ('🇲🇾', 'Malaysia', '+60'),
    ('🇳🇵', 'Nepal', '+977'),
    ('🇳🇱', 'Netherlands', '+31'),
    ('🇮🇳', 'India', '+91'),
    ('🇺🇸', 'United States', '+1'),
  ];
  @override
  Widget build(BuildContext context) => LoungeScaffold(
    title: 'Country/Region',
    golden: true,
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(18),
          child: TextField(
            onChanged: (v) => setState(() => query = v.toLowerCase()),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Enter the area code',
              filled: true,
              fillColor: Color(0xFFF5E4CB),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(22)),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              for (final c in countries.where(
                (c) => '${c.$2} ${c.$3}'.toLowerCase().contains(query),
              ))
                ListTile(
                  leading: Text(c.$1, style: const TextStyle(fontSize: 24)),
                  title: Text(c.$2),
                  trailing: Text(c.$3),
                  onTap: () => Navigator.pop(context, c.$2),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class AccountLoginView extends ConsumerStatefulWidget {
  const AccountLoginView({super.key});
  @override
  ConsumerState<AccountLoginView> createState() => _AccountLoginViewState();
}

class _AccountLoginViewState extends ConsumerState<AccountLoginView> {
  final id = TextEditingController();
  @override
  void dispose() {
    id.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LoungeScaffold(
    title: 'Account login',
    body: Container(
      color: const Color(0xFFF3F3F3),
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          TextField(
            controller: id,
            decoration: const InputDecoration(
              hintText: 'Enter local user ID',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(30)),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Local preview uses your saved profile. No password is required or stored.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 52),
          GoldButton(
            label: 'Login',
            onTap: () async {
              final user = ref.read(loungeProvider).requireValue.user;
              if (!user.registered) {
                context.push('/signup');
                return;
              }
              if (id.text.trim() != user.id) {
                toast(context, 'Enter your saved local ID: ${user.id}');
                return;
              }
              final ok = await perform(
                context,
                () => ref.read(loungeProvider.notifier).signIn(user),
              );
              if (context.mounted && ok) context.go('/');
            },
          ),
          TextButton(
            onPressed: () => context.push('/signup'),
            child: const Text('Create a local profile'),
          ),
        ],
      ),
    ),
  );
}
