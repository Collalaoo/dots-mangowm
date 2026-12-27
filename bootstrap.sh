#!/usr/bin/env bash
set -e

# ── dots-mangowm bootstrap ─────────────────────────────────────────
# Run: bash <(curl -fsSL https://raw.githubusercontent.com/Collalaoo/dots-mangowm/main/bootstrap.sh)
# (fish has no process substitution: curl -s URL | bash also works)
# Backup existing configs into one tar.xz: add --backup-configs
#   curl -s https://raw.githubusercontent.com/Collalaoo/dots-mangowm/main/bootstrap.sh | bash -s -- --backup-configs
#
# Arch: packaged/AUR installs. Fedora/Void: distro packages.
# Debian/openSUSE/Gentoo: packaged where available, source builds otherwise.
# NixOS: prints the flake snippet and only copies configs (imperative
# installs are not a thing there).
# ────────────────────────────────────────────────────────────────────

REPO="Collalaoo/dots-mangowm"
DOTDIR="$HOME/.dotfiles"
BUILD_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/dots-mangowm-build"
BACKUP_CONFIGS=0

for arg in "$@"; do
  case "$arg" in
    --backup-configs|--backup) BACKUP_CONFIGS=1 ;;
    -h|--help)
      echo "Usage: bootstrap.sh [--backup-configs]"
      echo "  --backup-configs  pack existing config dirs into a single tar.xz before replacing"
      exit 0 ;;
  esac
done

RED='\033[0;31m'; GREEN='\033[0;32m'; CYAN='\033[0;36m'; NC='\033[0m'
info()  { echo -e "${CYAN}::${NC} $1"; }
ok()    { echo -e "${GREEN}==>${NC} $1"; }
err()   { echo -e "${RED}!!${NC} $1"; exit 1; }
have()  { command -v "$1" >/dev/null 2>&1; }

# ── distro detection ────────────────────────────────────────────────
detect_pkg() {
  if   command -v pikman &>/dev/null; then echo "pikaos"
  elif command -v pacman &>/dev/null; then echo "arch"
  elif command -v dnf    &>/dev/null; then echo "fedora"
  elif command -v zypper &>/dev/null; then echo "opensuse"
  elif command -v apt-get &>/dev/null; then echo "debian"
  elif command -v xbps-install &>/dev/null; then echo "void"
  elif command -v emerge &>/dev/null; then echo "gentoo"
  elif command -v nix-env &>/dev/null || [ -f /etc/nixos/configuration.nix ]; then echo "nixos"
  else echo "unknown"; fi
}

# ── source builds (fallback where no distro package exists) ────────
# Mango needs wlroots 0.20 + scenefx 0.5 built first (upstream docs).
build_mangowm_source() {
  info "Building MangoWM from source (wlroots 0.20.2 + scenefx 0.5 + mango)..."
  mkdir -p "$BUILD_DIR"
  cd "$BUILD_DIR"
  if ! pkg-config --exists wlroots-0.20 2>/dev/null; then
    rm -rf wlroots && git clone -b 0.20.2 --depth 1 https://gitlab.freedesktop.org/wlroots/wlroots.git
    meson setup wlroots/build wlroots -Dprefix=/usr
    sudo ninja -C wlroots/build install
  fi
  if ! pkg-config --exists scenefx-0.5 2>/dev/null; then
    rm -rf scenefx && git clone -b 0.5 --depth 1 https://github.com/wlrfx/scenefx.git
    meson setup scenefx/build scenefx -Dprefix=/usr
    sudo ninja -C scenefx/build install
  fi
  sudo ldconfig 2>/dev/null || true
  rm -rf mango && git clone -b 0.19.21 --depth 1 https://github.com/mangowm/mango.git
  meson setup mango/build mango -Dprefix=/usr
  sudo ninja -C mango/build install
  cd - >/dev/null
}

build_quickshell_source() {
  info "Building Quickshell from source..."
  mkdir -p "$BUILD_DIR"
  cd "$BUILD_DIR"
  rm -rf quickshell && git clone --depth 1 https://git.outfoxxed.me/quickshell/quickshell.git
  cmake -B quickshell/build -S quickshell -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local
  cmake --build quickshell/build -j"$(nproc)"
  sudo cmake --install quickshell/build
  cd - >/dev/null
}

# Build-only deps per distro (source-build fallback path).
install_build_deps() {
  case "$1" in
    debian|pikaos)
      sudo apt-get install -y --no-install-recommends \
        meson ninja-build gcc pkgconf cmake pkg-config git \
        libwayland-dev wayland-protocols libinput-dev libdrm-dev libxkbcommon-dev \
        libpixman-1-dev libdisplay-info-dev libliftoff-dev hwdata libseat-dev \
        libpcre2-dev libpango1.0-dev libcjson-dev xwayland \
        libxcb1-dev libxcb-icccm4-dev libxcb-randr0-dev \
        libgbm-dev libegl-dev libgles2-mesa-dev libudev-dev \
        qt6-base-dev qt6-base-private-dev qt6-declarative-dev qt6-declarative-private-dev \
        qt6-tools-dev qt6-wayland-dev qt6-wayland-private-dev qt6-shadertools-dev \
        qt6-svg-dev libqt6quickcontrols2-dev libpolkit-qt6-1-dev libpolkit-agent-1-dev \
        libjemalloc-dev libpam-dev libglib2.0-dev spirv-tools libcli11-dev \
        || info "Some build deps unavailable on this Debian release — source build may fail; see docs"
      ;;
    fedora)
      sudo dnf install -y \
        meson ninja-build gcc pkgconf-pkgconfig cmake git \
        wayland-devel wayland-protocols-devel libinput-devel libdrm-devel \
        libxkbcommon-devel pixman-devel libdisplay-info-devel libliftoff-devel \
        hwdata seatd-devel pcre2-devel pango-devel cjson-devel xorg-xwayland \
        libxcb-devel libgbm-devel libglvnd-devel libudev-devel \
        qt6-qtbase-devel qt6-qtbase-private-devel qt6-qtdeclarative-devel \
        qt6-qtdeclarative-private-devel qt6-qttools-devel qt6-qtwayland-devel \
        qt6-qtshadertools-devel qt6-qtsvg-devel polkit-qt6-devel \
        jemalloc-devel pam-devel glib2-devel spirv-tools cli11-devel \
        || info "Some build deps unavailable — source build may fail; see docs"
      ;;
    opensuse)
      sudo zypper install -y --no-recommends \
        meson ninja gcc pkg-config cmake git \
        wayland-devel wayland-protocols-devel libinput-devel libdrm-devel \
        libxkbcommon-devel pixman-devel libdisplay-info-devel libliftoff-devel \
        hwdata seatd-devel pcre2-devel pango-devel cjson-devel xorg-x11-server-xwayland \
        libxcb-devel Mesa-libgbm-devel libglvnd-devel libudev-devel \
        qt6-base-devel qt6-declarative-devel qt6-wayland-devel qt6-shadertools-devel \
        qt6-svg-devel libdrm-devel polkit-qt6-devel libjemalloc-devel pam-devel \
        glib2-devel spirv-tools cli11-devel \
        || info "Some build deps unavailable — source build may fail; see docs"
      ;;
    void)
      sudo xbps-install -y \
        meson ninja gcc pkgconf cmake git \
        wayland-devel wayland-protocols libinput-devel libdrm-devel \
        libxkbcommon-devel pixman-devel libdisplay-info-devel libliftoff-devel \
        hwdata seatd-devel pcre2-devel pango-devel cjson-devel xorg-server-xwayland \
        libxcb-devel libgbm-devel libglvnd-devel libudev-devel \
        qt6-base-devel qt6-declarative-devel qt6-wayland-devel qt6-shadertools-devel \
        qt6-svg-devel libdrm-devel polkit-qt6-devel jemalloc-devel pam-devel \
        glib-devel spirv-tools cli11-devel \
        || info "Some build deps unavailable — source build may fail; see docs"
      ;;
    gentoo)
      sudo emerge \
        dev-build/meson dev-build/ninja dev-util/cmake \
        dev-libs/wayland wayland-protocols dev-libs/libinput x11-libs/libdrm \
        x11-libs/libxkbcommon x11-libs/pixman dev-libs/libdisplay-info \
        sys-apps/hwdata sys-lib/seatd dev-libs/libpcre2 x11-libs/pango \
        dev-libs/cjson x11-base/xwayland x11-libs/libxcb \
        dev-qt/qtbase:6 dev-qt/qtdeclarative:6 dev-qt/qtwayland:6 \
        dev-qt/qtshadertools:6 dev-qt/qtsvg:6 kde-frameworks/polkit-qt \
        dev-libs/jemalloc sys-libs/pam dev-libs/glib dev-util/spirv-tools dev-cpp/cli11 \
        || info "Some build deps unavailable — source build may fail; see docs"
      ;;
  esac
}

install_mangowm() {
  info "Installing MangoWM..."
  case "$1" in
    arch)
      if sudo pacman -S --needed --noconfirm mangowm 2>/dev/null; then return 0; fi
      info "mangowm not in repos (or install failed), falling back to AUR mangowm-git"
      if have paru; then paru -S --needed mangowm-git
      elif have yay; then yay -S --needed mangowm-git
      else
        sudo pacman -S --needed --noconfirm base-devel git
        rm -rf /tmp/mangowm && git clone https://aur.archlinux.org/mangowm-git.git /tmp/mangowm
        (cd /tmp/mangowm && makepkg -si --noconfirm)
      fi
      ;;
    fedora)
      if sudo dnf install -y mango; then
        # Fedora 44+ splits the mmsg IPC client into mango-contrib
        sudo dnf install -y mango-contrib >/dev/null 2>&1 || true
        return 0
      fi
      info "mango package unavailable, building from source"; install_build_deps fedora; build_mangowm_source
      ;;
    void)
      if sudo xbps-install -y mangowc; then return 0; fi
      info "mangowc package unavailable, building from source"; install_build_deps void; build_mangowm_source
      ;;
    pikaos)
      if pikman install mangowm; then return 0; fi
      info "pikman mangowm failed, building from source"; install_build_deps debian; build_mangowm_source
      ;;
    gentoo)
      sudo emerge eselect-repository || true
      sudo eselect repository enable guru || true
      sudo emerge --sync guru || true
      echo "gui-wm/mangowm **" | sudo tee -a /etc/portage/package.accept_keywords/mangowm >/dev/null
      echo "gui-libs/scenefx **" | sudo tee -a /etc/portage/package.accept_keywords/mangowm >/dev/null
      if sudo emerge gui-wm/mangowm; then return 0; fi
      err "Gentoo: gui-wm/mangowm install failed — see https://github.com/mangowm/mango (Gentoo/GURU section) and re-run"
      ;;
    debian|opensuse)
      install_build_deps "$1"; build_mangowm_source
      ;;
    nixos)
      info "NixOS: add to your flake — inputs.mangowm.url = \"github:mangowm/mango\", module inputs.mangowm.nixosModules.mango, programs.mango.enable = true;"
      info "Continuing with configs only."
      ;;
    *)
      err "Unknown distro '$1' — install MangoWM manually (https://github.com/mangowm/mango), then re-run"
      ;;
  esac
}

install_quickshell() {
  info "Installing Quickshell..."
  case "$1" in
    arch)
      if have paru; then paru -S --needed quickshell-git
      elif have yay; then yay -S --needed quickshell-git
      else
        rm -rf /tmp/quickshell && git clone https://aur.archlinux.org/quickshell-git.git /tmp/quickshell
        (cd /tmp/quickshell && makepkg -si --noconfirm)
      fi
      ;;
    fedora)
      if sudo dnf install -y quickshell; then return 0; fi
      info "quickshell package unavailable, building from source"; install_build_deps fedora; build_quickshell_source
      ;;
    debian|pikaos)
      if sudo apt-get install -y quickshell; then return 0; fi
      info "quickshell package unavailable (needs newer Debian?), building from source"; install_build_deps debian; build_quickshell_source
      ;;
    opensuse)
      if sudo zypper install -y quickshell; then return 0; fi
      info "quickshell package unavailable, building from source"; install_build_deps opensuse; build_quickshell_source
      ;;
    void)
      if sudo xbps-install -y quickshell; then return 0; fi
      info "quickshell package unavailable, building from source"; install_build_deps void; build_quickshell_source
      ;;
    gentoo)
      install_build_deps gentoo; build_quickshell_source
      ;;
    nixos)
      info "NixOS: add pkgs.quickshell to your environment.systemPackages (see mangowm flake docs)."
      ;;
    *)
      err "Unknown distro '$1' — install Quickshell manually (https://quickshell.outfoxxed.me/), then re-run"
      ;;
  esac
}

# Runtime deps. Core list is one transaction where names are well known;
# extras are installed one-by-one so one missing name can't sink the rest.
install_deps() {
  info "Installing dependencies..."
  case "$1" in
    arch)
      sudo pacman -S --needed --noconfirm \
        foot kitty fuzzel swaylock swayidle wl-clipboard cliphist mpvpaper \
        playerctl brightnessctl grim slurp hyprpicker matugen \
        wireplumber easyeffects gnome-keyring psmisc libnotify xdg-utils starship eza \
        ddcutil ydotool dbus \
        python python-pip gobject-introspection wlsunset jq
      ;;
    fedora)
      sudo dnf install -y \
        foot kitty fuzzel swaylock swayidle wl-clipboard playerctl \
        brightnessctl grim slurp jq wlsunset python3 git \
        wireplumber easyeffects gnome-keyring psmisc libnotify xdg-utils starship eza \
        || info "Some core deps unavailable — install manually (names may differ)"
      for p in cliphist hyprpicker matugen ddcutil ydotool; do sudo dnf install -y "$p" >/dev/null 2>&1 || true; done
      ;;
    debian|pikaos)
      sudo apt-get update -qq || true
      sudo apt-get install -y --no-install-recommends \
        foot kitty fuzzel swaylock swayidle wl-clipboard playerctl \
        brightnessctl grim slurp jq wlsunset python3 python3-pip git \
        wireplumber easyeffects gnome-keyring psmisc xdg-utils \
        || info "Some core deps unavailable on this release — install manually"
      for p in cliphist hyprpicker libnotify-bin ddcutil ydotool starship eza; do sudo apt-get install -y "$p" >/dev/null 2>&1 || true; done
      ;;
    opensuse)
      sudo zypper install -y --no-recommends \
        foot kitty fuzzel swaylock swayidle wl-clipboard playerctl \
        brightnessctl grim slurp jq wlsunset python3 git \
        wireplumber easyeffects gnome-keyring psmisc xdg-utils \
        || info "Some core deps unavailable — install manually"
      for p in cliphist hyprpicker libnotify ddcutil ydotool; do sudo zypper install -y "$p" >/dev/null 2>&1 || true; done
      ;;
    void)
      sudo xbps-install -y \
        foot kitty fuzzel swaylock swayidle wl-clipboard playerctl \
        brightnessctl grim slurp jq wlsunset python3 git \
        wireplumber easyeffects gnome-keyring psmisc libnotify xdg-utils starship eza \
        || info "Some core deps unavailable — install manually"
      for p in cliphist hyprpicker matugen ddcutil ydotool; do sudo xbps-install -y "$p" >/dev/null 2>&1 || true; done
      ;;
    gentoo)
      sudo emerge \
        gui-apps/foot x11-terms/kitty gui-apps/fuzzel gui-apps/swaylock \
        gui-apps/swayidle gui-apps/grim gui-apps/slurp gui-apps/hyprpicker \
        gui-apps/wl-clipboard media-sound/playerctl sys-power/brightnessctl \
        app-misc/jq gui-apps/wlsunset dev-lang/python dev-vcs/git \
        media-sound/wireplumber media-sound/easyeffects gnome-base/gnome-keyring app-shells/starship app-misc/eza \
        sys-process/psmisc x11-libs/libnotify \
        || info "Some core deps unavailable — install manually (Gentoo names vary; cliphist/matugen live in GURU)"
      ;;
    nixos)
      info "NixOS: add the runtime tools to environment.systemPackages (foot kitty fuzzel swaylock swayidle wl-clipboard cliphist playerctl brightnessctl grim slurp hyprpicker jq wlsunset matugen wireplumber easyeffects gnome-keyring psmisc libnotify xdg-utils starship eza)."
      return 0
      ;;
    *)
      info "Please install: foot, kitty, fuzzel, swaylock, swayidle, wl-clipboard, cliphist, playerctl, brightnessctl, grim, slurp, jq, wlsunset, wireplumber (wpctl), easyeffects, gnome-keyring, psmisc (killall), libnotify, xdg-utils, ddcutil, ydotool"
      return 0
      ;;
  esac
  # matugen fallback: PyPI package, user-installable everywhere.
  if ! have matugen; then
    python3 -m pip install --user matugen >/dev/null 2>&1 \
      && info "matugen installed via pip (--user); make sure ~/.local/bin is on PATH" \
      || info "matugen not installed — install it manually (Arch/Fedora/Void repos or: pip install --user matugen)"
  fi
}

backup_existing_configs() {
  local stamp archive tmp
  stamp=$(date +%Y%m%d-%H%M%S)
  archive="$HOME/dots-mangowm-config-backup-${stamp}.tar.xz"
  tmp=$(mktemp -d)
  local found=0
  for dir in mango quickshell foot kitty fuzzel matugen mpv wlogout swaylock fish fontconfig xdg-desktop-portal; do
    local target="$HOME/.config/$dir"
    if [ -e "$target" ]; then
      mkdir -p "$tmp/.config"
      cp -a "$target" "$tmp/.config/$dir"
      found=1
    fi
  done
  if [ "$found" -eq 0 ]; then
    rm -rf "$tmp"
    info "No existing configs to back up"
    return 0
  fi
  if tar -C "$tmp" -cJf "$archive" .config; then
    ok "Existing configs backed up → $archive"
  else
    rm -rf "$tmp"
    err "Failed to create config backup archive"
  fi
  rm -rf "$tmp"
}

link_configs() {
  info "Copying configs..."
  mkdir -p "$HOME/.config"
  if [ "$BACKUP_CONFIGS" -eq 1 ]; then
    backup_existing_configs
  fi
  for dir in mango quickshell foot kitty fuzzel matugen mpv wlogout swaylock fish fontconfig xdg-desktop-portal; do
    local target="$HOME/.config/$dir"
    if [ -e "$target" ] || [ -L "$target" ]; then
      if [ "$BACKUP_CONFIGS" -eq 1 ]; then
        rm -rf "$target"
      else
        local bak="$target.bak.$(date +%s)"
        mv "$target" "$bak"
        info "  Backed up $target → $bak"
      fi
    fi
    if ! cp -r "$DOTDIR/dots/.config/$dir" "$target"; then
      info "  WARNING: failed to copy $dir from $DOTDIR/dots/.config/$dir - check the source exists in the clone"
    fi
  done
  # Helper scripts live inside the quickshell tree (scripts/mango/); nothing
  # needs to be copied to ~/.config/hypr any more.
  # Starter wallpapers: also seed ~/Pictures/Wallpapers (the wallpaper
  # selector's default folder) without overwriting existing files.
  mkdir -p "$HOME/Pictures/Wallpapers"
  cp -n "$DOTDIR/dots/.config/quickshell/ii/assets/images/"*.jpg "$HOME/Pictures/Wallpapers/" 2>/dev/null || true
  ok "Configs copied!"
}

ensure_qs_alias() {
  # Every bind/autostart in the configs invokes the shell as `qs`.
  # Some packages ship only the `quickshell` binary — alias it if needed.
  if ! have qs && have quickshell; then
    if sudo ln -sf "$(command -v quickshell)" /usr/local/bin/qs 2>/dev/null; then
      info "Created /usr/local/bin/qs -> $(command -v quickshell)"
    else
      info "Could not create qs symlink — shell binds call qs; fix: sudo ln -s $(command -v quickshell) /usr/local/bin/qs"
    fi
  fi
}

install_mango_settings() {
  # Optional Rust helper from tools/mango-settings (std-only, builds offline).
  if ! have cargo; then
    info "cargo not found — trying to install Rust toolchain for mango-settings"
    case "$DISTRO" in
      arch)     sudo pacman -S --needed --noconfirm rust >/dev/null 2>&1 || true ;;
      fedora)   sudo dnf install -y cargo >/dev/null 2>&1 || true ;;
      debian|pikaos) sudo apt-get install -y cargo >/dev/null 2>&1 || true ;;
      opensuse) sudo zypper install -y cargo >/dev/null 2>&1 || true ;;
      void)     sudo xbps-install -y cargo >/dev/null 2>&1 || true ;;
      gentoo)   sudo emerge dev-lang/rust >/dev/null 2>&1 || true ;;
      *)        : ;;
    esac
  fi
  if ! have cargo; then
    info "Skipping mango-settings build (no cargo) — build it later: (cd ~/.dotfiles/tools/mango-settings && cargo build --release)"
    return 0
  fi
  info "Building mango-settings..."
  if (cd "$DOTDIR/tools/mango-settings" && cargo build --release); then
    mkdir -p "$HOME/.local/bin"
    if cp "$DOTDIR/tools/mango-settings/target/release/mango-settings" "$HOME/.local/bin/mango-settings" 2>/dev/null; then
      ok "mango-settings installed to ~/.local/bin/mango-settings"
    else
      info "mango-settings build succeeded but copy failed — binary at ~/.dotfiles/tools/mango-settings/target/release/"
    fi
  else
    info "mango-settings build failed — skipped (non-fatal)"
  fi
}

validate_config() {
  if have mango; then
    if mango -c "$HOME/.config/mango/config.conf" -p >/dev/null 2>&1; then
      ok "MangoWM config validated (mango -p)"
    else
      info "Config validation FAILED — check with: mango -c ~/.config/mango/config.conf -p"
    fi
  fi
}

# ── main ────────────────────────────────────────────────────────────
echo ""
echo -e "${CYAN}══════════════════════════════════${NC}"
echo -e "${CYAN}  dots-mangowm bootstrap${NC}"
echo -e "${CYAN}  Port of end-4/dots-hyprland → MangoWM${NC}"
echo -e "${CYAN}══════════════════════════════════${NC}"
echo ""

DISTRO=$(detect_pkg)
info "Detected: ${DISTRO}"

# clone / update
if [ -d "$DOTDIR/.git" ]; then
  info "Updating existing dotfiles..."
  (cd "$DOTDIR" && git pull)
else
  info "Cloning ${REPO}..."
  git clone --depth 1 "https://github.com/${REPO}.git" "$DOTDIR"
fi

install_mangowm "$DISTRO"
install_quickshell "$DISTRO"
ensure_qs_alias
install_deps "$DISTRO"
link_configs
install_mango_settings
validate_config

echo ""
ok "Done! Start MangoWM (session 'MangoWM' in your display manager, or TTY: mango)"
echo "  The shell auto-starts via exec_once in ~/.config/mango/config.conf"
echo "  Reload compositor: mmsg dispatch reload_config"
echo "  Keybind cheatsheet: Super + /"
echo "  Terminal:           Super + Enter"
echo "  App launcher:       Super + Space"
echo "  Mango settings editor: mango-settings (interactive), e.g. mango-settings --file ~/.config/mango/General.conf"
