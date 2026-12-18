#!/usr/bin/env bash
# Build freebuff_marvin (AOSP 14) on an x86_64 host with enough RAM/disk.
set -e
ARCH=$(uname -m)
RAM_GB=$(free -g | awk '/^Mem:/{print $2}')
DISK_GB=$(df -BG / 2>/dev/null | awk 'NR==2{print $4}' | tr -d 'G')
echo "Arch: $ARCH, RAM: ${RAM_GB}GB, Free disk: ${DISK_GB}GB"
if [ "$ARCH" != "x86_64" ]; then
  echo "ERROR: AOSP builds require x86_64 host. Oracle Ampere A1 (ARM) not supported."
  exit 1
fi
if [ "${RAM_GB:-0}" -lt 32 ]; then
  echo "ERROR: Need 32+ GB RAM (64 recommended)."
  exit 1
fi
if [ "${DISK_GB:-0}" -lt 380 ]; then
  echo "ERROR: Need 380+ GB free disk."
  exit 1
fi
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq git-core gnupg flex bison build-essential zip curl zlib1g-dev \
  gcc-multilib g++-multilib libc6-dev-i386 libncurses5 lib32ncurses5-dev \
  x11proto-core-dev libx11-dev lib32z1-dev libgl1-mesa-dev libxml2-utils \
  xsltproc unzip fontconfig python3 2>&1 | tail -3
if [ ! -d /opt/jdk ]; then
  wget -q https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.11%2B9/OpenJDK17U-jdk_x64_linux_hotspot_17.0.11_9.tar.gz -O /tmp/jdk17.tar.gz
  mkdir -p /opt/jdk && tar -xzf /tmp/jdk17.tar.gz -C /opt/jdk --strip-components=1
fi
export JAVA_HOME=/opt/jdk
export PATH=/opt/jdk/bin:$PATH
mkdir -p /content/bin
curl -s https://storage.googleapis.com/git-repo-downloads/repo -o /content/bin/repo
chmod a+x /content/bin/repo
export PATH=/content/bin:$PATH
mkdir -p /content/aosp && cd /content/aosp
repo init -u https://android.googlesource.com/platform/manifest -b android-14.0.0_r21 --depth=1
repo sync -c --no-tags --no-clone-bundle -j8 2>&1 | tail -5
cd /content
git clone https://github.com/yandeswind-cpu/freebuff-aosp.git freebuff-aosp 2>&1 | tail -2
cp -r /content/freebuff-aosp/device /content/aosp/
cp -r /content/freebuff-aosp/vendor /content/aosp/
cd /content/aosp
source build/envsetup.sh
lunch freebuff_marvin-userdebug
m -j$(nproc) 2>&1 | tail -20
echo "=== BUILD DONE ==="
find /content/aosp/out -name "*.img" -o -name "*.zip" 2>/dev/null | head
