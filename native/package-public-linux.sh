#!/bin/bash
# s137: PUBLIC-safe Linux/Deck package. BoogermanEngine only (clean-room
# interpreter + launcher, no ROM-derived code) - publishable; the user's dump
# stays local, loaded at runtime.
set -euo pipefail
cd "$(dirname "$0")"
[ -f build-linux/BoogermanEngine ] || { echo "missing build-linux/BoogermanEngine - run build-linux.sh first"; exit 1; }
pkg=build/package-public
stage=$pkg/boogerman-engine-linux64
rm -rf "$stage"
mkdir -p "$stage"
cp build-linux/BoogermanEngine "$stage/"
cp engine/PLAY-public.txt "$stage/PLAY.txt"
tar -czf "$pkg/boogerman-engine-linux64.tar.gz" -C "$pkg" boogerman-engine-linux64
if tar -tzf "$pkg/boogerman-engine-linux64.tar.gz" | grep -E '\.gen$|\.wav$|\.bin$|captures|\.input$|Recomp_'; then
    echo "forbidden artifact in tarball"; exit 1
fi
echo "tarball: $pkg/boogerman-engine-linux64.tar.gz"
tar -tzf "$pkg/boogerman-engine-linux64.tar.gz"
