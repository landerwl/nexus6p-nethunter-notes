#!/system/bin/sh
# Dump boot/recovery/persist/modem partitions on Nexus 6P (angler) to /sdcard/bk.
#
# Run as root on the phone:
#   sh /data/local/tmp/backup-partitions.sh [out_dir]
# Then pull to a PC:
#   adb pull /sdcard/bk ./bk
#
# WARNING: the images are device-specific and sensitive:
#   - modem/persist contain IMEI / radio calibration data;
#   - do not publish them, do not flash images from another device.
# Keep the backups private (never commit them to a public repository).
#
# Restore examples:
#   fastboot flash boot boot.img
#   fastboot flash recovery recovery.img
#   persist/modem: only if you really need to restore them.

OUT="${1:-/sdcard/bk}"
mkdir -p "$OUT"

for p in boot recovery persist modem; do
  dd if=/dev/block/bootdevice/by-name/$p of="$OUT/$p.img" 2>/dev/null
  SIZE=$(ls -l "$OUT/$p.img" 2>/dev/null | awk '{print $5}')
  echo "$p -> $OUT/$p.img (${SIZE:-0} bytes)"
done

echo "Pull with: adb pull $OUT ./bk"
