# AOSP slice demo

Demonstrates slicing a small AOSP project into a part and storing it on GitHub.

- Project: external/zlib
- Part file: parts/zlib-part-aa.tar.gz.b64 (base64 of gzipped tar)
- Chunk size: 1 MiB
- Part bytes: 581369
- Part sha256: 550f849f85d6b53a1ba4690a6502a62fb277e904f0ca2b9f75359ecb27d19df0
- Reassemble: cat parts/*.b64 | base64 -d > zlib-part.tar.gz
