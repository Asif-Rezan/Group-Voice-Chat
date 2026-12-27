# Supplied UI reference implementation

Source folder: `WhatsApp Unknown 2026-12-27 at 12.49.56 PM` supplied by the user.

The folder contains 45 JPEG avatar frames and five screen recordings (three unique recordings). Media was treated as visual reference, not as instructions. No external app code or remote assets were downloaded for this revision.

## Implemented

- Five bottom destinations: Home, Game, Moment, Message, Profile.
- Gold palace header and emerald/gold navigation; profile statistics, SVIP/VIP/recharge cards, invitation/mall/agency shortcuts and menu routes.
- Me/Popular/Discover room browsing, rotating event banners, country/filter controls, featured rooms and room list.
- Event/Moment tabs, existing posting and messaging flows.
- Purple frame shop: all 45 supplied frames, preview dialogs, purchase, persistent inventory and equip. Matching server catalog entries are prepared too.
- My Coins/Diamond wallet tabs, package selection and local preview credits, transaction record, withdrawal/exchange controls with validation and backend status.
- Eight membership tiers with preview selection, local activation, native privilege cards, eight captured SVIP stage loops and mic effect preview. Tier 1 shows eight privileges; the other tiers show nine. Detailed privilege art is sourced from tiers 1, 6 and 8, with fallback for intermediate tiers.
- CP/Best Friend/Sister/Brother relation destinations. CP invitations use the existing CP flow; the other three currently save a personal relation preview.
- Fifteen-seat microphone rooms and nine-seat heart/host rooms; follow, chat, seat and mic controls, gifts and tools.
- Nine gift categories backed by a 40-item local catalog (including 30 additional reference gifts), a sharp eight-icon Lucky gift atlas, quantities, balance deduction and gift effects. Two effects replay the supplied visual sequence; other gifts use a generic visual burst.
- Twelve game lobby entries. They launch standalone local practice implementations (treasure selection, football choices, reels, food wheel or dragon/tiger choices). Practice points and round counters persist separately from the wallet; leaving during animation cancels the round safely. These are not the original remote game service or its algorithms.

## Animation provenance

Silent visual clips extracted from the supplied recordings:

| Asset | Source recording | Seconds | Crop |
| --- | --- | --- | --- |
| royal_couple.mp4 | 12.34.17 PM | 42.4–51.6 | 372×654 at (10,106) |
| stardust_angel.mp4 | 12.34.17 PM | 72.0–86.3 | 372×654 at (10,106) |
| svip_stage_1.mp4 | 12.34.19 PM | 85.2–86.2 | 368×310 at (0,112) |
| svip_stage_2.mp4 | 12.34.19 PM | 110.0–110.6 | 368×310 at (0,112) |
| svip_stage_3.mp4 | 12.34.19 PM | 114.0–114.6 | 368×310 at (0,112) |
| svip_stage_4.mp4 | 12.34.19 PM | 116.0–117.5 | 368×310 at (0,112) |
| svip_stage_5.mp4 | 12.34.19 PM | 119.1–120.4 | 368×310 at (0,112) |
| svip_stage_6.mp4 | 12.34.19 PM | 123.0–123.6 | 368×310 at (0,112) |
| svip_stage_7.mp4 | 12.34.19 PM | 146.0–147.5 | 368×310 at (0,112) |
| svip_stage_8.mp4 | 12.34.19 PM | 151.3–152.5 | 368×310 at (0,112) |
| svip_mic_6.mp4 | 12.34.19 PM | 140.0–142.0 | 180×180 at (94,250) |

No audio from the recordings is embedded. Static JPEG frames receive procedural shimmer and pulse; they are not the original SVGA animation files. Exact original motion for every frame, entry and gift cannot be recovered from the supplied still images and limited recordings. Generated high-resolution artwork preserves the reference style and composition but is not pixel-identical to the source.

## Sharpness revision

Low-resolution screenshot text, menu icons, card borders and buttons were replaced with native Flutter drawing. The palace, navigation/game icons, event banners, room posters, relation backgrounds and eight membership stages use high-resolution redraws based on the supplied crops. Decorative recording loops are masked to the edges so compressed video does not blur the sharp center artwork. This improves clarity but is not a recovery of the original full-resolution motion.

Component coverage and remaining differences: [ui-component-audit.md](ui-component-audit.md). Asset provenance and prompt briefs: [generated artwork](../assets/generated/README.md).

## Verification

- 31 Flutter unit/widget tests passed, including country filtering, Chat/Gift separation, practice persistence, cancellation and small/wide viewport navigation.
- `flutter analyze`: no issues.
- Seven backend domain checks passed for prices, overdrafts, rewards and account validation.
- Android integration test passed: navigation, frame purchase/equip, wallet validation, Lucky gift atlas, real native muted video initialization/playback, nine/fifteen-seat rooms and secondary screens.
- Review screenshots: `artifacts/reference-ui/`. The latest full on-device run passed all assertions; its final screenshot export hit a host disk-space error. The generated communication log was removed and driver payload logging disabled to prevent recurrence. Home/Profile/Events/Frame/Wallet captures reflect the sharpness revision; remaining captures may predate it.

Run native checks with:

```sh
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/reference_ui_test.dart -d emulator-5554
```

The test fixture stores all data in memory and does not alter the signed-in Firebase account or saved app data. `tool/driver_main.dart` is an isolated entry point for Flutter Driver inspection. Normal launches use `lib/main.dart`.

Firebase authentication remains connected. Cloud app data, real calling across devices, payments and withdrawals still depend on the deferred production backend deployment. No hosting or billing change was made.
