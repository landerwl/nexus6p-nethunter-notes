# Install notes — Nexus 6P (angler), LineageOS 17.1 + NetHunter 2026.3

This is the sequence that produced the working device on 2026-12-18. It is a
record of a single successful attempt, not a polished installer. Commands are
shown for Linux (adb/fastboot from Android platform-tools).

> **Read first.** Unlocking the bootloader / flashing wipes data. The phone is
> an old device: make backups, keep a working USB data cable, and do not flash
> when the battery is low. Everything here is at your own risk.

Assumed files (names as downloaded):

- `twrp-3.7.0_9-0-angler.img` — TWRP for angler (<https://twrp.me/angler/>)
- `lineage-17.1-20200819-UNOFFICIAL-angler.zip` — LineageOS 17.1 (XDA thread:
  <https://xdaforums.com/t/rom-unofficial-lineageos-17-1-for-nexus-6p-angler.4012099/>;
  the build was distributed via a Google Drive folder linked in the thread)
- `Magisk-v31.1.apk` — Magisk 31.1
- `kali-nethunter-2026.3-angler-los-ten-full.zip` — NetHunter 2026.3 (Android
  10 build for angler), from
  <https://artifacts.kali.org/images-nethunter/nethunter-installer/kali-2026.3/>
- GCam APKs (PXv1.1 6.3.020, cstark27 MGC 5.1.018, Urnyx05 7.3) and
  `GcamServicesProvider.apk` (v1.6.1)
- `F-Droid.apk`, Aurora Store APK (`com.aurora.store`), AppGallery APK

Not included in the repository: ROM/NetHunter zips, APKs, backups.

## 0. Prerequisites and backups

- Bootloader unlocked (`fastboot getvar unlocked` → `unlocked: yes`).
- Battery charged (the reference phone was at 99–100%).
- USB data connection works. The 6P USB-C port is fragile: if `fastboot devices`
  or `adb devices` does not see the phone while it charges, try another cable,
  another port, or flip the USB-C plug (see [troubleshooting.md](troubleshooting.md)).

Back up at least the boot and recovery partitions (and ideally `persist` and
`modem`) **before** flashing anything. These images are sensitive (IMEI/radio
calibration) — keep them private, never commit them.

On the device (root required; use TWRP's shell or an already-rooted system):

```sh
# device-side, as root
sh scripts/backup-partitions.sh /sdcard/bk
```

Pull to a PC (`adb pull /sdcard/bk`). Later, `boot.img`/`recovery.img` can be
flashed with `fastboot flash boot ...` / `fastboot flash recovery ...`.
Store `persist.img`/`modem.img` safely; do not flash them unless you really
need to restore them.

## 1. TWRP

With the phone in bootloader/fastboot mode (power off, hold **Vol Down** while
plugging USB):

```sh
fastboot flash recovery twrp-3.7.0_9-0-angler.img
fastboot boot twrp-3.7.0_9-0-angler.img      # temporary boot into TWRP
```

If `fastboot boot` does not come up, reboot with **Vol Down + Power** →
bootloader → **Recovery mode**. TWRP has `adb` in recovery and root in
`adb shell`.

## 2. LineageOS 17.1

1. In TWRP, install the ROM by sideload (or copy it to the phone and use
   Install):

   ```sh
   adb sideload lineage-17.1-20200819-UNOFFICIAL-angler.zip
   ```

2. **Format data** — a simple file wipe is not enough. The ROM encrypts
   `/data` (FBE); TWRP 3.7.0_9 cannot decrypt FBE, so `/sdcard` becomes
   unreadable in TWRP. In TWRP: `Wipe → Format Data` (or from adb shell:
   `twrp format data`). Note: this erases internal storage including any zips
   you pushed there.

   On the reference device, after `twrp wipe data` (files only) the first boot
   got stuck and returned to TWRP (`--prompt_and_wipe_data
   --reason=set_policy_failed:/data/misc`); `twrp format data` fixed it and
   LineageOS booted to the setup wizard.

3. Reboot to system and complete the initial setup (or skip it). Enable
   Developer options → USB debugging if you want adb in the system.

## 3. Magisk (initial)

Two ways; the one used on the reference device:

1. Push Magisk (rename the APK to `magisk.zip`) and install in TWRP:

   ```sh
   adb push Magisk-v31.1.apk /sdcard/magisk.zip
   adb shell twrp install /sdcard/magisk.zip
   ```

2. Reboot to Android. Install the Magisk app (`adb install Magisk-v31.1.apk`).

3. The app will complain that Magisk was installed from recovery and offer
   “Additional setup”. On the reference device this dialog went away only after
   the final Magisk Direct Install described in section 5 (after the NetHunter
   busybox/su issues were fixed). Do not fight it at this stage; the root
   daemon already works and is needed to install NetHunter as a module.

   If you prefer a cleaner start, patch the current boot image from the app
   (“Install → Select and Patch a File”) and flash it with
   `fastboot flash boot`, rather than installing Magisk from TWRP.

## 4. NetHunter 2026.3 — install as a Magisk module (not from TWRP)

Installing the NetHunter zip from TWRP fails on this ROM:

```
! Error: Your /data partition appears to be empty. Please complete the Android setup wizard before installing Kali NetHunter!
```

Also TWRP cannot read the encrypted `/sdcard`. The working path is to install
it from the booted Android as a Magisk module (the zip contains `module.prop`
and `customize.sh` and supports the Magisk/KernelSU module flow).

1. Boot LineageOS and complete/skip setup.
2. Push the zip into the phone's storage:

   ```sh
   adb push kali-nethunter-2026.3-angler-los-ten-full.zip /sdcard/Download/nh.zip
   ```

   (2.09 GB; over USB it took ~2 minutes, over Wi-Fi longer.)
3. Magisk app → **Modules** → `+` → **Install from storage** → select `nh.zip`
   → confirm. Alternatively, with root: `su -c "magisk --install-module
   /sdcard/Download/nh.zip"`.
4. The installer extracts the Kali chroot (1.4 GB) and flashes the NetHunter
   kernel (`kernel-nethunter.zip`, AnyKernel3). On the reference phone it took
   about 15 minutes. Apps installed: NetHunter, NetHunter Terminal, NetHunter
   KeX, NetHunter Store (+ privileged extension).
5. Reboot. **The first boot with the NetHunter kernel takes 3–5 minutes**; do
   not assume a bootloop too early. USB may not enumerate until Android is up.
6. First boot also installs the `nethunter` Magisk module
   (`/data/adb/modules/nethunter`) and the chroot at
   `/data/local/nhsystem/kali-arm64`.

Root grants in Magisk 31.1: there are no interactive prompts. Open Magisk →
**Superuser** → `+` and tick: NetHunter, NetHunter KeX, NetHunter Terminal,
NetHunter Store privileged extension, and `Оболочка` (`com.android.shell`,
this grants root to `adb shell`). The list is saved and used by `su`.

## 5. Fixes required for full NetHunter/Magisk functionality

### 5.1. “No busybox is detected” in the NetHunter app

The NetHunter app checks `/system/xbin/busybox_nh` with a plain Java
`File.exists()`. The module's `post-fs-data.sh` originally creates
`busybox_nh` as a symlink to `/data/adb/modules/nethunter/...`, which the app
user cannot traverse (and `/data/adb` is root-only), so the check fails even
though busybox works as root.

Fix: make `busybox_nh` a real file and skip the foreign `su` applet:

- Use [scripts/post-fs-data.patched.sh](../scripts/post-fs-data.patched.sh):
  - `rm -f ...; ln -sf ... busybox_nh` → `cp -f $XBIN/$busybox_nh busybox_nh`
  - `busybox` symlink made relative (`ln -s busybox_nh`)
  - in the applet loop: `[ "$applet" = "su" ] && continue` (see 5.2)
- Install it into the module and reboot:

  ```sh
  adb push scripts/post-fs-data.patched.sh /data/local/tmp/post-fs-data.sh
  adb shell 'su -c "cp /data/local/tmp/post-fs-data.sh /data/adb/modules/nethunter/post-fs-data.sh; chmod 755 /data/adb/modules/nethunter/post-fs-data.sh"'
  adb reboot
  ```

After reboot, as a non-root shell:

```sh
adb shell 'ls -l /system/xbin/busybox_nh; test -x /system/xbin/busybox_nh && echo BUSYBOX_OK'
```

It must be a regular file (not a symlink) and be `BUSYBOX_OK`. The NetHunter
app then shows kernel/busybox/root/HID status.

### 5.2. Magisk warnings: “unsupported su” and “reinstall Magisk in the app”

Two separate issues:

1. **“Обнаружен неподдерживаемый бинарный файл 'su'”** — NetHunter's busybox
   applet farm creates `/system/xbin/su -> busybox_nh` (a third-party `su`).
   Magisk detects a foreign root provider. The patched `post-fs-data.sh`
   skips the `su` applet; remove the existing link once:
   `su -c "rm -f /data/adb/modules/nethunter/system/xbin/su"` (it disappears
   from `/system/xbin` after reboot; verify `which -a su` shows only
   `/sbin/su`).
2. **“Необходимо переустановить Magisk… (не из recovery)”** — Magisk was
   installed from TWRP. After the foreign `su` is gone, finalize from the app:
   Magisk → **Install** → **Automatically install (recommended)** (Direct
   Install). The log on the reference device was:

   ```
   - Target image: /dev/block/by-name/boot
   - Device platform: arm64-v8a
   - Installing: 31.1 (31100)
   - Unpacking boot image
   - Checking ramdisk status
   - Magisk patched boot image detected
   - Patching ramdisk
   - Pre-init storage partition: userdata
   - Repacking boot image
   - Flashing new boot image
   - All done!
   ```

   This preserves the NetHunter kernel (it patches the existing boot image).
   Reboot. On the reference device both dialogs disappeared, Zygisk showed
   **Enabled**, and root/modules/HID/chroot kept working.

Notes:

- `magisk -v` prints `31.1:MAGISK:R` — normal for Magisk 31.1.
- The Magisk home screen still shows `Ramdisk: Нет` (the stock angler boot
  image has no ramdisk); it is cosmetic and does not affect root or modules.

## 6. Google Camera (no GApps)

On Android 10 the following ports launched and worked on angler:

| Port | Package | Result |
|---|---|---|
| PXv1.1 (cstark27, GCam 6.3.020) | `com.google.android.GoogleCameraPX` | Photo 4032x3024, video 1080p H.264 — **main choice** |
| cstark27 MGC 5.1.018 | `com.google.android.GoogleCamera` | Photo 4032x3024, video 1080p, front 2448x3264 |
| Urnyx05 7.3 | `org.codeaurora.snapcam` | Launch and live viewfinder verified |
| BSG MGC 8.1 (`gcam81.apk`) | `org.codeaurora.snapcam` | **Black viewfinder**, unusable |

Steps:

1. Disable the stock camera and reboot (recommended in XDA threads for 6P):

   ```sh
   adb shell pm disable-user --user 0 org.lineageos.snap
   adb reboot
   ```

2. Install Gcam Services Provider (`de.lukaspieper.gcam.services`) — GCam
   needs Play Services stubs on a no-GApps ROM. Grant camera/location/storage
   permissions.
3. Install a GCam port. Grant permissions:

   ```sh
   for p in android.permission.CAMERA android.permission.RECORD_AUDIO \
            android.permission.ACCESS_FINE_LOCATION android.permission.ACCESS_COARSE_LOCATION \
            android.permission.READ_EXTERNAL_STORAGE android.permission.WRITE_EXTERNAL_STORAGE; do
     adb shell pm grant <package> $p
   done
   ```

4. Notes: only Photo and Video modes are exposed on angler — no Night Sight
   (mods hide it for non-Pixel devices; BSG 8.1 which has it is black).
   GCam 5.1/6.3 sometimes create a 0-byte duplicate `VID_..._1.mp4` when
   stopping a recording; delete it. Front camera works (8 MP).

## 7. F-Droid, Aurora Store, Huawei AppGallery

- **F-Droid**: install `F-Droid.apk` from <https://f-droid.org/F-Droid.apk>
  (v2.0.3 on the reference device). Repo index loads on first run.
- **Aurora Store 4.8.5**: available from the F-Droid repository
  (`com.aurora.store`). Choose **Anonymous** on first run; the Play catalogue
  loaded and an app installed via Aurora was verified (system “Install this
  app?” confirmation appears; grant `REQUEST_INSTALL_PACKAGES` to Aurora and
  F-Droid for smoother installs:

  ```sh
  adb shell appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow
  adb shell appops set org.fdroid.fdroid REQUEST_INSTALL_PACKAGES allow
  ```

  The reference network was able to reach Aurora's anonymous API; on networks
  where it is blocked, sign in with a Google account or wait/retry.
- **Huawei AppGallery 16.8.1.300**: install the APK. On first launch it warns
  that the device is rooted and offers to install **HMS Core / Huawei ID**
  (~57 MB) — allow it, then sign in/register a HUAWEI account to use
  AppGallery. Without an account, AppGallery does not go to its home screen.

## 8. Persistent ADB over Wi-Fi

With root on the phone:

```sh
adb shell su -c "setprop persist.adb.tcp.port 5555"
```

After a reboot `adbd` listens on TCP 5555 automatically (verified across
several reboots). Requirements: Wi-Fi connected and USB debugging enabled; the
PC's adb key must already be authorized (`/data/misc/adb/adb_keys`). Android 10
does not advertise ADB via mDNS, so use the phone's IP:

```sh
adb connect <PHONE_IP>:5555
```

Reserve the phone's IP in the router (or set a static IP on the phone) so the
address is stable. To disable: `su -c "setprop persist.adb.tcp.port 0"` and
reboot (or `adb usb`).

## 9. Final verification and backup refresh

After everything is configured, refresh the backups (boot changed after the
NetHunter kernel and Magisk Direct Install; `/data/adb` changed too):

```sh
adb shell 'su -c "sh scripts/backup-partitions.sh /sdcard/bk"'
adb pull /sdcard/bk ./bk
adb shell 'su -c "busybox tar -C /data -cf /sdcard/bk/adb.tar adb"'
adb pull /sdcard/bk/adb.tar ./bk
```

Useful checks:

```sh
adb shell su -c "uname -r; magisk -v; ls /data/adb/modules; ls /data/local/nhsystem/kali-arm64/etc/os-release; test -x /system/xbin/busybox_nh && echo BUSYBOX_OK"
adb shell 'which -a su'
```

Expected: `3.10.108-yesimxev`, `31.1:MAGISK:R`, modules `hosts` and
`nethunter`, chroot present, `BUSYBOX_OK`, and `su` only `/sbin/su`.

## Rollback

- Boot fails after a boot change: `fastboot flash boot boot.img` from your
  backup (phone in fastboot), or restore from TWRP.
- TWRP: `fastboot flash recovery twrp-3.7.0_9-0-angler.img` (already there).
- Full clean restart: flash TWRP, format data, sideload LineageOS, repeat.
- Never flash `persist.img`/`modem.img` from another device.
