#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Authenticate as the project owner first. No Hosting deployment is performed.
npx --yes firebase-tools projects:list
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure --project=group-voice-chat-9d909 --platforms=android --android-package-name=com.example.group_voice_chat --out=lib/firebase_options.dart
printf '\nEnable Google and Email/Password in Firebase Authentication, and register the Android signing SHA-1/SHA-256.\n'
