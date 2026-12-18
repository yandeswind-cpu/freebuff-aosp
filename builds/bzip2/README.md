# Standalone module build: bzip2

Built from AOSP source (external/bzip2, android-14.0.0_r21) using host gcc/make.

- libbz2.so.1.0.8: 222 KB (shared library)
- libbz2.a: 322 KB (static library)
- Build: Makefile-libbz2_so + Makefile (standard bzip2 build).
- Verified: bzip2-shared --version prints "bzip2 1.0.8".
- Source size: 1.0 MB (external/bzip2). Build output: ~544 KB total.
- Approach: module built in isolation (not full AOSP), sources deleted after build.
