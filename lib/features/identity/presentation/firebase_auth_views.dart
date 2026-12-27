import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/brand_logo.dart';
import '../../lounge/presentation/widgets/lounge_ui.dart';
import '../data/firebase_identity_service.dart';

class FirebaseLoginView extends ConsumerStatefulWidget {
  const FirebaseLoginView({this.register = false, super.key});
  final bool register;
  @override
  ConsumerState<FirebaseLoginView> createState() => _FirebaseLoginViewState();
}

class _FirebaseLoginViewState extends ConsumerState<FirebaseLoginView> {
  final email = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  final form = GlobalKey<FormState>();
  bool busy = false, hidden = true;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    final ok = await perform(context, action);
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) context.go('/');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: GoldBackdrop(
      height: 240,
      subtle: true,
      child: SafeArea(
        child: Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (context.canPop())
                Align(
                  alignment: Alignment.centerLeft,
                  child: BackButton(onPressed: () => context.pop()),
                ),
              const SizedBox(height: 35),
              const Center(child: BrandLogo(size: 100)),
              const SizedBox(height: 25),
              Text(
                widget.register ? 'Create your account' : 'WELCOME TO YOSO',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: email,
                autofillHints: const [AutofillHints.email],
                keyboardType: TextInputType.emailAddress,
                enabled: !busy,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) =>
                    v != null &&
                        RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim())
                    ? null
                    : 'Enter a valid email',
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: password,
                obscureText: hidden,
                autofillHints: [
                  widget.register
                      ? AutofillHints.newPassword
                      : AutofillHints.password,
                ],
                enabled: !busy,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: hidden ? 'Show password' : 'Hide password',
                    onPressed: () => setState(() => hidden = !hidden),
                    icon: Icon(
                      hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (v) =>
                    v != null && v.length >= (widget.register ? 8 : 1)
                    ? null
                    : 'Use at least ${widget.register ? 8 : 1} characters',
              ),
              if (widget.register) ...[
                const SizedBox(height: 18),
                TextFormField(
                  controller: confirm,
                  obscureText: true,
                  enabled: !busy,
                  decoration: const InputDecoration(
                    labelText: 'Confirm password',
                  ),
                  validator: (v) =>
                      v == password.text ? null : 'Passwords do not match',
                ),
              ],
              const SizedBox(height: 25),
              GoldButton(
                label: busy
                    ? 'Please wait…'
                    : widget.register
                    ? 'Sign up'
                    : 'Sign in',
                onTap: busy
                    ? null
                    : () {
                        if (form.currentState!.validate()) {
                          final service = ref.read(identityServiceProvider);
                          run(
                            () => widget.register
                                ? service.register(email.text, password.text)
                                : service.signIn(email.text, password.text),
                          );
                        }
                      },
              ),
              if (!widget.register) ...[
                const SizedBox(height: 15),
                GoldButton(
                  label: 'Sign in with Google',
                  icon: Icons.g_mobiledata,
                  onTap: busy
                      ? null
                      : () => run(
                          () => ref.read(identityServiceProvider).google(),
                        ),
                ),
                TextButton(
                  onPressed: busy
                      ? null
                      : () => context.push('/forgot-password'),
                  child: const Text('Forgot password?'),
                ),
              ],
              TextButton(
                onPressed: busy
                    ? null
                    : () => context.push(
                        widget.register ? '/account-login' : '/register',
                      ),
                child: Text(
                  widget.register
                      ? 'Already have an account? Sign in'
                      : 'New here? Create an account',
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Your account is protected by Firebase Authentication.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class FirebaseResetPasswordView extends ConsumerStatefulWidget {
  const FirebaseResetPasswordView({super.key});
  @override
  ConsumerState<FirebaseResetPasswordView> createState() =>
      _FirebaseResetPasswordViewState();
}

class _FirebaseResetPasswordViewState
    extends ConsumerState<FirebaseResetPasswordView> {
  final email = TextEditingController();
  bool busy = false, sent = false;
  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LoungeScaffold(
    title: 'Reset password',
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.mark_email_read_outlined, size: 75, color: orange),
        const SizedBox(height: 24),
        Text(
          sent ? 'Check your email' : 'Forgot your password?',
          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Text(
          sent
              ? 'If an account uses this email, a reset link will be sent. Check your inbox and spam folder.'
              : 'Enter your email to request a password reset link.',
        ),
        const SizedBox(height: 22),
        TextField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        const SizedBox(height: 24),
        GoldButton(
          label: busy
              ? 'Sending…'
              : sent
              ? 'Send again'
              : 'Send reset link',
          onTap: busy
              ? null
              : () async {
                  if (!RegExp(
                    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                  ).hasMatch(email.text.trim())) {
                    toast(context, 'Enter a valid email.');
                    return;
                  }
                  setState(() => busy = true);
                  final ok = await perform(
                    context,
                    () => ref
                        .read(identityServiceProvider)
                        .resetEmail(email.text),
                  );
                  if (mounted) {
                    setState(() {
                      busy = false;
                      sent = ok;
                    });
                  }
                },
        ),
      ],
    ),
  );
}

class FirebasePasswordView extends ConsumerStatefulWidget {
  const FirebasePasswordView({super.key});
  @override
  ConsumerState<FirebasePasswordView> createState() =>
      _FirebasePasswordViewState();
}

class _FirebasePasswordViewState extends ConsumerState<FirebasePasswordView> {
  final current = TextEditingController(),
      next = TextEditingController(),
      confirm = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    current.dispose();
    next.dispose();
    confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LoungeScaffold(
    title: 'Change password',
    body: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        TextField(
          controller: current,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Current password'),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: next,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'New password'),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: confirm,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Confirm new password'),
        ),
        const SizedBox(height: 25),
        GoldButton(
          label: busy ? 'Saving…' : 'Change password',
          onTap: busy
              ? null
              : () async {
                  if (next.text.length < 8 || next.text != confirm.text) {
                    toast(
                      context,
                      'Use at least 8 characters and matching passwords.',
                    );
                    return;
                  }
                  setState(() => busy = true);
                  final ok = await perform(
                    context,
                    () => ref
                        .read(identityServiceProvider)
                        .changePassword(current.text, next.text),
                    success: 'Password changed',
                  );
                  if (!context.mounted) return;
                  setState(() => busy = false);
                  if (ok) context.pop();
                },
        ),
        TextButton(
          onPressed: () => context.push('/forgot-password'),
          child: const Text('Use an email reset link instead'),
        ),
      ],
    ),
  );
}
