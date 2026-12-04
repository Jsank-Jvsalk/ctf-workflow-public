# WORKFLOW ROUTER — "I see X, so I run Y"
# Usage: grep -i "keyword" ~/ctf/WORKFLOW_ROUTER.md
# Or read the whole file before drill.
# Or say "workflow" to any AI + paste challenge — it reads this file.

## CRITICAL: Two questions before anything
1. What is the FLAG FORMAT? (FlagY{ / CTF_BD{ / BDSEC{ / SCTF{ / flag{)
2. What is the FILE TYPE or URL PATTERN? (E01 / pcap / py / jar / PHP / JSON / WS)

## The 9 categories + fastest sub-type match

### WEB — "I see a URL or PHP/source code"
- `?page=`, `include`, LFI   → `scripts/web/web_lfi_rce.py` (P11, 10min)
- Login form, generic error  → `scripts/web/blind_sqli_binsearch.py` (P12, 15min)
- JWT in cookie              → `scripts/web/jwt_audit.py` (P14, 10min)
- URL preview / report       → `scripts/web/ssrf_bypass.py` (P15, 15min)
- `{{...}}` in response      → `scripts/web/ssti_jinja_bypass.py` (P16, 10min)
- `__proto__` accepted       → `scripts/web/proto_gadget_grep.sh` (P13, 15min)
- Rust `unsafe`              → `scripts/web/slow_body_leak.py` (P6, 20min)
- `/proxy`, `/ws`, WebSocket → `scripts/web/ws_bridge_client.py` (P8, 20min)
- `$fn($arg)` in PHP source  → P55, manual, 5min (highest severity!)
- `admin:adminXXX` in source → P56, manual, 2min
- Double-encoded `%25` path  → `scripts/web/scope_drift_sw.py` (P20/21, 15min)
- `sqlite_dbpage` query      → `scripts/web/dbpage_recover.py` (P22, 20min)
- Custom RPC / gateway       → P67-P68, manual + reasoning, 25min

### CRYPTO — "I see math, big numbers, crypto library imports"
- ECB, 16-byte blocks        → `scripts/crypto/ecb_byteat_a_time.py` (P29, 10min)
- `sha256(secret||data)`     → `scripts/crypto/hash_length_extend.py` (P30, 10min)
- Same `n`, two `e` values   → `scripts/crypto/rsa_coprime_e.py` (P31, 5min)
- `e=3`, short message       → `scripts/crypto/rsa_small_e.py` (P32, 3min)
- ECDSA, same `r` twice      → `scripts/crypto/ecdsa_nonce_reuse.py` (P8.1, 5min)
- ECDSA, partial nonce leak  → `scripts/crypto/hnp_lattice.py` (P8, 20min)
- Sparse vector + `Gh=0`     → `scripts/crypto/mitm_sparse.py` (P7, 30min)
- Python `random.getrandbits`→ `scripts/crypto/untwister_wrap.py` (P57, 20min)
- `srand(seed)` + xor       → `scripts/crypto/ctypes_glibc_rand.py` (P48, 10min)
- AES-ECB hardcoded key      → `scripts/crypto/aes_ecb_decrypt.py` (P49, 5min)
- `(x, y^2)` on unknown EC   → `scripts/crypto/ec_recover_from_y2.py` (P61, 15min)
- GF(p^n), quadratics        → SageMath pencil (P11, 60min)
- Multi-layer encoding       → `scripts/crypto/auto_decode_chain.py` (P4.15, 2min)
- Ambiguous spec / trace     → `scripts/crypto/ambiguity_score.py` (P4.16, 10min)

### FORENSICS — "I see .E01 / .pcap / image / audio / video / memory"
- `.E01`, `.dd`, `.raw` disk  → **`scripts/forensics/e01_triage.sh`** (P34, 5-10min)
- `.pcap`, `.pcapng` capture  → **`scripts/forensics/pcap_quickstart.sh`** (P12, 3-10min)
- PCAP mgmt-frame covert      → `scripts/forensics/pcap_covert_channel.py` (P17, 20min)
- Image (JPG/PNG/BMP) stego   → `scripts/forensics/steghide_autopass.sh` (P35, 10min)
- Two similar images          → `scripts/forensics/image_diff.sh` (P37, 5min)
- Video with hidden frames    → `scripts/forensics/video_frame_flag.sh` (P36, 20min)
- Windows Event Logs          → `scripts/ir/evtx_timeline.py` (P38, 15min)
- Autopsy deep dive           → `scripts/forensics/autopsy_workflow.md` (P34, 30min)

### PWN — "I see a binary, asks for input, has buffer"
- Buffer + win function       → `scripts/pwn/ret2win_tmpl.py` (P14.0, 15min)
- `signal(SIGSEGV, win)`      → `scripts/pwn/pwn_segv_win.py` (P46, 10min)
- `printf(input)` format str  → Manual %p/%s/%n (P53, 20min)
- SQL UAF + snapshot ptr      → `scripts/pwn/chaos_head_exploit.py` (P72, 60min)

### REV — "I see a binary, asks for flag, no exploit path"
- `strcmp` in binary          → `scripts/rev/gdb_strcmp.py` (P13, 3min)
- Pascal's triangle           → `scripts/rev/pascals_triangle_solve.py` (P50, 10min)
- `srand` + custom hash       → `scripts/crypto/ctypes_glibc_rand.py` (P48, 10min)
- AES-ECB hardcoded key       → `scripts/crypto/aes_ecb_decrypt.py` (P49, 5min)
- VM-based / obfuscated       → Manual Ghidra + script (P13.1, 60min)

### MISC — "I see CSV, ZIP parts, screenshot, 1000s of files"
- Split `.z01..z0N`           → `scripts/misc/split_archive.py` (P27, 3min)
- Screenshot of hexdump       → `scripts/misc/hexdump_rebuild.py` (P28, 5min)
- 1000s of candidate flags    → `scripts/misc/decoy_filter.py` (P26, 2min)
- CSV coords plot             → `scripts/misc/plot_coords.py` (P52, 2min)

### OSINT — "I see coordinates, image location, social media"
- CSV coords → image          → `scripts/misc/plot_coords.py` (P52, 2min)
- Geolocation from image      → Manual + Google Earth (P52.1, 10min)

### IR/APT — "I see attack chain, timeline, incident response"
- Windows event log timeline  → `scripts/ir/evtx_timeline.py` (P38, 15min)
- Autoruns persistence        → `scripts/ir/autoruns_triage.sh` (P39, 10min)
- Full attack chain           → `scripts/ir/attack_chain.py` (P40, 25min)

### NET — "I see a socket connection, nc, tcp stream"
- Stream reader auto-Enter    → `scripts/net/stream_reader.py` (P4.27, 10min)

## Sub-type not listed?
Run this:
    ls ~/ctf/scripts/<category>/
    grep -i <keyword> ~/ctf/PATTERNS.md
If nothing matches: it's a NOVEL challenge. Use M0.5 (ambiguity + oracle) 
and CD.11 (write to file, not paste). Log it with ctf gotcha.

## THE 6-MOVE WORKFLOW (every challenge, no exceptions)
1. CLASSIFY: category + sub-type (this file)
2. ARTIFACT PASS: file, strings, unzip, jadx, exiftool, tshark -q -z io,phs
3. ORACLE HUNT: what differs? Time, length, code, error text, endpoint
4. EXPLOIT: run the script. Read the output.
5. VERIFY: cross-witness flag. Derive, don't diff (P18).
6. CHANGELOG: ctf begin / solve / end

## The 5 things to check FIRST, always
1. file <target>              — what is this?
2. strings -n 6 <target> | grep -iE 'flag|ctf|bds|password'
3. exiftool <target>           — metadata
4. source code (if given)      — grep for sinks
5. wget/curl the URL           — raw response, not browser

## CD.2 — flag format first
- FlagY{32hex}     → flagyard
- CTF_BD{...}      → BGD e-GOV CIRT
- BDSEC{...}       → BDSec
- SCTF{...}        → SCTF
- flag{...}        → generic
- BUETCTF{...}     → BUET
