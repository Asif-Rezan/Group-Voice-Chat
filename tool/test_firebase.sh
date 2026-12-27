#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [ -x '/opt/homebrew/opt/openjdk@25/bin/java' ]; then
 export JAVA_HOME='/opt/homebrew/opt/openjdk@25/libexec/openjdk.jdk/Contents/Home'
 export PATH="$JAVA_HOME/bin:$PATH"
elif [ -x '/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/java' ]; then
 export JAVA_HOME='/Applications/Android Studio.app/Contents/jbr/Contents/Home'
 export PATH="$JAVA_HOME/bin:$PATH"
fi
npm --prefix functions ci --no-audit --no-fund
npm --prefix functions test
npx --yes firebase-tools@16.0.1 emulators:exec --project demo-group-voice-chat --only auth,firestore,functions,storage 'npm --prefix functions run test:integration'
