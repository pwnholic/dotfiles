# CachyOS Pre-Install Checklist

Sumber: https://wiki.cachyos.org/ (navigation, download, installation_prepare, boot_managers, filesystem, desktop_environments, installation_on_root, secure_boot_setup, easy_anti_cheat)

## 1. Hardware saat ini (target reinstall)

| Komponen | Detail |
| --- | --- |
| Laptop | ASUS (subsystem ASUSTeK 13d4) |
| CPU | Intel Core 5 210H (Raptor Lake, 8C/12T, hybrid P+E) |
| Microarch | **x86-64-v3 saja** (tanpa AVX-512; `/lib/ld-linux-x86-64.so.2 --help` -> v2/v3) - jangan pilih repo v4/znver4 |
| RAM | 15 GiB |
| GPU | Intel Raptor Lake-P iGPU (i915/xe) + NVIDIA GB207M RTX 5050 Max-Q (driver `nvidia`, open modules) |
| WiFi | Realtek RTL8852BE (RTL8852BE PCIe 802.11ax) |
| Storage | NVMe WD PC SN5000S 512G: `nvme0n1p1` 4G vfat `/boot`, `nvme0n1p2` 472.9G btrfs `/` (+subvol) |
| Firmware | UEFI, Secure Boot enabled (user), TPM2 yes, VT-x yes |
| Bootloader | Limine 12.12.0 + `limine-mkinitcpio-hook` + `limine-snapper-sync` |
| Kernel | `linux-cachyos` (7.4) + `linux-cachyos-lts` (6.18), keduanya `-nvidia-open` |
| Swap | zram 15.2G (zram-generator), tanpa partisi swap |
| Session | Wayland: umbriel-git compositor + noctalia shell + noctalia-greeter |
| Shell/terminal | fish, kitty |
| Repo pacman | cachyos-v3, cachyos-core-v3, cachyos-extra-v3, cachyos, core, extra, multilib |

Catatan: fstab saat ini memakai `compress=zstd:1` (wiki menyebut default CachyOS `zstd:3`).

## 2. Keputusan instalasi (samakan dengan setup sekarang)

- [ ] Boot manager: **Limine** (UEFI; mendukung snapshot Btrfs via `limine-snapper-sync`, TPM measured boot)
- [ ] Filesystem: **Btrfs** (default & rekomendasi CachyOS), subvolume CachyOS: `@`, `@home`, `@root`, `@srv`, `@cache`, `@tmp`, `@log`
- [ ] Partisi: `/boot` FAT32 >= 4096 MiB (flag `boot`) + root Btrfs sisa disk (>= 20000 MiB)
- [ ] Desktop: satu saja (sekarang: compositor Umbriel + Noctalia; installernya punya Hyprland/Noctalia, Niri, KDE dll - pilih sesuai selera, jangan lebih dari satu)
- [ ] Kernel: `linux-cachyos` default; tambah LTS nanti kalau perlu
- [ ] Secure Boot: mudah direncanakan dimatikan dulu saat install, di-setup ulang dengan `sbctl` setelah boot pertama
- [ ] Jika mau main game Easy Anti-Cheat: siapkan TPM 2.0 + IOMMU/VT-d aktif di BIOS; EAC butuh kernel `linux-cachyos-eac` dan systemd-boot CachyOS-signed (Limine tetap jadi boot default)

## 3. Download & verifikasi ISO

- [ ] Ambil dari sumber resmi: https://cachyos.org/download , SourceForge, atau https://mirror.cachyos.org/ISO/
- [ ] Versi ISO di wiki (26 Dec 2026): `261123`, SHA256 `bb9d4c4091ef6445e78f1a67052d9d3f22bdff2608f3b2e226bac99bb0b708ec`
- [ ] Verifikasi hash:
  ```sh
  cd ~/Downloads
  sha256sum -c cachyos-desktop-linux-261123.iso.sha256   # harus OK
  ```
- [ ] Verifikasi GPG:
  ```sh
  gpg --keyserver hkps://keys.openpgp.org --recv-key F3B607488DB35A47
  gpg --verify cachyos-desktop-linux-261123.iso.sig cachyos-desktop-linux-261123.iso
  ```
  Harus `Good signature` dari `CachyOS` fingerprint `882D CFE4 8E20 51D4 8E25 62AB F3B6 0748 8DB3 5A47`. Jika tidak, jangan pakai ISO.

## 4. USB bootable (min 8 GB)

- [ ] Pilih salah satu: balenaEtcher, Fedora Media Writer, Rufus (Windows), Ventoy, atau CLI:
  ```sh
  sudo fdisk -l    # cari device USB, HATI-HATI jangan salah disk
  sudo dd bs=4M if=cachyos-desktop-linux-261123.iso of=/dev/<usbdrive> status=progress oflag=sync
  ```
- [ ] Simpan salinan ISO di drive lain/USB untuk keperluan chroot troubleshooting

## 5. Setting BIOS/UEFI (ASUS)

- [ ] Boot mode **UEFI** (CSM off); cek nanti di live: `efibootmgr -v` tidak boleh "EFI variables are not supported"
- [ ] **Secure Boot: disabled** saat instalasi (di-enable lagi setelah setup sbctl)
- [ ] `Legacy USB Support` = Auto
- [ ] TPM 2.0 (Intel PTT) aktif - untuk Secure Boot + EAC
- [ ] VT-x (dan VT-d/IOMMU bila mau EAC) aktif
- [ ] Urutan boot: USB dulu

## 6. Backup sebelum wipe

- [ ] Commit/backup dotfiles: `~/.config` di-track sebagai whitelist di `.gitignore` (fish, kitty, noctalia, umbriel, herdr, luciole, hushmic, nvim, git, gopass config, omp, opencode, dll). Pastikan `git -C ~/.config status` bersih atau perubahan sudah di-backup.
- [ ] Backup `~/.ssh`, `~/.gnupg`/gopass store, `~/Vault`, `~/Projects`, `~/Documents`, `~/Pictures`, `~/Desktop`, `~/Downloads`, `.bashrc`, `.gitconfig`, `.local`, `~/.steam` (game/save) - sesuai kebutuhan
- [ ] Simpan daftar paket:
  ```sh
  pacman -Qqen > ~/pkg-native.txt     # paket repo
  pacman -Qqem > ~/pkg-foreign.txt    # AUR/foreign (paru)
  ```
- [ ] Catat paket AUR saat ini: `ai.storyteller.*`, `artcraft-launcher`, `clin-rs-bin`, `hushmic-bin`, `tabularis-bin`, `telegram-desktop-bin`, `umbriel-git`, `wl-screenrec`
- [ ] Simpan daftar service system/user yang enabled: `systemctl list-unit-files --state=enabled`
- [ ] (Opsional) backup kunci Secure Boot sbctl: `/var/lib/sbctl` dan `/usr/share/secureboot` (atau buat ulang setelah install)
- [ ] Catat `/etc/fstab` (UUID lama tidak dipakai lagi setelah format)
- [ ] Catat `/etc/default/limine` saat ini:
  - `ESP_PATH="/boot"`
  - `KERNEL_CMDLINE[default]="quiet nowatchdog splash rw rootflags=subvol=/@ root=UUID=..."`
  - `BOOT_ORDER="*, *lts, *fallback, Snapshots"`
  - `ENABLE_ENROLL_LIMINE_CONFIG=yes`

## 7. Langkah instalasi (ringkas)

- [ ] Boot ISO (mode UEFI). Jika hanya muncul GRUB/Limine di installer, berarti boot mode Legacy.
- [ ] Jalankan installer -> Language/Region -> Keyboard -> **Manual partitioning** (`Install alongside`/`Replace partition` tidak 100% reliable)
- [ ] Partisi:
  - `/boot`: >= 4096 MiB, FAT32, mountpoint `/boot`, flags `boot`
  - `/`: >= 20000 MiB, Btrfs (atau ext4/xfs), mountpoint `/`
- [ ] Pilih desktop environment (satu), paket, user/password
- [ ] Review summary -> Install Now
- [ ] Jika gagal: reboot dulu ke ISO sebelum retry (installer tidak unmount partisi dengan bersih)

## 8. Referensi keputusan

- Boot manager: Limine (modern, snapshot Btrfs out-of-box, UEFI+BIOS); alternatif systemd-boot (paling simpel, reliabel di MSI), GRUB (encrypted /boot), rEFInd (multi-boot GUI)
- Filesystem: Btrfs = rekomendasi; XFS/ext4 = simpel; ZFS = advanced (tidak kompatibel kernel RT)
- Repo: v3 untuk CPU ini. v4 butuh AVX-512; Intel 12th gen+ hybrid tidak bisa AVX-512 (di-fuse) walau `--help` kadang melapor v4.
