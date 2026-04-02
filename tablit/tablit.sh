#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════════════╗
# ║  TABLIT — Cinematic Data Dashboard Terminal Set Piece               ║
# ║  Data tables, gauges, sparklines, bar charts, terminal graphics     ║
# ║  For film/TV set dressing. Runs until killed (Ctrl+C).              ║
# ╚══════════════════════════════════════════════════════════════════════╝

set -euo pipefail
trap 'tput cnorm; tput sgr0; clear; exit 0' INT TERM

tput civis
stty -echo 2>/dev/null || true

COLS=$(tput cols)
ROWS=$(tput lines)

# ── Colors ──────────────────────────────────────────────────────────
RST="\033[0m"; BOLD="\033[1m"; DIM="\033[2m"; BLINK="\033[5m"
G1="\033[38;5;22m"; G2="\033[38;5;34m"; G3="\033[38;5;40m"; G4="\033[38;5;46m"; G5="\033[38;5;82m"
A1="\033[38;5;136m"; A2="\033[38;5;178m"; A3="\033[38;5;220m"; A4="\033[38;5;214m"
W1="\033[38;5;250m"; W2="\033[38;5;255m"; W3="\033[37m"
CYAN="\033[38;5;51m"; BLUE="\033[38;5;33m"; DBLUE="\033[38;5;27m"
RED="\033[38;5;196m"; DRED="\033[38;5;124m"; MAGENTA="\033[38;5;201m"
PURPLE="\033[38;5;93m"; TEAL="\033[38;5;37m"; PINK="\033[38;5;213m"
ORANGE="\033[38;5;208m"; LIME="\033[38;5;118m"
BG_DBLUE="\033[48;5;17m"; BG_DGREEN="\033[48;5;22m"; BG_DRED="\033[48;5;52m"
BG_DGRAY="\033[48;5;236m"; BG_MGRAY="\033[48;5;238m"
GREENS=("$G1" "$G2" "$G3" "$G4" "$G5")
AMBERS=("$A1" "$A2" "$A3" "$A4")
ACCENTS=("$CYAN" "$BLUE" "$RED" "$MAGENTA" "$PURPLE" "$TEAL" "$PINK" "$ORANGE" "$LIME")
ALL_COLORS=("${GREENS[@]}" "${AMBERS[@]}" "$W1" "$W2" "${ACCENTS[@]}")
rcolor() { printf "${ALL_COLORS[$((RANDOM % ${#ALL_COLORS[@]}))]}"; }

# ── Helpers ─────────────────────────────────────────────────────────
rand_hex()  { head -c "$1" /dev/urandom 2>/dev/null | xxd -p 2>/dev/null | head -c "$1"; }
rand_ip()   { echo "$((RANDOM%256)).$((RANDOM%256)).$((RANDOM%256)).$((RANDOM%256))"; }
rand_mac()  { printf "%02x:%02x:%02x:%02x:%02x:%02x" $((RANDOM%256)) $((RANDOM%256)) $((RANDOM%256)) $((RANDOM%256)) $((RANDOM%256)) $((RANDOM%256)); }
rand_pct()  { echo "$((RANDOM % 100))"; }

hline() {
  local w=${1:-$COLS} ch=${2:-─} clr=${3:-$DIM$W1}
  printf "${clr}"
  for ((i=0; i<w; i++)); do printf "%s" "$ch"; done
  printf "${RST}\n"
}

box_top()    { local w=${1:-60}; printf "${DIM}${CYAN}╔"; for ((i=0;i<w-2;i++)); do printf "═"; done; printf "╗${RST}\n"; }
box_mid()    { local w=${1:-60}; printf "${DIM}${CYAN}╠"; for ((i=0;i<w-2;i++)); do printf "═"; done; printf "╣${RST}\n"; }
box_bottom() { local w=${1:-60}; printf "${DIM}${CYAN}╚"; for ((i=0;i<w-2;i++)); do printf "═"; done; printf "╝${RST}\n"; }
box_line()   {
  local w=${1:-60} txt=${2:-""} clr=${3:-$W2}
  local pad=$((w - 4 - ${#txt}))
  ((pad < 0)) && pad=0
  printf "${DIM}${CYAN}║${RST} ${clr}%s${RST}%*s ${DIM}${CYAN}║${RST}\n" "$txt" "$pad" ""
}

# Sparkline from array of values 0-8
sparkline() {
  local bars=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")
  local clr=${1:-$G4}; shift
  printf "${clr}"
  for v in "$@"; do
    ((v < 0)) && v=0; ((v > 7)) && v=7
    printf "%s" "${bars[$v]}"
  done
  printf "${RST}"
}

# Horizontal bar gauge
gauge() {
  local pct=$1 w=${2:-20} clr=${3:-$G4} bg=${4:-$DIM$G1} label=${5:-""}
  local filled=$((pct * w / 100))
  local empty=$((w - filled))
  printf "${clr}"
  for ((i=0;i<filled;i++)); do printf "█"; done
  printf "${bg}"
  for ((i=0;i<empty;i++)); do printf "░"; done
  printf "${RST}"
  [[ -n "$label" ]] && printf " ${DIM}${W1}%s${RST}" "$label"
}

# ── EFFECT: System Resource Dashboard ──────────────────────────────
effect_dashboard() {
  local bw=62
  box_top $bw
  box_line $bw "SYSTEM RESOURCE MONITOR — $(date '+%Y-%m-%d %H:%M:%S')" "${BOLD}${A3}"
  box_mid $bw

  local cpus=("CORE-0" "CORE-1" "CORE-2" "CORE-3" "CORE-4" "CORE-5" "CORE-6" "CORE-7")
  for c in "${cpus[@]}"; do
    local pct=$((RANDOM % 100))
    local clr="$G4"
    ((pct > 70)) && clr="$A3"
    ((pct > 90)) && clr="$RED"
    printf "${DIM}${CYAN}║${RST} ${W1}%-8s${RST} " "$c"
    gauge $pct 30 "$clr" "${DIM}${G1}" "${pct}%"
    local pad=$((bw - 50))
    printf "%*s${DIM}${CYAN}║${RST}\n" "$pad" ""
    sleep 0.03
  done

  box_mid $bw
  box_line $bw "MEMORY" "${BOLD}${TEAL}"
  local mem_pct=$((RANDOM % 100))
  printf "${DIM}${CYAN}║${RST}  ${W1}RAM  ${RST} "
  gauge $mem_pct 36 "$CYAN" "${DIM}${DBLUE}" "${mem_pct}% of 128GB"
  printf "  ${DIM}${CYAN}║${RST}\n"
  local swap=$((RANDOM % 40))
  printf "${DIM}${CYAN}║${RST}  ${W1}SWAP ${RST} "
  gauge $swap 36 "$PURPLE" "${DIM}${G1}" "${swap}% of 32GB"
  printf "  ${DIM}${CYAN}║${RST}\n"

  box_mid $bw
  box_line $bw "NETWORK I/O (60s)" "${BOLD}${G4}"
  local spark_rx=() spark_tx=()
  for ((i=0;i<40;i++)); do spark_rx+=($((RANDOM%8))); spark_tx+=($((RANDOM%8))); done
  printf "${DIM}${CYAN}║${RST} ${W1}RX:${RST} "
  sparkline "$G4" "${spark_rx[@]}"
  printf " ${DIM}${W1}%d Mbps${RST}   ${DIM}${CYAN}║${RST}\n" "$((RANDOM%10000))"
  printf "${DIM}${CYAN}║${RST} ${W1}TX:${RST} "
  sparkline "$CYAN" "${spark_tx[@]}"
  printf " ${DIM}${W1}%d Mbps${RST}   ${DIM}${CYAN}║${RST}\n" "$((RANDOM%10000))"

  box_mid $bw
  box_line $bw "DISK ARRAYS" "${BOLD}${A2}"
  local disks=("/dev/sda" "/dev/sdb" "/dev/nvme0" "/dev/nvme1" "/dev/md0" "/dev/md1")
  for d in "${disks[@]}"; do
    local dp=$((RANDOM%100))
    local dc="$G3"; ((dp>60)) && dc="$A3"; ((dp>85)) && dc="$RED"
    printf "${DIM}${CYAN}║${RST}  ${W1}%-11s${RST} " "$d"
    gauge $dp 24 "$dc" "${DIM}${G1}" "${dp}%  $((RANDOM%2000+100))GB"
    printf " ${DIM}${CYAN}║${RST}\n"
    sleep 0.02
  done
  box_bottom $bw
  echo
}

# ── EFFECT: Process Table ──────────────────────────────────────────
effect_proctable() {
  local rows=$((8 + RANDOM % 12))
  printf "\n${BOLD}${A3}┌─── PROCESS TABLE ── $(date '+%H:%M:%S') ───────────────────────────────────────────────┐${RST}\n"
  printf "${BOLD}${W2}│ %-6s %-5s %-12s %-4s %-6s %-8s %-6s %-28s │${RST}\n" \
    "PID" "USER" "NAME" "PRI" "CPU%" "MEM(MB)" "STATE" "CMDLINE"
  printf "${DIM}${W1}├────── ───── ──────────── ──── ────── ──────── ────── ────────────────────────────┤${RST}\n"

  local names=("sshd" "nginx" "postgres" "redis" "docker" "kubelet" "etcd" "vault"
    "consul" "prometheus" "grafana" "node_ex" "coredns" "envoy" "istio" "calico"
    "fluentd" "elastic" "kafka" "zookeeper")
  local users=("root" "www" "pgsql" "redis" "dock" "kube" "etcd" "vault" "node" "admin")
  local states=("R" "S" "D" "Z" "T" "I")
  local state_clr=("$G4" "$CYAN" "$A3" "$RED" "$PURPLE" "$DIM$W1")

  for ((i=0; i<rows; i++)); do
    local pid=$((RANDOM%32000+100))
    local ui=$((RANDOM % ${#users[@]}))
    local ni=$((RANDOM % ${#names[@]}))
    local si=$((RANDOM % ${#states[@]}))
    local cpu="$((RANDOM%100)).$((RANDOM%10))"
    local mem=$((RANDOM%16000))
    local pri=$((RANDOM%40-20))
    local cc="$G3"
    local cpuv=${cpu%%.*}
    ((cpuv > 50)) && cc="$A3"
    ((cpuv > 80)) && cc="$RED"
    printf "${DIM}${W1}│${RST} ${A2}%-6d${RST} ${TEAL}%-5s${RST} ${W2}%-12s${RST} ${DIM}${W1}%-4d${RST} ${cc}%-6s${RST} ${CYAN}%-8d${RST} ${state_clr[$si]}%-6s${RST} ${DIM}${G2}%-28s${RST} ${DIM}${W1}│${RST}\n" \
      "$pid" "${users[$ui]}" "${names[$ni]}" "$pri" "$cpu" "$mem" "${states[$si]}" "/usr/bin/${names[$ni]} --conf"
    sleep 0.04
  done
  printf "${BOLD}${A3}└── %d processes ── Load: %d.%02d %d.%02d %d.%02d ─────────────────────────────────┘${RST}\n\n" \
    "$rows" "$((RANDOM%20))" "$((RANDOM%99))" "$((RANDOM%15))" "$((RANDOM%99))" "$((RANDOM%10))" "$((RANDOM%99))"
}

# ── EFFECT: Network Connection Table ───────────────────────────────
effect_conntable() {
  local rows=$((10 + RANDOM % 15))
  printf "\n${BOLD}${TEAL}╔══ ACTIVE CONNECTIONS ══════════════════════════════════════════════════════════╗${RST}\n"
  printf "${BOLD}${W2}║ %-6s %-22s %-22s %-12s %-8s ║${RST}\n" \
    "PROTO" "LOCAL ADDRESS" "REMOTE ADDRESS" "STATE" "PID"
  printf "${DIM}${TEAL}╠══════ ══════════════════════ ══════════════════════ ════════════ ════════ ╣${RST}\n"

  local protos=("tcp" "tcp6" "udp" "tcp" "tcp")
  local states=("ESTABLISHED" "TIME_WAIT" "CLOSE_WAIT" "SYN_SENT" "LISTEN" "FIN_WAIT2" "LAST_ACK")
  local st_clr=("$G4" "$A2" "$A3" "$CYAN" "$BLUE" "$PURPLE" "$RED")

  for ((i=0;i<rows;i++)); do
    local pi=$((RANDOM % ${#protos[@]}))
    local si=$((RANDOM % ${#states[@]}))
    local lp=$((RANDOM%65535+1))
    local rp=$((RANDOM%65535+1))
    printf "${DIM}${TEAL}║${RST} ${W1}%-6s${RST} ${G3}%-22s${RST} ${ORANGE}%-22s${RST} ${st_clr[$si]}%-12s${RST} ${DIM}${A2}%-8d${RST}${DIM}${TEAL}║${RST}\n" \
      "${protos[$pi]}" "$(rand_ip):${lp}" "$(rand_ip):${rp}" "${states[$si]}" "$((RANDOM%30000+100))"
    sleep 0.03
  done
  printf "${BOLD}${TEAL}╚══ %d connections ══ %d ESTABLISHED ══ %d WAITING ════════════════════════════╝${RST}\n\n" \
    "$rows" "$((RANDOM%rows))" "$((RANDOM%rows))"
}

# ── EFFECT: Bar chart (vertical) ──────────────────────────────────
effect_barchart() {
  local labels=("US-E" "US-W" "EU-W" "EU-N" "APAC" "JP" "AU" "SA" "AF" "ME" "CA" "UK")
  local title_list=("REQUESTS/SEC BY REGION" "LATENCY(ms) BY DATACENTER" "THREAT LEVEL BY ZONE"
    "BANDWIDTH UTILIZATION" "ERROR RATE BY ENDPOINT")
  local title="${title_list[$((RANDOM % ${#title_list[@]}))]}"
  local n=${#labels[@]}
  local vals=()
  local max=0
  for ((i=0;i<n;i++)); do
    vals+=($((RANDOM%100+5)))
    ((vals[i]>max)) && max=${vals[i]}
  done

  local chart_h=12
  printf "\n${BOLD}${MAGENTA}  ┌── %s ──┐${RST}\n\n" "$title"

  local bar_colors=("$G4" "$CYAN" "$BLUE" "$A3" "$PURPLE" "$TEAL" "$ORANGE" "$PINK" "$LIME" "$RED" "$G3" "$A2")

  for ((row=chart_h; row>=1; row--)); do
    local threshold=$((row * max / chart_h))
    if ((row == chart_h)); then
      printf "  ${DIM}${W1}%4d │${RST}" "$max"
    elif ((row == chart_h/2)); then
      printf "  ${DIM}${W1}%4d │${RST}" "$((max/2))"
    elif ((row == 1)); then
      printf "  ${DIM}${W1}%4d │${RST}" "0"
    else
      printf "  ${DIM}${W1}     │${RST}"
    fi
    for ((i=0;i<n;i++)); do
      local scaled=$((vals[i] * chart_h / max))
      if ((scaled >= row)); then
        printf " ${bar_colors[$((i % ${#bar_colors[@]}))]}██${RST}"
      else
        printf "   "
      fi
    done
    printf "\n"
  done
  printf "  ${DIM}${W1}     └"
  for ((i=0;i<n;i++)); do printf "───"; done
  printf "${RST}\n"
  printf "  ${DIM}${W1}      "
  for ((i=0;i<n;i++)); do printf " ${W2}%-2s${RST}${DIM}${W1}" "${labels[$i]}"; done
  printf "${RST}\n\n"
  sleep 0.5
}

# ── EFFECT: Horizontal bar ranking ─────────────────────────────────
effect_hbar() {
  local items=("cryptominer.exe" "sshd_backdoor" "c2_beacon.dll" "keylog.so"
    "dns_exfil" "reverse_shell" "priv_esc.bin" "rootkit.ko" "worm_spread"
    "ransomware.elf" "apt_loader" "mimikatz.py")
  local title_list=("THREAT FREQUENCY ANALYSIS" "MALWARE DETECTION HISTOGRAM" "INTRUSION ATTEMPT DISTRIBUTION")
  local title="${title_list[$((RANDOM % ${#title_list[@]}))]}"
  local bar_colors=("$RED" "$ORANGE" "$A3" "$A2" "$G3" "$G4" "$CYAN" "$BLUE" "$PURPLE" "$MAGENTA" "$PINK" "$TEAL")
  local max_w=40

  printf "\n${BOLD}${RED}  ◆ %s${RST}\n\n" "$title"
  for ((i=0; i<${#items[@]}; i++)); do
    local val=$((RANDOM % 100 + 1))
    local bw=$((val * max_w / 100))
    printf "  ${W2}%-18s${RST} ${bar_colors[$((i % ${#bar_colors[@]}))]}%s${RST}" "${items[$i]}" ""
    for ((b=0;b<bw;b++)); do printf "${bar_colors[$((i % ${#bar_colors[@]}))]}▓${RST}"; done
    printf " ${DIM}${W1}%d${RST}\n" "$val"
    sleep 0.04
  done
  echo
}

# ── EFFECT: Geo-IP Table ──────────────────────────────────────────
effect_geoip() {
  local rows=$((8 + RANDOM % 10))
  local countries=("US" "CN" "RU" "DE" "JP" "KR" "BR" "IN" "GB" "FR" "AU" "CA" "IR" "UA" "IL" "NL")
  local cities=("New York" "Shanghai" "Moscow" "Berlin" "Tokyo" "Seoul" "Sao Paulo" "Mumbai"
    "London" "Paris" "Sydney" "Toronto" "Tehran" "Kyiv" "Tel Aviv" "Amsterdam")
  local isps=("CloudFlare" "AWS" "Azure" "GCP" "OVH" "Hetzner" "DigitalOcean" "Linode" "Vultr" "Akamai")
  local threats=("NONE" "LOW" "MEDIUM" "HIGH" "CRITICAL")
  local thr_clr=("$G4" "$G3" "$A3" "$ORANGE" "$RED")

  printf "\n${BOLD}${CYAN}┌─── GEO-IP INTELLIGENCE FEED ───────────────────────────────────────────┐${RST}\n"
  printf "${BOLD}${W2}│ %-16s %-4s %-12s %-14s %-10s %-10s │${RST}\n" \
    "IP ADDRESS" "CC" "CITY" "ISP" "THREAT" "LAST SEEN"
  printf "${DIM}${CYAN}├──────────────── ──── ──────────── ────────────── ────────── ────────── ┤${RST}\n"

  for ((i=0;i<rows;i++)); do
    local ci=$((RANDOM % ${#countries[@]}))
    local ti=$((RANDOM % ${#threats[@]}))
    local ii=$((RANDOM % ${#isps[@]}))
    printf "${DIM}${CYAN}│${RST} ${G3}%-16s${RST} ${A2}%-4s${RST} ${W1}%-12s${RST} ${TEAL}%-14s${RST} ${thr_clr[$ti]}%-10s${RST} ${DIM}${W1}%02d:%02d:%02d${RST}   ${DIM}${CYAN}│${RST}\n" \
      "$(rand_ip)" "${countries[$ci]}" "${cities[$ci]}" "${isps[$ii]}" "${threats[$ti]}" \
      "$((RANDOM%24))" "$((RANDOM%60))" "$((RANDOM%60))"
    sleep 0.05
  done
  printf "${BOLD}${CYAN}└─── %d records ── Updated: $(date '+%H:%M:%S') ─────────────────────────────────┘${RST}\n\n" "$rows"
}

# ── EFFECT: Donut/Ring gauge (ASCII art) ───────────────────────────
effect_gauges() {
  local labels=("CPU LOAD" "MEM USAGE" "NET I/O" "DISK I/O" "ENTROPY" "THREAT LV")
  local clrs=("$G4" "$CYAN" "$TEAL" "$A3" "$PURPLE" "$RED")

  printf "\n${BOLD}${W2}  ╔══ SYSTEM GAUGES ══════════════════════════════════════════╗${RST}\n"
  printf "  ${BOLD}${W2}║${RST}  "
  for ((g=0;g<${#labels[@]};g++)); do
    local pct=$((RANDOM%100))
    printf "${clrs[$g]}${BOLD}[${RST}"
    gauge $pct 8 "${clrs[$g]}" "${DIM}${G1}"
    printf "${clrs[$g]}${BOLD}]${RST} "
  done
  printf " ${BOLD}${W2}║${RST}\n"
  printf "  ${BOLD}${W2}║${RST}  "
  for ((g=0;g<${#labels[@]};g++)); do
    local pct=$((RANDOM%100))
    printf "${DIM}${W1}%-8s${RST}  " "${labels[$g]}"
  done
  printf " ${BOLD}${W2}║${RST}\n"
  printf "  ${BOLD}${W2}║${RST}  "
  for ((g=0;g<${#labels[@]};g++)); do
    local pct=$((RANDOM%100))
    local c="${clrs[$g]}"
    ((pct>80)) && c="$RED"
    printf "${c}${BOLD} %3d%%${RST}     " "$pct"
  done
  printf " ${BOLD}${W2}║${RST}\n"

  # sparkline row
  printf "  ${BOLD}${W2}║${RST}  "
  for ((g=0;g<${#labels[@]};g++)); do
    local sparks=()
    for ((s=0;s<8;s++)); do sparks+=($((RANDOM%8))); done
    sparkline "${clrs[$g]}" "${sparks[@]}"
    printf "  "
  done
  printf " ${BOLD}${W2}║${RST}\n"
  printf "  ${BOLD}${W2}╚════════════════════════════════════════════════════════════╝${RST}\n\n"
  sleep 0.3
}

# ── EFFECT: Crypto wallet table ────────────────────────────────────
effect_wallet() {
  local coins=("BTC" "ETH" "XMR" "SOL" "DOT" "AVAX" "MATIC" "LINK" "ADA" "ATOM")
  local rows=$((5 + RANDOM % 6))
  printf "\n${BOLD}${A3}╔══ INTERCEPTED WALLET TRANSACTIONS ═══════════════════════════════════╗${RST}\n"
  printf "${BOLD}${W2}║ %-6s %-42s %-10s %-6s ║${RST}\n" "COIN" "WALLET ADDRESS" "AMOUNT" "STATUS"
  printf "${DIM}${A3}╠══════ ══════════════════════════════════════ ══════════ ══════ ╣${RST}\n"

  for ((i=0;i<rows;i++)); do
    local ci=$((RANDOM % ${#coins[@]}))
    local amt="$((RANDOM%999)).$((RANDOM%9999))"
    local statuses=("TRACED" "PENDING" "MIXED" "FROZEN" "ACTIVE")
    local st_clr=("$G4" "$A3" "$PURPLE" "$RED" "$CYAN")
    local si=$((RANDOM%${#statuses[@]}))
    printf "${DIM}${A3}║${RST} ${ORANGE}%-6s${RST} ${DIM}${G2}0x$(rand_hex 40)${RST} ${W2}%-10s${RST} ${st_clr[$si]}%-6s${RST} ${DIM}${A3}║${RST}\n" \
      "${coins[$ci]}" "$amt" "${statuses[$si]}"
    sleep 0.05
  done
  printf "${BOLD}${A3}╚══ %d transactions ══ Total: %d.%04d BTC ═══════════════════════════╝${RST}\n\n" \
    "$rows" "$((RANDOM%100))" "$((RANDOM%9999))"
}

# ── EFFECT: Heatmap visualization ──────────────────────────────────
effect_heatmap() {
  local heat=("${DIM}${DBLUE}░" "${BLUE}░" "${TEAL}▒" "${G3}▒" "${G4}▓" "${A2}▓" "${A3}█" "${ORANGE}█" "${RED}█")
  local map_w=$((COLS > 70 ? 60 : COLS - 10))
  local map_h=$((8 + RANDOM % 6))
  local titles=("NETWORK TRAFFIC HEATMAP" "INTRUSION DETECTION GRID" "ANOMALY DENSITY MAP"
    "CLUSTER LOAD DISTRIBUTION" "GEOGRAPHIC THREAT MATRIX")
  local title="${titles[$((RANDOM % ${#titles[@]}))]}"

  printf "\n${BOLD}${MAGENTA}  ◆ %s${RST}\n" "$title"
  printf "  ${DIM}${W1}  "
  for ((c=0;c<map_w;c+=4)); do printf "%-4d" "$c"; done
  printf "${RST}\n"

  for ((r=0;r<map_h;r++)); do
    printf "  ${DIM}${W1}%2d${RST} " "$r"
    for ((c=0;c<map_w;c++)); do
      local intensity=$((RANDOM % ${#heat[@]}))
      # create hot spots
      if ((RANDOM % 20 == 0)); then intensity=8
      elif ((RANDOM % 10 == 0)); then intensity=7
      elif ((RANDOM % 6 == 0)); then intensity=$((5 + RANDOM%3))
      fi
      printf "${heat[$intensity]}${RST}"
    done
    printf "\n"
    sleep 0.03
  done
  printf "  ${DIM}${W1}Legend: "
  for ((h=0;h<${#heat[@]};h++)); do printf "${heat[$h]}${RST}"; done
  printf " (low → high)${RST}\n\n"
}

# ── EFFECT: SSL Certificate Table ─────────────────────────────────
effect_certtable() {
  local rows=$((6 + RANDOM % 8))
  local domains=("*.darknet.io" "c2.shadow.ru" "api.phantom.cc" "vault.zero-day.net"
    "exfil.covert.org" "proxy.onion.link" "relay.tor2web.ch" "drops.stealth.mx"
    "beacon.apt.group" "loader.malware.biz" "panel.botnet.top" "gate.ransom.cloud")
  local issuers=("Let's Encrypt" "DigiCert" "Comodo" "Self-Signed" "GeoTrust" "GlobalSign")
  local statuses=("VALID" "EXPIRED" "REVOKED" "PINNED" "MITM")
  local st_clr=("$G4" "$RED" "$DRED" "$CYAN" "$ORANGE")

  printf "\n${BOLD}${BLUE}┌─── SSL/TLS CERTIFICATE SCAN ────────────────────────────────────────────────┐${RST}\n"
  printf "${BOLD}${W2}│ %-22s %-14s %-10s %-8s %-18s │${RST}\n" \
    "DOMAIN" "ISSUER" "EXPIRES" "STATUS" "FINGERPRINT"
  printf "${DIM}${BLUE}├────────────────────── ────────────── ────────── ──────── ────────────────── ┤${RST}\n"

  for ((i=0;i<rows;i++)); do
    local di=$((RANDOM % ${#domains[@]}))
    local ii=$((RANDOM % ${#issuers[@]}))
    local si=$((RANDOM % ${#statuses[@]}))
    local exp="2026-$((RANDOM%12+1))-$((RANDOM%28+1))"
    printf "${DIM}${BLUE}│${RST} ${CYAN}%-22s${RST} ${W1}%-14s${RST} ${A2}%-10s${RST} ${st_clr[$si]}%-8s${RST} ${DIM}${G2}%-18s${RST} ${DIM}${BLUE}│${RST}\n" \
      "${domains[$di]}" "${issuers[$ii]}" "$exp" "${statuses[$si]}" "$(rand_hex 18)"
    sleep 0.04
  done
  printf "${BOLD}${BLUE}└─── %d certificates analyzed ─────────────────────────────────────────────────┘${RST}\n\n" "$rows"
}

# ── EFFECT: Live KPI Dashboard ─────────────────────────────────────
effect_kpi() {
  printf "\n"
  local bw=70
  printf "  ${BG_DGRAY}${BOLD}${W2}%*s${RST}\n" "$((bw))" ""
  printf "  ${BG_DGRAY}${BOLD}${W2}   ◆ OPERATIONS CENTER — LIVE METRICS%-*s${RST}\n" "$((bw-40))" ""
  printf "  ${BG_DGRAY}${BOLD}${W2}%*s${RST}\n" "$((bw))" ""

  # KPI cards row
  local kpis=("ACTIVE\nSESSIONS" "THREATS\nBLOCKED" "DATA\nPROCESSED" "UPTIME\nHOURS" "ALERTS\nPENDING" "NODES\nONLINE")
  local kpi_vals=("$((RANDOM%9999))" "$((RANDOM%500))" "$((RANDOM%999))TB" "$((RANDOM%8760))" "$((RANDOM%50))" "$((RANDOM%256))")
  local kpi_clrs=("$G4" "$RED" "$CYAN" "$A3" "$ORANGE" "$TEAL")

  printf "  "
  for ((k=0;k<${#kpi_vals[@]};k++)); do
    printf "${BG_MGRAY} ${kpi_clrs[$k]}${BOLD}%8s${RST}${BG_MGRAY} ${RST} " "${kpi_vals[$k]}"
  done
  printf "\n  "
  for ((k=0;k<${#kpi_vals[@]};k++)); do
    local label
    label=$(echo -e "${kpis[$k]}" | head -1)
    printf "${BG_MGRAY} ${DIM}${W1}%8s${RST}${BG_MGRAY} ${RST} " "$label"
  done
  printf "\n  "
  for ((k=0;k<${#kpi_vals[@]};k++)); do
    local label
    label=$(echo -e "${kpis[$k]}" | tail -1)
    printf "${BG_MGRAY} ${DIM}${W1}%8s${RST}${BG_MGRAY} ${RST} " "$label"
  done
  printf "\n\n"

  # sparkline trends
  printf "  ${W1}TREND:${RST} "
  for ((k=0;k<6;k++)); do
    local sp=()
    for ((s=0;s<8;s++)); do sp+=($((RANDOM%8))); done
    sparkline "${kpi_clrs[$k]}" "${sp[@]}"
    printf "  "
  done
  printf "\n\n"
  sleep 0.4
}

# ── EFFECT: Mini terminal graphics (waveform) ─────────────────────
effect_waveform() {
  local wave_chars=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█" "▇" "▆" "▅" "▄" "▃" "▂")
  local titles=("SIGNAL ANALYSIS — RF INTERCEPT" "AUDIO WAVEFORM — VOIP CAPTURE"
    "ELECTROMAGNETIC SPECTRUM SCAN" "CRYPTOGRAPHIC ENTROPY ANALYSIS")
  local title="${titles[$((RANDOM % ${#titles[@]}))]}"
  local wave_clrs=("$G4" "$CYAN" "$MAGENTA" "$A3")
  local channels=$((2 + RANDOM % 3))

  printf "\n${BOLD}${PURPLE}  ◆ %s${RST}\n\n" "$title"

  for ((ch=0;ch<channels;ch++)); do
    local wc="${wave_clrs[$((ch % ${#wave_clrs[@]}))]}"
    printf "  ${DIM}${W1}CH%d:${RST} ${wc}" "$ch"
    local phase=$((RANDOM%14))
    local w=$((COLS > 70 ? 60 : COLS - 15))
    for ((x=0;x<w;x++)); do
      local idx=$(( (x + phase) % ${#wave_chars[@]} ))
      # add noise
      if ((RANDOM % 8 == 0)); then
        idx=$((RANDOM % ${#wave_chars[@]}))
      fi
      printf "%s" "${wave_chars[$idx]}"
    done
    printf "${RST} ${DIM}${W1}%d.%02d MHz${RST}\n" "$((RANDOM%5000))" "$((RANDOM%99))"
    sleep 0.05
  done

  # frequency markers
  printf "  ${DIM}${W1}     "
  local w=$((COLS > 70 ? 60 : COLS - 15))
  for ((x=0;x<w;x+=10)); do printf "%-10s" "$((x*100))Hz"; done
  printf "${RST}\n\n"
  sleep 0.3
}

# ── EFFECT: Matrix-style data waterfall ────────────────────────────
effect_waterfall() {
  local duration=$((3 + RANDOM % 3))
  local end=$((SECONDS + duration))
  local cw=$((COLS > 80 ? 76 : COLS - 4))

  printf "\n${BOLD}${G4}┌── DATA STREAM ──"
  for ((i=0;i<cw-18;i++)); do printf "─"; done
  printf "┐${RST}\n"

  while ((SECONDS < end)); do
    printf "${DIM}${G1}│${RST} "
    for ((c=0; c<cw-4; c++)); do
      local r=$((RANDOM % 20))
      if ((r < 3)); then
        printf "${BOLD}${G4}%x${RST}" "$((RANDOM%16))"
      elif ((r < 7)); then
        printf "${G3}%x${RST}" "$((RANDOM%16))"
      elif ((r < 10)); then
        printf "${G2}%x${RST}" "$((RANDOM%16))"
      elif ((r < 13)); then
        printf "${A2}%x${RST}" "$((RANDOM%16))"
      elif ((r < 15)); then
        printf "${CYAN}%x${RST}" "$((RANDOM%16))"
      elif ((r < 17)); then
        printf "${DIM}${G1}%x${RST}" "$((RANDOM%16))"
      else
        printf "${DIM}${W1}.${RST}"
      fi
    done
    printf " ${DIM}${G1}│${RST}\n"
    sleep 0.02
  done

  printf "${BOLD}${G4}└──"
  for ((i=0;i<cw-6;i++)); do printf "─"; done
  printf "── END ┘${RST}\n\n"
}

# ── EFFECT: Threat intelligence feed ──────────────────────────────
effect_threat_feed() {
  local rows=$((6 + RANDOM % 8))
  local cves=("CVE-2026-0199" "CVE-2025-44228" "CVE-2026-1337" "CVE-2025-9876" "CVE-2026-3141"
    "CVE-2025-21345" "CVE-2026-5927" "CVE-2025-8080" "CVE-2026-0001" "CVE-2026-6666")
  local sevs=("CRITICAL" "HIGH" "MEDIUM" "LOW" "INFO")
  local sev_clr=("${BOLD}${RED}" "$ORANGE" "$A3" "$G3" "$CYAN")
  local attack=("RCE" "SQLi" "XSS" "CSRF" "SSRF" "LFI" "XXE" "Deserialization" "Buffer Overflow" "Priv Esc")

  printf "\n${BOLD}${RED}╔══ THREAT INTELLIGENCE FEED ════════════════════════════════════════════════╗${RST}\n"
  printf "${BOLD}${W2}║ %-16s %-10s %-18s %-8s  %-16s ║${RST}\n" \
    "CVE ID" "SEVERITY" "ATTACK VECTOR" "CVSS" "FIRST SEEN"
  printf "${DIM}${RED}╠════════════════ ══════════ ══════════════════ ════════  ════════════════ ╣${RST}\n"

  for ((i=0;i<rows;i++)); do
    local ci=$((RANDOM % ${#cves[@]}))
    local si=$((RANDOM % ${#sevs[@]}))
    local ai=$((RANDOM % ${#attack[@]}))
    local cvss="$((RANDOM%4+6)).$((RANDOM%10))"
    printf "${DIM}${RED}║${RST} ${W2}%-16s${RST} ${sev_clr[$si]}%-10s${RST} ${PURPLE}%-18s${RST} ${A3}%-8s${RST}  ${DIM}${W1}%04d-%02d-%02d${RST}      ${DIM}${RED}║${RST}\n" \
      "${cves[$ci]}" "${sevs[$si]}" "${attack[$ai]}" "$cvss" "$((RANDOM%2+2025))" "$((RANDOM%12+1))" "$((RANDOM%28+1))"
    sleep 0.06
  done
  printf "${BOLD}${RED}╚══ FEED UPDATED ══ %d indicators ══ Classification: TOP SECRET//SCI ════════╝${RST}\n\n" "$rows"
}

# ── EFFECT: ASCII world map ping ───────────────────────────────────
effect_worldmap() {
  printf "\n${BOLD}${TEAL}  ◆ GLOBAL NODE STATUS${RST}\n\n"
  # Simplified ASCII world map
  local map=(
    "                          . _..::__:  ,-\"-\"._        |   "
    "                  _.___ _ _\<_>\`!(._\`.'\`-.    /        \\ | "
    "                 .{     \" \" \`-==,',._\\{  \\  / {)        | "
    "                  \\_.:--.       \`._ )\`^-. '\"' /        \\| "
    "                 '\"'     \\         \"    _L       |\\     | "
    "                          |           ,'         | \\    | "
    "                          \`.         /googl      |  \\   | "
    "                           \\\\    .-. )            |   \\  | "
    "                            \\\\  (  \`(             |    \\ | "
    "                             .\\\\  \\  \`            |     \\| "
    "                             ) \\\\ _)    _,        |      |"
    "                            )  )\`|   ,'  \`       |      |"
  )
  for line in "${map[@]}"; do
    printf "  ${DIM}${G2}%s${RST}\n" "$line"
  done

  # Show active nodes
  printf "\n  ${BOLD}${W2}ACTIVE NODES:${RST}\n"
  local nodes=("NYC" "LON" "TYO" "SYD" "BER" "SGP" "SFO" "DUB" "SEA" "MUM")
  local statuses=("●" "●" "●" "◌" "●" "●" "●" "◌" "●" "●")
  printf "  "
  for ((n=0;n<${#nodes[@]};n++)); do
    local nc
    if [[ "${statuses[$n]}" == "●" ]]; then
      nc="$G4"
    else
      nc="$RED"
    fi
    printf "${nc}%s${RST} ${W1}%s${RST}  " "${statuses[$n]}" "${nodes[$n]}"
  done
  printf "\n"

  # latency sparklines
  printf "  ${DIM}${W1}LATENCY: ${RST}"
  local lat_spark=()
  for ((i=0;i<40;i++)); do lat_spark+=($((RANDOM%8))); done
  sparkline "$TEAL" "${lat_spark[@]}"
  printf " ${DIM}${W1}avg %dms${RST}\n\n" "$((RANDOM%200+5))"
  sleep 0.5
}

# ═══════════════════════════════════════════════════════════════════
# ── MAIN LOOP ─────────────────────────────────────────────────────
# ═══════════════════════════════════════════════════════════════════

clear

EFFECTS=(
  effect_dashboard
  effect_proctable
  effect_conntable
  effect_barchart
  effect_hbar
  effect_geoip
  effect_gauges
  effect_wallet
  effect_heatmap
  effect_certtable
  effect_kpi
  effect_waveform
  effect_waterfall
  effect_threat_feed
  effect_worldmap
)

# Splash
printf "\n"
printf "${BOLD}${G4}"
printf "  ████████╗ █████╗ ██████╗ ██╗     ██╗████████╗\n"
printf "  ╚══██╔══╝██╔══██╗██╔══██╗██║     ██║╚══██╔══╝\n"
printf "     ██║   ███████║██████╔╝██║     ██║   ██║   \n"
printf "     ██║   ██╔══██║██╔══██╗██║     ██║   ██║   \n"
printf "     ██║   ██║  ██║██████╔╝███████╗██║   ██║   \n"
printf "     ╚═╝   ╚═╝  ╚═╝╚═════╝ ╚══════╝╚═╝   ╚═╝   \n"
printf "${RST}\n"
printf "  ${DIM}${CYAN}DATA INTELLIGENCE TERMINAL — v2.4.0${RST}\n"
printf "  ${DIM}${W1}Initializing subsystems...${RST}\n\n"
sleep 1

# show one of each category to start
effect_kpi
effect_dashboard

# main loop
while true; do
  COLS=$(tput cols 2>/dev/null || echo 80)
  ROWS=$(tput lines 2>/dev/null || echo 24)

  idx=$((RANDOM % ${#EFFECTS[@]}))
  ${EFFECTS[$idx]}

  sleep $((RANDOM % 2))

  # occasionally do a double-feature
  if ((RANDOM % 3 == 0)); then
    idx2=$((RANDOM % ${#EFFECTS[@]}))
    ${EFFECTS[$idx2]}
  fi
done
