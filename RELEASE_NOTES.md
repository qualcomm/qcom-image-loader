# QIL Release Notes

## v1.5.2

### New Features

- **Partition-specific VIP digests**: Added `--partition-index` to `--create-flash-build-vip-digest` to select which partitions receive erase commands

### Bug Fixes

- **NVMe build flashing**: Fixed CLI validation so `--flash-build` accepts `--memory-type=NVME` and displays the selected memory type correctly
- **Sahara receive-buffer safety**: Fixed buffer accounting and offset update order to prevent an out-of-bounds read while receiving Sahara data

### Build & Packaging

- **Bundled Linux libxml2**: Replaced the system libxml2 dependency with bundled static libxml2 2.13.5 and removed `libxml2-dev` from Linux build prerequisites. The supplied Linux archive targets x86_64
- **Reduced libxml2 dependencies**: Removed the bundled libiconv, zlib, and liblzma libraries; bundled libxml2 builds disable those optional features
- **Linux shared SDK dependency**: Fixed CMake linkage so the shared SDK includes its required `libudev` runtime dependency; unresolved symbols now fail the link to catch missing dependencies during the build

### Compatibility

- XML in encodings requiring iconv and gzip/XZ-compressed XML are unsupported by the bundled libxml2

## v1.5.1

### New Features

- **C SDK API**: Added 15 C functions in `qil_software_download.h` for ABI version queries, EDL device discovery, software-download service lifecycle, build flashing, meta-build flattening, download options, and error retrieval. Opaque handles and C-compatible structures allow integration from C and other languages through native bindings
- **SATA memory support**: Added `--memory-type=SATA`, including SDK memory-type definitions, Firehose memory selection, and boot-configuration detection
- **Updated QDS integration**: Integrated newer device-discovery and USB transport code, updated Sahara protocol masks, and libusb lifecycle handling

### Bug Fixes

- **C API exports**: Unified C and C++ export definitions in `qil_export.h`, fixing Windows DLL import/export conflicts and preserving public C symbol visibility on Linux. Existing `SOFTWAREDOWNLOADLIB_STATIC` and `SOFTWAREDOWNLOADLIB_EXPORTS` definitions remain supported
- **Meta-build flattening compatibility**: Older builds without optional programmer-configuration JSON now fall back to device-programmer lookup. Flattened memory-type directories consistently use uppercase names, avoiding path mismatches on case-sensitive filesystems
- **Firehose ZLP handling**: Applied `--zlp-aware-host` consistently to erase, sector erase, reset, and storage-information operations
- **Device listing**: Excluded devices with invalid handles, no available protocols, or failed protocol lookup; JSON output no longer adds separators before a device has been successfully serialized
- **Linux device-discovery buffer handling**: Corrected string bounds and termination when constructing device descriptions, paths, and IP addresses, and guarded location-prefix handling against out-of-bounds access

### Build & Packaging

- **Static CLI and shared SDK**: The default CMake build produces the CLI, `SoftwareDownloadLib` static archive, and `SoftwareDownloadLibShared` shared library. The CLI links the static SDK; SDK consumers can use `SoftwareDownloadLib.dll` on Windows or `libSoftwareDownloadLib.so` on Linux
- **C exports included in both SDK targets**: Explicitly included `SoftwareDownloadC.cpp` in the static and shared builds. The shared SDK exports the C functions alongside the C++ API; Windows DLLs and import libraries are written under `dll/`, separately from the static archive under `lib/`
- **Linux libxml2 dependency**: Linux builds use the system libxml2 package; the bundled Linux static archives were removed. Building requires `libxml2-dev`

### Documentation

- Updated build instructions with SDK output locations, the DLL-only CMake target, and C API linking requirements; documented SATA as a supported memory type

## v1.4.1

### New Features

- **Meta-build flattening** (`--flatten-meta`): New offline command that flattens a meta-build into a flat-build output directory containing partition images, `rawprogram.xml`/`patch.xml` configuration files, the Firehose device programmer, and metadata. The output can be fed directly to `--flash-build`. Requires `--meta-build`, `--memory-type`, and `--flavor`; optional `--sku`, `--flatten-output`. Local and UNC network paths are both supported
- **Meta-build flattening SDK API**: Exposed the operation to library consumers as `SoftwareDownloadUtility::flattenMeta()` with a new `FlattenMetaBuildOptions` class (`memoryType`, `productFlavor`, optional `skuConfig` and `outputPath`) that tracks which optional fields were explicitly set
- **Structured RCA error output**: Error reporting across the SDK and CLI now emits a consistent 4-field root-cause-analysis JSON shape (`issue`, `description`, `resolution`, `poc`) instead of ad-hoc message strings. Coverage was extended across the Sahara, Firehose, and QMI protocol layers, `Manager`, `Connection`, `ImageTransfer`, `Buffer`, `FunctionTracker`, and the image-management and utility service handlers. Descriptions are enriched with real device context (identifier, partition, protocol description), and all values are JSON-escaped

### Build & Packaging

- **SoftwareDownloadLib now ships as a shared library**: The SDK is built as `SoftwareDownloadLib.dll` (Windows) / `libSoftwareDownloadLib.so` (Linux) instead of a static archive, with an explicit export surface. Symbol visibility defaults to hidden and the exported SDK classes (`SoftwareDownload`, `SoftwareDownloadUtility`, `DeviceDiscovery`, `DownloadBuildOptions`, `FlattenMetaBuildOptions`, `PreservationOption`, `FlashInfo`, `DataChunkOptions`) are annotated with a new `QIL_API` macro
  - Shared is the default: consumers need no preprocessor definitions to import. Define `QIL_STATIC` when building or consuming QIL as a static library
  - The library now resolves its own dependency on `QcDevice` rather than relying on whichever target linked last, and links the Windows system libraries it calls directly
  - On Windows the DLL is copied next to `qil.exe` as a post-build step; on Linux the `qil` executable carries an `$ORIGIN/../lib` RPATH

### Documentation

- Documented `--flatten-meta` in the User Guide (prerequisites, syntax, parameters, examples, output layout, and common errors) and in the CLI command list

## v1.3.1

### New Features

- **Skip flash if data matched** (`--skip-flash-if-data-matched`): Skip flashing a partition/image before writing it if the on-device data already matches a pre-created build validation digest file, using the on-device `getsha256digest` query
- **Auto-detect EDL device** (`--devices` optional): Made `--devices` parameter optional for all commands; QIL will automatically detect a connected device in EDL mode. If multiple devices are present, an error is thrown asking the user to specify the device
- **JSON device output** (`--json`, `--out=<path>`): Added support for writing device list to JSON file with equivalent `--json` and `--out=<path>` options to `qil --devices`
- **UFS 16-LUN support**: Enhanced UFS support for 16-LUN configurations
- **Ubuntu 26.04 support**: Added support for Ubuntu 26.04 with static linking for libxml2
- **Linux ARM64 support**: Added Linux ARM64 support for QIL/QMDC with proper struct alignment enforcement

### Bug Fixes

- **Skip-flash-if-data-matched disabled during simulate/VIP runs**: Fixed the pre-write skip check so it only runs during a real flash to hardware; it is now correctly disabled for `--simulate`, `--createvipdigests`/`--createdigests`, `--flattenbuildto`, and VIP download runs, none of which have real on-device data to compare against
- **ARM64 SIGBUS error**: Fixed SIGBUS error on ARM64 by enforcing 8-byte struct alignment in utils.h while maintaining compatibility with x86_64

## v1.2.3

### Bug Fixes
- Fix ARM64 SIGBUS by enforcing 8-byte struct alignment
  
---
## v1.2.2

> **Note:** Since this version, CLI only works with user space driver 1.0.2.2 (Windows) or 1.0.1.8 (Linux).

### New Features

- **Windows ARM64 port detection**: Implemented new port number parser for ARM64 using ACPI path check, while preserving existing x86 port detection logic
- **Open-source userspace driver support**: Updated libusb dynamic loader to support open-source userspace installer v1.0.2.2 and later

### Bug Fixes

- **Non-EDL device filtering**: Fixed devices with non-Qualcomm VID/PID (e.g., 90dB port) being incorrectly added during device enumeration; now filters by VID/PID at both `processAddDevice` and `extractDevInfo` levels
- **ARM64 port mismatch**: Fixed port mismatch issue on ARM64 by skipping USB interface nodes and using `CM_Get_DevNode_Registry_Property` instead of `CM_Get_DevNode_PropertyW`
- **ARM64 ACPI port chain resolution**: Fixed port chain resolution for ARM64 platforms using ACPI path check
- **Incorrect boolean return value**: Fixed incorrect boolean return value in QDS
- **Logger permission errors**: Fixed logger permission errors in multi-user scenarios
- **ARM64 processor identification**: Added ACPI condition for correctly identifying ARM64 processors

### Documentation

- Updated User Guide (removed legacy PDF, updated markdown version)
- Updated license information

---

## v1.2.1

> **Note:** Since this version, CLI only works with user space driver 1.00.1.6 (Windows) or 1.00.1.7 (Linux).

### New Features

- **Preserve Partitions CLI argument** (`--preserve-partitions`): Added support for partition backup and restore during flash operations
- **Port Trace (PTRACE) logging**: Added PTRACE log support in QIL; port-trace files are only written when the `--port-trace` flag is set
- **QDS dynamic library loading**: Ported QDS dynamic library loading into QIL for improved multi-device support

### Bug Fixes

- **Ubuntu 24.04 compatibility**: Fixed QUD not functional on Ubuntu 24.04
- **Erase partitions index**: Fixed default `partition-index` for `--erase-partitions` when not specified
- **Read timeout**: Fixed read timeout issue in dynamic library loading

### Refactoring

- Renamed `src/rpc` to `src/service` and updated namespace
- Removed unused dead code across codebase (Round 2 cleanup)
- Removed old non-Qualcomm license headers and fixed unused/missing license headers

---

## v1.1.8

### New Features

- **Win32 support**: Added Win32 build support for QIL

---

## v1.1.7

### New Features

- **Docker support**: Added Docker containerization for QIL with CI integration
- **ZLP (Zero Length Packet) for WSL**: Enabled ZLP option with auto-disable for WSL environments
- **Configurable output path**: Enabled config output path for validation results
- **RB3 flashing support**: Applied fixes for RB3 flashing and enumeration
- **LGPL compliance artifacts**: Added compliance documentation for bundled libusb static link
- **Log file improvements**:
  - Added line numbers to log output
  - Added PID to log filenames
  - Added file sequencing to log filenames
  - Added version information to logs
  - Allowed user to specify maximum log file size

### Bug Fixes

- **FirehoseLoader crash**: Fixed crash in FirehoseLoader
- **Long delays on open failure**: Fixed long delays caused by device open failure
- **Libusb segfault prevention**: Extended reentrancy guard to cover all libusb calls in `process_device`; prevented segfault from libusb hotplug callback reentrancy on Linux
- **Log buffer flush on exit**: Wait for log buffer to be flushed before exit
- **VIP digest file generation**: Fixed digest file generation by clearing stream state in all loops
- **ADB device filter**: Enabled PID filter to prevent ADB devices from being displayed on Linux
- **Port detection**: Only allow 9008 (EDL) port; updated detection method to exclude non-relevant USB devices
- **Thread timing crash**: Fixed thread timing issue that leads to crash
- **Error logging**: Fixed corrupted error logging by removing non-ASCII characters and setting `SetConsoleOutputCP(CP_UTF8)`
- **ADB server check**: Error out if ADB server is running and cannot be killed

### Removed Features

- **Alpaca protocol**: Removed alpaca feature, detection, and related code
- **ADB/Diag protocol**: Removed ADB, diag, and unknown protocol support
- **QUTS references**: Removed all QUTS code, comments, file paths, and license checks
- **Unused code**: Cleaned up unused code across the codebase

### Improvements

- **Console log format**: Updated log format to use spaced bracket style
- **Detection log size**: Reduced detection log size
- **Log level alignment**: Aligned with QDS log level
- **Copyright headers**: Added new Qualcomm copyright headers; removed old copyright file headers
- **Device detection optimization**: Optimized device detection for faster enumeration
- **Verbose logging**: Ensure debug logs print only when verbose mode is enabled
- **Firehose logging**: Improved firehose protocol logging

### Documentation

- Updated User Guide and CLI command list
- Updated Docker README
- Added open-source compliance markdown files
- Removed duplicate Docker user guide

### Removed

- Removed test directory and unneeded files
- Removed unused code
