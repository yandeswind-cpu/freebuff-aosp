# Standalone module build: zlib

Built from AOSP source (external/zlib, android-14.0.0_r21) using host gcc.

- libz.so: 111 KB (shared library)
- libz.a: 133 KB (static library)
- Build: 19 .c files compiled with -O2 -fPIC, linked with ar/gcc.
- Verified: test program compresses and decompresses a string successfully (rc=0 both ways).
- Source size: 2.1 MB (external/zlib). Build output: 244 KB total.
- Approach: module built in isolation (not full AOSP), sources deleted after build.
