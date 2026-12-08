# hp-clean

**Otomasi bersih-bersih file, foto, dan video HP Android lewat Termux — aman, cepat, zero-dependency, dan dilengkapi Web Gallery lokal.**

> Safe Android storage cleaner & visual photo/video organizer for Termux (pure Python standard library, quarantine-first with 100% restore).

---

## Kenapa pakai `hp-clean`?

Capek harus pilih foto, screenshot, atau file sampah satu per satu di HP, tapi takut salah hapus? `hp-clean` dibuat khusus untuk itu:

- **Anti Salah Hapus (Karantina Dulu)**: File yang dipilih **tidak langsung dihapus permanen**, melainkan dipindahkan ke `/storage/emulated/0/_ReviewHapus` beserta manifest lokasi aslinya (`_manifest.json`). Bisa dilihat ulang di Galeri HP dan **100% dikembalikan** (`hp-clean restore --all`) kalau berubah pikiran.
- **Web Gallery Lokal di Browser HP (`hp-clean web --open`)**: Preview foto & video langsung di browser HP (`http://127.0.0.1:8765`), lengkap dengan tombol *Pilih Semua*, filter folder/kategori, dan tombol pindah ke karantina sekali tap.
- **Deteksi Duplikat 3-Tahap yang Cepat**: Cek ukuran file → hash parsial multi-segmen → hash penuh SHA-256. Otomatis memprioritaskan file asli di folder utama (mis. `DCIM/Camera`) untuk dipertahankan.
- **Audit Penyimpanan & Deteksi Sampah**: Temukan folder paling boros, screenshot lama, file berukuran besar, installer APK, media *WhatsApp Sent*, arsip lama (`.zip`/`.rar`/`.7z`/`.iso`), file temp, dan file kosong 0-byte.
- **Zero Dependencies**: 100% Python standard library — cukup `python3`, tidak perlu `pip install` apa pun.
- **100% Lokal & Privat**: Tidak ada upload ke cloud atau koneksi keluar. Web UI hanya bind ke `127.0.0.1` dengan token CSRF per sesi dan proteksi *path traversal*.

---

## Syarat

- Android + [Termux](https://termux.dev/)
- Python 3 (`pkg install python`)
- Akses penyimpanan Termux (`termux-setup-storage`)

---

## Cara Install (Termux)

```bash
pkg update && pkg install -y python git
termux-setup-storage

git clone https://github.com/Rvaldi21/hp-clean.git
cd hp-clean
chmod +x install.sh
./install.sh
```

> Setelah terpasang, `hp-clean` bisa langsung dijalankan dari folder mana saja.

---

## Cara Pakai

### 1. Mode Web Gallery di Browser HP (Paling Enak)

```bash
hp-clean web --open
```

Atau jalankan `hp-clean web` lalu buka `http://127.0.0.1:8765` di browser HP.
Di dalamnya tersedia tab:
- **Ringkasan** — pemakaian memori internal, folder terbesar, & rincian kategori
- **Duplikat** — grup file/foto identik (pilih semua duplikat sekali klik)
- **Screenshot** — filter screenshot lama berdasarkan umur hari
- **File Besar** — cari file >= ukuran MB tertentu
- **Sampah** — APK, WhatsApp Sent, arsip lama, file sementara, & 0-byte
- **Galeri Folder** — jelajahi & sortir foto/video per folder secara visual
- **Karantina** — review isi `_ReviewHapus`, pulihkan, atau kosongkan permanen

### 2. Mode Menu Interaktif Termux

```bash
hp-clean
```

### 3. Perintah Cepat CLI

| Perintah | Fungsi |
|---|---|
| `hp-clean audit` | Ringkasan penyimpanan, folder terbesar, & breakdown kategori |
| `hp-clean dupes` | Cari file & foto duplikat (`--media` khusus foto/video, `--quarantine` untuk pindahkan) |
| `hp-clean screenshots --days 30` | Cari screenshot lebih tua dari 30 hari (`--quarantine` untuk pindahkan) |
| `hp-clean large --min-mb 100 -i` | Cari file >= 100 MB & pilih nomornya secara interaktif |
| `hp-clean junk` | Cari APK, WhatsApp Sent, arsip > 60 hari, file temp & 0-byte (`--quarantine` untuk pilih kategori) |
| `hp-clean web --open` | Jalankan server Web Gallery lokal & buka di browser HP |
| `hp-clean quarantine` | Lihat isi folder karantina `_ReviewHapus` |
| `hp-clean restore --all` | Kembalikan semua file di karantina ke lokasi asalnya |
| `hp-clean empty` | Hapus permanen isi karantina (wajib ketik `HAPUS`) |

Semua perintah scan (`audit`, `dupes`, `screenshots`, `large`, `junk`) juga mendukung opsi `--path <folder>` untuk memindai folder tertentu saja.

---

## Cara Kerja Karantina Aman

1. Saat kamu memindahkan file ke karantina, `hp-clean` memindahkannya ke `/storage/emulated/0/_ReviewHapus/<kategori>/` dan mencatat path aslinya di `/storage/emulated/0/_ReviewHapus/_manifest.json`.
2. Kamu bisa buka folder `_ReviewHapus` di Galeri HP atau lewat tab **Karantina** di Web UI.
3. Jika ada file yang ternyata masih penting, jalankan `hp-clean restore --all` (atau pulihkan per file/kategori lewat Web UI) — file akan kembali ke folder aslinya.
4. Jika sudah yakin 100%, kosongkan permanen lewat `hp-clean empty` (harus mengetik `HAPUS`) atau dari tab **Karantina**.

---

## Keamanan & Privasi

- Berjalan **100% offline** di perangkat sendiri.
- Web server hanya mendengarkan di loopback `127.0.0.1` (tidak terekspos ke jaringan Wi-Fi).
- Endpoint aksi mutasi (`POST`) dilindungi header token `X-Token` acak per sesi.
- Endpoint preview file memvalidasi `realpath` agar tetap di dalam `/storage/emulated/0`.
- Tidak pernah menyentuh folder sistem (`Android/data`, `Android/obb`, `.thumbnails`, dll.).

---

## Lisensi

[MIT License](LICENSE)
