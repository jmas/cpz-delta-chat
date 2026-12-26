#!/bin/sh
# Fetches the pinned deltachat-rpc-server binary for arm64 (static musl).
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
out=${1:-$root/build}
url=https://github.com/deltachat/deltachat-core-rust/releases/download/v2.73.0/deltachat-rpc-server-aarch64-linux
sha=7d963f769909003a796dcb8d2d5f30123b0c505e84db24d9bacc39ebb288bc54
file=$out/deltachat-rpc-server
hash() {
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$1" | awk '{print $1}'
    else
        shasum -a 256 "$1" | awk '{print $1}'
    fi
}
if [ -f "$file" ] && [ "$(hash "$file")" = "$sha" ]; then
    exit 0
fi
mkdir -p "$out"
curl -fsSL --retry 3 --retry-delay 2 -o "$file.part" "$url"
got=$(hash "$file.part")
if [ "$got" != "$sha" ]; then
    rm -f "$file.part"
    echo "deltachat-rpc-server: SHA-256 mismatch (got $got)" >&2
    exit 1
fi
chmod 0755 "$file.part"
mv "$file.part" "$file"
echo "fetched $file"
