#!/usr/bin/env bash
# Installer Example Panel (tampilan web)
# Untuk Ubuntu/Debian (termasuk container Droidspaces di HP). Aman dijalankan berulang kali.
set -Eeuo pipefail
trap 'printf "\n[X] Gagal di baris %s. Perbaiki masalahnya lalu jalankan perintah yang sama lagi (aman diulang).\n" "$LINENO" >&2' ERR

SELF="$(readlink -f "${BASH_SOURCE[0]}")"
PANEL_DIR="$(dirname "$SELF")"
CALLED_AS="$(basename "${BASH_SOURCE[0]}")"
ORIG_ARGS=("$@")
CONF="$PANEL_DIR/.panel.env"
DEFAULT_API="http://127.0.0.1:8080"

CMD="all"; API_URL=""; PORT=""; TUNNEL_TOKEN=""; SKIP_SERVICES=0; PURGE=0; YES=0
APT_UPDATED=0

if [ -t 1 ]; then G=$'\e[32m' Y=$'\e[33m' R=$'\e[31m' B=$'\e[1m' N=$'\e[0m'; else G="" Y="" R="" B="" N=""; fi
say()  { printf '%s\n' "$*"; }
step() { printf '\n%s==> %s%s\n' "$B" "$*" "$N"; }
ok()   { printf '%s[OK]%s %s\n' "$G" "$N" "$*"; }
warn() { printf '%s[!]%s %s\n' "$Y" "$N" "$*" >&2; }
die()  { printf '%s[X]%s %s\n' "$R" "$N" "$*" >&2; trap - ERR; exit 1; }
has()  { command -v "$1" >/dev/null 2>&1; }

usage() {
  cat <<'EOF'
Installer Example Panel (tampilan web)
Pemakaian: ./install.sh [perintah] [opsi]

Perintah:
  all         Pasang semuanya (bawaan): Node.js, panel, layanan otomatis.
  update      Tarik kode terbaru dari GitHub, susun ulang, lalu restart layanan.
  status      Tampilkan status layanan dan cek kesehatan.
  check       Cek apakah ada update baru di GitHub.
  uninstall   Hapus layanan panel (kode tetap aman).

Opsi:
  --api-url URL          Alamat backend (API). Bawaan: http://127.0.0.1:8080
  --port PORT            Port panel di mesin ini. Bawaan: 5173
  --tunnel-token TOKEN   Pasang Cloudflare Tunnel memakai token dari dashboard Cloudflare.
  --skip-services        Jangan buat layanan systemd.
  --purge --yes          (uninstall) Hapus juga node_modules dan hasil build.
  -h, --help             Tampilkan bantuan ini.

Contoh:
  ./install.sh
  ./install.sh --api-url http://127.0.0.1:8080 --tunnel-token TOKEN
  ./install.sh update
EOF
}

# ---------- argumen ----------
case "$CALLED_AS" in update-*) CMD="update";; esac
if [ $# -gt 0 ]; then
  case "$1" in all|update|uninstall|status|check|notice|help) CMD="$1"; shift;; esac
fi
val() { [ $# -ge 2 ] && [ -n "$2" ] || die "Opsi $1 butuh nilai."; }
while [ $# -gt 0 ]; do
  case "$1" in
    --api-url)        val "$@"; API_URL="$2"; shift 2;;
    --port)           val "$@"; PORT="$2"; shift 2;;
    --tunnel-token)   val "$@"; TUNNEL_TOKEN="$2"; shift 2;;
    --skip-services)  SKIP_SERVICES=1; shift;;
    --purge)          PURGE=1; shift;;
    --yes|-y)         YES=1; shift;;
    -h|--help)        CMD=help; shift;;
    *) die "Opsi tidak dikenal: $1 (lihat ./install.sh help)";;
  esac
done

need_root()    { [ "$(id -u)" -eq 0 ] || die "Jalankan sebagai root (sudo ./install.sh ...)."; }
have_systemd() { [ -d /run/systemd/system ]; }

apt_i() {
  has apt-get || die "Installer ini untuk Ubuntu/Debian (butuh apt)."
  if [ "$APT_UPDATED" -eq 0 ]; then apt-get update -qq; APT_UPDATED=1; fi
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "$@" >/dev/null
}

# ---------- pengaturan (.panel.env) ----------
conf_get() { grep -E "^$1=" "$CONF" 2>/dev/null | head -n1 | cut -d= -f2- || true; }
conf_set() {
  local k="$1" v="$2" esc
  touch "$CONF"
  if grep -qE "^$k=" "$CONF"; then
    esc="$(printf '%s' "$v" | sed -e 's/[\\|&]/\\&/g')"
    sed -i "s|^$k=.*|$k=$esc|" "$CONF"
  else
    printf '%s=%s\n' "$k" "$v" >> "$CONF"
  fi
}

setup_conf() {
  step "Pengaturan panel"
  if [ ! -f "$CONF" ]; then
    printf 'API_ORIGIN=%s\nPANEL_PORT=5173\n' "$DEFAULT_API" > "$CONF"
    ok "Pengaturan dibuat ($CONF)"
  else
    ok "Pengaturan sudah ada, dipakai ulang"
  fi
  if [ -n "$API_URL" ]; then
    case "$API_URL" in http://*|https://*) ;; *) die "--api-url harus diawali http:// atau https://";; esac
    conf_set API_ORIGIN "${API_URL%/}"
  fi
  if [ -n "$PORT" ]; then
    case "$PORT" in ''|*[!0-9]*) die "--port harus berupa angka.";; esac
    conf_set PANEL_PORT "$PORT"
  fi
  say "Backend : $(conf_get API_ORIGIN)"
  say "Port     : $(conf_get PANEL_PORT)"
}

# ---------- paket dan Node.js ----------
check_sources() {
  step "Memeriksa kode sumber"
  [ -f "$PANEL_DIR/package.json" ] || die "package.json tidak ditemukan. Jalankan skrip ini dari dalam folder example-panel."
  ok "Kode sumber ada di $PANEL_DIR"
}

install_base() {
  step "Paket dasar"
  local need=()
  has curl || need+=(curl)
  dpkg -s ca-certificates >/dev/null 2>&1 || need+=(ca-certificates)
  if [ "${#need[@]}" -gt 0 ]; then say "Memasang: ${need[*]}"; apt_i "${need[@]}"; fi
  ok "Paket dasar siap"
}

install_node() {
  step "Node.js"
  local v=0
  if has node; then v="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"; fi
  if [ "$v" -ge 20 ]; then ok "Node.js $(node -v)"; return 0; fi
  say "Memasang Node.js 22..."
  curl -fsSL https://deb.nodesource.com/setup_22.x | bash - >/dev/null 2>&1
  apt_i nodejs
  ok "Node.js $(node -v)"
}

# ---------- build ----------
build_panel() {
  step "Menyusun panel"
  cd "$PANEL_DIR"
  if ! grep -q allowedHosts vite.config.ts; then
    sed -i 's#server: { proxy#preview: { allowedHosts: true }, server: { proxy#' vite.config.ts
    warn "vite.config.ts versi lama diperbarui otomatis"
  fi
  if [ "$(conf_get API_ORIGIN)" != "$DEFAULT_API" ] && ! grep -q API_ORIGIN vite.config.ts; then
    die "vite.config.ts versi lama belum mendukung --api-url. Pakai vite.config.ts terbaru dari paket installer."
  fi
  say "Memasang dependensi (beberapa menit saat pertama kali)..."
  npm install --no-audit --no-fund --loglevel=error
  local mark; mark="$(mktemp)"
  say "Menyusun tampilan (sekitar 1 menit)..."
  if ! npm run build > "$PANEL_DIR/build.log" 2>&1; then
    warn "Langkah akhir build melaporkan error (biasanya soal adapter, tidak berpengaruh). Log: $PANEL_DIR/build.log"
  fi
  [ .svelte-kit/output/server/index.js -nt "$mark" ] || { rm -f "$mark"; die "Build panel gagal. Lihat $PANEL_DIR/build.log"; }
  rm -f "$mark"
  ok "Panel siap"
}

# ---------- layanan ----------
write_unit() {
  have_systemd || die "systemd tidak aktif di sini. Pakai container Droidspaces yang memakai systemd, atau jalankan dengan --skip-services."
  cat > /etc/systemd/system/example-panel.service <<EOF
[Unit]
Description=Example Panel
After=network-online.target

[Service]
WorkingDirectory=$PANEL_DIR
EnvironmentFile=$CONF
ExecStart=$(command -v node) $PANEL_DIR/node_modules/vite/bin/vite.js preview --host 127.0.0.1 --port \${PANEL_PORT} --strictPort
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF
  systemctl daemon-reload
}

start_unit() {
  step "Menyalakan layanan"
  systemctl enable example-panel >/dev/null 2>&1 || true
  systemctl restart example-panel
  ok "Layanan aktif dan akan menyala otomatis setelah restart"
}

install_tunnel() {
  [ -n "$TUNNEL_TOKEN" ] || return 0
  step "Cloudflare Tunnel"
  have_systemd || die "Tunnel butuh systemd."
  local arch
  case "$(uname -m)" in aarch64|arm64) arch=arm64;; x86_64) arch=amd64;; *) die "Arsitektur $(uname -m) belum didukung untuk cloudflared.";; esac
  if ! has cloudflared; then
    curl -fsSL -o /tmp/cloudflared.deb "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-$arch.deb"
    dpkg -i /tmp/cloudflared.deb >/dev/null
    rm -f /tmp/cloudflared.deb
  fi
  cloudflared service uninstall >/dev/null 2>&1 || true
  cloudflared service install "$TUNNEL_TOKEN" >/dev/null
  ok "Tunnel terpasang. Di dashboard Cloudflare, arahkan Public Hostname panel ke http://localhost:$(conf_get PANEL_PORT)"
}

wait_http() { local _i; for _i in $(seq 1 "${2:-30}"); do curl -fsS -o /dev/null --max-time 3 "$1" && return 0; sleep 1; done; return 1; }

verify() {
  local port; port="$(conf_get PANEL_PORT)"
  step "Pemeriksaan akhir"
  if wait_http "http://127.0.0.1:$port/" 60; then ok "Panel menjawab"; else die "Panel belum menjawab. Lihat: journalctl -u example-panel -n 30 --no-pager"; fi
  if curl -fsS -o /dev/null --max-time 5 "http://127.0.0.1:$port/api/health"; then
    ok "Panel tersambung ke backend"
  else
    warn "Panel belum bisa menjangkau backend di $(conf_get API_ORIGIN). Pasang atau nyalakan backend dulu (./install.sh di folder example-api)."
  fi
}

summary() {
  step "Selesai"
  say "Panel lokal : http://127.0.0.1:$(conf_get PANEL_PORT)"
  say "Backend     : $(conf_get API_ORIGIN)"
  say ""
  say "Login memakai email dan password admin dari backend (baris ADMIN_EMAIL dan ADMIN_PASSWORD di example-api/.env)."
  say "Update nanti : update-panel  (muncul pemberitahuan otomatis kalau ada update di GitHub)"
  say "Cek status   : ./install.sh status"
}

# ---------- pemberitahuan update (GitHub) ----------
HOOK=/etc/profile.d/example-panel-update.sh
SHORTCMD=/usr/local/bin/update-panel

g()       { git -C "${PANEL_DIR}" -c safe.directory="${PANEL_DIR}" "$@"; }
is_repo() { has git && [ -d "${PANEL_DIR}/.git" ] && g rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; }

# Hitung commit baru di GitHub. Cek ke GitHub paling sering tiap 5 menit (atau paksa dengan "fresh").
update_count() {
  is_repo || return 0
  local fh="${PANEL_DIR}/.git/FETCH_HEAD"
  if [ "${1:-}" = fresh ] || [ ! -f "$fh" ] || [ -z "$(find "$fh" -mmin -5 2>/dev/null)" ]; then
    GIT_TERMINAL_PROMPT=0 timeout 5 git -C "${PANEL_DIR}" -c safe.directory="${PANEL_DIR}" fetch -q 2>/dev/null || true
  fi
  g rev-list --count 'HEAD..@{u}' 2>/dev/null || true
}

show_update_notice() {
  local n pre=""; n="$(update_count "${1:-}")"
  [ -n "$n" ] && [ "$n" -gt 0 ] 2>/dev/null || return 1
  [ "$(id -u)" -eq 0 ] || pre="sudo "
  printf '\n%s🔔 Ada update baru untuk example-panel%s (%s perubahan di GitHub)\n' "$B" "$N" "$n"
  g log --oneline -5 'HEAD..@{u}' | sed 's/^/   • /'
  printf '   Untuk update, ketik:  %s%s\n\n' "$pre" "update-panel"
}

pull_code() {
  step "Menarik kode terbaru dari GitHub"
  g pull --ff-only || die "git pull gagal (mungkin ada file yang diubah manual). Simpan atau buang perubahan itu, lalu ulangi."
  ok "Kode terbaru: $(g log -1 --format='%h %s')"
}

install_notice() {
  step "Pemberitahuan update"
  ln -sf "$SELF" "$SHORTCMD"
  ok "Perintah pendek terpasang: update-panel"
  if ! is_repo; then
    warn "Folder ini belum terhubung ke GitHub (bukan hasil git clone), jadi pemberitahuan update belum aktif. Lihat GITHUB.md."
    return 0
  fi
  if [ -d /etc/profile.d ]; then
    cat > "$HOOK" <<EOF
# Pemberitahuan update example-panel (dipasang oleh install.sh)
case "\$-" in *i*) [ -x "$SELF" ] && "$SELF" notice 2>/dev/null; true;; esac
EOF
    ok "Pemberitahuan aktif: muncul tiap kali kamu membuka terminal"
  fi
}

# ---------- perintah ----------
do_install() {
  check_sources
  install_base
  install_node
  setup_conf
  build_panel
  if [ "$SKIP_SERVICES" -eq 0 ]; then
    write_unit; start_unit; install_tunnel; verify
  else
    warn "Layanan systemd dilewati (--skip-services). Jalankan panel manual: set -a; . ./.panel.env; set +a; node node_modules/vite/bin/vite.js preview --host 127.0.0.1 --port \$PANEL_PORT"
  fi
  install_notice
  summary
}

do_status() {
  local u s port; port="$(conf_get PANEL_PORT)"; port="${port:-5173}"
  for u in example-panel cloudflared; do
    s="$(systemctl is-active "$u" 2>/dev/null || true)"
    printf '%-16s %s\n' "$u" "${s:-tidak-ada}"
  done
  if curl -fsS -o /dev/null --max-time 3 "http://127.0.0.1:$port/"; then say "Panel   : menjawab"; else say "Panel   : TIDAK menjawab"; fi
  if curl -fsS -o /dev/null --max-time 3 "http://127.0.0.1:$port/api/health"; then say "Backend : tersambung"; else say "Backend : TIDAK terjangkau lewat panel"; fi
  show_update_notice fresh || say "Versi    : sudah terbaru (atau belum terhubung ke GitHub)"
}

do_uninstall() {
  step "Menghapus layanan"
  if [ "$PURGE" -eq 1 ] && [ "$YES" -ne 1 ]; then
    die "--purge menghapus node_modules dan hasil build. Tambahkan --yes kalau kamu yakin."
  fi
  systemctl disable --now example-panel >/dev/null 2>&1 || true
  rm -f /etc/systemd/system/example-panel.service
  systemctl daemon-reload >/dev/null 2>&1 || true
  ok "Layanan panel dihapus"
  rm -f "$HOOK" "$SHORTCMD"
  if [ "$PURGE" -eq 1 ]; then
    rm -rf "$PANEL_DIR/node_modules" "$PANEL_DIR/.svelte-kit" "$CONF" "$PANEL_DIR/build.log"
    ok "node_modules, hasil build, dan pengaturan dihapus"
  else
    say "Untuk membersihkan juga node_modules dan hasil build: ./install.sh uninstall --purge --yes"
  fi
  say "Kode sumber, Node.js, dan Cloudflare Tunnel tidak dihapus."
}

case "$CMD" in
  help)       usage;;
  status)     do_status;;
  notice)     show_update_notice || true;;
  check)      show_update_notice fresh || say "✅ example-panel sudah versi terbaru.";;
  uninstall)  need_root; do_uninstall;;
  all)        need_root; do_install;;
  update)
    need_root
    # Tarik kode dulu, lalu jalankan ulang skrip yang baru (install.sh sendiri bisa ikut berubah).
    if [ -z "${UPDATE_PULLED:-}" ] && is_repo; then
      pull_code
      rest=(${ORIG_ARGS[@]+"${ORIG_ARGS[@]}"})
      if [ "${rest[0]:-}" = update ]; then rest=("${rest[@]:1}"); fi
      UPDATE_PULLED=1 exec bash "$SELF" update ${rest[@]+"${rest[@]}"}
    fi
    do_install;;
esac
