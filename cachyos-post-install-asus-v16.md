# CachyOS Post-Install - ASUS V16 V3607VH

Dibuat 2026-12-10. Hardware dibaca dari instalasi yang sedang berjalan; perintah dan path dikutip dari wiki CachyOS. Verifikasi ulang sebelum menjalankan.

## Hardware terdeteksi

| Komponen | Nilai |
|---|---|
| Laptop | ASUSTeK ASUS V16 V3607VH |
| CPU | Intel Core 5 210H, 8 core / 12 thread, x86-64-v3 |
| iGPU | Intel Raptor Lake-P (driver i915) |
| dGPU | NVIDIA RTX 5050 Laptop 8 GB (Blackwell, driver 620.85.02) |
| RAM | 16 GB, zram 15 GB |
| Storage | WD PC SN5000S 512 GB NVMe |
| Layout sekarang | p1 4 GiB vfat `/boot`; p2 Btrfs `/` (subvol `@`) |
| Wi-Fi | Realtek RTL8852BE (rtw89_8852be) |
| Firmware | UEFI, TPM 2.0, Secure Boot aktif (sbctl, vendor key Microsoft) |
| Bootloader | Limine 12.11.3, `limine-snapper-sync` |
| DE sekarang | Umbriel (Wayland, paket `umbriel-git`) |

Implikasi langsung:

- CPU ini hanya x86-64-v3. Jangan aktifkan repo v4, meskipun beberapa tool melaporkan dukungan v4 (AVX-512 dimatikan pada CPU consumer Intel 12th gen ke atas).
- RTX 5050 adalah Blackwell. Gunakan kernel module open (`linux-cachyos-nvidia-open` / `nvidia-open`); ini default yang memberi dukungan Blackwell.
- IOMMU saat ini tidak aktif (`ls /sys/class/iommu` kosong). EAC Linux v2 membutuhkan VT-d/IOMMU aktif di BIOS.
- TPM 2.0 ada, tetapi boot Limine tidak mengukur TPM (`bootctl status`: `Measured OS: no`). EAC paling mudah dengan systemd-boot.

## Keputusan saat install ulang

| Keputusan | Pilihan untuk mesin ini | Alasan |
|---|---|---|
| Partisi | Manual | "Install alongside" dan "Replace partition" tidak reliable |
| `/boot` | 5 GiB FAT32, flag boot (minimum 4 GiB untuk Limine) | `limine-snapper-sync` butuh ruang; sekarang 4 GiB sudah mepet |
| Root | Sisa disk, Btrfs | Snapshot + zstd + subvolume default |
| Bootloader | Limine (sekarang) atau systemd-boot jika EAC penting | Limine: snapshot out-of-the-box, `/boot` FAT32. systemd-boot: TPM measured boot untuk EAC |
| Secure Boot | OFF saat install, aktifkan setelahnya | Installer UEFI mensyaratkan Secure Boot dan CSM off |
| DE | Bebas; Umbriel tidak dibahas di wiki | Panduan DE-spesifik di bawah sengaja generik |
| Kernel | `linux-cachyos` + `linux-cachyos-lts` cadangan | Default + fallback; pasang module NVIDIA open untuk keduanya |

Skema partisi yang disarankan (UEFI/GPT):

1. p1: 5120 MiB, FAT32, mount `/boot`, flag `boot`.
2. p2: sisa disk, Btrfs, mount `/`, tanpa flag.
3. Bootloader Limine; jika memilih systemd-boot, `/boot` minimal 2048 MiB.

Jangan format atau hapus partisi lain tanpa memastikan isinya. Mesin ini hanya punya dua partisi (ESP + Btrfs), tidak ada Windows.

## Sebelum wipe: backup yang perlu

Snapshot Btrfs bukan backup. Yang perlu diselamatkan:

```sh
pacman -Qqe > ~/pkglist-native.txt
pacman -Qqm > ~/pkglist-aur.txt
sudo tar -C /var/lib -czf <backup-location>/sbctl-backup.tar.gz sbctl
sudo tar -czf <backup-location>/etc-backup.tar.gz /etc/fstab /etc/default/limine /etc/snapper/configs/root
```

- `/var/lib/sbctl` berisi private key Secure Boot. Kalau ingin memakai key yang sama setelah reinstall, restore archive ini; kalau tidak, firmware harus dimasukkan ke Setup Mode dan key baru dibuat.
- Simpan juga dotfiles DE dan data home.
- Jika dual boot Windows/BitLocker: suspend atau matikan BitLocker dulu. Perubahan key Secure Boot akan meminta recovery key.

## Update dan repo

```sh
sudo pacman -Syu
```

- Reboot setelah update kernel/driver.
- Pastikan hanya repo v3 yang aktif:

```sh
grep -E '^\[cachyos' /etc/pacman.conf
```

Yang benar: `cachyos`, `cachyos-v3`, `cachyos-core-v3`, `cachyos-extra-v3` (atau penamaan setara). Tidak boleh ada `-v4` atau `-znver4`.
- Mirror cepat: `sudo cachyos-rate-mirrors`.
- Shell default installer adalah fish; ganti jika perlu: `chsh -s /usr/bin/bash`.

## Kernel dan NVIDIA

Paket yang harus ada:

```sh
pacman -Q linux-cachyos linux-cachyos-nvidia-open linux-cachyos-lts linux-cachyos-lts-nvidia-open nvidia-utils
```

- Profil chwd terpasang di mesin ini: `nvidia-open-dkms.prime` (module open + PRIME), plus `intel` dan `intel-lpmd`.
- Pakai module open (`nvidia-open`) untuk Blackwell. Jangan ganti ke module closed tanpa alasan; biarkan `chwd` yang memilih profil.
- Cek profil hardware: `chwd --list-installed`; jalankan ulang deteksi jika perlu: `sudo chwd -a`.
- Verifikasi driver: `nvidia-smi` harus menampilkan RTX 5050 dan driver 6xx.
- Jika `mkinitcpio` mengeluh `module not found: 'nvidia'`, penyebab umum adalah module NVIDIA tidak ada untuk kernel yang terpasang. Pastikan varian `linux-cachyos-*-nvidia-open` cocok dengan kernelnya.
- Kernel varian lain (bore, bmq, hardened, rt) butuh module NVIDIA sendiri; jangan campur kernel dan module dari varian berbeda.

## Hybrid graphics Intel + RTX 5050

PRIME offload sudah otomatis (switcheroo-control aktif). Tidak perlu optimus-manager, Bumblebee, atau nvidia-xrun.

```sh
# Cek iGPU default
glxinfo -B | grep -E 'OpenGL renderer|OpenGL vendor'

# Jalankan aplikasi di dGPU
prime-run <program>
prime-run glxinfo -B | grep 'OpenGL renderer'
```

- Steam: `prime-run %command%` di launch options.
- DX12 yang tidak mau memilih dGPU:

```sh
VK_DRIVER_FILES=/usr/share/vulkan/icd.d/nvidia_icd.json prime-run %command%
```

- Verifikasi beban GPU: `nvidia-smi dmon` atau `nvtop`.
- Jangan pakai `__NV_PRIME_RENDER_OFFLOAD` manual kecuali `prime-run` tidak tersedia.

## Power dan thermal (Intel)

CPU ini Intel, jadi tweak AMD (`amd_pstate`, X3D) tidak berlaku.

```sh
# Thermal daemon (Intel)
sudo pacman -S thermald
sudo systemctl enable --now thermald.service
systemctl status thermald.service
```

Power profile:

```sh
powerprofilesctl get
powerprofilesctl set balanced      # default
powerprofilesctl set performance   # gaming / kompilasi
powerprofilesctl set power-saver   # baterai
```

RCU lazy (hemat daya idle, cocok laptop):

1. Edit `/etc/default/limine`; tambahkan parameter ke baris `KERNEL_CMDLINE[default]` yang sudah ada, atau tambahkan baris append berikut (jangan menyalin ulang `root=UUID`):
   ```
   KERNEL_CMDLINE[default]+=" rcutree.enable_rcu_lazy=1"
   ```
2. Regenerasi: `sudo limine-mkinitcpio`.
3. Verifikasi: `cat /proc/cmdline`.

Swap:

- Default CachyOS memakai zram (15 GB di mesin ini). Tidak perlu swap file.
- Jika ingin zswap, ikuti bagian "Switching from ZRam to Zswap" di wiki general_system_tweaks; jangan campur zram dan zswap.

I/O scheduler NVMe:

```sh
cat /sys/block/nvme0n1/queue/scheduler
```

Installer 26.04+ default `kyber`. Jika hasilnya `[none]`, biarkan atau ubah lewat udev rule di `/etc/udev/rules.d/60-ioschedulers.rules` (lihat wiki general_system_tweaks). Jangan edit file di `/usr/lib/udev/`.

## Storage, subvolume, snapshot

Layout default CachyOS: `@`, `@home`, `@root`, `@srv`, `@cache`, `@tmp`, `@log`. Cek:

```sh
sudo btrfs subvolume list /
findmnt -no SOURCE,FSTYPE,OPTIONS /
```

- Default installer memakai `compress=zstd` (wiki menyebut level 3). Mesin ini sekarang masih `zstd:1`; setelah reinstall cek lagi, tidak perlu memaksa ubah.
- `snap-pac` membuat snapshot otomatis sebelum/sesudah transaksi pacman.
- Batasi retensi (sekarang `2-50`; wiki menyarankan 10):

```sh
sudo snapper -c root set-config NUMBER_LIMIT=10 NUMBER_LIMIT_IMPORTANT=10
sudo systemctl enable --now snapper-cleanup.timer
```

- Limine menampilkan snapshot di menu boot. Batasi entri:

```sh
sudo cp /etc/limine-snapper-sync.conf /etc/limine-snapper-sync.conf.orig
sudoedit /etc/limine-snapper-sync.conf
# MAX_SNAPSHOT_ENTRIES=10
# SNAPSHOT_FORMAT_CHOICE=8
```

- Setelah menghapus snapshot atau mengubah config Limine: `sudo limine-mkinitcpio`.
- Rollback dari menu Limine: Snapshots -> pilih snapshot + kernel -> Restore now.
- Snapshot bukan backup. Simpan salinan data penting di disk eksternal.

## Recovery tanpa USB

```sh
sudo pacman -S cachyos-recovery
```

- Paket ini butuh root Btrfs pada subvolume `@`, Snapper, dan mkinitcpio; semuanya sudah default.
- Mesin ini UEFI; jangan pasang `cachyos-recovery-legacy`.
- Jika Secure Boot aktif: `sudo sbctl verify | grep cachyos-recovery`.
- `cachy-chroot` dari ISO tetap penting; simpan ISO di USB.
- Ganti password LUKS/keyboard: recovery memakai layout US.

## Secure Boot (opsional, tapi mesin ini sudah memakainya)

Saat install: Secure Boot harus OFF. Setelah install:

1. Jika memakai key lama: restore `/var/lib/sbctl` dari backup, lalu langsung signing. Jika membuat key baru: firmware harus Setup Mode, lalu:
   ```sh
   sudo sbctl create-keys
   sudo sbctl enroll-keys --microsoft
   ```
   Di ASUS/Gigabyte jangan tambahkan `--firmware-builtin`; bisa memicu "Secure Boot Violation".
2. Limine (bukan systemd-boot):
   ```
   ENABLE_ENROLL_LIMINE_CONFIG=yes
   ```
   di `/etc/default/limine`, lalu:
   ```sh
   sudo limine-enroll-config
   sudo limine-update
   sudo sbctl verify
   ```
- Limine >= 11.2.0 mewajibkan checksum BLAKE2B config ter-enroll; mesin ini Limine 12.11.3.
- `sbctl-batch-sign` tidak kompatibel dengan Limine; jangan dipakai.
- Jangan sign `vmlinuz-linux-cachyos-eac` atau binary CachyOS EAC jika memakai EAC.
- ASUS: `OS Type = Windows UEFI Mode`, `Secure Boot Mode = Custom`.
- Perubahan key Secure Boot mengubah TPM measurement; siapkan recovery key BitLocker/LUKS.

## sched-ext (opsional)

Saat ini `scx_loader` dan `scx.service` sama-sama disabled. Default kernel memakai EEVDF.

- Uji manual dulu:
  ```sh
  sudo scx_lavd --autopower
  # Ctrl+C untuk kembali ke scheduler default
  ```
- Alternatif: `scx_bpfland`, `scx_flash`.
- GUI termudah: `scx-manager` (sudah terpasang).
- Jika cocok, aktifkan loader:
  ```sh
  sudo mkdir -p /etc/scx_loader
  sudo cp /usr/share/scx_loader/config.toml /etc/scx_loader/config.toml
  sudoedit /etc/scx_loader/config.toml
  sudo systemctl enable --now scx_loader.service
  ```
- Jangan jalankan `scx.service` bersama `scx_loader.service`; loader akan diam saja.
- `power-profiles-daemon` CachyOS memetakan profile ke mode sched-ext; `game-performance` memicu mode Gaming.
- Jika ragu, biarkan default EEVDF.

## Audio, Wi-Fi, Bluetooth

Audio (opsional, kualitas speaker laptop):

```sh
sudo pacman -S easyeffects lsp-plugins-lv2 zam-plugins calf mda.lv2
```

Gunakan Convolver + Limiter; cek `wpctl status` dan `pactl info` untuk PipeWire.

Wi-Fi RTL8852BE:

```sh
ip a
rfkill list
dmesg | grep -iE 'rtw89|firmware' | tail -20
```

Firmware ada di `linux-firmware-realtek`. Jika Wi-Fi putus saat idle, cek log `journalctl -u NetworkManager`.

Bluetooth: terdeteksi `IMC Networks Bluetooth Radio` (USB `13d3:3571`); cek `bluetoothctl show`. Tidak ada tweak khusus di wiki.

## Gaming (opsional)

```sh
sudo pacman -S cachyos-gaming-meta cachyos-gaming-applications
sudo pacman -S proton-cachyos-slr
```

- Steam launch options: `prime-run game-performance %command%`.
- Jangan gabungkan `gamemode` dan `ananicy-cpp` (konflik niceness).
- Jangan taruh game Proton di NTFS.
- Anti-cheat EAC: lihat bagian EAC Linux v2; butuh IOMMU + TPM measured boot.
- `game-performance` mungkin tidak memberi manfaat di CPU lama; uji sendiri sebelum dipakai permanen.

## Browser hardware decode (opsional)

Paket yang relevan sudah ada: `intel-media-driver`, `libva-nvidia-driver`, `vpl-gpu-rt`. Pasang tool verifikasi:

```sh
sudo pacman -S libva-utils intel-gpu-tools
vainfo
```

- Chrome/Brave: cek `chrome://gpu`; wiki tidak menyediakan profil khusus Intel, jadi jangan salin flag AMD/NVIDIA mentah-mentah.
- Verifikasi runtime lewat DevTools -> Media -> Video Decoder (`Hardware decoder: true`) atau `sudo intel_gpu_top` (iGPU) / `nvidia-smi dmon` (dGPU).
- Di Wayland, flag `--ozone-platform=wayland` hanya jika browser bermasalah.

## EAC Linux v2 (hanya jika main game anti-cheat)

Prasyarat mesin ini:

- TPM 2.0: ada.
- IOMMU: belum aktif. Aktifkan VT-d/IOMMU di BIOS ASUS.
- Secure Boot: harus aktif dengan CachyOS EAC CA.
- Boot manager: systemd-boot paling mudah; Limine tidak mengukur TPM.

Jika EAC penting, pertimbangkan memilih systemd-boot saat install. Jika tetap Limine, gunakan `eac-setup` dan boot lewat entry CachyOS-signed systemd-boot (BootNext), bukan dari menu Limine langsung. Jangan sign binary EAC dengan key sendiri. Jika tidak main game EAC, lewati bagian ini.

## Maintenance

- Update rutin: `sudo pacman -Syu`; GUI aman: Shelly. Hindari Pamac/Discover/GNOME Software untuk paket sistem.
- `sudo ufw status verbose` (UFW aktif default).
- `sudo cachyos-bugreport.sh` jika ada masalah; log di-redact.
- `sudo journalctl -b -p err` setelah boot pertama.
- Jangan edit file di `/usr/lib`; override di `/etc`.
- AUR: review PKGBUILD, checksum, dan `.install`; jangan pakai `--skipinteg`.

## Verifikasi akhir

```sh
uname -r
/lib/ld-linux-x86-64.so.2 --help | grep supported   # harus v3, bukan v4
grep -E '^\[cachyos' /etc/pacman.conf               # hanya v3
nvidia-smi
prime-run glxinfo -B | grep 'OpenGL renderer'
cat /proc/cmdline                                   # ada rcutree.enable_rcu_lazy=1
systemctl status thermald --no-pager
powerprofilesctl get
cat /sys/block/nvme0n1/queue/scheduler
sudo snapper list
sudo ufw status verbose
sudo sbctl status                                   # jika Secure Boot
ip a; rfkill list
```

Uji juga suspend/resume, tutup-tutup lid, audio speaker/headphone, dan Wi-Fi setelah resume.

## Jangan lakukan

- Jangan aktifkan repo v4/znver4 di CPU ini.
- Jangan ganti ke driver NVIDIA closed tanpa alasan; default Blackwell adalah `nvidia-open`.
- Jangan jalankan `scx.service` bersama `scx_loader.service`.
- Jangan pakai `--firmware-builtin` saat enroll key di ASUS.
- Jangan sign binary EAC dengan key sendiri.
- Jangan andalkan snapshot sebagai backup.
- Jangan pakai `fstab` untuk drive tambahan jika systemd `.mount` bisa; fstab salah bisa membuat sistem tidak boot.
- Jangan aktifkan TRIM LUKS tanpa memahami trade-off privasi.
- Jangan menyalin flag Chrome dari profil AMD/NVIDIA ke iGPU Intel tanpa verifikasi.

## Sumber wiki

- installation/installation_prepare, installation/installation_on_root, installation/filesystem, installation/boot_managers
- configuration/post_install_setup, configuration/boot_manager_configuration, configuration/btrfs_snapshots, configuration/dual_gpu, configuration/general_system_tweaks, configuration/secure_boot_setup, configuration/gaming, configuration/sched-ext, configuration/easy_anti_cheat
- features/chwd/chwd, features/kernel, features/cachyos_recovery, features/cachy_chroot
- cachyos_basic/faq, cachyos_basic/changelogs/gui_installer