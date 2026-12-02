# LGPL Compliance Guide for qil

`qil` is licensed under the **BSD 3-Clause Clear License**, but it
dynamically links against **libusb-1.0**, which is licensed under
the **GNU Lesser General Public License v2.1 or later**
(LGPL-2.1-or-later). Dynamic linking triggers specific LGPL
obligations on anyone who **distributes a qil binary**.

This document captures:

1. What the LGPL obligations are and *why* they apply here.
2. How the qil project itself satisfies them.
3. What **downstream redistributors** (anyone shipping `qil.exe` or
   the `qil` Linux binary to end users) have to do on top.

This is general engineering guidance; it is not legal advice.
If you are redistributing qil in a commercial product, have your
legal team review the compliance bundle before shipping.

---

## 1. What LGPL §6 actually requires

The relevant text is LGPL-2.1 §6. A work that *uses* the Library —
i.e., a binary that links against libusb, whether statically or
dynamically — is called a "work that uses the Library" and may be
distributed under these conditions:

| Obligation | Source | Applies when distributing… |
|---|---|---|
| A. Give prominent notice that the work uses the Library and is covered by LGPL. | §6 para. 1 | a binary that links libusb (any link mode) |
| B. Accompany the binary with the LGPL-2.1 license text. | §6 para. 1 | a binary that contains libusb bytes (static or dynamic) |
| C. Provide access to the *corresponding* libusb source (exact version, including any modifications, under LGPL). | §6 para. 1 + §4 | a binary that contains libusb bytes |
| D. Enable the recipient to **relink** the combined work against a modified libusb. This is the core clause. | §6(a) and §6(b) | a binary that contains libusb bytes |
| E. Do not obstruct the recipient's ability to substitute a modified libusb (no signature/version pinning). | §6(b) + §6 para. 4 | any binary that links libusb dynamically |

§6(a) lets you satisfy D by shipping the complete object files of
the non-libusb part of the work (your code), plus any scripts /
data needed to re-run the linker.

§6(b) lets you satisfy D by using a "shared library mechanism" —
dynamic linking — so the user can drop in a new `libusb-1.0.dll` /
`libusb-1.0.so` without relinking.

**qil uses dynamic linking (§6(b))**: since qil dynamically links
libusb, obligation D is satisfied by the shared library mechanism —
the user can simply replace `libusb-1.0.dll` / `libusb-1.0.so`
with a modified version without rebuilding qil.

---

## 2. How qil itself complies (with dynamic linking)

| Obligation | How qil handles it |
|---|---|
| A. Prominent notice | `README.md` has a "Third-party components" section pointing at `THIRD_PARTY_NOTICES.md`. The current binary ZIP contains `README.md`, but not `THIRD_PARTY_NOTICES.md`. |
| B. LGPL text | Each binary distribution must include the verbatim LGPL-2.1 text. The current binary ZIP does not include it. This repository does not store a copy; obtain it from the [GNU Project](https://www.gnu.org/licenses/old-licenses/lgpl-2.1.txt) when preparing release artifacts. |
| C. libusb source access | `THIRD_PARTY_NOTICES.md` in the source repository gives the exact libusb release tag; that notices file is not in the current ZIP. The version is unmodified, so the upstream tag URL satisfies §6 §4. If qil ever patches libusb, those patches must be placed under `src/qds/libusb/patches/` and the notice file updated. |
| D. Relink ability (§6(b)) | Auto-satisfied via dynamic linking: the user can replace `libusb-1.0.dll` (Windows) or `libusb-1.0.so` (Linux) with a modified version without relinking qil. |
| E. No obstruction | qil does not check any signature/hash of `libusb-1.0.dll` / `libusb-1.0.so` at runtime. |

### Current binary ZIP contents

The current binary ZIP contains:

```
<zip root>/
├── qil.exe
├── README.md
└── RELEASE_NOTES.md
```

The ZIP currently contains neither `THIRD_PARTY_NOTICES.md` nor the LGPL-2.1
license text. The release requirements in the table above remain applicable
to distributions of qil with libusb.

Since qil now dynamically links libusb, releases that ship
`libusb-1.0.dll` (Windows) or `libusb-1.0.so` (Linux) alongside the
binary are also distributing libusb bits. Those distributions must
provide the prominent notice and LGPL-2.1 text described above. The
current binary ZIP does not contain the LGPL-2.1 text.

---

## 3. What **downstream redistributors** of qil binaries must do

Anyone who takes `qil.exe` (or the Linux binary) and ships it as
part of a larger product is redistributing a work that dynamically
links libusb. They inherit obligations A–E above with respect
to *their* distribution. Concretely, any downstream product that
bundles qil must:

1. **Include the LGPL-2.1 license text** in the final product
   (typically under `Licenses/` inside the installer or in the
   "About" / "Acknowledgements" dialog).
2. **Include an attribution notice** stating that the product
   contains qil, which dynamically links libusb under
   LGPL-2.1-or-later. A single paragraph is enough.
3. **Provide access to the exact libusb source** (link to the
   upstream release tag used by qil; include any patches that
   exist in `src/qds/libusb/patches/`).
4. **Do not obstruct the user's ability to substitute a modified
   libusb.** Since qil uses dynamic linking, the user can simply
   replace `libusb-1.0.dll` / `libusb-1.0.so` with a modified
   version — this satisfies §6(b). Do not pin or signature-check
   the libusb shared library.
5. **Pass obligations further down the chain.** Anyone who takes
   that downstream product and redistributes it inherits the same
   list.

### Example passthrough notice for a downstream product

```
This product contains qil (Qualcomm Image Loader),
https://github.com/qualcomm/qil, which is licensed under the
BSD 3-Clause Clear License and dynamically links libusb
(https://libusb.info), licensed under the GNU Lesser General
Public License version 2.1 or (at your option) any later
version.

Copies of both licenses are included in this distribution under
"Licenses/". The corresponding source code of the libusb version
linked into qil is available from
https://github.com/libusb/libusb/releases/tag/v1.0.27 . The qil
source code is available from
https://github.com/qualcomm/qil .

The user may rebuild qil against a modified libusb by following
the build instructions in the qil repository.
```

---

## 4. Dynamic linking compliance summary

qil now uses dynamic linking for libusb on all platforms. This
satisfies LGPL §6(b) — the "shared library mechanism" — which
means:

- The user can replace `libusb-1.0.dll` (Windows) or
  `libusb-1.0.so` (Linux) with a modified version at any time.
- No object files or relinking scripts need to be shipped.
- Downstream consumers (open- or closed-source) comply with a
  one-line notice + shipping the replaceable shared library.

---

## 5. Change management

- Bumping the vendored libusb version
  - Update the tag / URL in `THIRD_PARTY_NOTICES.md`.
  - Verify the upstream `COPYING` license and update the license source
    link in `THIRD_PARTY_NOTICES.md`. Do not add a license-text copy to
    this repository.
  - Update any release-notes boilerplate that quotes the version.
- Applying a local patch to libusb
  - Put the patch under `src/qds/libusb/patches/NNNN-<description>.patch`.
  - Add a row to `THIRD_PARTY_NOTICES.md` listing the patch and
    its stated LGPL-2.1 licensing.
  - Ensure the release bundle continues to include the libusb
    source *or* a pointer plus the patch set.
- Removing libusb as a dependency
  - Delete the entries above when it actually leaves the tree.

---

## 6. Not legal advice

The above captures the project maintainers' best-effort
understanding of what LGPL-2.1 §6 requires of an open-source
consumer that dynamically links libusb. It does not replace review
by your legal team when shipping commercial products.
