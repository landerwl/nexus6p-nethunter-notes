# Tested environment

All results below were obtained on one Nexus 6P (angler) on 2026-12-18.
Serial numbers, MAC addresses, IP addresses and network names are omitted.

## Device

| Item | Value |
|---|---|
| Model | Huawei/Google Nexus 6P (angler) |
| SoC | Qualcomm Snapdragon 810 (MSM8994) |
| RAM / storage | 3 GB / 64 GB |
| Bootloader | unlocked |
| Wi-Fi chip | Broadcom BCM4358 (internal, Nexmon-capable) |

## Software stack

| Component | Version / build |
|---|---|
| ROM | LineageOS `17.1-20200819-UNOFFICIAL-angler` |
| Android | 10 (security patch 2020-08-05) |
| Kernel | `3.10.108-yesimxev #1 SMP PREEMPT Thu Mar 23 10:36:46 GMT 2023 aarch64` (NetHunter kernel from the installer) |
| Recovery | TWRP `3.7.0_9-0-angler` |
| Magisk | 31.1 (31100), Zygisk enabled; modules: `hosts`, `nethunter` |
| NetHunter | 2026.3 installer `kali-nethunter-2026.3-angler-los-ten-full.zip`; Magisk module `nethunter` 1.4.0 |
| NetHunter apps | NetHunter 2026.3, NetHunter Terminal 2025.4, NetHunter KeX, NetHunter Store (+ privileged extension) |
| Kali chroot | Kali GNU/Linux Rolling 2026.3, aarch64, `/data/local/nhsystem/kali-arm64` |
| HID | `/dev/hidg0` (keyboard), `/dev/hidg1` (mouse); USB functions `ffs,hid` |
| ADB | USB + Wi-Fi (`persist.adb.tcp.port=5555`) |
| SELinux / encryption | Enforcing / FBE (`ro.crypto.state=encrypted`, `ro.crypto.type=file`) |
| Battery | health good, 100% at testing, ~30–40 °C idle |

## Apps installed for testing

| App | Version | Notes |
|---|---|---|
| Gcam Services Provider (`de.lukaspieper.gcam.services`) | 1.6.1 | GMS stubs for GCam on a no-GApps ROM |
| GCam PXv1.1 (`com.google.android.GoogleCameraPX`, cstark27) | 6.3.020.257052613 | Photo 4032x3024, video 1920x1080 H.264; main camera |
| GCam MGC 5.1.018 (`com.google.android.GoogleCamera`, cstark27) | 5.1.018.177470874 | Photo, video, front camera 2448x3264 |
| GCam Urnyx05 7.3 (`org.codeaurora.snapcam`) | 7.3.018.291816413 | Launch + viewfinder verified |
| Stock camera (`org.lineageos.snap`) | — | Disabled (`pm disable-user`) |
| F-Droid (`org.fdroid.fdroid`) | 2.0.3 | Repositories loaded |
| Aurora Store (`com.aurora.store`) | 4.8.5 | Anonymous session; test install via Aurora succeeded |
| Huawei AppGallery (`com.huawei.appmarket`) | 16.8.1.300 | Installs Huawei ID/HMS on first launch; asks for account sign-in |

## What was verified

- Boot to Android 10 with NetHunter kernel after reboot (3–5 min).
- Root: `su -c id` → `uid=0(root)`; Magisk app shows Magisk 31.1, Zygisk
  Enabled, no warning dialogs after the fixes in `docs/install.md`.
- NetHunter app: kernel, BusyBox `v1.38.0-NetHunter`, root
  `31.1:MAGISKSU`, HID `/dev/hidg0`, `/dev/hidg1`, NetHunter Terminal
  installed.
- Kali chroot: `nmap`, `sqlmap`, `apt 3.3.3`, `tshark`, `aircrack-ng`,
  `bettercap`, `msfconsole`, `reaver`, `wireshark`, `macchanger` present;
  `nmap`/`sqlmap` and `/etc/os-release` verified inside chroot.
- HID: sending `caps-lock` from the phone toggled the Caps Lock LED on the
  host and back (keyboard verified; mouse not separately tested).
- Monitor mode: `nexutil -m` → `monitor: 2`; `tcpdump` capture contained
  RTS/CTS/QoS Data/Ack/Beacon frames; after `fixpcap.py` `tshark` decoded them
  as 802.11. `airodump-ng` did not list BSSIDs (linktype mismatch).
- GCam: live viewfinder, 4032x3024 photo with HDR+, 1920x1080 video, front
  camera 2448x3264. BSG GCam 8.1: black viewfinder. Night Sight: not available
  in the working ports on this device.
- F-Droid index, Aurora anonymous catalogue and a test app installation through
  Aurora (Open Camera, then removed). AppGallery first-run flow only (root
  warning → HMS/Huawei ID → account sign-in; account setup left to the owner).
- ADB over Wi-Fi after reboots (`persist.adb.tcp.port=5555`), Wi-Fi and USB adb
  simultaneously.
- USB port note: data dropped once while charging (VBUS present, gadget
  `DISCONNECTED`); returned after replugging/cable-port change. Reboots take
  minutes with the NetHunter kernel.

## Not verified / not present

- Frame injection, `airodump-ng` capture, `airmon-ng` (not working in this
  setup).
- Night Sight / Portrait modes in GCam.
- Google Play Services / Play Store (no GApps; Aurora + GSP only).
- Any Android newer than 10 for angler (does not exist in this project).
