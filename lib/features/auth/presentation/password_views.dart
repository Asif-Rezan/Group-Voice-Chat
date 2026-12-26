import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../lounge/presentation/viewmodels/lounge_view_model.dart';
import '../../lounge/presentation/widgets/lounge_ui.dart';
import '../domain/auth_repository.dart';
import 'auth_providers.dart';

InputDecoration passwordDecoration(String hint, {bool pill = false}) =>
    InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFFAAAAAA),
        fontSize: 14,
        letterSpacing: 1,
      ),
      filled: true,
      fillColor: const Color(0xFFF5F5F5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 22),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(pill ? 30 : 9),
        borderSide: BorderSide.none,
      ),
    );

class SecurityView extends StatelessWidget {
  const SecurityView({super.key});
  @override
  Widget build(BuildContext context) => LoungeScaffold(
    title: 'Security',
    centerTitle: false,
    titleSize: 14,
    body: ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.verified_user_outlined, size: 20),
          title: const Text('Set login password'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/set-password'),
        ),
      ],
    ),
  );
}

class PasswordSetupView extends ConsumerStatefulWidget {
  const PasswordSetupView({super.key});
  @override
  ConsumerState<PasswordSetupView> createState() => _PasswordSetupViewState();
}

class _PasswordSetupViewState extends ConsumerState<PasswordSetupView> {
  final password = TextEditingController(), confirm = TextEditingController();
  bool saving = false;
  @override
  void dispose() {
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(loungeProvider).requireValue.user;
    final valid =
        password.text.length >= 8 &&
        password.text.length <= 16 &&
        confirm.text == password.text;
    return LoungeScaffold(
      title: 'Set login password',
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 30),
        children: [
          Text('Your YoSo Id:${user.id}', style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 34),
          TextField(
            controller: password,
            obscureText: true,
            onChanged: (_) => setState(() {}),
            decoration: passwordDecoration('New password(8–16 characters)'),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: confirm,
            obscureText: true,
            onChanged: (_) => setState(() {}),
            decoration: passwordDecoration('Re-enter the password'),
          ),
          const SizedBox(height: 34),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: GoldButton(
              label: saving ? 'Saving…' : 'Confirm',
              onTap: !valid || saving
                  ? null
                  : () async {
                      setState(() => saving = true);
                      final ok = await perform(
                        context,
                        () => ref
                            .read(authViewModelProvider.notifier)
                            .setPassword(user.id, password.text),
                        success: 'Local login password saved',
                      );
                      if (mounted) {
                        setState(() => saving = false);
                        if (ok && context.mounted) context.pop();
                      }
                    },
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Local demo only. Use a test password. Only a salted password verifier is saved on this device.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class ForgotPasswordView extends ConsumerStatefulWidget {
  const ForgotPasswordView({super.key});
  @override
  ConsumerState<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends ConsumerState<ForgotPasswordView> {
  final id = TextEditingController(),
      code = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  RecoveryChallenge? challenge;
  bool saving = false;
  @override
  void dispose() {
    id.dispose();
    code.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LoungeScaffold(
    title: challenge == null ? 'Forgot password' : 'Reset password',
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 14),
        const Icon(Icons.lock_reset_rounded, size: 54, color: orange),
        const SizedBox(height: 24),
        Text(
          challenge == null ? 'Find your account' : 'Create a new password',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 26),
        TextField(
          controller: id,
          readOnly: challenge != null,
          keyboardType: TextInputType.number,
          decoration: passwordDecoration('Enter user ID', pill: true),
        ),
        if (challenge != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cream,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Local demo code: ${challenge!.demoCode}\nValid for 5 minutes. No SMS or email was sent.',
              style: const TextStyle(fontSize: 12, height: 1.6),
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: code,
            keyboardType: TextInputType.number,
            decoration: passwordDecoration('Verification code'),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: password,
            obscureText: true,
            decoration: passwordDecoration('New password(8–16 characters)'),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: confirm,
            obscureText: true,
            decoration: passwordDecoration('Re-enter the password'),
          ),
        ],
        const SizedBox(height: 28),
        GoldButton(
          label: saving
              ? 'Please wait…'
              : challenge == null
              ? 'Get verification code'
              : 'Confirm',
          onTap: saving
              ? null
              : () async {
                  final user = ref.read(loungeProvider).requireValue.user;
                  if (!user.registered || id.text.trim() != user.id) {
                    toast(
                      context,
                      'Enter the user ID of the profile saved on this device.',
                    );
                    return;
                  }
                  if (challenge == null) {
                    setState(() => saving = true);
                    try {
                      final result = await ref
                          .read(authViewModelProvider.notifier)
                          .requestRecovery(user.id);
                      if (mounted) setState(() => challenge = result);
                    } finally {
                      if (mounted) setState(() => saving = false);
                    }
                  } else {
                    if (password.text != confirm.text) {
                      toast(context, 'The passwords do not match.');
                      return;
                    }
                    setState(() => saving = true);
                    final ok = await perform(
                      context,
                      () => ref
                          .read(authViewModelProvider.notifier)
                          .resetPassword(
                            user.id,
                            code.text.trim(),
                            password.text,
                          ),
                      success: 'Local password reset. You can now log in.',
                    );
                    if (mounted) {
                      setState(() => saving = false);
                      if (ok && context.mounted) context.pop();
                    }
                  }
                },
        ),
        TextButton(
          onPressed: () {
            setState(() {
              challenge = null;
              code.clear();
            });
          },
          child: const Text('Start again'),
        ),
        const SizedBox(height: 10),
        const Text(
          'This recovery flow is a local preview. A backend must deliver and validate real recovery codes.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.5),
        ),
      ],
    ),
  );
}
