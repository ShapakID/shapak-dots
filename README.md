# shapak-dots

Cihuy. Rice Hyprland + EWW di Kali Linux, punya Shapak.

Fork dari [Mon4sm/monasm-dots](https://github.com/Mon4sm/monasm-dots). Basis config-nya dari sana, credit penuh buat Mon4sm. Versi ini diporting dari Arch ke Kali dan diubah sesuai selera Shapak.

Yang ada di versi ini:

- Bar EWW: logo Kali, workspace angka 1-6, tanggal Indonesia, jam + ikon pagi/siang/sore/malam, persen volume selalu tampil
- Dock bawah (Brave, Chromium, Kitty, Files, Firefox, Mousepad, launcher) yang fokus ke aplikasi yang sudah jalan, bukan buka duplikat
- Launcher grid dengan pencarian
- Dashboard permanen di workspace 1: fastfetch, jam, Reina animasi, cava warna lore Reina plus now playing
- Session saver: posisi Brave, Chromium, Kitty, dan cava dicatat tiap 10 detik dan dikembalikan ke workspace-nya pas boot berikutnya
- Emoji picker yang langsung nempel ke kolom aktif
- Gestur touchpad: swipe 3 jari kiri/kanan ganti workspace, swipe 4 jari ke atas buka overview grid semua workspace (plugin hyprexpo), swipe 4 jari ke bawah batalin. Overview juga bisa dibuka pakai `Super+G`, navigasi pakai tombol panah/hjkl + Enter
- Lock screen wallpaper sama kayak desktop, tanpa sleep otomatis pas idle
- Tombol shutdown/sleep di bar langsung jalan tanpa dialog konfirmasi

## Screenshot

Workspace 1, dashboard:

![Workspace 1](screenshots/workspace-1.png)

Workspace 2:

![Workspace 2](screenshots/workspace-2.png)

Screenshot lama, sebelum dock dan launcher ada. Tampilan sekarang mirip, plus dock di bawah.

## Install di Kali Linux

```bash
git clone https://github.com/ShapakID/shapak-dots.git
cd shapak-dots
./install.sh
```

Satu script itu ngerjain semuanya: install paket lewat apt, build EWW dari source (Kali nggak punya paket eww, bagian ini yang paling lama), backup config lama yang bakal ditimpa, salin config + font, pasang aturan polkit buat tombol power, aktifkan starship di shell, dan coba build plugin overview hyprexpo lewat hyprpm. Habis itu logout, pilih sesi Hyprland di layar login, masuk lagi.

Butuh koneksi internet dan password sudo. Di mesin yang belum punya EWW, build-nya bisa makan waktu belasan menit tergantung CPU.

Catatan jujur:

- Brave dan Discord nggak ada di repo Kali, jadi script nggak install dua itu. Tombol Brave di dock dan entri Discord/OBS/Steam/Spotify/Minecraft di menu baru muncul kalau aplikasinya diinstall sendiri. Menu otomatis cuma nampilin aplikasi yang terinstall.
- Config ini dibuat di Acer Nitro ANV15-52, layar 1920x1080. Monitor pakai mode preferred, jadi di layar lain harusnya langsung pas.
- F1/F2/F3 jadi mute/volume per 1%, karena laptop Shapak ngirim keycode F biasa. Kalau laptopmu punya tombol volume beneran, hapus bind F1-F3 di `~/.config/hypr/hyprland.lua` biar F1-F3 balik jadi function key.
- Layout keyboard `us,th` warisan Mon4sm, Super+Space ganti layout. Ganti ke `us` aja di hyprland.lua kalau nggak butuh Thai.
- Jam bar ngikutin timezone sistem. Set timezone mesinmu sendiri, misalnya `sudo timedatectl set-timezone Asia/Makassar`.
- Overview 4 jari pakai plugin [hyprexpo](https://github.com/sandwichfarm/hyprexpo) yang di-build buat versi Hyprland persis yang lagi jalan. install.sh nyoba build otomatis, tapi kalau kamu jalanin script-nya dari luar sesi Hyprland, langkah itu bisa gagal dan script lanjut tanpa overview (config tetap aman, gestur 3 jari tetap jalan). Sesudah login Hyprland, jalanin manual: `hyprpm add https://github.com/sandwichfarm/hyprexpo`, `hyprpm enable hyprexpo`, `hyprpm reload`, terus reload config. Habis Hyprland ke-update lewat apt, plugin harus di-rebuild pakai `hyprpm update`.

## Keybind

- `Super+Q` terminal Kitty
- `Super+E` file manager Thunar
- `Super+C` tutup window aktif
- `Super+D` tampil/sembunyi dock
- `Super+R` launcher aplikasi
- `Super+;` emoji picker
- `Super+1` sampai `Super+6` pindah workspace
- `Super+Kiri`/`Super+Kanan` workspace sebelumnya/berikutnya, `Super+Atas`/`Super+Bawah` pindah fokus window
- `Super+G` overview semua workspace (butuh plugin hyprexpo)
- Swipe 3 jari kiri/kanan ganti workspace, swipe 4 jari ke atas overview, ke bawah batalin
- `Super+F` ranger di Kitty
- `PrintScreen` Flameshot, `Super+A` screenshot area pakai grim+slurp
- `F1` mute, `F2`/`F3` volume turun/naik 1%

## Isi

- `.config/hypr` — Hyprland (Lua config), hypridle, hyprlock, hyprpaper, script dashboard/dock/launcher/emoji/session/now playing
- `.config/eww` — bar, dock, panel, widget, Reina
- `.config/wofi` — style launcher
- `.config/kitty`, `.config/fastfetch`, `.config/cava`, `.config/starship.toml`
- `font/` — Monocraft Nerd Font
- `screenshots/` — workspace 1 dan 2

## Credit

- [Mon4sm](https://github.com/Mon4sm) — config asli [monasm-dots](https://github.com/Mon4sm/monasm-dots), lisensi MIT
- [sandwichfarm/hyprexpo](https://github.com/sandwichfarm/hyprexpo) — plugin overview workspace, lisensi BSD-3-Clause
- Wallpaper: [Wallhaven qr5ld5](https://wallhaven.cc/w/qr5ld5)
- Reina GIF: Tenor

Lisensi MIT, lihat [LICENSE](LICENSE).
