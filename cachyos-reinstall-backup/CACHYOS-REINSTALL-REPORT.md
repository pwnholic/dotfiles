# CachyOS Reinstall Report - ASUS V16 (V3607VH)

> PERINGATAN: folder ini ada di dalam `~/.config`. Copy seluruh folder `cachyos-reinstall-backup/` ke USB atau cloud SEBELUM wipe. Jangan mengandalkan home.

Laporan ini dibuat dari pembacaan langsung sistem pada 2026-12-11 (Asia/Jakarta).

Isi folder:

- `CACHYOS-REINSTALL-REPORT.md` - laporan ini
- `pkglist-native.txt` - 223 paket repo resmi (explicit), untuk `pacman`
- `pkglist-foreign.txt` - 6 paket AUR (explicit), untuk `paru`
- `pkglist-explicit.txt` - 229 paket explicit total (native + AUR), referensi
- `packages-installed.txt` - seluruh paket + versi saat ini (`pacman -Q`)
- `fstab.txt`, `kernel-cmdline.txt`, `mkinitcpio-modhooks.txt`, `limine-default.txt`
- `limine-snapper-sync.conf.txt`, `snapper-root-relevant.txt`, `greetd-config.toml`
- `services-enabled-system.txt`, `services-enabled-user.txt`
- `hardware-dmi.txt`, `hardware-lspci.txt`, `hardware-lsblk.txt`, `hardware-memory.txt`
- `secureboot-status.txt`
- `post-install.sh` - helper P0/P1 (`--dry-run`, `--yes`, `--gaming`, `--disable-ananicy`)

---

## Ringkasan

- Laptop: ASUS V16 V3607VH, Intel Core 5 210H (8C/12T), Intel iGPU + NVIDIA RTX 5050 Max-Q (hybrid, PRIME).
- RAM 15 GiB terlihat; NVMe 476.9 GB; `/boot` 4 GB FAT32; root Btrfs dengan subvolume CachyOS; tanpa LUKS.
- Bootloader Limine 12.11.3, snapshot Btrfs otomatis (`snapper` + `snap-pac` + `limine-snapper-sync`).
- Kernel `linux-cachyos 7.3.8` + fallback `linux-cachyos-lts 6.18.67`; driver NVIDIA open 620.85.02.
- Secure Boot sedang AKTIF dengan kunci custom `sbctl` (vendor keys: microsoft). Kunci privat ada di `/var/lib/sbctl/keys` dan WAJIB dibackup sebelum wipe.
- Sesi Wayland memakai compositor `umbriel-git` (AUR) + `greetd` + `noctalia-greeter`; portal `xdg-desktop-portal-umbriel-git`.
- OBS sudah memakai paket yang benar: `obs-studio-browser 33.0.3`.
- Belum ada: `thermald`, `easyeffects`, stack gaming (Steam/Lutris/Heroic/Gamescope/MangoHud/GOverlay), konfigurasi `scx_loader`.
- `ananicy-cpp` aktif; `gamemode` tidak terpasang. Jangan jalankan gamemode bersamaan dengan ananicy-cpp.

---

## 1. Hardware

| Komponen  | Detail                                          | Catatan                                                      |
| --------- | ----------------------------------------------- | ------------------------------------------------------------ |
| Laptop    | ASUS V16, model V3607VH                         | Vendor ASUSTeK                                               |
| CPU       | Intel Core 5 210H                               | 8 core, 12 thread, 12 MiB L3                                 |
| iGPU      | Intel Raptor Lake-P [Intel Graphics]            | driver `i915`                                                |
| dGPU      | NVIDIA GeForce RTX 5050 Max-Q / Mobile (GB207M) | driver `nvidia` (open modules), PRIME                        |
| RAM       | 15 GiB terlihat                                 | kelas 16 GB, sebagian dipakai iGPU                           |
| Storage   | NVMe 476.9 GB                                   | `nvme0n1p1` 4 GB vfat `/boot`; `nvme0n1p2` 472.9 GB btrfs    |
| WiFi      | Realtek RTL8852BE                               | driver in-kernel `rtw89_8852be`, tidak perlu driver tambahan |
| Bluetooth | IMC Networks Bluetooth Radio (USB)              | service `bluetooth` aktif                                    |
| Audio     | Intel Raptor Lake-P cAVS + NVIDIA GB207 HDA     | PipeWire + WirePlumber; `sof-firmware` terpasang             |
| Display   | eDP 1920x1200                                   | output `card1-eDP-1`                                         |
| Battery   | BAT0, model X350052                             |                                                              |
| Firmware  | UEFI, Secure Boot ON                            | sbctl, vendor keys `microsoft`                               |

---

## 2. Software saat ini

| Komponen        | Nilai                                                                                                                              |
| --------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| OS              | CachyOS (rolling)                                                                                                                  |
| Kernel          | `linux-cachyos 7.3.8-1`; fallback `linux-cachyos-lts 6.18.67-1`                                                                    |
| Modul NVIDIA    | `linux-cachyos-nvidia-open`, `linux-cachyos-lts-nvidia-open`; `nvidia-utils 620.85.02`                                             |
| Mesa            | `3:26.3.1-5`                                                                                                                       |
| Bootloader      | Limine 12.11.3 + `limine-mkinitcpio-hook` + `limine-snapper-sync`                                                                  |
| ESP             | `/boot` FAT32 4 GB (`UUID=A905-2F5C`)                                                                                              |
| Root            | Btrfs `subvol=/@`, `noatime`, `compress=zstd:1`                                                                                    |
| Subvolume       | `@`, `@home`, `@root`, `@srv`, `@cache` (`/var/cache`), `@tmp` (`/var/tmp`), `@log` (`/var/log`)                                   |
| Swap            | zram 15.2 GiB, zstd; tanpa swapfile/partisi                                                                                        |
| Snapshot        | `snapper 0.13.2`, `snap-pac`, `cachyos-snapper-support`, `btrfs-assistant`, `limine-snapper-sync`                                  |
| Retensi Snapper | `NUMBER_LIMIT="2-50"`, `NUMBER_LIMIT_IMPORTANT="4-15"`, timeline mati                                                              |
| Initramfs       | `MODULES=()`, HOOKS `base systemd autodetect microcode modconf block keyboard sd-vconsole plymouth filesystems`                    |
| Session         | Wayland; `greetd` + `noctalia-greeter 1.7.2`; `umbriel-git 1:0.1.0.r1893`                                                          |
| Portal          | `xdg-desktop-portal 1.22.1`, `xdg-desktop-portal-gtk`, `xdg-desktop-portal-umbriel-git`                                            |
| Shell           | fish (default CachyOS); zsh juga terpasang                                                                                         |
| Audio           | PipeWire 1.6.12 + WirePlumber 0.5.19                                                                                               |
| OBS             | `obs-studio-browser 33.0.3`                                                                                                        |
| sched-ext       | `scx-scheds 1.1.5` + `scx-tools 1.2.0`; `scx_loader.service` disabled, belum ada config                                            |
| Power           | `power-profiles-daemon 0.30`; `intel_lpmd`, `nvidia-powerd`, `ananicy-cpp` enabled                                                 |
| Firewall        | `ufw 0.36.2` aktif                                                                                                                 |
| AUR helper      | `paru 2.2.1-1` (paket repo CachyOS)                                                                                                |
| Secure Boot     | `sbctl 0.18`, owner GUID `098b3825-1f00-4d0b-9bda-0c7f385d6407`, Setup Mode disabled, Secure Boot enabled, vendor keys `microsoft` |
| Locale / TZ     | `C.UTF-8`; `Asia/Jakarta`; hostname `republic-1337`                                                                                |
| Paket           | 229 explicit, 223 native, 6 AUR                                                                                                    |

---

## 3. Sebelum wipe: backup

- [ ] Backup `~` (minimal: proyek, `~/.ssh`, `~/.gnupg`, `~/.config`, `~/.local`, browser profile, OBS scenes/profiles).
- [ ] Copy folder `cachyos-reinstall-backup/` ke USB/cloud.
- [ ] Backup kunci Secure Boot (wajib jika ingin memakai ulang kunci yang sudah terdaftar di firmware):
  ```sh
  sudo tar -C /var/lib -czf /path/ke/usb/sbctl-keys.tar.gz sbctl
  ```
  Isi penting: `/var/lib/sbctl/keys/PK`, `KEK`, `db` dan `/var/lib/sbctl/GUID`.
- [ ] Catat konfigurasi firmware: Secure Boot Mode = Custom, OS Type = Windows UEFI Mode (khusus ASUS, lihat bagian 9).
- [ ] Pastikan punya CachyOS ISO terbaru + USB bootable, dan akses firmware (`systemctl reboot --firmware-setup`).
- [ ] Snapshot Btrfs bukan backup: snapshot ikut hilang saat disk di-wipe.

---

## 4. Keputusan saat install ulang

Ikuti pilihan yang sama dengan sistem sekarang agar laporan ini cocok:

| Bagian        | Pilihan                                                                                                               |
| ------------- | --------------------------------------------------------------------------------------------------------------------- |
| Disk          | Seluruh NVMe 476.9 GB; GPT                                                                                            |
| ESP           | 4 GiB FAT32, mount `/boot`                                                                                            |
| Root          | Btrfs sisa disk; subvolume CachyOS default (`@`, `@home`, `@root`, `@srv`, `@cache`, `@tmp`, `@log`)                  |
| Mount options | `noatime`, `compress=zstd:1`                                                                                          |
| Enkripsi      | Tidak ada LUKS saat ini. Jika memilih LUKS, aktifkan discard passthrough dan verifikasi `fstrim` (lihat wiki CachyOS) |
| Bootloader    | Limine, dengan snapshot menu                                                                                          |
| Boot order    | `*, *lts, *fallback, Snapshots`                                                                                       |
| Kernel        | `linux-cachyos` + `linux-cachyos-lts` + headers + modul `nvidia-open` untuk keduanya                                  |
| Driver GPU    | NVIDIA open (current), hybrid PRIME; `nvidia-utils`, `lib32-nvidia-utils`, `nvidia-prime`                             |
| Swap          | zram default CachyOS, tanpa partisi swap                                                                              |
| Desktop       | Bebas. `umbriel-git` bukan DE installer; jika ingin sama, install manual setelah base system (lihat bagian 9)         |
| Timezone      | Asia/Jakarta                                                                                                          |
| Hostname      | republic-1337                                                                                                         |
| Locale        | C.UTF-8 (bisa diganti en_US.UTF-8; sesuaikan)                                                                         |
| User          | pwnholic                                                                                                              |

Catatan: `root=UUID=...` dan UUID di `fstab.txt` adalah milik disk lama. Jangan copy UUID ke instalasi baru; installer akan membuat UUID baru. Gunakan `fstab.txt` hanya sebagai referensi struktur subvolume dan mount option.

Secure Boot: firmware saat ini memakai kunci custom (vendor keys microsoft) dan Secure Boot aktif. Kunci privat ada di `/var/lib/sbctl`; backup sebelum wipe. ISO CachyOS kemungkinan tidak ditandatangani dengan kunci custom itu, jadi matikan Secure Boot sementara di firmware sebelum boot ISO. Setelah instalasi selesai, pilih salah satu: (a) restore kunci dari backup lalu `limine-enroll-config`, atau (b) hapus variabel Secure Boot di firmware, `sbctl create-keys`, `sbctl enroll-keys --microsoft`, lalu `limine-enroll-config`. Jangan pakai `--firmware-builtin` di ASUS. Detail di bagian 9.

---

## 5. Restore paket setelah install ulang

Urutan yang disarankan:

1. Update sistem dulu:
   ```sh
   sudo pacman -Syu
   ```
2. Restore paket native:
   ```sh
   cd /path/ke/cachyos-reinstall-backup
   sudo pacman -S --needed - < pkglist-native.txt
   ```
3. Restore paket AUR:
   ```sh
   xargs -a pkglist-foreign.txt paru -S --needed
   ```
   `paru` sudah termasuk di `pkglist-native.txt` (paket repo CachyOS). Jika belum ada:
   ```sh
   sudo pacman -S paru
   ```
4. Update sekali lagi dan reboot jika kernel/driver berubah:
   ```sh
   sudo pacman -Syu
   ```

Catatan penting:

- Review `pkglist-native.txt` sebelum install massal. Hapus paket yang tidak lagi dipakai atau khusus perangkat lama.
- Daftar ini berisi kernel, driver NVIDIA open, Limine, snapshot tooling, dan desktop packages; jangan jalankan di mesin dengan hardware berbeda.
- Paket AUR saat ini: `hushmic-bin`, `opencode-beta`, `serein`, `tabularis-bin`, `telegram-desktop-bin`, `umbriel-git`.
- `umbriel-git` adalah paket rolling; versi sekarang `1:0.1.0.r1893.d5fc565-1`. Kalau ingin stabil, pin commit sebelum build.
- `noctalia` dan `noctalia-greeter` tersedia di repo (bukan AUR), jadi ikut `pkglist-native.txt`.

---

## 6. Checklist post-install

Skrip bantuan: `./post-install.sh --dry-run` untuk preview. Tanpa `--gaming`, stack gaming dilewati; script tidak menyentuh Secure Boot.

### P0 - wajib, lakukan berurutan

- [ ] `sudo pacman -Syu` dan reboot bila ada update kernel/driver.
- [ ] Cek firewall: `sudo ufw status verbose` harus `active`. Jika belum: `sudo ufw enable`.
- [ ] Restore paket (bagian 5).
- [ ] Snapper: set retensi ke 10 (sekarang 2-50) dan tes restore.
  Di `/etc/snapper/configs/root`, set nilai berikut (tanpa tanda `#`):
  ```sh
  sudo nano /etc/snapper/configs/root
  NUMBER_LIMIT="10"
  NUMBER_LIMIT_IMPORTANT="10"
  ```
  Jangan biarkan baris tersebut dikomentari.
  Atau lewat Btrfs Assistant -> Snapper Settings. Tes: reboot -> menu Limine -> Snapshots -> pilih snapshot -> `Restore now`. Catatan wiki: snapshot yang berisi update kernel tidak bisa di-rollback.
- [ ] Thermal Intel:
  ```sh
  sudo pacman -S thermald
  sudo systemctl enable --now thermald.service
  ```
- [ ] Audio streamer (mic + speaker):
  ```sh
  sudo pacman -S easyeffects lsp-plugins-lv2 zam-plugins calf mda.lv2
  ```
  Load preset, tambahkan Limiter setelah Convolver, aktifkan autostart, dan atur `Presets Autoloading` per device.
- [ ] Secure Boot: pulihkan kunci dan signing jika ingin mengaktifkan lagi (bagian 9).

### P1 - streamer dan performa

- [ ] Aktifkan sched-ext `scx_lavd` (bagian 8).
- [ ] Install stack gaming:
  ```sh
  sudo pacman -S cachyos-gaming-meta cachyos-gaming-applications
  ```
- [ ] Untuk anti-cheat: `sudo pacman -S proton-cachyos-slr`.
- [ ] Tes OBS: screen capture via PipeWire/portal, virtual camera, encoder NVENC lewat dGPU.
- [ ] Shader cache 12G (bagian 7).
- [ ] Perbaikan Steam hanya jika diperlukan (H264, stutter recorder).

### P2 - opsional

- [ ] RCU lazy: tambah `rcutree.enable_rcu_lazy=1` ke kernel cmdline (bagian 8). Hemat daya 5-10%, sedikit tradeoff performa.
- [ ] `tldr --update`.
- [ ] AppImage: `fuse2` sudah terpasang; Gearlever opsional.
- [ ] ADIOS I/O scheduler: eksperimental, bisa lockup; lewati kecuali ingin bereksperimen.
- [ ] QEMU/VMM, Secure Boot EAC, automount drive tambahan: hanya jika dibutuhkan.

---

## 7. Streamer

OBS:

- Paket yang dipakai sekarang `obs-studio-browser`, dan ini yang direkomendasikan wiki CachyOS (patch untuk error CUDA dan virtual camera). Jangan ganti ke `obs-studio` biasa.
- Di Wayland, capture memakai PipeWire/portal. Portal `xdg-desktop-portal-umbriel-git` sudah terpasang. Tes source `Screen Capture (PipeWire)` dan `Window Capture`.
- Virtual camera sudah dipatch di paket ini; tes di aplikasi meeting.
- NVENC: jalankan OBS lewat dGPU:
  ```sh
  prime-run obs
  ```
  Praktik di laptop hybrid: encoder NVIDIA hanya muncul/aktif jika dGPU dipakai. Cek log OBS saat start; pilih encoder NVENC yang tersedia di Settings -> Output.
- Jika screen capture gagal, cek `xdg-desktop-portal` dan dukungan ScreenCast compositor; restart sesi setelah perubahan portal.

Audio:

- `easyeffects` + plugin di atas. Gunakan preset komunitas, atau Convolver + Limiter untuk speaker laptop.
- Mic: `hushmic-bin` (AUR) sudah ada di daftar restore; pakai jika memang dipakai untuk noise suppression.
- Autostart EasyEffects dan autoload preset per device (speaker vs headphone) lewat preferensi/PipeWire.

Gaming stack + stream:

- `cachyos-gaming-meta` berisi library gaming dan Proton-CachyOS; `cachyos-gaming-applications` berisi Steam, Heroic, Lutris, Faugus, Gamescope, MangoHud, GOverlay.
- Launch option Steam yang disarankan:
  ```sh
  prime-run game-performance mangohud %command%
  ```
- Untuk game DX12 yang tetap memilih iGPU:
  ```sh
  VK_DRIVER_FILES=/usr/share/vulkan/icd.d/nvidia_icd.json prime-run %command%
  ```
- `game-performance` menaikkan profile ke performance selama game berjalan, lalu mengembalikannya.
- `mangohud` untuk overlay FPS/frame time; `goverlay` untuk konfigurasi GUI.
- Jangan gabungkan `gamemode` dengan `ananicy-cpp` (konflik nice). Saat ini `ananicy-cpp` aktif. Jika memakai gamemode:
  ```sh
  sudo systemctl stop ananicy-cpp
  ```
- Gamescope session (opsional): `sudo pacman -S gamescope-session-cachyos`, lalu pilih session gamescope saat login.

Steam:

- H264 rusak/color bars: jalankan sekali `steam steam://unlockh264/`, tunggu load, keluar, lalu buka Steam normal.
- Stutter karena Steam Game Recorder: tambahkan `LD_PRELOAD="" %command%` (mematikan overlay Steam).

Shader cache:

```sh
mkdir -p ~/.config/environment.d
cat > ~/.config/environment.d/gaming.conf <<'EOF'
MESA_SHADER_CACHE_MAX_SIZE=12G
__GL_SHADER_DISK_CACHE_SIZE=12000000000
EOF
```

Nilai 12G bisa diturunkan. Reboot setelah membuat file. Ini mengurangi stutter saat shader game besar dikompilasi ulang.

---

## 8. Programmer

Paket yang ikut restore (dari `pkglist-native.txt`):

- Shell/terminal: `fish`, `fish-autopair`, `fish-pure-prompt`, `fisher`, `zsh`, `zsh-autosuggestions`, `zsh-completions`, `zsh-history-substring-search`, `zsh-syntax-highlighting`, `zsh-theme-powerlevel10k`, `starship`, `kitty`, `alacritty`.
- Editor/tooling: `neovim`, `git`, `git-lfs`, `github-cli`, `clang`, `gcc`, `cmake`, `nodejs`, `python`, `rust`, `podman`, `podman-compose`.
- Aplikasi: `obsidian`, `telegram-desktop-bin`, `hushmic-bin`, `opencode-beta`, `tabularis-bin`, `serein`, `umbriel-git`.

Langkah:

- [ ] Backup dotfiles (`~/.config/fish`, `~/.config/nvim`, `~/.config/kitty`, `~/.config/zsh`, dll) sebelum wipe.
- [ ] Setelah restore, cek shell default: `chsh -s /usr/bin/fish` atau biarkan default CachyOS.
- [ ] Snapshot: `sudo snapper list`; buat manual sebelum perubahan besar:
  ```sh
  sudo snapper create --type single --description "before: <perubahan>"
  ```
- [ ] Kernel LTS fallback: sudah ada di daftar paket. Jika kernel utama bermasalah, pilih entri `linux-cachyos-lts` di Limine.
- [ ] sched-ext: lihat bagian berikut.
- [ ] zram: biarkan default. Jika build/container berat sampai OOM, baru pertimbangkan zswap + swapfile (panduan general system tweaks CachyOS).
- [ ] Podman: pastikan setup rootless/subuid normal setelah reinstall.

sched-ext (belum aktif saat ini):

Template `config.toml` dari paket berisi baris contoh yang dikomentari (`#default_sched = ...`). Hapus tanda `#` pada dua baris berikut, atau timpa nilainya seperti di bawah.

```sh
sudo mkdir -p /etc/scx_loader
sudo cp /usr/share/scx_loader/config.toml /etc/scx_loader/config.toml
sudo nano /etc/scx_loader/config.toml
```

Baris yang harus aktif (tanpa `#`):

```toml
default_sched = "scx_lavd"
default_mode = "Auto"
```

Lalu:

```sh
sudo systemctl disable --now scx.service 2>/dev/null || true
sudo systemctl enable --now scx_loader.service
systemctl status scx_loader.service --no-pager
scxctl get
```

Jika `systemctl status` menunjukkan service aktif tetapi `scxctl get` kosong, cek config dan log:

```sh
journalctl -u scx_loader.service -b
```

Troubleshooting: FAQ sched-ext menyebut `ananicy-cpp` sebagai penyebab umum scheduler crash/stall. Jika `scx_lavd` bermasalah:

```sh
sudo systemctl disable --now ananicy-cpp
```

Catatan: `ananicy-cpp` saat ini enabled; mematikannya juga menghilangkan konflik dengan `gamemode`.

- `scx_lavd`: gaming, audio, low latency, desktop, power saving; ada core compaction.
- Alternatif beban campuran compile + game: `scx_pandemonium` (use case termasuk codebase compilation dan gaming).
- Switch runtime: `scxctl switch --sched lavd --mode gaming`; balik ke default: `scxctl restore`.
- Jangan aktifkan `scx.service` bersamaan dengan `scx_loader.service`.

---

## 9. Laptop tuning dan Secure Boot

### Thermal dan power

- Intel Core 5 210H: `thermald` didukung. Install dan enable seperti di P0.
- `power-profiles-daemon` sudah terpasang. Cek dengan `powerprofilesctl get`; profile `balanced` untuk harian, `performance` saat game/compile (atau lewat `game-performance`).
- `intel_lpmd.service` dan `nvidia-powerd.service` aktif; biarkan.
- `ananicy-cpp` aktif; lihat catatan konflik dengan gamemode. FAQ sched-ext menyebut ananicy-cpp sebagai penyebab umum scheduler crash; jika `scx_lavd` stall, `sudo systemctl disable --now ananicy-cpp`.
- RCU lazy (opsional):

  Tambahkan ke kernel cmdline Limine:

  ```text
  rcutree.enable_rcu_lazy=1
  ```

  Lalu regenerate config Limine. Hemat daya idle, tradeoff performa kecil.

- NVIDIA open modules: GSP tidak bisa dimatikan (`NVreg_EnableGpuFirmware=0` diabaikan). Jika ada masalah performa/hiccup, wiki menyarankan mencoba `linux-cachyos-nvidia` atau `nvidia-dkms` (proprietary), bukan open modules.
- WiFi RTL8852BE sudah ditangani driver in-kernel `rtw89_8852be`; tidak perlu instalasi driver.
- Audio: `sof-firmware`, `alsa-ucm-conf`, `intel-media-driver`, `libva-nvidia-driver` sudah masuk daftar paket. Jangan hapus.
- Speaker laptop: EasyEffects (bagian 7).

### Secure Boot (kondisi sekarang: AKTIF)

Status terverifikasi:

```text
Installed:      sbctl 0.18
Owner GUID:     098b3825-1f00-4d0b-9bda-0c7f385d6407
Setup Mode:     Disabled
Secure Boot:    Enabled
Vendor Keys:    microsoft
```

File terkait:

- Kunci privat: `/var/lib/sbctl/keys/{PK,KEK,db}`
- `/etc/default/limine`: `ENABLE_ENROLL_LIMINE_CONFIG=yes`, `ESP_PATH="/boot"`
- Limine 12.11.3 (> 11.2.0) menerapkan strict Secure Boot: config checksum harus ter-enroll dan hash file di `limine.conf` harus valid.

Sebelum wipe:

```sh
sudo tar -C /var/lib -czf /path/ke/usb/sbctl-keys.tar.gz sbctl
```

Urutan signing setelah install ulang (berlaku untuk kedua skenario):

1. Pastikan `/etc/default/limine` berisi:
   ```text
   ESP_PATH="/boot"
   ENABLE_ENROLL_LIMINE_CONFIG=yes
   ```
2. Limine >= 11.2.0 mewajibkan hash BLAKE2B pada path file di `/boot/limine.conf` (kernel, initramfs, splash). Wiki mendokumentasikan splash image; cek config:
   ```sh
   sudo cat /boot/limine.conf
   ```
   Cari baris seperti:
   ```text
   wallpaper: boot():/limine-splash.png
   ```
   Hitung hash dan tempelkan dengan `#`:
   ```sh
   sudo b2sum /boot/limine-splash.png
   ```
   Hasil akhir (hash harus dari output perintah di atas, bukan contoh):
   ```text
   wallpaper: boot():/limine-splash.png#<hash-b2sum>
   ```
   Jika ada path lain tanpa `#<hash>` (kernel/initramfs), tambahkan hash yang sesuai dengan cara yang sama. Jangan edit manual tanpa menjalankan `limine-update` setelahnya.
3. Enroll checksum config dan sign Limine (perintah ini memakai sbctl di belakang layar):
   ```sh
   sudo limine-enroll-config
   sudo limine-update
   ```
   Jangan jalankan `sbctl sign` manual untuk Limine sebelum `limine-enroll-config`; perintah enroll yang menandatangani binary Limine.
4. Verifikasi:
   ```sh
   sudo sbctl verify
   ```
   Pada Limine, kernel bisa tampil `not signed` - itu normal. Yang ditandatangani hanya binary Limine; Limine mem-bypass EFI chainloading untuk kernel. Jangan sign kernel manual.
5. Aktifkan kembali Secure Boot di firmware (ASUS: `OS Type = Windows UEFI Mode`, `Secure Boot Mode = Custom`). Reboot dan cek `sudo sbctl status`; Secure Boot harus Enabled.

Skenario A - memakai ulang kunci yang sudah terdaftar di firmware (hanya jika variabel Secure Boot di firmware belum dihapus):

1. Setelah install ulang, restore kunci:
   ```sh
   sudo tar -C /var/lib -xzf /path/ke/usb/sbctl-keys.tar.gz
   ```
2. Pastikan kepemilikan root, lalu cek:
   ```sh
   sudo sbctl status
   ```
   Owner GUID harus sama dengan `098b3825-1f00-4d0b-9bda-0c7f385d6407`.
3. Jalankan urutan signing di atas (`limine-enroll-config`, `limine-update`, `sbctl verify`).

Skenario B - membuat kunci baru (misalnya kunci lama tidak dibackup atau variabel firmware sudah dihapus):

1. Di firmware ASUS: `Boot -> Secure Boot`, set `Secure Boot Mode = Custom`, lalu `Key Management -> Delete all Secure Boot Variables` untuk masuk Setup Mode.
2. Di sistem:
   ```sh
   sudo sbctl create-keys
   sudo sbctl enroll-keys --microsoft
   ```
   Jangan tambahkan `--firmware-builtin` di ASUS (bisa menyebabkan Secure Boot Violation).
3. Jalankan urutan signing di atas (`limine-enroll-config`, `limine-update`, `sbctl verify`).
4. Reboot, cek `sudo sbctl status` (aktifkan Secure Boot di firmware seperti langkah 5 urutan signing).

Catatan:

- Limine tidak perlu menandatangani kernel; Limine mem-bypass EFI chainloading untuk kernel. Hanya binary Limine yang perlu ditandatangani. `sbctl verify` yang menampilkan kernel `not signed` adalah expected.
- Limine >= 11.2 membutuhkan checksum config dan hash file; `ENABLE_ENROLL_LIMINE_CONFIG=yes` + `limine-enroll-config` menangani checksum dan signing binary Limine. Hash file tetap harus valid.
- Jika memakai Easy Anti-Cheat Linux v2, gunakan panduan EAC CachyOS (kernel + systemd-boot yang sudah ditandatangani CachyOS); jangan sign ulang file tersebut.
- Jika setelah mengaktifkan Secure Boot sistem tidak mau boot: matikan Secure Boot di firmware, boot lagi, cek hash dan `limine-enroll-config`. Selalu simpan USB Live.
- Full wipe tidak menghapus kunci di firmware. Tanpa backup private key, kunci lama tidak bisa dipakai untuk sign; pilih skenario B.

---

## 10. Verifikasi setelah setup

```sh
systemctl is-active ufw
sudo snapper list
systemctl status scx_loader.service
scxctl get
sudo sbctl status
prime-run glxinfo -B
nvidia-smi
wpctl status
systemctl --failed
journalctl -b -p err
findmnt -no FSTYPE,OPTIONS /
cat /proc/cmdline
```

Cek OBS:

- Rekam 30 detik, pastikan tidak ada dropped frames berlebihan.
- Cek encoder NVENC terdeteksi dan audio mic/speaker masuk.
- Tes virtual camera di aplikasi lain.
- Tes screen capture PipeWire setelah login Wayland.

Cek snapshot:

- `sudo snapper list` menampilkan pre/post dari pacman.
- Reboot dan pastikan entri Snapshots muncul di Limine.
- Setelah tes restore, pastikan sistem kembali normal.

---

## 11. Lampiran konfigurasi saat ini

### A. `/etc/fstab`

```text
# /etc/fstab: static file system information.
#
# Use 'blkid' to print the universally unique identifier for a device; this may
# be used with UUID= as a more robust way to name devices that works even if
# disks are added and removed. See fstab(5).
#
# <file system>             <mount point>  <type>  <options>  <dump>  <pass>
UUID=A905-2F5C                            /boot          vfat    defaults,umask=0077 0 2
UUID=2b1005cf-8c6d-4143-8c1c-7e0d6e5dfb07 /              btrfs   subvol=/@,defaults,noatime,compress=zstd:1 0 0
UUID=2b1005cf-8c6d-4143-8c1c-7e0d6e5dfb07 /home          btrfs   subvol=/@home,defaults,noatime,compress=zstd:1 0 0
UUID=2b1005cf-8c6d-4143-8c1c-7e0d6e5dfb07 /root          btrfs   subvol=/@root,defaults,noatime,compress=zstd:1 0 0
UUID=2b1005cf-8c6d-4143-8c1c-7e0d6e5dfb07 /srv           btrfs   subvol=/@srv,defaults,noatime,compress=zstd:1 0 0
UUID=2b1005cf-8c6d-4143-8c1c-7e0d6e5dfb07 /var/cache     btrfs   subvol=/@cache,defaults,noatime,compress=zstd:1 0 0
UUID=2b1005cf-8c6d-4143-8c1c-7e0d6e5dfb07 /var/tmp       btrfs   subvol=/@tmp,defaults,noatime,compress=zstd:1 0 0
UUID=2b1005cf-8c6d-4143-8c1c-7e0d6e5dfb07 /var/log       btrfs   subvol=/@log,defaults,noatime,compress=zstd:1 0 0
tmpfs                                     /tmp           tmpfs   defaults,noatime,mode=1777 0 0
```

UUID hanya berlaku untuk disk lama. Jangan copy nilai UUID ke instalasi baru.

### B. Kernel command line

```text
quiet nowatchdog splash rw rootflags=subvol=/@ root=UUID=2b1005cf-8c6d-4143-8c1c-7e0d6e5dfb07
```

### C. `/etc/mkinitcpio.conf` (MODULES/HOOKS)

```text
MODULES=()
HOOKS=(base systemd autodetect microcode modconf block keyboard sd-vconsole plymouth filesystems)
```

### D. `/etc/default/limine`

```text
ESP_PATH="/boot"
KERNEL_CMDLINE[default]+="quiet nowatchdog splash rw rootflags=subvol=/@ root=UUID=2b1005cf-8c6d-4143-8c1c-7e0d6e5dfb07"
BOOT_ORDER="*, *lts, *fallback, Snapshots"
ENABLE_ENROLL_LIMINE_CONFIG=yes
```

### E. `/etc/limine-snapper-sync.conf` (snippet)

```text
#MAX_SNAPSHOT_ENTRIES=auto
SNAPSHOT_FORMAT_CHOICE=2
```

### F. `/etc/snapper/configs/root` (nilai relevan)

```text
NUMBER_CLEANUP="yes"
NUMBER_MIN_AGE="1800"
NUMBER_LIMIT="2-50"
NUMBER_LIMIT_IMPORTANT="4-15"
TIMELINE_CREATE="no"
TIMELINE_CLEANUP="yes"
TIMELINE_MIN_AGE="1800"
TIMELINE_LIMIT_HOURLY="5"
TIMELINE_LIMIT_DAILY="7"
TIMELINE_LIMIT_WEEKLY="0"
TIMELINE_LIMIT_MONTHLY="0"
TIMELINE_LIMIT_YEARLY="0"
```

Rekomendasi wiki: `NUMBER_LIMIT="10"`, `NUMBER_LIMIT_IMPORTANT="10"`, timeline tetap mati.

### G. `/etc/greetd/config.toml`

```toml
[terminal]
vt = 1

[default_session]
command = "/usr/bin/noctalia-greeter-session"
user = "greeter"
```

### H. Service enabled

System:

```text
cachyos-iw-set-regdomain.path
ananicy-cpp.service
avahi-daemon.service
bluetooth.service
getty@.service
greetd.service
intel_lpmd.service
limine-snapper-sync.service
NetworkManager-dispatcher.service
NetworkManager-wait-online.service
NetworkManager.service
nvidia-powerd.service
switcheroo-control.service
systemd-oomd.service
systemd-resolved.service
systemd-timesyncd.service
ufw.service
avahi-daemon.socket
systemd-oomd.socket
systemd-resolved-monitor.socket
systemd-resolved-varlink.socket
systemd-userdbd.socket
remote-fs.target
cachyos-rate-mirrors.timer
fstrim.timer
snapper-cleanup.timer
```

User:

```text
wireplumber.service
xdg-user-dirs.service
p11-kit-server.socket
pipewire-pulse.socket
pipewire.socket
```

### I. Paket

- `pkglist-native.txt`: 223 paket explicit native.
- `pkglist-foreign.txt`: 6 paket AUR:
  ```text
  hushmic-bin
  opencode-beta
  serein
  tabularis-bin
  telegram-desktop-bin
  umbriel-git
  ```
- `pkglist-explicit.txt`: 229 paket explicit total.
- `packages-installed.txt`: semua paket + versi (`pacman -Q`).

Restore:

```sh
sudo pacman -S --needed - < pkglist-native.txt
xargs -a pkglist-foreign.txt paru -S --needed
```

### J. Versi penting

| Paket                 | Versi                   |
| --------------------- | ----------------------- |
| linux-cachyos         | 7.3.8-1                 |
| linux-cachyos-lts     | 6.18.67-1               |
| mesa                  | 3:26.3.1-5              |
| nvidia-utils          | 620.85.02-1             |
| obs-studio-browser    | 33.0.3-1                |
| scx-scheds            | 1.1.5-1                 |
| scx-tools             | 1.2.0-2.1               |
| snapper               | 0.13.2-2.1              |
| btrfs-assistant       | 3.1.0-1.1               |
| limine                | 12.11.3-1               |
| pipewire              | 1:1.6.12-1              |
| wireplumber           | 0.5.19-1.1              |
| sbctl                 | 0.18-2.1                |
| greetd                | 0.10.3-2.1              |
| noctalia              | 5.6.0-2.1               |
| noctalia-greeter      | 1.7.2-1.1               |
| umbriel-git           | 1:0.1.0.r1893.d5fc565-1 |
| paru                  | 2.2.1-1                 |
| power-profiles-daemon | 0.30-3                  |
| ananicy-cpp           | 1.2.0-1.1               |

---

## 12. Risiko dan catatan

- Snapshot Btrfs bukan backup. Backup data penting sebelum wipe.
- Restore paket massal bisa memasang paket yang sudah tidak relevan; review daftar.
- `umbriel-git` adalah AUR rolling; perubahan upstream bisa mematahkan sesi. Simpan config greetd dan siapkan fallback TTY/Live USB.
- Secure Boot dengan kunci custom: jika private key hilang dan firmware masih menyimpan kunci lama, sistem tidak bisa di-sign. Backup `/var/lib/sbctl` atau hapus kunci di firmware lalu buat baru.
- ASUS: gunakan `sbctl enroll-keys --microsoft` tanpa `--firmware-builtin`; untuk mengaktifkan Secure Boot set `OS Type = Windows UEFI Mode` dan `Secure Boot Mode = Custom`.
- Limine >= 11.2 membutuhkan checksum config; jangan edit `limine.conf` manual tanpa regenerate/enroll ulang.
- Snapshot yang mencakup update kernel tidak bisa di-rollback (wiki CachyOS).
- `ananicy-cpp` dan `gamemode` jangan dipakai bersamaan.
- Jika memilih LUKS saat reinstall: TRIM pada dm-crypt memerlukan discard passthrough; ada tradeoff privasi metadata.
- `mokutil` tidak terpasang; gunakan `sbctl status` untuk cek Secure Boot.
- `locale` saat ini `C.UTF-8`; jika ingin `en_US.UTF-8`, generate locale setelah install dan set di `/etc/locale.conf`.

---

## 13. Referensi

- Post Install: https://wiki.cachyos.org/configuration/post_install_setup
- Btrfs Snapshots: https://wiki.cachyos.org/configuration/btrfs_snapshots
- sched-ext: https://wiki.cachyos.org/configuration/sched-ext
- Gaming: https://wiki.cachyos.org/configuration/gaming
- General System Tweaks: https://wiki.cachyos.org/configuration/general_system_tweaks
- Dual GPU: https://wiki.cachyos.org/configuration/dual_gpu
- Secure Boot: https://wiki.cachyos.org/configuration/secure_boot_setup
- Boot Manager: https://wiki.cachyos.org/configuration/boot_manager_configuration

