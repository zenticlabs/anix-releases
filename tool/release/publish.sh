#!/usr/bin/env bash
# Publishes a new public version (installs from outside a store): bumps pubspec's
# version, builds the arm64 release APK (signed with the release key),
# uploads it with latest.json to a GitHub release of
# AppConfig.updateRepository, then commits and tags the bump.
# The app finds latest.json and offers the update in-app.
#
#   tool/release/publish.sh <notes dir> [patch|minor|major|beta|stable|X.Y.Z[-beta.N]]
#
# beta: the next beta of the version in pubspec; stable: that version without
# "-beta.N". Installed apps compare only the build number, which always grows.
#
# <notes dir>: en.md, pt.md and es.md, what changed in each app language.
# The app shows the one matching its language (English otherwise); the
# GitHub release page shows all three, English first.
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$repo_root"

notes_dir="${1:?usage: publish.sh <notes dir> [patch|minor|major|beta|stable|X.Y.Z[-beta.N]]}"
bump="${2:-patch}"
for lang in en pt es; do
  [[ -s "$notes_dir/$lang.md" ]] || { echo "Missing or empty: $notes_dir/$lang.md" >&2; exit 1; }
done
notes_dir="$(realpath "$notes_dir")"

[[ -f android/key.properties ]] || {
  echo "android/key.properties is missing: run tool/release/create_keystore.sh first." >&2
  exit 1
}
command -v gh >/dev/null || { echo "gh (GitHub CLI) is not installed." >&2; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "Run 'gh auth login' first." >&2; exit 1; }
if [[ -n "$(git status --porcelain)" ]]; then
  echo "Commit or stash your changes first: the release must match a commit." >&2
  exit 1
fi

repo="$(sed -n "s/.*updateRepository = '\([^']*\)'.*/\1/p" lib/core/config/app_config.dart)"
[[ -n "$repo" ]] || { echo "AppConfig.updateRepository not found." >&2; exit 1; }

current="$(sed -n 's/^version: //p' pubspec.yaml)"
build="${current##*+}"
version="${current%+*}"
IFS=. read -r major minor patch <<<"${version%%-*}"
beta=""
[[ "$version" == *-beta.* ]] && beta="${version##*-beta.}"
if [[ -n "$beta" && "$bump" =~ ^(patch|minor|major)$ ]]; then
  echo "$version is a beta: use beta, stable or an exact version." >&2
  exit 1
fi
if [[ -z "$beta" && "$bump" =~ ^(beta|stable)$ ]]; then
  echo "$version isn't a beta: use an exact version such as 1.0.0-beta.1." >&2
  exit 1
fi
case "$bump" in
  major) name="$((major + 1)).0.0" ;;
  minor) name="$major.$((minor + 1)).0" ;;
  patch) name="$major.$minor.$((patch + 1))" ;;
  beta) name="$major.$minor.$patch-beta.$((beta + 1))" ;;
  stable) name="$major.$minor.$patch" ;;
  *)
    [[ "$bump" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-beta\.[0-9]+)?$ ]] || { echo "Unknown bump: $bump" >&2; exit 1; }
    name="$bump"
    ;;
esac
build=$((build + 1))
tag="v$name"
if git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
  echo "$tag was already published." >&2
  exit 1
fi
# The news a version shows are its own, never left over from another one.
news="$(sed -n "s/.*String news = '\([^']*\)'.*/\1/p" lib/core/config/app_config.dart)"
if [[ -n "$news" && "$news" != "$name" ]]; then
  echo "AppConfig.news has the news of $news, not of $name: empty it, or make new ones." >&2
  exit 1
fi
echo "Publishing $name (build $build) to $repo, was $current"

restore() { git checkout -- pubspec.yaml; }
trap restore ERR
sed -i "s/^version: .*/version: $name+$build/" pubspec.yaml

# The published source must match the APK. Only the main checkout has this
# script; elsewhere the release is made from the source as it is.
sync="$repo_root/tool/public/sync.sh"
if [[ -x "$sync" ]]; then "$sync" "AniX $name"; fi

tool/release/build.sh apk --release --flavor github --target-platform android-arm64
out="build/release"
rm -rf "$out" && mkdir -p "$out"
cp build/app/outputs/flutter-apk/app-github-release.apk "$out/anix.apk"

python3 - "$out" "$repo" "$tag" "$name" "$build" "$notes_dir" <<'EOF'
import hashlib, json, os, re, sys
out, repo, tag, name, build, notes_dir = sys.argv[1:]
apk = os.path.join(out, "anix.apk")
with open(apk, "rb") as f:
    sha = hashlib.sha256(f.read()).hexdigest()
notes = {}
for lang in ("en", "pt", "es"):
    with open(os.path.join(notes_dir, f"{lang}.md"), encoding="utf-8") as f:
        notes[lang] = f.read().strip()


def plain(text):
    """The notes for the app, which shows them without Markdown."""
    text = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", text)
    text = re.sub(r" (?:by|por) @\S+ (?:in|em|en) #\d+", "", text)
    text = re.sub(r" \(?#\d+\)?", "", text)
    text = re.sub(r"^#+ +", "", text, flags=re.M)
    text = re.sub(r"^[-*] ", "• ", text, flags=re.M)
    return re.sub(r"\*\*|`", "", text)


install = {
    "en": "**Install:** download `anix.apk` below and open it on your phone (Android 7.0+, 64-bit). "
    "Newer versions are then offered inside the app.",
    "pt": "**Instalar:** baixe o `anix.apk` abaixo e abra no celular (Android 7.0+, 64 bits). "
    "As próximas versões aparecem dentro do próprio app.",
    "es": "**Instalar:** descarga `anix.apk` abajo y ábrelo en el teléfono (Android 7.0+, 64 bits). "
    "Las próximas versiones aparecen dentro de la app.",
}
body = (
    f"{notes['en']}\n\n{install['en']}\n\n"
    f"## Português\n\n{notes['pt']}\n\n{install['pt']}\n\n"
    f"## Español\n\n{notes['es']}\n\n{install['es']}\n"
)
with open(os.path.join(out, "release-body.md"), "w", encoding="utf-8") as f:
    f.write(body)
manifest = {
    "versionCode": int(build),
    "versionName": name,
    "apkUrl": f"https://github.com/{repo}/releases/download/{tag}/anix.apk",
    "sha256": sha,
    "sizeBytes": os.path.getsize(apk),
    "notes": {lang: plain(text) for lang, text in notes.items()},
}
with open(os.path.join(out, "latest.json"), "w", encoding="utf-8") as f:
    # ASCII escapes: versions up to 1.6.0 misread UTF-8 accents here.
    json.dump(manifest, f, ensure_ascii=True, indent=2)
EOF

# Before the release, so its tag lands on this version's source.
if [[ -x "$sync" ]]; then
  public_copy="${ANIX_PUBLIC_DIR:-$repo_root/../AniX Open Source}"
  if git -C "$public_copy" remote get-url origin >/dev/null 2>&1; then
    git -C "$public_copy" push origin main
    # Only when both versions share a history: GitHub can't compare otherwise.
    git -C "$public_copy" fetch -q --force --tags origin
    previous="$(gh release view --repo "$repo" --json tagName --jq .tagName)"
    if git -C "$public_copy" merge-base --is-ancestor "$previous" HEAD; then
      printf '\n**Full Changelog:** [`%s...%s`](https://github.com/%s/compare/%s...%s)\n' \
        "$previous" "$tag" "$repo" "$previous" "$tag" >>"$out/release-body.md"
    fi
  else
    echo "The public copy has no remote: its source was not pushed." >&2
  fi
fi

# Never marked as a pre-release: GitHub would leave it out of "latest", where
# the app looks for updates.
gh release create "$tag" "$out/anix.apk" "$out/latest.json" \
  --repo "$repo" --title "AniX $name" --notes-file "$out/release-body.md" --latest
trap - ERR

git add pubspec.yaml
git commit -q -m "chore(release): $tag"
git tag "$tag"
echo
echo "Published $tag: https://github.com/$repo/releases/tag/$tag"
