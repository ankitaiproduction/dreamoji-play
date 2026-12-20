#!/usr/bin/env bash
# Repairs old Flutter plugins so they build with Android Gradle Plugin 8:
# 1. adds the "namespace" that AGP 8 requires
# 2. raises compileSdk so newer AndroidX libraries are accepted
# 3. aligns the Java target with the Kotlin target
set -e

CACHE="$HOME/.pub-cache/hosted/pub.dev"
COUNT=0

while IFS= read -r GRADLE; do
  PKG=$(dirname "$(dirname "$GRADLE")")
  MANIFEST="$PKG/android/src/main/AndroidManifest.xml"
  [ -f "$MANIFEST" ] || continue
  grep -q 'namespace' "$GRADLE" && continue
  NS=$(grep -o 'package="[^"]*"' "$MANIFEST" | head -n 1 | sed 's/package="//; s/"//')
  [ -n "$NS" ] || continue
  echo "Patching $GRADLE"
  sed -i "0,/android {/s//android {\n    namespace \"$NS\"/" "$GRADLE"
  sed -i 's/compileSdkVersion 33/compileSdkVersion 35/' "$GRADLE"
  sed -i 's/compileSdk 33/compileSdk 35/' "$GRADLE"
  cat >> "$GRADLE" <<'GRADLE_EOF'

// Added by the Dreamoji Play CI build.
android {
    compileSdk 35
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }
}
GRADLE_EOF
  COUNT=$((COUNT + 1))
done < <(find "$CACHE" -maxdepth 4 -path '*/android/build.gradle')

echo "Patched $COUNT package(s)."