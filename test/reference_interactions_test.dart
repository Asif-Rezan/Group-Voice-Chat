import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:group_voice_chat/app/app.dart';
import 'package:group_voice_chat/app/router/app_router.dart';
import 'package:group_voice_chat/core/storage/key_value_store.dart';
import 'package:group_voice_chat/features/lounge/data/local_lounge_repository.dart';
import 'package:group_voice_chat/features/lounge/domain/models.dart';
import 'package:group_voice_chat/features/lounge/presentation/viewmodels/lounge_view_model.dart';
import 'support/memory_store.dart';

Future<ProviderContainer> fixture(
  WidgetTester tester, {
  Map<String, List<ChatMessage>> chats = const {},
}) async {
  final store = MemoryStore();
  await LocalLoungeRepository(store).save(
    seedState().copyWith(
      user: const UserProfile(name: 'UI check', registered: true),
      signedIn: true,
      balance: 50000,
      chats: chats,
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
  await pump(tester);
  return container;
}

Future<void> pump(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump();
}

void main() {
  testWidgets('Country selection filters rooms and Global restores the list', (
    tester,
  ) async {
    await fixture(tester);
    await tester.tap(find.text('Pakistan'));
    await pump(tester);
    expect(find.text('No rooms here yet'), findsOneWidget);
    await tester.tap(find.byTooltip('Country'));
    await pump(tester);
    await tester.tap(find.text('Global'));
    await pump(tester);
    expect(find.text('No rooms here yet'), findsNothing);
    expect(find.bySemanticsLabel('Top 2: rempmX'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Room Chat and Gift tabs show the correct messages', (
    tester,
  ) async {
    final container = await fixture(
      tester,
      chats: {
        '20016024': [
          ChatMessage(
            text: 'hello reference',
            mine: true,
            time: DateTime.now(),
          ),
          ChatMessage(text: 'sent Coffee ×1', mine: true, time: DateTime.now()),
        ],
      },
    );
    container.read(appRouterProvider).push('/room/20016024');
    await pump(tester);
    await tester.tap(find.text('Chat'));
    await pump(tester);
    expect(find.text('hello reference'), findsOneWidget);
    expect(find.text('sent Coffee ×1'), findsNothing);
    await tester.tap(find.text('Gift'));
    await pump(tester);
    expect(find.text('hello reference'), findsNothing);
    expect(find.text('sent Coffee ×1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Practice results persist separately from wallet and cancel safely',
    (tester) async {
      tester.view.physicalSize = const Size(392, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = await fixture(tester);
      final router = container.read(appRouterProvider);
      router.push('/reference-game/GreedyPro');
      await pump(tester);
      await tester.ensureVisible(
        find.byKey(const ValueKey('play-practice-round')),
      );
      await tester.tap(find.byKey(const ValueKey('play-practice-round')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await pump(tester);
      final s = container.read(loungeProvider).requireValue;
      expect(s.balance, 50000);
      expect(
        (jsonDecode(s.activityData['Practice Games']!)
            as Map)['GreedyPro']['round'],
        2,
      );
      expect(
        (jsonDecode(s.activityData['Local Games']!) as List).single['game'],
        'GreedyPro',
      );
      router.pop();
      await pump(tester);
      router.push('/reference-game/GreedyPro');
      await pump(tester);
      expect(find.text('Round: 2'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('play-practice-round')),
      );
      await tester.tap(find.byKey(const ValueKey('play-practice-round')));
      await tester.pump();
      router.pop();
      await pump(tester);
      expect(tester.takeException(), isNull);
    },
  );
}
