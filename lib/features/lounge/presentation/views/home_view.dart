import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/bottom_nav_glyph.dart';
import '../../../../core/widgets/reference_art.dart';
import '../../domain/models.dart';
import '../viewmodels/lounge_view_model.dart';
import '../widgets/lounge_ui.dart';
import 'auth_views.dart';
import 'moments_views.dart';
import 'profile_views.dart';
import 'room_view.dart';
import 'reward_views.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(loungeProvider)
      .when(
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator(color: orange)),
        ),
        error: (error, stack) => Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                EmptyState(
                  label: 'Could not load your local profile.',
                  action: 'Try again',
                  onTap: () => ref.invalidate(loungeProvider),
                ),
                TextButton(
                  onPressed: () async {
                    final reset = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Reset local data?'),
                        content: const Text(
                          'This replaces the saved local profile and content with a fresh demo. This cannot be undone.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                    );
                    if (reset == true && context.mounted) {
                      await perform(
                        context,
                        () => ref
                            .read(loungeProvider.notifier)
                            .resetLocalAccount(),
                      );
                    }
                  },
                  child: const Text('Reset local data'),
                ),
              ],
            ),
          ),
        ),
        data: (state) => state.signedIn ? const HomeView() : const LoginView(),
      );
}

final homeTabProvider = NotifierProvider<HomeTab, int>(HomeTab.new);

class HomeTab extends Notifier<int> {
  @override
  int build() => 0;
  void select(int value) => state = value;
}

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});
  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final s = ref.read(loungeProvider).value;
      if (mounted &&
          s != null &&
          s.lastCheckIn != DateTime.now().toIso8601String().substring(0, 10)) {
        showDailyReward(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(homeTabProvider);
    final activeRoom = ref.watch(activeRoomProvider);
    return Scaffold(
      body: GoldBackdrop(
        child: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: index,
            children: const [
              RoomHomeView(),
              MomentsView(),
              MessagesView(),
              MeView(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (activeRoom != null)
            Material(
              color: cream,
              child: ListTile(
                dense: true,
                leading: Avatar(activeRoom.avatar, size: 36),
                title: Text(
                  activeRoom.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: const Text(
                  'Room minimized · Local preview',
                  style: TextStyle(fontSize: 10),
                ),
                trailing: IconButton(
                  tooltip: 'Leave room',
                  onPressed: () =>
                      ref.read(activeRoomProvider.notifier).leave(),
                  icon: const Icon(Icons.close),
                ),
                onTap: () => context.push('/room/${activeRoom.id}'),
              ),
            ),
          SafeArea(
            top: false,
            child: Container(
              height: 52,
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Color(0x08000000), blurRadius: 8)],
              ),
              child: Row(
                children: [
                  for (var i = 0; i < 4; i++)
                    Expanded(
                      child: InkWell(
                        onTap: () =>
                            ref.read(homeTabProvider.notifier).select(i),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            BottomNavGlyph(index: i, selected: index == i),
                            const SizedBox(height: 5),
                            Text(
                              ['Room', 'Moments', 'Message', 'Me'][i],
                              style: TextStyle(
                                fontSize: 10,
                                color: index == i
                                    ? Colors.black
                                    : const Color(0xFFBFC2C8),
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
        ],
      ),
    );
  }
}

class RoomHomeView extends ConsumerStatefulWidget {
  const RoomHomeView({super.key});
  @override
  ConsumerState<RoomHomeView> createState() => _RoomHomeViewState();
}

class _RoomHomeViewState extends ConsumerState<RoomHomeView> {
  int tab = 1, mineFilter = 0;
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(loungeProvider).requireValue;
    return Stack(
      children: [
        Column(
          children: [
            SizedBox(
              height: 52,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < 3; i++)
                              GestureDetector(
                                onTap: () => setState(() => tab = i),
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 22),
                                  child: Text(
                                    ['Mine', 'Party', 'Explore'][i],
                                    style: TextStyle(
                                      fontSize: tab == i ? 23.sp : 18.sp,
                                      height: 1.1,
                                      fontWeight: FontWeight.w800,
                                      color: tab == i
                                          ? ink
                                          : const Color(0xFFA58A3E),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    _topIcon(
                      Icons.search,
                      'Search',
                      () => context.push('/search'),
                    ),
                    _topIcon(Icons.home_rounded, 'My room', () => _myRoom(s)),
                  ],
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await perform(
                    context,
                    () => ref.read(loungeProvider.notifier).refresh(),
                  );
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    if (tab == 0) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                          child: GestureDetector(
                            onTap: () => _myRoom(s),
                            child: Container(
                              height: 103,
                              decoration: const BoxDecoration(
                                image: DecorationImage(
                                  image: AssetImage(
                                    'assets/reference/bg_mine_room.webp',
                                  ),
                                  fit: BoxFit.fill,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(width: 22),
                                  const Icon(
                                    Icons.add,
                                    size: 48,
                                    color: Color(0xFF6C3A00),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          s.rooms.any((r) => r.owner)
                                              ? 'Enter your room'
                                              : 'Create your room',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        const Text(
                                          'Start your journey on here!',
                                          style: TextStyle(fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.only(right: 24),
                                    child: Icon(
                                      Icons.mic,
                                      size: 42,
                                      color: Color(0xFFD4B653),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          child: Wrap(
                            spacing: 12,
                            children: [
                              for (var i = 0; i < 3; i++)
                                ChoiceChip(
                                  label: Text(
                                    ['Visited', 'Follow', 'Joined'][i],
                                  ),
                                  selected: mineFilter == i,
                                  showCheckmark: false,
                                  side: BorderSide.none,
                                  selectedColor: gold,
                                  onSelected: (_) =>
                                      setState(() => mineFilter = i),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (_mineRooms(s).isEmpty)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyState(label: 'Empty'),
                        )
                      else
                        _roomList(_mineRooms(s)),
                    ] else if (tab == 1) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                          child: OrnateBanner(
                            title: 'COINS\nSELLER LIST',
                            subtitle: 'Meet your community',
                            height: 122,
                            artwork: true,
                            onTap: () =>
                                context.push('/activity/Coin%20Sellers'),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => context.push('/ranking'),
                                  child: ReferenceArt(
                                    'bg_main_home_ranking.webp',
                                    height: 100,
                                    width: double.infinity,
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => context.push('/activity/CP'),
                                  child: ReferenceArt(
                                    'bg_main_home_ranking_cp.webp',
                                    height: 100,
                                    width: double.infinity,
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 16)),
                      _roomList(s.rooms),
                    ] else ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE6A3CB),
                                    width: 2,
                                  ),
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFFF3C2), Colors.white],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    const Text(
                                      '📣 World Speaker 📣',
                                      style: TextStyle(
                                        color: Color(0xFFB88829),
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 10,
                                      children: [
                                        for (final text in [
                                          'I like yoso ✨',
                                          '😊😊😊😊😊',
                                          'Asslamulaikum',
                                          'Welcome, friends',
                                          'I miss you 💛',
                                          'Good vibes only',
                                        ])
                                          GestureDetector(
                                            onTap: () => context.push(
                                              '/activity/World%20Speaker',
                                            ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 5,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF501273),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                border: Border.all(
                                                  color: const Color(
                                                    0xFFE9C04F,
                                                  ),
                                                  width: 2,
                                                ),
                                              ),
                                              child: Text(
                                                text,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'Entertainment',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: 175,
                                child: OrnateBanner(
                                  title: 'YoSo Garden',
                                  subtitle: 'Grow a little happiness',
                                  emoji: '🌻',
                                  colors: const [
                                    Color(0xFF417C31),
                                    Color(0xFF9ECA45),
                                  ],
                                  height: 85,
                                  onTap: () =>
                                      context.push('/activity/YoSo%20Garden'),
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'Popular activities',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              for (final title in [
                                'Gift Custom Badge',
                                'WEEKLY LUCKY GIFT STAR',
                                'FAMILY HONOR',
                              ])
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: OrnateBanner(
                                    title: title,
                                    subtitle: 'Discover more together',
                                    height: 116,
                                    artwork: true,
                                    onTap: () => context.push(
                                      '/activity/${Uri.encodeComponent(title)}',
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  ],
                ),
              ),
            ),
          ],
        ),
        Positioned(
          right: 5,
          bottom: 148,
          child: RewardShortcut(
            emoji: '🎁',
            label: 'First Charge',
            onTap: () => showRechargeOffer(context),
          ),
        ),
        Positioned(
          right: 5,
          bottom: 42,
          child: RewardShortcut(
            emoji: '🌽',
            label: 'FARM',
            onTap: () => context.push('/activity/YoSo%20Garden'),
          ),
        ),
      ],
    );
  }

  Widget _topIcon(IconData icon, String label, VoidCallback onTap) => SizedBox(
    width: 48,
    child: IconButton(
      tooltip: label,
      padding: EdgeInsets.zero,
      onPressed: onTap,
      icon: Icon(icon, size: 24, color: ink),
    ),
  );
  List<ChatRoom> _mineRooms(LoungeState s) => s.rooms
      .where(
        (r) => mineFilter == 0
            ? s.visitedRooms.contains(r.id)
            : mineFilter == 1
            ? s.followedRooms.contains(r.id)
            : r.owner,
      )
      .toList();
  Widget _roomList(List<ChatRoom> rooms) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    sliver: SliverList.builder(
      itemCount: rooms.length,
      itemBuilder: (context, i) => RoomTile(room: rooms[i]),
    ),
  );
  void _myRoom(LoungeState s) {
    final own = s.rooms.where((r) => r.owner).firstOrNull;
    context.push(own == null ? '/create-room' : '/room/${own.id}');
  }
}

class RoomTile extends ConsumerWidget {
  const RoomTile({required this.room, super.key});
  final ChatRoom room;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => context.push('/room/${room.id}'),
      child: Container(
        padding: const EdgeInsets.all(10),
        constraints: BoxConstraints(minHeight: room.style == 1 ? 110 : 102),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: room.style == 1
                ? const [Color(0xFF72C9F3), Color(0xFF487DB9)]
                : const [Color(0xFFFFFEF6), Color(0xFFFFF2BA)],
          ),
          border: Border.all(
            color: room.style == 1
                ? const Color(0xFFE7BD48)
                : const Color(0xFFF5EBCF),
            width: room.style == 1 ? 3 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Avatar(
              room.avatar,
              size: 80,
              color: [
                cream,
                const Color(0xFF43B79A),
                const Color(0xFFDCCCF4),
                const Color(0xFFFFD4E5),
                const Color(0xFF9BDDE7),
              ][room.style % 5],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(room.country, style: const TextStyle(fontSize: 13)),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          room.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: room.style == 1
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: gold,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '♫ ${room.people}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    room.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: room.style == 1 ? Colors.white : ink,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    room.style == 1 ? '🏅 100  ·  SVIP2' : 'ID:${room.id}',
                    style: TextStyle(
                      fontSize: 12,
                      color: room.style == 1
                          ? const Color(0xFFFFE397)
                          : const Color(0xFF776A50),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class SearchView extends ConsumerStatefulWidget {
  const SearchView({super.key});
  @override
  ConsumerState<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends ConsumerState<SearchView> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final rooms = ref
        .watch(loungeProvider)
        .requireValue
        .rooms
        .where(
          (r) =>
              '${r.id} ${r.name}'.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
    return LoungeScaffold(
      title: 'Search',
      golden: true,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: true,
              onChanged: (v) => setState(() => query = v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search room name or ID',
                filled: true,
                fillColor: cream,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(24)),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: rooms.isEmpty
                ? const EmptyState(label: 'No matching rooms')
                : ListView(
                    padding: const EdgeInsets.all(12),
                    children: [for (final room in rooms) RoomTile(room: room)],
                  ),
          ),
        ],
      ),
    );
  }
}

class CreateRoomView extends ConsumerStatefulWidget {
  const CreateRoomView({super.key});
  @override
  ConsumerState<CreateRoomView> createState() => _CreateRoomViewState();
}

class _CreateRoomViewState extends ConsumerState<CreateRoomView> {
  final name = TextEditingController(),
      description = TextEditingController(text: 'welcome home');
  String avatar = '🎧';
  bool saving = false;
  @override
  void dispose() {
    name.dispose();
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LoungeScaffold(
    title: 'Create your room',
    golden: true,
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: GestureDetector(
            onTap: () async {
              final choice = await chooseAvatar(context);
              if (choice != null) setState(() => avatar = choice);
            },
            child: Avatar(avatar, size: 100),
          ),
        ),
        const SizedBox(height: 32),
        TextField(
          controller: name,
          maxLength: 30,
          decoration: const InputDecoration(
            labelText: 'Room name',
            hintText: 'A place for your people',
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: description,
          maxLength: 120,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Room announcement'),
        ),
        const SizedBox(height: 30),
        GoldButton(
          label: saving ? 'Creating…' : 'Create room',
          onTap: saving
              ? null
              : () async {
                  setState(() => saving = true);
                  final ok = await perform(
                    context,
                    () => ref
                        .read(loungeProvider.notifier)
                        .createRoom(name.text, description.text, avatar),
                  );
                  if (!context.mounted) return;
                  setState(() => saving = false);
                  if (ok) {
                    final room = ref
                        .read(loungeProvider)
                        .requireValue
                        .rooms
                        .first;
                    context.pushReplacement('/room/${room.id}');
                  }
                },
        ),
      ],
    ),
  );
}

Future<void> showDailyReward(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => Consumer(
    builder: (context, ref, _) {
      final s = ref.watch(loungeProvider).requireValue;
      final claimed =
          s.lastCheckIn == DateTime.now().toIso8601String().substring(0, 10);
      const rewards = [
        ('👑', '1 days'),
        ('🪙', 'x1000'),
        ('hello', '1 days'),
        ('🪽', '1 days'),
        ('hello', '1 days'),
        ('🏎️', '1 days'),
        ('🪙', 'x5000'),
      ];
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 30),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Stack(
          children: [
            const Positioned.fill(
              child: ReferenceArt(
                'ic_bg_daily_vr_dialog.png',
                fit: BoxFit.fill,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 110,
                  padding: const EdgeInsets.fromLTRB(14, 40, 4, 4),
                  decoration: const BoxDecoration(),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Sign-in Reward',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 21,
                                height: 1.1,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Sign in for 7 consecutive days\nto get a surprise~',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                height: 1.1,
                                color: ink,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                          tooltip: 'Close reward',
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.cancel_outlined,
                            color: Colors.white,
                            size: 25,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      LayoutBuilder(
                        builder: (context, c) {
                          final width = (c.maxWidth - 21) / 4;
                          return Wrap(
                            spacing: 7,
                            runSpacing: 8,
                            children: [
                              for (var i = 0; i < 7; i++)
                                Container(
                                  width: i == 6 ? width * 2 + 7 : width,
                                  height: 98,
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFCF6EA),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: i + 1 <= s.checkInDays
                                          ? const Color(0xFFF3BD51)
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: Stack(
                                    children: [
                                      Positioned(
                                        top: 0,
                                        left: 0,
                                        child: Container(
                                          width: 21,
                                          height: 16,
                                          alignment: Alignment.center,
                                          decoration: const BoxDecoration(
                                            gradient: goldGradient,
                                            borderRadius: BorderRadius.only(
                                              bottomRight: Radius.circular(6),
                                            ),
                                          ),
                                          child: Text(
                                            '${i + 1}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            if (rewards[i].$1 == 'hello')
                                              Container(
                                                width: 44,
                                                height: 38,
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                  color: i == 2
                                                      ? const Color(0xFF211147)
                                                      : const Color(0xFF2E604C),
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xFFE7B957,
                                                    ),
                                                    width: 2,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: const Text(
                                                  'hello',
                                                  style: TextStyle(
                                                    fontFamily: 'serif',
                                                    color: Colors.white,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              )
                                            else
                                              Text(
                                                rewards[i].$1,
                                                style: const TextStyle(
                                                  fontSize: 33,
                                                  height: 1.1,
                                                ),
                                              ),
                                            const SizedBox(height: 10),
                                            Text(
                                              rewards[i].$2,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFF694B2C),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 26),
                      GoldButton(
                        label: claimed ? 'Signed in today ✓' : 'Sign in',
                        foreground: Colors.white,
                        onTap: claimed
                            ? null
                            : () => perform(
                                context,
                                () =>
                                    ref.read(loungeProvider.notifier).checkIn(),
                                success: 'Daily reward added!',
                              ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Note: If the sign-in is interrupted, sign-in will start again from the\nfirst day',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 9, color: ink),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  ),
);
