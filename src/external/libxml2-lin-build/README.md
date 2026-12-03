# libxml2 for QIL on Linux

This static archive is built from unmodified **libxml2 2.13.5**:

- Upstream: <https://gitlab.gnome.org/GNOME/libxml2>
- Git mirror: <https://github.com/GNOME/libxml2>
- Tag: `v2.13.5`
- Commit: `de918d45e1b2276a28a4cd32bcf556bef65284e4`
- License: MIT; see [Copyright.txt](Copyright.txt).

GNU libiconv, zlib, liblzma, ICU, and Python bindings are disabled.
UTF-8, UTF-16, ASCII, and the built-in ISO-8859 converters remain available.
XML in encodings requiring iconv and gzip/XZ-compressed XML are unsupported.
HTTP support remains enabled, matching the Windows bundle.

## Artifacts and linking

| Platform | Release |
| --- | --- |
| x86_64 | `build/x86_64/libxml2-static.a` |
| aarch64 | `build/aarch64/libxml2-static.a` |

Only a Release archive is supplied. QIL's CMake project uses the architecture's
archive directly, without a configuration subdirectory.

Define `LIBXML_STATIC`, add `include` to the header search path, and link the
matching archive plus `-lpthread -lm`. No other third-party archive is required.
Public headers come from the same upstream revision; `xmlversion.h` is
generated with the disabled feature flags.

The toolchain is the host's GCC/Clang via CMake's "Unix Makefiles" generator,
built with `-fPIC` so the archive can be linked into shared libraries.
No AVX/AVX2 option is enabled.
[SHA256SUMS](SHA256SUMS) records only the supplied Release archive hash; timestamps can
cause a subsequent rebuild to produce a different hash.

## Rebuild

Prerequisites: Git, CMake 3.16+, a C compiler, and `make`. Run from a Linux
host matching the requested target architecture (`x86_64` or `aarch64`); the
script does not cross-compile.
The script requires the exact upstream revision and rejects tracked source edits.

```bash
git clone --depth 1 --branch v2.13.5 https://github.com/GNOME/libxml2.git /tmp/libxml2-src
./src/external/libxml2-lin-build/rebuild.sh -s /tmp/libxml2-src -t
```

If the checkout already exists, use it directly. `-p x86_64` or `-p aarch64`
selects the target platform, which must match the host. The script builds and
copies only the Release archive, and runs the upstream Release test suite when
`-t` is specified.

The explicit dependency options are `LIBXML2_WITH_ICONV=OFF`,
`LIBXML2_WITH_LZMA=OFF`, `LIBXML2_WITH_ZLIB=OFF`, and `LIBXML2_WITH_ICU=OFF`.
The other settings are recorded in [rebuild.sh](rebuild.sh).

## Validation of the supplied archive

- Upstream Release CTest suite passed on x86_64.
- A standalone consumer linked the Release archive with only `-lpthread -lm`.
  The run verified `xmlHasFeature` reports iconv, zlib, liblzma, and ICU
  disabled, and read/wrote UTF-8 and UTF-16 XML containing Chinese filename
  characters without data loss.
- Archive symbol inspection found no unresolved iconv, zlib, or liblzma calls.
- QIL's x86_64 CMake Release build passed for the CLI and static SDK;
  `qil --help` exited successfully. Hardware flashing was not exercised.
