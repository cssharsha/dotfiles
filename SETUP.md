# Dotfiles bootstrap (Pop!_OS 22.04 + i3 + X11)

This branch (`pop-hyprland-port`) is a Pop!_OS adaptation of the original
`arch-hyprland` branch. Hyprland is replaced with i3 + X11 because Hyprland
on jammy is a build-from-source minefield and Pop is moving toward COSMIC,
not Hyprland.

Everything below is what's needed to take a fresh Pop!_OS 22.04 install to
a working desktop matching this branch.

---

## 1. Clone

```sh
git clone --recurse-submodules <repo-url> ~/dotfiles
cd ~/dotfiles
git checkout pop-hyprland-port
```

The nvim submodule lives at `nvim/nvim` and tracks `arch-hyprland`. If the
clone didn't pull it: `git submodule update --init --recursive`.

---

## 2. apt packages

```sh
sudo apt install -y \
  i3 polybar rofi picom dunst dex feh playerctl lxpolkit xss-lock arandr \
  imagemagick fonts-font-awesome blueman \
  stow git \
  libevent-dev libncurses-dev bison \
  libpam0g-dev libcairo2-dev libfontconfig1-dev libxcb-composite0-dev \
  libev-dev libx11-xcb-dev libxcb-xkb-dev libxcb-xinerama0-dev \
  libxcb-randr0-dev libxcb-image0-dev libxcb-util-dev libxcb-xrm-dev \
  libxkbcommon-dev libxkbcommon-x11-dev libjpeg-dev libgif-dev \
  meson ninja-build pkg-config \
  libxcb1-dev libxcb-keysyms1-dev libpango1.0-dev libxcb-util0-dev \
  libxcb-icccm4-dev libyajl-dev libstartup-notification0-dev \
  libxcb-cursor-dev libxcb-shape0-dev libxcb-xinput-dev libxcb-ewmh-dev \
  libpcre2-dev gperf \
  libgdk-pixbuf-2.0-dev check flex
```

Pop apt's `i3` (4.20.1) and `rofi` (1.7.1) are too old for this config —
keep them installed as fallbacks; we'll shadow them with newer builds in
`/usr/local/bin`.

---

## 3. Rust toolchain (for wallust)

Pop apt's `rustc 1.85` is too old for wallust ≥ 3.5 (needs 1.88+).

```sh
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
~/.cargo/bin/cargo install wallust
```

---

## 4. Source builds

All sources live in `~/src/`. Each is built with `meson --prefix=/usr/local`
so that the apt-installed equivalents stay around as fallbacks but
`/usr/local/bin` wins on `PATH`.

### tmux 3.5a (apt only ships 3.2a)
```sh
mkdir -p ~/src && cd ~/src
wget https://github.com/tmux/tmux/releases/download/3.5a/tmux-3.5a.tar.gz
tar xf tmux-3.5a.tar.gz && cd tmux-3.5a
./configure --prefix=$HOME/.local && make -j && make install
```

### i3 4.25.1 (apt has 4.20.1; we need ≥ 4.22 for `gaps`/`smart_borders` and ≥ 4.21 for `tiling_drag`)
```sh
cd ~/src
git clone https://github.com/i3/i3.git && cd i3
git checkout 4.25.1
meson setup build --prefix=/usr/local
meson compile -C build
sudo meson install -C build
```

GDM picks up `/usr/local/share/xsessions/i3.desktop` automatically (XDG
data dirs put `/usr/local/share` ahead of `/usr/share`).

### rofi 1.7.9 (apt has 1.7.1, which rejects `configuration {}` blocks inside `@theme`-imported files — JaKooLit themes have one)
```sh
cd ~/src
git clone --recurse-submodules https://github.com/davatorium/rofi.git && cd rofi
git checkout 1.7.9
git submodule update --init --recursive
meson setup build --prefix=/usr/local
meson compile -C build
sudo meson install -C build
```

### i3lock-color (Raymo111 fork — adds blur/clock support over plain i3lock)
```sh
cd ~/src
git clone https://github.com/Raymo111/i3lock-color.git && cd i3lock-color
./build.sh
sudo cp build/i3lock /usr/bin/i3lock   # replaces apt's plain i3lock
```

### nvim
Already at `/opt/nvim-linux-x86_64/bin/nvim` on this machine. On a new
system: download from https://github.com/neovim/neovim/releases.

---

## 5. Stow

Layout: each package wraps its contents in an inner same-named dir
(`tmux/tmux/tmux.conf`) so stow's `--no-folding` produces a real
`~/.config/<pkg>/` directory with leaf symlinks back into the repo.
`--no-folding` matters: downstream tools (tpm, wallpaper switchers,
btop) write through the symlinks; if `~/.config/<pkg>` were itself a
single symlink, those writes would corrupt the dotfiles repo with
machine-specific state.

```sh
mkdir -p ~/.config
cd ~/dotfiles
for pkg in tmux kitty wezterm btop cava fastfetch mopidy opencode \
           qt5ct qt6ct rmpc wallust zellij polybar rofi picom; do
    stow --no-folding -d ~/dotfiles -t ~/.config "$pkg"
done

# i3 is special — wants ~/.config/i3 not ~/.config/i3/i3, but the
# dotfiles dir is i3/i3/. The simple stow line works:
stow --no-folding -d ~/dotfiles -t ~/.config i3
```

**Exception — nvim:** uses default folding (a single symlink
`~/.config/nvim → ../dotfiles/nvim/nvim`) because nvim is a submodule
and `--no-folding` would walk into `.git/` and create thousands of leaf
symlinks.

```sh
ln -sfn ~/dotfiles/nvim/nvim ~/.config/nvim
```

---

## 6. Wallust + initial wallpaper

```sh
mkdir -p ~/Pictures/wallpapers
git clone https://github.com/D3Ext/aesthetic-wallpapers.git \
    ~/Pictures/wallpapers/aesthetic-wallpapers
```

Run `setwall.sh` once to seed the color cache. It does
`feh --bg-fill` + `wallust run` + regenerates polybar/i3/Xresources +
restarts polybar/dunst + reloads i3 + bakes the lock screen image.

```sh
~/.config/i3/setwall.sh ~/Pictures/wallpapers/aesthetic-wallpapers/images/japan_anime_city.jpg
```

`Mod+Shift+W` opens a rofi picker over `~/Pictures/wallpapers/`.

---

## 7. i3lock icon

```sh
# 512×512 arc-reactor-style PNG, used by locki3.sh
magick -size 512x512 xc:none \
   <imagemagick concentric-ring composition omitted; see commit 45de03d for original recipe> \
   ~/Pictures/lock-icon.png
```

If the file is missing, the lock script falls back to no-image lock.
The path is overridable via `LOCK_ICON` env var.

---

## 8. Per-machine post-stow tweaks

These vary by hardware and need to be redone on each machine:

1. **Monitor outputs in `i3/config`** — workspaces are pinned to specific
   xrandr output names. Edit lines `workspace $wsN output ...` to match
   `xrandr --listmonitors`. On the current machine it's
   `DP-3.1` (primary) and `DP-4`.

2. **Screenlayout** — run `arandr`, arrange monitors, then
   *Layout → Save As → name `home` → save to `~/.screenlayout/home.sh`*.
   The i3 config exec_always-runs it on startup if present.

3. **BlueZ Experimental** (only if you want headphone battery via
   `+IPHONEACCEV` — note: WH-1000XM5 doesn't expose Battery1 even with
   this on BlueZ 5.64; needs 5.66+ or a Sony-specific tool):
   ```sh
   sudo sh -c 'printf "\nExperimental = true\n" >> /etc/bluetooth/main.conf'
   sudo systemctl restart bluetooth
   ```

---

## 9. GDM session

After install, log out → click user → gear icon (top-right of password
prompt) → pick **i3** → log in.

---

## 10. Known gotchas

- **Stow `git mv`**: when restructuring a package, move whole subdirs
  (`git mv themes/ pkg/themes/`), not per-file. `git ls-files` returns
  repo-relative paths; `cd`-ing into a package mid-loop breaks them.

- **Wallust `pywal -R`**: broken in 3.x — always requires `-i`. Don't
  use it. The login restore goes through
  `setwall.sh "$(cat ~/.cache/current_wallpaper)"` instead.

- **Pre-3.0 Nerd Fonts**: the Nerd Fonts on this machine don't carry the
  Material Design icon range (U+F0001-F1AF0). Scripts using e.g.
  `󰂯` (U+F00AF) drop the glyph. Use older Font-Awesome-range codepoints
  (U+F293 etc.) or upgrade Nerd Fonts to 3.x.

- **Picom fullscreen**: `inactive-opacity`/`active-opacity` bleed into
  fullscreen video unless an explicit `100:fullscreen` rule is added in
  `opacity-rule` (and `fullscreen` excluded from blur/rounded-corners).

- **Wallust-managed files**: `cava/cava/config`,
  `kitty/kitty/kitty-themes/01-Wallust.conf`,
  `rofi/rofi/wallust/colors-rofi.rasi`, and `btop/btop/btop.conf` are
  `.gitignore`d. They live on disk (regenerated by wallust / written by
  btop) but are not tracked. Wallust regenerates them on every
  `wallust run` from the templates in `wallust/wallust/templates/`.

- **Plain i3lock vs i3lock-color**: the lock script uses `i3lock` from
  `$PATH`. Make sure i3lock-color was actually installed to
  `/usr/bin/i3lock`, otherwise the `--time-color` / `-S 1` flags will
  cause an error. `i3lock --version` should mention "Raymond Li".

---

## 11. What's NOT here (Wayland-only, deferred)

`hypr`, `waybar`, `swaync`, `wlogout`, `swappy`, `quickshell`, `Kvantum`.
Stowing these on Pop is pointless until/unless Hyprland gets reasonable
to install — track the original `arch-hyprland` branch for those.
