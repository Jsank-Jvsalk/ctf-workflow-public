#!/usr/bin/env bash
# pcap_quickstart.sh — 3-minute PCAP triage (for Cyber Drill)
# Usage: pcap_quickstart.sh <capture.pcap>
set -u
if [ $# -lt 1 ]; then echo "Usage: $0 <capture.pcap>"; exit 1; fi
PCAP="$1"
OUT="/tmp/pcap_$$"

echo "==========================================="
echo " PCAP Quickstart — $(date)"
echo " Target: $PCAP"
echo "==========================================="

# 0. Protocol hierarchy first (what's actually in the capture)
echo
echo "[0] Protocol hierarchy (top 10)"
if command -v tshark >/dev/null 2>&1; then
    tshark -r "$PCAP" -q -z io,phs 2>/dev/null | head -20
else
    echo "    [!] tshark not installed — sudo apt install tshark"
    exit 1
fi

# 1. HTTP requests + responses
echo
echo "[1] HTTP traffic"
mkdir -p "$OUT/http"
tshark -r "$PCAP" -Y "http.request" -T fields -e http.host -e http.request.uri \
    2>/dev/null | head -20 | sed 's/^/    /'

# 2. Credentials in plaintext protocols
echo
echo "[2] Plaintext credentials"
tshark -r "$PCAP" -Y "ftp || telnet || http.authorization" \
    -T fields -e ip.src -e ip.dst -e ftp.request.arg -e http.authorization \
    2>/dev/null | head -20 | sed 's/^/    /'

# 3. HTTP file extraction
echo
echo "[3] HTTP files extracted to $OUT/http/"
tshark -r "$PCAP" -Y "http.response" -T fields -e http.file_data 2>/dev/null \
    | while read -r hex; do
        if [ -n "$hex" ]; then
            echo "$hex" | xxd -r -p > "$OUT/http/file_$(date +%s%N).bin" 2>/dev/null
        fi
    done
ls "$OUT/http/" 2>/dev/null | head -10 | sed 's/^/    /'

# 4. Flag hunt in all strings
echo
echo "[4] Flag hunt in all strings"
strings -n 6 "$PCAP" | grep -iE 'flag\{|ctf\{|bds\{|flagyard\{|password' | head -10 | sed 's/^/    /'

echo
echo "==========================================="
echo " Extracted: $OUT/http/"
echo "==========================================="
