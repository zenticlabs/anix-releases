#!/usr/bin/env bash
# Builds what goes out to people: `flutter build` in a copy of the project,
# always in the same folder, whatever computer builds it. It also gives the app
# the address of AniX's own forum.
#
#   tool/release/build.sh apk --release --flavor github …
#   tool/release/build.sh appbundle --release --flavor play …
#
# The result comes to build/app/outputs/, as it does without this.
set -euo pipefail

root="$(cd "$(dirname "$0")/../.." && pwd)"
copy=/var/tmp/anix
forum=https://forum.anixapp.workers.dev
mkdir -p -m 700 "$copy"
[[ -O "$copy" ]] || { echo "$copy belongs to someone else." >&2; exit 1; }

# What git ignores is neither copied nor deleted there: the last build stays, so the next one is quick.
rsync -a --delete --filter=':- .gitignore' --exclude='/.*/' --exclude=/server --exclude=/store "$root/" "$copy/"
if [[ -f "$root/android/key.properties" ]]; then
  ln -sfn "$root/android/key.properties" "$copy/android/key.properties"
fi

rm -rf "$copy/build/app/outputs"
(cd "$copy" && flutter build "$@" "--dart-define=ANIX_FORUM_URL=$forum")

# How many lines of the app have a text. It never stops at the first: `unzip`
# would fail, and the check with it.
count() { unzip -p "$1" | grep -caF "$2" || true; }

while IFS= read -r -d '' app; do
  if [[ "$(count "$app" "$HOME")" != 0 ]]; then
    echo "The app has a path of this computer: $app" >&2
    exit 1
  fi
  if [[ "$(count "$app" "$forum")" == 0 ]]; then
    echo "The app has no address of AniX's forum: $app" >&2
    exit 1
  fi
done < <(find "$copy/build/app/outputs" \( -name '*.apk' -o -name '*.aab' \) -print0)

mkdir -p "$root/build/app/outputs"
rsync -a "$copy/build/app/outputs/" "$root/build/app/outputs/"
