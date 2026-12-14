# Mini OS Kelompok 3 — Rancang Tugas Mandiri (RTM) SIFS124106

**Mini OS Kelompok 3** adalah distribusi sistem operasi Linux minimal berbasis arsitektur `x86_64` yang dibangun dari kode sumber (*from scratch*) menggunakan **Linux Kernel 7.4.0-rc4 (EFISTUB)** dan *root filesystem* berbasis **BusyBox**. Sistem operasi ini berjalan di atas emulator **QEMU** dengan firmware **UEFI (OVMF)** yang dilengkapi mekanisme keamanan berlapis:

* **UEFI Secure Boot** penuh dengan kunci kriptografi mandiri (`PK`, `KEK`, dan `db` berformat DER).
* **GNU GRUB 2.12 Standalone** bertanda tangan digital (`BOOTX64.EFI`).
* **Multi-Core CPU Scheduling** (`-smp 2`) dengan kontrol prioritas `nice` dan `renice`.
* **Autentikasi Multi-User** (`getty` + `/bin/login`) dengan akun terisolasi (`chmod 700`) untuk seluruh anggota kelompok.
* **Kernel Hardening** melalui parameter `sysctl` (`kptr_restrict`, `dmesg_restrict`, `tcp_syncookies`).
* **Penyimpanan Persisten** berbasis sistem berkas `ext4` (`/mnt/data`).
* **Firewall Jaringan Default-Drop** menggunakan `iptables`.

---

## Anggota Tim Pengembang (Kelompok 3)

| No | Nama Lengkap | NIM | Username OS | UID | Direktori Home |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | **I Kadek Agus Raditya Adnyana** | `2615091004` | `agus` | `1001` | `/home/agus` |
| 2 | **I Putu Djastasena Putra** | `2615091026` | `djasta` | `1002` | `/home/djasta` |
| 3 | **I Gusti Agung Ayu Karisma Dewi** | `2615091064` | `karisma` | `1003` | `/home/karisma` |
| 4 | **Ni Putu Nadila Supardan** | `2615091131` | `nadila` | `1004` | `/home/nadila` |

---

## Struktur Repositori

```text
minios-kelompok3/
├── scripts/
│   ├── init              # Skrip inisialisasi awal sistem (mount, firewall, hardening, getty)
│   ├── k3info            # Utilitas diagnostik profil sistem Mini OS Kelompok 3
│   ├── k3ps              # Utilitas pemantau proses aktif & prioritas CPU
│   └── run-os.sh         # Skrip peluncur otomatis QEMU dengan UEFI Secure Boot
├── config/
│   ├── passwd            # Daftar konfigurasi akun pengguna sistem
│   ├── group             # Konfigurasi grup pengguna & kelompok3
│   ├── sysctl.conf       # Parameter keamanan kernel (dmesg_restrict, kptr_restrict)
│   └── grub-embed.cfg    # Konfigurasi bootloader GNU GRUB 2.12 Standalone
├── screenshots/          # Dokumentasi tangkapan layar hasil pengujian sistem
└── README.md             # Dokumentasi utama proyek
```

---

## Panduan Menjalankan OS dari Paket Rilis (`MiniOS-Kelompok3-Release.zip`)

Bagi anggota kelompok atau penguji yang ingin langsung menjalankan Mini OS tanpa perlu melakukan kompilasi ulang kernel dari awal, ikuti langkah-langkah berikut:

### 1. Prasyarat Sistem (Host Linux / WSL 2)
Pastikan komputer Anda sudah terpasang paket emulator **QEMU x86_64** dan utilitas `unzip`:
```bash
sudo apt update && sudo apt install -y qemu-system-x86 unzip
```

### 2. Ekstrak Paket Rilis
Unduh berkas **`MiniOS-Kelompok3-Release.zip`** dari tautan rilis kelompok, lalu ekstrak ke direktori *native* Linux Anda:
```bash
mkdir -p ~/minios-kelompok3
unzip MiniOS-Kelompok3-Release.zip -d ~/minios-kelompok3
cd ~/minios-kelompok3
```

Pastikan berkas di dalam folder hasil ekstrak sudah lengkap:
```text
minios-kelompok3/
├── OVMF_CODE.fd          # Firmware UEFI OVMF dengan dukungan Secure Boot (SMM)
├── OVMF_VARS.fd          # NVRAM UEFI berisi kunci kriptografi PK, KEK, dan db
├── disk_data.img         # Virtual harddisk ext4 untuk penyimpanan persisten (/mnt/data)
├── esp/                  # EFI System Partition (BOOTX64.EFI, vmlinuz.efi, initramfs.cpio.gz)
└── run-os.sh             # Skrip peluncur otomatis QEMU
```

### 3. Jalankan Mini OS
Sesuaikan izin eksekusi skrip dan hak baca/tulis NVRAM lalu jalankan sistem operasi:
```bash
sed -i 's/\r$//' run-os.sh
chmod +x run-os.sh
chmod 664 OVMF_VARS.fd disk_data.img
./run-os.sh
```

### 4. Cara Keluar dari Emulator QEMU
* **Cara Aman (Disarankan):** Jalankan perintah `poweroff` di dalam shell `root` Mini OS, lalu tekan **`Ctrl + A`**, lepaskan kedua tombol, dan tekan **`X`**.
* **Cara Paksa:** Tekan **`Ctrl + A`**, lepaskan, lalu tekan **`X`** langsung dari terminal.

---

## Kredensial Login Sistem

Setelah proses *booting* selesai, layar akan menampilkan gerbang autentikasi `kelompok3-os login:`. Silakan masuk menggunakan salah satu akun berikut:

| Username | Password | Peran | Prompt Shell | Hak Akses |
| :--- | :--- | :--- | :--- | :--- |
| `root` | `admink3` | Administrator | `[kelompok3-os] ~ #` | Penuh (*firewall*, `sysctl`, `mount`, `reboot`) |
| `agus` | `agus123` | Anggota Kelompok 3 | `[kelompok3-os] ~ $` | Terbatas (`/home/agus`, `/tmp`, `/mnt/data`) |
| `djasta` | `djasta123` | Anggota Kelompok 3 | `[kelompok3-os] ~ $` | Terbatas (`/home/djasta`, `/tmp`, `/mnt/data`) |
| `karisma` | `karisma123` | Anggota Kelompok 3 | `[kelompok3-os] ~ $` | Terbatas (`/home/karisma`, `/tmp`, `/mnt/data`) |
| `nadila` | `nadila123` | Anggota Kelompok 3 | `[kelompok3-os] ~ $` | Terbatas (`/home/nadila`, `/tmp`, `/mnt/data`) |

---

## Daftar Perintah Utama di Dalam Mini OS

| Kategori | Perintah | Keterangan | Hak Akses |
| :--- | :--- | :--- | :--- |
| **Diagnostik Kustom** | `k3info` | Menampilkan ringkasan profil sistem, kernel, CPU, RAM, dan disk persisten. | Semua User |
| **Diagnostik Kustom** | `k3ps` | Menampilkan daftar proses aktif beserta nilai *niceness* dan alokasi CPU. | Semua User |
| **Penjadwalan CPU** | `top` / `ps` | Memantau penggunaan *Core 0* & *Core 1* serta proses berjalan secara *real-time*. | Semua User |
| **Penjadwalan CPU** | `nice` / `renice` | Mengatur prioritas penjadwalan CPU proses (`-20` tertinggi s/d `19` terendah). | `root` (`<0`), Semua (`>=0`) |
| **Keamanan & Boot** | `od -An -t u1 /sys/firmware/efi/efivars/SecureBoot-*` | Memverifikasi status UEFI Secure Boot di NVRAM (nilai byte akhir `1` = Aktif). | Semua User |
| **Keamanan & Boot** | `dmesg` | Membaca log pesan kernel (diblokir untuk non-root karena `dmesg_restrict=1`). | Khusus `root` |
| **Penyimpanan** | `df -h` / `cd /mnt/data` | Memeriksa dan mengakses ruang penyimpanan persisten `ext4`. | Semua User |
| **Jaringan & Firewall** | `iptables -L -v -n` | Memeriksa aturan *firewall* (*Default-Drop* pada rantai `INPUT` dan `FORWARD`). | Khusus `root` |
| **Sesi & Daya** | `su - <user>` / `exit` | Beralih akun pengguna atau keluar kembali ke layar *login*. | Semua User |
| **Sesi & Daya** | `reboot` / `poweroff` | Memulai ulang atau mematikan sistem operasi secara aman. | Khusus `root` |

---

## Tautan Proyek

* **Repositori GitHub:** [https://github.com/djasta999/minios-kelompok3](https://github.com/djasta999/minios-kelompok3)
* **Paket Rilis Biner (`MiniOS-Kelompok3-Release.zip`):** *https://drive.google.com/drive/folders/1MkQsXZcnbZbBB2NJ8lGo4i4eTzOerVLm?usp=drive_link*
