# Group-Voice-Chat

**Latest UI revision:** supplied image/video references now drive the five-tab palace/emerald/purple interface. High-resolution generated artwork replaces blurry screen crops. See [implementation and limitations](docs/reference-ui-review.md) and [artwork prompts](assets/generated/README.md). Android interaction screenshots are in `artifacts/reference-ui/`.

Flutter Android app based on observed group voice chat flows. Firebase Google and email/password authentication are connected to `group-voice-chat-9d909`. This is an independent implementation.

## Current Firebase setup

Default runs use real Firebase identity and per-account local preview data. Google Android OAuth and debug signing fingerprints are configured. Email signup and login were verified against Firebase with a temporary account, then deleted. The user confirmed successful Google login on the Android emulator.

The prepared Cloud Functions, Firestore/Storage rules and WebRTC signaling backend are in this repository. They have not been deployed: billing is deferred. Run with `--dart-define=USE_CLOUD_BACKEND=true` only after provisioning and deploying that backend. Multi-device calling, TURN connectivity and cloud data are not available in the default local preview. No Hosting deployment is configured.

Validation: 31 Flutter tests, 7 backend domain tests and 4 Firebase emulator integration tests passed. Backend tests cover authorization, room seat ownership, idempotent wallet operations and messaging access.

For an explicitly offline demo, use `flutter run --dart-define=DEMO_MODE=true`. The older prototype notes below describe that demo mode.

## Earlier offline prototype tracker (historical)

**Current state:** runnable local prototype with Riverpod MVVM/Clean Architecture. Core flows work locally. A complete pixel-by-pixel match of every YoSo screen is **not yet certified**; remaining visual and backend work is listed below.

| Area | Progress |
| --- | --- |
| Flutter foundation | Complete: Android/iOS/Web runners, Riverpod, ScreenUtil, GoRouter, Dio configuration, shared storage |
| Architecture | Complete for this prototype: pure domain entities/use cases, typed repository commands, data adapters, ViewModels and views |
| Login / registration | Local profile flow, searchable country picker, avatar/gender/birthday fields and saved-profile sign-in implemented |
| Password flows | Account ID/password login, Security → Set login password, local code/recovery/reset implemented; salted verifier persistence tested |
| Room experience | Mine/Party/Explore, search/create, 15 seats, host locks, simulated mic, chat, emoji, gifts, follow, minimize/exit implemented |
| Social / profile | Moments create/like/delete, local conversations, profile editing, props, relationships and settings implemented |
| Economy / activities | Demo wallet/ledger, buy/equip, sign-in rewards, newcomer/recharge panels, seven quest categories and local activity previews implemented |
| Branding | Generated original logo applied to login/info and Android adaptive/legacy, iOS and Web icons |
| Reference artwork | Selected local reference image resources integrated for header, bottom tabs, empty states, cards, wallet, store tabs, mission/reward panels and menu icons |
| UI comparison | Login, registration, country selection, home tabs, room, gift/exit panels, profile, wallet, store, quests, settings, feedback and password screens reviewed; full remaining-route audit pending |
| Automated checks | Latest source: **20 tests passed**, analyzer clean; formatter and diff checks pass |
| Android artifact | Final debug APK build succeeded |
| Web artifact | Final release Web build succeeded |
| Device check | App built and launched on Android API 36 emulator; live runtime and navigation checked during this session |
| Backend / production services | Not connected; repositories are prepared for replacement with remote adapters |

### Progress log

- **Foundation:** created the Flutter project and feature-based MVVM/Clean Architecture starter.
- **First app milestone:** built and pushed the local YoSo-style room/social/profile/wallet prototype (`2ece90b`).
- **Branding pass:** generated an independent voice/chat emblem and generated the platform launcher assets from it.
- **Reference comparison pass:** corrected tab spacing, card proportions, icons, password fields, centered edit dialogs, feedback fields, settings details and reward-grid structure.
- **Local authentication pass:** added password setup/verification and expiring one-time recovery codes without saving plaintext passwords.
- **Visual resource pass:** replaced several drawn/emoji substitutes with selected plain image resources from the locally installed reference app. Details are in [ASSETS.md](docs/ASSETS.md).
- **Validation pass:** added persistence/accounting/reward/authentication tests and small-phone/desktop/secondary-route/overlay checks. **20 tests currently pass.**
- **Handoff:** progress, limitations and the next work are tracked here; this session stops after committing and pushing the current update to `main` as requested.

### Future tasks — resume from this checklist

- [ ] Complete a side-by-side pixel audit of **every** reference route and state, including empty/loading/error/keyboard states and pages not accessible during this review.
- [ ] Finish remaining visual differences in remote promotional banners, user photos, gift/product previews, animations and event-specific pages. Keep the requested original app logo.
- [ ] Review Family, CP/relationships, verification, membership privileges, full PK/game flows and other nested screens against the live reference; current versions include local previews.
- [ ] Implement timed entitlement expiry for the reference’s 1-day/3-day/7-day reward items; demo inventory currently retains claimed items.
- [ ] Replace local illustration selection with device media picking/upload adapters and profile/album image management.
- [ ] Add localization resources; language selection currently saves a preference while copy stays English.
- [ ] Connect real Google OAuth, server sessions, password setup/login and email/SMS recovery through `AuthRepository`.
- [ ] Connect room/profile/social/wallet APIs through `LoungeRepository`; add pagination and per-feature realtime state as data grows.
- [ ] Connect a voice RTC SDK, microphone permissions, server-issued room tokens, presence, seat ownership, reconnect handling and background lifecycle behavior.
- [ ] Connect server chat, notifications, moderation/reporting/blocking and actual friend/application workflows.
- [ ] Replace demo coin crediting with verified payments and server-authoritative, idempotent wallet/inventory/reward operations.
- [ ] Connect live leaderboards/events and complete the production Family/CP/verification/activity behavior.
- [ ] Split the small aggregate lounge state into focused feature repositories/ViewModels when introducing production datasets; consider a database for larger offline storage.
- [ ] Add remote-adapter failure/session-expiry/retry tests, integration tests and screenshot/golden baselines for the final reference UI.
- [ ] Validate iOS on a simulator/device; configure real bundle/application IDs, release signing, production policy copy and distribution assets.
- [ ] Check the GitHub Actions result for the latest `main` commit after this push.

For the next session, read this tracker, [REFERENCE_REVIEW.md](docs/REFERENCE_REVIEW.md), [BACKEND.md](docs/BACKEND.md) and [ASSETS.md](docs/ASSETS.md) before changing the implementation.

## Run

Flutter **3.44.2** / Dart **3.12.2** was used for development.

```sh
flutter pub get
flutter run
```

In `DEMO_MODE` only, choose **Sign in with Google → Continue with local profile** to create a local profile. This button simulates the entry flow and does not connect to Google. After sign-out, continue with the saved profile through the local Google preview, or use its local ID and configured test password on Account Login. Set a password in **Settings → Security → Set login password**. Forgot password opens a local verification-code/reset flow. Only a salted PBKDF2 verifier is saved; plaintext passwords are never stored. Recovery codes appear on-device because no email/SMS backend is connected.

## Included screens and interactions

- Login, password setup, local forgot-password/code/reset flow, local signup, nickname/gender/birthday/avatar selection, searchable country picker.
- Room home with Mine / Party / Explore, search, visited/followed/owned rooms, room creation.
- Dark voice-room UI with 15 seats, seat lock/unlock for the host, seat selection, simulated mute, follow, room information, member list, chat, emoji, gifts, minimize and exit.
- Moments Hot / New tabs, 200-character composer, topics, local illustration picker, likes and deletion.
- Message / Friend tabs, notice/application views, contact and local conversations.
- Me, personal profile, profile editor, props, relationship card, album from moments.
- Wallet packages, **Add Demo Coins**, bills, inventory, Store / Dress-up categories and buy/equip state. An equipped frame adds a gold avatar border; the palace theme changes room colors.
- Daily sign-in streak with the reference 4+3 gift grid, newcomer/recharge offer panels, daily quest eligibility/reward claims, levels, sample rankings and local VIP/SVIP membership state.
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
  features/auth/               # Auth repository, local verifier/code adapter, ViewModel, password UI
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

The implementation follows the observed layouts and interactions, but does not reproduce every proprietary image or remote feature pixel for pixel. The app emblem and fallback promotional artwork were generated for this project. Selected plain image resources from the locally installed reference app now supply the header, tab icons, membership cards, wallet, mission artwork, reward panels and empty-state graphic. Dynamic user avatars/product illustrations still use local demo content. No original application code, recordings, audio/video assets or private API endpoints are included. See [visual resource notes](docs/ASSETS.md).

Live multi-user audio, actual microphone streaming, Google OAuth, real payments, server chat/presence, uploaded photos, translated UI strings, moderation and live event/leaderboard data remain integration work. Language selection saves a preference; copy currently stays English. A verification request and feedback are local drafts, not submissions to a service. All coins, memberships and purchases are simulations with no monetary value. Local persistence is for a prototype, not secure credential storage or a production database.

## Branding

`assets/images/app_logo.png` is the project-generated voice/chat emblem. `BrandLogo` displays it on login and the information screen. Android legacy/adaptive icons, the iOS AppIcon catalog, and web/favicon assets are generated from the same source.

To regenerate launcher sizes after replacing the source artwork:

```sh
dart run flutter_launcher_icons
```

Configuration lives in `flutter_launcher_icons.yaml`. iOS icons are generated without alpha. The Android adaptive foreground has a safety inset for launcher masks.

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
