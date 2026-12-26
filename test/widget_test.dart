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
import 'package:group_voice_chat/features/lounge/presentation/views/room_view.dart';
import 'package:group_voice_chat/features/lounge/presentation/views/wallet_store_views.dart';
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
    await tester.pumpAndSettle();
    expect(find.text('WELCOME TO YOSO'), findsOneWidget);
    await tester.tap(find.text('Sign in with Google'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with local profile'), findsOneWidget);
    await tester.tap(find.text('Continue with local profile'));
    await tester.pumpAndSettle();
    expect(find.text('Gender'), findsOneWidget);
    expect(find.text('countries/region'), findsOneWidget);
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
      await tester.pumpAndSettle();
      expect(find.text('Party'), findsOneWidget);
      expect(find.text('rempmX'), findsOneWidget);
      for (var i = 1; i < 4; i++) {
        container.read(homeTabProvider.notifier).select(i);
        await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();
    await tester.tap(find.text('rempmX'));
    await tester.pumpAndSettle();
    expect(find.byType(RoomView), findsOneWidget);
    await tester.tap(find.text('no.2'));
    await tester.pumpAndSettle();
    expect(container.read(roomSessionProvider)!.seat, 1);
    await tester.tap(find.byTooltip('Follow room'));
    await tester.pumpAndSettle();
    expect(container.read(roomSessionProvider)!.room.id, '20016024');
    await tester.tap(find.text('🎁').last);
    await tester.pumpAndSettle();
    expect(find.byType(GiftPanel), findsOneWidget);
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
    await tester.pumpAndSettle();
    container.read(appRouterProvider).push('/wallet');
    await tester.pumpAndSettle();
    expect(find.byType(WalletView), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Add Demo Coins'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Add Demo Coins'));
    await tester.pumpAndSettle();
    expect(container.read(loungeProvider).requireValue.balance, 100000);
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
    await tester.pumpAndSettle();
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
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: 'Screen $path should render without errors',
      );
      router.pop();
      await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('First Charge'));
    await tester.pumpAndSettle();
    expect(find.text('Demo · \$0.99'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Close offer'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(HomeView));
    showNewcomerPack(context);
    await tester.pumpAndSettle();
    expect(find.text('Take it'), findsOneWidget);
    await tester.tap(find.text('Take it'));
    await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();
    showDailyReward(tester.element(find.byType(HomeView)));
    await tester.pumpAndSettle();
    expect(find.text('x1000'), findsOneWidget);
    expect(find.text('x5000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
