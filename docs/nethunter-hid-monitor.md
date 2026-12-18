# NetHunter: HID and monitor mode on Nexus 6P

## HID (USB keyboard/mouse gadget)

On the reference device the USB gadget was configured as `ffs,hid` (adb + HID
at the same time), so the phone appeared to the PC as both an adb device and a
HID keyboard/mouse:

- `/dev/hidg0` — keyboard (`hidg0` on the phone; the host sees
  `... if01 ... event-kbd`)
- `/dev/hidg1` — mouse (`if02 ... event-mouse`)

The NetHunter app shows `HID Status: /dev/hidg0, /dev/hidg1` when this is
working.

### Testing keyboard injection

`hid-keyboard` (NetHunter module, `/system/xbin/hid-keyboard`) reads tokens from
stdin and sends HID reports to the gadget device. Tokens are space-separated
on one line; modifiers are written with a `--` prefix:

```sh
# Caps Lock keypress (toggles the Caps Lock LED on the host)
echo "caps-lock" | su -c "hid-keyboard /dev/hidg0 keyboard"

# Example: Ctrl+Shift+Return
echo "--left-ctrl --left-shift --return" | su -c "hid-keyboard /dev/hidg0 keyboard"

# Plain text is sent as separate tokens:
echo "a b c" | su -c "hid-keyboard /dev/hidg0 keyboard"
```

On the reference setup, sending `caps-lock` from the phone toggled the Caps
Lock LED on the host (checked via `/sys/class/leds/input*::capslock/brightness`),
and sending it again turned it off — i.e. the HID keyboard path works. The HID
mouse path was not separately exercised.

Notes:

- HID only reaches the USB host the phone is connected to. If the phone is
  connected only via Wi-Fi, HID has no target.
- The HID function must be enabled (the NetHunter module sets up `ffs,hid` on
  this kernel). If `sys.usb.config` / gadget state gets reset, check
  `cat /sys/devices/virtual/android_usb/android0/functions`.
- When using `hid-keyboard` through `adb shell`, remember that Magisk 31.1
  requires the shell (`com.android.shell`) to be granted root in the Magisk
  app, otherwise `su` returns `Permission denied`.

## Nexmon monitor mode (internal Broadcom BCM4358)

The NetHunter kernel for angler ships Nexmon support for the internal Wi-Fi
chip. NetHunter's helper scripts live in the module:

- `/system/xbin/nexutil`
- `/system/xbin/monstart-nh` — `nexutil -m2` + exports
  `LD_PRELOAD=/system/lib64/kalilibnexmon.so`
- `/system/xbin/monstop-nh`

The NetHunter 2026.3 angler build did **not** include `kalilibnexmon.so` in the
module, although `monstart-nh` referenced it. The file can be taken from the
NetHunter kernel repository for angler:

<https://gitlab.com/kalilinux/nethunter/build-scripts/kali-nethunter-kernels/-/raw/main/ten/angler-los/system/lib64/kalilibnexmon.so>

On the reference device it was installed in two places:

- `/data/adb/modules/nethunter/system/lib64/kalilibnexmon.so` — becomes
  `/system/lib64/kalilibnexmon.so` through the Magisk module (makes
  `monstart-nh` work as intended)
- `/data/local/nhsystem/kali-arm64/lib/kalilibnexmon.so` — inside the Kali
  chroot, for `LD_PRELOAD=/lib/kalilibnexmon.so` in the Kali shell

### Enable monitor mode and capture with tcpdump

```sh
# on the phone, as root
sh /system/xbin/monstart-nh        # or: ip link set wlan0 up; nexutil -m2
nexutil -m                          # should print: monitor: 2

# capture raw 802.11 frames (no LD_PRELOAD needed for tcpdump)
tcpdump -i wlan0 -w /sdcard/captures/mon.pcap -c 200
```

A typical capture contains 802.11 control/data/management frames, e.g.
RTS/CTS, QoS Data, Acknowledgement and Beacon frames. Because this is real
monitor mode on BCM4358, beacons from the surrounding networks appear in the
capture.

Restore after the capture:

```sh
sh /system/xbin/monstop-nh
svc wifi enable
nexutil -m                          # should print: monitor: 0
```

Or use the helper [scripts/monitor-capture.sh](../scripts/monitor-capture.sh):

```sh
adb push scripts/monitor-capture.sh /data/local/tmp/
adb shell 'su -c "sh /data/local/tmp/monitor-capture.sh 20 /sdcard/captures/test.pcap"'
adb pull /sdcard/captures/test.pcap
```

### pcap linktype: tcpdump writes Ethernet, frames are 802.11

Android's bcmdhd driver keeps `ARPHRD_ETHER` as the netdev type even in monitor
mode. `tcpdump` therefore writes a pcap with linktype **1 (Ethernet)**, while
the packet bytes are raw 802.11 frames. Wireshark/tshark then mis-decode them.
The fix is to rewrite the 4-byte linktype field in the pcap global header to
**105 (DLT_IEEE802_11)**:

```sh
python3 scripts/fixpcap.py mon.pcap mon-80211.pcap
tshark -r mon-80211.pcap -c 10
```

After the fix, tshark decodes the frames as 802.11 (RTS/CTS/QoS
Data/ACK/Beacon). The same fixed pcap can be fed to `aircrack-ng` or opened in
Wireshark. [scripts/fixpcap.py](../scripts/fixpcap.py) does exactly the 4-byte
change (supports both pcap endiannesses).

### Why airodump-ng did not work here

What was tried and observed:

1. Without `LD_PRELOAD`, `airodump-ng` in the Kali chroot fails with
   `ioctl(SIOCSIWMODE) failed: Operation not supported` — the Android driver
   does not implement the wireless-extensions monitor ioctl.
2. With `LD_PRELOAD=/lib/kalilibnexmon.so` and monitor mode enabled, `airodump-ng`
   starts and hops channels, but never lists any BSSID/station (CSV stays
   header-only).
3. The reason is the linktype mismatch above: libpcap hands airodump frames
   with a non-802.11 linktype, so airodump ignores them, even though the frames
   captured by `tcpdump` at the same time are genuine 802.11.

Practical workflow therefore: `tcpdump` (or `tshark -i wlan0`?) → `fixpcap.py`
→ `tshark` / Wireshark / `aircrack-ng` on the pcap. Frame injection was not
tested. `airmon-ng`/`airodump-ng` on a monitor interface are not available in
this setup.

### Side effects of monitor mode

- Enabling monitor mode disconnects Wi-Fi (Android loses the network). After
  `monstop-nh` + `svc wifi enable`, Wi-Fi may associate but carry no traffic
  (ping to gateway fails) until a reboot. Plan a reboot after monitor work if
  Wi-Fi is needed again.
- Run monitor captures from an adb shell over USB when possible; if you are
  connected only over Wi-Fi ADB, the connection drops as soon as monitor mode
  starts. A detached script (as in `monitor-capture.sh` via `nohup`) or
  persistent Wi-Fi ADB after reboot (`persist.adb.tcp.port=5555`) helps.
- AP association is restored by the reboot; monitor mode does not change any
  persistent Wi-Fi configuration.
