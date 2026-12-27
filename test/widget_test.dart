import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:group_voice_chat/app/app.dart';
import 'package:group_voice_chat/app/router/app_router.dart';
import 'package:group_voice_chat/features/lounge/presentation/viewmodels/lounge_view_model.dart';
import 'package:group_voice_chat/core/storage/key_value_store.dart';
import 'package:group_voice_chat/features/lounge/data/local_lounge_repository.dart';
import 'package:group_voice_chat/features/lounge/domain/models.dart';
import 'package:group_voice_chat/features/lounge/presentation/views/home_view.dart';
import 'package:group_voice_chat/features/lounge/presentation/views/auth_views.dart';
import 'package:group_voice_chat/features/lounge/presentation/views/room_view.dart';
import 'package:group_voice_chat/features/lounge/presentation/views/royal_wallet_view.dart';
import 'package:group_voice_chat/features/lounge/presentation/views/reward_views.dart';
import 'support/memory_store.dart';

Future<MemoryStore> signedInStore() async {
  final store = MemoryStore();
  await LocalLoungeRepository(store).save(
    seedState().copyWith(
      user: const UserProfile(name: 'Test friend', registered: true),
      signedIn: true,
      lastCheckIn: DateTime.now().toIso8601String().substring(0, 10),
    ),
  );
  return store;
}

Future<void> pumpUi(WidgetTester tester) async {
  // The supplied reference includes repeating glows; wait for navigation rather
  // than waiting for every animation to stop.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 450));
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('Login opens explicit local Google preview and signup', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [keyValueStoreProvider.overrideWithValue(MemoryStore())],
        child: const VoiceChatApp(),
      ),
    );
    await pumpUi(tester);
    expect(find.text('WELCOME TO YOSO'), findsOneWidget);
    await tester.tap(find.text('Sign in with Google'));
    await pumpUi(tester);
    expect(find.text('Continue with local profile'), findsOneWidget);
    await tester.tap(find.text('Continue with local profile'));
    await pumpUi(tester);
    expect(find.text('Select country'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Male'),
      150,
      scrollable: find
          .descendant(
            of: find.byType(SignupView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Male'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in [const Size(360, 740), const Size(1200, 900)]) {
    testWidgets('All home tabs render without overflow at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = await signedInStore();
      final container = ProviderContainer(
        overrides: [keyValueStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const VoiceChatApp(),
        ),
      );
      await pumpUi(tester);
      expect(find.text('Popular'), findsWidgets);
      expect(find.text('rempmX'), findsWidgets);
      for (var i = 1; i < 5; i++) {
        container.read(homeTabProvider.notifier).select(i);
        await pumpUi(tester);
        expect(tester.takeException(), isNull);
      }
      expect(find.text('Test friend'), findsOneWidget);
    });
  }

  testWidgets('Room seat, follow and gift panel interactions work', (
    tester,
  ) async {
    final store = await signedInStore();
    final container = ProviderContainer(
      overrides: [keyValueStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const VoiceChatApp(),
      ),
    );
    await pumpUi(tester);
    await tester.tap(find.bySemanticsLabel('Top 2: rempmX'));
    await pumpUi(tester);
    expect(find.byType(RoomView), findsOneWidget);
    await tester.tap(find.text('2'));
    await pumpUi(tester);
    expect(container.read(roomSessionProvider)!.seat, 1);
    await tester.tap(find.text('rempmX'));
    await pumpUi(tester);
    await tester.tap(find.byKey(const ValueKey('follow-room')));
    await pumpUi(tester);
    container.read(appRouterProvider).pop();
    await pumpUi(tester);
    expect(container.read(roomSessionProvider)!.room.id, '20016024');
    await tester.tap(find.text('🎁').last);
    await pumpUi(tester);
    expect(find.byType(GiftPanel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Headphone room uses host plus eight heart seats', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        keyValueStoreProvider.overrideWithValue(await signedInStore()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const VoiceChatApp(),
      ),
    );
    await pumpUi(tester);
    container.read(appRouterProvider).push('/room/20010001');
    await pumpUi(tester);
    expect(find.text('HOST'), findsOneWidget);
    expect(find.text('10'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Demo wallet credits selected package without payments', (
    tester,
  ) async {
    final store = await signedInStore();
    final container = ProviderContainer(
      overrides: [keyValueStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const VoiceChatApp(),
      ),
    );
    await pumpUi(tester);
    container.read(appRouterProvider).push('/wallet');
    await pumpUi(tester);
    expect(find.byType(RoyalWalletView), findsOneWidget);
    await tester.ensureVisible(find.text('25000'));
    await pumpUi(tester);
    await tester.tap(find.text('25000'));
    await pumpUi(tester);
    await tester.tap(find.text('Add preview coins'));
    await pumpUi(tester);
    expect(container.read(loungeProvider).requireValue.balance, 25000);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Every secondary screen renders on a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = await signedInStore();
    final container = ProviderContainer(
      overrides: [keyValueStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const VoiceChatApp(),
      ),
    );
    await pumpUi(tester);
    final router = container.read(appRouterProvider);
    for (final path in [
      '/create-room',
      '/compose',
      '/search',
      '/profile',
      '/edit-profile',
      '/wallet',
      '/transactions',
      '/store',
      '/dress-up',
      '/quests',
      '/ranking',
      '/level',
      '/membership/VIP',
      '/membership/SVIP',
      '/family/create',
      '/family/details',
      '/validation/Host%20Center',
      '/validation/Agency%20Center',
      '/validation/Admin%20Center',
      '/validation/Be%20host',
      '/validation/Be%20agency',
      '/validation/Invite%20message',
      '/game/Dice',
      '/game/Triple%20Dice',
      '/game/Rock%20Paper%20Scissors',
      '/game/Turntable',
      '/game/Fruit',
      '/activity/Family',
      '/activity/CP',
      '/activity/Verify',
      '/activity/YoSo%20Garden',
      '/activity/Local%20Games',
      '/language',
      '/feedback',
      '/settings',
      '/relationship-display',
      '/security',
      '/set-password',
      '/account-login',
      '/forgot-password',
      '/activity/Room%20PK',
      '/connections/Follow',
      '/inbox/Notice',
      '/info/About%20YoSo',
      '/chat/Contact%20us',
    ]) {
      router.push(path);
      await pumpUi(tester);
      expect(
        tester.takeException(),
        isNull,
        reason: 'Screen $path should render without errors',
      );
      router.pop();
      await pumpUi(tester);
    }
  });
  testWidgets('Recharge and newcomer reward overlays render on small phones', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = await signedInStore();
    final container = ProviderContainer(
      overrides: [keyValueStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const VoiceChatApp(),
      ),
    );
    await pumpUi(tester);
    showRechargeOffer(tester.element(find.byType(HomeView)));
    await pumpUi(tester);
    expect(find.text('Demo · \$0.99'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Close offer'));
    await pumpUi(tester);
    final context = tester.element(find.byType(HomeView));
    showNewcomerPack(context);
    await pumpUi(tester);
    expect(find.text('Take it'), findsOneWidget);
    await tester.tap(find.text('Take it'));
    await pumpUi(tester);
    expect(
      container.read(loungeProvider).requireValue.inventory,
      contains('wings'),
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('Daily reward uses a compact four plus three grid', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = await signedInStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [keyValueStoreProvider.overrideWithValue(store)],
        child: const VoiceChatApp(),
      ),
    );
    await pumpUi(tester);
    showDailyReward(tester.element(find.byType(HomeView)));
    await pumpUi(tester);
    expect(find.text('x1000'), findsOneWidget);
    expect(find.text('x5000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
