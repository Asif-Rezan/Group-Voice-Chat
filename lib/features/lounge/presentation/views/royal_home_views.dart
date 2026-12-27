import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/royal_ui.dart';
import '../../domain/models.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';
import 'moments_views.dart';
import 'room_view.dart';
import 'home_view.dart' show showDailyReward;

class RoyalHomeShell extends ConsumerWidget {
  const RoyalHomeShell({required this.index, required this.onTab, super.key});
  final int index;
  final ValueChanged<int> onTab;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeRoomProvider);
    return ReferenceViewport(
      child: Scaffold(
        body: RoyalBackdrop(
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                IndexedStack(
                  index: index,
                  children: [
                    for (final entry in const [
                      RoyalRoomDirectory(),
                      RoyalGameLobby(),
                      RoyalEventsView(),
                      MessagesView(),
                      RoyalMeView(),
                    ].indexed)
                      TickerMode(enabled: entry.$1 == index, child: entry.$2),
                  ],
                ),
                if (index == 0)
                  Positioned(
                    right: 4,
                    bottom: 8,
                    width: 58,
                    height: 74,
                    child: GestureDetector(
                      onTap: () => showDailyReward(context),
                      child: const SuppliedArt(
                        'daily_reward',
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (active != null)
              Material(
                color: const Color(0xFFFFEDD0),
                child: ListTile(
                  dense: true,
                  leading: Avatar(active.avatar, size: 32),
                  title: Text(
                    active.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => context.push('/room/${active.id}'),
                  trailing: IconButton(
                    tooltip: 'Leave room',
                    onPressed: () =>
                        ref.read(activeRoomProvider.notifier).leave(),
                    icon: const Icon(Icons.close),
                  ),
                ),
              ),
            DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFF7ED), Color(0xFFFFD66B)],
                ),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 60,
                  child: Row(
                    children: [
                      for (var i = 0; i < 5; i++)
                        Expanded(
                          child: InkWell(
                            key: ValueKey('nav-$i'),
                            onTap: () => onTab(i),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Opacity(
                                  opacity: index == i ? 1 : .68,
                                  child: SuppliedArt(
                                    'nav_$i',
                                    height: 34,
                                    width: 40,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  [
                                    'Home',
                                    'Game',
                                    'Moment',
                                    'Message',
                                    'Profile',
                                  ][i],
                                  style: TextStyle(
                                    fontSize: 10,
                                    height: 1.1,
                                    fontWeight: index == i
                                        ? FontWeight.w800
                                        : FontWeight.w400,
                                    color: index == i
                                        ? const Color(0xFF59431E)
                                        : const Color(0xFFB69C62),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RoyalRoomDirectory extends ConsumerStatefulWidget {
  const RoyalRoomDirectory({super.key});
  @override
  ConsumerState<RoyalRoomDirectory> createState() => _RoyalRoomDirectoryState();
}

class _RoyalRoomDirectoryState extends ConsumerState<RoyalRoomDirectory> {
  int tab = 1, filter = 0;
  String country = 'Bangladesh';
  final page = PageController();
  int banner = 0;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (page.hasClients && TickerMode.valuesOf(context).enabled) {
        banner = (banner + 1) % 3;
        page.animateToPage(
          banner,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue;
    var rooms =
        (tab == 0
                ? s.rooms.where(
                    (r) =>
                        r.owner ||
                        s.visitedRooms.contains(r.id) ||
                        s.followedRooms.contains(r.id),
                  )
                : s.rooms)
            .toList();
    final selectedCountry = filter == 2 ? 'Pakistan' : country;
    if (selectedCountry != 'Global') {
      final flag = {
        'Bangladesh': '🇧🇩',
        'Pakistan': '🇵🇰',
        'India': '🇮🇳',
      }[selectedCountry];
      rooms = rooms
          .where(
            (room) => room.country == selectedCountry || room.country == flag,
          )
          .toList();
    }
    if (filter == 1) rooms.sort((a, b) => b.people.compareTo(a.people));
    if (tab == 2) rooms.sort((a, b) => a.name.compareTo(b.name));
    return Column(
      children: [
        SizedBox(
          height: 39,
          child: Stack(
            children: [
              for (var i = 0; i < 3; i++)
                Positioned(
                  left: [12.0, 47.0, 124.0][i],
                  top: 0,
                  width: [35.0, 77.0, 92.0][i],
                  height: 39,
                  child: InkWell(
                    onTap: () => setState(() => tab = i),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          ['Me', 'Popular', 'Discover'][i],
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.1,
                            fontWeight: tab == i
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: const Color(0xFF513B1F),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Padding(
                          padding: EdgeInsets.only(left: i == 1 ? 26 : 4),
                          child: Container(
                            height: 3,
                            width: tab == i ? 16 : 0,
                            color: const Color(0xFF75552A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Positioned(
                left: 244,
                top: 0,
                width: 40,
                height: 39,
                child: IconButton(
                  tooltip: 'Country',
                  padding: EdgeInsets.zero,
                  onPressed: () => _countries(context),
                  icon: const Icon(
                    Icons.public,
                    size: 21,
                    color: Color(0xFF513B1F),
                  ),
                ),
              ),
              Positioned(
                left: 288,
                top: 0,
                width: 40,
                height: 39,
                child: IconButton(
                  tooltip: 'Search',
                  padding: EdgeInsets.zero,
                  onPressed: () => context.push('/search'),
                  icon: const Icon(
                    Icons.search,
                    size: 23,
                    color: Color(0xFF513B1F),
                  ),
                ),
              ),
              Positioned(
                left: 332,
                top: 0,
                width: 36,
                height: 39,
                child: IconButton(
                  tooltip: 'My room',
                  padding: EdgeInsets.zero,
                  onPressed: () => _myRoom(s),
                  icon: const Icon(
                    Icons.home_filled,
                    size: 21,
                    color: Color(0xFF513B1F),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.read(loungeProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 18),
              children: [
                SizedBox(
                  height: 108,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: PageView(
                      controller: page,
                      children: [
                        for (final (art, route) in [
                          ('family_event', '/activity/Family'),
                          ('cp_event', '/activity/CP'),
                          ('stars_event', '/ranking'),
                        ])
                          GestureDetector(
                            onTap: () => context.push(route),
                            child: art == 'family_event'
                                ? const ReferenceMotion(name: 'family_banner')
                                : SuppliedArt(art, fit: BoxFit.fill),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 42,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < 3; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: InkWell(
                              onTap: () => setState(() => filter = i),
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                width: [122.0, 94.0, 78.0][i],
                                height: 28,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: filter == i
                                      ? const Color(0xFFFFD06C)
                                      : const Color(0xFFF1EAEF),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Text(
                                  [
                                    '🔹 $country 🔹',
                                    '🔥 Popular',
                                    'Pakistan',
                                  ][i],
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF5B4A35),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (tab == 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: RoyalAction(
                      label: '＋ Create or enter my room',
                      onTap: () => _myRoom(s),
                    ),
                  ),
                if (tab == 1 && rooms.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SizedBox(
                      height: 240,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: _featured(context, rooms.first, 0),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Column(
                              children: [
                                Expanded(
                                  child: _featured(
                                    context,
                                    rooms.length > 1 ? rooms[1] : rooms.first,
                                    1,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Expanded(
                                  child: _featured(
                                    context,
                                    rooms.length > 2 ? rooms[2] : rooms.first,
                                    2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (rooms.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Text(
                      'No rooms here yet',
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (final room in rooms)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: royalPaper,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Color(0xFFF0E7EE)),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => context.push('/room/${room.id}'),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              Avatar(room.avatar, size: 68),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      room.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      room.description,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'ID: ${room.id}   🇧🇩',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              Column(
                                children: [
                                  Text(
                                    '▥ ${room.people}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: royalGold,
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  const Text(
                                    '🏅 92',
                                    style: TextStyle(fontSize: 11),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _featured(
    BuildContext context,
    ChatRoom room,
    int i,
  ) => GestureDetector(
    key: ValueKey('featured-room-$i'),
    onTap: () => context.push('/room/${room.id}'),
    child: Semantics(
      label: 'Top ${i + 1}: ${room.name}',
      excludeSemantics: true,
      button: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ReferenceMotion(name: 'featured_$i'),
            Positioned(
              left: 5,
              top: i == 0 ? 16 : 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: i == 0
                      ? const Color(0xFF932B23)
                      : const Color(0xFF9A58B6),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE9C875), width: .7),
                ),
                child: Text(
                  'TOP ${i + 1} ♛',
                  style: TextStyle(
                    fontSize: i == 0 ? 11 : 8,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 5,
              top: i == 0 ? 17 : 6,
              child: Text(
                '▥ ${room.people}',
                style: const TextStyle(
                  fontSize: 8,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black, blurRadius: 2)],
                ),
              ),
            ),
            Positioned(
              left: 6,
              right: 6,
              bottom: i == 0 ? 36 : 12,
              child: Text(
                room.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: i == 0 ? 12 : 9,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  shadows: const [Shadow(color: Colors.black87, blurRadius: 3)],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  void _myRoom(LoungeState s) {
    final own = s.rooms.where((r) => r.owner).firstOrNull;
    context.push(own == null ? '/create-room' : '/room/${own.id}');
  }

  void _countries(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => ListView(
      shrinkWrap: true,
      children: [
        for (final country in ['Bangladesh', 'Pakistan', 'India', 'Global'])
          ListTile(
            title: Text(country),
            trailing: this.country == country
                ? const Icon(Icons.check, color: royalGreen)
                : null,
            onTap: () {
              setState(() {
                this.country = country;
                filter = 0;
              });
              Navigator.pop(context);
            },
          ),
      ],
    ),
  );
}

class RoyalMeView extends ConsumerWidget {
  const RoyalMeView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(loungeProvider).requireValue;
    return ListView(
      padding: const EdgeInsets.fromLTRB(6, 22, 6, 16),
      children: [
        InkWell(
          onTap: () => context.push('/profile'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 10),
            child: Row(
              children: [
                if (s.equipped.containsKey('Frame'))
                  AnimatedFrame(
                    index: _frame(s),
                    size: 70,
                    animate: s.equipped.containsKey('Frame'),
                    child: Avatar(s.user.avatar, size: 52, round: true),
                  )
                else
                  s.user.avatar == '🧑'
                      ? CircleAvatar(
                          radius: 30,
                          backgroundColor: const Color(0xFF967568),
                          child: Text(
                            s.user.name.characters.first.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 35,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : Avatar(s.user.avatar, size: 60, round: true),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.user.name,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Color(0xFFA37722),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 7),
                      GestureDetector(
                        onTap: () => copyText(context, s.user.id),
                        child: Text(
                          '🇧🇩 ID: ${s.user.id} ▣',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF8B7547),
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          for (var i = 0; i < 2; i++)
                            Container(
                              margin: const EdgeInsets.only(right: 10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF77706E),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                '★ LV 0',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                  height: 1,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        ReferencePanel(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 7),
          child: Row(
            children: [
              for (final (value, label) in [
                (s.followedRooms.length, 'Following'),
                (0, 'Followers'),
                (
                  s.activityData.keys
                      .where((k) => k.startsWith('friend:'))
                      .length,
                  'Friends',
                ),
                (0, 'Visitors'),
              ])
                Expanded(
                  child: InkWell(
                    onTap: () => context.push('/connections/$label'),
                    child: Column(
                      children: [
                        Text(
                          '$value',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _banner(context, 'svip_banner', '/membership/SVIP', 76),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _banner(context, 'vip_banner', '/membership/VIP', 64),
            ),
            const SizedBox(width: 12),
            Expanded(child: _banner(context, 'recharge_banner', '/wallet', 64)),
          ],
        ),
        const SizedBox(height: 12),
        ReferencePanel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              for (final (i, label, route) in [
                (2, 'Invitation', '/people'),
                (3, 'Mall', '/store'),
                (4, 'Agency', '/activity/Verify'),
              ])
                SizedBox(
                  width: 82,
                  child: InkWell(
                    onTap: () => context.push(route),
                    child: Column(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFFFF0ED),
                            border: Border.all(color: const Color(0xFFE5C99E)),
                          ),
                          child: RoyalAtlasIcon(
                            atlas: 'profile_badges_hd',
                            index: i,
                            size: 27,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const Spacer(),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final (_, label, route) in [
          (Icons.task_outlined, 'Task', '/quests'),
          (Icons.workspace_premium_outlined, 'Badge', '/activity/Medal'),
          (Icons.people_outline, 'Family', '/activity/Family'),
          (Icons.military_tech_outlined, 'My level', '/level'),
          (Icons.favorite_border, 'Relation', '/activity/CP'),
          (Icons.home_outlined, 'My Room', '/create-room'),
          (Icons.support_agent, 'Customer Service', '/chat/Contact%20us'),
          (Icons.settings_outlined, 'Settings', '/settings'),
        ])
          ListTile(
            dense: true,
            minTileHeight: 47,
            horizontalTitleGap: 12,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            leading: SuppliedArt(
              'menu_${['Task', 'Badge', 'Family', 'My level', 'Relation', 'My Room', 'Customer Service', 'Settings'].indexOf(label)}',
              width: 26,
              height: 26,
            ),
            title: Text(label, style: const TextStyle(fontSize: 14)),
            trailing: const Icon(
              Icons.chevron_right,
              size: 18,
              color: Colors.grey,
            ),
            onTap: () {
              if (label == 'My Room') {
                final room = s.rooms.where((r) => r.owner).firstOrNull;
                context.push(room == null ? route : '/room/${room.id}');
              } else {
                context.push(route);
              }
            },
          ),
      ],
    );
  }

  int _frame(LoungeState s) =>
      int.tryParse(
        (s.equipped['Frame'] ?? '').replaceFirst('ref-frame-', ''),
      ) ??
      1;
  Widget _banner(
    BuildContext context,
    String asset,
    String route,
    double height,
  ) => InkWell(
    key: ValueKey(asset),
    onTap: () => context.push(route),
    child: Semantics(
      label: asset == 'recharge_banner'
          ? 'Recharge'
          : asset == 'vip_banner'
          ? 'VIP'
          : 'SVIP',
      button: true,
      child: SuppliedArt(
        asset,
        height: height,
        width: double.infinity,
        fit: BoxFit.fill,
      ),
    ),
  );
}

class RoyalEventsView extends StatefulWidget {
  const RoyalEventsView({super.key});
  @override
  State<RoyalEventsView> createState() => _RoyalEventsViewState();
}

class _RoyalEventsViewState extends State<RoyalEventsView> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          for (var i = 0; i < 2; i++)
            TextButton(
              onPressed: () => setState(() => tab = i),
              child: Text(
                ['Event', 'Moment'][i],
                style: TextStyle(
                  fontSize: 18,
                  color: const Color(0xFF72501F),
                  fontWeight: tab == i ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          const Spacer(),
          if (tab == 1)
            IconButton(
              tooltip: 'Create moment',
              onPressed: () => context.push('/compose'),
              icon: const Icon(Icons.edit_square),
            ),
        ],
      ),
      Expanded(
        child: tab == 1
            ? const MomentsView()
            : ListView(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  for (final (art, route) in [
                    ('family_event', '/activity/Family'),
                    ('cp_event', '/activity/CP'),
                    ('coin_event', '/quests'),
                    ('recharge_event', '/wallet'),
                    ('support_event', '/chat/Contact%20us'),
                    ('stars_event', '/ranking'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: InkWell(
                        onTap: () => context.push(route),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: SuppliedArt(
                                art,
                                fit: BoxFit.fill,
                                width: double.infinity,
                                height: 100,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.all(10),
                              child: Text(
                                'event',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    ],
  );
}

const referenceGameTitles = [
  'HeroChest',
  'BountyFootball',
  'Lucky77Pro',
  'GreedyPro',
  'DragonTiger2',
  'Delicious',
  'DragonLegend',
  'CrazyGreedy',
  'GreedyBaby3',
  'FoodParty2',
  'GreedyFeast2',
  'JackpotSlots',
];

class RoyalGameLobby extends StatelessWidget {
  const RoyalGameLobby({super.key});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'Game',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 20),
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 24),
              child: Text(
                '🔥 Quick Start',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            for (var i = 0; i < referenceGameTitles.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 26),
                child: InkWell(
                  onTap: () => context.push(
                    '/reference-game/${Uri.encodeComponent(referenceGameTitles[i])}',
                  ),
                  child: Container(
                    height: 89,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        colors: [
                          [const Color(0xFF32B7AA), const Color(0xFF229971)],
                          [const Color(0xFF8C4FE3), const Color(0xFF4225BC)],
                          [const Color(0xFF5CA752), const Color(0xFF277739)],
                          [const Color(0xFFFFA238), const Color(0xFFFF713D)],
                          [const Color(0xFF23A7F7), const Color(0xFF185FEF)],
                          [const Color(0xFFFB77BA), const Color(0xFFD947A0)],
                        ][i % 6],
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x337B5EB5),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Transform.translate(
                          offset: const Offset(7, -6),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: SuppliedArt(
                              'game_${i % 5}',
                              width: 92,
                              height: 92,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                referenceGameTitles[i],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Quick Match',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const CircleAvatar(
                          radius: 21,
                          backgroundColor: Color(0x33FFFFFF),
                          child: Icon(Icons.arrow_forward, color: Colors.white),
                        ),
                        const SizedBox(width: 14),
                      ],
                    ),
                  ),
                ),
              ),
            TextButton(
              onPressed: () => context.push('/games'),
              child: const Text('All local games'),
            ),
            const Text(
              'Game rounds currently use local preview data.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    ],
  );
}
