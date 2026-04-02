#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════════╗
# ║  HACKIT — Cinematic Hacker Terminal Background Visual Effects   ║
# ║  For film/TV set dressing. Runs until killed (Ctrl+C).          ║
# ╚══════════════════════════════════════════════════════════════════╝

set -euo pipefail
trap 'tput cnorm; tput sgr0; clear; exit 0' INT TERM

# ── Terminal setup ──────────────────────────────────────────────────
tput civis          # hide cursor
stty -echo 2>/dev/null || true

COLS=$(tput cols)
ROWS=$(tput lines)

# ── Color codes ─────────────────────────────────────────────────────
RST="\033[0m"
BOLD="\033[1m"
DIM="\033[2m"

# greens
G1="\033[38;5;28m"   # dark green
G2="\033[38;5;34m"   # medium green
G3="\033[38;5;40m"   # bright green
G4="\033[38;5;46m"   # neon green
G5="\033[38;5;82m"   # lime

# ambers / yellows
A1="\033[38;5;136m"  # dark amber
A2="\033[38;5;178m"  # amber
A3="\033[38;5;220m"  # bright amber
A4="\033[38;5;214m"  # orange-amber

# whites / silvers
W1="\033[38;5;250m"  # silver
W2="\033[38;5;255m"  # bright white
W3="\033[37m"        # white

# accent colors (for pops of color)
CYAN="\033[38;5;51m"
BLUE="\033[38;5;33m"
DBLUE="\033[38;5;27m"
RED="\033[38;5;196m"
DRED="\033[38;5;124m"
MAGENTA="\033[38;5;201m"
PURPLE="\033[38;5;93m"
TEAL="\033[38;5;37m"

# background highlights
BG_RED="\033[48;5;52m"
BG_GREEN="\033[48;5;22m"
BG_BLUE="\033[48;5;17m"
BG_AMBER="\033[48;5;58m"

# arrays for quick random picks
GREENS=("$G1" "$G2" "$G3" "$G4" "$G5")
AMBERS=("$A1" "$A2" "$A3" "$A4")
ACCENTS=("$CYAN" "$BLUE" "$RED" "$MAGENTA" "$PURPLE" "$TEAL" "$DBLUE" "$DRED")
ALL_COLORS=("${GREENS[@]}" "${AMBERS[@]}" "$W1" "$W2" "${ACCENTS[@]}")

rcolor()  { echo -ne "${ALL_COLORS[$((RANDOM % ${#ALL_COLORS[@]}))]}" ; }
rgreen()  { echo -ne "${GREENS[$((RANDOM % ${#GREENS[@]}))]}" ; }
ramber()  { echo -ne "${AMBERS[$((RANDOM % ${#AMBERS[@]}))]}" ; }

# ── Fake data generators ───────────────────────────────────────────
rand_hex()    { head -c "$1" /dev/urandom 2>/dev/null | xxd -p 2>/dev/null | head -c "$1" ; }
rand_ip()     { echo "$((RANDOM%256)).$((RANDOM%256)).$((RANDOM%256)).$((RANDOM%256))" ; }
rand_ipv6()   { printf "%x:%x:%x:%x::%x" $((RANDOM%65535)) $((RANDOM%65535)) $((RANDOM%65535)) $((RANDOM%65535)) $((RANDOM%65535)) ; }
rand_mac()    { printf "%02x:%02x:%02x:%02x:%02x:%02x" $((RANDOM%256)) $((RANDOM%256)) $((RANDOM%256)) $((RANDOM%256)) $((RANDOM%256)) $((RANDOM%256)) ; }
rand_port()   { echo $((RANDOM%65535+1)) ; }
rand_hash()   { rand_hex 64 ; }
rand_word()   {
  local words=("kernel" "sysctl" "daemon" "mutex" "socket" "cipher" "entropy" "payload"
    "vector" "handshake" "tunnel" "proxy" "beacon" "rootkit" "exploit" "overflow"
    "injection" "privilege" "escalation" "obfuscate" "exfiltrate" "decrypt" "hash"
    "collision" "nonce" "keystream" "certificate" "revocation" "shellcode" "polymorphic"
    "metamorphic" "sandbox" "hypervisor" "firmware" "bootloader" "interrupt" "register"
    "stack" "heap" "buffer" "segment" "syscall" "ioctl" "mmap" "futex" "epoll"
    "ptrace" "seccomp" "namespace" "cgroup" "overlay" "veth" "bridge" "iptables"
    "netfilter" "conntrack" "nftables" "ebpf" "xdp" "dpdk" "rdma" "infiniband")
  echo "${words[$((RANDOM % ${#words[@]}))]}"
}

# ── Effect: Matrix rain (single burst of columns) ──────────────────
effect_matrix_rain() {
  local duration=$((3 + RANDOM % 5))
  local num_cols=$((COLS / 3))
  local end_time=$((SECONDS + duration))

  # character sets for matrix rain
  local chars="abcdefghijklmnopqrstuvwxyz0123456789@#$%&*!?><}{][|/\\~^"
  local katakana="アイウエオカキクケコサシスセソタチツテトナニヌネノハヒフヘホマミムメモヤユヨラリルレロワヲン"

  declare -A drop_row
  declare -A drop_col
  declare -A drop_speed
  declare -A drop_bright

  for ((i=0; i<num_cols; i++)); do
    drop_col[$i]=$((RANDOM % COLS))
    drop_row[$i]=$((RANDOM % ROWS))
    drop_speed[$i]=$((1 + RANDOM % 3))
    drop_bright[$i]=$((RANDOM % 2))
  done

  while ((SECONDS < end_time)); do
    for ((i=0; i<num_cols; i++)); do
      local r=${drop_row[$i]}
      local c=${drop_col[$i]}
      if ((r < ROWS)); then
        local ch
        if ((RANDOM % 3 == 0)); then
          local ki=$((RANDOM % ${#katakana}))
          # katakana are multi-byte, pick by index (each is 3 bytes in UTF-8)
          ch="${katakana:$((ki/3)):1}"
          ch=$(echo "$katakana" | grep -oP '.' | sed -n "$((RANDOM % 30 + 1))p" 2>/dev/null) || ch="ﾎ"
        else
          ch="${chars:$((RANDOM % ${#chars})):1}"
        fi

        # head of drop is bright white/green
        printf "\033[%d;%dH${BOLD}${G4}%s${RST}" "$r" "$c" "$ch"

        # trail chars get progressively dimmer
        if ((r > 1)); then
          local trail_ch="${chars:$((RANDOM % ${#chars})):1}"
          printf "\033[%d;%dH${G2}%s${RST}" "$((r-1))" "$c" "$trail_ch"
        fi
        if ((r > 3)); then
          local trail_ch2="${chars:$((RANDOM % ${#chars})):1}"
          printf "\033[%d;%dH${DIM}${G1}%s${RST}" "$((r-3))" "$c" "$trail_ch2"
        fi
        if ((r > 6)); then
          printf "\033[%d;%dH %s" "$((r-6))" "$c" " "
        fi

        drop_row[$i]=$((r + drop_speed[$i]))
      else
        # reset drop
        drop_col[$i]=$((RANDOM % COLS))
        drop_row[$i]=1
        drop_speed[$i]=$((1 + RANDOM % 3))
      fi
    done
    sleep 0.03
  done
}

# ── Effect: Hex dump scroll ────────────────────────────────────────
effect_hexdump() {
  local lines=$((10 + RANDOM % 30))
  local addr=$((RANDOM * RANDOM))

  printf "${BOLD}${CYAN}┌─── MEMORY DUMP 0x%08X ─── SECTOR %d ───┐${RST}\n" "$addr" "$((RANDOM%999))"
  for ((i=0; i<lines; i++)); do
    printf "${DIM}${A2}0x%08X${RST} │ " "$((addr + i*16))"
    for ((j=0; j<16; j++)); do
      local byte=$((RANDOM % 256))
      if ((byte == 0)); then
        printf "${DIM}${W1}00${RST} "
      elif ((byte > 0x7e)); then
        printf "${G3}%02x${RST} " "$byte"
      elif ((byte < 0x20)); then
        printf "${A3}%02x${RST} " "$byte"
      else
        printf "${W2}%02x${RST} " "$byte"
      fi
    done
    printf "│ "
    for ((j=0; j<16; j++)); do
      local byte=$((RANDOM % 95 + 32))
      printf "${G1}%b${RST}" "\\x$(printf '%02x' $byte)"
    done
    printf "\n"
    sleep 0.02
  done
  printf "${BOLD}${CYAN}└─── END DUMP ── %d BYTES ── CRC32: %08x ───┘${RST}\n\n" "$((lines*16))" "$((RANDOM*RANDOM))"
}

# ── Effect: Network scan ───────────────────────────────────────────
effect_netscan() {
  local count=$((8 + RANDOM % 20))
  local subnet="$((RANDOM%256)).$((RANDOM%256)).$((RANDOM%256))"

  printf "\n${BOLD}${TEAL}═══ NETWORK RECONNAISSANCE ═══${RST}\n"
  printf "${DIM}${W1}Scanning subnet ${CYAN}%s.0/24${RST}${DIM}${W1} ── Mode: SYN STEALTH${RST}\n\n" "$subnet"

  local services=("ssh" "http" "https" "ftp" "telnet" "mysql" "redis" "smtp" "dns" "rdp"
    "vnc" "mongodb" "postgres" "docker" "k8s-api" "etcd" "consul" "vault" "prometheus" "grafana")
  local states=("OPEN" "FILTERED" "CLOSED" "OPEN|FILTERED")
  local state_colors=("$G4" "$A3" "$RED" "$A2")

  printf "${BOLD}${W2}%-18s %-8s %-12s %-16s %s${RST}\n" "HOST" "PORT" "STATE" "SERVICE" "VERSION"
  printf "${DIM}${W1}%-18s %-8s %-12s %-16s %s${RST}\n" "────────────────" "──────" "──────────" "──────────────" "───────────────"

  for ((i=0; i<count; i++)); do
    local ip="${subnet}.$((RANDOM%254+1))"
    local port=$(rand_port)
    local si=$((RANDOM % ${#services[@]}))
    local sti=$((RANDOM % ${#states[@]}))
    local svc="${services[$si]}"
    local st="${states[$sti]}"
    local sc="${state_colors[$sti]}"
    local ver="$((RANDOM%9+1)).$((RANDOM%20)).$((RANDOM%100))"

    printf "${CYAN}%-18s${RST} ${A2}%-8s${RST} ${sc}%-12s${RST} ${G3}%-16s${RST} ${DIM}${W1}%s${RST}\n" \
      "$ip" "$port" "$st" "$svc" "$ver"

    if ((RANDOM % 4 == 0)); then
      printf "  ${DIM}${PURPLE}↳ SSL/TLS: %s ── Cipher: %s${RST}\n" \
        "TLSv1.$((RANDOM%3+1))" "AES-$((RANDOM%2*128+128))-GCM-SHA$((RANDOM%2*128+256))"
    fi

    sleep 0.05
  done

  printf "\n${BOLD}${TEAL}Scan complete: ${W2}%d hosts ── %d open ── %d filtered${RST}\n\n" \
    "$count" "$((RANDOM%count))" "$((RANDOM%count))"
}

# ── Effect: Fake compilation / build log ───────────────────────────
effect_compile() {
  local files=("core/crypto_engine.c" "net/tunnel.c" "sys/rootkit.c" "lib/payload.c"
    "drivers/inject.c" "arch/x86/shellcode.S" "fs/exfil.c" "mm/stealth_alloc.c"
    "security/bypass.c" "net/c2_channel.c" "crypto/aes_custom.c" "kernel/hook.c"
    "lib/obfuscate.c" "net/dns_tunnel.c" "sys/persistence.c" "arch/arm/payload.S"
    "drivers/keylog.c" "fs/hidden_fs.c" "mm/vmcloak.c" "security/priv_esc.c")
  local warnings=("implicit declaration of function 'inject_payload'"
    "unused variable 'backdoor_key'"
    "pointer targets differ in signedness"
    "comparison between signed and unsigned"
    "cast to pointer from integer of different size"
    "format '%x' expects 'unsigned int' but argument is 'void *'"
    "dereferencing type-punned pointer will break strict-aliasing")

  printf "\n${BOLD}${A3}━━━ BUILD SYSTEM v4.2.0 ━━━${RST}\n"
  printf "${DIM}${W1}Target: x86_64-unknown-linux-gnu ── Optimization: -O3 -march=native${RST}\n\n"

  for f in "${files[@]}"; do
    printf "${G3}[CC]${RST}  ${W2}%s${RST}" "$f"

    # sometimes show a warning
    if ((RANDOM % 4 == 0)); then
      local wi=$((RANDOM % ${#warnings[@]}))
      printf "\n  ${A3}⚠  warning:${RST} ${DIM}${W1}%s${RST}" "${warnings[$wi]}"
    fi
    printf "\n"
    sleep 0.04
  done

  printf "\n${G3}[LD]${RST}  ${W2}Linking → ${BOLD}${CYAN}exploit.elf${RST}\n"
  sleep 0.1
  printf "${G3}[STRIP]${RST}  ${W2}Stripping symbols...${RST}\n"
  sleep 0.05
  printf "${G3}[PACK]${RST}  ${W2}UPX compression: ${A2}427KB → 189KB${RST} ${DIM}(55.7%%)${RST}\n"
  printf "${G3}[SIGN]${RST}  ${W2}SHA256: ${DIM}${G1}$(rand_hash)${RST}\n"
  printf "\n${BOLD}${G4}✓ Build successful${RST} ${DIM}── 20 objects ── 0 errors ── %d warnings${RST}\n\n" "$((RANDOM%5))"
}

# ── Effect: Encryption / decryption stream ─────────────────────────
effect_crypto() {
  local lines=$((15 + RANDOM % 25))
  local modes=("AES-256-CTR" "ChaCha20-Poly1305" "Camellia-256-CBC" "Serpent-256-CFB"
    "Twofish-256-OFB" "ARIA-256-GCM" "SM4-128-CCM")
  local mode="${modes[$((RANDOM % ${#modes[@]}))]}"

  printf "\n${BOLD}${MAGENTA}╔═══ CRYPTOGRAPHIC OPERATION ═══╗${RST}\n"
  printf "${MAGENTA}║${RST} ${W2}Mode: ${CYAN}%s${RST}\n" "$mode"
  printf "${MAGENTA}║${RST} ${W2}Key:  ${DIM}${G2}$(rand_hash | head -c 64)${RST}\n"
  printf "${MAGENTA}║${RST} ${W2}IV:   ${DIM}${A2}$(rand_hex 32)${RST}\n"
  printf "${MAGENTA}╚═══════════════════════════════╝${RST}\n\n"

  for ((i=0; i<lines; i++)); do
    local pct=$((i * 100 / lines))
    local bar_width=30
    local filled=$((pct * bar_width / 100))
    local empty=$((bar_width - filled))

    printf "\r${DIM}${W1}[${RST}"
    printf "${G4}%s${RST}" "$(printf '█%.0s' $(seq 1 $filled 2>/dev/null) 2>/dev/null || true)"
    printf "${DIM}${G1}%s${RST}" "$(printf '░%.0s' $(seq 1 $empty 2>/dev/null) 2>/dev/null || true)"
    printf "${DIM}${W1}]${RST} ${A3}%3d%%${RST} " "$pct"

    # show streaming encrypted data
    printf "${DIM}${G2}"
    rand_hex 40
    printf "${RST}"

    sleep 0.04
  done
  printf "\r${DIM}${W1}[${RST}${G4}$(printf '█%.0s' $(seq 1 30))${DIM}${W1}]${RST} ${BOLD}${G4}100%%  COMPLETE${RST}%40s\n\n" ""
}

# ── Effect: Log stream ─────────────────────────────────────────────
effect_logstream() {
  local count=$((15 + RANDOM % 30))
  local levels=("INFO" "DEBUG" "WARN" "ERROR" "TRACE" "FATAL")
  local level_colors=("$G3" "$CYAN" "$A3" "$RED" "$DIM$W1" "$BOLD$RED")
  local components=("kernel" "netfilter" "scheduler" "mm" "crypto" "audit" "selinux"
    "iptables" "systemd" "dbus" "udev" "NetworkManager" "sshd" "nginx" "docker")

  printf "${BOLD}${W2}──── SYSTEM LOG FEED ────${RST}\n"

  for ((i=0; i<count; i++)); do
    local li=$((RANDOM % ${#levels[@]}))
    local ci=$((RANDOM % ${#components[@]}))
    local lev="${levels[$li]}"
    local lc="${level_colors[$li]}"
    local comp="${components[$ci]}"
    local ts=$(date -d "+$((RANDOM%3600)) seconds" "+%Y-%m-%dT%H:%M:%S.%N" 2>/dev/null | head -c 26 || date "+%H:%M:%S")
    local pid=$((RANDOM%32000+100))

    printf "${DIM}${W1}%s${RST} ${lc}%-5s${RST} ${TEAL}[%s:%-5d]${RST} " "$ts" "$lev" "$comp" "$pid"

    # generate a plausible log message
    local msgs=(
      "connection from $(rand_ip):$(rand_port) established"
      "cipher negotiation complete: $(rand_word)"
      "allocated $(( RANDOM%4096 )) pages in zone NORMAL"
      "packet dropped: src=$(rand_ip) dst=$(rand_ip) proto=TCP"
      "authentication failure for user 'root' from $(rand_ip)"
      "new session $(rand_hex 8) created for PID $pid"
      "$(rand_word) subsystem initialized ($(rand_hex 4))"
      "rule added: -A FORWARD -i veth$(rand_hex 4) -j ACCEPT"
      "entropy pool: $(( RANDOM%4096 )) bits available"
      "watchdog: BUG: soft lockup - CPU#$((RANDOM%16)) stuck for $((RANDOM%30))s"
      "$(rand_word): checksum mismatch 0x$(rand_hex 8) != 0x$(rand_hex 8)"
      "mount: overlay on /var/lib/$(rand_word) type overlay (rw,relatime)"
    )
    local mi=$((RANDOM % ${#msgs[@]}))
    printf "${W1}%s${RST}\n" "${msgs[$mi]}"

    # occasional stack trace on errors
    if [[ "$lev" == "ERROR" ]] && ((RANDOM % 3 == 0)); then
      printf "  ${DIM}${RED}↳ at 0x%08x in %s+0x%x${RST}\n" "$((RANDOM*RANDOM))" "$(rand_word)" "$((RANDOM%4096))"
      printf "  ${DIM}${RED}↳ at 0x%08x in %s+0x%x${RST}\n" "$((RANDOM*RANDOM))" "$(rand_word)" "$((RANDOM%4096))"
    fi

    sleep 0.03
  done
  echo
}

# ── Effect: SSH brute force visualization ──────────────────────────
effect_bruteforce() {
  local attempts=$((10 + RANDOM % 20))
  local target_ip=$(rand_ip)
  local usernames=("root" "admin" "user" "deploy" "ubuntu" "ec2-user" "git" "jenkins"
    "postgres" "mysql" "redis" "www-data" "nobody" "operator" "backup")

  printf "\n${BOLD}${RED}▓▓▓ CREDENTIAL ATTACK ▓▓▓${RST}\n"
  printf "${W1}Target: ${CYAN}%s:22${RST} ── Protocol: SSHv2\n\n" "$target_ip"

  for ((i=0; i<attempts; i++)); do
    local user="${usernames[$((RANDOM % ${#usernames[@]}))]}"
    local pass=$(rand_hex $((6 + RANDOM % 10)))

    if ((i == attempts - 1)); then
      # last attempt "succeeds"
      printf "${G4}[✓]${RST} ${W2}%s${RST}${DIM}@%s${RST} → ${DIM}pass:${A2}%s${RST}  " "$user" "$target_ip" "$pass"
      printf "${BOLD}${BG_GREEN}${W2} ACCESS GRANTED ${RST}\n"
    else
      printf "${RED}[✗]${RST} ${W2}%s${RST}${DIM}@%s${RST} → ${DIM}pass:${W1}%s${RST}  " "$user" "$target_ip" "$pass"
      printf "${DIM}${RED}DENIED${RST}\n"
    fi
    sleep 0.06
  done
  printf "\n${BOLD}${G4}Session established ── TTY allocated ── Shell: /bin/bash${RST}\n\n"
}

# ── Effect: Data exfiltration progress ─────────────────────────────
effect_exfil() {
  local files=("/etc/shadow" "/etc/passwd" "/root/.ssh/id_rsa" "/var/lib/mysql/data.myd"
    "/opt/secrets/vault.db" "/srv/classified/project_x.tar.gz" "/home/admin/.bash_history"
    "/var/log/auth.log" "/etc/kubernetes/admin.conf" "/root/.gnupg/secring.gpg")

  printf "\n${BOLD}${A3}◆ DATA EXFILTRATION IN PROGRESS${RST}\n"
  printf "${DIM}${W1}C2 Server: ${CYAN}$(rand_ip):$(rand_port)${RST} ── ${DIM}Protocol: DNS-over-HTTPS${RST}\n\n"

  for f in "${files[@]}"; do
    local size=$((RANDOM % 50000 + 100))
    printf "${TEAL}↑${RST} ${W2}%-45s${RST} " "$f"

    # animated progress
    for ((p=0; p<=100; p+=5)); do
      local bar_w=20
      local filled=$((p * bar_w / 100))
      printf "\r${TEAL}↑${RST} ${W2}%-45s${RST} ${DIM}[${G3}" "$f"
      for ((b=0; b<filled; b++)); do printf "▓"; done
      for ((b=filled; b<bar_w; b++)); do printf "${DIM}${G1}░"; done
      printf "${DIM}${RST}] ${A2}%3d%%${RST} ${DIM}${W1}%5dKB${RST}" "$p" "$((size * p / 100))"
      sleep 0.01
    done
    printf " ${G4}✓${RST}\n"
  done
  printf "\n${BOLD}${G4}Exfiltration complete ── %d files ── Tunnel closed${RST}\n\n" "${#files[@]}"
}

# ── Effect: Kernel module loading ──────────────────────────────────
effect_kernel() {
  local mods=("stealth_rootkit" "net_intercept" "fs_hide" "proc_cloak" "syscall_hook"
    "keylogger_drv" "packet_forge" "mem_inject" "ptrace_bypass" "cred_escalate")

  printf "\n${BOLD}${PURPLE}>>> KERNEL SPACE OPERATIONS <<<${RST}\n\n"

  for mod in "${mods[@]}"; do
    printf "${A2}[insmod]${RST} Loading ${CYAN}%s.ko${RST}..." "$mod"
    sleep 0.1
    local addr=$((RANDOM * RANDOM))
    printf " ${G3}OK${RST} ${DIM}[base: 0x%08x size: %d]${RST}\n" "$addr" "$((RANDOM%100000+1000))"

    if ((RANDOM % 3 == 0)); then
      printf "  ${DIM}${PURPLE}├── hooked: sys_$(rand_word) → 0x%08x${RST}\n" "$((RANDOM*RANDOM))"
      printf "  ${DIM}${PURPLE}└── hooked: sys_$(rand_word) → 0x%08x${RST}\n" "$((RANDOM*RANDOM))"
    fi
  done
  printf "\n${BOLD}${PURPLE}All modules loaded ── Ring 0 access confirmed${RST}\n\n"
}

# ── Effect: Binary/assembly dump ───────────────────────────────────
effect_disasm() {
  local lines=$((10 + RANDOM % 20))
  local base=$((RANDOM * RANDOM))
  local regs=("rax" "rbx" "rcx" "rdx" "rsi" "rdi" "r8" "r9" "r10" "r11" "r12" "rsp" "rbp" "rip")
  local ops=("mov" "lea" "push" "pop" "call" "jmp" "jne" "je"  "xor" "add" "sub" "cmp" "test"
    "shl" "shr" "and" "or"  "ret" "nop" "int" "syscall" "endbr64")

  printf "\n${BOLD}${BLUE}──── DISASSEMBLY @ 0x%016x ────${RST}\n\n" "$base"

  for ((i=0; i<lines; i++)); do
    local addr=$((base + i * (RANDOM%4+1) ))
    local op="${ops[$((RANDOM % ${#ops[@]}))]}"
    local r1="${regs[$((RANDOM % ${#regs[@]}))]}"
    local r2="${regs[$((RANDOM % ${#regs[@]}))]}"

    printf "${DIM}${A2}0x%016x${RST}  " "$addr"

    # raw bytes
    local nbytes=$((RANDOM%5+1))
    for ((b=0; b<nbytes; b++)); do
      printf "${DIM}${W1}%02x ${RST}" "$((RANDOM%256))"
    done
    # pad
    for ((b=nbytes; b<6; b++)); do
      printf "   "
    done

    # instruction
    case $((RANDOM % 5)) in
      0) printf "${CYAN}%-8s${RST} ${G3}%s${RST}, ${G3}%s${RST}" "$op" "$r1" "$r2" ;;
      1) printf "${CYAN}%-8s${RST} ${G3}%s${RST}, ${A3}0x%x${RST}" "$op" "$r1" "$((RANDOM%4096))" ;;
      2) printf "${CYAN}%-8s${RST} ${G3}[%s+0x%x]${RST}, ${G3}%s${RST}" "$op" "$r1" "$((RANDOM%256))" "$r2" ;;
      3) printf "${CYAN}%-8s${RST} ${A3}0x%016x${RST}" "$op" "$((RANDOM*RANDOM*RANDOM))" ;;
      4) printf "${CYAN}%-8s${RST}" "$op" ;;
    esac

    # occasional comment
    if ((RANDOM % 4 == 0)); then
      printf "  ${DIM}${W1}; $(rand_word)${RST}"
    fi
    printf "\n"
    sleep 0.03
  done
  echo
}

# ── Effect: Blockchain/hash mining ─────────────────────────────────
effect_hashcrack() {
  local attempts=$((20 + RANDOM % 30))
  local target_hash=$(rand_hash | head -c 64)

  printf "\n${BOLD}${A3}⛏  HASH COLLISION SEARCH${RST}\n"
  printf "${DIM}${W1}Target: ${RED}%s${RST}\n" "$target_hash"
  printf "${DIM}${W1}Algorithm: SHA-256 ── Threads: %d ── GPU: CUDA${RST}\n\n" "$((RANDOM%8+4))"

  for ((i=0; i<attempts; i++)); do
    local h=$(rand_hash | head -c 64)
    local rate=$((RANDOM%9000+1000))

    if ((i == attempts - 1)); then
      # match found
      printf "${BOLD}${G4}[MATCH]${RST} ${G2}%s${RST}" "$target_hash"
      printf "  ${BOLD}${BG_GREEN}${W2} COLLISION FOUND ${RST}\n"
    else
      # show partial match highlighting
      local match_len=$((RANDOM % 6))
      printf "${RED}[miss]${RST}  ${DIM}${W1}%s${RST}" "$h"
      printf "  ${DIM}${A2}%d MH/s${RST}\n" "$rate"
    fi
    sleep 0.02
  done
  printf "\n${BOLD}${G4}Key recovered in %d.%d seconds${RST}\n\n" "$((RANDOM%300))" "$((RANDOM%99))"
}

# ── Effect: Firewall rules / iptables ──────────────────────────────
effect_firewall() {
  local rules=$((8 + RANDOM % 12))
  local chains=("INPUT" "OUTPUT" "FORWARD" "PREROUTING" "POSTROUTING" "DOCKER" "CNI-FORWARD")
  local actions=("ACCEPT" "DROP" "REJECT" "LOG" "MASQUERADE" "DNAT" "SNAT" "REDIRECT")
  local action_colors=("$G4" "$RED" "$RED" "$A3" "$CYAN" "$BLUE" "$BLUE" "$PURPLE")
  local protos=("tcp" "udp" "icmp" "all" "gre" "esp")

  printf "\n${BOLD}${DRED}┌──── FIREWALL RULE INJECTION ────┐${RST}\n\n"

  for ((i=0; i<rules; i++)); do
    local ci=$((RANDOM % ${#chains[@]}))
    local ai=$((RANDOM % ${#actions[@]}))
    local pi=$((RANDOM % ${#protos[@]}))

    printf "${A2}iptables${RST} -A ${CYAN}%s${RST} -p ${W2}%s${RST}" "${chains[$ci]}" "${protos[$pi]}"

    if ((RANDOM % 2 == 0)); then
      printf " -s ${G3}%s${RST}" "$(rand_ip)/$(( (RANDOM%4+1) * 8 ))"
    fi
    if ((RANDOM % 2 == 0)); then
      printf " -d ${G3}%s${RST}" "$(rand_ip)"
    fi
    if ((RANDOM % 2 == 0)); then
      printf " --dport ${A3}%d${RST}" "$(rand_port)"
    fi

    printf " -j ${action_colors[$ai]}%s${RST}\n" "${actions[$ai]}"
    sleep 0.05
  done
  printf "\n${BOLD}${G4}%d rules injected ── Chain policy updated${RST}\n\n" "$rules"
}

# ── Effect: Glitch text burst ──────────────────────────────────────
effect_glitch() {
  local msg="SYSTEM COMPROMISED"
  local iterations=$((30 + RANDOM % 40))
  local glitch_chars="!@#$%^&*()[]{}<>|/\\~\`+=_-?;:,.░▒▓█▀▄▌▐─│┌┐└┘├┤┬┴┼"

  for ((i=0; i<iterations; i++)); do
    # random position on screen
    local row=$((RANDOM % ROWS + 1))
    local col=$((RANDOM % (COLS - ${#msg}) + 1))

    printf "\033[%d;%dH" "$row" "$col"
    rcolor

    if ((RANDOM % 3 == 0)); then
      # show the actual message
      printf "${BOLD}%s${RST}" "$msg"
    else
      # glitched version
      for ((c=0; c<${#msg}; c++)); do
        if ((RANDOM % 3 == 0)); then
          printf "%s" "${glitch_chars:$((RANDOM % ${#glitch_chars})):1}"
        else
          printf "%s" "${msg:$c:1}"
        fi
      done
      printf "${RST}"
    fi
    sleep 0.02
  done
}

# ── Effect: Database dump ──────────────────────────────────────────
effect_dbdump() {
  local tables=("users" "credentials" "sessions" "api_keys" "transactions"
    "ssh_keys" "certificates" "audit_log")
  local table="${tables[$((RANDOM % ${#tables[@]}))]}"
  local rows=$((5 + RANDOM % 10))

  printf "\n${BOLD}${BLUE}mysql> ${W2}SELECT * FROM ${CYAN}%s${W2} LIMIT %d;${RST}\n" "$table" "$rows"
  sleep 0.2

  printf "${DIM}${W1}+------+------------------+----------------------------------+--------+${RST}\n"
  printf "${DIM}${W1}| ${BOLD}${W2}id${RST}${DIM}${W1}   | ${BOLD}${W2}username${RST}${DIM}${W1}         | ${BOLD}${W2}password_hash${RST}${DIM}${W1}                     | ${BOLD}${W2}role${RST}${DIM}${W1}   |${RST}\n"
  printf "${DIM}${W1}+------+------------------+----------------------------------+--------+${RST}\n"

  local names=("jsmith" "admin" "root" "svc_account" "deployer" "k8s_admin"
    "ci_pipeline" "backup_usr" "monitoring" "security_audit")
  local roles=("admin" "user" "root" "service" "deploy" "operator")

  for ((i=0; i<rows; i++)); do
    local name="${names[$((RANDOM % ${#names[@]}))]}"
    local role="${roles[$((RANDOM % ${#roles[@]}))]}"
    local hash=$(rand_hex 32)
    printf "${DIM}${W1}|${RST} ${A2}%-4d${RST} ${DIM}${W1}|${RST} ${G3}%-16s${RST} ${DIM}${W1}|${RST} ${RED}%-32s${RST} ${DIM}${W1}|${RST} ${CYAN}%-6s${RST} ${DIM}${W1}|${RST}\n" \
      "$((i+1))" "$name" "$hash" "$role"
    sleep 0.05
  done

  printf "${DIM}${W1}+------+------------------+----------------------------------+--------+${RST}\n"
  printf "${DIM}${W1}%d rows in set (0.%02d sec)${RST}\n\n" "$rows" "$((RANDOM%99))"
}

# ── Effect: ASCII art logo flash ───────────────────────────────────
effect_logo() {
  local logos=(
"${G4}
    ██╗  ██╗ █████╗  ██████╗██╗  ██╗██╗████████╗
    ██║  ██║██╔══██╗██╔════╝██║ ██╔╝██║╚══██╔══╝
    ███████║███████║██║     █████╔╝ ██║   ██║
    ██╔══██║██╔══██║██║     ██╔═██╗ ██║   ██║
    ██║  ██║██║  ██║╚██████╗██║  ██╗██║   ██║
    ╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝╚═╝   ╚═╝${RST}"

"${RED}
     ▄▄▄       ██▓     ▓█████  ██▀███  ▄▄▄█████▓
    ▒████▄    ▓██▒     ▓█   ▀ ▓██ ▒ ██▒▓  ██▒ ▓▒
    ▒██  ▀█▄  ▒██░     ▒███   ▓██ ░▄█ ▒▒ ▓██░ ▒░
    ░██▄▄▄▄██ ▒██░     ▒▓█  ▄ ▒██▀▀█▄  ░ ▓██▓ ░
     ▓█   ▓██▒░██████▒ ░▒████▒░██▓ ▒██▒  ▒██▒ ░
     ▒▒   ▓▒█░░ ▒░▓  ░ ░░ ▒░ ░░ ▒▓ ░▒▓░  ▒ ░░${RST}"

"${CYAN}
     ╔═╗╦ ╦╔═╗╔╦╗╔═╗╔╦╗  ╔╗ ╦═╗╔═╗╔═╗╔═╗╦ ╦
     ╚═╗╚╦╝╚═╗ ║ ║╣ ║║║  ╠╩╗╠╦╝║╣ ╠═╣║  ╠═╣
     ╚═╝ ╩ ╚═╝ ╩ ╚═╝╩ ╩  ╚═╝╩╚═╚═╝╩ ╩╚═╝╩ ╩${RST}"
  )

  local li=$((RANDOM % ${#logos[@]}))
  printf "%b\n\n" "${logos[$li]}"
  sleep 0.8
}

# ── Effect: Progress spinner with fake task ────────────────────────
effect_spinner() {
  local tasks=("Bypassing firewall..."
    "Injecting shellcode..."
    "Establishing reverse shell..."
    "Escalating privileges..."
    "Dumping credentials..."
    "Pivoting to internal network..."
    "Exfiltrating database..."
    "Deploying persistence mechanism..."
    "Covering tracks..."
    "Clearing audit logs...")
  local spinchars='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
  local task="${tasks[$((RANDOM % ${#tasks[@]}))]}"
  local dur=$((20 + RANDOM % 40))

  for ((i=0; i<dur; i++)); do
    local si=$((i % ${#spinchars}))
    printf "\r${G4}%s${RST} ${W2}%s${RST} ${DIM}[${A2}%d%%${DIM}]${RST}" \
      "${spinchars:$si:1}" "$task" "$((i * 100 / dur))"
    sleep 0.06
  done
  printf "\r${G4}✓${RST} ${W2}%s${RST} ${BOLD}${G4}DONE${RST}%20s\n" "$task" ""
}

# ── Effect: Network packet capture ─────────────────────────────────
effect_pcap() {
  local count=$((10 + RANDOM % 15))
  local protos=("TCP" "UDP" "ICMP" "DNS" "TLS" "HTTP" "ARP" "DHCP" "QUIC" "gRPC")
  local flags=("SYN" "SYN-ACK" "ACK" "FIN" "RST" "PSH-ACK" "URG" "FIN-ACK")

  printf "\n${BOLD}${TEAL}tcpdump -i eth0 -nn -vvv${RST}\n"
  printf "${DIM}${W1}listening on eth0, link-type EN10MB, snapshot length 65535 bytes${RST}\n\n"

  for ((i=0; i<count; i++)); do
    local ts=$(date "+%H:%M:%S.%N" 2>/dev/null | head -c 15 || date "+%H:%M:%S")
    local proto="${protos[$((RANDOM % ${#protos[@]}))]}"
    local flag="${flags[$((RANDOM % ${#flags[@]}))]}"
    local src_ip=$(rand_ip)
    local dst_ip=$(rand_ip)
    local src_port=$(rand_port)
    local dst_port=$(rand_port)
    local len=$((RANDOM%1500+40))

    printf "${DIM}${W1}%s${RST} " "$ts"
    printf "${CYAN}%-5s${RST} " "$proto"
    printf "${G3}%s${RST}.${A2}%s${RST} > " "$src_ip" "$src_port"
    printf "${G3}%s${RST}.${A2}%s${RST}: " "$dst_ip" "$dst_port"
    printf "${A3}[%s]${RST} " "$flag"
    printf "${DIM}${W1}len=%d win=%d${RST}\n" "$len" "$((RANDOM%65535))"

    # sometimes show payload snippet
    if ((RANDOM % 4 == 0)); then
      printf "  ${DIM}${G1}0x0000: "
      for ((b=0; b<16; b++)); do printf "%02x " "$((RANDOM%256))"; done
      printf "${RST}\n"
    fi
    sleep 0.04
  done
  printf "\n${DIM}${W1}%d packets captured ── %d bytes${RST}\n\n" "$count" "$((count * (RANDOM%1000+200)))"
}

# ═══════════════════════════════════════════════════════════════════
# ── Main loop ──────────────────────────────────────────────────────
# ═══════════════════════════════════════════════════════════════════

clear

# all available effects
EFFECTS=(
  effect_logo
  effect_matrix_rain
  effect_hexdump
  effect_netscan
  effect_compile
  effect_crypto
  effect_logstream
  effect_bruteforce
  effect_exfil
  effect_kernel
  effect_disasm
  effect_hashcrack
  effect_firewall
  effect_glitch
  effect_dbdump
  effect_spinner
  effect_pcap
)

# show logo first
effect_logo

# cycle effects forever
while true; do
  # Update terminal size in case of resize
  COLS=$(tput cols 2>/dev/null || echo 80)
  ROWS=$(tput lines 2>/dev/null || echo 24)

  # pick a random effect (skip logo, it's index 0)
  idx=$(( (RANDOM % (${#EFFECTS[@]} - 1)) + 1 ))
  effect="${EFFECTS[$idx]}"

  # occasionally throw in a spinner between effects
  if ((RANDOM % 3 == 0)); then
    effect_spinner
  fi

  # run the effect
  $effect

  # brief pause between effects
  sleep 0.2

  # randomly throw in a mini-glitch between effects
  if ((RANDOM % 5 == 0)); then
    effect_glitch
    sleep 0.3
  fi
done
