# Credits and licenses

This repository is a collection of notes and workarounds from one Nexus 6P
(angler) running LineageOS 17.1 with Kali NetHunter 2026.3. Most of it is
assembled with AI assistance (DeepSeek). Everything is as-is; see
[LICENSE](LICENSE).

## Third-party work

- **LineageOS 17.1 for angler** — unofficial build by the LineageOS/angler
  community (XDA thread linked in the README). Not included here; its license
  and authorship belong to the LineageOS project and contributors.
- **TWRP** — Team Win Recovery Project; recovery image for angler from
  <https://twrp.me/angler/>. Not included here.
- **Magisk** — Copyright (c) topjohnwu and contributors, GPL-3.0. App and
  patched boot workflow are referenced, not redistributed.
- **Kali NetHunter** — Kali Linux / Offensive Security; NetHunter 2026.3
  installer and kernel for angler
  (`kali-nethunter-kernels`, `ten/angler-los`). The installer, kernel and
  chroot are not included. `scripts/post-fs-data.patched.sh` is a modified
  copy of `post-fs-data.sh` from the NetHunter angler installer's Magisk
  module (GPL-2.0-or-later, Kali NetHunter / Offensive Security); the changes
  are marked with `# patched:` comments.
- **kalilibnexmon.so** — from the Kali NetHunter kernel build scripts for
  angler (`kali-nethunter-kernels/ten/angler-los`), built on the Nexmon
  project (seemoo-lab/nexmon). Not included here; link in the README/docs.
- **Nexmon** — <https://github.com/seemoo-lab/nexmon>, GPL-3.0; monitor mode
  support for Broadcom chips.
- **Gcam Services Provider** — <https://github.com/lukaspieper/Gcam-Services-Provider>
  (GPL-3.0); APK not included.
- **Google Camera ports** (cstark27, Urnyx05, BSG) — third-party modifications
  of Google's proprietary Camera app; APKs are not included. Port pages are
  linked in the README.
- **Gcam Services Provider / F-Droid / Aurora Store / Huawei AppGallery** —
  third-party applications with their own licenses and terms; not included.
- **pcap linktype fix** (`scripts/fixpcap.py`) — original script written for
  this repository; the DLT_IEEE802_11 = 105 constant comes from libpcap.

## What is ours

The documentation, helper scripts (`fixpcap.py`, `monitor-capture.sh`,
`backup-partitions.sh`), the `# patched:` changes in
`post-fs-data.patched.sh` and the notes were written for this phone. They are
released under GPL-2.0-or-later (the NetHunter-derived script keeps its
upstream license).

## AI assistance

The repository was assembled by a non-developer with an AI assistant (DeepSeek).
It was tested on one phone only. Do not treat it as a supported product, and
read the warnings in each document before copying files to a device.
