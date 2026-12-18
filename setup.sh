#!/bin/bash
# setup.sh — Set up build environment for AOSP
set -e

# Install dependencies (requires root)
sudo apt-get update
sudo apt-get install -y git-core gnupg flex bison build-essential zip curl \
  zlib1g-dev libc6-dev-i386 libncurses5 lib32ncurses5-dev x11proto-core-dev \
  libx11-dev lib32z1-dev libgl1-mesa-dev libxml2-utils xsltproc unzip \
  fontconfig python3 openjdk-17-jdk

# Install repo tool
mkdir -p ~/bin
curl https://storage.googleapis.com/git-repo-downloads/repo > ~/bin/repo
chmod a+x ~/bin/repo
export PATH=~/bin:$PATH

# Download AOSP source
AOSP_DIR="${AOSP_DIR:-$HOME/aosp}"
mkdir -p "$AOSP_DIR" && cd "$AOSP_DIR"
repo init -u https://android.googlesource.com/platform/manifest -b android-14.0.0_r21
repo sync -c -j"$(nproc)"

echo "AOSP source downloaded. Now copy device/ and vendor/ into $AOSP_DIR and run build.sh"