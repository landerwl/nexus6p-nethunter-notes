#!/usr/bin/env python3
"""Fix linktype of a pcap captured by Android tcpdump on Nexus 6P (Nexmon monitor mode).
Android bcmdhd reports ARPHRD_ETHER (DLT_EN10MB=1), but frames are raw 802.11.
Usage: fixpcap.py in.pcap out.pcap   (or in-place: fixpcap.py in.pcap)
"""
import struct, sys
src = sys.argv[1]
dst = sys.argv[2] if len(sys.argv) > 2 else src
d = bytearray(open(src, 'rb').read())
magic = d[:4]
if magic == b'\xd4\xc3\xb2\xa1':
    endian = '<'
elif magic == b'\xa1\xb2\xc3\xd4':
    endian = '>'
else:
    sys.exit('not a pcap file')
lt = struct.unpack_from(endian + 'I', d, 20)[0]
print('old linktype', lt)
struct.pack_into(endian + 'I', d, 20, 105)  # DLT_IEEE802_11
open(dst, 'wb').write(d)
print('new linktype 105 (IEEE 802.11) ->', dst)
