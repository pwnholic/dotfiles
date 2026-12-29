# CachyOS Post-Install -- Best-Quality Setup (Streaming + Programming)

Target: ASUS laptop, Intel Core 5 210H (4P+4E, x86-64-v3), 15 GiB RAM,
Intel iGPU + NVIDIA RTX 5050 Laptop (GB207M, open modules), NVMe 512G Btrfs,
UEFI + Secure Boot (sbctl) + TPM2, Limine 12.12, Wayland (umbriel + noctalia),
fish shell. Use case: **streaming/recording and software development** -- no gaming.

Sumber: https://wiki.cachyos.org/ (post_install_setup, cachyos_settings, optimized_repos,
kernel, kernel_manager, chwd, secure_boot_setup, boot_manager_configuration, btrfs_snapshots,
cachyos_recovery, sched-ext, gaming, dual_gpu, general_system_tweaks, development,
enabling_hardware_acceleration_in_google_chrome, boot_performance, cachy_chroot).

Legend: `[x]` already active on the current install, `[ ]` do after reinstall.

## 0. Prinsip: pakai stack CachyOS, jangan campur

- Repo: `cachyos-v3`, `cachyos-core-v3`, `cachyos-extra-v3`, `cachyos`, `core`, `extra`, `multilib`.
  CPU ini x86-64-v3 saja (tanpa AVX-512) -- **jangan** migrasi ke v4/znver4.
- Driver hardware: `chwd` (CachyOS Hardware Detection), bukan instal manual.
- Kernel: `linux-cachyos` + varian CachyOS, bukan kernel Arch biasa.
- Bootloader: Limine + `limine-mkinitcpio-hook` + `limine-snapper-sync` (CachyOS default).
- Scheduler: `scx_loader` (sched-ext CachyOS), bukan tweak manual.
- Snapshot: `snapper` + `snap-pac` + `cachyos-snapper-support`.
- Tools CachyOS: `cachyos-settings`, `cachyos-hello`, `cachyos-packageinstaller` (cachyos-pi),
  `cachyos-kernel-manager`, `cachyos-bugreport.sh`, `kerver`, `cachyos-recovery`.
- **Tidak perlu** stack gaming: lewati `cachyos-gaming-meta`,
  `cachyos-gaming-applications`, MangoHud, gamescope, `game-performance`, `dlss-swapper`,
  dan `linux-cachyos-eac` (Easy Anti-Cheat).

## 1. First boot & update

- [ ] `sudo pacman -Syu` (reboot bila kernel ikut ter-update)
- [ ] `sudo pacman -Syu --needed cachyos-packageinstaller pacman-contrib`
- [ ] Cek hardware & driver: `chwd --list-installed` lalu `sudo chwd -a`
- [ ] Pastikan paket NVIDIA open benar:
  `linux-cachyos-nvidia-open`, `linux-cachyos-lts-nvidia-open`, `nvidia-utils`,
  `lib32-nvidia-utils`, `nvidia-prime`, `nvidia-settings`, `egl-wayland`,
  `libva-nvidia-driver`, `opencl-nvidia`, `lib32-opencl-nvidia`
- [ ] iGPU/media stack: `intel-media-driver`, `vpl-gpu-rt`, `libva`, `intel-ucode`,
  `vulkan-intel`, `lib32-vulkan-intel`, `vulkan-icd-loader`, `lib32-vulkan-icd-loader`
- [ ] Reboot, lalu `kerver` (ringkasan kernel/scheduler CachyOS)

## 2. Repo, mirror, optimasi CachyOS

- [ ] Konfirmasi repo v3: `grep -E '^\[|^Include' /etc/pacman.conf`
- [ ] `sudo cachyos-rate-mirrors` (CachyOS mirror sorting)
- [ ] `cachyos-settings` + `cachyos-hooks` terpasang (default installer) -- sysctl, udev,
  zram, dan script CachyOS berasal dari sini
- [ ] Jangan tambahkan `reflector` manual; mirrorlist CachyOS yang dipakai

## 3. Kernel

- [ ] Default: `linux-cachyos`, `linux-cachyos-headers`, `linux-cachyos-nvidia-open`
- [ ] Fallback stabil: `linux-cachyos-lts`, `linux-cachyos-lts-headers`,
  `linux-cachyos-lts-nvidia-open`
- [ ] Hapus varian lain yang tidak dipakai (BORE/EEVDF/BMQ cukup pilih satu varian saja
  kalau memang mau eksperimen; jangan numpuk) -- `cachyos-kernel-manager` GUI bisa manage
- [ ] Prebuilt modules: `-nvidia-open`, `-zfs` sesuai kernel; jangan build DKMS sendiri
  kalau paket prebuilt tersedia
- [ ] Kernel cmdline ringkas di `/etc/default/limine`:
  ```sh
  KERNEL_CMDLINE[default]+="quiet nowatchdog splash rw rootflags=subvol=/@ root=UUID=<uuid-root>"
  ```
- [ ] Opsional power saving laptop: tambah `rcutree.enable_rcu_lazy=1` ke cmdline yang sama
  (hemat daya 5-10% saat idle; sedikit tradeoff latency) -- setelah edit: `sudo limine-update`
- [ ] Rebuild initramfs setelah perubahan mkinitcpio: `sudo limine-mkinitcpio` (atau `sudo mkinitcpio -P`)

## 4. Limine + Secure Boot (ASUS + sbctl)

- [x] `/etc/default/limine`: `ESP_PATH="/boot"`, `ENABLE_ENROLL_LIMINE_CONFIG=yes`,
  `BOOT_ORDER="*, *lts, *fallback, Snapshots"`
- [ ] Setelah edit `limine.conf` manual, **wajib** `sudo limine-enroll-config` lalu
  `sudo limine-update` (Limine >= 11.2 panic kalau checksum config tidak cocok)
- [ ] Entri UEFI hilang: `sudo efibootmgr -v` lalu `sudo limine-install`
  (default `UEFI_BOOT_ORDER=first`; set `last`/`keep` di `/etc/default/limine` bila perlu)
- [x] Secure Boot aktif dengan kunci `sbctl` sendiri, `Vendor Keys: microsoft`
- [ ] Setup ulang setelah reinstall:
  1. `systemctl reboot --firmware-setup`; ASUS: Boot -> Secure Boot ->
     Secure Boot Mode = **Custom** -> Key Management -> **Delete all Secure Boot Variables**
     (ASUS tidak punya toggle terpisah; aktifkan lewat **OS Type = Windows UEFI Mode**,
     `Other OS` malah men-disable)
  2. `sudo pacman -S sbctl`
  3. `sudo sbctl create-keys`
  4. `sudo sbctl enroll-keys --microsoft` (**jangan** `--firmware-builtin` di ASUS/Gigabyte/LG)
  5. `sudo sbctl verify` lalu `sudo sbctl-batch-sign`
  6. Limine: sign fallback bila ada `sudo sbctl sign -s /boot/EFI/BOOT/BOOTX64.EFI`,
     lalu `sudo limine-enroll-config` dan `sudo limine-update`
  7. Reboot, enable Secure Boot di BIOS, cek `sudo sbctl status`
- [ ] fwupd (kalau dipakai): sign `fwupdx64.efi` dan set `[uefi_capsule] DisableShimForSecureBoot=true`
  di `/etc/fwupd/fwupd.conf`
- [ ] `sbctl` pacman hook auto-sign file baru; verifikasi berkala `sudo sbctl verify`

## 5. Recovery & snapshot layer (wajib untuk laptop ini)

- [ ] Install **CachyOS Recovery** (UEFI): `sudo pacman -S cachyos-recovery`
  - pacman hook menyalin `EFI/Linux/cachyos-recovery.efi` (+ addon root), menambah entri
    **CachyOS Recovery** di Limine, dan sign otomatis bila `sbctl` sudah siap
  - verifikasi: `sudo sbctl verify | grep cachyos-recovery`
  - bisa boot snapshot, rollback permanen (termasuk kernel/boot), dan chroot tanpa live USB
- [x] `snapper` + `snap-pac` + `cachyos-snapper-support`, `snapper-cleanup.timer` aktif
- [x] `/etc/snapper/configs/root`: `NUMBER_LIMIT="10"`, `NUMBER_LIMIT_IMPORTANT="10"`,
  `TIMELINE_CREATE="no"` (battery/desktop, bukan server)
- [x] `limine-snapper-sync` aktif -- snapshot root muncul di menu Limine
- [ ] Cek: `sudo snapper list`, `df -h /boot` (FAT32 4G, `limine-snapper-sync` stop di 85%)
- [ ] `btrfsmaintenance` untuk scrub/balance/trim otomatis: `sudo pacman -S btrfsmaintenance`
- [ ] Compression: fstab saat ini `compress=zstd:1` (wiki menyebut default CachyOS `zstd:3`).
  Pilih sadar; kalau mau zstd:3 edit fstab lalu `sudo systemctl daemon-reload && sudo mount -o remount /`
  (data lama baru terkompresi setelah rewrite/balance)
- [ ] Snapshot bukan backup: backup `~/.ssh`, gopass store, `~/Projects`, `~/Vault` tetap rutin

## 6. CPU scheduler + power (sched-ext CachyOS)

- [x] `scx-scheds`, `scx-tools`, `scx-manager`; `scx_loader.service` enabled
- [x] `/etc/scx_loader/config.toml`:
  ```toml
  default_sched = "scx_lavd"
  default_mode = "Auto"

  [scheds.scx_lavd]
  auto_mode = ["--autopower"]
  ```
  Alasan: `scx_lavd` cocok untuk laptop hybrid -- gaming/latency-sensitive, audio,
  desktop interaktif, dan power saving lewat *core compaction*; `--autopower` mengikuti EPP.
- [ ] Cek: `scxctl get` (harus `running Lavd in Auto mode`), `scxctl list`
- [ ] Switch manual bila perlu: `sudo scxctl switch --sched bpfland --mode lowlatency`
  (atau `--sched lavd --mode powersave`), `scxctl restore` untuk kembali ke default
- [ ] CachyOS patch `power-profiles-daemon`: profil power -> mode scx otomatis
  (Power Saver -> PowerSave, Balanced -> Auto, Performance -> Gaming).
  `powerprofilesctl get` -> `balanced`; `powerprofilesctl set power-saver` saat baterai
- [x] `ananicy-cpp` aktif -- boleh bersama sched-ext; **matikan** bila ada stall:
  `sudo systemctl disable --now ananicy-cpp`
- [x] `thermald` aktif (Intel laptop): cek `systemctl status thermald.service`
- [ ] `intel_lpmd` terpasang tapi unit belum aktif: `sudo systemctl enable --now intel_lpmd.service`
- [x] zram 15G via `zram-generator` (default CachyOS); jangan ganti ke zswap kecuali ada alasan
- [ ] Kernel Manager GUI: `cachyos-kernel-manager` untuk sched-ext config dan kernel
  (sumber GUI ini memakai `scx_loader` yang sama -- jangan jalankan `scx.service`)
- [ ] Debug scheduler kalau bermasalah: `journalctl -u scx_loader.service -b`

## 7. GPU hybrid (Intel iGPU + NVIDIA dGPU)

- [x] `nvidia-prime` + `switcheroo-control` (aktif) -- PRIME Offload sudah jalan tanpa konfigurasi
- [x] Jangan pakai optimus-manager / Bumblebee / nvidia-xrun (usang, wiki melarang)
- [ ] iGPU untuk desktop/browser/video decode; dGPU untuk encode streaming (NVENC):
  jalankan app dGPU dengan `prime-run <program>`
- [ ] DX12/encoder yang salah pilih GPU: tambah env `VK_DRIVER_FILES=/usr/share/vulkan/icd.d/nvidia_icd.json`
  sebelum `prime-run`
- [x] nvidia-smi drive 620.85.02, GPU idle P8 ~3.4W (dynamic power management bekerja)
- [ ] Verifikasi setelah reinstall: `nvidia-smi`, `prime-run glxinfo -B`,
  `vulkaninfo | grep deviceName`, `ls /dev/dri`

## 8. Streaming stack (rekam/stream, bukan gaming)

- [x] OBS: **`obs-studio-browser`** (paket CachyOS dengan patch cuda/virtual camera),
  bukan `obs-studio` biasa; versi terpasang 33.0.3
- [ ] Encode hardware NVIDIA sudah tersedia di ffmpeg: `av1_nvenc`, `h264_nvenc`, `hevc_nvenc`
  - cek: `ffmpeg -hide_banner -encoders | grep -E 'nvenc|qsv|vaapi'`
  - OBS Settings -> Output -> Advanced: encoder **AV1 NVENC** (RTX 5050 mendukung AV1)
    atau HEVC NVENC / H.264 NVENC; CQ/bitrate sesuai platform
  - jalankan OBS dengan dGPU: `prime-run obs` (atau edit `.desktop` jadi `Exec=prime-run obs`)
- [x] Virtual camera: modul `v4l2loopback` sudah ada di kernel CachyOS (default);
  `/dev/video0`, `/dev/video1` ada
  - cek: `modinfo v4l2loopback`, `lsmod | grep v4l2loopback`
  - bila belum: `sudo modprobe v4l2loopback` (persist lewat `/etc/modules-load.d/v4l2loopback.conf`)
- [ ] Audio: PipeWire + WirePlumber + PipeWire-Pulse sudah default CachyOS;
  `pavucontrol` untuk routing app/mic/monitor
- [ ] Install audio graph & efek (opsional): `sudo pacman -S qpwgraph easyeffects`
  plus plugin `lsp-plugins-lv2 zam-plugins calf mda.lv2` (wiki: speaker laptop tipis)
- [ ] Screen record ringan: `wl-screenrec` (Wayland, terpasang) atau `gpu-screen-recorder`
  (opsional `sudo pacman -S gpu-screen-recorder`)
- [ ] DVR/instant replay OBS + NVENC; simpan rekaman ke `~/Videos` atau disk eksternal
- [ ] Cek sinkron/drop frame di OBS Stats saat stream (encoder lag = turunkan preset/output)
- [ ] Monitor GPU: `nvtop` (terpasang), `sudo intel_gpu_top` (opsional `intel-gpu-tools`)
- [ ] Opsional kernel: BBRv3 tersedia sebagai modul (`tcp_bbr3.ko.zst` di kernel CachyOS).
  Muat dengan `sudo modprobe tcp_bbr3`, lihat `sysctl net.ipv4.tcp_available_congestion_control`;
  kalau muncul, set `net.ipv4.tcp_congestion_control` via `/etc/sysctl.d/` untuk upload stream

## 9. Browser & video playback (hardware acceleration)

- [ ] Brave (`brave-bin` terpasang). HW decode penting untuk stream/video panjang:
  buat `~/.config/brave-flags.conf` (wiki: browser membaca file ini untuk desktop & CLI;
  kalau tidak terbaca, copy `.desktop` ke `~/.local/share/applications/` dan tambah flag di `Exec=`)
  - Opsi iGPU Intel (hemat baterai, decode di iGPU -- pola wiki hybrid Intel+NVIDIA):
    ```text
    --enable-features=VaapiVideoDecoder,AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL,AcceleratedVideoEncoder,VaapiIgnoreDriverChecks
    ```
  - Opsi NVIDIA (decode di dGPU):
    ```text
    --enable-features=AcceleratedVideoDecodeLinuxGL,VaapiVideoDecoder,VaapiIgnoreDriverChecks,VaapiOnNvidiaGPUs
    --ignore-gpu-blocklist
    ```
    (`libva-nvidia-driver` + `nvidia-utils` wajib; flag `VaapiOnNvidiaGPUs` kunci untuk NVIDIA)
- [ ] Verifikasi: `brave://gpu` -> Video Acceleration Information; DevTools -> Media ->
  Video Decoder harus `Hardware decoder: true`; `nvtop` / `intel_gpu_top` ENC/DEC naik
- [ ] Jangan aktifkan dua flag set sekaligus; pilih satu dan ukur
- [ ] CachyOS wiki menyebut Chrome/Chromium auto-detect Wayland; `--ozone-platform=wayland`
  hanya kalau bermasalah

## 10. Programming stack (CachyOS dev setup)

- [x] `base-devel`, `clang`, `llvm`, `clangd`, `gcc`, `make`, `gdb`, `meson`, `ninja`
- [ ] `sudo pacman -S cmake mold debuginfod`
- [ ] `sudo pacman -S mimalloc` (opsional, per-app `LD_PRELOAD`, **jangan** `/etc/ld.so.preload`)
- [ ] Debug tools: `sudo pacman -S strace valgrind` (opsional)
- [ ] Rust: wiki menyarankan `rustup` daripada paket `rust` (paket `rust` juga terpasang --
  pilih salah satu agar `cargo`/`rustc` tidak bentrok dengan `~/.local/share/cargo/bin`);
  `rustup default stable`
- [ ] AUR build di CachyOS sudah `-march=native -O3 -fno-plt` + LTO via makepkg.conf CachyOS.
  Drop-in clang + mold (wiki), `/etc/makepkg.conf.d/clang.conf`:
  ```sh
  export CC=clang
  export CXX=clang++
  LDFLAGS+=" -fuse-ld=mold"
  LTOFLAGS="-flto=thin"
  ```
  (lewati drop-in untuk PKGBUILD yang memaksa gcc; pindah file sementara)
- [ ] Cargo config `~/.cargo/config.toml` (wiki):
  ```toml
  [target.x86_64-unknown-linux-gnu]
  rustflags = ["-C", "link-arg=-fuse-ld=mold", "-C", "target-cpu=native"]
  ```
  (jangan pakai untuk binary yang didistribusikan; AUR build tetap pakai RUSTFLAGS dari makepkg)
- [ ] debuginfod CachyOS: `echo $DEBUGINFOD_URLS` harus berisi `https://debuginfod.cachyos.org`
  + Arch; fish butuh paket `debuginfod`; `~/.gdbinit`: `set debuginfod enabled on`
- [ ] Tools yang sudah ada: `go`, `bun`, `nvm`, `python`, `uv`, `podman`, `podman-compose`,
  `docker` + `podman-docker`, `zed`, `neovim`, `git`, `gh`, `git-lfs`, `direnv`, `fzf`,
  `ripgrep`, `zoxide`, `starship`, `atuin`, `yazi`, `eza`, `bat`, `gitui`
- [ ] `paru` untuk AUR (terpasang); `cachyos-pi` untuk AUR/Flatpak/AppImage terpusat
- [ ] Shell: fish default CachyOS; dotfiles `~/.config` whitelist `.gitignore`
  (fish, kitty, noctalia, umbriel, herdr, luciole, hushmic, nvim, git, gopass, gh, omp,
  opencode, paru, containers, environment.d, systemd, fontconfig, mimeapps.list, user-dirs.*)
  -- restore, lalu cek `git -C ~/.config status`
- [ ] Rahasia: gopass store + `~/.ssh` + `~/.gnupg` restore manual (tidak di-track git);
  API key omp tetap via env var saat launch (pinentry gopass bisa freeze di TUI)

## 11. Network, firewall, update

- [x] `ufw` enabled + aktif: `sudo ufw status verbose`
- [x] `NetworkManager-wait-online.service` enabled -- kalau tidak ada NFS/CIFS/network mount
  saat boot, disable untuk boot lebih cepat: `sudo systemctl disable NetworkManager-wait-online.service`
- [x] `fstrim.timer` aktif; Btrfs `discard=async`
- [x] WiFi Realtek RTL8852BE pakai driver kernel; `iwd` terpasang (NetworkManager backend
  bisa iwd; default wpa_supplicant juga ada -- pilih satu, jangan campur)
- [ ] Cachy-Update: aktifkan di **CachyOS Hello -> Apps/Tweaks -> Cachy Update**
  (sistem tray + cek update; timer `arch-update.timer`)
- [ ] Update rutin: `cachyos-pi` (Updates -> Update all) atau `sudo pacman -Syu`
- [ ] Opsional offline update: `pacman-offline` + `Include = /etc/pacman.d/offline.conf`
  (lihat wiki post_install_setup) bila mau update saat shutdown/reboot

## 12. Desktop session (Wayland)

- [x] `umbriel-git` compositor + `noctalia` shell + `noctalia-greeter`; session
  `/usr/share/wayland-sessions/umbriel.desktop` (`Exec=start-umbriel`)
- [x] Portals: `xdg-desktop-portal`, `-gtk`, `xdg-desktop-portal-umbriel-git`
  (portal umbriel aktif; dibutuhkan screen share/record di Wayland)
- [x] `kitty` + `fish`; `wl-clipboard`; `switcheroo-control`
- [ ] Portal screen share untuk OBS/browser: pastikan `xdg-desktop-portal-umbriel` dan
  `xdg-desktop-portal-gtk` jalan (`systemctl --user status xdg-desktop-portal.service`)
- [ ] Theme/GTK/Qt configs ada di `~/.config` (gtk-3.0, gtk-4.0, qt5ct, qt6ct, fontconfig)

## 13. Verification final (setelah semua langkah)

- [ ] `uname -r` -> kernel `-cachyos`; `kerver`
- [ ] `sudo sbctl status` -> Secure Boot Enabled, Setup Mode Disabled, Vendor Keys microsoft
- [ ] `bootctl status` -> Limine, Secure Boot enabled (user), TPM2 yes
- [ ] `sudo sbctl verify | grep -E 'cachyos-recovery|limine'` semua signed
- [ ] `scxctl get` -> LAVD Auto; `powerprofilesctl get` -> balanced
- [ ] `systemctl --failed` kosong; `systemctl is-active scx_loader ufw thermald intel_lpmd fstrim.timer`
- [ ] `sudo snapper list`, `df -h /boot`, `findmnt / /home /boot`
- [ ] `nvidia-smi` + `prime-run glxinfo -B` + `vulkaninfo | grep deviceName`
- [ ] `ffmpeg -hide_banner -encoders | grep -E 'nvenc|qsv|vaapi'` (AV1/HEVC/H264 NVENC ada)
- [ ] `ls /dev/video*`; OBS virtual camera + NVENC test record 30 detik
- [ ] `brave://gpu` hardware decode aktif
- [ ] `echo $DEBUGINFOD_URLS` berisi CachyOS; `clang --version`, `mold --version`, `cmake --version`

## 14. Troubleshooting CachyOS

- [ ] Boot rusak: menu Limine -> **CachyOS Recovery** (boot snapshot / rollback / chroot),
  atau dari live ISO: `sudo su` -> `pacman -Sy cachy-chroot` -> `cachy-chroot`
  (pilih root Btrfs -> jawab `y` preset CachyOS -> `pacman -Syu`, `mkinitcpio -P`)
- [ ] Snapshot rollback manual: Btrfs Assistant (`btrfs-assistant`) atau `limine-snapper-sync`
- [ ] Bug report: `sudo cachyos-bugreport.sh` (upload ke paste.cachyos.org)
- [ ] Log: `journalctl -b -p err`, `journalctl -u scx_loader.service -b`,
  `systemd-analyze blame | head -20`, `systemd-analyze critical-chain`
- [ ] NVIDIA hiccup di compositor (opsional): `/etc/modprobe.d/nvidia-gsp.conf`
  `options nvidia NVreg_EnableGpuFirmware=0` (hanya untuk modul proprietary, tidak
  berlaku untuk open modules) lalu `sudo mkinitcpio -P`; reboot
- [ ] Secure Boot violation setelah enable: cek duplikat `builtin-db` di `sbctl list-enrolled-keys`
  (jangan pakai `--firmware-builtin` di ASUS), re-enroll dengan `--microsoft` saja
