import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/password_views.dart';
import '../../features/lounge/presentation/views/activity_views.dart';
import '../../features/lounge/presentation/views/auth_views.dart';
import '../../features/lounge/presentation/views/home_view.dart';
import '../../features/lounge/presentation/views/moments_views.dart';
import '../../features/lounge/presentation/views/profile_views.dart';
import '../../features/lounge/presentation/views/room_view.dart';
import '../../features/lounge/presentation/views/wallet_store_views.dart';
import '../../features/lounge/presentation/viewmodels/lounge_view_model.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(
    loungeProvider.select((s) => s.value?.signedIn),
    (_, _) => refresh.value++,
  );
  final router = GoRouter(
    refreshListenable: refresh,
    redirect: (context, route) {
      final state = ref.read(loungeProvider);
      final path = route.uri.path;
      final public =
          path == '/' ||
          path == '/signup' ||
          path == '/account-login' ||
          path == '/forgot-password' ||
          path == '/feedback' ||
          path.startsWith('/info/') ||
          path == '/chat/Contact%20us' ||
          path == '/chat/Contact us';
      if (!state.hasValue && path != '/') return '/';
      if (state.value?.signedIn == false && !public) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, _) => const AuthGate()),
      GoRoute(path: '/signup', builder: (_, _) => const SignupView()),
      GoRoute(
        path: '/account-login',
        builder: (_, _) => const AccountLoginView(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => const ForgotPasswordView(),
      ),
      GoRoute(path: '/security', builder: (_, _) => const SecurityView()),
      GoRoute(
        path: '/set-password',
        builder: (_, _) => const PasswordSetupView(),
      ),
      GoRoute(path: '/search', builder: (_, _) => const SearchView()),
      GoRoute(path: '/create-room', builder: (_, _) => const CreateRoomView()),
      GoRoute(
        path: '/room/:id',
        builder: (_, state) => RoomView(id: state.pathParameters['id']!),
      ),
      GoRoute(path: '/compose', builder: (_, _) => const ComposeView()),
      GoRoute(
        path: '/chat/:name',
        builder: (_, state) => ChatView(name: state.pathParameters['name']!),
      ),
      GoRoute(
        path: '/inbox/:title',
        builder: (_, state) => InboxView(title: state.pathParameters['title']!),
      ),
      GoRoute(path: '/profile', builder: (_, _) => const ProfileView()),
      GoRoute(
        path: '/edit-profile',
        builder: (_, _) => const EditProfileView(),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsView()),
      GoRoute(
        path: '/connections/:title',
        builder: (_, state) =>
            ConnectionsView(title: state.pathParameters['title']!),
      ),
      GoRoute(path: '/wallet', builder: (_, _) => const WalletView()),
      GoRoute(
        path: '/transactions',
        builder: (_, _) => const TransactionsView(),
      ),
      GoRoute(path: '/store', builder: (_, _) => const StoreView()),
      GoRoute(
        path: '/dress-up',
        builder: (_, _) => const StoreView(dressUp: true),
      ),
      GoRoute(path: '/quests', builder: (_, _) => const QuestsView()),
      GoRoute(path: '/ranking', builder: (_, _) => const RankingView()),
      GoRoute(path: '/level', builder: (_, _) => const LevelView()),
      GoRoute(
        path: '/membership/:type',
        builder: (_, state) =>
            MembershipView(type: state.pathParameters['type']!),
      ),
      GoRoute(
        path: '/activity/:title',
        builder: (_, state) =>
            ActivityView(title: state.pathParameters['title']!),
      ),
      GoRoute(path: '/language', builder: (_, _) => const LanguageView()),
      GoRoute(path: '/feedback', builder: (_, _) => const FeedbackView()),
      GoRoute(
        path: '/info/:title',
        builder: (_, state) => InfoView(title: state.pathParameters['title']!),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () => context.go('/'),
          child: const Text('Back to home'),
        ),
      ),
    ),
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
