#!/usr/bin/env bash
# e01_triage.sh — E01 disk image triage in 10 minutes (P34)
# Usage: e01_triage.sh <path/to/hdd.E01> [since_date]
# since_date format: "2025-01-01" (default: 1 year ago)
set -u

if [ $# -lt 1 ]; then
    echo "Usage: $0 <hdd.E01> [since_date]"
    echo "Example: $0 /evidence/hdd.E01 2025-06-01"
    exit 1
fi

E01="$1"
SINCE="${2:-$(date -d '1 year ago' '+%Y-%m-%d')}"
MNT_E01="/tmp/e01_$$_ewf"
MNT_DISK="/tmp/e01_$$_disk"
STRINGS_OUT="/tmp/e01_$$_strings.txt"

if [ ! -f "$E01" ]; then
    echo "[-] File not found: $E01"
    exit 1
fi

echo "==========================================="
echo " E01 Triage — $(date)"
echo " Target: $E01"
echo " Since:  $SINCE"
echo "==========================================="

# ---- 0. Confirm format ----
echo
echo "[0] Format check"
file "$E01"
SIZE=$(du -h "$E01" | cut -f1)
echo "    size: $SIZE"

# ---- 1. Metadata ----
echo
echo "[1] Image metadata (case/examiner/notes)"
if command -v ewfinfo >/dev/null 2>&1; then
    ewfinfo "$E01" 2>&1 | grep -iE 'case|examiner|note|description|acquisition|model|serial' | sed 's/^/    /'
else
    echo "    [!] ewfinfo not installed — sudo apt install ewf-tools"
fi

# ---- 2. Fast string hunt ----
echo
echo "[2] String hunt (30 sec on most images)"
echo "    writing to $STRINGS_OUT ..."
strings -n 6 "$E01" > "$STRINGS_OUT" 2>/dev/null
echo "    strings output: $(du -h "$STRINGS_OUT" | cut -f1)"
echo
echo "    Quick grep:"
grep -iE 'flag\{|ctf\{|bds\{|flagyard\{|flag\}|password|secret|token' "$STRINGS_OUT" \
    | head -20 \
    | sed 's/^/    /'

# ---- 3. Mount (read-only) ----
echo
echo "[3] Mounting image read-only"
mkdir -p "$MNT_E01" "$MNT_DISK"
if command -v ewfmount >/dev/null 2>&1; then
    ewfmount "$E01" "$MNT_E01" 2>/dev/null
    RAW=$(ls "$MNT_E01"/ewf* 2>/dev/null | head -1)
    if [ -n "$RAW" ]; then
        mount -o ro,loop "$RAW" "$MNT_DISK" 2>/dev/null
        if [ "$(ls -A "$MNT_DISK" 2>/dev/null)" ]; then
            echo "    mounted at $MNT_DISK"
        else
            echo "    [!] mount failed — try manual: mount -o ro,loop $RAW $MNT_DISK"
        fi
    else
        echo "    [!] ewfmount produced no ewf* device"
    fi
else
    echo "    [!] ewfmount not installed — sudo apt install ewf-tools"
fi

# ---- 4. Recent files heuristic ----
if [ -n "$(ls -A "$MNT_DISK" 2>/dev/null)" ]; then
    echo
    echo "[4] Recent files (since $SINCE) — THE KILLER MOVE"
    find "$MNT_DISK" -type f -newermt "$SINCE" \
        \( -name "*.txt" -o -name "*.zip" -o -name "*.jpg" -o -name "*.jpeg" \
           -o -name "*.png" -o -name "*.log" -o -name "*.pdf" -o -name "*.docx" \
           -o -name "*.xlsx" -o -name "*.eml" -o -name "*.pst" \) \
        2>/dev/null | head -50 | sed 's/^/    /'

    # ---- 5. User home dirs ----
    echo
    echo "[5] Recent user home files"
    find "$MNT_DISK/Users" -type f -newermt "$SINCE" 2>/dev/null | head -30 | sed 's/^/    /'
    find "$MNT_DISK/home" -type f -newermt "$SINCE" 2>/dev/null | head -30 | sed 's/^/    /'

    # ---- 6. Browser history ----
    echo
    echo "[6] Browser history candidates"
    find "$MNT_DISK" -name "History" -path "*Chrome*" 2>/dev/null | sed 's/^/    /'
    find "$MNT_DISK" -name "places.sqlite" 2>/dev/null | sed 's/^/    /'
    find "$MNT_DISK" -name "webcache" 2>/dev/null | sed 's/^/    /'
fi

# ---- 7. Binwalk for embedded archives ----
echo
echo "[7] Binwalk scan (embedded archives) — slow, run only if 1-6 failed"
echo "    Running binwalk on first 200MB..."
if command -v binwalk >/dev/null 2>&1; then
    head -c 200000000 "$E01" | binwalk - 2>/dev/null | head -30 | sed 's/^/    /'
else
    echo "    [!] binwalk not installed — sudo apt install binwalk"
fi

# ---- 8. Autopsy hint ----
echo
echo "[8] If all above failed AND you have 20+ min:"
echo "    autopsy &  # 30-min full ingest, last resort"
echo
echo "==========================================="
echo " Triage complete"
echo " Strings file: $STRINGS_OUT"
if [ -n "$(ls -A "$MNT_DISK" 2>/dev/null)" ]; then
    echo " Mounted at: $MNT_DISK  (unmount: umount $MNT_DISK $MNT_E01)"
fi
echo "==========================================="
