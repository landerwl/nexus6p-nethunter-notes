# Troubleshooting — what went wrong on the reference Nexus 6P and how it was fixed

## USB / fastboot / adb

**Symptom:** the phone charges, `usb/online=1`, `battery status: Full`, but the
PC sees no device and `cat /sys/devices/virtual/android_usb/android0/state`
says `DISCONNECTED`; no "new USB device" lines appear in the host kernel log.

**Diagnosis:** VBUS/power is present, data lines are not. Software USB reset
(`setprop sys.usb.config none; setprop sys.usb.config adb`) did not help — the
gadget stayed `DISCONNECTED`. This is the classic Nexus 6P USB-C port / cable
problem. In the working state the state is `CONFIGURED`.

**Fix:** physical — unplug/replug, rotate the USB-C plug 180°, gently move it
in the port, try another cable (data, not charge-only) and another PC port.
On the reference device it came back after replugging/another port; a passive
USB hub was not used. If fastboot (`fastboot devices`) sees the phone, data
lines are fine and the problem is software; if fastboot does not see it either,
it is cable/port.

**Fastboot / TWRP need working USB data.** Before risky boot changes, make sure
`adb devices` or `fastboot devices` shows the device, and keep
`boot.img`/`recovery.img` backups.

## TWRP

**Symptom:** after LineageOS boots, TWRP cannot read `/sdcard` (filenames look
like random garbage), so zips pushed to `/sdcard` are invisible.

**Cause:** LineageOS 17.1 encrypts `/data` (FBE) and TWRP 3.7.0_9 for angler
cannot decrypt it.

**Fix:** do not rely on TWRP + `/sdcard` after LOS booted. Push zips via
booted Android (`adb push`), use `adb sideload` from the PC, or install
NetHunter as a Magisk module while Android is running. For a clean reinstall,
`twrp format data` wipes `/data` (and `/sdcard`) and TWRP can then access it
again.

**Symptom:** after `twrp wipe data` (files only) LineageOS does not boot and
returns to TWRP; TWRP log mentions `--prompt_and_wipe_data
--reason=set_policy_failed:/data/misc`.

**Fix:** `twrp format data` (not just wipe) and reboot.

**Symptom:** `fastboot boot twrp.img` reports OKAY but TWRP does not come up
immediately and adb is absent for a while.

**Fix:** give it time; if it still does not appear, boot bootloader
(Vol Down + Power) → Recovery mode (TWRP is flashed in the recovery
partition). Note that TWRP's `adb` only works over USB, not Wi-Fi.

## LineageOS 17.1

- Only unofficial build available for angler: `17.1-20200819-UNOFFICIAL-angler`
  (Android 10, security patch 2020-08-05). There is no newer Android for this
  device.
- Data is FBE-encrypted (`ro.crypto.state=encrypted`, `ro.crypto.type=file`).
- Boot after a kernel change / with NetHunter kernel: 3–5 minutes on this
  hardware. adb/USB may appear only at the end.
- Not suitable for banking/sensitive accounts (old Android, old patches), even
  though SELinux is Enforcing.

## NetHunter installation

**Symptom:** TWRP install of the NetHunter zip fails:

```
! Error: Your /data partition appears to be empty. Please complete the Android setup wizard before installing Kali NetHunter!
```

**Fix:** install NetHunter as a **Magisk module from booted Android**
(Magisk → Modules → `+` → Install from storage), or
`su -c "magisk --install-module /path/nh.zip"`. The NetHunter 2026.3 zip has
`module.prop`/`customize.sh` and supports this flow. The first boot after the
NetHunter kernel was flashed took several minutes; do not panic.

**Symptom:** NetHunter app: `No busybox is detected, please make sure you have
busybox installed!!`

**Cause:** the app checks `/system/xbin/busybox_nh` with Java `File.exists()`;
the module's `post-fs-data.sh` recreated it every boot as a symlink to
`/data/adb/modules/nethunter/...`, which the app user cannot access.

**Fix:** [scripts/post-fs-data.patched.sh](../scripts/post-fs-data.patched.sh)
copies the busybox binary as a real file (`cp -f $XBIN/$busybox_nh busybox_nh`)
instead of a symlink, and makes the `busybox` link relative. Install it into
`/data/adb/modules/nethunter/post-fs-data.sh`, reboot, and verify as a
non-root shell:

```sh
adb shell 'ls -l /system/xbin/busybox_nh; test -x /system/xbin/busybox_nh && echo BUSYBOX_OK'
```

**Symptom:** NetHunter app starts but `Root Status` is missing or `su` fails
for apps.

**Fix:** Magisk 31.1 has no interactive prompts. Magisk → Superuser → `+` and
select the NetHunter apps plus `Оболочка` (`com.android.shell`) to allow them.
Granting shell root also makes `adb shell su` work.

## Magisk

**Symptom:** “Обнаружен неподдерживаемый бинарный файл 'su'. Пожалуйста,
удалите сторонний провайдер Root-прав…” / “Unsupported condition: a foreign
`su` binary was found”.

**Cause:** NetHunter's busybox applet farm symlinks every applet in
`/system/xbin`, including `su -> busybox_nh`. Magisk sees a foreign `su`.

**Fix:** skip the `su` applet in the patched `post-fs-data.sh`
(`[ "$applet" = "su" ] && continue`) and remove the existing symlink
(`rm -f /data/adb/modules/nethunter/system/xbin/su`); after reboot
`which -a su` must show only `/sbin/su`.

**Symptom:** Magisk app says “Требуется расширенная установка / Необходимо
переустановить Magisk… (не из recovery)” and the home screen shows
`Ramdisk: Нет`.

**Cause:** Magisk was installed into boot by TWRP, not by the app; combined
with the foreign `su` the app refused to proceed.

**Fix:** after removing the foreign `su`, Magisk → Install → **Automatically
install (recommended)** (Direct Install). It patches the current boot
(NetHunter kernel preserved; log says `Magisk patched boot image detected`).
Reboot. Both warnings disappear; Zygisk shows Enabled. `magisk -v` still prints
`31.1:MAGISK:R` (normal for 31.1), and `Ramdisk: Нет` stays as a cosmetic
indicator because the stock angler boot image has no ramdisk.

**If Direct Install breaks boot:** restore the previous boot image with
`fastboot flash boot boot.img` (phone in fastboot), then debug.

## ADB over Wi-Fi

- Enable persistent TCP adb with `su -c "setprop persist.adb.tcp.port 5555"`
  and reboot. The property survives reboots; `adbd` listens on 5555 after boot.
- The phone's IP is assigned by DHCP. Reserve it in the router or configure a
  static IP on the phone (Wi-Fi settings → Modify → Advanced → IP settings:
  Static). Android 10 does not advertise ADB via mDNS (`adb mdns services` is
  empty), so `adb connect <IP>:5555` needs the IP.
- A first-time connection from a new PC requires the usual “Allow USB
  debugging?” confirmation on the phone; the key is then stored in
  `/data/misc/adb/adb_keys`. If adb says `unauthorized`, unlock the phone and
  confirm the prompt.
- Over USB, use the device serial (`adb -s <serial> ...`) when both USB and
  Wi-Fi adb are connected; otherwise adb reports “more than one device”.
- Security: port 5555 is reachable from the local network, but access still
  requires an authorized adb key. Disable with
  `su -c "setprop persist.adb.tcp.port 0"` + reboot.

## Wi-Fi and monitor mode

- **`airodump-ng` fails:** without `LD_PRELOAD` — `ioctl(SIOCSIWMODE) failed:
  Operation not supported`; with `kalilibnexmon.so` it runs but captures
  nothing because libpcap reports a non-802.11 linktype. Use `tcpdump` +
  `scripts/fixpcap.py` + `tshark`/`aircrack-ng`.
- **Missing `kalilibnexmon.so`:** NetHunter 2026.3 angler module does not ship
  it. Fetch from the NetHunter kernel repo (`ten/angler-los/system/lib64/`) and
  place in the module (`system/lib64/`) and in the chroot (`/lib/`). See
  [nethunter-hid-monitor.md](nethunter-hid-monitor.md).
- **Wi-Fi connects but has no traffic after monitor mode:** reboot. `monstop-nh`
  + `svc wifi enable` alone sometimes leaves the interface associated but
  dead.
- Monitor mode breaks the Wi-Fi association while active; Wi-Fi ADB drops.
  Capture from a detached script or via USB adb.
- HID keyboard test: `echo "caps-lock" | su -c "hid-keyboard /dev/hidg0
  keyboard"`; tokens are space-separated on one line, modifiers are `--left-ctrl`
  etc. `hid-keyboard` with `caps-lock` as an option (`--caps-lock`) gives
  `unknown option`.

## GCam

- **Black viewfinder:** BSG MGC 8.1 on angler; unusable.
- **Working:** PXv1.1 (cstark27 GCam 6.3.020, package
  `com.google.android.GoogleCameraPX`), cstark27 MGC 5.1.018
  (`com.google.android.GoogleCamera`), Urnyx05 7.3
  (`org.codeaurora.snapcam`).
- Disable the stock LineageOS camera (`pm disable-user --user 0
  org.lineageos.snap`) and reboot before testing GCam; several ports crash or
  produce black preview while the stock camera is active.
- No GApps: install Gcam Services Provider (`de.lukaspieper.gcam.services`),
  otherwise GCam complains about missing Google Play Services.
- Only Photo/Video modes are available on angler; no Night Sight/Portrait.
  This is a limitation of the ports, not a bug in the build.
- GCam 5.1/6.3 may leave a 0-byte `VID_..._1.mp4` next to the real recording;
  delete it.
- Photos: 4032x3024 (12 MP); video: 1920x1080 H.264 (~17–18 Mbit/s); front
  camera: 2448x3264 (8 MP). Test photos are not in the repository.

## F-Droid / Aurora / AppGallery

- F-Droid from <https://f-droid.org/F-Droid.apk>; first start fetches the
  repository index.
- Aurora Store 4.8.5 is in the F-Droid repository (`com.aurora.store`); first
  start → **Anonymous**. If the anonymous session fails (network blocks the
  Aurora API), sign in with a Google account or retry later.
- Installing via Aurora shows the system confirmation “Install this app?”;
  allow “Install unknown apps”/`REQUEST_INSTALL_PACKAGES` for Aurora and
  F-Droid (`appops set ... allow`).
- AppGallery 16.8.1.300: first launch warns about root and asks to install HMS
  Core (Huawei ID, ~57 MB). After that, a HUAWEI account sign-in screen is
  shown; AppGallery does not reach its home screen without signing in.
  Rooted devices trigger a security warning from Huawei; account use is at
  your own risk.

## Miscellaneous

- **Battery/heat:** the reference unit stayed healthy (battery health good,
  ~30–40 °C), but the Snapdragon 810 is hot and slow; load average ~7 and
  2.5 GB RAM used out of 2.8 GB are normal for this setup. Do not expect
  smooth performance.
- **`magisk -v` → `31.1:MAGISK:R`:** normal output of Magisk 31.1 (the `:R`
  suffix is not an error).
- **`Ramdisk: Нет`:** cosmetic; the stock angler boot image has no ramdisk.
- **Backups:** keep `boot.img`, `recovery.img`, `persist.img`, `modem.img`,
  `adb.tar` and adb keys private. They were deliberately excluded from this
  repository (IMEI/radio data, keys, personal configuration).
