#!/data/data/com.termux/files/usr/bin/bash
# MEMEKZ STYLE - one-command Termux installer (no git clone / full repository download)
set -Eeuo pipefail

REPO="MRxTools87/Style"
BRANCH="Style-v.1"
RAW="https://raw.githubusercontent.com/${REPO}/${BRANCH}"

FISH_CONF="$HOME/.config/fish/conf.d/memekz.fish"
STARSHIP_CONF="$HOME/.config/starship.toml"
STARSHIP_INIT="$HOME/.config/fish/conf.d/starship-init.fish"
STYLE_BIN="${PREFIX:-/data/data/com.termux/files/usr}/bin/style"

NO_AUTOSTART=0
NO_PACKAGES=0
for arg in "$@"; do
  case "$arg" in
    --no-autostart) NO_AUTOSTART=1 ;;
    --no-packages) NO_PACKAGES=1 ;;
    -h|--help)
      cat <<'HELP'
MEMEKZ STYLE - all-in-one Termux installer

Usage:
  bash all-in.sh [options]

Options:
  --no-autostart  Jangan ubah ~/.bashrc untuk menjalankan Fish otomatis.
  --no-packages   Lewati instalasi paket Termux (pastikan fish, starship,
                  curl, bash, coreutils, dan findutils sudah tersedia).
  -h, --help      Tampilkan bantuan.

Instalasi mengambil hanya 3 file yang diperlukan dari GitHub:
config/introvert.fish, config/starship.toml, dan
scripts/style-control.sh. Tidak melakukan git clone atau mengunduh
seluruh isi repository.
HELP
      exit 0 ;;
    *) echo "[ERROR] Opsi tidak dikenal: $arg" >&2; exit 2 ;;
  esac
done

if [[ -z "${PREFIX:-}" || "$PREFIX" != *com.termux* ]]; then
  echo "[ERROR] Installer ini khusus Termux Android." >&2
  exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "[INFO] curl belum ada; memasang curl..."
  pkg install curl -y
fi

if (( NO_PACKAGES == 0 )); then
  echo "[1/5] Memasang dependensi Termux..."
  pkg install fish starship curl bash coreutils findutils -y
else
  echo "[1/5] Lewati paket (--no-packages)."
fi

for cmd in curl bash install; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "[ERROR] Perintah wajib tidak tersedia: $cmd" >&2; exit 1; }
done

TMP="$(mktemp -d "${TMPDIR:-$PREFIX/tmp}/memekz-allin.XXXXXX")"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT INT TERM

fetch() {
  local path="$1" output="$2"
  echo "  - Mengambil $path"
  curl --fail --location --silent --show-error \
    --retry 2 --connect-timeout 20 "$RAW/$path" -o "$output"
  [[ -s "$output" ]] || { echo "[ERROR] File kosong: $path" >&2; exit 1; }
}

echo "[2/5] Mengunduh komponen yang diperlukan saja..."
fetch "config/introvert.fish" "$TMP/memekz.fish"
fetch "config/starship.toml" "$TMP/starship.toml"
fetch "scripts/style-control.sh" "$TMP/style-control.sh"

bash -n "$TMP/style-control.sh" || { echo "[ERROR] Validasi script Style Control gagal." >&2; exit 1; }
if command -v fish >/dev/null 2>&1; then
  fish -n "$TMP/memekz.fish" || { echo "[ERROR] Validasi konfigurasi Fish gagal." >&2; exit 1; }
fi

FISH_DIR="$HOME/.config/fish/conf.d"
mkdir -p "$FISH_DIR" "$HOME/.config" "$PREFIX/bin"
BACKUP_DIR="$HOME/.config/memekz-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

backup_file() {
  local source="$1" target="$2"
  if [[ -f "$source" ]]; then
    cp -p "$source" "$target"
  fi
}

echo "[3/5] Membuat backup konfigurasi yang akan diganti..."
backup_file "$FISH_CONF" "$BACKUP_DIR/memekz.fish"
backup_file "$STARSHIP_CONF" "$BACKUP_DIR/starship.toml"
backup_file "$STARSHIP_INIT" "$BACKUP_DIR/starship-init.fish"
backup_file "$HOME/.bashrc" "$BACKUP_DIR/bashrc"

# Install atomically where possible, preserving existing user files in backup.
install -m 644 "$TMP/memekz.fish" "$FISH_CONF"
install -m 644 "$TMP/starship.toml" "$STARSHIP_CONF"
install -m 755 "$TMP/style-control.sh" "$STYLE_BIN"

cat > "$STARSHIP_INIT" <<'FISH'
if status is-interactive
    starship init fish | source
end
FISH
chmod 644 "$STARSHIP_INIT"

echo "[4/5] Mengatur shell..."
if (( NO_AUTOSTART == 0 )); then
  BASHRC="$HOME/.bashrc"
  touch "$BASHRC"
  if ! grep -qF '# MEMEKZ: start Fish automatically' "$BASHRC"; then
    cat >> "$BASHRC" <<'BASHRC'

# MEMEKZ: start Fish automatically
if [ -x "$PREFIX/bin/fish" ] && [ -z "${FISH_VERSION:-}" ] && [ -t 0 ]; then
  exec fish
fi
BASHRC
  fi
else
  echo "  Autostart Fish tidak diubah."
fi

# Save a simple install marker for diagnostics/uninstall.
mkdir -p "$HOME/.config/memekz"
printf 'repo=%s\nbranch=%s\ninstalled_at=%s\n' \
  "$REPO" "$BRANCH" "$(date -Iseconds 2>/dev/null || date)" \
  > "$HOME/.config/memekz/install-info"
chmod 600 "$HOME/.config/memekz/install-info"

echo "[5/5] Selesai."
echo
printf '\033[1;32m[OK] MEMEKZ STYLE berhasil dipasang.\033[0m\n'
echo "Backup konfigurasi: $BACKUP_DIR"
echo "Panel pengaturan: style"
echo "Fitur: Color Scheme, Custom HEX, Font Style, Backup/Restore."
echo "Mulai Fish sekarang: exec fish  (atau tutup dan buka ulang Termux)"
echo
