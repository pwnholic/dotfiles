#!/usr/bin/env bash
# post-install.sh - CachyOS post-install helper untuk ASUS V16 V3607VH.
# Jalankan sebagai user biasa (bukan root); script memakai sudo untuk operasi sistem.
# Script ini TIDAK mengubah Secure Boot dan TIDAK me-reboot sistem.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
NATIVE_LIST="$SCRIPT_DIR/pkglist-native.txt"
FOREIGN_LIST="$SCRIPT_DIR/pkglist-foreign.txt"

ASSUME_YES=0
INSTALL_GAMING=0
DISABLE_ANANICY=0
DRY_RUN=0

log()  { printf '[INFO] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*" >&2; }
die()  { printf '[ERR] %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
post-install.sh - CachyOS post-install helper (ASUS V16 V3607VH)

Usage: ./post-install.sh [opsi]

Opsi:
  -y, --yes             lewati prompt konfirmasi script (prompt pacman/paru tetap bisa muncul)
      --gaming          install stack gaming/stream
                        (cachyos-gaming-meta, cachyos-gaming-applications, proton-cachyos-slr)
      --disable-ananicy matikan ananicy-cpp (troubleshooting sched-ext)
      --dry-run         tampilkan perintah tanpa menjalankannya
  -h, --help            tampilkan bantuan

Jalankan sebagai user biasa, bukan root. Script memakai sudo sendiri.
File yang dibutuhkan (satu folder dengan script ini):
  pkglist-native.txt
  pkglist-foreign.txt
EOF
}

confirm() {
  local prompt="$1" default="${2:-n}" answer
  if (( ASSUME_YES )); then
    log "auto-yes: $prompt"
    return 0
  fi
  if (( DRY_RUN )); then
    if [[ $default == y ]]; then
      printf '[dry-run] %s -> yes\n' "$prompt"
      return 0
    fi
    printf '[dry-run] %s -> no\n' "$prompt"
    return 1
  fi
  read -r -p "$prompt [${default}] " answer || true
  answer="${answer:-$default}"
  [[ $answer =~ ^[Yy] ]]
}

run() {
  if (( DRY_RUN )); then
    printf '+'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

while (( $# )); do
  case "$1" in
    -y|--yes) ASSUME_YES=1 ;;
    --gaming) INSTALL_GAMING=1 ;;
    --disable-ananicy) DISABLE_ANANICY=1 ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help) usage; exit 0 ;;
    *) die "Opsi tidak dikenal: $1 (lihat --help)" ;;
  esac
  shift
done

if (( EUID == 0 )); then
  die "Jalankan sebagai user biasa, bukan root/sudo. Script memakai sudo sendiri."
fi

if (( ! ASSUME_YES )) && (( ! DRY_RUN )) && [[ ! -t 0 ]]; then
  die "stdin bukan terminal. Gunakan --yes untuk menjalankan non-interaktif."
fi

[[ -f $NATIVE_LIST ]] || die "Tidak menemukan $NATIVE_LIST"
[[ -f $FOREIGN_LIST ]] || die "Tidak menemukan $FOREIGN_LIST"
command -v pacman >/dev/null 2>&1 || die "pacman tidak ditemukan; ini bukan sistem Arch/CachyOS?"
command -v sudo >/dev/null 2>&1 || die "sudo tidak ditemukan."

if ! grep -q '^ID=cachyos' /etc/os-release 2>/dev/null; then
  warn "OS ini bukan CachyOS. Script tetap bisa jalan, tapi periksa ulang daftar paket."
  confirm "Lanjutkan?" n || die "Dibatalkan."
fi

log "CachyOS post-install helper"
log "Folder data : $SCRIPT_DIR"
log "Paket native: $(wc -l < "$NATIVE_LIST")"
log "Paket AUR   : $(wc -l < "$FOREIGN_LIST")"
log "Mode        : $([[ $DRY_RUN == 1 ]] && echo dry-run || echo eksekusi)"

confirm "Jalankan post-install sekarang?" y || die "Dibatalkan."

if (( ! DRY_RUN )); then
  log "Meminta hak sudo (sekali di awal)..."
  sudo -v || die "sudo gagal."
fi

log "1/10 Update sistem"
if (( DRY_RUN )); then
  echo "+ sudo pacman -Syu"
else
  sudo pacman -Syu || die "Update sistem gagal. Perbaiki dulu, lalu jalankan ulang script."
fi

log "2/10 Restore paket native (223 paket)"
if (( DRY_RUN )); then
  echo "+ sudo pacman -S --needed - < $NATIVE_LIST"
else
  if ! sudo pacman -S --needed - < "$NATIVE_LIST"; then
    warn "Sebagian paket native gagal dipasang. Cek output di atas; lanjut ke langkah berikutnya."
  fi
fi

log "3/10 Restore paket AUR (6 paket)"
if ! command -v paru >/dev/null 2>&1; then
  log "paru belum ada; install dari repo..."
  run sudo pacman -S --needed --noconfirm paru || warn "Gagal install paru; lewati paket AUR."
fi
if command -v paru >/dev/null 2>&1; then
  if (( DRY_RUN )); then
    echo "+ xargs -a $FOREIGN_LIST paru -S --needed"
  else
    if ! xargs -a "$FOREIGN_LIST" paru -S --needed; then
      warn "Sebagian paket AUR gagal dibangun/dipasang. Cek output di atas."
    fi
  fi
fi

log "4/10 Thermal Intel (thermald)"
if grep -q 'GenuineIntel' /proc/cpuinfo; then
  run sudo pacman -S --needed --noconfirm thermald || warn "Gagal install thermald; lanjut."
  run sudo systemctl enable --now thermald.service || warn "Gagal enable thermald; lanjut."
else
  log "CPU bukan Intel; thermald dilewati."
fi

log "5/10 Audio streamer (EasyEffects + plugin)"
run sudo pacman -S --needed --noconfirm easyeffects lsp-plugins-lv2 zam-plugins calf mda.lv2 || warn "Gagal install EasyEffects; lanjut."

log "6/10 Snapper: retensi 10"
SNAPPER_CONF=/etc/snapper/configs/root
if findmnt -no FSTYPE / 2>/dev/null | grep -q '^btrfs$' && [[ -f $SNAPPER_CONF ]]; then
  run sudo cp -a "$SNAPPER_CONF" "${SNAPPER_CONF}.bak.$(date +%Y%m%d%H%M%S)" || true
  run sudo sed -i -E 's/^NUMBER_LIMIT=.*/NUMBER_LIMIT="10"/; s/^NUMBER_LIMIT_IMPORTANT=.*/NUMBER_LIMIT_IMPORTANT="10"/' "$SNAPPER_CONF" || warn "Gagal mengubah retensi snapper; lanjut."
  run grep -E '^NUMBER_LIMIT' "$SNAPPER_CONF" || true
else
  warn "Root bukan Btrfs atau config snapper tidak ada; retensi dilewati."
fi

log "7/10 sched-ext: scx_loader + scx_lavd"
SCX_CONF=/etc/scx_loader/config.toml
if ! command -v scx_loader >/dev/null 2>&1; then
  run sudo pacman -S --needed --noconfirm scx-tools scx-scheds || warn "Gagal install scx-tools/scx-scheds; lanjut."
fi
if [[ ! -f $SCX_CONF ]]; then
  run sudo mkdir -p /etc/scx_loader
  run sudo cp /usr/share/scx_loader/config.toml "$SCX_CONF"
fi
run sudo chmod 644 "$SCX_CONF"
run sudo cp -a "$SCX_CONF" "${SCX_CONF}.bak.$(date +%Y%m%d%H%M%S)" || true
run sudo sed -i -E 's|^[[:space:]]*#?[[:space:]]*default_sched[[:space:]]*=.*|default_sched = "scx_lavd"|' "$SCX_CONF"
run sudo sed -i -E 's|^[[:space:]]*#?[[:space:]]*default_mode[[:space:]]*=.*|default_mode = "Auto"|' "$SCX_CONF"
if (( DRY_RUN )); then
  echo "+ (verifikasi) pastikan default_sched = \"scx_lavd\" dan default_mode = \"Auto\" ada di $SCX_CONF"
else
  if ! grep -q '^default_sched' "$SCX_CONF" 2>/dev/null; then
    echo 'default_sched = "scx_lavd"' | sudo tee -a "$SCX_CONF" >/dev/null
  fi
  if ! grep -q '^default_mode' "$SCX_CONF" 2>/dev/null; then
    echo 'default_mode = "Auto"' | sudo tee -a "$SCX_CONF" >/dev/null
  fi
fi
run sudo grep -nE '^default_(sched|mode)' "$SCX_CONF" || true
run sudo systemctl disable --now scx.service 2>/dev/null || true
run sudo systemctl enable --now scx_loader.service || warn "scx_loader gagal start; cek journalctl -u scx_loader.service -b"

if (( ! DRY_RUN )); then
  if systemctl is-active --quiet scx_loader.service; then
    log "scx_loader aktif."
  else
    warn "scx_loader tidak aktif; cek: journalctl -u scx_loader.service -b"
  fi
  if command -v scxctl >/dev/null 2>&1; then
    scxctl get 2>/dev/null || warn "scxctl get gagal (polkit/agent?). Cek status service di atas."
  fi
fi

if systemctl is-enabled --quiet ananicy-cpp.service 2>/dev/null; then
  if (( DISABLE_ANANICY )); then
    log "Mematikan ananicy-cpp (diminta via --disable-ananicy)."
    run sudo systemctl disable --now ananicy-cpp.service || warn "Gagal disable ananicy-cpp; lanjut."
  else
    log "ananicy-cpp masih aktif. Jika scx_lavd stall/crash: sudo systemctl disable --now ananicy-cpp"
  fi
fi

log "8/10 Shader cache 12G"
ENV_DIR="$HOME/.config/environment.d"
if (( DRY_RUN )); then
  echo "+ mkdir -p $ENV_DIR && tulis gaming.conf"
else
  mkdir -p "$ENV_DIR"
  if [[ -f "$ENV_DIR/gaming.conf" ]]; then
    log "Sudah ada $ENV_DIR/gaming.conf; tidak ditimpa."
  else
    cat > "$ENV_DIR/gaming.conf" <<'EOF'
MESA_SHADER_CACHE_MAX_SIZE=12G
__GL_SHADER_DISK_CACHE_SIZE=12000000000
EOF
    log "Ditulis: $ENV_DIR/gaming.conf"
  fi
fi

log "9/10 Stack gaming/stream"
if (( INSTALL_GAMING )); then
  run sudo pacman -S --needed --noconfirm cachyos-gaming-meta cachyos-gaming-applications || warn "Gagal install meta gaming; lanjut."
  run sudo pacman -S --needed --noconfirm proton-cachyos-slr || warn "Gagal install proton-cachyos-slr; lanjut."
else
  log "Dilewati. Jalankan ulang dengan --gaming jika ingin install stack gaming."
fi

log "10/10 Pemeriksaan"
if systemctl is-active --quiet ufw; then
  log "ufw aktif."
else
  warn "ufw tidak aktif. Jalankan: sudo ufw enable"
fi

if command -v sbctl >/dev/null 2>&1; then
  log "Status Secure Boot saat ini:"
  sbctl status 2>/dev/null || true
fi
cat <<'EOF'
[INFO] Script ini TIDAK mengubah Secure Boot dan tidak me-reboot.
       Secure Boot/Limine signing ada di bagian 9 laporan:
       CACHYOS-REINSTALL-REPORT.md
EOF

systemctl --failed --no-pager 2>/dev/null || true

cat <<'EOF'

Selesai. Langkah manual berikutnya:
1. Reboot jika update kernel/driver berubah.
2. Tes snapshot: sudo snapper list; lalu reboot -> Limine -> Snapshots.
3. Tes OBS: prime-run obs; cek NVENC dan screen capture PipeWire.
4. Secure Boot: ikuti bagian 9 laporan (limine-enroll-config, bukan sbctl sign manual).
5. Jika scx_lavd stall: sudo systemctl disable --now ananicy-cpp
EOF