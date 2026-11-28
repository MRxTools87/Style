#!/data/data/com.termux/files/usr/bin/bash

set -uo pipefail

APP_NAME="MEMEKZ STYLE"
TERMUX_PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
TERMUX_DIR="$HOME/.termux"
CONFIG="$TERMUX_DIR/colors.properties"
FONT="$TERMUX_DIR/font.ttf"
BACKUP_ROOT="$TERMUX_DIR/memekz-backup"
CONFIG_DIR="$HOME/.config"
FISH_DIR="$CONFIG_DIR/fish"
FISH_CONF="$FISH_DIR/conf.d/memekz.fish"
STARSHIP_CONF="$CONFIG_DIR/starship.toml"
STARSHIP_INIT="$FISH_DIR/conf.d/starship-init.fish"
BASHRC="$HOME/.bashrc"

R='\033[31m'; G='\033[32m'; Y='\033[33m'
C='\033[36m'; P='\033[35m'; N='\033[0m'

mkdir -p "$TERMUX_DIR" "$BACKUP_ROOT"

pause() { read -r -p "Enter untuk lanjut..." _; }
msg() { printf '%b\n' "$*"; }
is_termux() {
    [[ -n "${PREFIX:-}" && "$PREFIX" == *com.termux* ]] ||
    [[ "$TERMUX_PREFIX" == *com.termux* && -d "$TERMUX_PREFIX" ]]
}
timestamp() { date '+%Y%m%d-%H%M%S'; }

backup_all() {
    local dest="$BACKUP_ROOT/backup-$(timestamp)"
    mkdir -p "$dest/termux" "$dest/config/fish/conf.d"
    [[ ! -f "$CONFIG" ]] || cp -p "$CONFIG" "$dest/termux/colors.properties"
    [[ ! -f "$FONT" ]] || cp -p "$FONT" "$dest/termux/font.ttf"
    [[ ! -f "$STARSHIP_CONF" ]] || cp -p "$STARSHIP_CONF" "$dest/config/starship.toml"
    [[ ! -f "$FISH_CONF" ]] || cp -p "$FISH_CONF" "$dest/config/fish/conf.d/memekz.fish"
    [[ ! -f "$STARSHIP_INIT" ]] || cp -p "$STARSHIP_INIT" "$dest/config/fish/conf.d/starship-init.fish"
    [[ ! -f "$BASHRC" ]] || cp -p "$BASHRC" "$dest/bashrc"
    printf '%s\n' "$dest"
}

reload_termux() {
    if command -v termux-reload-settings >/dev/null 2>&1; then
        termux-reload-settings && msg "${G}[+] Pengaturan Termux dimuat ulang.${N}"
    else
        msg "${Y}[!] termux-reload-settings tidak ditemukan.${N}"
        msg "    Install aplikasi Termux:API dan paket termux-api bila diperlukan."
    fi
}

apply_theme() {
    local -a theme=("$@")
    [[ ${#theme[@]} -eq 16 ]] || { msg "${R}[!] Data tema tidak lengkap.${N}"; return 1; }
    backup_all >/dev/null
    cat > "$CONFIG" <<EOF
# MEMEKZ STYLE color scheme
background: #1A1B26
foreground: #C0CAF5
cursor: #C0CAF5
color0: ${theme[0]}
color1: ${theme[1]}
color2: ${theme[2]}
color3: ${theme[3]}
color4: ${theme[4]}
color5: ${theme[5]}
color6: ${theme[6]}
color7: ${theme[7]}
color8: ${theme[8]}
color9: ${theme[9]}
color10: ${theme[10]}
color11: ${theme[11]}
color12: ${theme[12]}
color13: ${theme[13]}
color14: ${theme[14]}
color15: ${theme[15]}
EOF
    reload_termux
    msg "${G}[+] Color scheme berhasil diterapkan.${N}"
}

preview_theme() {
    local -a palette=("$@")
    local i hex r g b
    printf '\n%b========== PREVIEW COLOR SCHEME ==========%b\n' "$P" "$N"
    printf 'Background sample: \033[48;2;26;27;38m  MEMEKZ STYLE  \033[0m  Foreground: \033[38;2;192;202;245mC0CAF5\033[0m\n\n'
    for i in "${!palette[@]}"; do
        hex="${palette[$i]#\#}"
        if [[ "$hex" =~ ^[[:xdigit:]]{6}$ ]]; then
            r=$((16#${hex:0:2}))
            g=$((16#${hex:2:2}))
            b=$((16#${hex:4:2}))
            printf ' %2d  \033[48;2;%d;%d;%dm   \033[0m  \033[38;2;%d;%d;%dm%s\033[0m' \
                "$i" "$r" "$g" "$b" "$r" "$g" "$b" "$hex"
            (( (i + 1) % 4 == 0 )) && printf '\n' || printf '    '
        fi
    done
    printf '\n\n'
    printf '\033[1;37mContoh teks: \033[1;31mERROR \033[1;32mSUCCESS \033[1;33mWARNING \033[1;34mINFO \033[1;35mSTYLE \033[1;36mTERMUX\033[0m\n\n'
}

colors_menu() {
    while true; do
        clear
        msg "${P}========== COLOR SCHEME ==========${N}"
        cat <<'EOF'
1. Dracula
2. Nord
3. Gruvbox
4. Tokyo Night
5. Ubuntu
6. Cyberpunk
7. Neon Ocean
8. Sunset
9. Emerald
10. Amethyst
11. Cyber Teal
12. Cherry
13. MEMEKZ Custom
14. TEST PLANGI
0. Kembali
EOF
        read -r -p "Pilih tema: " choice
        case "$choice" in
            1) theme=("#282A36" "#FF5555" "#50FA7B" "#F1FA8C" "#BD93F9" "#FF79C6" "#8BE9FD" "#F8F8F2" "#6272A4" "#FF6E6E" "#69FF94" "#FFFFA5" "#D6ACFF" "#FF92DF" "#A4FFFF" "#FFFFFF") ;;
            2) theme=("#3B4252" "#BF616A" "#A3BE8C" "#EBCB8B" "#81A1C1" "#B48EAD" "#88C0D0" "#E5E9F0" "#4C566A" "#BF616A" "#A3BE8C" "#EBCB8B" "#81A1C1" "#B48EAD" "#8FBCBB" "#ECEFF4") ;;
            3) theme=("#282828" "#CC241D" "#98971A" "#D79921" "#458588" "#B16286" "#689D6A" "#A89984" "#928374" "#FB4934" "#B8BB26" "#FABD2F" "#83A598" "#D3869B" "#8EC07C" "#EBDBB2") ;;
            4) theme=("#15161E" "#F7768E" "#9ECE6A" "#E0AF68" "#7AA2F7" "#BB9AF7" "#7DCFFF" "#A9B1D6" "#414868" "#F7768E" "#9ECE6A" "#E0AF68" "#7AA2F7" "#BB9AF7" "#7DCFFF" "#C0CAF5") ;;
            5) theme=("#300A24" "#CD0000" "#4E9A06" "#C4A000" "#3465A4" "#75507B" "#06989A" "#D3D7CF" "#555753" "#EF2929" "#8AE234" "#FCE94F" "#729FCF" "#AD7FA8" "#34E2E2" "#EEEEEC") ;;
            6) theme=("#21152B" "#FF4F87" "#A6FF6B" "#FFE66D" "#B794F4" "#FF79C6" "#67E8F9" "#F8F0FF" "#49305F" "#FF6B9D" "#BDFF8A" "#FFF099" "#C9A7FF" "#FFA0D2" "#8BE9FD" "#FFFFFF") ;;
            7) theme=("#102B32" "#FF6B81" "#70E1B5" "#FFE08A" "#65BFFF" "#D6A5FF" "#45E6E0" "#E6FFFF" "#294750" "#FF8297" "#8BFFC9" "#FFF0A5" "#83CFFF" "#E2B8FF" "#75FFF4" "#FFFFFF") ;;
            8) theme=("#292016" "#FF725E" "#A8D66D" "#FFD166" "#70A5D8" "#D78ACB" "#65C9C9" "#FFF0DC" "#59402D" "#FF8970" "#C5E889" "#FFE08A" "#91BFFF" "#EBA6DD" "#8CE8E0" "#FFFFFF") ;;
            9) theme=("#17251F" "#FF7185" "#65E6A5" "#E7E879" "#79B8FF" "#D2A6FF" "#65DCCB" "#E8FFF1" "#30483B" "#FF8C9C" "#8AFFB9" "#F5F59A" "#9ACBFF" "#E2BEFF" "#8CFFEB" "#FFFFFF") ;;
            10) theme=("#282039" "#FF79B0" "#9EFFA8" "#FFE08A" "#91A8FF" "#D0A0FF" "#75E5FF" "#F4EFFF" "#44345F" "#FF91C0" "#B8FFB9" "#FFF0A5" "#ABB9FF" "#E2B9FF" "#91F0FF" "#FFFFFF") ;;
            11) theme=("#25262D" "#FF718B" "#7CEBAA" "#F6DA78" "#79BFFF" "#C5A0FF" "#5DE6D0" "#EFFDFC" "#414653" "#FF91A4" "#A0FFC5" "#FFF0A0" "#9DD3FF" "#DBBFFF" "#8BFFF0" "#FFFFFF") ;;
            12) theme=("#302020" "#FF7296" "#9BEF91" "#FFE08A" "#86B8FF" "#D6A0FF" "#70DFE8" "#FFF0F3" "#57323C" "#FF91AA" "#B5FFAA" "#FFF0A5" "#A5CCFF" "#E6B8FF" "#91F4F5" "#FFFFFF") ;;
            13) theme=("#20232D" "#EC60A1" "#4BD1D2" "#F7F0E0" "#BBEDF8" "#EC60A1" "#4BD1D2" "#F7F0E0" "#3A4050" "#FF82B5" "#70E0E0" "#FFF8E8" "#C9F3FC" "#F58AB7" "#8BE5E5" "#FFFFFF") ;;
            14) theme=("#2cc08c" "#23ffb2" "#8ff0ce" "#89d37f" "#66ff6f" "#43daff" "#3ea3bc" "#8de9ff" "#be85e1" "#c5f4ff" "#ff43b5" "#b53984" "#ff92d4" "#ff3596" "#a1d45b" "#F1FA8C") ;;
            0) return ;;
            *) msg "${R}Pilihan tidak valid.${N}"; pause; continue ;;
        esac
        preview_theme "${theme[@]}"
        read -r -p "Terapkan tema ini? [Y/n]: " confirm
        if [[ -z "$confirm" || "$confirm" =~ ^[Yy]$ ]]; then
            apply_theme "${theme[@]}"
        else
            msg "${Y}Tema tidak diterapkan.${N}"
        fi
        pause
    done
}

valid_font() {
    local f="$1"
    [[ -s "$f" ]] || return 1
    # TrueType/OpenType signatures: 00 01 00 00, OTTO, or true.
    local sig
    sig="$(od -An -tx1 -N4 "$f" 2>/dev/null | tr -d ' \n')"
    [[ "$sig" == "00010000" || "$sig" == "4f54544f" || "$sig" == "74727565" ]]
}

font_menu() {
    while true; do
        clear
        msg "${C}============= FONT STYLE =============${N}"
        cat <<'EOF'
1. Install TTF/OTF dari penyimpanan
2. Install TTF/OTF dari URL HTTPS
3. Reset font (kembali ke font default Termux)
0. Kembali
EOF
        read -r -p "Pilih: " choice
        case "$choice" in
            1)
                read -r -p "Lokasi file font: " path
                path="${path/#\~/$HOME}"
                if [[ -f "$path" ]] && valid_font "$path"; then
                    backup_all >/dev/null
                    cp "$path" "$FONT"
                    msg "${G}[+] Font berhasil dipasang. Muat ulang Termux.${N}"
                else
                    msg "${R}[!] File tidak ditemukan atau format font tidak valid.${N}"
                fi
                pause ;;
            2)
                read -r -p "URL HTTPS font: " url
                if [[ "$url" == https://* ]] && command -v curl >/dev/null 2>&1; then
                    tmp="$FONT.tmp"
                    if curl -fL --connect-timeout 15 "$url" -o "$tmp" && valid_font "$tmp"; then
                        backup_all >/dev/null
                        mv "$tmp" "$FONT"
                        msg "${G}[+] Font berhasil diunduh dan dipasang.${N}"
                    else
                        rm -f "$tmp"
                        msg "${R}[!] Download gagal atau file bukan font TTF/OTF valid.${N}"
                    fi
                else
                    msg "${R}[!] URL harus HTTPS dan curl harus tersedia.${N}"
                fi
                pause ;;
            3)
                backup_all >/dev/null
                rm -f "$FONT"
                reload_termux
                msg "${G}[+] Font custom dihapus.${N}"
                pause ;;
            0) return ;;
            *) msg "${R}Pilihan tidak valid.${N}"; pause ;;
        esac
    done
}

write_shell_theme() {
    mkdir -p "$FISH_DIR/conf.d" "$CONFIG_DIR"
    cat > "$FISH_CONF" <<'FISH'
function fish_greeting
    set_color "#00FFFF"
    echo "╔══════════════════════════════════════════════>"
    set_color "#FFFFFF"
    set_color "#FFD700"
    echo " ▄█▀▀██ ▀█▀▀█▄ ▄█▀▀██ ▄█▀▀██ ▀█ ▀█▀▀█▄ ▄█▀▀██ "
    echo " ██▀▄ ▄ ██▐▌██ ██■▄▄▄ ██■▄▄▄ ██ ██▐▌██ ██▀▄ ▄ "
    echo " ██· ▄▄ ██▐▌██ ██  ██ ██  ██ ██ ██▐▌██ ██· ▄▄ "
    echo "  ▀▀▀▀▀ ▀▀  ▀▀  ▀▀▀▀▀  ▀▀▀▀▀ ▀▀ ▀▀  ▀▀  ▀▀▀▀▀ "
    set_color "#FFD700"
    set_color "#FFFFFF"
    echo "╚══════════════════════════════════════════════>"
    set_color "#00FFFF"
    set_color "#FF9100"
    echo "  SYSTEM  : ANDROID / TERMUX"
    echo "  SHELL   : FISH"
    echo "  STATUS  : ONLINE"
    set_color "#FF9100"
    echo "  ──────────────────────────────────────"
    set_color "#FF69B4"
    echo -n "  DATE    : "
    date "+%d-%m-%Y %H:%M:%S"
    set_color "#FF69B4"
    set_color "#FFFFFF"
    echo
end

function tv-help
    echo "MEMEKZ - daftar perintah"
    echo "  tv-help    : tampilkan bantuan"
    echo "  tv-info    : informasi sistem"
    echo "  tv-ip      : tampilkan alamat IP publik"
    echo "  tv-update  : perbarui paket Termux"
    echo "  tv-clean   : bersihkan cache paket"
end
function tv-info
    echo "== Informasi Termux =="
    echo "User      : "(whoami)
    echo "Hostname  : "(hostname)
    echo "Direktori : $PWD"
    echo "Shell     : "(basename $SHELL)
    echo "Android   : "(getprop ro.build.version.release 2>/dev/null)
    echo "Model     : "(getprop ro.product.model 2>/dev/null)
end
function tv-ip
    if type -q curl
        curl -fsS https://api.ipify.org
        echo
    else
        echo "curl belum terpasang. Jalankan: pkg install curl"
    end
end
function tv-update
    pkg update -y; and pkg upgrade -y
end
function tv-clean
    pkg clean
    echo "Cache paket dibersihkan."
end
FISH

    cat > "$STARSHIP_CONF" <<'TOML'
# MEMEKZ@JANDA - Ubuntu Powerline / Termux
add_newline = false
palette = "memekz_ubuntu"
format = """
[ MEMEKZ](bold fg:#FFFFFF bg:#77216F)[@JANDA ](bold fg:#FFFFFF bg:#77216F)[](fg:#77216F bg:#E95420)$directory[](fg:#E95420 bg:#3465A4)$git_branch$git_status[](fg:#3465A4)
$character"""
[palettes.memekz_ubuntu]
purple = "#77216F"
orange = "#E95420"
blue = "#3465A4"
white = "#FFFFFF"
green = "#4E9A06"
red = "#CC0000"
yellow = "#C4A000"
[directory]
style = "bold fg:#FFFFFF bg:#E95420"
format = "[  $path ]($style)"
truncation_length = 3
truncate_to_repo = true
read_only = " "
read_only_style = "bold fg:#FFFFFF bg:#E95420"
[git_branch]
symbol = " "
style = "bold fg:#FFFFFF bg:#3465A4"
format = "[ $symbol$branch]($style)"
[git_status]
style = "bold fg:#FFFFFF bg:#3465A4"
format = "[ $all_status$ahead_behind ]($style)"
[character]
success_symbol = "[➜❯](bold fg:#00BFFF)"
error_symbol = "[➜❯](bold fg:#00BFFF)"
vimcmd_symbol = "[➜❯](bold fg:#00BFFF)"
TOML

    cat > "$STARSHIP_INIT" <<'FISH'
if status is-interactive
    starship init fish | source
end
FISH
}

install_shell_theme() {
    if ! is_termux; then
        msg "${R}[!] Script ini harus dijalankan di Termux.${N}"
        pause; return
    fi
    local backup_dir
    backup_dir="$(backup_all)"
    msg "${Y}Backup konfigurasi: $backup_dir${N}"
    if ! command -v pkg >/dev/null 2>&1; then
        msg "${R}[!] Perintah pkg tidak ditemukan.${N}"
        pause; return
    fi
    msg "${Y}Memasang Fish, Starship, dan curl...${N}"
    pkg update -y && pkg install fish starship curl -y || {
        msg "${R}[!] Instalasi paket gagal. Periksa koneksi dan coba lagi.${N}"
        pause; return
    }
    write_shell_theme
    msg "${G}[+] Tema Fish + Starship MEMEKZ berhasil dipasang.${N}"
    msg "Jalankan: exec fish"
    msg "Helper Fish: tv-help, tv-info, tv-ip, tv-update, tv-clean"
    read -r -p "Jadikan Fish shell otomatis saat membuka Termux? [y/N]: " auto
    if [[ "$auto" =~ ^[Yy]$ ]]; then
        touch "$BASHRC"
        if ! grep -q 'MEMEKZ: start Fish automatically' "$BASHRC"; then
            cat >> "$BASHRC" <<'BASH'
# MEMEKZ: start Fish automatically
if [ -x "$PREFIX/bin/fish" ] && [ -z "${FISH_VERSION:-}" ]; then
  exec fish
fi
BASH
        fi
        msg "${G}[+] Auto-start Fish diaktifkan.${N}"
    fi
    pause
}

restore_menu() {
    clear
    msg "${P}=========== RESTORE BACKUP ===========${N}"
    mapfile -t backups < <(find "$BACKUP_ROOT" -mindepth 1 -maxdepth 1 -type d -name 'backup-*' 2>/dev/null | sort -r)
    if [[ ${#backups[@]} -eq 0 ]]; then
        msg "${Y}Belum ada backup.${N}"; pause; return
    fi
    local i=1
    for b in "${backups[@]}"; do
        printf '%d. %s\n' "$i" "$(basename "$b")"
        ((i+=1))
    done
    echo "0. Kembali"
    read -r -p "Pilih backup: " pick
    [[ "$pick" == 0 ]] && return
    [[ "$pick" =~ ^[0-9]+$ ]] || { msg "${R}Pilihan tidak valid.${N}"; pause; return; }
    ((pick>=1 && pick<=${#backups[@]})) || { msg "${R}Pilihan tidak tersedia.${N}"; pause; return; }
    local src="${backups[$((pick-1))]}"
    backup_all >/dev/null
    [[ ! -f "$src/termux/colors.properties" ]] || cp -p "$src/termux/colors.properties" "$CONFIG"
    [[ ! -f "$src/termux/font.ttf" ]] || cp -p "$src/termux/font.ttf" "$FONT"
    [[ ! -f "$src/config/starship.toml" ]] || cp -p "$src/config/starship.toml" "$STARSHIP_CONF"
    [[ ! -f "$src/config/fish/conf.d/memekz.fish" ]] || { mkdir -p "$(dirname "$FISH_CONF")"; cp -p "$src/config/fish/conf.d/memekz.fish" "$FISH_CONF"; }
    [[ ! -f "$src/config/fish/conf.d/starship-init.fish" ]] || { mkdir -p "$(dirname "$STARSHIP_INIT")"; cp -p "$src/config/fish/conf.d/starship-init.fish" "$STARSHIP_INIT"; }
    [[ ! -f "$src/bashrc" ]] || cp -p "$src/bashrc" "$BASHRC"
    reload_termux
    msg "${G}[+] Backup dipulihkan: $(basename "$src")${N}"
    pause
}

uninstall_shell_theme() {
    clear
    msg "${Y}Menghapus konfigurasi shell MEMEKZ (tidak menghapus Fish/Starship)...${N}"
    backup_all >/dev/null
    rm -f "$FISH_CONF" "$STARSHIP_CONF" "$STARSHIP_INIT"
    if [[ -f "$BASHRC" ]]; then
        sed '/# MEMEKZ: start Fish automatically/,+3d' "$BASHRC" > "$BASHRC.tmp" && mv "$BASHRC.tmp" "$BASHRC"
    fi
    msg "${G}[+] Konfigurasi shell MEMEKZ dihapus. Backup sudah dibuat.${N}"
    pause
}

main() {
    if ! is_termux; then
        msg "${R}[!] Jalankan script ini dari aplikasi Termux.${N}"
        exit 1
    fi
    while true; do
        clear
        msg "${P}"
        echo "╔══════════════════════════════════════╗"
        echo "║             MEMEKZ STYLE              ║"
        echo "║       TERMUX ALL-IN-ONE EDITION       ║"
        echo "╚══════════════════════════════════════╝"
        msg "${N}"
        echo "1. Install MEMEKZ Shell (Fish + Starship)"
        echo "2. Color Scheme (13 tema)"
        echo "3. Font Style"
        echo "4. Restore Backup"
        echo "5. Uninstall konfigurasi Shell MEMEKZ"
        echo "0. Exit"
        echo
        read -r -p "MEMEKZ > " choice
        case "$choice" in
            1) install_shell_theme ;;
            2) colors_menu ;;
            3) font_menu ;;
            4) restore_menu ;;
            5) uninstall_shell_theme ;;
            0) exit 0 ;;
            *) msg "${R}Pilihan tidak valid.${N}"; pause ;;
        esac
    done
}

main
