#!/usr/bin/env bash
# Creates the release signing key once and writes android/key.properties.
# Run it yourself in a terminal: it asks for the password, which never
# leaves this machine. Back up the keystore and key.properties: an APK signed
# with another key can't update the app on anyone's phone.
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/../.." && pwd)"
props="$repo_root/android/key.properties"
keystore="${ANIX_KEYSTORE:-$HOME/.anix/anix-release.jks}"
alias_name="anix"

if [[ -e "$props" || -e "$keystore" ]]; then
  echo "A key already exists ($props or $keystore). Nothing to do." >&2
  exit 1
fi

read -r -s -p "Keystore password (6+ characters): " password; echo
read -r -s -p "Repeat the password: " again; echo
if [[ "$password" != "$again" || ${#password} -lt 6 ]]; then
  echo "Passwords differ or are shorter than 6 characters." >&2
  exit 1
fi

mkdir -p "$(dirname "$keystore")"
chmod 700 "$(dirname "$keystore")"
keytool -genkeypair -v \
  -keystore "$keystore" -storetype PKCS12 \
  -alias "$alias_name" -keyalg RSA -keysize 4096 -validity 10000 \
  -dname "CN=AniX" \
  -storepass "$password" -keypass "$password"

umask 077
cat > "$props" <<EOF
storeFile=$keystore
storePassword=$password
keyAlias=$alias_name
keyPassword=$password
EOF

echo
echo "Done. Back up these two files somewhere safe (cloud drive, USB stick):"
echo "  $keystore"
echo "  $props"
