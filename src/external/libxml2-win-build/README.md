# libxml2 for QIL on Windows

These static archives are built from unmodified **libxml2 2.13.5**:

- Upstream: <https://gitlab.gnome.org/GNOME/libxml2>
- Git mirror: <https://github.com/GNOME/libxml2>
- Tag: `v2.13.5`
- Commit: `de918d45e1b2276a28a4cd32bcf556bef65284e4`
- License: MIT; see [Copyright.txt](Copyright.txt).

GNU libiconv, zlib, liblzma, ICU, and Python bindings are disabled.
UTF-8, UTF-16, ASCII, and the built-in ISO-8859 converters remain available.
XML in encodings requiring iconv and gzip/XZ-compressed XML are unsupported.
HTTP support remains enabled, matching the previous bundle.

## Artifacts and linking

| Platform | Release (`/MD`) |
| --- | --- |
| x64 | `build/x64/libxml2-static.lib` |
| Win32 | `build/Win32/libxml2-static.lib` |
| ARM64 | `build/ARM64/libxml2-static.lib` |

Only Release archives are supplied. QIL's CMake and Visual Studio projects
use the architecture's archive directly, without a configuration subdirectory.
The archives use the Release CRT (`/MD`). A Debug consumer using `/MDd` can
emit linker warning LNK4098 about conflicting CRT libraries; matching the
consumer's runtime to `/MD` avoids mixing CRT configurations.

Define `LIBXML_STATIC`, add `include` to the header search path, and link the
matching archive plus Windows SDK libraries `ws2_32.lib` and `bcrypt.lib`.
`bcrypt` supplies `BCryptGenRandom` for libxml2's hash seed. No other third-party
archive is required. Public headers come from the same upstream revision;
`xmlversion.h` is generated with the disabled feature flags.
Use normal static linking; `/WHOLEARCHIVE` is unnecessary and can pull the
archive's version resource into the CLI more than once.

The toolchain is MSVC v142 (19.29.30159), using Visual Studio Build Tools 2019.
Interprocedural optimization is disabled, and no AVX/AVX2 option is enabled.
[SHA256SUMS](SHA256SUMS) records only the supplied Release archive hashes; timestamps can
cause a subsequent rebuild to produce different hashes.

## Rebuild

Prerequisites: Git, CMake 3.18+, Visual Studio Build Tools 2019 with v142
x86/x64 and ARM64 tools, and a Windows SDK. Run from an x64 Windows host.
The script requires the exact upstream revision and rejects tracked source edits.

```powershell
git clone --depth 1 --branch v2.13.5 https://github.com/GNOME/libxml2.git C:\QualGithub\libxml2
& ".\src\external\libxml2-win-build\rebuild.ps1" -SourceDirectory "C:\QualGithub\libxml2" -RunTests
```

If the checkout already exists, use it directly. `-Platform x64` rebuilds one
architecture. The script builds and copies only Release archives using `/MD`,
and runs the upstream Release test suite for x64 and Win32 when `-RunTests`
is specified. ARM64 is cross-compiled and requires an ARM64 host for execution
testing.

The explicit dependency options are `LIBXML2_WITH_ICONV=OFF`,
`LIBXML2_WITH_LZMA=OFF`, `LIBXML2_WITH_ZLIB=OFF`, and `LIBXML2_WITH_ICU=OFF`.
The other settings are recorded in [rebuild.ps1](rebuild.ps1).

## Validation of the supplied archives

- Upstream Release CTest suites: 7/7 passed on x64 and 7/7 on Win32.
- A standalone consumer linked all three Release archives with only the Windows SDK
  dependencies. x64 and Win32 Release runs verified `xmlHasFeature`
  reports iconv, zlib, liblzma, and ICU disabled, and read/wrote UTF-8 and
  UTF-16 XML containing Chinese filename characters without data loss.
- The ARM64 Release consumer cross-compiled and linked; it was not
  executed on this x64 host.
- Archive symbol inspection found no unresolved iconv, zlib, or liblzma calls.
- QIL's x64 CMake Release build passed for the CLI, static SDK, and shared SDK;
  `qil --help` exited successfully. Hardware flashing was not exercised.
- The rebuild script was exercised against the ARM64 checkout/build.
- An x64 Debug consumer linked the Release archive and passed the UTF-8/UTF-16
  roundtrip check, with the LNK4098 CRT warning described above. This was a
  standalone check, not a full QIL Debug build.
