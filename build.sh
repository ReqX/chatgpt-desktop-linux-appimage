#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 5 ]]; then
  echo 'Usage: build.sh DEB APPIMAGETOOL RUNTIME OUTPUT-DIR OWNER/REPO' >&2
  exit 2
fi
source_url=https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_amd64.deb
deb=$(realpath "$1")
tool=$(realpath "$2")
runtime=$(realpath "$3")
mkdir -p "$4"
out=$(realpath "$4")
repo=$5
asset=ChatGPT-Desktop-x86_64.AppImage
[[ $repo =~ ^[A-Za-z0-9-]+/[A-Za-z0-9._-]+$ ]]
[[ $(dpkg-deb -f "$deb" Package) == chatgpt ]]
[[ $(dpkg-deb -f "$deb" Architecture) == amd64 ]]
version=$(dpkg-deb -f "$deb" Version)
[[ $version =~ ^[0-9]+(\.[0-9]+)+$ ]]
printf '%s  %s\n' e8c1169c4af66c3184d7ee110713d4be04befe671fa358e2c1591ee840553b03 "$tool" \
  617aa77314d57c8b8e4fae9c3f0b35af7b30d5529cb69e98f64f92510ed98a46 "$runtime" | sha256sum -c -
command -v zsyncmake >/dev/null
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
appdir=$work/AppDir
mkdir "$appdir"
dpkg-deb -x "$deb" "$work/vendor"
mv "$work/vendor/usr/lib/chatgpt" "$appdir/chatgpt"
[[ -x $appdir/chatgpt/ChatGPT && -x $appdir/chatgpt/resources/codex ]]
install -m 644 "$appdir/chatgpt/resources/icon-chatgpt.png" "$appdir/chatgpt.png"
cat > "$appdir/chatgpt.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=ChatGPT
Comment=ChatGPT and Codex desktop client
Exec=chatgpt %U
Icon=chatgpt
Categories=Utility;Development;
MimeType=x-scheme-handler/codex;
X-AppImage-Version=$version
EOF
cat > "$appdir/AppRun" <<'EOF'
#!/bin/sh
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
exec "$here/chatgpt/ChatGPT" "$@"
EOF
chmod +x "$appdir/AppRun"
owner=${repo%/*}
name=${repo#*/}
info="gh-releases-zsync|$owner|$name|latest|$asset.zsync"
(cd "$work" && ARCH=x86_64 VERSION="$version" "$tool" --appimage-extract-and-run \
  --runtime-file "$runtime" --no-appstream --updateinformation "$info" \
  "$appdir" "$out/$asset")
cd "$out"
# Generate the control file in the release directory ourselves: appimagetool
# writes its sidecar relative to its working directory, not the output path.
zsyncmake -u "$asset" -o "$asset.zsync" "$asset"
readelf --string-dump=.upd_info --wide "$asset" | grep -F -- "$info"
size=$(stat -c %s "$asset")
read -r sha1 _ < <(sha1sum "$asset")
[[ $(awk '/^Length:/ {print $2; exit}' "$asset.zsync") == "$size" ]]
[[ $(awk '/^SHA-1:/ {print $2; exit}' "$asset.zsync") == "$sha1" ]]
[[ $(awk '/^URL:/ {print $2; exit}' "$asset.zsync") == "$asset" ]]
sha256sum "$asset" > "$asset.sha256"
read -r sha256 _ < "$asset.sha256"
read -r vendor_sha256 _ < <(sha256sum "$deb")
jq -n --arg version "$version" --arg source "$source_url" --arg source_sha256 "$vendor_sha256" \
  --arg sha256 "$sha256" '{version:$version,source:$source,source_sha256:$source_sha256,sha256:$sha256}' > provenance.json
