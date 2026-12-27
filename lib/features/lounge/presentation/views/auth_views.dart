import 'package:flutter/material.dart';
import '../../../../core/media/local_photo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../../../../core/widgets/royal_ui.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../auth/presentation/auth_providers.dart';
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
                        onPressed: () => context.push('/feedback'),
                        child: const Text(
                          "Can't log in?  Contact us ›",
                          style: TextStyle(color: ink, fontSize: 12),
                        ),
                      ),
                    ),
                    SizedBox(height: constraints.maxHeight * .10),
                    const BrandLogo(size: 118),
                    const SizedBox(height: 46),
                    const Text(
                      'WELCOME TO YOSO',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF514B40),
                      ),
                    ),
                    SizedBox(height: constraints.maxHeight * .15),
                    GoldButton(
                      label: 'Sign in with Google',
                      foreground: Colors.white,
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
                    SizedBox(height: constraints.maxHeight * .25),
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

  bool birthdayPicked = false;
  @override
  void initState() {
    super.initState();
    final user = ref.read(loungeProvider).value?.user;
    if (user != null) {
      country = user.country;
      avatar = user.avatar;
      if (user.name != 'New friend') name.text = user.name;
    }
  }

  Future<void> _save() async {
    if (name.text.trim().isEmpty || country.isEmpty) {
      toast(context, 'Enter your full name and choose your country.');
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
      if (ok) context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) => ReferenceViewport(
    child: Scaffold(
      backgroundColor: royalPaper,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(15, 30, 15, 30),
          children: [
            const Text(
              'Hi, welcome to Live',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Improve information to match accurate friends~',
              style: TextStyle(fontSize: 14, color: Color(0xFF6F6B71)),
            ),
            const SizedBox(height: 36),
            Row(
              children: [
                const Expanded(
                  child: Text('Profile Photo', style: TextStyle(fontSize: 14)),
                ),
                GestureDetector(
                  onTap: () async {
                    final result = await chooseAvatar(context);
                    if (result != null) setState(() => avatar = result);
                  },
                  child: SizedBox(
                    width: 46,
                    height: 50,
                    child: Stack(
                      children: [
                        avatar == '🧑'
                            ? CircleAvatar(
                                radius: 23,
                                backgroundColor: const Color(0xFF967568),
                                child: Text(
                                  name.text.isEmpty
                                      ? 'U'
                                      : name.text.characters.first
                                            .toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 26,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : Avatar(avatar, size: 46, round: true),
                        const Positioned(
                          right: 0,
                          bottom: 0,
                          child: CircleAvatar(
                            radius: 10,
                            backgroundColor: Color(0xFFFFC82C),
                            child: Icon(
                              Icons.camera_alt_outlined,
                              color: Colors.white,
                              size: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: name,
              maxLength: 24,
              decoration: const InputDecoration(
                labelText: 'Full name',
                counterText: '',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                border: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFEDE6ED)),
                ),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFEDE6ED)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () async {
                final selected = await Navigator.push<String>(
                  context,
                  MaterialPageRoute(builder: (_) => const CountryView()),
                );
                if (selected != null) setState(() => country = selected);
              },
              child: Container(
                height: 62,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                color: const Color(0xFFFCF6FC),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Select country',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF8C818C),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            country.isEmpty ? 'Select country' : country,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down, size: 22),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.parse(birthday),
                  firstDate: DateTime(1920),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    birthday = date.toIso8601String().substring(0, 10);
                    birthdayPicked = true;
                  });
                }
              },
              child: Container(
                height: 65,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                alignment: Alignment.centerLeft,
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFE9E1E9))),
                ),
                child: Text(
                  birthdayPicked
                      ? displayBirthday(birthday)
                      : 'Your date of birth',
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            ),
            const SizedBox(height: 26),
            const Text('Gender', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final g in ['Male', 'Female'])
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: g == 'Male' ? 8 : 0),
                      child: GestureDetector(
                        onTap: () => setState(() => gender = g),
                        child: Container(
                          height: 50,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            gradient: LinearGradient(
                              colors: gender == g
                                  ? (g == 'Male'
                                        ? const [
                                            Color(0xFF36B8E9),
                                            Color(0xFF55D8E7),
                                          ]
                                        : const [
                                            Color(0xFFF99BCC),
                                            Color(0xFFF273B6),
                                          ])
                                  : const [
                                      Color(0xFFF4EDF6),
                                      Color(0xFFF4EDF6),
                                    ],
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                g == 'Male' ? Icons.male : Icons.female,
                                size: 20,
                                color: g == 'Male'
                                    ? const Color(0xFF328ED5)
                                    : const Color(0xFFD65394),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  g,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: gender == g
                                        ? Colors.white
                                        : const Color(0xFF655567),
                                  ),
                                ),
                              ),
                              CircleAvatar(
                                radius: 15,
                                backgroundColor: Colors.white54,
                                child: Icon(
                                  g == 'Male' ? Icons.person : Icons.face_3,
                                  size: 23,
                                  color: g == 'Male'
                                      ? const Color(0xFF3479AD)
                                      : const Color(0xFF8C7A95),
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
            const SizedBox(height: 20),
            TextField(
              controller: invite,
              decoration: const InputDecoration(
                labelText: 'Referral code (optional)',
                prefixIcon: Icon(
                  Icons.card_giftcard_outlined,
                  color: Color(0xFFAB51BA),
                  size: 21,
                ),
                filled: true,
                fillColor: Color(0xFFFCF6FC),
                border: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFECE2EC)),
                ),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFECE2EC)),
                ),
              ),
            ),
            const SizedBox(height: 40),
            Center(
              child: SizedBox(
                width: 200,
                height: 48,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF4219A), Color(0xFFBA26F2)],
                    ),
                    border: Border.all(
                      color: const Color(0xFF8B6D8C),
                      width: 2,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: saving ? null : _save,
                    child: Center(
                      child: Text(
                        saving ? 'Saving…' : 'Submit',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<String?> chooseAvatar(BuildContext context) async {
  final selection = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.all(24),
      child: Wrap(
        spacing: 18,
        runSpacing: 18,
        children: [
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => Navigator.pop(context, '__gallery__'),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Choose photo from device'),
            ),
          ),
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
  if (selection != '__gallery__') return selection;
  try {
    return await pickLocalPhoto();
  } catch (error) {
    if (context.mounted) toast(context, error.toString());
    return null;
  }
}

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
                  dense: true,
                  minTileHeight: 42,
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
  final id = TextEditingController(), password = TextEditingController();
  bool saving = false;
  @override
  void dispose() {
    id.dispose();
    password.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFFB6B6B6), fontSize: 13),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
    border: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(30)),
      borderSide: BorderSide.none,
    ),
  );
  @override
  Widget build(BuildContext context) {
    final valid =
        id.text.trim().isNotEmpty &&
        password.text.length >= 8 &&
        password.text.length <= 16;
    return LoungeScaffold(
      title: 'Account login',
      body: Container(
        color: const Color(0xFFF3F3F3),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 34, 24, 20),
          children: [
            TextField(
              controller: id,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: _decoration('Enter user ID'),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: password,
              obscureText: true,
              onChanged: (_) => setState(() {}),
              decoration: _decoration('8 to 16 characters password'),
            ),
            const SizedBox(height: 56),
            SizedBox(
              height: 48,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFFB930),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFA7A7A7),
                  disabledForegroundColor: Colors.white,
                ),
                onPressed: !valid || saving
                    ? null
                    : () async {
                        final user = ref.read(loungeProvider).requireValue.user;
                        if (!user.registered || id.text.trim() != user.id) {
                          toast(
                            context,
                            'This user ID is not registered on this device.',
                          );
                          return;
                        }
                        setState(() => saving = true);
                        final ok = await perform(context, () async {
                          final verified = await ref
                              .read(authViewModelProvider.notifier)
                              .verifyPassword(user.id, password.text);
                          if (!verified) {
                            throw const AppException(
                              'Incorrect password. Please try again.',
                            );
                          }
                          await ref.read(loungeProvider.notifier).signIn(user);
                        });
                        if (!mounted) return;
                        setState(() => saving = false);
                        if (ok && context.mounted) context.go('/');
                      },
                child: Text(
                  saving ? 'Logging in…' : 'Login',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push('/forgot-password'),
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(fontSize: 12, color: Color(0xFF9F957C)),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Local demo · Set a test password from Settings → Security after creating your profile.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Color(0xFFA7A7A7)),
            ),
          ],
        ),
      ),
    );
  }
}

String countryFlag(String country) =>
    _CountryViewState.countries
        .where((entry) => entry.$2 == country)
        .firstOrNull
        ?.$1 ??
    '🌐';
String countryCode(String country) => switch (country) {
  'Bangladesh' => 'BD',
  'KSA' => 'SA',
  'Egypt' => 'EG',
  'Algeria' => 'DZ',
  'Jordan' => 'JO',
  'Pakistan' => 'PK',
  'Morocco' => 'MA',
  'Turkey' => 'TR',
  'Iraq' => 'IQ',
  'Taiwan' => 'TW',
  'Ghana' => 'GH',
  'Nigeria' => 'NG',
  'Malaysia' => 'MY',
  'Nepal' => 'NP',
  'Netherlands' => 'NL',
  'India' => 'IN',
  'United States' => 'US',
  _ => country,
};
String displayBirthday(String iso) {
  final date = DateTime.tryParse(iso);
  return date == null ? iso : '${date.year}-${date.month}-${date.day}';
}
