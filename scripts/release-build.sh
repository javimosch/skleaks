#!/bin/sh
# Builds the release assets into dist/: a static Linux x86_64 binary and its checksum.
# Needs libssl-dev static archives. Test the binary in a clean container before publishing.
set -e
cd "$(dirname "$0")/.."
./build.sh
mkdir -p dist
machin build skleaks.mfl -o dist/skleaks-linux-x86_64 --static
strip dist/skleaks-linux-x86_64
file dist/skleaks-linux-x86_64 | grep -q 'statically linked'
(cd dist && sha256sum skleaks-linux-x86_64 > skleaks-linux-x86_64.sha256)
