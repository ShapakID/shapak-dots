# shapak-dots

Cihuy. Rice Hyprland + EWW di Kali Linux, punya Shapak.

Fork dari [Mon4sm/monasm-dots](https://github.com/Mon4sm/monasm-dots). Basis config-nya dari sana, credit penuh buat Mon4sm. Versi ini diporting dari Arch ke Kali dan diubah sesuai selera: logo Kali di bar, workspace angka, dashboard permanen di workspace 1, profil Reina animasi, cava warna lore Reina plus now playing, emoji picker, Flameshot di PrintScreen, volume F1/F2/F3 per 1%.

## Screenshot

Workspace 1, dashboard:

![Workspace 1](screenshots/workspace-1.png)

Workspace 2:

![Workspace 2](screenshots/workspace-2.png)

## Install di Kali Linux

```bash
git clone https://github.com/ShapakID/shapak-dots.git
cd shapak-dots
./install.sh
```

Script-nya install paket lewat apt, build EWW dari source (Kali nggak punya paket eww), backup `~/.config` lama, lalu salin config dari repo ini. Habis itu logout, pilih sesi Hyprland di layar login.

Catatan: config ini dibuat di laptop Acer Nitro ANV15-52, layar 1920x1080. Di mesin lain mungkin perlu sesuaikan monitor, baterai, dan keybind volume.

## Isi

- `.config/hypr` — Hyprland (Lua config), hypridle, hyprlock, hyprpaper, script dashboard/emoji/now playing
- `.config/eww` — bar, panel, widget, Reina
- `.config/kitty`, `.config/fastfetch`, `.config/cava`, `.config/starship.toml`
- `font/` — font bawaan dari Mon4sm
- `screenshots/` — workspace 1 dan 2

## Credit

- [Mon4sm](https://github.com/Mon4sm) — config asli [monasm-dots](https://github.com/Mon4sm/monasm-dots), lisensi MIT
- Wallpaper: [Wallhaven qr5ld5](https://wallhaven.cc/w/qr5ld5)
- Reina GIF: Tenor

Lisensi MIT, lihat [LICENSE](LICENSE).
