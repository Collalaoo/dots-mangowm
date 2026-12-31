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
        libpam-dev libglib2.0-dev \
        || info "Some build deps unavailable on this Debian release — source build may fail; see docs"
      ;;
    fedora)
      sudo dnf install -y \
        meson ninja-build gcc pkgconf-pkgconfig cmake git \
        wayland-devel wayland-protocols-devel libinput-devel libdrm-devel \
        libxkbcommon-devel pixman-devel libdisplay-info-devel libliftoff-devel \
        hwdata seatd-devel pcre2-devel pango-devel cjson-devel xorg-xwayland \
        libxcb-devel libgbm-devel libglvnd-devel libudev-devel \
        pam-devel glib2-devel \
        || info "Some build deps unavailable — source build may fail; see docs"
      ;;
    opensuse)
      sudo zypper install -y --no-recommends \
        meson ninja gcc pkg-config cmake git \
        wayland-devel wayland-protocols-devel libinput-devel libdrm-devel \
        libxkbcommon-devel pixman-devel libdisplay-info-devel libliftoff-devel \
        hwdata seatd-devel pcre2-devel pango-devel cjson-devel xorg-x11-server-xwayland \
        libxcb-devel Mesa-libgbm-devel libglvnd-devel libudev-devel \
        pam-devel glib2-devel \
        || info "Some build deps unavailable — source build may fail; see docs"
      ;;
    void)
      sudo xbps-install -y \
        meson ninja gcc pkgconf cmake git \
        wayland-devel wayland-protocols libinput-devel libdrm-devel \
        libxkbcommon-devel pixman-devel libdisplay-info-devel libliftoff-devel \
        hwdata seatd-devel pcre2-devel pango-devel cjson-devel xorg-server-xwayland \
        libxcb-devel libgbm-devel libglvnd-devel libudev-devel \
        pam-devel glib-devel \
        || info "Some build deps unavailable — source build may fail; see docs"
      ;;
    gentoo)
      sudo emerge \
        dev-build/meson dev-build/ninja dev-util/cmake \
        dev-libs/wayland wayland-protocols dev-libs/libinput x11-libs/libdrm \
        x11-libs/libxkbcommon x11-libs/pixman dev-libs/libdisplay-info \
        sys-apps/hwdata sys-libs/seatd dev-libs/libpcre2 x11-libs/pango \
        dev-libs/cjson x11-base/xwayland x11-libs/libxcb \
        sys-libs/pam dev-libs/glib \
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
      if have paru && paru -S --needed mangowm-git; then return 0; fi
      if have yay && yay -S --needed mangowm-git; then return 0; fi
      if sudo pacman -S --needed --noconfirm base-devel git \
        && rm -rf /tmp/mangowm && git clone https://aur.archlinux.org/mangowm-git.git /tmp/mangowm \
        && (cd /tmp/mangowm && makepkg -si --noconfirm); then
        return 0
      else
        info "mangowm AUR fallback failed — install mangowm (AUR mangowm-git) manually after bootstrap"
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

install_end4pc() {
  info "Installing end4pC (native shell)..."
  END4PC_DIR="$HOME/.config/end4pC"
  END4PC_BUILD_FAILED=0
  END4PC_MANUAL=0
  case "$1" in
    nixos)
      info "NixOS: end4pC is not built by this script. Clone https://github.com/pctrade/end4pC to ~/.config/end4pC, install the build deps from installer/packages/, then: cd ~/.config/end4pC && meson setup build && ninja -C build"
      END4PC_MANUAL=1
      return 0
      ;;
    arch|fedora|void|debian|pikaos|opensuse|gentoo)
      ;;
    *)
      err "Unknown distro '$1' — clone https://github.com/pctrade/end4pC to ~/.config/end4pC and build manually"
      ;;
  esac

  if [ -d "$END4PC_DIR/.git" ]; then
    info "end4pC present at $END4PC_DIR — update with: ~/.config/end4pC/build/end4pC update"
  elif [ -e "$END4PC_DIR" ]; then
    echo -e "${RED}WARNING:${NC} $END4PC_DIR exists and is not a git clone — move it aside and re-run"
    END4PC_BUILD_FAILED=1
    return 0
  else
    if ! git clone https://github.com/pctrade/end4pC.git "$END4PC_DIR"; then
      info "WARNING: failed to clone end4pC — shell will not be installed"
      END4PC_BUILD_FAILED=1
      return 0
    fi
  fi

  # Build deps per distro: mandatory core in one guarded transaction, then
  # optional app libs one-by-one so one missing name can't sink the core.
  case "$1" in
    arch)
      sudo pacman -S --needed --noconfirm \
        meson ninja gcc pkgconf wayland wayland-protocols wlr-protocols \
        cairo pango gdk-pixbuf2 librsvg libxkbcommon pam systemd-libs \
        fontconfig glib2 \
        || info "Some core end4pC build deps unavailable — the build may fail"
      for p in ffmpeg taglib pipewire poppler-glib poppler libvterm mpv libjxl; do
        sudo pacman -S --needed --noconfirm "$p" >/dev/null 2>&1 || true
      done
      ;;
    fedora)
      sudo dnf install -y \
        meson ninja-build gcc-c++ pkgconf-pkg-config wayland-devel wayland-protocols-devel \
        wlr-protocols-devel cairo-devel pango-devel gdk-pixbuf2-devel librsvg2-devel \
        libxkbcommon-devel pam-devel systemd-devel fontconfig-devel glib2-devel \
        || info "Some core end4pC build deps unavailable — the build may fail"
      for p in ffmpeg-free-devel taglib-devel pipewire-devel poppler-glib-devel poppler-devel libvterm-devel mpv-devel libjxl-devel; do
        sudo dnf install -y "$p" >/dev/null 2>&1 || true
      done
      ;;
    void)
      sudo xbps-install -y \
        meson ninja gcc pkg-config wayland-devel wayland-protocols cairo-devel pango-devel \
        gdk-pixbuf-devel librsvg-devel libxkbcommon-devel pam-devel elogind-devel \
        fontconfig-devel glib-devel \
        || info "Some core end4pC build deps unavailable — the build may fail"
      for p in ffmpeg-devel taglib-devel pipewire-devel poppler-glib-devel poppler-devel libvterm-devel mpv-devel libjxl-devel; do
        sudo xbps-install -y "$p" >/dev/null 2>&1 || true
      done
      ;;
    debian|pikaos)
      sudo apt-get install -y --no-install-recommends \
        meson ninja-build gcc g++ pkg-config wayland-protocols libwayland-dev \
        libcairo2-dev libpango1.0-dev libgdk-pixbuf-2.0-dev librsvg2-dev \
        libxkbcommon-dev libpam0g-dev libsystemd-dev libfontconfig-dev libglib2.0-dev libgl-dev \
        || info "Some core end4pC build deps unavailable — the build may fail"
      for p in libavcodec-dev libavformat-dev libavutil-dev libswresample-dev libtag1-dev libpipewire-0.3-dev libpoppler-glib-dev libpoppler-dev libvterm-dev libmpv-dev libjxl-dev; do
        sudo apt-get install -y "$p" >/dev/null 2>&1 || true
      done
      ;;
    opensuse)
      sudo zypper install -y --no-recommends \
        meson ninja gcc gcc-c++ pkg-config wayland-devel wayland-protocols-devel \
        wlr-protocols-devel cairo-devel pango-devel gdk-pixbuf-devel librsvg-devel \
        libxkbcommon-devel pam-devel systemd-devel fontconfig-devel glib2-devel libglvnd-devel \
        || info "Some core end4pC build deps unavailable — the build may fail"
      for p in ffmpeg-devel taglib-devel pipewire-devel poppler-glib-devel poppler-devel libvterm-devel mpv-devel libjxl-devel; do
        sudo zypper install -y --no-recommends "$p" >/dev/null 2>&1 || true
      done
      ;;
    gentoo)
      sudo emerge \
        dev-build/meson dev-build/ninja dev-util/pkgconf dev-libs/wayland \
        dev-libs/wayland-protocols gui-libs/wlr-protocols x11-libs/cairo x11-libs/pango \
        x11-libs/gdk-pixbuf gnome-base/librsvg x11-libs/libxkbcommon sys-libs/pam \
        sys-apps/systemd media-libs/fontconfig dev-libs/glib x11-libs/libGL \
        || info "Some core end4pC build deps unavailable (Gentoo names vary) — the build may fail"
      for p in media-video/ffmpeg media-libs/taglib media-video/pipewire 'app-text/poppler[glib]' media-libs/libvterm media-video/mpv media-libs/libjxl; do
        sudo emerge "$p" >/dev/null 2>&1 || true
      done
      ;;
  esac

  # wayland-protocols >= 1.37 is required by end4pC's protocols; warn early (non-fatal).
  if have pkg-config && pkg-config --exists wayland-protocols 2>/dev/null && \
     ! pkg-config --atleast-version=1.37 wayland-protocols 2>/dev/null; then
    info "wayland-protocols >= 1.37 is required by end4pC (found $(pkg-config --modversion wayland-protocols)) — upgrade it (source: https://gitlab.freedesktop.org/wayland/wayland-protocols) or the build will fail"
  fi

  if [ -f "$END4PC_DIR/build/build.ninja" ]; then
    info "end4pC build directory already configured — using ninja"
  elif [ -d "$END4PC_DIR/build" ]; then
    (cd "$END4PC_DIR" && meson setup --reconfigure build) || END4PC_BUILD_FAILED=1
  else
    (cd "$END4PC_DIR" && meson setup build) || END4PC_BUILD_FAILED=1
  fi
  if [ "$END4PC_BUILD_FAILED" -eq 0 ]; then
    ninja -C "$END4PC_DIR/build" || END4PC_BUILD_FAILED=1
  fi
  if [ "$END4PC_BUILD_FAILED" -eq 1 ]; then
    info "end4pC build failed — continuing (non-fatal)"
  else
    ok "end4pC built at $END4PC_DIR/build/end4pC"
    mkdir -p "$HOME/.local/bin" && ln -sf "$END4PC_DIR/build/end4pC" "$HOME/.local/bin/end4pC" \
      || info "could not link ~/.local/bin/end4pC"
    case ":$PATH:" in
      *":$HOME/.local/bin:"*) ;;
      *) info "~/.local/bin is not in your PATH — add it to run the end4pC command by name" ;;
    esac
    if [ -x "$END4PC_DIR/scripts/install-desktop-entries.sh" ]; then
      sh "$END4PC_DIR/scripts/install-desktop-entries.sh" >/dev/null 2>&1 \
        || info "desktop entries not installed — run $END4PC_DIR/scripts/install-desktop-entries.sh manually"
    fi
  fi
}

# Runtime deps. Core list is one transaction where names are well known;
# extras are installed one-by-one so one missing name can't sink the rest.
install_deps() {
  info "Installing dependencies..."
  case "$1" in
    arch)
      sudo pacman -S --needed --noconfirm \
        foot kitty fuzzel swaylock swayidle wl-clipboard cliphist \
        playerctl brightnessctl grim slurp hyprpicker matugen \
        wireplumber easyeffects gnome-keyring psmisc libnotify xdg-utils starship eza \
        ddcutil ydotool dbus \
        python python-pip gobject-introspection wlsunset jq \
        wf-recorder swappy tesseract tesseract-data-eng zxing-cpp wtype fd glib2 \
        || info "Some core deps unavailable — install manually"
      for p in qrencode udisks2 zenity yt-dlp libcanberra libsecret xdg-user-dirs \
        networkmanager bluez upower power-profiles-daemon gsettings-desktop-schemas dconf; do
        sudo pacman -S --needed --noconfirm "$p" >/dev/null 2>&1 || true
      done
      ;;
    fedora)
      sudo dnf install -y \
        foot kitty fuzzel swaylock swayidle wl-clipboard playerctl \
        brightnessctl grim slurp jq wlsunset python3 git \
        wireplumber easyeffects gnome-keyring psmisc libnotify xdg-utils starship eza \
        wf-recorder swappy tesseract tesseract-langpack-eng zxing-cpp wtype fd-find \
        || info "Some core deps unavailable — install manually (names may differ)"
      for p in cliphist hyprpicker matugen ddcutil ydotool \
        qrencode udisks2 zenity yt-dlp libcanberra libsecret xdg-user-dirs \
        NetworkManager bluez upower power-profiles-daemon gsettings-desktop-schemas dconf glib2; do
        sudo dnf install -y "$p" >/dev/null 2>&1 || true
      done
      ;;
    debian|pikaos)
      sudo apt-get update -qq || true
      sudo apt-get install -y --no-install-recommends \
        foot kitty fuzzel swaylock swayidle wl-clipboard playerctl \
        brightnessctl grim slurp jq wlsunset python3 python3-pip git \
        wireplumber easyeffects gnome-keyring psmisc xdg-utils \
        wf-recorder swappy tesseract-ocr tesseract-ocr-eng \
        || info "Some core deps unavailable on this release — install manually"
      for p in cliphist hyprpicker libnotify-bin ddcutil ydotool starship eza zxing-cpp wtype fd-find \
        qrencode udisks2 zenity yt-dlp libcanberra0 libcanberra-gtk3-module libsecret-tools \
        xdg-user-dirs network-manager bluez upower power-profiles-daemon \
        gsettings-desktop-schemas dconf-cli libglib2.0-bin; do
        sudo apt-get install -y "$p" >/dev/null 2>&1 || true
      done
      ;;
    opensuse)
      sudo zypper install -y --no-recommends \
        foot kitty fuzzel swaylock swayidle wl-clipboard playerctl \
        brightnessctl grim slurp jq wlsunset python3 git \
        wireplumber easyeffects gnome-keyring psmisc xdg-utils \
        wf-recorder swappy tesseract zxing-cpp wtype fd \
        || info "Some core deps unavailable — install manually"
      for p in cliphist hyprpicker libnotify ddcutil ydotool tesseract-ocr-eng \
        qrencode udisks2 zenity yt-dlp libcanberra0 libsecret xdg-user-dirs \
        NetworkManager bluez upower power-profiles-daemon gsettings-desktop-schemas dconf glib2; do
        sudo zypper install -y --no-recommends "$p" >/dev/null 2>&1 || true
      done
      ;;
    void)
      sudo xbps-install -y \
        foot kitty fuzzel swaylock swayidle wl-clipboard playerctl \
        brightnessctl grim slurp jq wlsunset python3 git \
        wireplumber easyeffects gnome-keyring psmisc libnotify xdg-utils starship eza \
        wf-recorder swappy tesseract tesseract-ocr-eng zxing-cpp wtype fd \
        || info "Some core deps unavailable — install manually"
      for p in cliphist hyprpicker matugen ddcutil ydotool \
        qrencode udisks2 zenity yt-dlp libcanberra libsecret xdg-user-dirs \
        NetworkManager bluez upower power-profiles-daemon gsettings-desktop-schemas dconf glib; do
        sudo xbps-install -y "$p" >/dev/null 2>&1 || true
      done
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
      for p in media-video/wf-recorder x11-misc/swappy app-text/tesseract media-gfx/zxing-cpp x11-misc/wtype sys-apps/fd; do
        sudo emerge "$p" >/dev/null 2>&1 || true
      done
      for p in x11-misc/xdg-user-dirs net-misc/networkmanager net-wireless/bluez sys-power/upower \
        sys-power/power-profiles-daemon gnome-base/gsettings-desktop-schemas dev-util/dconf dev-libs/glib \
        dev-libs/libsecret gnome-extra/zenity net-misc/yt-dlp media-libs/libcanberra media-gfx/qrencode sys-fs/udisks; do
        sudo emerge "$p" >/dev/null 2>&1 || true
      done
      ;;
    nixos)
      info "NixOS: add the runtime tools to environment.systemPackages (foot kitty fuzzel swaylock swayidle wl-clipboard cliphist playerctl brightnessctl grim slurp hyprpicker jq wlsunset matugen wireplumber easyeffects gnome-keyring psmisc libnotify xdg-utils starship eza wf-recorder swappy tesseract zxing-cpp wtype fd), plus the shell extras: qrencode udisks2 zenity yt-dlp libcanberra libsecret xdg-user-dirs NetworkManager bluez upower power-profiles-daemon gsettings-desktop-schemas dconf glib."
      return 0
      ;;
    *)
      info "Please install: foot, kitty, fuzzel, swaylock, swayidle, wl-clipboard, cliphist, playerctl, brightnessctl, grim, slurp, jq, wlsunset, wireplumber (wpctl), easyeffects, gnome-keyring, psmisc (killall), libnotify, xdg-utils, ddcutil, ydotool, wf-recorder, swappy, tesseract, zxing-cpp, wtype, fd, plus the shell extras: qrencode, udisks2, zenity, yt-dlp, libcanberra, libsecret, xdg-user-dirs, NetworkManager, bluez, upower, power-profiles-daemon, gsettings-desktop-schemas, dconf, glib"
      return 0
      ;;
  esac
  # Debian installs the fd binary as fdfind; expose it as fd for the shell.
  if ! command -v fd >/dev/null 2>&1 && command -v fdfind >/dev/null 2>&1; then
    sudo ln -sf "$(command -v fdfind)" /usr/local/bin/fd 2>/dev/null || true
  fi
  if ! have matugen; then
    info "matugen not installed — install it from your distro repos (Arch/Fedora/Void) or https://github.com/InioX/matugen"
  fi
}

backup_existing_configs() {
  local stamp archive tmp
  stamp=$(date +%Y%m%d-%H%M%S)
  archive="$HOME/dots-mangowm-config-backup-${stamp}.tar.xz"
  tmp=$(mktemp -d)
  local found=0
  for dir in mango foot kitty fuzzel matugen mpv wlogout swaylock fish fontconfig xdg-desktop-portal; do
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
  for dir in mango foot kitty fuzzel matugen mpv wlogout swaylock fish fontconfig xdg-desktop-portal; do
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
  mkdir -p "$HOME/Pictures/Wallpapers"
  # Starter wallpaper: seed ~/Pictures/Wallpapers from end4pC assets (if cloned).
  if [ -d "$HOME/.config/end4pC/assets/wallpapers" ]; then
    cp -n "$HOME/.config/end4pC/assets/wallpapers/"*.jpg "$HOME/Pictures/Wallpapers/" 2>/dev/null || true
  fi
  ok "Configs copied!"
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
install_end4pc "$DISTRO"
install_deps "$DISTRO"
link_configs
install_mango_settings
validate_config

echo ""
ok "Done! Start MangoWM (session 'MangoWM' in your display manager, or TTY: mango)"
if [ "$END4PC_BUILD_FAILED" -eq 0 ] && [ "$END4PC_MANUAL" -eq 0 ]; then
  echo "  The shell auto-starts via exec_once in ~/.config/mango/config.conf"
fi
echo "  Reload compositor: mmsg dispatch reload_config"
echo "  Terminal:           Super + Enter"
echo "  App launcher:       Super + Space"
echo "  Shell settings:     Super + ,"
if [ "$END4PC_BUILD_FAILED" -eq 0 ] && [ "$END4PC_MANUAL" -eq 0 ]; then
  echo "  Restart shell:      ~/.config/end4pC/build/end4pC restart (or CTRL+SUPER,R)"
fi
echo "  Mango settings editor: mango-settings (interactive), e.g. mango-settings --file ~/.config/mango/General.conf"
if [ "$END4PC_BUILD_FAILED" -eq 1 ]; then
  echo -e "${RED}WARNING: end4pC failed to build — shell will not start. Fix: cd ~/.config/end4pC && meson setup build && ninja -C build${NC}"
elif [ "$END4PC_MANUAL" -eq 1 ]; then
  info "end4pC was not built by this script — build it manually in ~/.config/end4pC; shell autostart will work once build/end4pC exists"
fi
