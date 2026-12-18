#!/system/bin/sh
# Nexmon monitor-mode capture helper for Nexus 6P (angler, Broadcom BCM4358).
#
# Run as root on the phone:
#   sh /data/local/tmp/monitor-capture.sh [seconds] [output.pcap]
#
# Monitor mode disconnects Wi-Fi, so either run it over USB adb or detached:
#   adb shell 'su -c "nohup sh /data/local/tmp/monitor-capture.sh 20 /sdcard/captures/test.pcap >/dev/null 2>&1 &"'
#
# Afterwards the Wi-Fi association is restored by "svc wifi enable"; if Wi-Fi
# has no traffic, reboot. Fix the pcap linktype on the PC before tshark/aircrack:
#   python3 fixpcap.py test.pcap test-80211.pcap
#   tshark -r test-80211.pcap

DUR="${1:-15}"
OUT="${2:-/sdcard/captures/mon-$(date +%Y%m%d-%H%M%S).pcap}"
mkdir -p "$(dirname "$OUT")" 2>/dev/null

echo "capture: $OUT (${DUR}s)"
ip link set wlan0 up 2>/dev/null
nexutil -m2 || { echo "nexutil -m2 failed"; exit 1; }
sleep 1
nexutil -m

timeout "$DUR" tcpdump -i wlan0 -w "$OUT" >/dev/null 2>&1
if [ -f "$OUT" ]; then
  echo "saved: $(ls -l "$OUT" | awk '{print $5}') bytes"
else
  echo "no capture file written"
fi

sh /system/xbin/monstop-nh 2>/dev/null || nexutil -m0 2>/dev/null
svc wifi enable 2>/dev/null
echo "monitor stopped, Wi-Fi re-enabled. If Wi-Fi has no traffic: reboot."
echo "On PC: python3 fixpcap.py <file.pcap> <file-80211.pcap> && tshark -r <file-80211.pcap>"
