# Connecting a backend

The app currently boots with `LocalLoungeRepository`, injected through `loungeRepositoryProvider`. Views call the ViewModel; they never read SharedPreferences or Dio directly.

## Repository boundary

`LoungeRepository` exposes:

- `load()` → initial/current `LoungeState`.
- `execute(LoungeCommand)` → state after an operation.
- `reset()` → local reset today; define explicit semantics for a remote implementation.
- `clear()` → clear adapter storage. It is not exposed as a remote account-delete action.

Commands are sealed, typed domain objects (`CreateRoom`, `SendGift`, `PublishMoment`, `PurchaseItem`, etc.). A future remote repository should switch on command type, call the appropriate endpoint and return the updated state. Do **not** execute local wallet rules as authorization for real transactions. The server must validate and own wallet balances, inventory, membership and reward claims.

For example, `SendGift(roomId, gift, quantity)` should become a server request containing the gift **ID** and quantity. The server resolves the price, validates the balance and returns the authoritative wallet/event result. Use request IDs/idempotency keys and atomic database transactions for financial-like operations. Domain `LoungeActions` implements deterministic local simulations only.

Inject the new repository at the composition point:

```dart
ProviderScope(
  overrides: [
    loungeRepositoryProvider.overrideWith(
      (ref) => RemoteLoungeRepository(ref.watch(dioProvider)),
    ),
  ],
  child: const VoiceChatApp(),
)
```

`RemoteLoungeRepository` above is an adapter you implement, not a class included in this prototype. `dioProvider` already supplies timeouts, JSON accept headers and disposal. Set its public base URL with:

```sh
flutter run --dart-define=API_BASE_URL=https://api.example.com
```

Dart defines are extractable build configuration. Keep private service keys on the server. Add token handling using established OAuth/auth libraries and platform secure storage when connecting real login; do not save credentials in the current snapshot.

## Suggested integration stages

1. Split the aggregate remote adapter internally into auth/profile, rooms, social/chat and wallet API clients. Keep typed commands so views remain unchanged.
2. Replace the local sign-in preview with real OAuth and session expiry handling. The current local user ID is a demo identity. `AuthRepository` separately defines password setup/verification and recovery; replace its local adapter via `authRepositoryProvider`. The local adapter stores a salted PBKDF2 verifier and displays an expiring demo code on-device. It is not production identity verification.
3. Fetch paginated rooms, moments and messages; introduce per-feature state/pagination as real datasets grow. The current aggregate snapshot is intentionally small and local.
4. Connect a supported realtime voice SDK. Request mic access only when joining a microphone seat. Add server room tokens, presence, seat ownership, mute and disconnect lifecycle handling. `roomSessionProvider` currently holds simulation state; it never opens the microphone.
5. Stream chat/presence/events and invalidate or update Riverpod state from that transport. Add cancellation and reconnection.
6. Connect real payments only after server receipt verification and idempotent fulfillment exist. Replace `AddDemoCoins` entirely in production.
7. Replace emoji/image selection with a media repository/uploader and provide production localization and legal copy.

## Local persistence and migration

`LoungeSnapshot` in the data layer maps domain objects to a versioned JSON document (`lounge.snapshot.v1`). Any incompatible schema change must introduce a migration or a new storage key. Parse errors currently show the retry view; corrupted content is not silently discarded. Mutations wait for writes before publishing state so a failed write does not show a successful purchase.

For larger offline data, add a database implementation of `KeyValueStore` or replace the snapshot adapter with normalized repositories. Keep persistence DTOs out of widgets and domain entities.

## Tests

Use `MemoryStore` to exercise repository persistence without platform channels; override `loungeRepositoryProvider` for a fake remote API. `LoungeActions(clock: () => fixedTime)` makes daily rewards deterministic. Verify server rejection, expired sessions, retries and reconnect behavior when adding a remote adapter.
