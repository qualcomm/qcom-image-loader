# Overview

The Qualcomm Image Loader (QIL) is a tool for flashing firmware images to Qualcomm-based devices. It supports Windows, Linux and WSL.

## Open Source Repository ##

https://github.com/qualcomm/qualcomm-image-loader

## Distributed Components

QIL is a zipped package with list of below component bundled:

* QIL executable
* QIL User Guide

## Supported Operating Systems

|OS  |  Description
|---|---|
|Linux x64 | Ubuntu 22.04 and newer|
|Linux ARM64 | Ubuntu 22.04 and newer|
|Windows x64 | Windows 11 |
|Windows ARM64 | Windows 11 |
|WSL | Ubuntu 22.04 and newer|

<a id="qil-setup"></a>

## Setup ##

1. Download the zip package for your platform from [Qualcomm Software Center (QSC)](https://softwarecenter.qualcomm.com/) – Search for “Qualcomm Image Loader”<br>
2. Unzip the downloaded zip package.<br>
3. Driver installation (optional) - QIL requires either kernel-space or user-space Qualcomm USB drivers to communicate with devices. Driver installation is a one-time process. Choose one of the following options:<br>
   - **Kernel-space drivers (recommended):** Download and install the Qualcomm USB kernel drivers for your operating system from [GitHub releases](https://github.com/qualcomm/qcom-usb-kernel-drivers/releases).<br>
   - **User-space drivers:** Alternatively, if kernel drivers are not suitable for your environment, install the user-space drivers from [GitHub releases](https://github.com/qualcomm/qcom-usb-userspace-drivers/releases).<br>

# Usage #

## Prerequisites ##

Before using QIL, ensure the device is in EDL mode.

<a id="edl-mode"></a>

### Steps to Put the Device into EDL Mode for build loading ###

There are two methods on how to set a device to edl mode:

1. Use the device hardware button to put the device in EDL mode, if applicable. Refer to your device documentation for details.

    Some devices feature a hardware switch for EDL mode. Common methods:

    * Hold both volume buttons while powering on.

    * Press and hold the F_DL button while powering on.

2. Set the device to EDL via ADB.

    Ensure ADB is installed. Refer to the official Android Debug Bridge (ADB) documentation online for installation instructions.

    Run the following commands to ensure the device is in a good state:

    `adb root`

    `adb wait-for-device`

    `adb shell mount -o remount, rw /`

    `adb wait-for-device`

    Run one of the following command to set the device into EDL mode:

    `adb shell reboot edl`

    or

    `adb reboot edl`

To verify that the device has successfully entered Emergency Download (EDL) mode, run the following command:

`./qil --devices`

### EDL Mode in Linux Verification ###

If the device is in EDL mode, the output will include a line similar to:

`Protocol Type: 3 --- /dev/QCOM_LIBUSB_QDLoader_9008_2-2:1.0  EDL device  found!!!`

(See the screenshot below for an example.)<br>

![EDL Mode](edl_mode.png)

Figure 1 - Successfully set device to EDL mode (Linux)

### EDL Mode in Windows Verification ###

If the device is in EDL mode, the output will include a line similar to:

`Protocol Type: SAHARA --- Qualcomm HS-USB QDLoader 9008
EDL device found!!!`

(See the screenshot below for an example.)<br>
![EDL Mode Windows](edl-mode-win.png)

Figure 2 - Successfully set device to EDL mode (Windows)

### EDL Mode in WSL Verification ###

If the device is in EDL mode, the output will include a line similar to:

`Protocol Type: SAHARA --- Qualcomm HS-USB QDLoader 9008
EDL device found!!!`

(See the screenshot below for an example.)<br>
![EDL Mode WSL](edl-mode-wsl.png)

Figure 2 - Successfully set device to EDL mode (Windows)

## Run QIL ##

Flash a flat build image to a device:

./qil --device=<MSM SN> --flash-build --reset=true --build=/path/to/flat/build --memory-type=UFS

**Note:** If you are using WSL as the host, please add `--zlp-aware-host=false` to ensure proper USB communication, such as:

`./qil --device=<MSM SN> --flash-build --reset=true --build=/path/to/flat/build --memory-type=UFS --zlp-aware-host=false`

For a comprehensive list, refer to [QIL Commands](#qil-commands).

## Supported Features ##

<a id="qil-commands"></a>

### QIL Commands ###

To view a list of all available commands, run ./qil --help or  ./qil -h from the command line. The following table lists all supported QIL commands, along with a brief description of each command and its required and optional arguments.

See [QIL Arguments](#qil-args) for more information about the arguments.

The following table lists all available arguments, their expected values, and descriptions.

<div style="page-break-before: always;"></div>

<table>
<tr><th>Command</th><th>Required Arguments</th><th>Optional Arguments</th><th>Command Description</th></tr>
<tr><td colspan="4"><strong>Flash Operations</strong></td></tr>
<tr><td><code>--flash-build</code></td><td style="white-space: nowrap;"><code>--build</code><br><code>--memory-type</code><br><code>--reset</code></td><td style="white-space: nowrap;"><code>--device</code><br><code>--read-image-path</code><br><code>--slot</code><br><code>--erase</code><br><code>--device-programmer</code><br><code>--cdt</code><br><code>--active-partition</code><br><code>--chained-digest</code><br><code>--signed-digest</code><br><code>--validation-mode</code><br><code>--skip-flash-if-data-matched</code><br><code>--raw-program</code><br><code>--partition-index</code><br><code>--patch-program</code><br><code>--preserve-partitions</code><br><code>--skip-sahara</code><br><code>--firehose-init-time</code><br><code>--firehose-rx-timeout</code><br><code>--validate-image-size</code><br><code>--port-trace</code><br><code>--zlp-aware-host</code><br><code>--verbose</code></td><td>Flash firmware build to device.</td></tr>
<tr><td><code>--send-xml</code></td><td style="white-space: nowrap;"><code>--device-programmer</code><br><code>--memory-type</code><br><code>--reset</code><br><code>--xml-path</code></td><td style="white-space: nowrap;"><code>--device</code><br><code>--slot</code><br><code>--skip-sahara</code><br><code>--firehose-init-time</code><br><code>--firehose-rx-timeout</code><br><code>--port-trace</code><br><code>--zlp-aware-host</code><br><code>--verbose</code></td><td>Send a firehose command sequence in an XML file. Can be used to send peek command.</td></tr>
<tr><td><code>--send-image</code></td><td style="white-space: nowrap;"><code>--device-programmer</code><br><code>--memory-type</code><br><code>--image-path</code><br><code>--lun</code><br><code>--reset</code><br><code>--start-sector</code></td><td style="white-space: nowrap;"><code>--device</code><br><code>--slot</code><br><code>--skip-sahara</code><br><code>--firehose-init-time</code><br><code>--firehose-rx-timeout</code><br><code>--port-trace</code><br><code>--zlp-aware-host</code><br><code>--verbose</code></td><td>Send a binary image to a user defined region in device (with partition index and start index).</td></tr>
<tr><td colspan="4"><strong>UFS Provisioning</strong></td></tr>
<tr><td><code>--ufs-provision</code></td><td style="white-space: nowrap;"><code>--device-programmer</code><br><code>--ufs-provision-xml</code></td><td style="white-space: nowrap;"><code>--device</code><br><code>--slot</code><br><code>--chained-digest</code><br><code>--signed-digest</code><br><code>--skip-sahara</code><br><code>--firehose-init-time</code><br><code>--firehose-rx-timeout</code><br><code>--port-trace</code><br><code>--zlp-aware-host</code><br><code>--verbose</code></td><td>Execute a UFS provision.</td></tr>
<tr><td colspan="4"><strong>Create Digest Files</strong></td></tr>
<tr><td><code>--create-flash-build-vip-digest</code></td><td style="white-space: nowrap;"><code>--build</code><br><code>--memory-type</code><br><code>--out</code><br><code>--reset</code></td><td style="white-space: nowrap;"><code>--slot</code><br><code>--erase</code><br><code>--partition-index</code><br><code>--cdt</code><br><code>--validation-mode</code><br><code>--raw-program</code><br><code>--patch-program</code><br><code>--digest-header-type</code><br><code>--port-trace</code><br><code>--zlp-aware-host</code><br><code>--verbose</code></td><td>Create flash build VIP digest. Offline process, no device needed.</td></tr>
<tr><td><code>--create-ufs-provision-vip-digest</code></td><td style="white-space: nowrap;"><code>--out</code><br><code>--ufs-provision-xml</code></td><td style="white-space: nowrap;"><code>--slot</code><br><code>--digest-header-type</code><br><code>--port-trace</code><br><code>--zlp-aware-host</code><br><code>--verbose</code></td><td>Create UFS provision VIP digest. Offline process, no device needed.</td></tr>
<tr><td><code>--create-validation-digest</code></td><td style="white-space: nowrap;"><code>--build</code><br><code>--memory-type</code><br><code>--out</code></td><td style="white-space: nowrap;"><code>--raw-program</code><br><code>--port-trace</code><br><code>--zlp-aware-host</code><br><code>--verbose</code></td><td>Create build validation digest. Offline process, no device needed.</td></tr>
<tr><td colspan="4"><strong>Erase Device Partitions</strong></td></tr>
<tr><td><code>--erase-partitions</code></td><td style="white-space: nowrap;"><code>--device-programmer</code><br><code>--memory-type</code></td><td style="white-space: nowrap;"><code>--device</code><br><code>--slot</code><br><code>--partition-index</code><br><code>--skip-sahara</code><br><code>--firehose-init-time</code><br><code>--firehose-rx-timeout</code><br><code>--port-trace</code><br><code>--zlp-aware-host</code><br><code>--verbose</code></td><td>Erase specified partitions in device.</td></tr>
<tr><td colspan="4"><strong>Read from Device</strong></td></tr>
<tr><td><code>--get-flash-info</code></td><td style="white-space: nowrap;"><code>--device-programmer</code><br><code>--memory-type</code><br><code>--reset</code></td><td style="white-space: nowrap;"><code>--device</code><br><code>--slot</code><br><code>--partition-index</code><br><code>--skip-lun-info</code><br><code>--skip-sahara</code><br><code>--firehose-init-time</code><br><code>--firehose-rx-timeout</code><br><code>--port-trace</code><br><code>--zlp-aware-host</code><br><code>--verbose</code></td><td>Get device flash information only.</td></tr>
<tr><td><code>--read-images</code></td><td style="white-space: nowrap;"><code>--build</code><br><code>--memory-type</code><br><code>--read-image-path</code><br><code>--reset</code></td><td style="white-space: nowrap;"><code>--device</code><br><code>--slot</code><br><code>--erase</code><br><code>--device-programmer</code><br><code>--raw-program</code><br><code>--skip-sahara</code><br><code>--firehose-init-time</code><br><code>--firehose-rx-timeout</code><br><code>--port-trace</code><br><code>--zlp-aware-host</code><br><code>--verbose</code></td><td>Read partition images from device.</td></tr>
<tr><td colspan="4"><strong>Query Devices</strong></td></tr>
<tr><td><code>--devices</code></td><td style="white-space: nowrap;"></td><td style="white-space: nowrap;"><code>--json</code><br><code>--out</code><br><code>--verbose</code></td><td>List all available device identifiers.</td></tr>
<tr><td colspan="4"><strong>Meta Build Operations</strong></td></tr>
<tr><td><code>--flatten-meta</code></td><td style="white-space: nowrap;"><code>--meta-build</code><br><code>--memory-type</code><br><code>--flavor</code></td><td style="white-space: nowrap;"><code>--sku</code><br><code>--verbose</code></td><td>Flatten a meta-build into a structured output directory containing partition images and configuration files. Offline process, no device needed.</td></tr>
<tr><td colspan="4"><strong>Device Control &amp; Utilities</strong></td></tr>
<tr><td><code>--reset-device</code></td><td style="white-space: nowrap;"><td style="white-space: nowrap;"><code>--device</code></br><code>--port-trace</code><br><code>--verbose</code></td><td>Reset device from firehose mode. Normally used when the previous command was executed with <code>--reset=false</code>.</td></tr>
<tr><td><code>--help</code>, <code>-h</code></td><td style="white-space: nowrap;"></td><td style="white-space: nowrap;"></td><td>Display help information.</td></tr>
<tr><td><code>--version</code></td><td style="white-space: nowrap;"></td><td style="white-space: nowrap;"></td><td>Display QIL application version.</td></tr>
</table>

<br>
<a id="qil-args"></a>

### QIL Arguments

<table>
<tr><th>Option</th><th>Value</th><th>Description</th></tr>
<tr><td style="white-space: nowrap;"><code>--active-partition</code></td><td><code>&lt;0|1|...&gt;</code></td><td>Set the bootable partition index during flat build download.<br>(e.g., <code>1</code> for UFS and <code>0</code> for eMMC).</td></tr>
<tr><td style="white-space: nowrap;"><code>--build</code></td><td><code>&lt;FLAT_BUILD_PATH&gt;</code></td><td>Absolute path to flat build directory containing:<br>• <strong>Flash images</strong>: Search path for programmer, download binary, or XML<br>• <strong>Create VIP digest</strong>: Search path for download binary or XML<br>• <strong>Create validation digest</strong>: Search path for download binary or XML</td></tr>
<tr><td style="white-space: nowrap;"><code>--cdt</code></td><td><code>&lt;CDT_PATH&gt;</code></td><td>Given absolute path to CDT (Configuration Data Table) binary file. Used to replace CDT binary during --flash-build.</td></tr>
<tr><td style="white-space: nowrap;"><code>--chained-digest</code></td><td><code>&lt;DIGEST_PATH&gt;</code></td><td>Given absolute path or relative path to --build path for chained digest file, used for VIP download. Must be used together with signed digest file. Chained digest file AND signed digest file needs to be created before performing a VIP download. See Digest file creation section.</td></tr>
<tr><td style="white-space: nowrap;"><code>--device</code></td><td><code>&lt;ID&gt;</code></td><td>Specify target device identifier for device operation. Use <code>SERIAL NUMBER</code> or <code>ADB Serial Number</code> or <code>Device Description</code> from <code>--devices</code> command.</td></tr>
<tr><td style="white-space: nowrap;"><code>--device-programmer</code></td><td><code>&lt;PROGRAMMER_PATH&gt;</code></td><td>Given absolute path to a device programmer file or sahara XML used during Sahara transfer. Can be relative path if --build path is also given in some process.</td></tr>
<tr><td style="white-space: nowrap;"><code>--digest-header-type</code></td><td><code>&lt;ELF|MBN&gt;</code></td><td>Configure digest header type for VIP digest only used in create VIP digest. If --digest-header-type is not set, will create MBN type digest.</td></tr>
<tr><td style="white-space: nowrap;"><code>--erase</code></td><td></td><td>Enable partition erase before download or include erase commands during VIP digest generation. If --partition-index is not specified, the default configuration is used (0,1,2,4,5 for UFS and 0 for eMMC).</td></tr>
<tr><td style="white-space: nowrap;"><code>--firehose-init-time</code></td><td><code>&lt;TIME_IN_MS&gt;</code></td><td>Configure firehose initialization time in ms. Increase for slower devices or connections.</td></tr>
<tr><td style="white-space: nowrap;"><code>--firehose-rx-timeout</code></td><td><code>&lt;TIME_IN_MS&gt;</code></td><td>Configure firehose data reception timeout in ms. Increase for slower devices or connections.</td></tr>
<tr><td style="white-space: nowrap;"><code>--image-path</code></td><td><code>&lt;IMAGE_PATH&gt;</code></td><td>Specify binary image path for --send-image.</td></tr>
<tr><td style="white-space: nowrap;"><code>--json</code></td><td><code></code></td><td>Output devices list in json format. Will output to console if no --out path is provided.</td></tr>
<tr><td style="white-space: nowrap;"><code>--partition-index</code></td><td><code>&lt;PARTITION_INDEXES&gt;</code></td><td>Comma-separated partition indexes for download or VIP digest erases, partition erase, or flash-info queries. Use with <code>--erase</code> for download and VIP digest generation.<br>• Flash Images or VIP digest generation: Only erase specified partitions; this does not impact the download partition configured by rawprogram<br>• Get flash info: Specify the partition indexes to get information on<br>• Erase flash only: Specify the flash partitions to be erased.</td></tr>
<tr><td style="white-space: nowrap;"><code>--patch-program</code></td><td><code>&lt;PATCH_XML_LIST&gt;</code></td><td>Semicolon-separated list of patch XML files. Specify dedicated XML files to override auto-detection of patch files, only used in download build.</td></tr>
<tr><td style="white-space: nowrap;"><code>--lun</code></td><td><code>&lt;LUN_NUMBER&gt;</code></td><td>Configure partition index for --send-image.</td></tr>
<tr><td style="white-space: nowrap;"><code>--memory-type</code></td><td><code>&lt;UFS|EMMC|NAND|NVME|SPINOR|SATA&gt;</code></td><td>Specify type of flash memory on the target device.</td></tr>
<tr><td style="white-space: nowrap;"><code>--port-trace</code></td><td></td><td>Enable port trace logging. Writes raw TX/RX data to port-trace files in the log directory for protocol-level debugging.</td></tr>
<tr><td style="white-space: nowrap;"><code>--raw-program</code></td><td><code>&lt;RAW_XML_LIST&gt;</code></td><td>Semicolon-separated list of rawprogram XML files. Specify dedicated XML file if you don't want to use default list, only used in download build &amp; read images.</td></tr>
<tr><td style="white-space: nowrap;"><code>--read-image-path</code></td><td><code>&lt;DIR_PATH_FOR_READ&gt;</code></td><td>Directory path to store read-out binary images:<ul><li>Flash build: Stores binaries read back from device during validation (validation-mode 1 or 3 only)</li><li>Read images: Output directory for partition images read from device</li></ul></td></tr>
<tr><td style="white-space: nowrap;"><code>--reset</code></td><td><code>&lt;true|false|1|0|YES|NO&gt;</code></td><td>Enable or disable reset device after firehose process completion. Device will remain in firehose mode if set to false.</td></tr>
<tr><td style="white-space: nowrap;"><code>--signed-digest</code></td><td><code>&lt;DIGEST_PATH&gt;</code></td><td>Given absolute path or relative path to --build path for signed digest file, used for VIP download. Signed digest file needs to be created before performing a VIP download. See Digest file creation section.</td></tr>
<tr><td style="white-space: nowrap;"><code>--skip-flash-if-data-matched</code></td><td></td><td>Skip flashing a partition/image if the on-device data already matches a pre-created build validation digest file, using the on-device getsha256digest query (fast). Requires a Build Validation File (auto-discovered from --build path, same as --validation-mode=3/4) and device support for getsha256digest.</td></tr>
<tr><td style="white-space: nowrap;"><code>--skip-lun-info</code></td><td></td><td>Enable skipping getting detailed LUN info for --get-flash-info.</td></tr>
<tr><td style="white-space: nowrap;"><code>--skip-sahara</code></td><td></td><td>While device already in firehose mode. Enable skipping the transfer of device programmer using Sahara. Normally used in a subsequent command when the previous command was executed with '--reset=false' or when the previous command failed and the device remains in firehose mode.</td></tr>
<tr><td style="white-space: nowrap;"><code>--slot</code></td><td><code>&lt;SLOT_INDEX&gt;</code></td><td>Configure Memory slot number. Default to slot 0 if not specified.</td></tr>
<tr><td style="white-space: nowrap;"><code>--start-sector</code></td><td><code>&lt;START_SECTOR_NUMBER&gt;</code></td><td>Configure start sector for --send-image.</td></tr>
<tr><td style="white-space: nowrap;"><code>--out</code></td><td><code>&lt;DIR_PATH_FOR_READ&gt;</code></td><td>Output path to save generated digest file or device list in a json file. Must be used inside create vip digest or build validation digest process or list devices process.</td></tr>
<tr><td style="white-space: nowrap;"><code>--ufs-provision-xml</code></td><td><code>&lt;PROVISION_XML&gt;</code></td><td>Given absolute path to UFS provision XML file. Only used together with --ufs-provision &amp; --create-ufs-provision-vip-digest.</td></tr>
<tr><td style="white-space: nowrap;"><code>--validate-image-size</code></td><td></td><td>Validate image sizes against rawprogram.xml during download. Compares image file sizes with sizes specified in rawprogram.xml and fails if any image exceeds the defined size.</td></tr>
<tr><td style="white-space: nowrap;"><code>--validation-mode</code></td><td><code>&lt;0|1|2|3|4&gt;</code></td><td>Validate firmware images during download. No validation if not specified:<ul><li>0 - No validation</li><li>1 - Binary Readback: Read back binary data from mobile -&gt; create digest 1 from those flash data -&gt; read original download binary file -&gt; create digest 2 for download file in runtime -&gt; compare digest 2 with digest 1</li><li>2 - SHA256 Readback: Read digest 1 from mobile directly -&gt; read download binary file -&gt; create digest 2 for original download file in runtime -&gt; compare digest 2 with digest 1</li><li>3 - Binary readback with digest file (Requires Build Validation File): Read back binary data from mobile -&gt; create digest 1 from those flash data -&gt; load pre-created digest 2 from file -&gt; compare digest 2 with digest 1</li><li>4 - SHA256 Readback with digest file (Requires Build Validation File): Read digest 1 from mobile directly -&gt; load pre-created digest 2 from file -&gt; compare digest 2 with digest 1</li></ul></td></tr>
<tr><td style="white-space: nowrap;"><code>--verbose</code></td><td></td><td>Enable verbose logging output. Shows detailed operation logs and debug information.</td></tr>
<tr><td style="white-space: nowrap;"><code>--xml-path</code></td><td><code>&lt;XML_PATH&gt;</code></td><td>Configure command XML file path used by --send-xml. Can be used to send peek command.</td></tr>
<tr><td style="white-space: nowrap;"><code>--zlp-aware-host</code></td><td><code>&lt;true|false&gt;</code></td><td>Enable or disable ZLP (Zero Length Packet) aware host for USB transfers. <strong>Important:</strong> If you are using WSL (Windows Subsystem for Linux) as the host, please set this to <code>false</code> (i.e., <code>--zlp-aware-host=false</code>) to ensure proper USB communication.</td></tr>
<tr><td style="white-space: nowrap;"><code>--meta-build</code></td><td><code>&lt;META_BUILD_PATH&gt;</code></td><td>Absolute path to meta-build contents XML file (e.g., <code>\\server\share\build\contents.xml</code>). Required for --flatten-meta operation.</td></tr>
<tr><td style="white-space: nowrap;"><code>--flavor</code></td><td><code>&lt;FLAVOR&gt;</code></td><td>Build flavor for meta-build flattening (e.g., <code>asic</code>). Required for --flatten-meta operation.</td></tr>
<tr><td style="white-space: nowrap;"><code>--sku</code></td><td><code>&lt;SKU_CONFIG&gt;</code></td><td>Optional SKU configuration for meta-build flattening. If not specified, uses default SKU configuration.</td></tr>
</table>

## Logs

Debug logs capture detailed information about QIL operations and can assist in troubleshooting. They can be found in the following location:

## Flatten Meta Build Operation

The `--flatten-meta` command extracts partition images and configuration files from a meta-build into a structured output directory. This is an offline operation that does not require a device.

### Prerequisites

- Meta-build contents XML file (typically `contents.xml` in the meta-build root)
- Valid memory type (UFS, EMMC, NAND, NVME, SPINOR, or SATA)
- Valid product flavor (e.g., asic)
- Optional: SKU configuration if the meta-build supports multiple SKU variants

### Command Syntax

```
./qil --flatten-meta --meta-build="<PATH_TO_CONTENTS_XML>" --memory-type=<TYPE> --flavor=<FLAVOR> [--sku=<SKU>]
```

### Parameters

- `--meta-build`: Absolute path to the meta-build contents XML file. Supports UNC network paths (e.g., `\\server\share\build\contents.xml`)
- `--memory-type`: Target memory type (UFS, EMMC, NAND, NVME, SPINOR, or SATA)
- `--flavor`: Build flavor (e.g., asic)
- `--sku-config`: Optional SKU configuration. If not specified, uses the default SKU configuration from the meta-build
- `--verbose`: Optional flag to enable detailed logging output

### Examples

**Flatten a meta-build from a local path:**

```bash
./qil --flatten-meta --meta-build="C:\builds\meta-build\contents.xml" --memory-type=UFS --flavor=asic
```

**Flatten a meta-build from a network UNC path:**

```bash
./qil --flatten-meta --meta-build="\\server\share\build\contents.xml" --memory-type=UFS --flavor=asic
```

**Flatten with a specific SKU configuration:**

```bash
./qil --flatten-meta --meta-build="C:\builds\meta-build\contents.xml" --memory-type=UFS --flavor=asic --sku="sku_variant_1"
```

### Output

The flatten-meta operation creates a structured output directory containing:

- **Partition images**: Binary files for each partition (boot, system, vendor, etc.)
- **Configuration files**: XML files for raw programming and patching (rawprogram.xml, patch.xml)
- **Device programmer**: Firehose device programmer binary
- **Metadata**: Additional configuration and metadata files

The output directory structure mirrors the flat-build format and can be used directly with the `--flash-build` command.

### Error Handling

Common errors and solutions:

1. **"Failed to open XML file"**: Verify the meta-build path is correct and accessible. For network paths, ensure the UNC path is properly formatted with escaped backslashes.

2. **"meta_cli not found"**: The meta_cli tool is not present in the meta-build. Ensure the meta-build is complete and contains the `common/build/app` directory.

3. **"Invalid memory type or flavor"**: Verify the memory type and flavor are supported by the meta-build. Use `meta_cli get_storage_types` and `meta_cli get_product_flavors` to list available options.

4. **"No files are getting copied"**: Check that the meta-build contains partition images for the specified memory type and flavor combination.

### Logs
### Linux ###
`/var/tmp/QFS/QIL/Logs/`

### Windows ###
`C:\ProgramData\QFS\QIL\Logs\`

### WSL ###

`/var/tmp/QFS/QIL/Logs/`

## Limitations
1. **EDL Mode Required**

   All QIL device operations require the device to be in EDL mode. If the device is not in EDL mode, commands such as `./qil --devices` will not detect it. See the [EDL mode](#edl-mode) section for setup instructions.

2. **Single Device at a Time**

   QIL supports flashing only one device at a time. Multi-device parallel operations are not supported.

## FAQ

Below are some common issues and their solutions.

1. QIL reports that the device has not been found.

    Please ensure Qualcomm Drivers have been installed. See the [Setup](#qil-setup) section for details.

    If drivers are installed and the device is still not detected, try stopping ADB. While QIL can run alongside ADB in most cases, stopping the ADB server may help resolve detection issues:

   `adb kill-server`

2. QIL reports that the device is not in EDL mode.

    Please ensure that the device has been set to EDL mode. See [EDL mode](#edl-mode) section for details.
