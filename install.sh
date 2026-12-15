#!/bin/bash
# Install shapak-dots di Kali Linux.
# Fork dari Mon4sm/monasm-dots (MIT), diporting ke Kali.
#
# Cara pakai:
#   git clone https://github.com/ShapakID/shapak-dots.git
#   cd shapak-dots
#   ./install.sh
#
# Script ini:
#   1. install paket yang dipakai config lewat apt
#   2. build EWW dari source kalau belum ada (Kali nggak punya paket eww)
#   3. backup config lama yang bakal ditimpa
#   4. salin config + font dari repo ini
#   5. pasang aturan polkit biar tombol shutdown/sleep di bar langsung jalan
#   6. aktifkan starship di .zshrc dan .bashrc
#   7. coba build plugin overview hyprexpo lewat hyprpm (opsional, non-fatal)
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v apt >/dev/null; then
    echo "Script ini buat Kali/Debian (butuh apt). Berhenti." >&2
    exit 1
fi

echo "==> Install paket dari apt"
sudo apt update
sudo apt install -y \
    hyprland hypridle hyprlock hyprpaper xdg-desktop-portal-hyprland \
    kitty fastfetch starship neovim ranger cava btop \
    brightnessctl pamixer playerctl grim slurp jq socat curl wget git \
    pulseaudio-utils wireplumber flameshot wl-clipboard wtype wofi \
    tty-clock cmatrix chafa tmux python3 libnotify-bin xdg-utils \
    network-manager thunar mousepad chromium firefox-esr \
    fontconfig fonts-noto-color-emoji fonts-font-awesome \
    fonts-jetbrains-mono fonts-nerd-symbols

# Brave dan Discord nggak ada di repo Kali, jadi nggak diinstall script ini.
# Tombol Brave di dock dan Discord di menu baru jalan kalau aplikasinya
# diinstall sendiri dari situs resminya.
for app in brave-browser brave discord; do
    if command -v "$app" >/dev/null; then
        echo "    $app ketemu, tombolnya bakal jalan."
    fi
done

if ! command -v eww >/dev/null; then
    echo "==> Build EWW dari source (nggak ada di repo Kali, ini agak lama)"
    sudo apt install -y build-essential pkg-config rustc cargo \
        libgtk-3-dev libgtk-layer-shell-dev libpango1.0-dev \
        libgdk-pixbuf-2.0-dev libdbusmenu-gtk3-dev libcairo2-dev libglib2.0-dev
    mkdir -p ~/build
    [ -d ~/build/eww ] || git clone https://github.com/elkowar/eww ~/build/eww
    (cd ~/build/eww && cargo build --release --no-default-features --features=wayland)
    mkdir -p ~/.local/bin
    cp ~/build/eww/target/release/eww ~/.local/bin/eww
    sudo ln -sf ~/.local/bin/eww /usr/local/bin/eww
fi

echo "==> Backup config lama"
BACKUP=~/.config-backup-shapak-dots-$(date +%F-%H%M)
mkdir -p "$BACKUP"
for d in hypr eww kitty fastfetch cava wofi; do
    if [ -e ~/.config/"$d" ]; then
        cp -a ~/.config/"$d" "$BACKUP"/
    fi
done
if [ -e ~/.config/starship.toml ]; then
    cp -a ~/.config/starship.toml "$BACKUP"/
fi
echo "    Backup di $BACKUP"

echo "==> Salin config"
mkdir -p ~/.config ~/Pictures/Screenshots
cp -a .config/hypr .config/eww .config/kitty .config/fastfetch .config/cava .config/wofi ~/.config/
cp -a .config/starship.toml ~/.config/
find ~/.config/hypr/scripts ~/.config/eww/scripts \( -name '*.sh' -o -name '*.py' \) -exec chmod +x {} +

if [ -d font ]; then
    echo "==> Install font"
    mkdir -p ~/.local/share/fonts
    cp -a font/. ~/.local/share/fonts/
    fc-cache -f >/dev/null
fi

echo "==> Aturan polkit buat tombol power di bar"
# Tanpa ini, systemctl poweroff/suspend dari script ditolak polkit
# ("Access denied, requires interactive authentication") dan tombolnya
# kelihatan nggak ngapa-ngapain.
sudo mkdir -p /etc/polkit-1/rules.d
sudo tee /etc/polkit-1/rules.d/49-shapak-dots-power.rules >/dev/null <<EOF
polkit.addRule(function(action, subject) {
    if (subject.user == "$USER" && (
        action.id == "org.freedesktop.login1.power-off" ||
        action.id == "org.freedesktop.login1.power-off-multiple-sessions" ||
        action.id == "org.freedesktop.login1.reboot" ||
        action.id == "org.freedesktop.login1.reboot-multiple-sessions" ||
        action.id == "org.freedesktop.login1.suspend" ||
        action.id == "org.freedesktop.login1.suspend-multiple-sessions" ||
        action.id == "org.freedesktop.login1.hibernate" ||
        action.id == "org.freedesktop.login1.hibernate-multiple-sessions")) {
        return polkit.Result.YES;
    }
});
EOF

echo "==> Aktifkan starship"
for rc in ~/.zshrc ~/.bashrc; do
    shell_name=$(basename "$rc" | sed 's/^\.//; s/rc$//')
    touch "$rc"
    if ! grep -q 'starship init' "$rc"; then
        echo "eval \"\$(starship init $shell_name)\"" >> "$rc"
    fi
done

echo "==> Plugin overview hyprexpo (swipe 4 jari, Super+G)"
# Plugin di-build buat versi Hyprland persis yang lagi jalan, jadi langkah
# ini cuma bisa sukses dari dalam sesi Hyprland. Kalau gagal, config tetap
# aman (blok overview di hyprland.lua dijaga cek plugin) dan gestur 3 jari
# tetap jalan. Jalanin manual sesudah login Hyprland:
#   hyprpm add https://github.com/sandwichfarm/hyprexpo
#   hyprpm enable hyprexpo && hyprpm reload
if command -v hyprpm >/dev/null; then
    sudo apt install -y cmake meson ninja-build hyprland-dev \
        hyprwayland-scanner libhyprgraphics-dev libpixman-1-dev \
        libdrm-dev libinput-dev libudev-dev libwayland-dev \
        libxkbcommon-dev liblua5.5-dev || true
    if hyprpm list 2>/dev/null | grep -q hyprexpo; then
        echo "    hyprexpo sudah terdaftar di hyprpm, skip add."
    else
        printf 'y\n' | hyprpm add https://github.com/sandwichfarm/hyprexpo || \
            echo "    hyprpm add gagal (biasanya karena belum di sesi Hyprland), lanjut tanpa overview."
    fi
    hyprpm enable hyprexpo || true
    hyprpm reload || true
else
    echo "    hyprpm nggak ketemu, skip overview."
fi

echo
echo "Beres. Logout, pilih sesi Hyprland di layar login, masuk lagi."
echo "Super+Q terminal, Super+E file manager, Super+C tutup window,"
echo "Super+D dock, Super+R launcher, Super+; emoji, PrintScreen screenshot."
echo "Swipe 3 jari ganti workspace, Super+Kiri/Kanan juga."
echo "Swipe 4 jari ke atas / Super+G overview (butuh plugin hyprexpo)."
echo "Catatan: F1/F2/F3 jadi mute/volume (kebiasaan laptop Shapak)."
echo "Kalau laptopmu punya tombol volume beneran, hapus bind F1-F3"
echo "di ~/.config/hypr/hyprland.lua."
