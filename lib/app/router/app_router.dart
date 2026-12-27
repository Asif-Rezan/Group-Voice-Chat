import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/password_views.dart';
import '../../core/firebase/firebase_runtime.dart';
import '../../features/identity/presentation/firebase_auth_views.dart';
import '../../features/lounge/presentation/views/activity_views.dart';
import '../../features/lounge/presentation/views/farm_view.dart';
import '../../features/lounge/presentation/views/community_views.dart';
import '../../features/lounge/presentation/views/game_views.dart';
import '../../features/lounge/presentation/views/people_views.dart';
import '../../features/lounge/presentation/views/room_settings_view.dart';
import '../../features/lounge/presentation/views/auth_views.dart';
import '../../features/lounge/presentation/views/home_view.dart';
import '../../features/lounge/presentation/views/moments_views.dart';
import '../../features/lounge/presentation/views/profile_views.dart';
import '../../features/lounge/presentation/views/room_view.dart';
import '../../features/lounge/presentation/views/wallet_store_views.dart';
import '../../features/lounge/presentation/views/royal_store_views.dart';
import '../../features/lounge/presentation/views/royal_wallet_view.dart';
import '../../features/lounge/presentation/views/royal_relation_view.dart';
import '../../features/lounge/presentation/views/royal_game_round.dart';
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
          path == '/register' ||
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
      GoRoute(
        path: '/register',
        builder: (_, _) => const FirebaseLoginView(register: true),
      ),
      GoRoute(path: '/signup', builder: (_, _) => const SignupView()),
      GoRoute(
        path: '/account-login',
        builder: (_, _) => firebaseActive
            ? const FirebaseLoginView()
            : const AccountLoginView(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => firebaseActive
            ? const FirebaseResetPasswordView()
            : const ForgotPasswordView(),
      ),
      GoRoute(path: '/security', builder: (_, _) => const SecurityView()),
      GoRoute(
        path: '/set-password',
        builder: (_, _) => firebaseActive
            ? const FirebasePasswordView()
            : const PasswordSetupView(),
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
        builder: (_, state) => state.pathParameters['title'] == 'Application'
            ? const ApplicationsView()
            : InboxView(title: state.pathParameters['title']!),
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
      GoRoute(path: '/wallet', builder: (_, _) => const RoyalWalletView()),
      GoRoute(
        path: '/transactions',
        builder: (_, _) => const TransactionsView(),
      ),
      GoRoute(path: '/store', builder: (_, _) => const RoyalStoreView()),
      GoRoute(
        path: '/dress-up',
        builder: (_, _) => const RoyalStoreView(dressUp: true),
      ),
      GoRoute(path: '/quests', builder: (_, _) => const QuestsView()),
      GoRoute(path: '/ranking', builder: (_, _) => const RankingView()),
      GoRoute(path: '/level', builder: (_, _) => const LevelView()),
      GoRoute(
        path: '/membership/:type',
        builder: (_, state) =>
            RoyalMembershipView(type: state.pathParameters['type']!),
      ),
      GoRoute(
        path: '/activity/:title',
        builder: (_, state) => state.pathParameters['title'] == 'CP'
            ? const RoyalRelationView()
            : ActivityView(title: state.pathParameters['title']!),
      ),
      GoRoute(
        path: '/room-settings/:id',
        builder: (_, s) => RoomSettingsView(id: s.pathParameters['id']!),
      ),
      GoRoute(path: '/cp-manage', builder: (_, _) => const CpCenterView()),
      GoRoute(path: '/people', builder: (_, _) => const PeopleView()),
      GoRoute(
        path: '/person/:id',
        builder: (_, s) => PersonView(id: s.pathParameters['id']!),
      ),
      GoRoute(path: '/farm', builder: (_, _) => const FarmView()),
      GoRoute(
        path: '/reference-game/:title',
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          opaque: false,
          barrierColor: Colors.transparent,
          child: RoyalGameRound(title: state.pathParameters['title']!),
          transitionsBuilder: (context, animation, secondary, child) =>
              SlideTransition(
                position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                    .animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                child: child,
              ),
        ),
      ),
      GoRoute(path: '/games', builder: (_, _) => const GameCenterView()),
      GoRoute(
        path: '/game/:title',
        builder: (_, s) => LocalGameView(title: s.pathParameters['title']!),
      ),
      GoRoute(
        path: '/family/create',
        builder: (_, _) => const CreateFamilyView(),
      ),
      GoRoute(
        path: '/family/details',
        builder: (_, _) => const FamilyDetailsView(),
      ),
      GoRoute(
        path: '/validation/:title',
        builder: (_, s) =>
            ValidationDetailView(title: s.pathParameters['title']!),
      ),
      GoRoute(
        path: '/relationship-display',
        builder: (_, _) => const RelationshipDisplayView(),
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
