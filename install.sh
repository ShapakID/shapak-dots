#!/bin/bash
# Install shapak-dots di Kali Linux.
# Fork dari Mon4sm/monasm-dots (MIT), diporting ke Kali.
set -e
cd "$(dirname "$0")"

echo "==> Install paket dari apt"
sudo apt update
sudo apt install -y \
    hyprland hypridle hyprlock hyprpaper xdg-desktop-portal-hyprland \
    kitty fastfetch starship neovim ranger cava \
    brightnessctl pamixer playerctl grim slurp jq socat curl wget git \
    pulseaudio-utils flameshot wl-clipboard wtype wofi \
    tty-clock cmatrix chafa tmux \
    fonts-noto-color-emoji fonts-font-awesome

if ! command -v eww >/dev/null; then
    echo "==> Build EWW dari source (nggak ada di repo Kali)"
    sudo apt install -y build-essential pkg-config rustc cargo \
        libgtk-3-dev libgtk-layer-shell-dev libpango1.0-dev \
        libgdk-pixbuf-2.0-dev libdbusmenu-gtk3-dev libcairo2-dev libglib2.0-dev
    mkdir -p ~/build && cd ~/build
    [ -d eww ] || git clone https://github.com/elkowar/eww
    cd eww
    cargo build --release --no-default-features --features=wayland
    mkdir -p ~/.local/bin
    cp target/release/eww ~/.local/bin/eww
    sudo ln -sf ~/.local/bin/eww /usr/local/bin/eww
    cd - >/dev/null
fi

echo "==> Backup config lama"
cp -a ~/.config ~/.config-backup-$(date +%F-%H%M) 2>/dev/null || true

echo "==> Salin config"
mkdir -p ~/.config ~/Pictures/Screenshots
cp -a .config/hypr .config/eww .config/kitty .config/fastfetch .config/cava ~/.config/
cp -a .config/starship.toml ~/.config/
chmod +x ~/.config/hypr/scripts/*.sh ~/.config/eww/scripts/*.sh

if [ -d font ]; then
    echo "==> Install font"
    mkdir -p ~/.local/share/fonts
    cp -a font/. ~/.local/share/fonts/
    fc-cache -f >/dev/null
fi

echo "Beres. Logout, pilih sesi Hyprland di layar login, masuk lagi."
echo "Super+Q terminal, Super+1 dashboard, Super doang panel, Super+; emoji, PrintScreen screenshot."
