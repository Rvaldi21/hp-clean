#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_SCRIPT="${SCRIPT_DIR}/hp-clean"

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 belum terpasang."
  echo "Di Termux, jalankan: pkg install python"
  exit 1
fi

if [ -n "${PREFIX:-}" ] && [ -d "${PREFIX}/bin" ] && [ -w "${PREFIX}/bin" ]; then
  BIN_DIR="${PREFIX}/bin"
else
  BIN_DIR="${HOME}/.local/bin"
  mkdir -p "${BIN_DIR}"
fi

DEST="${BIN_DIR}/hp-clean"

if [ -f "${SRC_SCRIPT}" ]; then
  cp "${SRC_SCRIPT}" "${DEST}"
else
  echo "Error: file 'hp-clean' tidak ditemukan di ${SCRIPT_DIR}."
  echo "Clone repo dulu lalu jalankan ./install.sh dari dalam folder repo."
  exit 1
fi

chmod +x "${DEST}"

if command -v termux-fix-shebang >/dev/null 2>&1; then
  termux-fix-shebang "${DEST}"
fi

echo "Berhasil memasang hp-clean ke: ${DEST}"

if ! command -v hp-clean >/dev/null 2>&1; then
  echo ""
  echo "Catatan: ${BIN_DIR} belum ada di PATH."
  echo "Tambahkan ke ~/.bashrc:"
  echo "  export PATH=\"${BIN_DIR}:\$PATH\""
fi

if [ ! -r "/storage/emulated/0" ] && command -v termux-setup-storage >/dev/null 2>&1; then
  echo ""
  echo "Izin akses storage belum aktif. Jalankan dulu:"
  echo "  termux-setup-storage"
fi

echo ""
echo "Selesai! Jalankan:"
echo "  hp-clean web --open   # Buka Web Gallery di browser HP (paling enak)"
echo "  hp-clean              # Buka menu interaktif Termux"
echo "  hp-clean --help       # Lihat semua perintah CLI"
