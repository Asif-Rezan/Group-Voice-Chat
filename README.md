# Group-Voice-Chat

Flutter UI prototype based on the observed YoSo group voice chat flows. The focus is the yellow/gold interface, room lists, social tabs, profile cards and room interactions. All app data stays local for now. This is an independent prototype, not the original YoSo application.

## Run

Flutter **3.44.2** / Dart **3.12.2** was used for development.

```sh
flutter pub get
flutter run
```

Choose **Sign in with Google → Continue with local profile** to create a local profile. This button simulates the entry flow and does not connect to Google. After sign-out, continue with the saved profile or enter its local ID on Account Login. No password is needed or stored.

## Included screens and interactions

- Login, local signup, nickname/gender/birthday/avatar selection, searchable country picker.
- Room home with Mine / Party / Explore, search, visited/followed/owned rooms, room creation.
- Dark voice-room UI with 15 seats, seat lock/unlock for the host, seat selection, simulated mute, follow, room information, member list, chat, emoji, gifts, minimize and exit.
- Moments Hot / New tabs, 200-character composer, topics, local illustration picker, likes and deletion.
- Message / Friend tabs, notice/application views, contact and local conversations.
- Me, personal profile, profile editor, props, relationship card, album from moments.
- Wallet packages, **Add Demo Coins**, bills, inventory, Store / Dress-up categories and buy/equip state. An equipped frame adds a gold avatar border; the palace theme changes room colors.
- Daily sign-in streak, daily quest eligibility/reward claims, levels, sample rankings and local VIP/SVIP membership state.
- Local family name, partner nickname, verification request draft, speaker draft, garden interaction and a small sunshine activity.
- Settings, saved language preference, feedback drafts, sign-out and local-account reset.

Profiles, posts, messages, wallet ledger, inventory and settings persist across app restarts using a versioned JSON snapshot in SharedPreferences. Mutations are serialized and state is published only after a successful write.

## Architecture

```text
lib/
  app/                         # Application composition, GoRouter, theme
  core/
    config/                    # Public dart-define configuration
    errors/                    # User-facing application exceptions
    network/                   # Configurable Dio client for future APIs
    storage/                   # KeyValueStore contract and preferences adapter
  features/lounge/
    domain/
      models.dart              # Pure Dart entities
      lounge_actions.dart      # Pure business use cases with injectable clock
      lounge_command.dart      # Typed operations for local/remote adapters
      lounge_repository.dart   # Repository boundary
    data/
      local_lounge_repository.dart # Demo seed, local repository, JSON DTO mapping
    presentation/
      viewmodels/              # Riverpod dependency composition and AsyncNotifier
      views/                   # Auth, home, room, social, profile, wallet, activities
      widgets/                 # Shared gold UI, decorative painters, avatar, empty state
```

Flow: **View → Riverpod ViewModel → Repository command → domain use case → local persistence → new state**. Remote implementations can map typed commands to HTTP endpoints and return authoritative state without changing widgets. Domain code has no Flutter/Riverpod/Dio dependencies. See [backend integration notes](docs/BACKEND.md).

ScreenUtil handles scaled headings, with capped font scaling; layouts use available constraints and scroll where needed. Desktop/web render a centered phone-width interface matching the reference app. The reference uses a light theme, so this prototype intentionally follows that appearance.

## Scope and visual fidelity

The implementation follows the observed layouts and interactions, but does not reproduce every proprietary image or remote feature pixel for pixel. Decorative gold artwork is generated for this project; ornamental details and empty states are drawn in Flutter. Icons/avatars/product illustrations use local emoji and Material icons. No original APK assets, recordings or private API endpoints are included.

Live multi-user audio, actual microphone streaming, Google OAuth, real payments, server chat/presence, uploaded photos, translated UI strings, moderation and live event/leaderboard data remain integration work. Language selection saves a preference; copy currently stays English. A verification request and feedback are local drafts, not submissions to a service. All coins, memberships and purchases are simulations with no monetary value. Local persistence is for a prototype, not secure credential storage or a production database.

## Validate

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web
flutter build apk --debug
```

Tests cover persistent snapshots, concurrent purchases, storage-write failure, gift accounting, reward streaks, quest eligibility, room ownership, login navigation, mobile/desktop home layout, room controls, wallet crediting and secondary-screen rendering. GitHub Actions runs the formatter, analyzer, tests and web build.

Android, iOS and Web runners are included. Android was exercised on the API 36 emulator. iOS signing/build has not been validated. Update the `com.example.group_voice_chat` identifier and release signing before distribution.
