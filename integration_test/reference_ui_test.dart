import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:video_player/video_player.dart';
import 'package:group_voice_chat/app/app.dart';
import 'package:group_voice_chat/app/router/app_router.dart';
import 'package:group_voice_chat/core/storage/key_value_store.dart';
import 'package:group_voice_chat/core/widgets/royal_ui.dart';
import 'package:group_voice_chat/features/lounge/data/local_lounge_repository.dart';
import 'package:group_voice_chat/features/lounge/domain/models.dart';
import 'package:group_voice_chat/features/lounge/presentation/viewmodels/lounge_view_model.dart';
import 'package:group_voice_chat/features/lounge/presentation/views/room_view.dart';
import 'package:group_voice_chat/features/lounge/presentation/widgets/lounge_ui.dart';
import '../tool/driver_main.dart' show ReviewStore;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
  }

  testWidgets(
    'Reference navigation, frame purchase/equip and native gift playback',
    (tester) async {
      final store = ReviewStore();
      await LocalLoungeRepository(store).save(
        seedState().copyWith(
          user: const UserProfile(name: 'Reference review', registered: true),
          signedIn: true,
          balance: 50000,
          lastCheckIn: DateTime.now().toIso8601String().substring(0, 10),
        ),
      );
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
      await settle(tester);
      await binding.convertFlutterSurfaceToImage();
      await tester.pump();
      await binding.takeScreenshot('01-home');
      for (final (index, name) in [(1, 'game-lobby'), (2, 'events')]) {
        await tester.tap(find.byKey(ValueKey('nav-$index')));
        await settle(tester);
        await binding.takeScreenshot('01-$name');
      }
      await tester.tap(find.byKey(const ValueKey('nav-4')));
      await settle(tester);
      await binding.takeScreenshot('02-profile');
      await tester.tap(find.text('Mall'));
      await settle(tester);
      await tester.tap(find.text('Top 3 Champion'));
      await tester.pump();
      await tester.tap(find.text('Purchase'));
      await settle(tester);
      expect(container.read(loungeProvider).requireValue.balance, 30000);
      await tester.tap(find.text('Wear'));
      await settle(tester);
      expect(
        container.read(loungeProvider).requireValue.equipped['Frame'],
        'ref-frame-02',
      );
      await binding.takeScreenshot('03-frame-shop');
      container.read(appRouterProvider).pop();
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('recharge_banner')));
      await settle(tester);
      await binding.takeScreenshot('04-wallet');
      await tester.tap(find.text('Diamond'));
      await settle(tester);
      expect(find.text('Exchange Now', findRichText: true), findsNothing);
      await tester.enterText(find.byType(TextField), '100');
      await tester.ensureVisible(find.text('✦  Exchange Now  ✦'));
      await settle(tester);
      await tester.tap(find.text('✦  Exchange Now  ✦'));
      await settle(tester);
      expect(find.text('Not enough diamonds.'), findsOneWidget);
      ScaffoldMessenger.of(
        tester.element(find.byType(TextField)),
      ).hideCurrentSnackBar();
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester);
      container.read(appRouterProvider).pop();
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('nav-0')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('featured-room-1')));
      await settle(tester);
      await binding.takeScreenshot('05-room');
      await tester.tap(find.byKey(const ValueKey('room-gift-button')));
      await settle(tester);
      expect(find.byType(GiftPanel), findsOneWidget);
      await tester.ensureVisible(find.text('Lucky gifts'));
      await tester.tap(find.text('Lucky gifts'));
      await settle(tester);
      expect(find.text('001 Ruby Crown'), findsOneWidget);
      await binding.takeScreenshot('06-lucky-gifts');
      await tester.drag(
        find.byKey(const ValueKey('gift-category-tabs')),
        const Offset(600, 0),
      );
      await settle(tester);
      await tester.ensureVisible(find.text('Normal'));
      await tester.tap(find.text('Normal'));
      await settle(tester);
      await tester.tap(find.text('Royal Couple Romance'));
      await tester.pump();
      await tester.tap(
        find.ancestor(of: find.text('Send'), matching: find.byType(GoldButton)),
      );
      await settle(tester);
      expect(find.byType(GiftEffectPlayer), findsOneWidget);
      for (
        var i = 0;
        i < 20 && find.byType(VideoPlayer).evaluate().isEmpty;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      expect(find.byType(VideoPlayer), findsOneWidget);
      final video = tester
          .widget<VideoPlayer>(find.byType(VideoPlayer))
          .controller;
      expect(video.value.isInitialized, isTrue);
      expect(video.value.isPlaying, isTrue);
      expect(video.value.volume, 0);
      await tester.pump(const Duration(milliseconds: 800));
      await binding.takeScreenshot('06-gift-playback');
      expect(container.read(loungeProvider).requireValue.balance, 29000);
      await tester.tap(find.byTooltip('Close animation'));
      await settle(tester);
      expect(find.byType(GiftEffectPlayer), findsNothing);
      // Leave the room before navigating through the remaining reference screens.
      container.read(appRouterProvider).go('/');
      await settle(tester);
      for (final route in [
        '/activity/CP',
        '/reference-game/GreedyPro',
        '/membership/SVIP',
        '/room/20010001',
      ]) {
        container.read(appRouterProvider).push(route);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: route);
        for (var frame = 0; frame < 4; frame++) {
          await tester.pump(const Duration(milliseconds: 250));
        }
        if (route.startsWith('/reference-game/')) {
          expect(
            find.byKey(const ValueKey('play-practice-round')),
            findsOneWidget,
          );
        }
        await binding.takeScreenshot('07-${route.split('/').last}');
        if (route == '/activity/CP') {
          for (final label in ['Best Friend', 'Sister', 'Brother']) {
            await tester.tap(find.text(label));
            await settle(tester);
            await binding.takeScreenshot('08-relation-$label');
          }
        }
        if (route == '/membership/SVIP') {
          for (final tier in [2, 3, 4, 5, 6, 7, 8]) {
            await tester.ensureVisible(find.text('SVIP $tier'));
            await settle(tester);
            await tester.tap(find.text('SVIP $tier'));
            await settle(tester);
            await binding.takeScreenshot('08-svip-$tier');
          }
        }
        container.read(appRouterProvider).pop();
        await settle(tester);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
