#!/usr/bin/env bash
# Build freebuff_marvin (AOSP 14) in Google Colab / any Linux with 100GB+ disk.
set -e
DISK=$(df -BG /content 2>/dev/null | awk 'NR==2{print $4}' | tr -d 'G')
echo "Free disk: ${DISK}G"
if [ "${DISK:-0}" -lt 60 ]; then echo "Need 60GB+ free disk"; exit 1; fi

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
java -version

mkdir -p /content/bin
curl -s https://storage.googleapis.com/git-repo-downloads/repo -o /content/bin/repo
chmod a+x /content/bin/repo
export PATH=/content/bin:$PATH

rm -rf /usr/share/dotnet /opt/ghc /usr/local/lib/android 2>/dev/null || true

mkdir -p /content/aosp && cd /content/aosp
repo init -u https://android.googlesource.com/platform/manifest -b android-14.0.0_r21 --depth=1 --partial-clone
repo sync -c --no-tags --no-clone-bundle -j4 build/make build/soong 2>&1 | tail -5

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
