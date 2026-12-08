#!/usr/bin/env bash
set -euo pipefail

RAW_URL="${HP_CLEAN_URL:-https://raw.githubusercontent.com/Rvaldi21/hp-clean/main/hp-clean}"

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 belum terpasang."
  echo "Di Termux, jalankan dulu: pkg install -y python"
  exit 1
fi

if [ -n "${PREFIX:-}" ] && [ -d "${PREFIX}/bin" ] && [ -w "${PREFIX}/bin" ]; then
  BIN_DIR="${PREFIX}/bin"
else
  BIN_DIR="${HOME}/.local/bin"
  mkdir -p "${BIN_DIR}"
fi

DEST="${BIN_DIR}/hp-clean"

# Detect local repo install vs remote curl | bash install
SCRIPT_PATH="${BASH_SOURCE[0]:-}"
LOCAL_SRC=""
if [ -n "${SCRIPT_PATH}" ] && [ -f "${SCRIPT_PATH}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${SCRIPT_PATH}")" && pwd)"
  if [ -f "${SCRIPT_DIR}/hp-clean" ]; then
    LOCAL_SRC="${SCRIPT_DIR}/hp-clean"
  fi
fi

if [ -n "${LOCAL_SRC}" ]; then
  cp "${LOCAL_SRC}" "${DEST}"
else
  echo "Mengunduh hp-clean dari GitHub..."
  TMP_FILE="$(mktemp)"
  trap 'rm -f "${TMP_FILE}"' EXIT
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "${RAW_URL}" -o "${TMP_FILE}"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "${TMP_FILE}" "${RAW_URL}"
  else
    echo "Error: butuh curl atau wget untuk install online."
    echo "Jalankan: pkg install -y curl"
    exit 1
  fi
  if ! head -n 1 "${TMP_FILE}" | grep -q "python3"; then
    echo "Error: file yang diunduh tidak valid."
    exit 1
  fi
  mv "${TMP_FILE}" "${DEST}"
fi

chmod +x "${DEST}"

if command -v termux-fix-shebang >/dev/null 2>&1; then
  termux-fix-shebang "${DEST}"
fi

VERSION="$("${DEST}" --version 2>/dev/null || echo "hp-clean")"
echo "Berhasil memasang ${VERSION} ke: ${DEST}"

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
