import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/firebase/firebase_runtime.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const demo = bool.fromEnvironment('DEMO_MODE');
  if (!demo) {
    try {
      await initializeFirebase();
    } catch (_) {
      runApp(const _SetupUnavailable());
      return;
    }
  }
  runApp(const ProviderScope(child: VoiceChatApp()));
}

class _SetupUnavailable extends StatelessWidget {
  const _SetupUnavailable();
  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 60),
              const SizedBox(height: 20),
              const Text(
                'Service setup is incomplete',
                style: TextStyle(fontSize: 22),
              ),
              const SizedBox(height: 12),
              const Text(
                'This build cannot connect yet. Please complete the app setup and try again.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              FilledButton(onPressed: main, child: const Text('Try again')),
            ],
          ),
        ),
      ),
    ),
  );
}
