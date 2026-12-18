#!/bin/bash
# build.sh — Build freebuff_marvin (minimal AOSP ROM)
set -e

AOSP_DIR="${AOSP_DIR:-$HOME/aosp}"
JOBS="${JOBS:-$(nproc)}"

cd "$AOSP_DIR"
source build/envsetup.sh
lunch freebuff_marvin-userdebug
m -j"$JOBS"

echo "Build complete. Images are in $AOSP_DIR/out/target/product/marvin/"