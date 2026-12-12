#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq nix
# shellcheck shell=bash
# Updates sources.json to the latest Phoenix build, patcher commit, Sunbird
# loader and the fakenitro plugin.
set -euo pipefail
cd "$(dirname "$0")"

sri() {
  local hex="${1#sha256:}"
  nix hash convert --hash-algo sha256 --to sri "$hex" 2>/dev/null \
    || nix hash to-sri --type sha256 "$hex"
}

manifest=$(curl -fsSL 'https://updates.discord.com/distributions/phoenix/manifests/latest?platform=linux&arch=x64&channel=development')
version=$(jq -r '.full.host_version | map(tostring) | join(".")' <<<"$manifest")
url=$(jq -r '.full.url' <<<"$manifest")
hash=$(sri "$(jq -r '.full.package_sha256' <<<"$manifest")")

rev=$(curl -fsSL https://api.github.com/repos/Vendicated/DiscordPhoenixPatcher/commits/main | jq -r .sha)
patcherHash=$(nix flake prefetch --json "github:Vendicated/DiscordPhoenixPatcher/$rev" | jq -r .hash)

sunbirdRelease=$(curl -fsSL https://api.github.com/repos/sunbird-tools/sunbird/releases/latest)
sunbirdVersion=$(jq -r '.tag_name | ltrimstr("v")' <<<"$sunbirdRelease")
sunbirdAsset=$(jq -c '.assets[] | select(.name == "libphoenix-linux-x86_64.so")' <<<"$sunbirdRelease")
sunbirdUrl=$(jq -r .browser_download_url <<<"$sunbirdAsset")
sunbirdHash=$(sri "$(jq -r .digest <<<"$sunbirdAsset")")

pluginRelease=$(curl -fsSL https://api.github.com/repos/sunbird-tools/plugins/releases/latest)
fakenitroVersion=$(jq -r '.tag_name | ltrimstr("v")' <<<"$pluginRelease")
fakenitroAsset=$(jq -c '.assets[] | select(.name == "fakenitro.wasm")' <<<"$pluginRelease")
fakenitroUrl=$(jq -r .browser_download_url <<<"$fakenitroAsset")
fakenitroHash=$(sri "$(jq -r .digest <<<"$fakenitroAsset")")

jq -n \
  --arg version "$version" --arg url "$url" --arg hash "$hash" \
  --arg rev "$rev" --arg patcherHash "$patcherHash" \
  --arg sunbirdVersion "$sunbirdVersion" --arg sunbirdUrl "$sunbirdUrl" --arg sunbirdHash "$sunbirdHash" \
  --arg fakenitroVersion "$fakenitroVersion" --arg fakenitroUrl "$fakenitroUrl" --arg fakenitroHash "$fakenitroHash" \
  '{
    version: $version,
    url: $url,
    hash: $hash,
    patcher: { rev: $rev, hash: $patcherHash },
    sunbird: { version: $sunbirdVersion, url: $sunbirdUrl, hash: $sunbirdHash },
    fakenitro: { version: $fakenitroVersion, url: $fakenitroUrl, hash: $fakenitroHash }
  }' >sources.json

echo "discord-phoenix $version (patcher ${rev:0:7}, sunbird $sunbirdVersion, fakenitro $fakenitroVersion)"
