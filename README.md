# Nexus 6P (angler) — LineageOS 17.1 + Kali NetHunter 2026.3 notes

**Languages:** English | [Русский](README.ru.md)

Experimental notes for a Huawei/Google Nexus 6P (angler) running LineageOS 17.1
(Android 10) with Kali NetHunter 2026.3, Magisk 31.1 and a Google Camera port.
This is not a complete image and not a supported product.

> **Status: experimental, one phone.** The setup was assembled and tested on
> 2026-12-18. Most of it works; the known limitations are listed below. Read
> [docs/install.md](docs/install.md) and [docs/troubleshooting.md](docs/troubleshooting.md)
> before flashing anything.

**Made by a non-developer with AI assistance. No warranty.** See [NOTICE.md](NOTICE.md).

## What works (tested on the reference device)

- LineageOS 17.1 (Android 10) — the last community build available for angler
  (official support stopped at 15.1; 17.1 unofficial build from 2020-08-19).
- Kali NetHunter 2026.3 (Magisk module 1.4.0) with the bundled NetHunter kernel
  (`3.10.108-yesimxev`) and Kali Rolling 2026.3 chroot
  (`/data/local/nhsystem/kali-arm64`).
- Magisk 31.1 root with Zygisk enabled; superuser grants are pre-approved in
  the Magisk app (31.x removed interactive prompts).
- HID gadget: `/dev/hidg0` (keyboard) and `/dev/hidg1` (mouse) are present and
  visible to the USB host; keyboard injection verified with `hid-keyboard`.
- Nexmon monitor mode on the internal Broadcom BCM4358: raw 802.11 frames can be
  captured with `tcpdump` and decoded with `tshark` after fixing the pcap
  linktype (see [docs/nethunter-hid-monitor.md](docs/nethunter-hid-monitor.md)).
- Google Camera ports: PXv1.1 (GCam 6.3.020), cstark27 MGC 5.1.018 and
  Urnyx05 7.3 launch on Android 10; photo (4032x3024), video (1920x1080 H.264)
  and front camera (2448x3264) were verified with PX 6.3 and MGC 5.1.
  Gcam Services Provider is used because there are no GApps.
- F-Droid, Aurora Store (anonymous session) and Huawei AppGallery (with
  Huawei ID/HMS installed on first launch) run on the device.
- ADB over Wi-Fi can be made persistent with `persist.adb.tcp.port=5555`.

## Known limitations

- Android 10 with 2020-08 security patches: do not use this phone for banking
  or sensitive accounts. SELinux is Enforcing and `/data` is FBE-encrypted.
- Booting with the NetHunter kernel takes about 3–5 minutes on this hardware.
- No Night Sight: the ports that start on angler expose only Photo and Video.
  BSG GCam 8.1 (which has Night Sight) showed a black viewfinder.
- `airodump-ng` does not decode frames on this setup (libpcap reports a
  non-802.11 linktype); use `tcpdump` + `scripts/fixpcap.py` + `tshark` /
  `aircrack-ng` instead.
- Monitor mode tears down the Wi-Fi association; `monstop-nh` + `svc wifi enable`
  restores it, and sometimes a reboot is needed for traffic to work again.
- The Nexus 6P USB-C port is a known weak point. On the reference device data
  occasionally stopped working while charging still worked (VBUS present, USB
  gadget `DISCONNECTED`); replugging, flipping the USB-C plug, or another
  cable/port fixed it. Fastboot/TWRP need a working data connection.
- `airodump`/injection were not verified; only monitor capture was.
- NetHunter app needs busybox and superuser grants, and Magisk 31.1 finds a
  foreign `su` if NetHunter's busybox applets are not patched — see
  [docs/troubleshooting.md](docs/troubleshooting.md).

## Repository contents

| Path | Contents |
|---|---|
| [docs/install.md](docs/install.md) | Step-by-step build: TWRP, LineageOS 17.1, Magisk, NetHunter as Magisk module, busybox/Magisk fixes, GCam, F-Droid/Aurora/AppGallery |
| [docs/nethunter-hid-monitor.md](docs/nethunter-hid-monitor.md) | HID test, Nexmon monitor mode, `kalilibnexmon.so`, pcap linktype fix, capture workflow |
| [docs/troubleshooting.md](docs/troubleshooting.md) | All the pitfalls found on the way and how they were resolved |
| [scripts/post-fs-data.patched.sh](scripts/post-fs-data.patched.sh) | NetHunter module `post-fs-data.sh` patched for Magisk (busybox as real file, skip busybox `su` applet) |
| [scripts/fixpcap.py](scripts/fixpcap.py) | Fix pcap linktype (Ethernet → IEEE 802.11) for captures made by Android `tcpdump` |
| [scripts/monitor-capture.sh](scripts/monitor-capture.sh) | Device-side helper: enable Nexmon monitor, capture with tcpdump, restore Wi-Fi |
| [scripts/backup-partitions.sh](scripts/backup-partitions.sh) | Device-side helper: dump boot/recovery/persist/modem to `/sdcard` (sensitive — keep private) |
| [TESTED-ENVIRONMENT.md](TESTED-ENVIRONMENT.md) | Exact builds, versions and what was verified |

Backups, APK files, pcaps, keys and personal data are intentionally **not**
part of this repository.

## Quick links

- LineageOS 17.1 for angler (XDA, unofficial build by PixelBoot / 2020-08-19):
  <https://xdaforums.com/t/rom-unofficial-lineageos-17-1-for-nexus-6p-angler.4012099/>
- TWRP for angler: <https://twrp.me/angler/>
- Kali NetHunter 2026.3 angler (Android 10, "los-ten") installer:
  <https://artifacts.kali.org/images-nethunter/nethunter-installer/kali-2026.3/>
- Magisk releases: <https://github.com/topjohnwu/Magisk/releases>
- NetHunter kernel sources / `kalilibnexmon.so` for angler:
  <https://gitlab.com/kalilinux/nethunter/build-scripts/kali-nethunter-kernels>
- GCam ports: cstark27 <https://www.celsoazevedo.com/files/android/google-camera/dev-cstark27/>,
  Urnyx05 <https://www.celsoazevedo.com/files/android/google-camera/dev-urnyx05/>
- Gcam Services Provider: <https://github.com/lukaspieper/Gcam-Services-Provider>
- F-Droid: <https://f-droid.org/F-Droid.apk>

## Tested environment

See [TESTED-ENVIRONMENT.md](TESTED-ENVIRONMENT.md) for build numbers, kernel and
app versions. In short: Nexus 6P (angler), LineageOS
`17.1-20200819-UNOFFICIAL-angler`, kernel `3.10.108-yesimxev`, Magisk 31.1,
NetHunter 2026.3, Kali Rolling 2026.3.
