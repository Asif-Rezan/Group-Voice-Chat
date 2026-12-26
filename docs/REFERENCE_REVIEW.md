# Reference review

The YoSo app already open in Android Studio’s API 36 emulator was inspected through the visible UI. The initial pass used visible UI inspection. A later pass read selected plain PNG/WebP image resources from the locally installed app to improve visual matching; no original application code, audio/video or private endpoint inspection was used.

Observed screens: signup (gender, nickname, birthday, country/region, invite code), country list, Google/account entry screen, account login form, daily sign-in/newcomer/recharge overlays, Mine/Party/Explore, room list, Moments empty state/composer, Message/Friend, Me, personal profile/edit fields, wallet, Store, mission center, settings, and an official/community voice room with gift and exit overlays.

Visual anchors:

- Gold decorative header fading into white, lantern/star/crescent accents.
- Compact top category tabs, four bottom navigation destinations.
- Rounded pale yellow room rows, country/name, participant pill, ID and description.
- Ornate ranking/CP/SVIP/VIP promotional surfaces.
- Dark galaxy room, 5 × 3 circular seats, gold toolbar, gift bottom sheet.
- Soft gray pill-shaped signup fields and gradient action buttons.
- Wallet balance card and 3 × 2 recharge package grid.
- Store category strip and 2-column catalog with persistent purchase footer.

Some remote content loaded slowly or initially appeared empty. This project uses deterministic local sample data and reference image resources and project-generated fallback artwork. Family/CP/verification/events/games have explicit local previews; they do not claim to reproduce unseen server behavior. Language choice is persisted without claiming full translation support. A second review included the password-based Account login, Contact us feedback form, Security → Set login password, nickname/signature confirmation dialogs, and the fully loaded daily reward grid. Account login now includes the reference password form; local password setup and a requested forgot-password/code/reset flow are implemented separately. The visible reference login did not expose a direct forgot-password link, so that recovery UI is a clearly local addition rather than a claimed pixel match.

## Second comparison pass

Adjusted the home header to a compact 52px row with natural-width category labels and 48px search/home controls; room cards now use the reference’s taller proportions. Replaced generic bottom icons with drawn room/party/message/flame glyphs. Added a project-generated gold filigree/lantern header and mission illustration, plus the requested original app emblem on login and Android/iOS/Web launcher assets.

Daily rewards use four tiles on the first row and three on the second (day 7 spans two columns), with the observed frame/bubble/car and 1000/5000 coin labels. Recharge/newcomer panels and the floating First Charge/Farm shortcuts are present. Local reward items remain in the demo inventory rather than implementing production timed entitlement expiry.

The reference Security screen exposes Set login password, with ID label, new/re-enter fields and a Confirm button. Those screens now exist along with a local ID/password login and explicit local recovery flow. Nickname/signature editors use a centered two-action confirmation layout. The Contact us/Feedback form now has Event Description and How to contact you fields.

This review does not certify every remote screen or proprietary illustration as pixel-identical. Generic activity previews, emoji illustrations, and independent generated artwork remain deliberate local substitutes. The original service’s network-dependent behavior cannot be inferred from screens that were unavailable or not exposed to this account.
