<div align="center">

# 🧹 hp-clean

**Otomasi bersih-bersih file, foto, dan video HP Android lewat Termux — aman (karantina dulu), zero-dependency, dan dilengkapi Web Gallery + Deteksi Foto Mirip & Blur.**

*Safe Android storage cleaner & visual photo/video organizer for Termux (pure Python stdlib, quarantine-first with 100% restore).*

[![Version](https://img.shields.io/badge/version-v1.3.1-4f8cff?style=flat-square)](https://github.com/Rvaldi21/hp-clean/releases)
[![Python](https://img.shields.io/badge/Python-3.8%2B-3776ab?style=flat-square&logo=python&logoColor=white)](https://www.python.org/)
[![Dependencies](https://img.shields.io/badge/dependencies-zero-34c77b?style=flat-square)](#kenapa-pakai-hp-clean)
[![Platform](https://img.shields.io/badge/platform-Android%20%2F%20Termux-2ea44f?style=flat-square&logo=android&logoColor=white)](https://termux.dev/)
[![License](https://img.shields.io/badge/license-MIT-f5b041?style=flat-square)](LICENSE)

<br>

<img src="docs/preview-web.svg" alt="hp-clean Mobile Web Gallery Preview" width="840">

<br>

<img src="docs/preview-cli.svg" alt="hp-clean Termux CLI Preview" width="840">

</div>

---

## Kenapa pakai `hp-clean`?

Capek harus pilih foto, screenshot, atau file sampah satu per satu di HP, tapi takut salah hapus? `hp-clean` dibuat khusus untuk itu:

- **🛡 Anti Salah Hapus (Karantina Dulu)**: File yang dipilih **tidak langsung dihapus permanen**, melainkan dipindahkan ke `/storage/emulated/0/_ReviewHapus` beserta manifest lokasi aslinya (`_manifest.json`). Bisa dicek ulang di Galeri HP dan **100% dikembalikan** (`hp-clean restore --all`) kalau berubah pikiran.
- **🌐 Web Gallery Lokal Super Ringan & Responsif (`hp-clean web --open`)**: Navigasi **Sidebar Drawer** (tanpa geser tab!), layout mobile 3 kolom ala Galeri HP, ekstraksi **EXIF thumbnail instan** (hingga **1000× lebih ringan** dari foto asli), **Pilih langsung dari Lightbox**, filter nama file, & pindah ke karantina sekali tap.
- **📲 Pengelola Aplikasi Terpasang & 1-Tap Uninstall**: Membaca semua aplikasi terpasang di HP tanpa root (`cmd package`), menampilkan **total ukuran APK + lib**, menandai aplikasi yang **lama tidak update / jarang dipakai** (otomatis baca riwayat terakhir dibuka jika Shizuku/ADB aktif), serta tombol **Info/Cache** & **Uninstall** langsung lewat dialog resmi Android.
- **✨ Deteksi Foto Mirip (dHash) & Foto Blur / Gelap**: Di tab **Mirip & Blur**, browser HP otomatis menganalisis foto menggunakan perceptual **dHash 64-bit** + skor ketajaman **Laplacian** lewat `<canvas>` lokal (hardware-accelerated, **tanpa install library & tanpa upload!**). Otomatis menandai foto paling tajam sebagai **TERBAIK** dan mengumpulkan foto mirip, blur, atau kepencet gelap di saku.
- **👯 Deteksi Duplikat 3-Tahap yang Cepat**: Cek ukuran file → hash parsial multi-segmen → hash penuh SHA-256. Otomatis memprioritaskan file asli di folder utama (mis. `DCIM/Camera`) untuk dipertahankan.
- **🗑 Audit Penyimpanan & Pembersih Sampah Mendalam**: Temukan folder paling boros, screenshot lama, file berukuran besar, **`.temp`/`.tmp` tersembunyi** (termasuk `WhatsApp/.Shared`), **`.trashed-*`** (sampah galeri tersembunyi), **`.thumbnails`**, cache tersembunyi WhatsApp (`.Statuses`/`.Links`), installer APK, media *WhatsApp Sent*, arsip lama (`.zip`/`.rar`/`.7z`/`.iso`), dan file kosong 0-byte.
- **⚡ Zero Dependencies & 100% Privat**: 100% Python standard library — tidak perlu `pip install` apa pun, berjalan offline di HP sendiri, dan Web UI hanya bind ke `127.0.0.1` dengan token CSRF per sesi.

---

## ⚡ Install Cepat (Termux)

### Opsi 1 — One-Liner (Paling Cepat)

```bash
pkg update && pkg install -y python curl
termux-setup-storage
curl -fsSL https://raw.githubusercontent.com/Rvaldi21/hp-clean/main/install.sh | bash
```

### Opsi 2 — Via `git clone`

```bash
pkg update && pkg install -y python git
termux-setup-storage
git clone https://github.com/Rvaldi21/hp-clean.git
cd hp-clean && ./install.sh
```

> Setelah terpasang, `hp-clean` bisa langsung dijalankan dari folder mana saja di Termux.

---

## Cara Pakai

### 1. Mode Web Gallery di Browser HP (Paling Enak)

```bash
hp-clean web --open
```

Atau jalankan `hp-clean web` lalu buka `http://127.0.0.1:8765` di browser HP.
Tersedia 9 menu di Sidebar Drawer:
- **Ringkasan** — pemakaian memori internal, folder terbesar, & rincian kategori
- **📲 Aplikasi** — daftar aplikasi terpasang, ukuran APK+lib, kandidat jarang dipakai/lama update, tombol Info/Cache & 1-Tap Uninstall
- **Duplikat** — grup file/foto identik (pilih semua duplikat sekali klik)
- **✨ Mirip & Blur** — deteksi visual foto mirip/burst (dHash) & foto blur/gelap langsung di browser HP
- **Screenshot** — filter screenshot lama berdasarkan umur hari
- **File Besar** — cari file >= ukuran MB tertentu
- **Sampah** — `.trashed-*`, `.thumbnails`, `.temp`/`.tmp` tersembunyi, cache WA (`.Statuses`/`.Links`), APK, WhatsApp Sent, arsip lama, & 0-byte
- **Galeri Folder** — jelajahi, cari nama file, & sortir foto/video per folder secara visual
- **Karantina** — review isi `_ReviewHapus`, pulihkan satu per satu / semua, atau kosongkan permanen

### 2. Mode Menu Interaktif Termux

```bash
hp-clean
```

### 3. Perintah Cepat CLI

| Perintah | Fungsi |
|---|---|
| `hp-clean audit` | Ringkasan penyimpanan, folder terbesar, & breakdown kategori |
| `hp-clean apps` | Lihat aplikasi terpasang, cek yang besar/lama update (`--sort oldest`, `--stale 90`, `--uninstall <pkg>`) |
| `hp-clean dupes` | Cari file & foto duplikat (`--media` khusus foto/video, `--quarantine` untuk pindahkan) |
| `hp-clean similar` | Cari foto mirip / burst shot (`--seconds 5`; otomatis pakai dHash & deteksi blur jika Pillow terpasang) |
| `hp-clean screenshots --days 30` | Cari screenshot lebih tua dari 30 hari (`--quarantine` untuk pindahkan) |
| `hp-clean large --min-mb 100 -i` | Cari file >= 100 MB & pilih nomornya secara interaktif |
| `hp-clean junk` | Cari APK, WhatsApp Sent, arsip > 60 hari, file temp & 0-byte (`--quarantine` untuk pilih kategori) |
| `hp-clean web --open` | Jalankan server Web Gallery lokal & buka di browser HP |
| `hp-clean quarantine` | Lihat isi folder karantina `_ReviewHapus` |
| `hp-clean restore --all` | Kembalikan semua file di karantina ke lokasi asalnya |
| `hp-clean empty` | Hapus permanen isi karantina (wajib ketik `HAPUS`) |
| `hp-clean --version` | Lihat versi `hp-clean` yang terpasang |

Semua perintah scan (`audit`, `dupes`, `similar`, `screenshots`, `large`, `junk`) mendukung opsi `--path <folder>` untuk memindai folder tertentu saja.

---

## Cara Kerja Karantina Aman

1. Saat kamu memilih file untuk dibersihkan, `hp-clean` memindahkannya ke `/storage/emulated/0/_ReviewHapus/<kategori>/` dan mencatat path aslinya di `/storage/emulated/0/_ReviewHapus/_manifest.json`.
2. Kamu bisa cek ulang isi `_ReviewHapus` di Galeri HP atau tab **Karantina** di Web UI.
3. Jika ada file yang ternyata masih penting, jalankan `hp-clean restore --all` (atau pulihkan per file lewat Web UI) — file akan kembali ke folder aslinya.
4. Jika sudah yakin 100%, kosongkan permanen lewat `hp-clean empty` (harus mengetik `HAPUS`) atau tombol hapus di tab **Karantina**.

---

## Keamanan & Privasi

- Berjalan **100% offline** di perangkat sendiri (tidak ada upload foto ke server mana pun).
- Web server hanya bind ke loopback `127.0.0.1` (tidak terekspos ke jaringan Wi-Fi).
- Semua endpoint aksi (`POST`) dilindungi header token `X-Token` acak per sesi.
- Endpoint preview file memvalidasi `realpath` agar tetap di dalam `/storage/emulated/0`.
- Tidak pernah menyentuh folder sistem (`Android/data`, `Android/obb`, `.thumbnails`, dll.).

---

## Lisensi

[MIT License](LICENSE) — © 2026 [Rvaldi21](https://github.com/Rvaldi21)
