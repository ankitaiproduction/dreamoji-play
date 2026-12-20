#!/usr/bin/env bash
# Adds the AGP 8 "namespace" value to old Flutter plugins that lack it.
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
  echo "Adding namespace $NS to $GRADLE"
  sed -i "0,/android {/s//android {\n    namespace \"$NS\"/" "$GRADLE"
  if grep -q 'namespace' "$GRADLE"; then
    COUNT=$((COUNT + 1))
  else
    echo "WARNING: could not patch $GRADLE"
  fi
done < <(find "$CACHE" -maxdepth 4 -path '*/android/build.gradle')

echo "Patched $COUNT package(s)."
