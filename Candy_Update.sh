#!/bin/bash

# HyprCandy Update Script

#set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
MAGENTA='\033[1;35m'
LIGHT_BLUE='\033[1;34m'
LIGHT_GREEN='\033[1;32m'
LIGHT_RED='\033[1;31m'
NC='\033[0m' # No Color

# Global variables
AUR_HELPER="paru"

# Function to display multicolored ASCII art
show_ascii_art() {
    clear
    echo
    # HyprCandy in gradient colors
    echo -e "${PURPLE}██╗  ██╗██╗   ██╗██████╗ ██████╗  ${MAGENTA}██████╗ █████╗ ███╗   ██╗██████╗ ██╗   ██╗${NC}"
    echo -e "${PURPLE}██║  ██║╚██╗ ██╔╝██╔══██╗██╔══██╗${MAGENTA}██╔════╝██╔══██╗████╗  ██║██╔══██╗╚██╗ ██╔╝${NC}"
    echo -e "${LIGHT_BLUE}███████║ ╚████╔╝ ██████╔╝██████╔╝${CYAN}██║     ███████║██╔██╗ ██║██║  ██║ ╚████╔╝${NC}"
    echo -e "${BLUE}██╔══██║  ╚██╔╝  ██╔═══╝ ██╔══██╗${CYAN}██║     ██╔══██║██║╚██╗██║██║  ██║  ╚██╔╝${NC}"
    echo -e "${BLUE}██║  ██║   ██║   ██║     ██║  ██║${LIGHT_GREEN}╚██████╗██║  ██║██║ ╚████║██████╔╝   ██║${NC}"
    echo -e "${GREEN}╚═╝  ╚═╝   ╚═╝   ╚═╝     ╚═╝  ╚═╝${LIGHT_GREEN} ╚═════╝╚═╝  ╚═╝╚═╝  ╚═══╝╚═════╝    ╚═╝${NC}"
    echo
    # Installer in different colors
    echo -e "${BLUE}██╗███╗   ██╗███████╗████████╗ ${LIGHT_RED}█████╗ ██╗     ██╗     ███████╗██████╗${NC}"
    echo -e "${BLUE}██║████╗  ██║██╔════╝╚══██╔══╝${LIGHT_RED}██╔══██╗██║     ██║     ██╔════╝██╔══██╗${NC}"
    echo -e "${RED}██║██╔██╗ ██║███████╗   ██║   ${LIGHT_RED}███████║██║     ██║     █████╗  ██████╔╝${NC}"
    echo -e "${RED}██║██║╚██╗██║╚════██║   ██║   ${CYAN}██╔══██║██║     ██║     ██╔══╝  ██╔══██╗${NC}"
    echo -e "${LIGHT_RED}██║██║ ╚████║███████║   ██║   ${CYAN}██║  ██║███████╗███████╗███████╗██║  ██║${NC}"
    echo -e "${CYAN}╚═╝╚═╝  ╚═══╝╚══════╝   ╚═╝   ╚═╝  ╚═╝╚══════╝╚══════╝╚══════╝╚═╝  ╚═╝${NC}"
    echo
    # Decorative line with gradient
    echo -e "${PURPLE}════════════════════${MAGENTA}════════════════════${CYAN}════════════════════${YELLOW}═════════${NC}"
    echo -e "${WHITE}                           HyprCandy Update!${NC}"
    echo -e "${PURPLE}════════════════════${MAGENTA}════════════════════${CYAN}════════════════════${YELLOW}═════════${NC}"
    echo
}

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

setup_hyprcandy() {

    print_status "Setting up HyprCandy configuration..."

    # Ensure the chaotic-aur repo is configured so prebuilt AUR packages resolve
    # quickly during updates. Runs only when the repo is absent: fetch/sign the
    # primary key, install the keyring + mirrorlist, append the repo as the LAST
    # section of pacman.conf, then sync so it is usable for this run.
    if ! grep -qE '^[[:space:]]*\[chaotic-aur\]' /etc/pacman.conf; then
        print_status "chaotic-aur not found — configuring keyring, mirrorlist and repo..."
        sudo pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com
        sudo pacman-key --lsign-key 3056513887B78AEB
        sudo pacman -U --noconfirm \
            'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst' \
            'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst'
        printf '\n[chaotic-aur]\nInclude = /etc/pacman.d/chaotic-mirrorlist\n' | sudo tee -a /etc/pacman.conf >/dev/null
        sudo pacman -Sy
    fi

	# Legacy desktop entry will be replaced later with a new version
	rm -rf ~/.local/share/applications/Candy.desktop 

    # Remove previous cached installer
    rm -rf "$USER_HOME/.cache/paru/clone/hyprcandy-plus/"

    # Remove legacy lockscreen
    rm -rf "$USER_HOME/.hyprcandy/.config/quickshell/candylock/"

    print_status "Updating HyprCandy configuration..."

UPDATE_DIR="$USER_HOME/.HCUpdates"
HYPRCANDY_DIR="$USER_HOME/.hyprcandy"

if [ ! -d "$UPDATE_DIR" ]; then
	# Clone fresh copy into store dir — AS THE INVOKING USER. This script runs
	# fully as root under pkexec, and a root-owned ~/.HCUpdates poisons every later
	# user-side reader of the store: hc-update-check.sh and the popup chain both run
	# `git -C ~/.HCUpdates pull` as the user, which dies on `could not write
	# .git/config: Permission denied`, and the popup's `[ -d ~/.HCUpdates/.git ]`
	# guard then refuses to re-clone as the user — so the store is frozen at whatever
	# root fetched until cleanup()'s chown loop runs, which only happens if the script
	# reaches the end. Same `su -` pattern as the cargo install above.
	echo "🌐 Cloning latest HyprCandy into temporary directory..."
	if [ "$(id -u)" = "0" ] && [ -n "$USER_NAME" ]; then
		su - "$USER_NAME" -c "git clone --depth 1 https://github.com/AstralDesigns/HyprC-Plus.git '$UPDATE_DIR'"
	else
		git clone --depth 1 https://github.com/AstralDesigns/HyprC-Plus.git "$UPDATE_DIR"
	fi
	# A failed clone leaves NO directory behind — git deletes its own partial
	# destination (verified against a dead endpoint) — which is why a store that
	# "appears then vanishes" in the popup is a network/DNS failure and not
	# something that deleted it. Flag it: the merge below must be skipped, but the
	# rest of this function must NOT be (it regenerates hc-update-check.sh, the
	# greeter/link parity and the config heredocs from scratch), and exiting here
	# would also skip cleanup() — whose `rm -f hc-update-state` is the only thing
	# that stops the bar advertising a pending update forever.
	if [ -d "$UPDATE_DIR/.git" ]; then
		print_success "Clone complete"
	else
		print_error "Clone failed (no network or DNS?) — $UPDATE_DIR was not created; keeping the existing ~/.hyprcandy"
		UPDATE_CLONE_FAILED=1
	fi
fi

# Folders with user-specific changes.
# TEMPORARILY WITHOUT "hypr" - this is the hc-hyprbars breaking change. The bar lives in
# ~/.config/hypr (hyprviz.lua declares it, window-rules.lua reads the scratchpad border
# bridge), and while "hypr" is listed here no update path can deliver either file: the
# merge skips the directory and setup_custom_config is a heavier tool than this needs.
# The repo copy is synced, so the merge is the shortest correct path. RESTORE by putting
# "hypr" back in the list below once the fleet has taken the update; the generated-state
# excludes further down are permanent and stay valid either way.
SKIP_DIRS=("custom" "fastfetch" "fish" "gtk-3.0" "gtk-4.0" "kitty" "hyprcandy" "qt5ct" "qt6ct")

print_status "Merging updates"

# Build rsync exclude args
EXCLUDES=()
for dir in "${SKIP_DIRS[@]}"; do
    EXCLUDES+=(--exclude="**/$dir/")
done

# Runtime-generated Hyprland state, excluded on their own terms rather than as part of a
# skipped directory - they are in the repo only as samples, and writing a repo copy over a
# live one resets the user's desktop and reads as "the update broke my theme":
#   hyprviz-state.lua - mutable Control Center state (border colours the bar derives from,
#                       rounding, blur); rewritten by bar/scripts/hyprland-* scripts
#   colors.lua        - matugen output (config.toml output_path), regenerated per wallpaper
#   animations.lua    - the preset selected by bar/scripts/hyprcandy-animations.sh
#   animations-current - that preset's marker file
# Everything else under .config/hypr in the repo is shipped config and should merge.
EXCLUDES+=(
    --exclude='**/hypr/hyprviz-state.lua'
    --exclude='**/hypr/colors.lua'
    --exclude='**/hypr/animations.lua'
    --exclude='**/hypr/animations-current'
)

# rsync: copy everything from the update clone into the live dotfiles dir,
# skipping the protected folders. Stow symlinks already point here so the
# running environment picks up changes immediately — no re-stow needed.
if [ "${UPDATE_CLONE_FAILED:-0}" -eq 1 ]; then
    print_warning "Skipping the merge — no $UPDATE_DIR to merge from (the clone above failed)."
else
rsync -a \
    "${EXCLUDES[@]}" \
    --exclude='.git/' \
    "$UPDATE_DIR/" "$HYPRCANDY_DIR/" && print_success "Updates merged."
fi

# ── HyprCandy greeter themes: link + runtime sync (this updater runs as root) ──
GREETER_THEMES="$USER_HOME/.hyprcandy/Greeter/themes"
if [ -d "$GREETER_THEMES" ]; then
    chmod -R a+rX "$USER_HOME/.hyprcandy/Greeter" 2>/dev/null || true
    setfacl -m u:sddm:--x "$USER_HOME" 2>/dev/null || true
    for th in "$GREETER_THEMES"/*/; do
        [ -d "$th" ] || continue
        _dst="/usr/share/sddm/themes/$(basename "$th")"
        # drop a stale real-dir copy so the symlink can replace it
        [ -d "$_dst" ] && [ ! -L "$_dst" ] && rm -rf "$_dst" 2>/dev/null || true
        ln -sfn "${th%/}" "$_dst" 2>/dev/null || true
    done
    if [ -f "$USER_HOME/.config/quickshell/bar/scripts/greeter-sync.sh" ]; then
        HC_GREETER_HOME="$USER_HOME" bash "$USER_HOME/.config/quickshell/bar/scripts/greeter-sync.sh" || true
    fi
    # conf.d: make hyprcandy.conf the single source of truth. sddm merges
    # conf.d alphabetically with last-wins, so a stale sugar-candy.conf would
    # silently override ours; migrate the active selection and drop the legacy.
    mkdir -p /etc/sddm.conf.d/
    HC_CUR=""
    for f in /etc/sddm.conf.d/hyprcandy.conf /etc/sddm.conf.d/sugar-candy.conf; do
        [ -f "$f" ] || continue
        v=$(sed -n 's/^Current=//p' "$f" | head -1)
        v=${v//\"/}; v=${v//\'/}; v=${v// /}
        [ -n "$v" ] && HC_CUR="$v" && break
    done
    if [ -z "$HC_CUR" ] || [ ! -d "/usr/share/sddm/themes/$HC_CUR" ]; then
        if [ -d "$GREETER_THEMES/hyprcandy-1" ]; then HC_CUR=hyprcandy-1; else HC_CUR=sugar-candy; fi
    fi
    # preserve any user-set cursor; only rewrite Current (create file if absent)
    if [ -f /etc/sddm.conf.d/hyprcandy.conf ] && grep -q '^Current=' /etc/sddm.conf.d/hyprcandy.conf; then
        sed -i "s|^Current=.*|Current=$HC_CUR|" /etc/sddm.conf.d/hyprcandy.conf
    else
        printf '[Theme]\nCurrent=%s\nCursorTheme=geared-steel-32x\nCursorSize=18\n' "$HC_CUR" > /etc/sddm.conf.d/hyprcandy.conf
    fi
    rm -f /etc/sddm.conf.d/sugar-candy.conf
fi

# ── Patched quickshell (hyprcandy-qs) with QtWebEngine support (launcher browser) ──
# Stock quickshell (repo/CachyOS and Arch) builds QGuiApplication with argc=0, which
# crashes QtWebEngine/Chromium (Chromium reads argv[0] at startup). We install a patched
# build of UPSTREAM quickshell (src/launch/launch.cpp argc 0->1 plus the qt6-webengine
# QML plugin). FAST PATH: download the prebuilt .pkg.tar.zst the HyprCandy+ release ships
# via releases/latest/download, so the URL is version-agnostic forever (no future script
# edits). Only if that asset is missing, or pacman refuses it (rare glibc/Qt ABI mismatch),
# do we rebuild from the vendored PKGBUILD rsync-merged into the stowed dotfiles. Either
# way hyprcandy-qs (provides+conflicts quickshell) replaces stock quickshell and any prior
# patched build cleanly under its own name, so -Syu never warns about a newer local version.
HC_QS_URL="https://github.com/AstralDesigns/candyinstall/releases/latest/download/hyprcandy-qs.pkg.tar.zst"
HC_QS_PKG="$USER_HOME/.cache/hyprcandy-qs.pkg.tar.zst"
HC_QS_SRC="$USER_HOME/.config/quickshell/hyprcandy-qs"
HC_QS_BUILD="$USER_HOME/.cache/hyprcandy-qs-build"
hc_qs_installed=0
print_status "Fetching prebuilt patched QS"
if curl -fL "$HC_QS_URL" -o "$HC_QS_PKG"; then
    if sudo pacman -U --noconfirm --overwrite='*' "$HC_QS_PKG"; then
        # pacman -U cannot see Qt ABI drift: the PKGBUILD deps are unversioned,
        # so a prebuilt from an older Qt installs cleanly and then dies at
        # runtime ("symbol lookup error ... undefined symbol ... version Qt_6",
        # e.g. QMenu::resizeEvent dropped in qt6-base 6.12). Resolve every
        # symbol before trusting it; on drift, rebuild against the installed Qt.
        if ldd -r /usr/bin/qs 2>&1 | grep -q 'undefined symbol'; then
            print_warning "Prebuilt QS doesn't match installed Qt (ABI drift) - rebuilding from source..."
        else
            print_success "Prebuilt QS synced."
            hc_qs_installed=1
        fi
    else
        print_warning "Prebuilt package failed to install (ABI/glibc mismatch) - rebuilding from source..."
    fi
else
    print_warning "Prebuilt package unavailable - rebuilding from vendored PKGBUILD (slower)..."
fi
if [ "$hc_qs_installed" -eq 0 ]; then
    if [ -f "$HC_QS_SRC/PKGBUILD" ]; then
        rm -rf "$HC_QS_BUILD"; mkdir -p "$HC_QS_BUILD"
        cp -f "$HC_QS_SRC/PKGBUILD" "$HC_QS_BUILD/PKGBUILD"
        # makepkg refuses root and this script runs under pkexec: hand the
        # build dir to the invoking user and build as them (same pattern as
        # the cargo pass above).
        chown -R "$USER_NAME:$USER_NAME" "$HC_QS_BUILD" 2>/dev/null || true
        if su - "$USER_NAME" -c "cd '$HC_QS_BUILD' && makepkg -si --noconfirm"; then
            print_success "hyprcandy-qs installed (source build) - embedded browser enabled."
        else
            print_warning "hyprcandy-qs build FAILED - launcher browser will not load WebEngine."
        fi
    else
        print_warning "No vendored hyprcandy-qs PKGBUILD at $HC_QS_SRC - skipping WebEngine install."
    fi
fi

#$AUR_HELPER -R --noconfirm hyprlock 2>/dev/null
#$AUR_HELPER -S --noconfirm expac 2>/dev/null
print_status "Dependencies are up to date"

# Symlink new wallust folder
ln -sf "$USER_HOME/.hyprcandy/.config/wallust/" "$USER_HOME/.config"

### ✅ Setup scripts
# ═══════════════════════════════════════════════════════════════
#                         Wallpaper Script
# ═══════════════════════════════════════════════════════════════
    cat > "$USER_HOME/.config/hyprcandy/hooks/wallpaper_integration.sh" << 'EOF'
#!/bin/bash

CONFIG_BG="$HOME/.config/background"
WP_CONFIG="$HOME/.config/wallpaper/wallpaper.ini"
WAYPAPER_CONFIG="$HOME/.config/waypaper/config.ini"
MATUGEN_CONFIG="$HOME/.config/matugen/config.toml"
RELOAD_SO="/usr/local/lib/gtk3-reload.so"
RELOAD_SRC="/usr/local/share/gtk3-reload/gtk3-reload.c"
HOOKS_DIR="$HOME/.config/hyprcandy/hooks"

# ── Single-owner cancel & restart ─────────────────────────────────────────────
# Every theme/wallpaper application funnels through this script. Run in our own
# session so a NEWER application can cancel this ENTIRE tree (wallust, wal,
# matugen, magick, hooks) with one process-group kill — a different theme button
# or wallpaper change restarts cleanly instead of queueing behind / overlapping
# the previous ~40s run.
if [ "${HC_WI_SESSION:-}" != "1" ]; then
    export HC_WI_SESSION=1
    exec setsid bash "$0" "$@"
fi
RUNFILE="${XDG_CACHE_HOME:-$HOME/.cache}/hyprcandy/wi-apply.pgid"
mkdir -p "$(dirname "$RUNFILE")"
_oldpgid=$(cat "$RUNFILE" 2>/dev/null)
# Verify the stale pgid still belongs to an integration run before killing —
# pgid numbers get reused by unrelated processes after a reboot / exit.
if [ -n "$_oldpgid" ] && [ "$_oldpgid" != "$$" ] \
   && pgrep -g "$_oldpgid" -f "wallpaper_integration.sh" >/dev/null 2>&1; then
    echo "⏹ Cancelling previous theme application (pgid $_oldpgid)"
    kill -TERM -- "-$_oldpgid" 2>/dev/null
    for _i in 1 2 3 4 5 6 7 8; do
        kill -0 -- "-$_oldpgid" 2>/dev/null || break
        sleep 0.25
    done
    kill -KILL -- "-$_oldpgid" 2>/dev/null
fi
echo "$$" > "$RUNFILE"
# Only clear the registration if it is still OURS — a newer run may have
# already overwritten it while we were being cancelled.
trap '[ "$(cat "$RUNFILE" 2>/dev/null)" = "$$" ] && rm -f "$RUNFILE"' EXIT

get_waypaper_background() {
    # Prefer quickshell wallpaper picker config, fall back to waypaper config
    for cfg in "$WP_CONFIG" "$WAYPAPER_CONFIG"; do
        if [ -f "$cfg" ]; then
            current_bg=$(grep -E "^wallpaper\s*=" "$cfg" | head -n1 | cut -d'=' -f2- | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
            if [ -n "$current_bg" ]; then
                current_bg=$(echo "$current_bg" | sed "s|^~|$HOME|")
                echo "$current_bg"
                return 0
            fi
        fi
    done
    return 1
}

update_config_background() {
    local bg_path="$1"
    if [ -f "$bg_path" ] && [ -f "$MATUGEN_CONFIG" ]; then
        pkill -f magick
        echo "🎨 Triggering color generation..."
# Resolve wallust the way the cargo-update commands are resolved (PATH first), then
# fall back to the two places the binary is actually shipped: ~/.cargo/bin (what
# `cargo install cargo-update wallust` builds into) and /usr/local/bin (what the image
# carries for desktops where that build never ran). The old hardcoded $HOME/.cargo/bin
# path failed there with a non-fatal "No such file or directory", so the wallpaper
# changed while the palette silently kept the previous colors.
WALLUST="$(command -v wallust 2>/dev/null || true)"
[ -x "$WALLUST" ] || WALLUST=""
for _wallust_candidate in "$HOME/.cargo/bin/wallust" "/usr/local/bin/wallust"; do
    [ -n "$WALLUST" ] || { [ -x "$_wallust_candidate" ] && WALLUST="$_wallust_candidate"; }
done
if [ -n "$WALLUST" ]; then
    "$WALLUST" -s run "$bg_path"
else
    echo "⚠️  wallust not found (PATH, ~/.cargo/bin, /usr/local/bin); skipping palette regen"
fi
        wal -s -t -i "$bg_path" -n --cols16 foxify-darken --backend wal --contrast 1.5 --saturate 0.25 2>/dev/null
        matugen image "$bg_path" --type scheme-smart -m smart -r nearest --base16-backend wal --lightness-dark -0.10 --source-color-index 0 --contrast 0.30 2>/dev/null
        sleep 0.5
        magick "$bg_path" "$HOME/.config/background"
        sleep 1
        "$HOOKS_DIR/update_background.sh"
        # matugen just rewrote colors.lua; Hyprland only picks it up on reload.
        # Without this the fresh palette stays pending until a manual reload
        # (e.g. a Control Center slider nudge) - first-boot colors never apply.
        hyprctl reload 2>/dev/null || true
        #echo "✅ Updated ~/.config/background to point to: $bg_path"
        return 0
    else
        echo "❌ Background file not found: $bg_path"
        return 1
    fi
}

main() {
    echo "🎯 Waypaper integration triggered"
    current_bg=$(get_waypaper_background)
    if [ $? -eq 0 ]; then
        echo "📸 Current Waypaper background: $current_bg"
        if update_config_background "$current_bg"; then
           echo "✅ Color generation processes complete"
        fi
    else
        echo "⚠️  Could not determine current Waypaper background"
    fi
}

main
EOF

chmod +x "$USER_HOME/.config/hyprcandy/hooks/wallpaper_integration.sh"

# ═══════════════════════════════════════════════════════════════
#                    Updates Patch Notes
# ═══════════════════════════════════════════════════════════════

	cat > "$USER_HOME/.config/hypr/scripts/notify.sh" << 'EOF'
#!/bin/bash

notify-send " HC Update Complete" "LATEST:
 Updated system-monitor widget and popup with much
  cleaner UI and more data types for the popup.
 Fixed launcher sidebar and websearch-tab header
  with more natural hide/show logic that prevents
  cursor hover conflicts.
 Cleanued up theme and wallpaper application.
 Toast notifications and  history panel notification
  cards now dispatch to the programs which dispatched
  the notification on card click.
 Added support for hotspot via ethernet connection.
 Fixed control-center GitHuB account handling and
  login via browser.
 Enhancements to system-wide media-player components.
 Fixed game-mode state tracking.
 Fixed lockscreen-overlay-transition.

RECENT:
 Enhanced bar & dock hide/show logic.
 Start-menu brightness slider is capped to a minimum
  of 1%.
 Added new window toggles to handle toggling float,
  maximization, minimization and program closure.
 Packages tab search now accepts natural inputs i.e
  (old)'spotify-launcher' vs (new)'spotify launcher'.
 Imroved websearch tab header with favicon icons in
  tabs plus indicator for media source tabs, tab
  arrangement on open and earrangement on drag, and
  keybinds for tab handling.
 Enhanced control-center Input tab - formarly the
  Keyboard tab.
 Updated workspace media gallery canvas to listen 
  for file changes and handle files from the same path.
 Patched launcher to close via 'Escape' key plus
  auto-collapsing tab-pill and websearch tab header.
 Enhanced the launcher workspace sidebar with a file
  preview plus file deletion handling in the sidebar,
  file-dialog, canvas header tab and gallery canvas
  on right-click of each image/video thumbnail.
 Packages tab indicates program sizes for native
  repo packages.
 Streamlined launcher toggling keybinds.
 Fixed tray-menu popup functionality.
 New game-mode toggle in the control-center Desktop
  tab.
 Fixed handling of launcher appimage removal. 
 Switched from power-profiles-daemon to tuned-cachy
  and tuned-cachy-ppd for power-state tuning.
 Set coolercrontrold and lactd services to be enabled
  by default.
 Added network detection to the weather bar module
  and popup.
 Added a 'Settings' sub-section in the Themes tab to
  fine-tune color generator's value settings."
EOF

chmod +x "$USER_HOME/.config/hypr/scripts/notify.sh"

# ═══════════════════════════════════════════════════════════════
#                    	User Settings File
# ═══════════════════════════════════════════════════════════════

if [ ! -f "$USER_HOME/.config/custom/user-settings.lua" ]; then
    mkdir -p "$USER_HOME/.config/custom"
    cat > "$USER_HOME/.config/custom/user-settings.lua" << 'EOF'
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                          User Settings                      ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- [NOTE!!] Your personal settings added here are sourced in hyprland.lua.
-- Personal overrides (env, binds, rules) belong here; the shipped HyprCandy
-- defaults live in custom.lua. This file is sourced after custom.lua, so
-- your settings take precedence.

return true
EOF
fi

if [ ! -f "$USER_HOME/.config/custom/custom.lua" ]; then
    cat > "$USER_HOME/.config/custom/custom.lua" << 'EOF'
--  ██████╗ █████╗ ███╗   ██╗██████╗ ██╗   ██╗
-- ██╔════╝██╔══██╗████╗  ██║██╔══██╗╚██╗ ██╔╝
-- ██║     ███████║██╔██╗ ██║██║  ██║ ╚████╔╝ 
-- ██║     ██╔══██║██║╚██╗██║██║  ██║  ╚██╔╝  
-- ╚██████╗██║  ██║██║ ╚████║██████╔╝   ██║   
--  ╚═════╝╚═╝  ╚═╝╚═╝  ╚═══╝╚═════╝    ╚═╝   

hl.bind("SUPER + S", hl.dsp.exec_cmd("spotify-launcher"), { description = "Launch Spotify" })
hl.bind("SUPER + D", hl.dsp.exec_cmd("equibop"), { description = "Launch the Discord app" })
hl.bind("SUPER + C", hl.dsp.exec_cmd("gedit"), { description = "Launch the editor" })
hl.bind("SUPER + Q", hl.dsp.exec_cmd("kitty"), { description = "Launch normal kitty instances" })
hl.bind("SUPER + Return", hl.dsp.exec_cmd("pypr toggle term"), { description = "Launch a kitty scratchpad through pyprland" })
hl.bind("SUPER + E", hl.dsp.exec_cmd("nautilus"), { description = "Launch the filemanager" })
hl.bind("SUPER + CTRL + C", hl.dsp.exec_cmd("gnome-calculator"), { description = "Launch the calculator" })
hl.bind("SUPER + Escape", hl.dsp.window.close(), { description = "Kill active window" })
hl.bind("SUPER + M", hl.dsp.window.move({ workspace = "name:hidden", silent = true, follow = false }), { description = "Minimize/hide window to the hidden workspace" })
hl.bind("ALT + 1", hl.dsp.exec_cmd("~/.config/hyprcandy/scripts/bar.sh"), { description = "Toggle bar visibility" })
hl.bind("ALT + 2", hl.dsp.exec_cmd("qs ipc -c bar call bar toggleDock"), { description = "Toggle dock visibility" })
hl.bind("ALT + 3", hl.dsp.exec_cmd("qs ipc -c bar call bar toggleControlCenter"), { description = "Toggle control center" })
hl.bind("ALT + 4", hl.dsp.exec_cmd("qs ipc -c bar call bar toggleStartMenu"), { description = "Toggle start menu" })
hl.bind("ALT + 5", hl.dsp.exec_cmd("qs ipc -c bar call bar toggleNotifications"), { description = "Toggle notification history" })
hl.bind("ALT + 6", hl.dsp.exec_cmd("qs ipc -c bar call bar toggleDesktopIcons"), { description = "Toggle desktop icons visibility" })
hl.bind("SUPER + A", hl.dsp.exec_cmd("qs ipc -c bar call bar openLauncher"), { description = "Toggle current launcher tab (HC launcher)" })
hl.bind("CTRL + SHIFT + 1", hl.dsp.exec_cmd("qs ipc -c bar call bar launcherTab launcher"), { description = "Toggle application grid (HC launcher)" })
hl.bind("CTRL + SHIFT + 2", hl.dsp.exec_cmd("qs ipc -c bar call bar launcherTab clipboard"), { description = "Toggle clipboard picker (HC launcher)" })
hl.bind("CTRL + SHIFT + 3", hl.dsp.exec_cmd("qs ipc -c bar call bar launcherIcons emoji"), { description = "Toggle emoji picker (HC launcher)" })
hl.bind("CTRL + SHIFT + 4", hl.dsp.exec_cmd("qs ipc -c bar call bar launcherIcons nerd"), { description = "Toggle glyph picker (HC launcher)" })
hl.bind("CTRL + SHIFT + 5", hl.dsp.exec_cmd("qs ipc -c bar call bar launcherTab websearch"), { description = "Toggle web-search browser tab (HC launcher)" })
hl.bind("CTRL + SHIFT + 6", hl.dsp.exec_cmd("qs ipc -c bar call bar launcherTab agent"), { description = "Toggle agentic workspace tab (HC launcher)" })
hl.bind("SUPER + W", hl.dsp.exec_cmd("~/.config/hyprcandy/scripts/wallpaper.sh"), { description = "Wallpaper picker" })
hl.bind("ALT + W", hl.dsp.exec_cmd("~/.config/quickshell/wallpaper/wallpaper-cycle.sh -n"), { description = "Alternate wallpapers forward" })
hl.bind("ALT + SHIFT + W", hl.dsp.exec_cmd("~/.config/quickshell/wallpaper/wallpaper-cycle.sh -p"), { description = "Alternate wallpapers backward" })
hl.bind("ALT + SHIFT + R", hl.dsp.exec_cmd("~/.config/hyprcandy/hooks/wallpaper_integration.sh"), { description = "Reload system colors" })
hl.bind("SUPER + B", hl.dsp.exec_cmd("xdg-open \"http://\""), { description = "Launch your default browser" })
hl.bind("SUPER + SHIFT + R", hl.dsp.exec_cmd("~/.config/hypr/scripts/loadconfig.sh"), { description = "Reload Hyprland configuration" })
hl.bind("SUPER + PRINT", hl.dsp.exec_cmd("qs -p ~/.config/quickshell/bar ipc call bar toggleCaptureMenu"), { description = "Capture screen (Screenshot or Recorder)" })
hl.bind("SUPER + V", hl.dsp.exec_cmd("cliphist wipe"), { description = "Clear cliphist database" })
hl.bind("SUPER + CTRL + D", hl.dsp.exec_cmd("$ cliphist list | dmenu | cliphist delete"), { description = "Delete an old item" })
hl.bind("SUPER + ALT + D", hl.dsp.exec_cmd("$ cliphist delete-query \"secret item\""), { description = "Delete an old item quering manually" })
hl.bind("SUPER + ALT + S", hl.dsp.exec_cmd("$ cliphist list | dmenu | cliphist decode | wl-copy"), { description = "Select an old item" })
hl.bind("SUPER + L", hl.dsp.exec_cmd("~/.config/hypr/scripts/power.sh lock"), { description = "Lock" })
hl.bind("SHIFT + TAB", hl.dsp.exec_cmd("~/.config/hyprcandy/scripts/overview.sh"), { description = "Workspace overview" })
hl.bind("ALT +F1", hl.dsp.exec_cmd("brightnessctl -q s 10%- && notify-send \"Screen Brightness\" \"$(brightnessctl | grep -o '[0-9]*%' | head -1)\" -t 1000"), { description = "Reduce brightness by 10%" })
hl.bind("ALT +F2", hl.dsp.exec_cmd("brightnessctl -q s +10% && notify-send \"Screen Brightness\" \"$(brightnessctl | grep -o '[0-9]*%' | head -1)\" -t 1000"), { description = "Increase brightness by 10%" })
hl.bind("ALT +F3", hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ 0 && pactl set-sink-volume @DEFAULT_SINK@ -5% && notify-send \"Volume\" \"$(pactl get-sink-volume @DEFAULT_SINK@ | grep -o '[0-9]*%' | head -1)\" -t 1000"), { description = "Volume down" })
hl.bind("ALT +F4", hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ 0 && pactl set-sink-volume @DEFAULT_SINK@ +5% && notify-send \"Volume\" \"$(pactl get-sink-volume @DEFAULT_SINK@ | grep -o '[0-9]*%' | head -1)\" -t 1000"), { description = "Volume up" })
hl.bind("ALT +F5", hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle && if pactl get-sink-mute @DEFAULT_SINK@ | grep -q 'yes'; then notify-send \"Volume\" \"Muted\" -t 1000; else notify-send \"Volume\" \"$(pactl get-sink-volume @DEFAULT_SINK@ | grep -o '[0-9]*%' | head -1)\" -t 1000; fi"), { description = "Mute/Unmute Volume" })
hl.bind("ALT +F6", hl.dsp.exec_cmd("playerctl previous"), { description = "Play previous" })
hl.bind("ALT +F7", hl.dsp.exec_cmd("playerctl next"), { description = "Play next" })
hl.bind("ALT +F8", hl.dsp.exec_cmd("playerctl play-pause"), { description = "Audio play/pause" })

return true
EOF
fi

find "$USER_HOME/.config/hypr/scripts/" -name "*.sh" -exec chmod +x {} \;
find "$USER_HOME/.config/hyprcandy/hooks/" -name "*.sh" -exec chmod +x {} \;
find "$USER_HOME/.config/hyprcandy/scripts/" -name "*.sh" -exec chmod +x {} \;
find "$USER_HOME/.config/quickshell/bar/" -maxdepth 1 -name "*.sh" -exec chmod +x {} \;
find "$USER_HOME/.config/quickshell/bar/scripts/" -name "*.sh" -exec chmod +x {} \;
find "$USER_HOME/.hyprcandy/GJS/hyprcandydock/" -name "*.sh" -exec chmod +x {} \;
find "$USER_HOME/.hyprcandy/GJS/hyprcandydock/agent-app/" -name "*.sh" -exec chmod +x {} \;
find "$USER_HOME/.config/quickshell/lockscreens/" -name "*.sh" -exec chmod +x {} \;
find "$USER_HOME/.config/quickshell/wallpaper/" -name "*.sh" -exec chmod +x {} \;
#mkdir -p "$USER_HOME/.cache/quickshell/overview"
#mkdir -p "$USER_HOME/.cache/quickshell/wallpaper"
}

sync_cursors() {
    # Add custom cursors
print_status "Adding custom cursors..."
cp -r "$USER_HOME"/.icons/* /usr/share/icons/
print_success "Custom cursors synced"
}

update_permissions() {
    	# 🔐 Add sudoers entry for background script
    rm -f /etc/sudoers.d/hyprcandy-background-$USER_NAME

# Create the sudoers entries for background script and required commands
SUDOERS_ENTRIES=(
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/cp -r /home/$USER_NAME/.icons/* /usr/share/icons/"
	"$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/magick * /usr/share/sddm/themes/sugar-candy/Backgrounds/*"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/sed -i s|^Background=*|* /usr/share/sddm/themes/sugar-candy/theme.conf"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/sed -i s|^BackgroundColor=*|* /usr/share/sddm/themes/sugar-candy/theme.conf"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/sed -i s|^AccentColor=*|* /usr/share/sddm/themes/sugar-candy/theme.conf"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/sed -i s|^CursorTheme=*|* /etc/sddm.conf.d/hyprcandy.conf"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/sed -i s|^CursorSize=*|* /etc/sddm.conf.d/hyprcandy.conf"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/sed -i s|^Inherits=*|* /usr/share/icons/default/index.theme"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/mkdir -p /usr/local/share/gtk3-reload"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/tee /usr/local/share/gtk3-reload/gtk3-reload.c"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/tee /usr/local/share/gtk3-reload/.gtk3-version"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/gcc * /usr/local/lib/gtk3-reload.so"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/gcc -shared -fPIC -o /usr/local/lib/gtk3-reload.so /usr/local/share/gtk3-reload/gtk3-reload.c *"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/dconf update"
    "$USER_NAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/gpu_busy_percent"
    "$USER_NAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/hwmon/hwmon*/temp*_input"
    "$USER_NAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/mem_info_vram_total"
    "$USER_NAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/mem_info_vram_used"
    "$USER_NAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/mem_info_gtt_total"
    "$USER_NAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/mem_info_gtt_used"
    "$USER_NAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/product_name"
    "$USER_NAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/address"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/readlink -f /sys/class/drm/card*/device/driver"
	"$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/chmod 644 /usr/share/sddm/themes/sugar-candy/Backgrounds/*"
	"$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/chvt"
    "$USER_NAME ALL=(ALL) NOPASSWD: /home/$USER_NAME/.config/quickshell/bar/scripts/hyprcandy-docker.sh"
    "$USER_NAME ALL=(ALL) NOPASSWD: /home/$USER_NAME/.config/quickshell/bar/scripts/hyprcandy-docker.sh *"
    "$USER_NAME ALL=(ALL) NOPASSWD: /home/$USER_NAME/.config/quickshell/bar/scripts/hotspot-toggle.sh"
    "$USER_NAME ALL=(ALL) NOPASSWD: /home/$USER_NAME/.config/quickshell/bar/scripts/hotspot-toggle.sh *"
    "$USER_NAME ALL=(ALL) NOPASSWD: /home/$USER_NAME/.config/quickshell/bar/scripts/user-manager.py"
    "$USER_NAME ALL=(ALL) NOPASSWD: /home/$USER_NAME/.config/quickshell/bar/scripts/user-manager.py *"
    "$USER_NAME ALL=(ALL) NOPASSWD: /home/$USER_NAME/.config/quickshell/bar/scripts/greeter-set.sh *"
    "$USER_NAME ALL=(ALL) NOPASSWD: /home/$USER_NAME/.config/quickshell/bar/scripts/greeter-sync.sh"
    "$USER_NAME ALL=(ALL) NOPASSWD: /home/$USER_NAME/.config/quickshell/bar/scripts/ollama-service.sh"
    "$USER_NAME ALL=(ALL) NOPASSWD: /home/$USER_NAME/.config/quickshell/bar/scripts/ollama-service.sh *"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/systemctl stop ollama"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/systemctl start ollama"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/systemctl restart ollama"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/systemctl status ollama"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/ln -sfn /home/$USER_NAME/.hyprcandy/Greeter/themes/* /usr/share/sddm/themes/*"
    "$USER_NAME ALL=(ALL) NOPASSWD: /usr/bin/install -m 644 /home/$USER_NAME/.config/hyprcandy/user-icon.png /usr/share/sddm/faces/$USER_NAME.face.icon"
    "Defaults env_keep += \"HC_PASS\""
)

# Add all entries to sudoers safely using visudo
printf '%s\n' "${SUDOERS_ENTRIES[@]}" | EDITOR='tee -a' visudo -f /etc/sudoers.d/hyprcandy-background-$USER_NAME  > /dev/null 2>&1

# Set proper permissions on the sudoers file
chmod 440 /etc/sudoers.d/hyprcandy-background-$USER_NAME > /dev/null 2>&1

    print_success "Permissions updates"
}

setup_hc_hyprbars() {
# hc-hyprbars (window title bars): make the shipped fork usable, then turn on the
# unit that keeps its prebuilt image matched to whatever Hyprland is installed.
#
# Deliberately silent and idempotent - this runs on every update, not just the first.
# The plugin cannot be reloaded into a running session (unloading it has crashed
# Hyprland into safe mode twice on 0.57.2), so nothing here touches the live bar: a
# rebuilt image is picked up by the next login. Why a rebuild is needed at all, and
# why it is a timer rather than a hook on pacman, is written up in
# ~/.config/systemd/user/hc-hyprbars-sync.{service,timer}.

    HC_BARS_DIR="$USER_HOME/.config/quickshell/bar/hc-hyprbars"
    [ -d "$HC_BARS_DIR" ] || return 0
    chmod +x "$HC_BARS_DIR"/*.sh 2>/dev/null

    if [ "$(id -u)" = "0" ] && [ -n "$USER_NAME" ]; then
        _hc_uid="$(id -u "$USER_NAME" 2>/dev/null)" || return 0
        # systemd only needs the user bus socket. The stage pass also wants the live
        # session's instance signature, so read it off the compositor: `su -` resets
        # the environment and would not carry it over.
        _hc_is="$(tr '\0' '\n' < "/proc/$(pgrep -u "$USER_NAME" -x Hyprland | head -1)/environ" 2>/dev/null | sed -n 's/^HYPRLAND_INSTANCE_SIGNATURE=//p' | head -1)"
        su - "$USER_NAME" -c "XDG_RUNTIME_DIR=/run/user/$_hc_uid systemctl --user daemon-reload && systemctl --user enable --now hc-hyprbars-sync.timer" >/dev/null 2>&1
        su - "$USER_NAME" -c "XDG_RUNTIME_DIR=/run/user/$_hc_uid HYPRLAND_INSTANCE_SIGNATURE=$_hc_is bash '$HC_BARS_DIR/sync.sh' --stage -q" >/dev/null 2>&1
    else
        systemctl --user daemon-reload >/dev/null 2>&1
        systemctl --user enable --now hc-hyprbars-sync.timer >/dev/null 2>&1
    fi

    print_success "Title-bar plugin synced"
}

setup_custom_config() {
# Create the custom settings directory and files if it doesn't already exist
        if [ -d "$USER_HOME/.config/hypr" ]; then
            touch "$USER_HOME/.config/hypr/hyprviz.lua"

 # Add default content to the hyprland.lua file
		cat > "$USER_HOME/.config/hypr/hyprland.lua" << 'EOF'
-- ██╗  ██╗██╗   ██╗██████╗ ██████╗ ██╗      █████╗ ███╗   ██╗██████╗ 
-- ██║  ██║╚██╗ ██╔╝██╔══██╗██╔══██╗██║     ██╔══██╗████╗  ██║██╔══██╗
-- ███████║ ╚████╔╝ ██████╔╝██████╔╝██║     ███████║██╔██╗ ██║██║  ██║
-- ██╔══██║  ╚██╔╝  ██╔═══╝ ██╔══██╗██║     ██╔══██║██║╚██╗██║██║  ██║
-- ██║  ██║   ██║   ██║     ██║  ██║███████╗██║  ██║██║ ╚████║██████╔╝
-- ╚═╝  ╚═╝   ╚═╝   ╚═╝     ╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═══╝╚═════╝ 

-- HyprCandyPlus Hyprland Lua entry point.
-- Hyprland 0.55+ loads hyprland.lua directly. Keep hyprland.conf only as a
-- compatibility fallback while Lua adoption settles.

local home = os.getenv("HOME") or ""

local function optional_dofile(path, label)
    local ok, result = pcall(dofile, path)
    if not ok then
        -- Missing generated files should not prevent Hyprland from starting.
        -- Syntax/runtime errors are intentionally reported through Hyprland's Lua error UI.
        if not tostring(result):match("No such file") and not tostring(result):match("cannot open") then
            error((label or path) .. ": " .. tostring(result))
        end
    end
    return result
end

-- hl.config({ quirks = { skip_non_kms_dmabuf_formats = false } })

-- Generated color bridges. Matugen keeps the existing ~/.config/hypr/colors.conf
-- output for Quickshell reads and also writes ~/.config/hypr/colors.lua.
-- Pywal keeps legacy cache outputs and additionally writes ~/.cache/wal/hyprland-colors.lua.
optional_dofile(home .. "/.config/hypr/colors.lua", "matugen Hyprland Lua colors")
optional_dofile(home .. "/.cache/wal/hyprland-colors.lua", "pywal Hyprland Lua colors")

-- Static HyprCandyPlus visual configuration migrated from hyprviz.conf.
dofile(home .. "/.config/hypr/hyprviz.lua")

-- Mutable overrides written by Quickshell Control Center sliders/buttons.
optional_dofile(home .. "/.config/hypr/hyprviz-state.lua", "HyprCandyPlus mutable Hyprland state")

-- Custom settings file for user-preferences.
optional_dofile(home .. "/.config/custom/custom.lua", "HyprCandyPlus custom user-preferences file")

-- Personal user-settings (sourced last so personal overrides win).
optional_dofile(home .. "/.config/custom/user-settings.lua", "HyprCandyPlus personal user-settings file")

-- Animation preset selected by the CC Animations tab (quickshell/bar/scripts/hyprcandy-animations.sh).
optional_dofile(home .. "/.config/hypr/animations.lua", "HyprCandyPlus animation preset")

-- Default workspace rules settings.
optional_dofile(home .. "/.config/hypr/workspace-rules.lua", "HyprCandyPlus animation preset")

-- Default window rules settings.
optional_dofile(home .. "/.config/hypr/window-rules.lua", "HyprCandyPlus animation preset")

-- Default layer rules settings.
optional_dofile(home .. "/.config/hypr/layer-rules.lua", "HyprCandyPlus animation preset")

-- Future nwg-displays or conversion output. Current nwg-displays still writes
-- Hyprlang monitors.conf, so this is only an optional future-safe hook.
optional_dofile(home .. "/.config/hypr/monitors.lua", "Hyprland Lua monitor output")

return true
EOF

 # Add default content to the hyprviz.lua file
		cat > "$USER_HOME/.config/hypr/hyprviz.lua" << 'EOF'
--  ██████╗ █████╗ ███╗   ██╗██████╗ ██╗   ██╗
-- ██╔════╝██╔══██╗████╗  ██║██╔══██╗╚██╗ ██╔╝
-- ██║     ███████║██╔██╗ ██║██║  ██║ ╚████╔╝ 
-- ██║     ██╔══██║██║╚██╗██║██║  ██║  ╚██╔╝  
-- ╚██████╗██║  ██║██║ ╚████║██████╔╝   ██║   
--  ╚═════╝╚═╝  ╚═╝╚═╝  ╚═══╝╚═════╝    ╚═╝

-- HyprCandyPlus visual configuration migrated from hyprviz.conf
-- Generated from the complete original file; comments below preserve original section context where useful.
-- Runtime-generated overrides should live in ~/.config/hypr/hyprviz-state.lua, loaded after this file.

local mainMod = "SUPER"
local HYPRSCRIPTS = os.getenv("HOME") .. "/.config/hypr/scripts"
local SCRIPTS = os.getenv("HOME") .. "/.config/hyprcandy/scripts"
local function home(path) return (os.getenv("HOME") or "") .. path end

-- Autostart
hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=hyprland DBUS_SESSION_BUS_ADDRESS DISPLAY XAUTHORITY")
    hl.exec_cmd("bash ~/.config/hypr/scripts/xdg.sh")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark'")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
    hl.exec_cmd("gsettings set org.gnome.desktop.wm.preferences button-layout ':'")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("systemctl --user start theme-watcher")
    hl.exec_cmd("systemctl --user start cursor-theme-watcher")
    hl.exec_cmd("bash ~/.config/hypr/scripts/wallpaper-restore.sh")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("/usr/bin/pypr")
    hl.exec_cmd("qs -c bar")
    hl.exec_cmd("wl-paste --watch cliphist store")
end)

-- Environment variables
hl.env("XCURSOR_THEME", "geared-brass-32x")
hl.env("XCURSOR_SIZE", "18")
hl.env("HYPRCURSOR_THEME", "geared-brass-32x")
hl.env("HYPRCURSOR_SIZE", "18")
hl.env("GTK_THEME", "adw-gtk3-dark")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "0")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("GDK_DEBUG", "portals")
hl.env("GDK_SCALE", "1")
hl.env("GDK_BACKEND", "wayland")
hl.env("GDK_WAYLAND_DISABLE", "ext_background_effect_manager_v1")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("OZONE_PLATFORM", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("WINIT_UNIX_BACKEND", "wayland")
hl.env("QT_SCALE_FACTOR_ROUNDING_POLICY", "PassThrough")
hl.env("QEMU_AUDIO_DRV", "pa")
hl.env("QS_NO_RELOAD_POPUP", "1")

-- Core Hyprland config blocks
hl.config({
    input = {
        kb_layout = "us",
        kb_variant = "",
        kb_model = "",
        kb_options = "",
        numlock_by_default = true,
        mouse_refocus = false,
        follow_mouse = 1,
        touchpad = {
            natural_scroll = false,
            scroll_factor = 1.0,
        },
        sensitivity = 0,
    },
    general = {
        gaps_in = 4,
        gaps_out = 20,
        gaps_workspaces = 50,
        border_size = 3,
        col = {
            active_border = primary_container,
            inactive_border = inverse_primary,
        },
        layout = "dwindle",
        resize_on_border = true,
        allow_tearing = false,
    },
    group = {
        col = {
            border_active = source_color,
            border_inactive = background,
            border_locked_active = primary_fixed_dim,
            border_locked_inactive = background,
        },
        groupbar = {
            font_size = 14,
            font_weight_active = "heavy",
            font_weight_inactive = "heavy",
            text_color = surface_tint,
            col = {
                active = primary_fixed_dim,
                inactive = background,
                locked_active = primary_fixed_dim,
                locked_inactive = background,
            },
            indicator_height = 4,
            indicator_gap = 6,
            height = 10,
            render_titles = true,
            scrolling = true,
        },
    },
    dwindle = {
        pseudotile = true,
        preserve_split = true,
    },
    master = {
        new_status = "slave",
        new_on_active = "after",
        smart_resizing = true,
        drop_at_cursor = true,
    },
    scrolling = {
        direction = "right",
        focus_fit_method = 0,
        column_width = 0.5,
    },
    gestures = {
        workspace_swipe_distance = 700,
        workspace_swipe_cancel_ratio = 0.2,
        workspace_swipe_min_speed_to_force = 5,
        workspace_swipe_direction_lock = true,
        workspace_swipe_direction_lock_threshold = 10,
        workspace_swipe_create_new = true,
    },
    binds = {
        workspace_back_and_forth = true,
        allow_workspace_cycles = true,
        pass_mouse_when_bound = false,
    },
    decoration = {
        rounding = 10,
        rounding_power = 2,
        active_opacity = 0.90,
        inactive_opacity = 0.90,
        fullscreen_opacity = 1.0,
        blur = {
            enabled = true,
            size = 1,
            passes = 4,
            new_optimizations = true,
            ignore_opacity = true,
            xray = true,
            vibrancy = 0.24999999999999933,
            noise = 0,
            popups = true,
            popups_ignorealpha = 0.8,
            brightness = 1.0000000000000002,
            contrast = 0.9999999999999997,
            special = false,
            vibrancy_darkness = 0.5000000000000002,
        },
        shadow = {
            enabled = true,
            range = 12,
            render_power = 4,
            color = scrim,
        },
        dim_strength = 0.19999999999999973,
        dim_inactive = false,
    },
    --cursor = {
        --no_hardware_cursors = 0,
        --no_warps = 0,
    --},
    --renderer = {
        --explicit_sync = true,
        --explicit_sync_kms = true,
    --},
    misc = {
        --vfr = true,
        --enable_swallow = false,
        --swallow_regex = "",
        --disable_watchdog_warning = true,
        disable_hyprland_logo = true,
        disable_splash_rendering = false,
        initial_workspace_tracking = 1,
    },
    --xwaylabd = { 
        --force_zero_scaling = true,
    --},
    debug = {
        suppress_errors = true,
    },
})

-- Gestures
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 4, direction = "swipe", action = "move" })
hl.gesture({ fingers = 2, direction = "pinch", action = "float" })

-- Keybindings
-- Legacy variables retained as Lua locals for scripts used by keybinds.
local function expand_vars(cmd)
    cmd = cmd:gsub("%$HYPRSCRIPTS", HYPRSCRIPTS):gsub("%$SCRIPTS", SCRIPTS):gsub("%$mainMod", mainMod)
    return cmd
end
hl.bind("Shift + H", hl.dsp.exec_cmd("hyprctl hyprsunset gamma +10"), { description = "Increase gamma by 10%" })
hl.bind("Alt + H", hl.dsp.exec_cmd("hyprctl hyprsunset gamma -10"), { description = "Reduce gamma by 10%" })
-- Toggle Gamemode Performance Profile directly in Lua
hl.bind("ALT + G", function()
    -- Check if animations are currently active
    if hl.get_config("animations.enabled") == true then
        -- Turn OFF eye candy for Max Performance
        hl.config({
            animations = { enabled = false },
            decoration = {
                blur = { enabled = false },
                shadow = { enabled = false }
            },
            --general = { gaps_in = 0, gaps_out = 0, border_size = 1 }
        })
        hl.exec_cmd("notify-send \"Game-mode\" \"Activated\" -t 2000")
    else
        -- Restore eye candy
        hl.config({
            animations = { enabled = true },
            decoration = {
                blur = { enabled = true },
                shadow = { enabled = true }
            },
            --general = { gaps_in = 0, gaps_out = 0, border_size = 1 }
        })
        hl.exec_cmd("notify-send \"Game-mode\" \"Deactivated\" -t 2000")
    end
end, { description = "Toggle game-mode" })
hl.bind("SUPER + 1", hl.dsp.focus({ workspace = "1" }), { description = "Open workspace 1" })
hl.bind("SUPER + 2", hl.dsp.focus({ workspace = "2" }), { description = "Open workspace 2" })
hl.bind("SUPER + 3", hl.dsp.focus({ workspace = "3" }), { description = "Open workspace 3" })
hl.bind("SUPER + 4", hl.dsp.focus({ workspace = "4" }), { description = "Open workspace 4" })
hl.bind("SUPER + 5", hl.dsp.focus({ workspace = "5" }), { description = "Open workspace 5" })
hl.bind("SUPER + 6", hl.dsp.focus({ workspace = "6" }), { description = "Open workspace 6" })
hl.bind("SUPER + 7", hl.dsp.focus({ workspace = "7" }), { description = "Open workspace 7" })
hl.bind("SUPER + 8", hl.dsp.focus({ workspace = "8" }), { description = "Open workspace 8" })
hl.bind("SUPER + 9", hl.dsp.focus({ workspace = "9" }), { description = "Open workspace 9" })
hl.bind("SUPER + 0", hl.dsp.focus({ workspace = "10" }), { description = "Open workspace 10" })
hl.bind("SUPER + SHIFT + 1", hl.dsp.window.move({ workspace = "1", follow = true }), { description = "Move active window to workspace 1" })
hl.bind("SUPER + SHIFT + 2", hl.dsp.window.move({ workspace = "2", follow = true }), { description = "Move active window to workspace 2" })
hl.bind("SUPER + SHIFT + 3", hl.dsp.window.move({ workspace = "3", follow = true }), { description = "Move active window to workspace 3" })
hl.bind("SUPER + SHIFT + 4", hl.dsp.window.move({ workspace = "4", follow = true }), { description = "Move active window to workspace 4" })
hl.bind("SUPER + SHIFT + 5", hl.dsp.window.move({ workspace = "5", follow = true }), { description = "Move active window to workspace 5" })
hl.bind("SUPER + SHIFT + 6", hl.dsp.window.move({ workspace = "6", follow = true }), { description = "Move active window to workspace 6" })
hl.bind("SUPER + SHIFT + 7", hl.dsp.window.move({ workspace = "7", follow = true }), { description = "Move active window to workspace 7" })
hl.bind("SUPER + SHIFT + 8", hl.dsp.window.move({ workspace = "8", follow = true }), { description = "Move active window to workspace 8" })
hl.bind("SUPER + SHIFT + 9", hl.dsp.window.move({ workspace = "9", follow = true }), { description = "Move active window to workspace 9" })
hl.bind("SUPER + SHIFT + 0", hl.dsp.window.move({ workspace = "10", follow = true }), { description = "Move active window to workspace 10" })
hl.bind("SUPER + Tab", hl.dsp.focus({ workspace = "m+1" }), { description = "Open next workspace" })
hl.bind("SUPER + SHIFT + Tab", hl.dsp.focus({ workspace = "m-1" }), { description = "Open previous workspace" })
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { description = "Open next workspace" })
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }), { description = "Open previous workspace" })
hl.bind("SUPER + CTRL + down", hl.dsp.focus({ workspace = "empty" }), { description = "Open the next empty workspace" })
hl.bind("SUPER + ALT + 1", hl.dsp.window.move({ workspace = "1", follow = false }), { description = "Move active window to workspace 1 silently" })
hl.bind("SUPER + ALT + 2", hl.dsp.window.move({ workspace = "2", follow = false }), { description = "Move active window to workspace 2 silently" })
hl.bind("SUPER + ALT + 3", hl.dsp.window.move({ workspace = "3", follow = false }), { description = "Move active window to workspace 3 silently" })
hl.bind("SUPER + ALT + 4", hl.dsp.window.move({ workspace = "4", follow = false }), { description = "Move active window to workspace 4 silently" })
hl.bind("SUPER + ALT + 5", hl.dsp.window.move({ workspace = "5", follow = false }), { description = "Move active window to workspace 5 silently" })
hl.bind("SUPER + ALT + 6", hl.dsp.window.move({ workspace = "6", follow = false }), { description = "Move active window to workspace 6 silently" })
hl.bind("SUPER + ALT + 7", hl.dsp.window.move({ workspace = "7", follow = false }), { description = "Move active window to workspace 7 silently" })
hl.bind("SUPER + ALT + 8", hl.dsp.window.move({ workspace = "8", follow = false }), { description = "Move active window to workspace 8 silently" })
hl.bind("SUPER + ALT + 9", hl.dsp.window.move({ workspace = "9", follow = false }), { description = "Move active window to workspace 9 silently" })
hl.bind("SUPER + ALT + 0", hl.dsp.window.move({ workspace = "10", follow = false }), { description = "Move active window to workspace 10 silently" })
hl.bind("SUPER + Z", hl.dsp.window.drag(), { mouse = true, description = "Hold to move selected window" })
hl.bind("SUPER + X", hl.dsp.window.resize(), { mouse = true, description = "Hold to resize selected window" })
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }), { description = "Set active window to fullscreen" })
hl.bind("SUPER + CTRL + F", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle active windows into floating mode" })
hl.bind("SUPER + CTRL + T", hl.dsp.exec_cmd("~/.config/hypr/scripts/toggleallfloat.sh"), { description = "Toggle all windows into floating mode" })
hl.bind("SUPER + J", hl.dsp.exec_cmd("hyprctl dispatch togglesplit"), { description = "Toggle split" })
hl.bind("SUPER + left", hl.dsp.focus({ direction = "l" }), { description = "Move focus left" })
hl.bind("SUPER + right", hl.dsp.focus({ direction = "r" }), { description = "Move focus right" })
hl.bind("SUPER + up", hl.dsp.focus({ direction = "u" }), { description = "Move focus up" })
hl.bind("SUPER + down", hl.dsp.focus({ direction = "d" }), { description = "Move focus down" })
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Move window with the mouse" })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window with the mouse" })
hl.bind("SUPER + SHIFT + right", hl.dsp.window.resize({ x = 100, y = 0, relative = true }), { description = "Increase window width with keyboard" })
hl.bind("SUPER + SHIFT + left", hl.dsp.window.resize({ x = -100, y = 0, relative = true }), { description = "Reduce window width with keyboard" })
hl.bind("SUPER + SHIFT + down", hl.dsp.window.resize({ x = 0, y = 100, relative = true }), { description = "Increase window height with keyboard" })
hl.bind("SUPER + SHIFT + up", hl.dsp.window.resize({ x = 0, y = -100, relative = true }), { description = "Reduce window height with keyboard" })
hl.bind("SUPER + G", hl.dsp.group.toggle(), { description = "Toggle window group" })
hl.bind("SUPER + CTRL + left", hl.dsp.group.prev(), { description = "Switch to the previous window in the group" })
hl.bind("SUPER + CTRL + right", hl.dsp.group.next(), { description = "Switch to the next window in the group" })
hl.bind("SUPER + ALT + left", hl.dsp.window.swap({ direction = "l" }), { description = "Swap tiled window left" })
hl.bind("SUPER + ALT + right", hl.dsp.window.swap({ direction = "r" }), { description = "Swap tiled window right" })
hl.bind("SUPER + ALT + up", hl.dsp.window.swap({ direction = "u" }), { description = "Swap tiled window up" })
hl.bind("SUPER + ALT + down", hl.dsp.window.swap({ direction = "d" }), { description = "Swap tiled window down" })
hl.bind("ALT + Tab", hl.dsp.window.cycle_next({ next = true }), { repeating = true, description = "Cycle between windows" })
hl.bind("ALT + Tab", hl.dsp.window.alter_zorder({ mode = "top" }), { repeating = true, description = "Bring active floating window to the top" })
hl.bind("SUPER + CTRL + K", hl.dsp.layout("swapsplit"), { description = "Dwindle Layout- swap current focused window's halves" })
hl.bind("ALT + S", hl.dsp.layout("swapwithmaster master"), { description = "Master Layout - switch current focused window to master" })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -q s +10% && notify-send \"Screen Brightness\" \"$(brightnessctl | grep -o '[0-9]*%' | head -1)\" -t 1000"), { description = "Increase brightness by 10%" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -q s 10%- && notify-send \"Screen Brightness\" \"$(brightnessctl | grep -o '[0-9]*%' | head -1)\" -t 1000"), { description = "Reduce brightness by 10%" })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ 0 && pactl set-sink-volume @DEFAULT_SINK@ +5% && notify-send \"Volume\" \"$(pactl get-sink-volume @DEFAULT_SINK@ | grep -o '[0-9]*%' | head -1)\" -t 1000"), { description = "Volume up" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ 0 && pactl set-sink-volume @DEFAULT_SINK@ -5% && notify-send \"Volume\" \"$(pactl get-sink-volume @DEFAULT_SINK@ | grep -o '[0-9]*%' | head -1)\" -t 1000"), { description = "Volume down" })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle && if pactl get-sink-mute @DEFAULT_SINK@ | grep -q 'yes'; then notify-send \"Volume\" \"Muted\" -t 1000; else notify-send \"Volume\" \"$(pactl get-sink-volume @DEFAULT_SINK@ | grep -o '[0-9]*%' | head -1)\" -t 1000; fi"), { description = "Mute Volume" })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { description = "Audio play pause" })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl pause"), { description = "Audio pause" })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { description = "Audio next" })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { description = "Audio previous" })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle"), { description = "Toggle microphone" })
hl.bind("XF86Calculator", hl.dsp.exec_cmd("~/.config/hyprcandy/settings/calculator.sh"), { description = "Open calculator" })
hl.bind("code:236", hl.dsp.exec_cmd("brightnessctl -d smc::kbd_backlight s +10 && notify-send \"Keyboard Backlight\" \"$(brightnessctl -d smc::kbd_backlight | grep -o '[0-9]*%' | head -1)\" -t 1000"), { description = "Keyboard brghtness up" })
hl.bind("code:237", hl.dsp.exec_cmd("brightnessctl -d smc::kbd_backlight s 10- && notify-send \"Keyboard Backlight\" \"$(brightnessctl -d smc::kbd_backlight | grep -o '[0-9]*%' | head -1)\" -t 1000"), { description = "Keyboard brghtness down" })

-- ═══════════════════════════════════════════════════════════════════════════
--  Window title bars — hc-hyprbars
--
--  Fork of hyprbars: a bar on every window, whose buttons carry that window's own
--  address. Minimize parks the window on special:hidden, because hyprland has no
--  minimize and that is what the dock reads back as "minimized".
--  Everything ships from ~/.config/quickshell/bar/hc-hyprbars/ (no hyprpm, no ISO change).
--  Why each value below is what it is: bar/hc-hyprbars/BAR.md
-- ═══════════════════════════════════════════════════════════════════════════

local HC_HYPRBARS_SO = home("/.config/quickshell/bar/hc-hyprbars/hc-hyprbars.so")
local HC_HYPRBARS_SYNC = home("/.config/quickshell/bar/hc-hyprbars/sync.sh")

-- Copy the prebuilt for this hyprland commit into place, then load and re-run this
-- config: this pass ran before the .so existed, so HC_BARS below was nil. One shell
-- call, because hl.exec_cmd is fire-and-forget and staging must finish before the load.
-- The eval in the middle pre-fills the first paint: bar/hc-hyprbars/BAR.md 'First paint'.
local function hc_hyprbars_load()
    hl.exec_cmd("bash '" .. HC_HYPRBARS_SYNC .. "' --stage -q; " ..
                "hyprctl plugin load '" .. HC_HYPRBARS_SO .. "' && " ..
                "hyprctl eval 'hl.config({plugin={hc_hyprbars={bar_color=primary_container or \"rgba(883333ff)\", bar_color_inactive=inverse_primary or \"rgba(000000ff)\"}}})'; " ..
                "hyprctl reload")
end

-- The same variables general:col.active/inactive_border use, so the Control Center
-- border sliders move the bar with the window border. coloror() guards a missing
-- colors file: a nil omitted from hl.config is harmless, a nil reaching add_button
-- aborts the whole config.
local function coloror(value, fallback)
    if type(value) == "string" and value ~= "" then return value end
    return fallback
end

local HC_BARS = hl.plugin and hl.plugin.hc_hyprbars

if HC_BARS then
    hl.config({
        plugin = {
            hc_hyprbars = {
                enabled = true,
                bar_height = 22,
                bar_padding = 6,
                bar_button_padding = 5,
                bar_buttons_alignment = "right",
                bar_part_of_window = true,
                bar_precedence_over_border = false,
                bar_title_enabled = false,
                bar_blur = false,
                -- solid header: the window itself is translucent, and without this the
                -- desktop shows through the bar. Only the bar's share is dropped.
                bar_opaque = true,
                buttons_on_hover = false,
                icon_on_hover = false,
                -- matches the window border, active and inactive
                bar_color = coloror(primary_container, "rgba(883333ff)"),
                bar_color_inactive = coloror(inverse_primary, "rgba(000000ff)"),
                -- inactive_button_color deliberately absent: while it is set, the plugin
                -- repaints every button with it on unfocus and the lights turn grey
            },
        },
    })

    -- Added first == drawn rightmost, so: [float] .... [green][yellow][red]. That order
    -- also decides what a narrow window drops first (float) and what survives (close).
    -- Fixed traffic-light colours, not theme-derived; the header carries the theme.
    -- The float disc mirrors the dock's Toggle Floating and is pinned left by its own align.
    HC_BARS.add_button({
        icon = "×",
        size = 12,
        bg_color = "rgba(ff5f56ff)",
        fg_color = "rgba(000000ff)",
        action = [[hyprctl dispatch "hl.dsp.window.close({ window = '{selector}' })"]],
    })

    HC_BARS.add_button({
        icon = "–",
        size = 12,
        bg_color = "rgba(ffbd2eff)",
        fg_color = "rgba(000000ff)",
        action = [[hyprctl dispatch "hl.dsp.window.move({ window = '{selector}', workspace = 'special:hidden', silent = true, follow = false })"]],
    })

    HC_BARS.add_button({
        icon = "⛶",
        size = 12,
        bg_color = "rgba(28c840ff)",
        fg_color = "rgba(000000ff)",
        action = [[hyprctl dispatch "hl.dsp.window.fullscreen({ window = '{selector}', mode = 'maximized', action = 'toggle' })"]],
    })

    HC_BARS.add_button({
        icon = "⧉",
        size = 12,
        align = "left",
        bg_color = "rgba(e8e8e8ff)",
        fg_color = "rgba(4a4a4aff)",
        -- then snap + centre, guarded: a resize sent at a tiled window moves its tile split. BAR.md.
        action = [[hyprctl dispatch "hl.dsp.window.float({ window = '{selector}', action = 'toggle' })"; ]] ..
                 [[test "$(hyprctl clients -j | jq -r 'map(select(.address=="{address}"))[0].floating')" = true && { ]] ..
                 [[hyprctl dispatch "hl.dsp.window.resize({ window = '{selector}', x = 800, y = 500 })"; ]] ..
                 [[hyprctl dispatch "hl.dsp.window.center({ window = '{selector}' })"; }]],
    })
end

-- hyprland.start fires before any reload, so the loader runs even when this pass
-- found the plugin absent -- the normal case on a fresh boot.
hl.on("hyprland.start", hc_hyprbars_load)

-- Same hook: this file is the one place every install path reaches, so the rebuild
-- timer enables itself here instead of depending on firstboot or Candy_Update.sh.
hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user enable --now hc-hyprbars-sync.timer >/dev/null 2>&1 || true")
end)

return true
EOF
fi
}

# Function to finish update
finish() {
    _inv_uid="${PKEXEC_UID:-${SUDO_UID:-$(id -u)}}"
    USER_NAME=$(getent passwd "$_inv_uid" | cut -d: -f1)
    USER_HOME=$(getent passwd "$_inv_uid" | cut -d: -f6)
    
    [ -z "$USER_HOME" ] && USER_HOME="$HOME"
    [ -z "$USER_NAME" ] && USER_NAME="$USER"
    
    # Clear persisted update state; sentinels are cleaned up by Quickshell after agent build
    #rm -f "$USER_HOME/.config/hyprcandy/hc-update-state"

    # This script runs fully as ROOT under pkexec, so files it wrote into the
    # user home are root-owned and break the next user-mode run (e.g. install.sh
    # "curl -o ~/.cache/hyprcandy-qs.pkg.tar.zst" -> permission denied)
    # and the desktop session. Hand root-owned pollution back to the user; the
    # -user root guard limits it to pollution so legit files stay untouched.
    if [ "$(id -u)" = "0" ] && [ -n "$USER_NAME" ]; then
        for _p in "$USER_HOME/.hyprcandy" "$USER_HOME/.config" "$USER_HOME/.cache" "$USER_HOME/.local" "$USER_HOME/.HCUpdates" "$USER_HOME/.oh-my-zsh"; do
            [ -e "$_p" ] && find "$_p" -user root -exec chown "$USER_NAME" {} + 2>/dev/null
        done
    fi

    print_success "Done."
    
    return 0
}

    # Main execution
main() {
    # Resolve the INVOKING user: pkexec -> PKEXEC_UID, sudo -> SUDO_UID, else
    # current uid. Without this USER_HOME collapses to "" when the script runs
    # outside pkexec and every "$USER_HOME/..." path becomes "/..." (root fs).
    _inv_uid="${PKEXEC_UID:-${SUDO_UID:-$(id -u)}}"
    USER_NAME=$(getent passwd "$_inv_uid" | cut -d: -f1)
    USER_HOME=$(getent passwd "$_inv_uid" | cut -d: -f6)
    [ -z "$USER_HOME" ] && USER_HOME="${SUDO_HOME:-$HOME}"
    [ -z "$USER_NAME" ] && USER_NAME="$(id -un)"
    cd "$USER_HOME" || cd "$HOME"
	
	# Show multicolored ASCII art
    #show_ascii_art
    #echo
    
    # Automatically setup HyprCandy configuration
    setup_hyprcandy

    # Sync new custom cursors
    #sync_cursors

    # Update shipped permissions list
    #update_permissions

    # Setup default custom config file. NOT used for the hc-hyprbars change: "hypr" is out
    # of SKIP_DIRS for this run, so the merge above already delivers hyprviz.lua and
    # window-rules.lua. This function overwrites hyprland.lua and hyprviz.lua wholesale
    # from its heredocs, which would discard personal edits for no added benefit. If it is
    # ever enabled, its hyprviz.lua bar section has to match the live one - it is the same
    # text, kept in sync from the bar banner down. Re-sync after any bar change or a fresh
    # desktop gets the legacy row; what the row means is in quickshell/bar/hc-hyprbars/BAR.md.
    #setup_custom_config

    # hc-hyprbars prebuilt plugin + its rebuild timer (silent, idempotent)
    setup_hc_hyprbars
    
    # Function to finish update
    finish
}

# Run main function
main "$@"
