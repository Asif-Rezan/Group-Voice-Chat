# Prepared Android backend

Project: `group-voice-chat-9d909`; callable region: `asia-south1`.
Nothing in this directory has been deployed. Firebase Authentication is already enabled independently. Default Android builds use Firebase identity and local preview data.

After billing is enabled and deployment is authorized:

1. Create the production Firestore database and Storage bucket in the Firebase console. Choose locations deliberately; database locations cannot be changed in place.
2. Install dependencies with `npm ci` in this directory.
3. From the repository root, deploy only `functions,firestore,storage` using Firebase CLI. No Hosting configuration exists.
4. Configure a TURN service for reliable voice across mobile networks. `TURN_URLS` and `TURN_SHARED_SECRET` are server-only environment values. Keep credentials out of the Android app and source control.
5. Launch Android with `flutter run --dart-define=USE_CLOUD_BACKEND=true` and verify two accounts on separate devices.

`../tool/test_firebase.sh` runs domain and Firebase emulator integration tests against the isolated `demo-group-voice-chat` project. Firebase CLI 16 needs Java 25 for its emulators.

Real-money purchases, account deletion, push notification delivery and production-scale audio hosting remain unfinished. The current voice implementation is a small-room WebRTC mesh; it is not a managed SFU. Test device lifecycle, network changes and audio routing before release. Signing currently uses the development debug key; configure a release keystore and register its fingerprints before distributing a production build.
