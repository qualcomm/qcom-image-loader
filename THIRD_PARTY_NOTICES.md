# Third-Party Notices

`qil` (Qualcomm Image Loader) is distributed under the
[BSD-3-Clause Clear License](LICENSE.txt) and incorporates or
statically links the following third-party components. Each
component is covered by its own license; those licenses remain in
effect for the respective component and do **not** apply to `qil`'s
own source code.

License terms and upstream sources for third-party components are listed
below.

---

## libusb (1.0.x)

- Upstream project : <https://libusb.info>
- Upstream source  : <https://github.com/libusb/libusb>
- Version linked   : **1.0.27**
- Exact source     : <https://github.com/libusb/libusb/releases/tag/v1.0.27>
- Modifications    : none (the upstream release is used unmodified)
- License          : **GNU Lesser General Public License v2.1 or later**
                     (LGPL-2.1-or-later). See the
                     [GNU Project's LGPL-2.1 text](https://www.gnu.org/licenses/old-licenses/lgpl-2.1.txt).
- Link mode        : `qil` currently links libusb **dynamically**
                     (`libusb-1.0.dll` on Windows, `libusb-1.0.so` on
                     Linux). See
                     [`doc/LGPL-COMPLIANCE.md`](doc/LGPL-COMPLIANCE.md)
                     for LGPL compliance details and what downstream
                     redistributors of `qil.exe` need to do.

> Notice required by LGPL §6: *This product uses libusb, a library
> licensed under the GNU Lesser General Public License version 2.1
> or (at your option) any later version. A copy of the license is
> included in this distribution. The corresponding source code of
> the libusb version used by this product is available from
> <https://github.com/libusb/libusb/releases/tag/v1.0.27>.*

---

## libxml2

- Upstream project : <https://gitlab.gnome.org/GNOME/libxml2>
- Version linked   : **2.13.5**, upstream tag `v2.13.5`, commit
                     `de918d45e1b2276a28a4cd32bcf556bef65284e4`.
- Link mode        : statically linked on both Windows and Linux via the
                     prebuilt archives under
                     `src/external/libxml2-win-build/` and
                     `src/external/libxml2-lin-build/`.
- License          : MIT. Upstream `Copyright.txt` is embedded in both
                     `-build` trees.
- Build options    : iconv, zlib, liblzma, and ICU are disabled on both
                     platforms, so no corresponding link-time dependency
                     is pulled in. See
                     [Windows rebuild instructions](src/external/libxml2-win-build/README.md)
                     and
                     [Linux rebuild instructions](src/external/libxml2-lin-build/README.md).


## kLogger

- Upstream project : vendored under `src/external/kLogger/`.
- License          : see `src/external/kLogger/LICENSE`.

---

## Adding a new third-party dependency?

1. Drop the verbatim upstream license text into `LICENSES/<name>-<SPDX-id>.txt`.
2. Add an entry to this file with: name, upstream URL, version,
   license SPDX identifier, link mode (static / dynamic), and a
   pointer to the license copy.
3. If the new component is under a copyleft license (LGPL, GPL,
   MPL, …), add the corresponding §6 / source-availability
   treatment to `doc/LGPL-COMPLIANCE.md`.
