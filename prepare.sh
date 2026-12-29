#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
npm pack lamejs@1.2.1 --ignore-scripts --pack-destination "$tmp"
tar -xOzf "$tmp/lamejs-1.2.1.tgz" package/lame.min.js > app/src/main/assets/lame.min.js
cp "$tmp/lamejs-1.2.1.tgz" app/src/main/assets/lamejs-source.tgz
