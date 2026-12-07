#!/bin/bash

# HyprCandy Installer Script
# This script installs Hyprland and related packages from AUR

#set -e  # Exit on any error

# Colors for outputf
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
DISPLAY_MANAGER="sddm"
DISPLAY_MANAGER_SERVICE="sddm"
LIBREOFFICE_CHOICE=""
SHELL_CHOICE=""
HYPR_CHOICE=""
PANEL_CHOICE="waybar"
BROWSER_CHOICE=""
AUR_HELPER=""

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
    echo -e "${WHITE}                           Welcome to the HyprCandy Installer!${NC}"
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

# Function to choose display manager
choose_display_manager() {
    echo -e "${CYAN}Choose your display manager:${NC}"
    echo "1) SDDM with Sugar Candy theme (HyprCandy automatic background set according to applied wallpaper)"
    echo "2) GDM with GDM settings app (GNOME Display Manager and customization app)"
    echo
    
    while true; do
        echo -e "${YELLOW}Enter your choice (1 for SDDM, 2 for GDM):${NC}"
        read -r dm_choice
        case $dm_choice in
            1)
                DISPLAY_MANAGER="sddm"
                DISPLAY_MANAGER_SERVICE="sddm"
                print_status "Selected SDDM with Sugar Candy theme and HyprCandy automatic background setting"
                break
                ;;
            2)
                DISPLAY_MANAGER="gdm"
                DISPLAY_MANAGER_SERVICE="gdm"
                print_status "Selected GDM with GDM settings app"
                break
                ;;
            *)
                print_error "Invalid choice. Please enter 1 or 2."
                ;;
        esac
    done
}

choose_panel() {
    echo -e "${CYAN}Choose your panel: you can also rerun the script to switch from either or regenerate HyprCandy's default panel setup:${NC}"
    echo -e "${GREEN}1) Waybar${NC}"
    echo "   • Light with fast startup/reload for a 'taskbar' like experience"
    echo "   • Highly customizable"
    echo "   • Fast live wallpaper application through caching and easier background setup"
    echo ""
    echo -e "${GREEN}2) Hyprpanel${NC}"
    echo "   • Easy to theme through its interface"
    echo "   • Has an autohide feature when only one window is open"
    echo "   • Much slower to relaunch after manually killing (when multiple windows are open)"
    echo "   • Recommended for users who don't mind an always-on panel"
    echo "   • Longer process to set backgrounds and slower for live backgrounds"
    echo ""
    
    read -rp "Enter 1 or 2: " panel_choice
    case $panel_choice in
        1) PANEL_CHOICE="waybar" ;;
        2) PANEL_CHOICE="hyprpanel" ;;
        *) 
            print_error "Invalid choice. Please enter 1 or 2."
            echo ""
            choose_panel  # Recursively ask again
            ;;
    esac
    echo -e "${GREEN}Panel selected: $PANEL_CHOICE${NC}"
}

# Function to choose shell
choose_shell() {
    echo -e "${CYAN}Choose your shell: you can also rerun the script to switch from either or regenerate HyprCandy's default shell setup:${NC}"
    echo "1) Fish - A modern shell with builtin fzf search, intelligent autosuggestions and syntax highlighting (Fisher plugins + Starship prompt)"
    echo "2) Zsh - Powerful shell with extensive customization (Zsh plugins + Oh My Zsh + Starship prompt)"
    echo "3) Bash - Classic, ubiquitous shell kept lightweight (Starship prompt + HyprCandy aliases)"
    echo
    
    while true; do
        echo -e "${YELLOW}Enter your choice (1 for Fish, 2 for Zsh, 3 for Bash):${NC}"
        read -r shell_choice
        case $shell_choice in
            1)
                SHELL_CHOICE="fish"
                print_status "Selected Fish shell with builtin features, plugins and Starship configuration"
                break
                ;;
            2)
                SHELL_CHOICE="zsh"
                print_status "Selected Zsh with plugins, Oh My Zsh integration and Starship configuration"
                break
                ;;
            3)
                SHELL_CHOICE="bash"
                print_status "Selected Bash with the shared Starship prompt and HyprCandy aliases"
                break
                ;;
            *)
                print_error "Invalid choice. Please enter 1, 2 or 3."
                ;;
        esac
    done
}

choose_browser() {
    echo -e "${CYAN}Choose your browser:${NC}"
    echo "1) Brave (Seemless integration with HyprCandy GTK and Qt theme through its Appearance settings, fast, secure and privacy-focused browser)"
    echo "2) Firefox (Themed through python-pywalfox by running pywalfox update in the terminal, open-source browser with a focus on privacy)"
    echo "3) Zen Browser (Themed through zen mods and slightly through python-pywalfox by running pywalfox update in the terminal, open-source browser with a focus on privacy)"
    echo "4) Librewolf (Open-source browser with a focus on privacy, highly customizable manually)"
    echo "5) Other (Please install your own browser post-installation)"
    read -rp "Enter 1, 2, 3, 4 or 5: " browser_choice
    case $browser_choice in
        1) BROWSER_CHOICE="brave" ;;
        2) BROWSER_CHOICE="firefox" ;;
        3) BROWSER_CHOICE="zen-browser-bin" ;;
        4) BROWSER_CHOICE="librewolf" ;;
        5) BROWSER_CHOICE="Other" ;;
        *) print_error "Invalid choice. Please enter 1, 2, 3, 4 or 5." ;;
    esac
    echo -e "${GREEN}Browser selected: $BROWSER_CHOICE${NC}"
}

choose_hyprland() {
    echo -e "${CYAN}Choose your Hyprland package variant:${NC}"
    echo "1) hyprland     — stable release ('recommended' packaged stable releases, fixes recieved on next release)"
    echo "2) hyprland-git — latest development build (bleeding edge, may have occasional instability but with frequent fixes)"
    read -rp "Enter 1 or 2: " hypr_choice
    case $hypr_choice in
        1) HYPR_CHOICE="1" ;;
        2) HYPR_CHOICE="2" ;;
        *) print_error "Invalid choice. Please enter 1 or 2." ;;
    esac
    echo -e "${GREEN}Hyprland variant selected: $HYPR_CHOICE${NC}"
}

install_libreoffice() {
    echo -e "${YELLOW}Would you like to install the libreoffice suite? (n/Y)${NC}"
    read -r response
    case "$response" in
        [nN][oO]|[nN])
            print_status "Installation skipped."
            ;;
        *)
            LIBREOFFICE_CHOICE="Yes"
            ;;
    esac
}

# Function to install yay
install_yay() {
    print_status "Installing yay..."
    cd /tmp
    git clone https://aur.archlinux.org/yay.git
    cd yay
    makepkg -si --noconfirm
    cd /tmp
    rm -rf yay
    print_success "yay installed successfully!"
}

# Function to install paru
install_paru() {
    print_status "Installing paru..."
    cd /tmp
    git clone https://aur.archlinux.org/paru.git
    cd paru
    makepkg -si --noconfirm
    cd /tmp
    rm -rf paru
    print_success "paru installed successfully!"
}

# Check if AUR helper is installed or install one
check_or_install_aur_helper() {
    if command -v yay &> /dev/null; then
        AUR_HELPER="yay"
        print_status "Found yay - using as AUR helper"
    elif command -v paru &> /dev/null; then
        AUR_HELPER="paru"
        print_status "Found paru - using as AUR helper"
    else
        print_warning "No AUR helper found. You need to install one."
        echo
        echo "Available AUR helpers:"
        echo "1) yay - Yet Another Yogurt (Go-based, fast)"
        echo "2) paru - Paru is based on yay (Rust-based, feature-rich)"
        echo
        while true; do
            echo -e "${YELLOW}Choose which AUR helper to install (1 for yay, 2 for paru):${NC}"
            read -r choice
            case $choice in
                1)
                    # Check if base-devel and git are installed
                    print_status "Ensuring base-devel and git are installed..."
                    sudo pacman -S --needed --noconfirm base-devel git
                    install_yay
                    AUR_HELPER="yay"
                    break
                    ;;
                2)
                    # Check if base-devel and git are installed
                    print_status "Ensuring base-devel and git are installed..."
                    sudo pacman -S --needed --noconfirm base-devel git
                    install_paru
                    AUR_HELPER="paru"
                    break
                    ;;
                *)
                    print_error "Invalid choice. Please enter 1 or 2."
                    ;;
            esac
        done
    fi
}

# Function to build package list based on display manager choice
build_package_list() {
    # Hyprland ecosystem — variant chosen earlier by the user
    if [ "$HYPR_CHOICE" = "2" ]; then
        hyprland_packages=(
            "hyprland-git"
            "hyprcursor-git"
            "hyprgraphics-git"
            "hypridle-git"
            "hyprland-protocols-git"
            "hyprland-qt-support-git"
            "hyprlang-git"
            "hyprlock-git"
            "hyprpaper-git"
            "hyprpicker-git"
            "hyprpolkitagent-git"
            "hyprsunset-git"
            "hyprutils-git"
            "hyprwayland-scanner-git"
            "hyprshutdown-git"
            "hyprpm-git"
        )
    else
        hyprland_packages=(
            "hyprland"
            "hyprcursor"
            "hyprgraphics"
            "hypridle"
            "hyprland-protocols"
            "hyprland-qt-support"
            "hyprlang"
            "hyprlock"
            "hyprpaper"
            "hyprpicker"
            "hyprpolkitagent"
            "hyprsunset"
            "hyprutils"
            "hyprwayland-scanner"
            "hyprshutdown"
            "hyprpm"
        )
    fi
	
	packages=(
        "${hyprland_packages[@]}"
		
		# Portal (same for both variants)
        "xdg-desktop-portal"
        "xdg-desktop-portal-hyprland"
        "xdg-desktop-portal-gtk"
        
        # Packages
        "pacman-contrib"
        #"shelly"
        "cargo"
        "rebuild-detector"
        #"equibop"
        "python"
        "uv"
        "npm"
        "npm-check-updates"
        "nodejs"
        
        # Dependacies
        "meson" 
        "cpio" 
        "cmake"
        "cli11"
        
        # GNOME components (always include gnome-control-center and gnome-tweaks)
        #"mutter"
        #"gnome-control-center"
        #"gnome-tweaks"
        "gvfs"
		#"gjs"
		#"gtk4-layer-shell"
        "gnome-disk-utility"
        "gnome-color-manager"
		"gnome-software"
        #"gnome-weather"
        #"gnome-calendar"
        #"gnome-system-monitor"
        "gnome-calculator"
        "evince"
        "libsecret"
        "secrets"
        "impression"
        
        # Terminals and file manager
        "kitty"
        "nautilus"
        
        # Qt and GTK theming
        "adw-gtk-theme"
        "qt5ct"
        "qt5-imageformats"
        "qt5-graphicaleffects"
        "qt5-quickcontrols2"
        "qt6ct"
		"qt6-imageformats"
		"python-pyqt6-webengine"
        "attica"
        "frameworkintegration" 
        "knewstuff" 
        "syndication" 
        "darkly-bin"
        "archlinux-xdg-menu" 
        "kservice"
        "nwg-look"
        
        # System utilities
        "hostapd"
        "openssh"
		"switcheroo-control"
        "bubblewrap"
        "nwg-displays"
        "uwsm"
        "nm-connection-editor"
        "proton-vpn-gtk-app"
        "flatpak"
        "docker"
        "ufw"
        "git"
        "github-cli"
        "coolercontrol"

	# Launcher workspace local models
        "ollama"
        
        # Wallpaper and screenshot tools
       	"imagemagick"
        "awww"
        "grimblast-git"
        #"wob"
        "gpu-screen-recorder"
        "gpu-screen-recorder-qt"
        "slurp"
        "satty"
        
        # System tools
        "brightnessctl"
        "playerctl"
        # tuned replaces power-profiles-daemon: tuned-cachy-ppd Conflicts (and
        # Provides) it, so leaving ppd here would make paru refuse the whole
        # swap. lact is the package behind the lactd enable below.
        "tuned-cachy"
        "tuned-cachy-ppd"
        "lact"
        
        # Audio system
        "pipewire"
        "pipewire-jack"
        "pipewire-pulse"
        "pipewire-alsa"
        "alsa-utils"
        "easyeffects"
	    "easyeffects-bundy01-presets"
        
        # System monitoring
        "btop"
        "nvtop"
        "htop"
        
        # Customization
        "python-pillow"
        "rust"
        "matugen-bin"
		"python-pywal16"
		"python-colorthief"
        #"hyprviz-bin"
        
        # Editors
        "gedit"
        "neovim"
        "micro"
        
        # Utilities
        "fzf"
        "xdg-utils"
        "zip"
        "p7zip"
        "wtype"
        "cava"
        "downgrade"
        "ntfs-3g"
        "fuse"
        "video-trimmer"
        "eog"
        "inotify-tools"
        "bc"
        "libnotify"
        "pyprland"
        "pkgfile"
        
        # Fonts and emojis
        "ttf-dejavu-sans-code"
        "ttf-cascadia-code-nerd"
        "ttf-cascadia-mono-nerd"
        "ttf-fantasque-nerd"
        "ttf-firacode-nerd"
        "ttf-jetbrains-mono-nerd"
        "ttf-nerd-fonts-symbols"
        "ttf-nerd-fonts-symbols-common"
        "ttf-nerd-fonts-symbols-mono"
        "ttf-meslo-nerd"
        "powerline-fonts"
        "noto-fonts-emoji"
        "noto-color-emoji-fontconfig"
        "awesome-terminal-fonts"
        
        # Clipboard
        "cliphist"
        
        # Browser and themes
        #"adw-gtk-theme"
        #"adwaita-qt6"   Keeping the libadwaita default which is themed by my matugen setup
        #"adwaita-qt-git"
        # Only the variant the dotfiles actually select (Tela-circle-black). -all pulls 15
        # packages: 689k paths and 2.7 GiB on disk; system-update.sh offers the pack on
        # demand to anyone who wants to pick a different one in GTK Settings.
        "tela-circle-icon-theme-black"
        
        # Cursor themes
        #"bibata-cursor-theme-bin"
        #"qogir-cursor-theme"
        
        # Entertainment
        "spotify-launcher"
        
        # System info
        "fastfetch"
        
        # GTK development libraries
        "gtkmm-4.0"
        "gtksourceview3"
        "gtksourceview4"
        "gtksourceview5"

        # Fun stuff
        "asciiquarium"
        "tty-clock"
        "cmatrix"
        "pipes.sh"
        
        # Configuration management
        "stow"
    )
    
    # Add display manager specific packages
    if [ "$DISPLAY_MANAGER" = "sddm" ]; then
        packages+=("sddm" "sddm-sugar-candy-git")
        print_status "Added SDDM and Sugar Candy theme to package list"
    elif [ "$DISPLAY_MANAGER" = "gdm" ]; then
        packages+=("gdm" "gdm-settings")
        print_status "Added GDM and GDM settings to package list"
    fi
    
    # Add shell specific packages
    if [ "$SHELL_CHOICE" = "fish" ]; then
        packages+=(
            "fish"
            "fisher"
            "starship"
        )
        print_status "Added Fish shell and modern tools to package list"
    elif [ "$SHELL_CHOICE" = "zsh" ]; then
        packages+=(
            "zsh"
            "zsh-completions"
            "zsh-autosuggestions"
            "zsh-history-substring-search"
            "zsh-syntax-highlighting"
            "starship"
            "oh-my-zsh-git"
        )
        print_status "Added Zsh and Oh My Zsh ecosystem with Starship to package list"
    elif [ "$SHELL_CHOICE" = "bash" ]; then
        packages+=(
            "bash"
            "bash-completion"
            "starship"
        )
        print_status "Added Bash, bash-completion and Starship to package list"
    fi
    
    
    # Add panel based on user choice
    if [ "$PANEL_CHOICE" = "waybar" ]; then
        echo ""
    else
        packages+=(
        "ags-hyprpanel-git"
        "mako"
        )
        print_status "Added Hyprpanel to package list"
    fi

    # Add libreoffice based on user choice
    if [ "$LIBREOFFICE_CHOICE" = "Yes" ]; then
        packages+=(
            "libreoffice-fresh"
        )
        print_status "Added LibreOffice to package list"
    fi

    # Add browser based on user choice
    if [ "$BROWSER_CHOICE" = "brave" ]; then
        packages+=(
            "brave-bin"
        )
        print_status "Added Brave to package list"
    elif [ "$BROWSER_CHOICE" = "firefox" ]; then
        packages+=(
            "firefox"
            "python-pywalfox"
        )
        print_status "Added Firefox to package list"
    elif [ "$BROWSER_CHOICE" = "zen-browser-bin" ]; then
        packages+=(
            "zen-browser-bin"
            "python-pywalfox"
        )
        print_status "Added Zen Browser to package list"
    elif [ "$BROWSER_CHOICE" = "librewolf" ]; then
        packages+=(
            "librewolf"
            "python-pywalfox"
        )
        print_status "Added Librewolf to package list"
    elif [ "$BROWSER_CHOICE" = "Other" ]; then
        print_status "Please install your own browser post-installation"
    fi
}

# Function to install packages
install_packages() {
    local conf="/etc/pacman.conf"

    # Ensure the chaotic-aur repo is configured so prebuilt AUR packages resolve
    # quickly for the rest of this install. Runs only when the repo is absent:
    # fetch/sign the primary key, install the keyring + mirrorlist, append the
    # repo as the LAST section of pacman.conf, then sync so it is usable now.
    if ! grep -qE '^[[:space:]]*\[chaotic-aur\]' "$conf"; then
        print_status "chaotic-aur not found — configuring keyring, mirrorlist and repo..."
        sudo pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com
        sudo pacman-key --lsign-key 3056513887B78AEB
        sudo pacman -U --noconfirm \
            'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst' \
            'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst'
        printf '\n[chaotic-aur]\nInclude = /etc/pacman.d/chaotic-mirrorlist\n' | sudo tee -a "$conf" >/dev/null
        sudo pacman -Sy
    fi

    # Uncomment Color if commented out
    grep -q "^#Color" "$conf" && sudo sed -i "s/^#Color/Color/" "$conf"

    # ILoveCandy doesn't exist on vanilla Arch — add it after Color if missing
    grep -q "^ILoveCandy" "$conf" || sudo sed -i "/^Color$/a\\ILoveCandy" "$conf"
    
    print_status "Handling conflicting packages first..."
    if pacman -Qi jack &>/dev/null; then
        print_status "Removing jack package..."
        $AUR_HELPER -Rdd --noconfirm jack
    else
        echo ""
    fi
    
    
    print_status "Starting installation of ${#packages[@]} packages using $AUR_HELPER..."
    
    # Install packages in batches to avoid potential issues
    local batch_size=10
    local total=${#packages[@]}
    local installed=0
    local failed=()
    
    for ((i=0; i<total; i+=batch_size)); do
        local batch=("${packages[@]:i:batch_size}")
        print_status "Installing batch $((i/batch_size + 1)): ${batch[*]}"
        
        if $AUR_HELPER -S --noconfirm --needed "${batch[@]}"; then
            installed=$((installed + ${#batch[@]}))
            print_success "Batch $((i/batch_size + 1)) installed successfully"
        else
            print_warning "Some packages in batch $((i/batch_size + 1)) failed to install"
            # Try installing packages individually to identify failures
            for pkg in "${batch[@]}"; do
                if ! $AUR_HELPER -S --needed "$pkg"; then
                    failed+=("$pkg")
                    print_error "Failed to install: $pkg"
                else
                    installed=$((installed + 1))
                fi
            done
        fi
        
        # Small delay between batches
        sleep 2
    done
    
    print_status "Installation completed!"
    print_success "Successfully installed: $installed packages"
    
    if [ ${#failed[@]} -gt 0 ]; then
        print_warning "Failed to install ${#failed[@]} packages:"
        printf '%s\n' "${failed[@]}"
        echo
        print_status "You can try installing failed packages manually:"
        echo "$AUR_HELPER -S ${failed[*]}"
    fi

    # Prevent notification daemon conflicts
    if [ "$PANEL_CHOICE" = "waybar" ]; then
        if pacman -Qi mako &>/dev/null; then
            print_status "Removing mako since you chose waybar to avoid conflicts with swaync..."
            $AUR_HELPER -R --noconfirm mako
			$AUR_HELPER -R --noconfirm swaync
        else
            echo ""
        fi
    else
        if pacman -Qi swaync &>/dev/null; then
            print_status "Removing swaync since you chose hyprpanel to avoid conflicts with mako..."
            $AUR_HELPER -R --noconfirm swaync
        else
            echo ""
        fi
    fi

    cargo install cargo-update wallust
    
    # Add flathub repo
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
}

# Function to setup Fish shell configuration
setup_fish() {
    print_status "Setting up Fish shell configuration..."
    
    # Set Fish as default shell
    if command -v fish &> /dev/null; then
        print_status "Setting Fish as default shell..."
        chsh -s $(which fish)
        print_success "Fish set as default shell"
    else
        print_error "Fish not found. Please install Fish first."
        return 1
    fi
    
    # Ensure Fisher function exists
mkdir -p ~/.config/fish/functions
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish -o ~/.config/fish/functions/fisher.fish

# Now install plugins using fisher (must be in a proper Fish shell)
fish -c '
    fisher install jorgebucaran/fisher
    fisher install \
        jorgebucaran/autopair.fish \
        jethrokuan/z \
        patrickf1/fzf.fish \
        franciscolourenco/done
'
    
    # Configure Starship prompt
    if command -v starship &> /dev/null; then
        print_status "Configuring Starship prompt for Fish..."
        
        # Add Starship to Fish config
        echo 'starship init fish | source' >> "$HOME/.config/fish/config.fish"
        
        # Create Starship config
        mkdir -p "$HOME/.config"
        cat > "$HOME/.config/starship.toml" << 'EOF'
# Starship Configuration for HyprCandy
format = """
$username\
$hostname\
$time $directory\
$git_branch\
$git_state\
$git_status\
$git_metrics\
$fill\
$nodejs\
$python\
$rust\
$golang\
$php\
$java\
$kotlin\
$haskell\
$swift\
$cmd_duration $jobs\
$line_break\
$character"""

[fill]
symbol = ""

[username]
style_user = "bold cyan"
style_root = "bold red"
format = "[󱞬](grey) [](red) [](cyan) [$user](grey) [](red) ($style)"
show_always = true

[directory]
style = "cyan"
read_only = " 🔒"
truncation_length = 4
truncate_to_repo = false

[character]
success_symbol = "[󱞪](grey) [](red)"
error_symbol = "[󱞪](grey) [x](red)"
vimcmd_symbol = "[󱞪](grey) [](green)"

[git_branch]
symbol = "[](red) 🌱 "
truncation_length = 4
truncation_symbol = ""
style = "cyan"

[git_status]
ahead = "⇡${count}"
diverged = "⇕⇡${ahead_count}⇣${behind_count}"
behind = "⇣${count}"
deleted = "x"

[nodejs]
symbol = "[](red) 💠 "
style = "bold grey"

[python]
symbol = "[](red) 🐍 "
style = "bold yellow"

[rust]
symbol = "[](red) ⚙️ "
style = "bold red"

[time]
format = '[](cyan) [\[ $time \]](grey) [](red)($style)'#🕙
time_format = "%T"
disabled = false
style = "bright-white"

[cmd_duration]
format = "[](red) ⏱️ [$duration]($style)"
style = "grey"

[jobs]
symbol = "[](red) ⚡ "
style = "bold cyan"
EOF
        
        print_success "Starship configured for Fish"
    fi
    
    # Add useful Fish functions and aliases
    cat > "$HOME/.config/fish/config.fish" << 'EOF'
# HyprCandy Fish Configuration

# Set environment variables
set -gx HYPRLAND_LOG_WS 1
set -x EDITOR micro
set -x BROWSER firefox
set -x TERMINAL kitty

# Add local bin to PATH
if test -d ~/.local/bin
    set -x PATH ~/.local/bin $PATH
end

# HyprCandy: cargo bin on PATH
if test -d ~/.cargo/bin
    set -x PATH ~/.cargo/bin $PATH
end

# Aliases
alias ll="ls -alF"
alias la="ls -A"
alias l="ls -CF"
alias ..="cd .."
alias ...="cd ../.."
alias grep="grep --color=auto"
alias fgrep="fgrep --color=auto"
alias egrep="egrep --color=auto"
alias update="sudo pacman -Syu"
alias install="sudo pacman -S"
alias search="pacman -Ss"
alias remove="sudo pacman -R"
alias autoremove="sudo pacman -Rs (pacman -Qtdq)"
alias cls="clear"
alias h="history"
alias j="jobs -l"
alias df="df -h"
alias du="du -h"
alias mkdir="mkdir -pv"
alias wget="wget -c"
alias ff="fastfetch"

# Git aliases
alias g="git clone --depth 1"
alias ga="git add ."
alias gc="git commit -m"
function gp
    # Ensure .config/hypr are gitignored before every push
    if not grep -qF ".config/hypr" .gitignore 2>/dev/null
        echo ".config/hypr/hyprviz.conf" >> .gitignore
	    echo ".config/hypr/monitors.conf" >> .gitignore
        git add .gitignore
        git commit -m "chore: ignore personal config dirs"
    end
    git push
end
alias gl="git pull"
alias gs="git status"
alias gd="git diff"
alias gco="git checkout"
alias gb="git branch"
alias glog="git log --oneline --graph --decorate"

# System information
alias sysinfo="fastfetch"
alias weather="curl wttr.in"

# Fun stuff
alias matrix="cmatrix -a -b -r"
alias pipes="pipes.sh"
alias clock="tty-clock -s -c"
alias sea="asciiquarium"

# Start HyprCandy fastfetch
fastfetch

# Initialize Starship prompt
if type -q starship
    starship init fish | source
end

# Welcome message
function fish_greeting
end

EOF
    
    print_success "Fish shell configuration completed!"
}

# Function to setup Bash configuration
setup_bash() {
    print_status "Setting up Bash shell configuration..."

    # Set Bash as default shell
    if command -v bash &> /dev/null; then
        print_status "Setting Bash as default shell..."
        chsh -s $(which bash)
        print_success "Bash set as default shell"
    else
        print_error "Bash not found. Please install Bash first."
        return 1
    fi

    # Configure Starship prompt (shared design with Fish/Zsh)
    if command -v starship &> /dev/null; then
        print_status "Configuring Starship prompt for Bash..."
        mkdir -p "$HOME/.config"
        cat > "$HOME/.config/starship.toml" << 'EOF'
# Starship Configuration for HyprCandy
format = """
$username\
$hostname\
$time $directory\
$git_branch\
$git_state\
$git_status\
$git_metrics\
$fill\
$nodejs\
$python\
$rust\
$golang\
$php\
$java\
$kotlin\
$haskell\
$swift\
$cmd_duration $jobs\
$line_break\
$character"""

[fill]
symbol = ""

[username]
style_user = "bold cyan"
style_root = "bold red"
format = "[󱞬](grey) [](red) [](cyan) [$user](grey) [](red) ($style)"
show_always = true

[directory]
style = "cyan"
read_only = " 🔒"
truncation_length = 4
truncate_to_repo = false

[character]
success_symbol = "[󱞪](grey) [](red)"
error_symbol = "[󱞪](grey) [x](red)"
vimcmd_symbol = "[󱞪](grey) [](green)"

[git_branch]
symbol = "[](red)  "
truncation_length = 4
truncation_symbol = ""
style = "cyan"

[git_status]
ahead = "⇡${count}"
diverged = "⇕⇡${ahead_count}⇣${behind_count}"
behind = "⇣${count}"
deleted = "x"

[nodejs]
symbol = "[](red) 💠 "
style = "bold grey"

[python]
symbol = "[](red) 🐍 "
style = "bold yellow"

[rust]
symbol = "[](red) ⚙️ "
style = "bold red"

[time]
format = '[](cyan) [\[ $time \]](grey) [](red)($style)'#🕙
time_format = "%T"
disabled = false
style = "bright-white"

[cmd_duration]
format = "[](red) ⏱️ [$duration]($style)"
style = "grey"

[jobs]
symbol = "[](red) ⚡ "
style = "bold cyan"
EOF
        print_success "Starship configured for Bash"
    fi

    # Login shells read ~/.bash_profile; have it source ~/.bashrc
    cat > "$HOME/.bash_profile" << 'EOF'
# HyprCandy Bash Profile
if [ -f ~/.bashrc ]; then
    . ~/.bashrc
fi
EOF

    # Add useful Bash aliases and Starship init
    cat > "$HOME/.bashrc" << 'EOF'
# HyprCandy Bash Configuration

# Set environment variables
export HYPRLAND_LOG_WS=1
export EDITOR=micro
export BROWSER=firefox
export TERMINAL=kitty

# Add local bin to PATH
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) [ -d "$HOME/.local/bin" ] && export PATH="$HOME/.local/bin:$PATH" ;;
esac

# HyprCandy: cargo bin on PATH
case ":$PATH:" in
  *":$HOME/.cargo/bin:"*) ;;
  *) [ -d "$HOME/.cargo/bin" ] && export PATH="$HOME/.cargo/bin:$PATH" ;;
esac

# Aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias ...='cd ../..'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias update='sudo pacman -Syu'
alias install='sudo pacman -S'
alias search='pacman -Ss'
alias remove='sudo pacman -R'
alias c='clear'
alias h='history'
alias j='jobs -l'
alias df='df -h'
alias du='du -h'
alias mkdir='mkdir -pv'
alias wget='wget -c'
alias ff='fastfetch'

# Git aliases
alias g='git clone --depth 1'
alias ga='git add .'
alias gc='git commit -m'
gp() {
    # Ensure .config/hypr are gitignored before every push
    if ! grep -qF ".config/hypr" .gitignore 2>/dev/null; then
        echo ".config/hypr/hyprviz.conf" >> .gitignore
        echo ".config/hypr/monitors.conf" >> .gitignore
        git add .gitignore
        git commit -m "chore: ignore personal config dirs"
    fi
    git push
}
alias gl='git pull'
alias gs='git status'
alias gd='git diff'
alias gco='git checkout'
alias gb='git branch'
alias glog='git log --oneline --graph --decorate'

# System information
alias sysinfo='fastfetch'
alias weather='curl wttr.in'

# Fun stuff
alias matrix='cmatrix -a -b -r'
alias pipes='pipes.sh'
alias clock='tty-clock -s -c'
alias sea='asciiquarium'

# Larger, deduplicated history
shopt -s histappend
HISTSIZE=50000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups

# Bash completion plugin
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# fzf key-bindings + completion
if command -v fzf > /dev/null 2>&1; then
  source <(fzf --bash 2>/dev/null) || { [ -f "$HOME/.fzf.bash" ] && . "$HOME/.fzf.bash"; }
fi

# Start HyprCandy fastfetch
fastfetch

# Initialize Starship prompt
if command -v starship > /dev/null 2>&1; then
    eval "$(starship init bash)"
fi
EOF

    print_success "Bash shell configuration completed!"
}

# Function to setup Zsh configuration
setup_zsh() {
    print_status "Setting up Zsh shell configuration..."
    
    # Set Zsh as default shell
    if command -v zsh &> /dev/null; then
        print_status "Setting Zsh as default shell..."
        chsh -s $(which zsh)
        print_success "Zsh set as default shell"
    else
        print_error "Zsh not found. Please install Zsh first."
        return 1
    fi
    
    # Install Oh My Zsh if not already installed
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        print_status "Installing Oh My Zsh..."
        RUNZSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
        print_success "Oh My Zsh installed"
    fi
    
    # Configure Starship prompt
    if command -v starship &> /dev/null; then
        print_status "Configuring Starship prompt for Zsh..."
        
        # Create Starship config (same as Fish setup)
        mkdir -p "$HOME/.config"
        cat > "$HOME/.config/starship.toml" << 'EOF'
# Starship Configuration for HyprCandy
format = """
$username\
$hostname\
$time $directory\
$git_branch\
$git_state\
$git_status\
$git_metrics\
$fill\
$nodejs\
$python\
$rust\
$golang\
$php\
$java\
$kotlin\
$haskell\
$swift\
$cmd_duration $jobs\
$line_break\
$character"""

[fill]
symbol = ""

[username]
style_user = "bold cyan"
style_root = "bold red"
format = "[󱞬](grey) [](red) [](cyan) [$user](grey) [](red) ($style)"
show_always = true

[directory]
style = "cyan"
read_only = " 🔒"
truncation_length = 4
truncate_to_repo = false

[character]
success_symbol = "[󱞪](grey) [](red)"
error_symbol = "[󱞪](grey) [x](red)"
vimcmd_symbol = "[󱞪](grey) [](green)"

[git_branch]
symbol = "[](red) 🌱 "
truncation_length = 4
truncation_symbol = ""
style = "cyan"

[git_status]
ahead = "⇡${count}"
diverged = "⇕⇡${ahead_count}⇣${behind_count}"
behind = "⇣${count}"
deleted = "x"

[nodejs]
symbol = "[](red) 💠 "
style = "bold grey"

[python]
symbol = "[](red) 🐍 "
style = "bold yellow"

[rust]
symbol = "[](red) ⚙️ "
style = "bold red"

[time]
format = '[](cyan) [\[ $time \]](grey) [](red)($style)'#🕙
time_format = "%T"
disabled = false
style = "bright-white"

[cmd_duration]
format = "[](red) ⏱️ [$duration]($style)"
style = "grey"

[jobs]
symbol = "[](red) ⚡ "
style = "bold cyan"
EOF
        
        # Create .zshrc with Starship configuration
        cat > "$HOME/.zshrc" << 'EOF'
# HyprCandy Zsh Configuration with Oh My Zsh and Starship

# Oh My Zsh configuration
export ZSH="$HOME/.oh-my-zsh"

# Set environment variables
export HYPRLAND_LOG_WS=1
export EDITOR=micro
export BROWSER=firefox
export TERMINAL=kitty

# Add local bin to PATH
if [ -d "$HOME/.local/bin" ]; then
    export PATH="$HOME/.local/bin:$PATH"
fi

# HyprCandy: cargo bin on PATH
if [ -d "$HOME/.cargo/bin" ]; then
    export PATH="$HOME/.cargo/bin:$PATH"
fi

# Initialize Starship prompt
if command -v starship > /dev/null 2>&1; then
    eval "$(starship init zsh)"
fi

# Source Oh My Zsh
source $ZSH/oh-my-zsh.sh

# Aliases
alias ll="ls -alF"
alias la="ls -A"
alias l="ls -CF"
alias ..="cd .."
alias ...="cd ../.."
alias grep="grep --color=auto"
alias fgrep="fgrep --color=auto"
alias egrep="egrep --color=auto"
alias update="sudo pacman -Syu"
alias install="sudo pacman -S"
alias search="pacman -Ss"
alias remove="sudo pacman -R"
alias autoremove='sudo pacman -Rs $(pacman -Qtdq)'
alias c="clear"
alias h="history"
alias j="jobs -l"
alias df="df -h"
alias du="du -h"
alias mkdir="mkdir -pv"
alias wget="wget -c"
alias ff="fastfetch"

# Git aliases
alias g="git clone --depth 1"
alias ga="git add ."
alias gc="git commit -m"
gp() {
    # Ensure .config/hypr are gitignored before every push
    if ! grep -qF ".config/hypr" .gitignore 2>/dev/null; then
        echo ".config/hypr/hyprviz.conf" >> .gitignore
	    echo ".config/hypr/monitors.conf" >> .gitignore
        git add .gitignore
        git commit -m "chore: ignore personal config dirs"
    fi
    git push
}
alias gl="git pull"
alias gs="git status"
alias gd="git diff"
alias gco="git checkout"
alias gb="git branch"
alias glog="git log --oneline --graph --decorate"

# System information
alias sysinfo="fastfetch"
alias weather="curl wttr.in"

# Fun stuff
alias matrix="cmatrix -a -b -r"
alias pipes="pipes.sh"
alias clock="tty-clock -s -c"
alias sea="asciiquarium"

# Start HyprCandy fastfetch
fastfetch

# Source HyprCandy Zsh setup if it exists
if [ -f ~/.hyprcandy-zsh.zsh ]; then
    source ~/.hyprcandy-zsh.zsh
fi
EOF
        
        print_success "Starship configured for Zsh"
    fi
    
    print_success "Zsh shell configuration completed!"
}
    
# Function to automatically setup Hyprcandy configuration
setup_hyprcandy() {
    
    print_status "Setting up HyprCandy configuration..."
    
    # Check if stow is available
    if ! command -v stow &> /dev/null; then
        print_error "stow is not installed. Cannot proceed with configuration setup."
        return 1
    fi
    
    # Backup previous default config folder if it exists
	PREVIOUS_CONFIG_FOLDER="$HOME/.config/hypr"
    
    if [ ! -d "$PREVIOUS_CONFIG_FOLDER" ]; then
        print_error "Backing up: $PREVIOUS_CONFIG_FOLDER"
        cp -r "$PREVIOUS_CONFIG_FOLDER" "${PREVIOUS_CONFIG_FOLDER}.backup.$(date +%Y%m%d_%H%M%S)"
    else
        # Remove any previous backups before creating a new one
        rm -rf "${PREVIOUS_CONFIG_FOLDER}".backup.*
        cp -r "$PREVIOUS_CONFIG_FOLDER" "${PREVIOUS_CONFIG_FOLDER}.backup.$(date +%Y%m%d_%H%M%S)"
        echo -e "${GREEN}Previous default config folder backup created${NC}"
    fi
    sleep 1

    # Remove existing .hyprcandy folder
    if [ -d "$HOME/.hyprcandy" ]; then
        echo "🗑️  Removing existing .hyprcandy folder..."
        sudo rm -rf "$HOME/.hyprcandy"
		sudo rm -rf "$HOME/.ultracandy" "$HOME/.HCUpdates"
        sleep 2
    else
        echo "✅ .hyprcandy dotfiles folder doesn't exist — seems to be a fresh install."
        sudo rm -rf "$HOME/.ultracandy" "$HOME/.HCUpdates"
        sleep 2
    fi

	# Clone HyprCandy repository
	hyprcandy_dir="$HOME/.hyprcandy"
	store_dir="$HOME/.HCUpdates"

	echo "🌐 Cloning HyprCandy+ repository ..."
	git clone --depth 1 https://github.com/AstralDesigns/HyprC-Plus.git "$hyprcandy_dir"
	echo "✅ Cloning complete"

	echo "📦 Creating update store..."
	cp -r "$hyprcandy_dir" "$store_dir"
	echo "✅ Updates store created"
    
    # Clone overview repository
    #overview_dir="$HOME/.config/quickshell/overview"
    #if [ ! -d "$overview_dir" ]; then
        #echo "🌐 Cloning overview repository ..."
        #git clone https://github.com/Shanu-Kumawat/quickshell-overview "$overview_dir"
        #echo "✅ Cloning complete"
    #fi
    
    # Go to the home directory
    cd "$HOME"

    # Remove present .zshrc file 
    rm -rf .face.icon .hyprcandy-zsh.zsh .icons Candy GJS
    rm -rf "$HOME/Pictures/HyprCandy"

    # Ensure ~/.config exists, then remove specified subdirectories
    [ -d "$HOME/.config" ] || mkdir -p "$HOME/.config"
    cd "$HOME/.config" || exit 1
    # fish / starship.toml / systemd are repo-managed now: real copies left by
    # older installs (fisher bootstrap + heredocs) are not symlinks, so stow
    # refuses to link over them ("cannot stow ... over existing target").
    rm -rf background background.png btop cava dolphinrc fastfetch fish gtk-3.0 gtk-4.0 htop hypr hyprcandy hyprpanel kitty matugen micro nvtop nwg-dock-hyprland nwg-look pypr qt5ct qt6ct quickshell starship.toml systemd swaync wal wallust waybar waypaper wlogout xsettingsd
    # custom/ may be a REAL dir from older installs (user binds predate the
    # repo shipping it): drop only real lua files that would block stow, and
    # never descend into a stowed symlink dir (that would delete repo files).
    # Unrelated real files (e.g. legacy custom.conf) are preserved.
    if [ -d "$HOME/.config/custom" ] && [ ! -L "$HOME/.config/custom" ]; then
        for f in custom.lua user-settings.lua; do
            [ -f "$HOME/.config/custom/$f" ] && [ ! -L "$HOME/.config/custom/$f" ] && rm -f "$HOME/.config/custom/$f"
        done
    fi

    # Go to the home directory
    cd "$HOME"

    # Safely remove existing .hyprcandy-zsh.zsh and .icons files (only if they exist)
    [ -f "$HOME/.hyprcandy-zsh.zsh" ] && rm -f "$HOME/.hyprcandy-zsh.zsh"
    [ -f "$HOME/.icons" ] && rm -f "$HOME/.icons"

    # 📁 Create Screenshots and Recordings directories if they don't exist
    echo "📁 Ensuring directories for screenshots and recordings exist..."
    mkdir -p "$HOME/Pictures/Screenshots" "$HOME/Videos/Recordings"
    echo "✅ Created ~/Pictures/Screenshots and ~/Videos/Recordings (if missing)"

    # Return to the home directory
    cd "$HOME"
    
    # Change to the HyprCandy dotfiles directory
    cd "$hyprcandy_dir" || { echo "❌ Error: Could not find HyprCandy directory"; exit 1; }

    # Define only the configs to be stowed. .firstboot.sh stays in this allowlist
    # because the loop below PRUNES everything else out of the repo dir - dropping it
    # here would delete the script - but it is stow-ignored in both stow calls, because
    # hyprcandy-firstboot.service ExecStarts %h/.hyprcandy/.firstboot.sh and a home-root
    # link has no consumer (same rule as transparent.png, which ships only as Pictures/).
    config_dirs=(".config" ".icons" ".hyprcandy-zsh.zsh" ".firstboot.sh")

    # Add files/folders to exclude from deletion (iso-seeds/ and ISO/ are
    # packaging-only: preserved in the repo but never stowed into $HOME)
    preserve_items=("Gifs" "GJS" "Greeter" "Wallhaven" "iso-seeds" "ISO" "LICENSE" "README.md" "transparent.png" ".git" ".gitignore")

    if [ ${#config_dirs[@]} -eq 0 ]; then
        echo "❌ No configuration directories specified."
        exit 1
    fi

    echo "🔍 Found configuration directories: ${config_dirs[*]}"
    echo "📦 Automatically installing all configurations..."

    # Backup: remove everything not in the allowlist
    for item in * .*; do
        # Skip special entries
        [[ "$item" == "." || "$item" == ".." ]] && continue

        # Skip allowed config items
        if [[ " ${config_dirs[*]} " == *" $item "* ]]; then
            continue
        fi

        # Skip explicitly preserved items
        if [[ " ${preserve_items[*]} " == *" $item "* ]]; then
            echo "❎ Preserving: $item"
            continue
        fi

        echo "🗑️  Removing: $item"
        rm -rf "$item"
    done

# Stow all configurations at once, ignoring specific folders.
# Keep stderr in a log so conflict reasons ("cannot stow ... over existing
# target") are visible on failure instead of being swallowed by 2>/dev/null.
# Older installs stowed transparent.png into $HOME; it ships only as the real
# Pictures/ copy now. Drop the stray symlink (never a real file).
# .firstboot.sh gets the same treatment: it ships only as ~/.hyprcandy/.firstboot.sh
# (the path the firstboot unit runs), so an older home-side link is clutter.
if [ -L "$HOME/transparent.png" ]; then rm -f "$HOME/transparent.png"; fi
if [ -L "$HOME/.firstboot.sh" ]; then rm -f "$HOME/.firstboot.sh"; fi
stow_log="/tmp/hc-stow-$$.log"
if stow -v -t "$HOME" --ignore='Gifs' --ignore='GJS' --ignore='Greeter' --ignore='Wallhaven' --ignore='iso-seeds' --ignore='ISO' --ignore='transparent.png' --ignore='.firstboot.sh' . 2>"$stow_log"; then
    echo "✅ Successfully stowed all configurations"
else
    echo "⚠️  Stow operation failed — attempting restow..."
    cat "$stow_log" >&2
    if stow -R -v -t "$HOME" --ignore='Gifs' --ignore='GJS' --ignore='Greeter' --ignore='Wallhaven' --ignore='iso-seeds' --ignore='ISO' --ignore='transparent.png' --ignore='.firstboot.sh' . 2>>"$stow_log"; then
        echo "✅ Successfully restowed all configurations"
    else
        echo "❌ Failed to stow configurations"
        cat "$stow_log" >&2
    fi
fi
rm -f "$stow_log"

# Greeter themes: never stowed - symlinked into SDDM's theme dir after stow
echo "🔗 Linking HyprCandy greeter themes..."
chmod -R a+rX "$HOME/.hyprcandy/Greeter" 2>/dev/null || true
sudo -n "$HOME/.config/quickshell/bar/scripts/greeter-set.sh" permit 2>/dev/null || true
for th in "$HOME/.hyprcandy/Greeter/themes/"*/; do
    [ -d "$th" ] || continue
    sudo -n ln -sfn "${th%/}" "/usr/share/sddm/themes/$(basename "$th")" 2>/dev/null || true
done
sudo -n "$HOME/.config/quickshell/bar/scripts/greeter-sync.sh" 2>/dev/null || true

    # Final summary
    echo
    echo "✅ Installation completed. Successfully installed: $stow_success"
    if [ ${#stow_failed[@]} -ne 0 ]; then
        echo "❌ Failed to install: ${stow_failed[*]}"
    fi
    
# Workspace setup
echo "✅ Setting up HC+ workspace"
cd "$HOME/.hyprcandy/GJS/hyprcandydock/agent-app/"
chmod +x hc-agent-build.sh
# Report the real outcome: build.sh runs under set -e (venv/npm/tsc/vite can
# fail on low-RAM or offline machines) — don't claim success unconditionally.
if bash build.sh; then
    cd
    echo "✅ Succesfully created HC+ workspace"
else
    cd
    echo "⚠️  HC+ workspace build failed — retry with: bash ~/.hyprcandy/GJS/hyprcandydock/agent-app/build.sh"
fi

# ── Patched quickshell (hyprcandy-qs) with QtWebEngine support (launcher browser) ──
# Stock quickshell (repo/CachyOS and Arch) builds QGuiApplication with argc=0, which
# crashes QtWebEngine/Chromium (Chromium reads argv[0] at startup). We install a patched
# build of UPSTREAM quickshell (src/launch/launch.cpp argc 0->1 plus the qt6-webengine
# QML plugin). FAST PATH: download the prebuilt .pkg.tar.zst the HyprCandy+ release ships
# via releases/latest/download, so the URL is version-agnostic forever (no future script
# edits). If that asset is missing, or pacman refuses it (rare glibc/Qt ABI mismatch),
# fall back to building from the vendored PKGBUILD under ~/.config/quickshell/hyprcandy-qs.
HC_QS_URL="https://github.com/AstralDesigns/candyinstall/releases/latest/download/hyprcandy-qs.pkg.tar.zst"
HC_QS_PKG="$HOME/.cache/hyprcandy-qs.pkg.tar.zst"
HC_QS_SRC="$HOME/.config/quickshell/hyprcandy-qs"
HC_QS_BUILD="$HOME/.cache/hyprcandy-qs-build"
hc_qs_installed=0
print_status "Fetching prebuilt patched quickshell (hyprcandy-qs, QtWebEngine)..."
# Self-heal a stale/root-owned package left by a prior pkexec update so a
# user-mode install never trips "permission denied" overwriting its own cache.
mkdir -p "$(dirname "$HC_QS_PKG")" 2>/dev/null || true
rm -f "$HC_QS_PKG" 2>/dev/null || true
if curl -fL "$HC_QS_URL" -o "$HC_QS_PKG"; then
    if sudo pacman -U --noconfirm --overwrite='*' "$HC_QS_PKG"; then
        # pacman -U cannot see Qt ABI drift: the PKGBUILD deps are unversioned,
        # so a prebuilt from an older Qt installs cleanly and then dies at
        # runtime ("symbol lookup error ... undefined symbol ... version Qt_6",
        # e.g. QMenu::resizeEvent dropped in qt6-base 6.12). Resolve every
        # symbol before trusting it; on drift, rebuild against the installed Qt.
        if ldd -r /usr/bin/qs 2>&1 | grep -q 'undefined symbol'; then
            print_warning "Prebuilt hyprcandy-qs doesn't match installed Qt (ABI drift) - building from source..."
        else
            print_success "hyprcandy-qs installed (prebuilt) - embedded browser enabled."
            hc_qs_installed=1
        fi
    else
        print_warning "Prebuilt package failed to install (ABI/glibc mismatch) - building from source..."
    fi
else
    print_warning "Prebuilt package unavailable - building from vendored PKGBUILD (slower)..."
fi
if [ "$hc_qs_installed" -eq 0 ]; then
    if [ -f "$HC_QS_SRC/PKGBUILD" ]; then
        rm -rf "$HC_QS_BUILD"; mkdir -p "$HC_QS_BUILD"
        cp -f "$HC_QS_SRC/PKGBUILD" "$HC_QS_BUILD/PKGBUILD"
        if ( cd "$HC_QS_BUILD" && makepkg -si --noconfirm ); then
            print_success "hyprcandy-qs installed (source build) - embedded browser enabled."
        else
            print_warning "hyprcandy-qs build FAILED - launcher browser will not load WebEngine."
        fi
    else
        print_warning "No vendored hyprcandy-qs PKGBUILD at $HC_QS_SRC - skipping WebEngine install."
    fi
fi

### ✅ Enable pacman ILoveCandy download animation
echo "🍬 Enabling pacman 'ILoveCandy' animation..."
if grep -qE '^[[:space:]]*ILoveCandy([[:space:]]|$)' /etc/pacman.conf; then
    echo "   • already enabled, nothing to do."
elif grep -qE '^[[:space:]]*#[[:space:]]*ILoveCandy([[:space:]]|$)' /etc/pacman.conf; then
    sudo sed -i -E 's/^([[:space:]]*)#[[:space:]]*(ILoveCandy[[:space:]]*)$/\1\2/' /etc/pacman.conf
    echo "   • uncommented existing ILoveCandy entry."
else
    sudo sed -i '/^\[options\]/a ILoveCandy' /etc/pacman.conf
    echo "   • added ILoveCandy to [options]."
fi

### ✅ Setup mako config, hook scripts and needed services
echo "📁 Creating background hook scripts..."
bash "$HOME/.config/quickshell/bar/scripts/webproxy/hcproxy" &>/dev/null
hcproxy enable &>/dev/null
### ✅ Setup mako config, hook scripts and needed services
echo "📁 Creating background hook scripts..."
mkdir -p "$HOME/.config/custom" "$HOME/.config/hyprcandy/hooks" "$HOME/.config/systemd/user" "$HOME/.config/pypr" "$HOME/.config/xdg-desktop-portal"

# ═══════════════════════════════════════════════════════════════
#                    	User Settings File
# ═══════════════════════════════════════════════════════════════

if [ ! -f "$HOME/.config/custom/user-settings.lua" ]; then
    mkdir -p "$HOME/.config/custom"
    cat > "$HOME/.config/custom/user-settings.lua" << 'EOF'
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

if [ ! -f "$HOME/.config/custom/custom.lua" ]; then
    cat > "$HOME/.config/custom/custom.lua" << 'EOF'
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
hl.bind("SUPER + A", hl.dsp.exec_cmd("qs ipc -c bar call bar openLauncher"), { description = "Toggle launcher visibility" })
hl.bind("ALT + CTRL + 2", hl.dsp.exec_cmd("qs ipc -c bar call bar launcherTab clipboard"), { description = "Toggle clipboard picker (HC launcher)" })
hl.bind("ALT + CTRL + 3", hl.dsp.exec_cmd("qs ipc -c bar call bar launcherIcons emoji"), { description = "Toggle emoji picker (HC launcher)" })
hl.bind("ALT + CTRL + 4", hl.dsp.exec_cmd("qs ipc -c bar call bar launcherIcons nerd"), { description = "Toggle glyph picker (HC launcher)" })
hl.bind("ALT + CTRL + 5", hl.dsp.exec_cmd("qs ipc -c bar call bar launcherTab websearch"), { description = "Toggle web-search browser tab (HC launcher)" })
hl.bind("ALT + CTRL + 6", hl.dsp.exec_cmd("qs ipc -c bar call bar launcherTab agent"), { description = "Toggle agentic workspace tab (HC launcher)" })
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

# ═══════════════════════════════════════════════════════════════
#                 	  Candylock Script
# ═══════════════════════════════════════════════════════════════

	cat > "$HOME/.config/hyprcandy/scripts/candylock.sh" << 'EOF'
#!/usr/bin/env bash
# candylock.sh — launch the unified candylock
# Use this as your lock command in swayidle / Hyprland bindl

set -euo pipefail

CONFDIR="$HOME/.config/quickshell/lockscreens"
# Active lockscreen theme (folder under CONFDIR), chosen by the CC Lockscreen tab.
CURRENT="$(cat "$CONFDIR/lockscreens-current" 2>/dev/null || echo candylock)"
# Pre-seed active wallpaper path so candylock renders wallpaper synchronously on frame 0
if [ -f "$HOME/.config/wallpaper/wallpaper.ini" ]; then
    WP=$(sed -n 's/^wallpaper[[:space:]]*=[[:space:]]*//p' "$HOME/.config/wallpaper/wallpaper.ini" | head -n1 | sed "s|^~|$HOME|")
    [ -n "$WP" ] && export CANDYLOCK_WALLPAPER="$WP"
fi

# Signal bar to immediately fade in the smooth blur overlay
touch /tmp/qs-candylock-trans.lock 2>/dev/null || true

# Rebuild pam_auth if source is newer than binary or binary missing
if [ "$CONFDIR/$CURRENT/pam_auth.c" -nt "$CONFDIR/$CURRENT/pam_auth" ] 2>/dev/null || \
   [ ! -x "$CONFDIR/$CURRENT/pam_auth" ]; then
    gcc -O2 -o "$CONFDIR/$CURRENT/pam_auth" "$CONFDIR/$CURRENT/pam_auth.c" -lpam
fi

# Kill any stale instance
if pgrep -f "qs -p .*lockscreens/" >/dev/null 2>&1; then
    pkill -f "qs -p .*lockscreens/" 2>/dev/null || true
    sleep 0.05
fi

# Hand notification DBus to candylock (bar must not reclaim while locked)
# shell:bar/NotificationsState.qml
source "$HOME/.config/hyprcandy/scripts/candylock-notif-handoff.sh"
candylock_notif_acquire

cleanup() {
    rm -f /tmp/qs-candylock-trans.lock 2>/dev/null || true
    candylock_notif_release
}
trap cleanup EXIT INT TERM

# Start (blocks until unlocked)
qs -p "$CONFDIR/$CURRENT"
EOF

chmod +x "$HOME/.config/hyprcandy/scripts/candylock.sh"

# ═══════════════════════════════════════════════════════════════
#                 Notification DBus Handoff Script
# ═══════════════════════════════════════════════════════════════

	cat > "$HOME/.config/hyprcandy/scripts/candylock-notif-handoff.sh" << 'EOF'
#!/usr/bin/env bash
# Notification DBus handoff for candylock — bar must not restart the daemon while locked.
CANDYLOCK_NOTIF_LOCK="${CANDYLOCK_NOTIF_LOCK:-/tmp/candylock-notif.lock}"

candylock_notif_acquire() {
    touch "$CANDYLOCK_NOTIF_LOCK"
    if pgrep -f "notify-daemon.py" >/dev/null 2>&1; then
        pkill -f "notify-daemon.py" 2>/dev/null || true
    fi
}

candylock_notif_release() {
    rm -f "$CANDYLOCK_NOTIF_LOCK"
}
EOF

chmod +x "$HOME/.config/hyprcandy/scripts/candylock-notif-handoff.sh"

# ═══════════════════════════════════════════════════════════════
#                          Update Checker
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/scripts/hc-update-check.sh" << 'EOF'
#!/usr/bin/env bash
# hc-update-check.sh — the bar's HyprCandy Plus update probe (hourly + on demand).
#
# It pulls upstream into ~/.HCUpdates (the STORE) and reports whether that pull
# advanced the store. Applying is a separate step: the popup's HC+ button runs
# Candy_Update.sh, which copies the store over ~/.hyprcandy. So "HC+ updates
# available" here means exactly "the store holds commits the home tree has not
# been synced with yet" — and since nobody pulls into ~/.HCUpdates by hand, this
# scan is the only thing that ever populates it.
#
# State file: ~/.config/hyprcandy/hc-update-state
#   - Written when a pull advances HEAD, so the pending verdict survives a bar
#     restart and is cleared only by the apply chain (_hcStateClearProc).
#   - It is a RESULT cache, never a reason to skip the pull. Reading it before
#     pulling is what froze detection: the first hit returned early forever, so
#     the store stopped advancing and every later release went unreported.
#
# Outputs one JSON line:
#   {"hasUpdates": true|false, "tooltip": "...", "noStore": true|false}

HC_STORE="$HOME/.HCUpdates"
STATE_FILE="$HOME/.config/hyprcandy/hc-update-state"
SENTINEL="$HOME/.config/hyprcandy/.hc-update-sentinel"

emit() {
    local has="$1" tip="$2" nostore="${3:-false}"
    # Only quotes get escaped here, so a newline in a tip would split the JSON
    # across lines and the bar's SplitParser would parse the tail alone.
    tip="${tip//$'\n'/ }"
    tip="${tip//\"/\\\"}"
    echo "{\"hasUpdates\":${has},\"tooltip\":\"${tip}\",\"noStore\":${nostore}}"
}

pending_before=0
[ -f "$STATE_FILE" ] && pending_before=1

saved_tip() {
    local t=""
    [ -f "$STATE_FILE" ] && t=$(head -n1 "$STATE_FILE" 2>/dev/null)
    [ -z "$t" ] && t="HC+ files changed — 󰇚 to sync."
    printf '%s' "$t"
}

write_state() {
    mkdir -p "$(dirname "$STATE_FILE")" 2>/dev/null
    printf '%s\n' "$1" > "$STATE_FILE" 2>/dev/null
}

# ── Single flight ─────────────────────────────────────────────────────────────
# Two probes pulling the same repo at once make git fight over index.lock, and
# the loser's "Unable to create ... lock" is exactly the kind of failure that
# used to be reported as "up to date". The singleton now serialises the scans, so
# this only has to cover a second Quickshell instance or a manual run; if the
# lock is held we print nothing and let the holder's verdict stand.
LOCK="${TMPDIR:-/tmp}/hyprcandy-hc-check.lock"
if command -v flock >/dev/null 2>&1 && touch "$LOCK" 2>/dev/null; then
    exec 9>"$LOCK" || exit 0
    flock -n 9 || exit 0
fi

# ── Store absent or not a git repo → needs setup (the apply chain clones it) ───
if [ ! -d "$HC_STORE" ] || [ ! -d "$HC_STORE/.git" ]; then
    tip="HC+ store not found — 󰇚 to set up and sync dotfiles."
    write_state "$tip"
    emit "true" "$tip" "true"
    exit 0
fi

# ── An apply is in flight: don't move the store out from under Candy_Update.sh ─
# Bounded by age on purpose. Honouring the sentinel forever would re-create the
# bug above — a crashed apply leaves the file behind and detection stops again —
# and a real run is minutes, not hours.
if [ -n "$(find "$SENTINEL" -mmin -120 -print -quit 2>/dev/null)" ]; then
    emit "true" "$(saved_tip)" "false"
    exit 0
fi

# ── A --depth 1 store cannot be pulled forever ────────────────────────────────
# Three shipped paths create this store with `git clone --depth 1`: this popup's
# self-heal chain (bar/UpdatesPopup.qml), install.sh (which then cp -r's that
# shallow clone into the store) and Candy_Update.sh's re-clone. Such a repo keeps
# .git/shallow and can only ever see commits at or after its boundary, so the
# HEAD comparison below works while upstream only adds, and dies the first time it
# rewrites history: crossing a removed boundary is a fetch git will not complete,
# and a shallow repo has no local recovery from that. So deepen it once, here,
# where the store is known to be a git repo and this process already runs as the
# user with a network. `git fetch --refetch --unshallow` re-downloads the history
# and git removes .git/shallow itself when it finishes, so the guard below is
# self-clearing and cannot turn into a recurring download. ISO-built homes
# normally arrive complete instead (prepare-payload.sh rsyncs the full mirror into
# /etc/skel/.HCUpdates), which is exactly why this lives in the probe rather than
# in a one-shot installer step: the shallow stores are the ones created later, on
# machines that are already running, where nothing ever revisits the clone flags.
REPAIR="${TMPDIR:-/tmp}/hyprcandy-hc-unshallow.lock"
if [ -f "$HC_STORE/.git/shallow" ] && command -v flock >/dev/null 2>&1 &&
   touch "$REPAIR" 2>/dev/null; then
    # Detached, because a whole history is not a scan's work: this probe is capped
    # by TMO and killed by the bar's 15-minute watchdog, and sysChecking/
    # hcChecking gate every button in the popup while it runs. setsid keeps the
    # fetch alive after this probe exits; the redirects are load-bearing, since an
    # inherited stdout would hold the bar's pipe open past the probe's exit.
    # `flock -n` means at most one pass is ever in flight.
    if flock -n "$REPAIR" -c true 2>/dev/null; then
        setsid flock "$REPAIR" -c "git -C '$HC_STORE' fetch --refetch --unshallow" \
            >>/tmp/hc-unshallow.log 2>&1 </dev/null &
    fi
    # This pass then skips its own pull. Running it beside the fetch just started
    # is the one way to make the store misreport, and git says so outright
    # ("shallow file has changed since we read it"). Hand back the cached verdict
    # rather than "up to date", which this scan has not earned.
    if [ "$pending_before" -eq 1 ]; then
        emit "true" "$(saved_tip)" "false"
    else
        emit "false" "HC+ store history sync in progress" "false"
    fi
    exit 0
fi

# ── Pull, then decide ─────────────────────────────────────────────────────────
# Detection compares HEAD before/after instead of grepping git's English "Already
# up to date" (locale-coupled, and it also matches nothing on a real fast-forward
# that prints a diffstat). GIT_TERMINAL_PROMPT=0 matters most: there is no tty
# under Quickshell, so a credential prompt would hang until the bar's 15-minute
# watchdog, and sysChecking/hcChecking gate every button in the popup meanwhile.
export GIT_TERMINAL_PROMPT=0 LC_ALL=C
TMO="${HC_PULL_TIMEOUT:-120}"
old_head=$(git -C "$HC_STORE" rev-parse HEAD 2>/dev/null)
pull_out=$(timeout "$TMO" git -C "$HC_STORE" pull --ff-only 2>&1); pull_exit=$?
new_head=$(git -C "$HC_STORE" rev-parse HEAD 2>/dev/null)

changed=0
if [ -n "$old_head" ] && [ -n "$new_head" ] && [ "$old_head" != "$new_head" ]; then
    changed=1
elif [ $pull_exit -ne 0 ] || [ -z "$new_head" ]; then
    # Diverged history, an upstream force-push, a stale index.lock, an
    # unreachable host: ask the remote rather than reporting "up to date" or
    # hiding a pending update.
    if timeout "$TMO" git -C "$HC_STORE" fetch --quiet 2>/dev/null; then
        remote_head=$(git -C "$HC_STORE" rev-parse '@{u}' 2>/dev/null)
        [ -n "$remote_head" ] && [ "$remote_head" != "$new_head" ] && changed=1
    elif [ "$pending_before" -eq 1 ]; then
        # Network/remote failure is not evidence that the home tree is synced.
        emit "true" "$(saved_tip)" "false"
        exit 0
    else
        emit "false" "HC+ check failed: ${pull_out//$'\n'/ }" "false"
        exit 0
    fi
fi

if [ "$changed" -eq 1 ]; then
    # New commits landed in the store — mark it so the button stays visible
    # until the apply chain clears the state.
    n=$(git -C "$HC_STORE" rev-list --count "${old_head}..${new_head}" 2>/dev/null)
    if [ -n "$n" ] && [ "$n" -gt 0 ] 2>/dev/null; then
        tip="HC+ files changed (${n} commit$([ "$n" -gt 1 ] && echo s)) — 󰇚 to sync."
    else
        tip="HC+ files changed — 󰇚 to sync."
    fi
    write_state "$tip"
    # Notify on the transition only, or the hourly poll would repeat the same
    # toast for every hour the update sits unapplied.
    if [ "$pending_before" -eq 0 ] && command -v notify-send >/dev/null 2>&1; then
        notify-send " HC+ Updates" "New updates available" >/dev/null 2>&1 || true
    fi
    emit "true" "$tip" "false"
    exit 0
fi

if [ "$pending_before" -eq 1 ]; then
    emit "true" "$(saved_tip)" "false"
    exit 0
fi

emit "false" "HyprCandy Plus is up to date" "false"
EOF

chmod +x "$HOME/.config/hyprcandy/scripts/hc-update-check.sh"

# ═══════════════════════════════════════════════════════════════
#                    Gaps OUT Increase Script
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/hyprland_gaps_out_increase.sh" << 'EOF'
#!/bin/bash
# Lua-aware visual adjust: persist through the CC state helper (hyprcandy-bar.conf
# + hyprviz-state.lua), then reload. The legacy hyprviz.conf + `hyprctl keyword`
# path never persisted on Hyprland 0.55+ Lua configs (file absent, keyword invalid).
HELPER="$HOME/.config/quickshell/bar/scripts/hyprland-lua-state.sh"
NEW_VALUE=$("$HELPER" adjust gaps_out +1)
hyprctl reload

echo "🔼 Gaps OUT increased: gaps_out=$NEW_VALUE"
notify-send "Gaps OUT Increased" "gaps_out: $NEW_VALUE" -t 2000
EOF

chmod +x "$HOME/.config/hyprcandy/hooks/hyprland_gaps_out_increase.sh"

# ═══════════════════════════════════════════════════════════════
#                    Gaps OUT Decrease Script
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/hyprland_gaps_out_decrease.sh" << 'EOF'
#!/bin/bash
# Lua-aware visual adjust: persist through the CC state helper (hyprcandy-bar.conf
# + hyprviz-state.lua), then reload. The legacy hyprviz.conf + `hyprctl keyword`
# path never persisted on Hyprland 0.55+ Lua configs (file absent, keyword invalid).
HELPER="$HOME/.config/quickshell/bar/scripts/hyprland-lua-state.sh"
NEW_VALUE=$("$HELPER" adjust gaps_out -1)
hyprctl reload

echo "🔽 Gaps OUT decreased: gaps_out=$NEW_VALUE"
notify-send "Gaps OUT Decreased" "gaps_out: $NEW_VALUE" -t 2000
EOF

# ═══════════════════════════════════════════════════════════════
#                    Gaps IN Increase Script
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/hyprland_gaps_in_increase.sh" << 'EOF'
#!/bin/bash
# Lua-aware visual adjust: persist through the CC state helper (hyprcandy-bar.conf
# + hyprviz-state.lua), then reload. The legacy hyprviz.conf + `hyprctl keyword`
# path never persisted on Hyprland 0.55+ Lua configs (file absent, keyword invalid).
HELPER="$HOME/.config/quickshell/bar/scripts/hyprland-lua-state.sh"
NEW_VALUE=$("$HELPER" adjust gaps_in +1)
hyprctl reload

echo "🔼 Gaps IN increased: gaps_in=$NEW_VALUE"
notify-send "Gaps IN Increased" "gaps_in: $NEW_VALUE" -t 2000
EOF

# ═══════════════════════════════════════════════════════════════
#                    Gaps IN Decrease Script
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/hyprland_gaps_in_decrease.sh" << 'EOF'
#!/bin/bash
# Lua-aware visual adjust: persist through the CC state helper (hyprcandy-bar.conf
# + hyprviz-state.lua), then reload. The legacy hyprviz.conf + `hyprctl keyword`
# path never persisted on Hyprland 0.55+ Lua configs (file absent, keyword invalid).
HELPER="$HOME/.config/quickshell/bar/scripts/hyprland-lua-state.sh"
NEW_VALUE=$("$HELPER" adjust gaps_in -1)
hyprctl reload

echo "🔽 Gaps IN decreased: gaps_in=$NEW_VALUE"
notify-send "Gaps IN Decreased" "gaps_in: $NEW_VALUE" -t 2000
EOF

# ═══════════════════════════════════════════════════════════════
#                Border Increase Script with Force Options
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/hyprland_border_increase.sh" << 'EOF'
#!/bin/bash
# Lua-aware visual adjust: persist through the CC state helper (hyprcandy-bar.conf
# + hyprviz-state.lua), then reload. The legacy hyprviz.conf + `hyprctl keyword`
# path never persisted on Hyprland 0.55+ Lua configs (file absent, keyword invalid).
HELPER="$HOME/.config/quickshell/bar/scripts/hyprland-lua-state.sh"
NEW_VALUE=$("$HELPER" adjust border_size +1)
hyprctl reload

echo "🔼 Border increased: border_size=$NEW_VALUE"
notify-send "Border Increased" "border_size: $NEW_VALUE" -t 2000
EOF

# ═══════════════════════════════════════════════════════════════
#                Border Decrease Script with Force Options
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/hyprland_border_decrease.sh" << 'EOF'
#!/bin/bash
# Lua-aware visual adjust: persist through the CC state helper (hyprcandy-bar.conf
# + hyprviz-state.lua), then reload. The legacy hyprviz.conf + `hyprctl keyword`
# path never persisted on Hyprland 0.55+ Lua configs (file absent, keyword invalid).
HELPER="$HOME/.config/quickshell/bar/scripts/hyprland-lua-state.sh"
NEW_VALUE=$("$HELPER" adjust border_size -1)
hyprctl reload

echo "🔽 Border decreased: border_size=$NEW_VALUE"
notify-send "Border Decreased" "border_size: $NEW_VALUE" -t 2000
EOF

# ═══════════════════════════════════════════════════════════════
#                Rounding Increase Script with Force Options
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/hyprland_rounding_increase.sh" << 'EOF'
#!/bin/bash
# Lua-aware visual adjust: persist through the CC state helper (hyprcandy-bar.conf
# + hyprviz-state.lua), then reload. The legacy hyprviz.conf + `hyprctl keyword`
# path never persisted on Hyprland 0.55+ Lua configs (file absent, keyword invalid).
HELPER="$HOME/.config/quickshell/bar/scripts/hyprland-lua-state.sh"
NEW_VALUE=$("$HELPER" adjust rounding +1)
hyprctl reload

echo "🔼 Rounding increased: rounding=$NEW_VALUE"
notify-send "Rounding Increased" "rounding: $NEW_VALUE" -t 2000
EOF

# ═══════════════════════════════════════════════════════════════
#                Rounding Decrease Script with Force Options
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/hyprland_rounding_decrease.sh" << 'EOF'
#!/bin/bash
# Lua-aware visual adjust: persist through the CC state helper (hyprcandy-bar.conf
# + hyprviz-state.lua), then reload. The legacy hyprviz.conf + `hyprctl keyword`
# path never persisted on Hyprland 0.55+ Lua configs (file absent, keyword invalid).
HELPER="$HOME/.config/quickshell/bar/scripts/hyprland-lua-state.sh"
NEW_VALUE=$("$HELPER" adjust rounding -1)
hyprctl reload

echo "🔽 Rounding decreased: rounding=$NEW_VALUE"
notify-send "Rounding Decreased" "rounding: $NEW_VALUE" -t 2000
EOF

# ═══════════════════════════════════════════════════════════════
#                    Gaps + Border Presets Script
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/hyprland_gap_presets.sh" << 'EOF'
#!/bin/bash
# Lua-aware presets: persist through the CC state helper so the hyprviz-state.lua
# overrides (loaded after hyprviz.lua) don't revert the preset on the next reload.
HELPER="$HOME/.config/quickshell/bar/scripts/hyprland-lua-state.sh"

case "$1" in
    "minimal")
        GAPS_OUT=2
        GAPS_IN=1
        BORDER=2
        ROUNDING=3
        ;;
    "balanced")
        GAPS_OUT=6
        GAPS_IN=4
        BORDER=3
        ROUNDING=10
        ;;
    "spacious")
        GAPS_OUT=10
        GAPS_IN=6
        BORDER=3
        ROUNDING=10
        ;;
    "zero")
        GAPS_OUT=0
        GAPS_IN=0
        BORDER=0
        ROUNDING=0
        ;;
    *)
        echo "Usage: $0 {minimal|balanced|spacious|zero}"
        exit 1
        ;;
esac

"$HELPER" set gaps_out "$GAPS_OUT" >/dev/null
"$HELPER" set gaps_in "$GAPS_IN" >/dev/null
"$HELPER" set border_size "$BORDER" >/dev/null
"$HELPER" set rounding "$ROUNDING" >/dev/null
hyprctl reload

echo "🎨 Applied $1 preset: gaps_out=$GAPS_OUT, gaps_in=$GAPS_IN, border=$BORDER, rounding=$ROUNDING"
notify-send "Visual Preset Applied" "$1: OUT=$GAPS_OUT IN=$GAPS_IN BORDER=$BORDER ROUND=$ROUNDING" -t 3000
EOF

# ═══════════════════════════════════════════════════════════════
#                    Visual Status Display Script
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/hyprland_status_display.sh" << 'EOF'
#!/bin/bash

CONFIG_FILE="$HOME/.config/hypr/hyprviz.lua"

GAPS_OUT=$(grep -E "^\s*gaps_out\s*=" "$CONFIG_FILE" | sed 's/.*gaps_out\s*=\s*\([0-9]*\).*/\1/')
GAPS_IN=$(grep -E "^\s*gaps_in\s*=" "$CONFIG_FILE" | sed 's/.*gaps_in\s*=\s*\([0-9]*\).*/\1/')
BORDER=$(grep -E "^\s*border_size\s*=" "$CONFIG_FILE" | sed 's/.*border_size\s*=\s*\([0-9]*\).*/\1/')
ROUNDING=$(grep -E "^\s*rounding\s*=" "$CONFIG_FILE" | sed 's/.*rounding\s*=\s*\([0-9]*\).*/\1/')

STATUS="🎨 Hyprland Visual Settings
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔲 Gaps OUT (screen edges): $GAPS_OUT
🔳 Gaps IN (between windows): $GAPS_IN
🔸 Border size: $BORDER
🔘 Corner rounding: $ROUNDING
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "$STATUS"
notify-send "Visual Settings Status" "OUT:$GAPS_OUT IN:$GAPS_IN BORDER:$BORDER ROUND:$ROUNDING" -t 5000
EOF

# ═══════════════════════════════════════════════════════════════
#                  Make Hyprland Scripts Executable
# ═══════════════════════════════════════════════════════════════

chmod +x "$HOME/.config/hyprcandy/hooks/hyprland_gaps_out_increase.sh"
chmod +x "$HOME/.config/hyprcandy/hooks/hyprland_gaps_out_decrease.sh"
chmod +x "$HOME/.config/hyprcandy/hooks/hyprland_gaps_in_increase.sh"
chmod +x "$HOME/.config/hyprcandy/hooks/hyprland_gaps_in_decrease.sh"
chmod +x "$HOME/.config/hyprcandy/hooks/hyprland_border_increase.sh"
chmod +x "$HOME/.config/hyprcandy/hooks/hyprland_border_decrease.sh"
chmod +x "$HOME/.config/hyprcandy/hooks/hyprland_rounding_increase.sh"
chmod +x "$HOME/.config/hyprcandy/hooks/hyprland_rounding_decrease.sh"
chmod +x "$HOME/.config/hyprcandy/hooks/hyprland_gap_presets.sh"
chmod +x "$HOME/.config/hyprcandy/hooks/hyprland_status_display.sh"

echo "✅ Hyprland adjustment scripts created and made executable!"

# ═══════════════════════════════════════════════════════════════
#                BRAVE BROWSER KWALLET SUPPRESSION
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/brave-flags.conf" << 'EOF'
--password-store=basic
EOF

# ═══════════════════════════════════════════════════════════════
#             SERVICES & SCRIPTS BASED ON CHOSEN BAR
# ═══════════════════════════════════════════════════════════════

if [ "$PANEL_CHOICE" = "waybar" ]; then

# ═══════════════════════════════════════════════════════════════
#                      XDG Script & Config
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/xdg-desktop-portal/hyprland-portals.conf" << 'EOF'
[preferred]
default=hyprland;gtk
org.freedesktop.impl.portal.FileChooser=gtk
EOF

cat > "$HOME/.config/hypr/scripts/xdg.sh" << 'EOF'
#!/bin/bash
# __  ______   ____
# \ \/ /  _ \ / ___|
#  \  /| | | | |  _
#  /  \| |_| | |_| |
# /_/\_\____/ \____|

killall -e xdg-desktop-portal          2>/dev/null

sleep 1

# Stop all managed services cleanly
systemctl --user stop \
    xdg-desktop-portal \

sleep 1

# Start portals in the correct order:

systemctl --user start xdg-desktop-portal
EOF

chmod +x "$HOME/.config/hypr/scripts/xdg.sh"
else

# ═══════════════════════════════════════════════════════════════
#                      Hyprpanel XDG Script
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hypr/scripts/xdg.sh" << 'EOF'
#!/bin/bash
# __  ______   ____
# \ \/ /  _ \ / ___|
#  \  /| | | | |  _
#  /  \| |_| | |_| |
# /_/\_\____/ \____|

# Kill any stale portal processes not managed by systemd
killall -e xdg-desktop-portal-hyprland 2>/dev/null
killall -e xdg-desktop-portal-gtk      2>/dev/null
killall -e xdg-desktop-portal          2>/dev/null

sleep 1

# Stop all managed services cleanly
systemctl --user stop \
    pipewire \
    wireplumber \
    background-watcher \
    hyprpanel \
    hyprpanel-idle-monitor \
    xdg-desktop-portal \
    xdg-desktop-portal-hyprland \
    xdg-desktop-portal-gtk

sleep 1

# Start portals in the correct order:
# hyprland portal first (screen capture, toplevel), then gtk/gnome for file pickers
systemctl --user start xdg-desktop-portal-hyprland
sleep 1
systemctl --user start xdg-desktop-portal-gtk
systemctl --user start xdg-desktop-portal

sleep 1

# Restart audio and other services
systemctl --user start \
    pipewire \
    wireplumber \
    background-watcher \
    hyprnael \
    hyprpanel-idle-monitor
EOF

chmod +x "$HOME/.config/hypr/scripts/xdg.sh"
fi

if [ "$PANEL_CHOICE" = "waybar" ]; then

# ═══════════════════════════════════════════════════════════════
#                      Startup with Waybar
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/startup_services.sh" << 'EOF'
#!/bin/bash

echo "🎯 All services started successfully"
EOF

else

# ═══════════════════════════════════════════════════════════════
#                      Startup with Hyprpanel
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/startup_services.sh" << 'EOF'
#!/bin/bash

# Define colors file path
COLORS_FILE="$HOME/.config/hyprcandy/nwg_dock_colors.conf"

# Function to initialize colors file
initialize_colors_file() {
    echo "🎨 Initializing colors file..."
    
    mkdir -p "$(dirname "$COLORS_FILE")"
    local css_file="$HOME/.config/nwg-dock-hyprland/colors.css"
    
    if [ -f "$css_file" ]; then
        grep -E "@define-color (blur_background8|primary)" "$css_file" > "$COLORS_FILE"
        echo "✅ Colors file initialized with current values"
    else
        touch "$COLORS_FILE"
        echo "⚠️ CSS file not found, created empty colors file"
    fi
}

wait_for_hyprpanel() {
    echo "⏳ Waiting for hyprpanel to initialize..."
    local max_wait=30
    local count=0

    while [ $count -lt $max_wait ]; do
        if pgrep -f "gjs" > /dev/null 2>&1; then
            echo "✅ hyprpanel is running"
            sleep 0.5
            return 0
        fi
        sleep 0.5
        ((count++))
    done

    echo "⚠️ hyprpanel may not have started properly"
    return 1
}

restart_awww() {
    echo "🔄 Restarting awww-daemon..."
    pkill awww-daemon 2>/dev/null
    sleep 0.5
    awww-daemon &
    sleep 1
    echo "✅ awww-daemon restarted"
}

# MAIN EXECUTION
initialize_colors_file
    
if wait_for_hyprpanel; then
    sleep 0.5
    restart_awww
else
    echo "⚠️ Proceeding with awww restart anyway..."
    restart_awww
fi

echo "🎯 All services started successfully"
EOF

chmod +x "$HOME/.config/hyprcandy/hooks/startup_services.sh"
fi

# ═══════════════════════════════════════════════════════════════
#                      Cursor Update Script
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/watch_cursor_theme.sh" << 'EOF'
#!/bin/bash

GTK3_FILE="$HOME/.config/gtk-3.0/settings.ini"
GTK4_FILE="$HOME/.config/gtk-4.0/settings.ini"
HYPRLUA="$HOME/.config/hypr/hyprviz.lua"

get_value() {
    grep -E "^$1=" "$1" 2>/dev/null | cut -d'=' -f2 | tr -d ' '
}

extract_cursor_theme() {
    grep -E "^gtk-cursor-theme-name=" "$1" | cut -d'=' -f2 | tr -d ' '
}

extract_cursor_size() {
    grep -E "^gtk-cursor-theme-size=" "$1" | cut -d'=' -f2 | tr -d ' '
}

update_hypr_cursor_env() {
    local theme="$1"
    local size="$2"

    [ -z "$theme" ] && return
    [ -z "$size" ] && return

    # Replace each hl.env line in hyprviz.lua
    sed -i "s|hl.env(\"XCURSOR_THEME\", \".*\")|hl.env(\"XCURSOR_THEME\", \"$theme\")|" "$HYPRLUA"
    sed -i "s|hl.env(\"XCURSOR_SIZE\", \".*\")|hl.env(\"XCURSOR_SIZE\", \"$size\")|" "$HYPRLUA"
    sed -i "s|hl.env(\"HYPRCURSOR_THEME\", \".*\")|hl.env(\"HYPRCURSOR_THEME\", \"$theme\")|" "$HYPRLUA"
    sed -i "s|hl.env(\"HYPRCURSOR_SIZE\", \".*\")|hl.env(\"HYPRCURSOR_SIZE\", \"$size\")|" "$HYPRLUA"
    
    # Sync GTK4 with GTK3
    sed -i "s|^gtk-cursor-theme-name=.*|gtk-cursor-theme-name=$theme|" "$GTK4_FILE"
    sed -i "s|^gtk-cursor-theme-size=.*|gtk-cursor-theme-size=$size|" "$GTK4_FILE" 

    # SDDM cursor update. The conf is seeded world-readable (644), so probe it
    # WITHOUT sudo — an unmatched sudo read hits PAM every login and trips
    # pam_faillock (deny=3, unlock_time=600 -> a 10-min account lockout).
    if ! grep -q '^CursorTheme=' /etc/sddm.conf.d/hyprcandy.conf 2>/dev/null; then
        printf '[Theme]\nCurrent=hyprcandy-1\nCursorTheme=%s\nCursorSize=%s\n' "$theme" "$size" \
            | sudo -n tee /etc/sddm.conf.d/hyprcandy.conf > /dev/null 2>&1 || true
    fi
    sudo sed -i "s|^CursorTheme=.*|CursorTheme=$theme|" "/etc/sddm.conf.d/hyprcandy.conf"
    sudo sed -i "s|^CursorSize=.*|CursorSize=$size|" "/etc/sddm.conf.d/hyprcandy.conf"

    # Sync the SYSTEM default cursor pointer (/usr/share/icons/default) so the
    # SDDM greeter — which runs as the sddm user and cannot read ~/.icons —
    # resolves the same theme instead of falling back to the old default.
    [ -f /usr/share/icons/default/index.theme ] && \
        sudo sed -i "s|^Inherits=.*|Inherits=$theme|" /usr/share/icons/default/index.theme

    # Apply changes immediately
    apply_cursor_changes "$theme" "$size"

    echo "✅ Updated and applied cursor theme: $theme / $size"
}

apply_cursor_changes() {
    local theme="$1"
    local size="$2"
    
    # Apply cursor changes immediately using hyprctl
    hyprctl setcursor "$theme" "$size" 2>/dev/null || {
        echo "⚠️  hyprctl setcursor failed, falling back to reload"
        hyprctl reload 2>/dev/null
    }
    
    # Method 2: Set cursor for current session (fallback)
    if command -v gsettings >/dev/null 2>&1; then
        gsettings set org.gnome.desktop.interface cursor-theme "$theme" 2>/dev/null || true
        gsettings set org.gnome.desktop.interface cursor-size "$size" 2>/dev/null || true
    fi
    
    # Method 3: Update X11 cursor (if running under Xwayland apps)
    if [ -n "$DISPLAY" ]; then
        echo "Xcursor.theme: $theme" | xrdb -merge 2>/dev/null || true
        echo "Xcursor.size: $size" | xrdb -merge 2>/dev/null || true
    fi
}

watch_gtk_file() {
    local file="$1"
    echo "👁 Watching $file for cursor changes..."
    inotifywait -m -e modify "$file" | while read -r; do
        theme=$(extract_cursor_theme "$file")
        size=$(extract_cursor_size "$file")
        update_hypr_cursor_env "$theme" "$size"
        sleep 0.5
        systemctl --user restart cursor-theme-watcher.service
    done
}

# Initial sync if file exists
for gtk_file in "$GTK3_FILE" "$GTK4_FILE"; do
    if [ -f "$gtk_file" ]; then
        theme=$(extract_cursor_theme "$gtk_file")
        size=$(extract_cursor_size "$gtk_file")
        update_hypr_cursor_env "$theme" "$size"
    fi
done

# Start watchers in background
watch_gtk_file "$GTK3_FILE" &
wait
EOF

chmod +x "$HOME/.config/hyprcandy/hooks/watch_cursor_theme.sh"

# ═══════════════════════════════════════════════════════════════
#                    Cursor Update Service
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/systemd/user/cursor-theme-watcher.service" << 'EOF'
[Unit]
Description=Watch GTK cursor theme and size changes
After=hyprland-session.target
PartOf=hyprland-session.target

[Service]
Type=simple
ExecStart=%h/.config/hyprcandy/hooks/watch_cursor_theme.sh
Restart=on-failure
RestartSec=5

# Import environment variables from the user session
Environment="PATH=/usr/local/bin:/usr/bin:/bin"
# These will be set by the ExecStartPre command
ExecStartPre=/bin/bash -c 'systemctl --user import-environment HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP WAYLAND_DISPLAY DISPLAY'

[Install]
WantedBy=hyprland-session.target
EOF

# ═══════════════════════════════════════════════════════════════
#                        Pyprland Config
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/pypr/config.toml" << 'EOF'
[pyprland]
plugins = [
    "scratchpads"
]
[scratchpads.term]
animation = "fromTop"
command = "kitty --class=kitty-scratchpad"
class = "kitty-scratchpad"
EOF

if [ "$PANEL_CHOICE" = "waybar" ]; then

# ═══════════════════════════════════════════════════════════════
#                         Waybar Service
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/systemd/user/waybar.service" << 'EOF'
Unit]
Description=Waybar - Highly customizable Wayland bar
Documentation=https://github.com/Alexays/Waybar/wiki
After=graphical-session.target hyprland-session.target
Wants=graphical-session.target
PartOf=graphical-session.target
Requisite=graphical-session.target

[Service]
Type=simple
ExecStart=/usr/bin/waybar
Restart=on-failure
RestartSec=6
KillMode=mixed
KillSignal=SIGTERM
TimeoutStopSec=10

# Don't restart if manually stopped (allows keybind control)
RestartPreventExitStatus=143

[Install]
WantedBy=graphical-session.target
EOF
# Just waybar service. No awww cache clearing needed

else

# ═══════════════════════════════════════════════════════════════
#                  Clear awww Cache Script
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/clear_awww.sh" << 'EOF'
#!/bin/bash
CACHE_DIR="$HOME/.cache/awww"
[ -d "$CACHE_DIR" ] && rm -rf "$CACHE_DIR"
EOF
chmod +x "$HOME/.config/hyprcandy/hooks/clear_awww.sh"
fi

if [ "$PANEL_CHOICE" = "waybar" ]; then
# ═══════════════════════════════════════════════════════════════
#                  Background Update Script
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/update_background.sh" << 'EOF'
#!/bin/bash
#set +e

# Update local background.png
if command -v magick >/dev/null && [ -f "$HOME/.config/background" ]; then
    magick "$HOME/.config/background[0]" "$HOME/.config/background.png"
fi

# ── Update SDDM background path and BackgroundColor from waypaper/colors.css ──
WP_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/wallpaper/wallpaper.ini"
WAYPAPER_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/waypaper/config.ini"
# Prefer quickshell wallpaper picker config; fall back to waypaper
[[ -f "$WP_CONFIG" ]] && WAYPAPER_CONFIG="$WP_CONFIG"
SDDM_CONF="/usr/share/sddm/themes/sugar-candy/theme.conf"
SDDM_BG_DIR="/usr/share/sddm/themes/sugar-candy/Backgrounds"
COLORS_CSS="${XDG_CONFIG_HOME:-$HOME/.config}/gtk-4.0/colors.css"

if [[ -f "$WAYPAPER_CONFIG" && -f "$SDDM_CONF" ]]; then
    # ── Wallpaper path ────────────────────────────────────────────────────────
    CURRENT_WP=$(grep -E "^\s*wallpaper\s*=" "$WAYPAPER_CONFIG" \
        | head -n1 \
        | sed 's/.*=\s*//' \
        | sed "s|~|$HOME|g" \
        | xargs)

   if [[ -n "$CURRENT_WP" && -f "$CURRENT_WP" ]]; then
        WP_FILENAME=$(basename "$CURRENT_WP")
        WP_EXT="${WP_FILENAME##*.}"

        # webp is not supported by sugar-candy — convert to jpg first
        if [[ "${WP_EXT,,}" == "webp" ]]; then
            WP_FILENAME="${WP_FILENAME%.*}.jpg"
            sudo magick "$CURRENT_WP" "$SDDM_BG_DIR/$WP_FILENAME"
            sudo chmod 644 "$SDDM_BG_DIR/$WP_FILENAME"
            #echo "🔄 Converted webp → $WP_FILENAME"
        else
            sudo magick "$CURRENT_WP" "$SDDM_BG_DIR/$WP_FILENAME"
            sudo chmod 644 "$SDDM_BG_DIR/$WP_FILENAME"
        fi

        sudo sed -i "s|^Background=.*|Background=\"Backgrounds/$WP_FILENAME\"|" "$SDDM_CONF"
        #echo "🖥️  SDDM background updated → Backgrounds/$WP_FILENAME"
    fi

    # ── BackgroundColor from inverse_primary in colors.css ───────────────────
    if [[ -f "$COLORS_CSS" ]]; then
        FULL_HEX=$(grep -E '@define-color\s+inverse_primary\s+#' "$COLORS_CSS" \
            | head -n1 \
            | grep -oP '(?<=#)[0-9a-fA-F]{6}')

        if [[ -n "$FULL_HEX" ]]; then
            sudo sed -i "s|^BackgroundColor=.*|BackgroundColor=\"#$FULL_HEX\"|" "$SDDM_CONF"
            #echo "🎨 SDDM BackgroundColor updated → #$FULL_HEX (from inverse_primary)"
        else
            echo "⚠️  Could not parse inverse_primary from $COLORS_CSS"
        fi
    else
        echo "⚠️  colors.css not found at $COLORS_CSS"
    fi

    # ── AccentColor from surface_tint in colors.css ───────────────────
    if [[ -f "$COLORS_CSS" ]]; then
        FULL_HEX=$(grep -E '@define-color\s+surface_tint\s+#' "$COLORS_CSS" \
            | head -n1 \
            | grep -oP '(?<=#)[0-9a-fA-F]{6}')

        if [[ -n "$FULL_HEX" ]]; then
            sudo sed -i "s|^AccentColor=.*|AccentColor=\"#$FULL_HEX\"|" "$SDDM_CONF"
            #echo "🎨 SDDM AccentColor updated → #$FULL_HEX (from surface_tint)"
            pkill -f magick
        else
            echo "⚠️  Could not parse surface_tint from $COLORS_CSS"
        fi
    else
        echo "⚠️  colors.css not found at $COLORS_CSS"
    fi

else
    [[ ! -f "$WAYPAPER_CONFIG" ]] && echo "⚠️  waypaper config not found: $WAYPAPER_CONFIG"
    [[ ! -f "$SDDM_CONF" ]]      && echo "⚠️  SDDM config not found: $SDDM_CONF"
fi

# Refresh the HyprCandy greeter runtime (palettes + wallpaper -> hyprcandy-shared)
sudo -n "$HOME/.config/quickshell/bar/scripts/greeter-sync.sh" >/dev/null 2>&1 || true
EOF

else

cat > "$HOME/.config/hyprcandy/hooks/update_background.sh" << 'EOF'
#!/bin/bash
set +e

# Update local background.png
if command -v magick >/dev/null && [ -f "$HOME/.config/background" ]; then
    magick "$HOME/.config/background[0]" "$HOME/.config/background.png"
fi

# ── Update SDDM background path and BackgroundColor from waypaper/colors.css ──
WAYPAPER_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/waypaper/config.ini"
SDDM_CONF="/usr/share/sddm/themes/sugar-candy/theme.conf"
SDDM_BG_DIR="/usr/share/sddm/themes/sugar-candy/Backgrounds"
COLORS_CSS="${XDG_CONFIG_HOME:-$HOME/.config}/gtk-4.0/colors.css"

if [[ -f "$WAYPAPER_CONFIG" && -f "$SDDM_CONF" ]]; then
    # ── Wallpaper path ────────────────────────────────────────────────────────
    CURRENT_WP=$(grep -E "^\s*wallpaper\s*=" "$WAYPAPER_CONFIG" \
        | head -n1 \
        | sed 's/.*=\s*//' \
        | sed "s|~|$HOME|g" \
        | xargs)

    if [[ -n "$CURRENT_WP" && -f "$CURRENT_WP" ]]; then
        WP_FILENAME=$(basename "$CURRENT_WP")
        WP_EXT="${WP_FILENAME##*.}"

        # webp is not supported by sugar-candy — convert to jpg first
        if [[ "${WP_EXT,,}" == "webp" ]]; then
            WP_FILENAME="${WP_FILENAME%.*}.jpg"
            sudo magick "$CURRENT_WP" "$SDDM_BG_DIR/$WP_FILENAME"
            echo "🔄 Converted webp → $WP_FILENAME"
        else
            sudo magick "$CURRENT_WP" "$SDDM_BG_DIR/$WP_FILENAME"
        fi

        sudo sed -i "s|^Background=.*|Background=\"Backgrounds/$WP_FILENAME\"|" "$SDDM_CONF"
        echo "🖥️  SDDM background updated → Backgrounds/$WP_FILENAME"
    fi

    # ── BackgroundColor from inverse_primary in colors.css ───────────────────
    if [[ -f "$COLORS_CSS" ]]; then
        FULL_HEX=$(grep -E '@define-color\s+inverse_primary\s+#' "$COLORS_CSS" \
            | head -n1 \
            | grep -oP '(?<=#)[0-9a-fA-F]{6}')

        if [[ -n "$FULL_HEX" ]]; then
            sudo sed -i "s|^BackgroundColor=.*|BackgroundColor=\"#$FULL_HEX\"|" "$SDDM_CONF"
            echo "🎨 SDDM BackgroundColor updated → #$FULL_HEX (from inverse_primary)"
        else
            echo "⚠️  Could not parse inverse_primary from $COLORS_CSS"
        fi
    else
        echo "⚠️  colors.css not found at $COLORS_CSS"
    fi

    # ── AccentColor from primary_container in colors.css ───────────────────
    if [[ -f "$COLORS_CSS" ]]; then
        FULL_HEX=$(grep -E '@define-color\s+primary_container\s+#' "$COLORS_CSS" \
            | head -n1 \
            | grep -oP '(?<=#)[0-9a-fA-F]{6}')

        if [[ -n "$FULL_HEX" ]]; then
            sudo sed -i "s|^AccentColor=.*|AccentColor=\"#$FULL_HEX\"|" "$SDDM_CONF"
            echo "🎨 SDDM AccentColor updated → #$FULL_HEX (from primary_container)"
        else
            echo "⚠️  Could not parse primary_container from $COLORS_CSS"
        fi
    else
        echo "⚠️  colors.css not found at $COLORS_CSS"
    fi

else
    [[ ! -f "$WAYPAPER_CONFIG" ]] && echo "⚠️  waypaper config not found: $WAYPAPER_CONFIG"
    [[ ! -f "$SDDM_CONF" ]]      && echo "⚠️  SDDM config not found: $SDDM_CONF"
fi

# Create lock.png at 661x661 pixels
if command -v magick >/dev/null && [ -f "$HOME/.config/background" ]; then
    magick "$HOME/.config/background[0]" -resize 661x661^ -gravity center -extent 661x661 "$HOME/.config/lock.png"
    echo "🔒 Created lock.png at 661x661 pixels"
fi

# Update mako config colors from nwg-dock-hyprland/colors.css
MAKO_CONFIG="$HOME/.config/mako/config"
COLORS_CSS="$HOME/.config/nwg-dock-hyprland/colors.css"

if [ -f "$COLORS_CSS" ] && [ -f "$MAKO_CONFIG" ]; then
    # Extract hex values from colors.css, removing trailing semicolons and newlines
    ON_PRIMARY_FIXED_VARIANT=$(grep -E "@define-color[[:space:]]+on_primary_fixed_variant" "$COLORS_CSS" | awk '{print $3}' | tr -d ';' | tr -d '\n')
    PRIMARY_FIXED_DIM=$(grep -E "@define-color[[:space:]]+primary_fixed_dim" "$COLORS_CSS" | awk '{print $3}' | tr -d ';' | tr -d '\n')
    SCIM=$(grep -E "@define-color[[:space:]]+scrim" "$COLORS_CSS" | awk '{print $3}' | tr -d ';' | tr -d '\n')

    # Only proceed if both colors are found
    if [[ $ON_PRIMARY_FIXED_VARIANT =~ ^#([A-Fa-f0-9]{6})$ ]] && [[ $PRIMARY_FIXED_DIM =~ ^#([A-Fa-f0-9]{6})$ ]]; then
        # Update all background-color, progress-color, and border-color lines in mako config
        sed -i "s|^background-color=#.*|background-color=$ON_PRIMARY_FIXED_VARIANT|g" "$MAKO_CONFIG"
        sed -i "s|^progress-color=#.*|progress-color=$SCIM|g" "$MAKO_CONFIG"
        sed -i "s|^border-color=#.*|border-color=$PRIMARY_FIXED_DIM|g" "$MAKO_CONFIG"
        pkill -f mako
        sleep 1
        mako &
        echo "🎨 Updated ALL mako config colors: background-color=$ON_PRIMARY_FIXED_VARIANT, progress-color=$SCIM, border-color=$PRIMARY_FIXED_DIM"
    else
        echo "⚠️  Could not extract required color values from $COLORS_CSS"
    fi
else
    echo "⚠️  $COLORS_CSS or $MAKO_CONFIG not found, skipping mako color update"
fi

# Refresh the HyprCandy greeter runtime (palettes + wallpaper -> hyprcandy-shared)
sudo -n "$HOME/.config/quickshell/bar/scripts/greeter-sync.sh" >/dev/null 2>&1 || true
EOF
fi

chmod +x "$HOME/.config/hyprcandy/hooks/update_background.sh"

# ═══════════════════════════════════════════════════════════════
#                             Overview
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/scripts/overview.sh" << 'EOF'
#!/bin/bash

# If the overview instance is already running, just toggle it.
# If not, start it and then toggle open.
if pgrep -f "qs -c overview" > /dev/null; then
    qs ipc -c overview call overview toggle
else
    qs -c overview &
    # Wait for the IPC socket to be ready before calling toggle
    for i in $(seq 1 20); do
        sleep 0.1
        if qs ipc -c overview call overview toggle 2>/dev/null; then
            break
        fi
    done
fi
EOF

chmod +x "$HOME/.config/hyprcandy/scripts/overview.sh"

# ═══════════════════════════════════════════════════════════════
#              Background File & Matugen Watcher
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/watch_background.sh" << 'EOF'
#!/bin/bash
CONFIG_BG="$HOME/.config/background"
HOOKS_DIR="$HOME/.config/hyprcandy/hooks"
COLORS_FILE="$HOME/.config/hyprcandy/nwg_dock_colors.conf"
AUTO_RELAUNCH_PREF="$HOME/.config/hyprcandy/scripts/.dock-auto-relaunch"

while [ -z "$HYPRLAND_INSTANCE_SIGNATURE" ]; do
    echo "Waiting for Hyprland to start..."
    sleep 1
done
echo "Hyprland started"

# Function to execute hooks
execute_hooks() {
    echo "🎯 Executing hooks & checking dock relaunch..."
    
    # Check auto-relaunch preference
    AUTO_RELAUNCH_STATE="enabled"
    if [ -f "$AUTO_RELAUNCH_PREF" ]; then
        AUTO_RELAUNCH_STATE=$(<"$AUTO_RELAUNCH_PREF")
    fi
    
    # Only proceed with dock relaunch if auto-relaunch is enabled
    if [[ "$AUTO_RELAUNCH_STATE" == "enabled" ]]; then
        # Check if colors have changed and launch dock if different
        colors_file="$HOME/.config/nwg-dock-hyprland/colors.css"
        
        # Get current colors from CSS file
        get_current_colors() {
            if [ -f "$colors_file" ]; then
                grep -E "@define-color (blur_background8|primary)" "$colors_file"
            fi
        }
        
        # Get stored colors from our tracking file
        get_stored_colors() {
            if [ -f "$COLORS_FILE" ]; then
                cat "$COLORS_FILE"
            fi
        }
        
        # Compare colors and launch dock if different
        if [ -f "$colors_file" ]; then
            current_colors=$(get_current_colors)
            stored_colors=$(get_stored_colors)
            
            if [ "$current_colors" != "$stored_colors" ]; then
                pkill -f nwg-dock-hyprland
                gsettings set org.gnome.desktop.interface gtk-theme "''"
                sleep 0.2
                gsettings set org.gnome.desktop.interface gtk-theme "adw-gtk3-dark"
                sleep 0.5
                nohup bash -c "$HOME/.config/hyprcandy/scripts/toggle-dock.sh --relaunch" >/dev/null 2>&1 &
                mkdir -p "$(dirname "$COLORS_FILE")"
                echo "$current_colors" > "$COLORS_FILE"
                echo "🎨 Updated dock colors and launched dock"
            else
                echo "🎨 Colors unchanged, skipping dock launch"
            fi
        else
            # Fallback if colors.css doesn't exist
            echo "🎨 Colors file not found"
        fi
    else
        echo "🚫 Auto-relaunch disabled by user, skipping dock relaunch"
    fi
    
    "$HOOKS_DIR/clear_awww.sh"
    "$HOOKS_DIR/update_background.sh"
}

# Function to monitor matugen process
monitor_matugen() {
    echo "🎨 Matugen detected, waiting for completion..."
    
    # Wait for matugen to finish
    while pgrep -x "matugen" > /dev/null 2>&1; do
        sleep 1
    done
    
    echo "✅ Matugen finished, reloading dock & executing hooks"
    execute_hooks
}

# ⏳ Wait for background file to exist
while [ ! -f "$CONFIG_BG" ]; do
    echo "⏳ Waiting for background file to appear..."
    sleep 0.5
done

echo "🚀 Starting background and matugen monitoring..."

# Start background monitoring in background
{
    inotifywait -m -e close_write "$CONFIG_BG" | while read -r file; do
        echo "🎯 Detected background update: $file"
        
        # Check if matugen is running
        if pgrep -x "matugen" > /dev/null 2>&1; then
            echo "🎨 Matugen is running, will wait for completion..."
            monitor_matugen
        else
            execute_hooks
        fi
    done
} &

# Start matugen process monitoring
{
    while true; do
        # Wait for matugen to start
        while ! pgrep -x "matugen" > /dev/null 2>&1; do
            sleep 0.5
        done
        
        echo "🎨 Matugen process detected!"
        monitor_matugen
    done
} &

# Wait for any child process to exit
wait
EOF

chmod +x "$HOME/.config/hyprcandy/hooks/watch_background.sh"

# ═══════════════════════════════════════════════════════════════
#            Systemd Service: Background Watcher
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/systemd/user/background-watcher.service" << 'EOF'
[Unit]
Description=Watch ~/.config/background, clear awww cache and update background images
After=hyprland-session.target
PartOf=hyprland-session.target

[Service]
Type=simple
ExecStart=%h/.config/hyprcandy/hooks/watch_background.sh
Restart=on-failure
RestartSec=5

# Import environment variables from the user session
Environment="PATH=/usr/local/bin:/usr/bin:/bin"
# These will be set by the ExecStartPre command
ExecStartPre=/bin/bash -c 'systemctl --user import-environment HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP WAYLAND_DISPLAY DISPLAY'

[Install]
WantedBy=hyprland-session.target
EOF

if [ "$PANEL_CHOICE" = "waybar" ]; then

# ═══════════════════════════════════════════════════════════════
#         waybar_idle_monitor.sh — Auto Toggle Inhibitor
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/waybar_idle_monitor.sh" << 'EOF'
#!/usr/bin/env bash
#
# waybar_idle_monitor.sh
#   - when waybar is NOT running: start our idle inhibitor
#   - when waybar IS running : stop our idle inhibitor
#   - ignores any other inhibitors

# ----------------------------------------------------------------------
# Configuration
# ----------------------------------------------------------------------
INHIBITOR_WHO="Waybar-Idle-Monitor"
CHECK_INTERVAL=5      # seconds between polls

# holds the PID of our systemd-inhibit process
IDLE_INHIBITOR_PID=""

# Wait for Hyprland to start
while [ -z "$HYPRLAND_INSTANCE_SIGNATURE" ]; do
  echo "Waiting for Hyprland to start..."
  sleep 1
done
echo "Hyprland started"
echo "🔍 Waiting for Waybar to start..."

# ----------------------------------------------------------------------
# Helpers
# ----------------------------------------------------------------------

# Returns 0 if our inhibitor is already active
has_our_inhibitor() {
  systemd-inhibit --list 2>/dev/null \
    | grep -F "$INHIBITOR_WHO" \
    >/dev/null 2>&1
}

# Returns 0 if waybar is running
is_waybar_running() {
  pgrep -x waybar >/dev/null 2>&1
}

# ----------------------------------------------------------------------
# Start / stop our inhibitor
# ----------------------------------------------------------------------

start_idle_inhibitor() {
  if has_our_inhibitor; then
    echo "$(date): [INFO] Idle inhibitor already active."
    return
  fi

  echo "$(date): [INFO] Starting idle inhibitor (waybar down)…"
  systemd-inhibit \
    --what=idle \
    --who="$INHIBITOR_WHO" \
    --why="waybar not running — keep screen awake" \
    sleep infinity &
  IDLE_INHIBITOR_PID=$!
}

stop_idle_inhibitor() {
  if [ -n "$IDLE_INHIBITOR_PID" ] && kill -0 "$IDLE_INHIBITOR_PID" 2>/dev/null; then
    echo "$(date): [INFO] Stopping idle inhibitor (waybar back)…"
    kill "$IDLE_INHIBITOR_PID"
    IDLE_INHIBITOR_PID=""
  elif has_our_inhibitor; then
    # fallback if we lost track of the PID
    echo "$(date): [INFO] Killing stray idle inhibitor by tag…"
    pkill -f "systemd-inhibit.*$INHIBITOR_WHO"
  fi
}

# ----------------------------------------------------------------------
# Cleanup on exit
# ----------------------------------------------------------------------

cleanup() {
  echo "$(date): [INFO] Exiting — cleaning up."
  stop_idle_inhibitor
  exit 0
}

trap cleanup SIGINT SIGTERM

# ----------------------------------------------------------------------
# Main
# ----------------------------------------------------------------------

echo "$(date): [INFO] Starting Waybar idle monitor…"
echo "       CHECK_INTERVAL=${CHECK_INTERVAL}s, INHIBITOR_WHO=$INHIBITOR_WHO"

# Initial state
if is_waybar_running; then
  stop_idle_inhibitor
else
  start_idle_inhibitor
fi

# Poll loop
while true; do
  if is_waybar_running; then
    stop_idle_inhibitor
  else
    start_idle_inhibitor
  fi
  sleep "$CHECK_INTERVAL"
done
EOF

chmod +x "$HOME/.config/hyprcandy/hooks/waybar_idle_monitor.sh"

# ═══════════════════════════════════════════════════════════════
#        Systemd Service: waybar Idle Inhibitor Monitor
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/systemd/user/waybar-idle-monitor.service" << 'EOF'
[Unit]
Description=Waybar Idle Inhibitor Monitor
After=graphical-session.target
Wants=graphical-session.target

[Service]
Type=simple
# Make sure this path matches where you put your script:
ExecStart=%h/.config/hyprcandy/hooks/waybar_idle_monitor.sh
Restart=always
RestartSec=10

[Install]
WantedBy=default.target
EOF

# ═══════════════════════════════════════════════════════════════
#                  Wallpaper Integration Scripts
# ═══════════════════════════════════════════════════════════════

    cat > "$HOME/.config/hyprcandy/hooks/wallpaper_integration.sh" << 'EOF'
#!/bin/bash

CONFIG_BG="$HOME/.config/background"
WP_CONFIG="$HOME/.config/wallpaper/wallpaper.ini"
WAYPAPER_CONFIG="$HOME/.config/waypaper/config.ini"
MATUGEN_CONFIG="$HOME/.config/matugen/config.toml"
RELOAD_SO="/usr/local/lib/gtk3-reload.so"
RELOAD_SRC="/usr/local/share/gtk3-reload/gtk3-reload.c"
HOOKS_DIR="$HOME/.config/hyprcandy/hooks"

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
"$HOME/.cargo/bin/wallust" -s run "$bg_path"
wal -s -t -i "$bg_path" -n --cols16 foxify-darken --backend wal --contrast 1.5 --saturate 0.25 2>/dev/null
matugen image "$bg_path" --type scheme-smart -m smart -r nearest --base16-backend wal --lightness-dark -0.1 --source-color-index 0 --contrast 0.15 2>/dev/null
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
    chmod +x "$HOME/.config/hyprcandy/hooks/wallpaper_integration.sh"

else

# ═══════════════════════════════════════════════════════════════
#         hyprpanel_idle_monitor.sh — Auto Toggle Inhibitor
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/hyprpanel_idle_monitor.sh" << 'EOF'
#!/bin/bash

IDLE_INHIBITOR_PID=""
MAKO_PID=""
CHECK_INTERVAL=5
INHIBITOR_WHO="HyprCandy-Monitor"

# Wait for Hyprland to start
while [ -z "$HYPRLAND_INSTANCE_SIGNATURE" ]; do
  echo "Waiting for Hyprland to start..."
  sleep 1
done
echo "Hyprland started"
echo "🔍 Waiting for hyprpanel to start..."

has_hyprpanel_inhibitor() {
    systemd-inhibit --list 2>/dev/null | grep -i "hyprpanel\|panel" >/dev/null 2>&1
}

has_our_inhibitor() {
    systemd-inhibit --list 2>/dev/null | grep "$INHIBITOR_WHO" >/dev/null 2>&1
}

is_mako_running() {
    pgrep -x "mako" > /dev/null 2>&1
}

start_mako() {
    if is_mako_running; then return; fi
    mako &
    MAKO_PID=$!
    sleep 1
}

stop_mako() {
    if [ -n "$MAKO_PID" ] && kill -0 "$MAKO_PID" 2>/dev/null; then
        kill "$MAKO_PID"
        MAKO_PID=""
    elif is_mako_running; then
        pkill -x "mako"
    fi
}

# Function to start idle inhibitor (only if hyprpanel doesn't have one)
start_idle_inhibitor() {
    if has_hyprpanel_inhibitor; then
        echo "$(date): Hyprpanel already has inhibitor"
        return
    fi
    if has_our_inhibitor; then
        echo "$(date): Our idle inhibitor is already active"
        return
    fi
    if [ -z "$IDLE_INHIBITOR_PID" ] || ! kill -0 "$IDLE_INHIBITOR_PID" 2>/dev/null; then
        systemd-inhibit --what=idle --who="$INHIBITOR_WHO" --why="Hyprpanel not running" sleep infinity &
        IDLE_INHIBITOR_PID=$!
    fi
}

stop_idle_inhibitor() {
    if [ -n "$IDLE_INHIBITOR_PID" ] && kill -0 "$IDLE_INHIBITOR_PID" 2>/dev/null; then
        kill "$IDLE_INHIBITOR_PID"
        IDLE_INHIBITOR_PID=""
    fi
}

is_hyprpanel_running() {
    pgrep -f "gjs" > /dev/null 2>&1
}

start_fallback_services() {
    start_idle_inhibitor
    start_mako
}

stop_fallback_services() {
    stop_idle_inhibitor
    stop_mako
}

cleanup() {
    stop_idle_inhibitor
    stop_mako
    exit 0
}

trap cleanup SIGTERM SIGINT

echo "$(date): Starting enhanced hyprpanel monitor..."
echo "$(date): WHO=$INHIBITOR_WHO, CHECK_INTERVAL=${CHECK_INTERVAL}s"

if is_hyprpanel_running; then
    stop_fallback_services
else
    start_fallback_services
fi

while true; do
    if is_hyprpanel_running; then
        if [ -n "$IDLE_INHIBITOR_PID" ] && kill -0 "$IDLE_INHIBITOR_PID" 2>/dev/null; then
            stop_fallback_services
        fi
    else
        needs_inhibitor=false
        needs_mako=false
        if [ -z "$IDLE_INHIBITOR_PID" ] || ! kill -0 "$IDLE_INHIBITOR_PID" 2>/dev/null; then
            if ! has_hyprpanel_inhibitor; then
                needs_inhibitor=true
            fi
        fi
        if ! is_mako_running; then
            needs_mako=true
        fi
        if $needs_inhibitor || $needs_mako; then
            if $needs_inhibitor; then start_idle_inhibitor; fi
            if $needs_mako; then start_mako; fi
        fi
    fi
    sleep "$CHECK_INTERVAL"
done
EOF

chmod +x "$HOME/.config/hyprcandy/hooks/hyprpanel_idle_monitor.sh"

# ═══════════════════════════════════════════════════════════════
#        Systemd Service: hyprpanel Idle Inhibitor Monitor
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/systemd/user/hyprpanel-idle-monitor.service" << 'EOF'
[Unit]
Description=Monitor hyprpanel and manage idle inhibitor
After=graphical-session.target
Wants=graphical-session.target

[Service]
Type=simple
ExecStart=%h/.config/hyprcandy/hooks/hyprpanel_idle_monitor.sh
Restart=always
RestartSec=10
KillMode=mixed
KillSignal=SIGTERM
TimeoutStopSec=15

[Install]
WantedBy=default.target
EOF

# ═══════════════════════════════════════════════════════════════
#             Safe hyprpanel Killer Script (Preserve awww)
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/kill_hyprpanel_safe.sh" << 'EOF'
#!/bin/bash

echo "🔄 Safely closing hyprpanel while preserving awww-daemon..."

# Try graceful shutdown
if pgrep -f "hyprpanel" > /dev/null; then
    echo "📱 Attempting graceful shutdown..."
    hyprpanel -q
    sleep 1

    if pgrep -f "hyprpanel" > /dev/null; then
        echo "⚠️  Graceful shutdown failed, trying systemd stop..."
        systemctl --user stop hyprpanel.service
        sleep 1

        if pgrep -f "hyprpanel" > /dev/null; then
            echo "🔨 Force killing hyprpanel processes..."
            pkill -f "gjs.*hyprpanel"
        fi
    fi
fi

# Ensure awww-daemon continues running
if ! pgrep -f "awww-daemon" > /dev/null; then
    echo "🔄 awww-daemon not found, restarting it..."
    awww-daemon &
    sleep 1
    if [ -f "$HOME/.config/background" ]; then
        echo "🖼️  Restoring wallpaper..."
        awww img "$HOME/.config/background" --transition-type fade --transition-duration 1
    fi
fi

echo "✅ hyprpanel safely closed, awww-daemon preserved"
EOF

chmod +x "$HOME/.config/hyprcandy/hooks/kill_hyprpanel_safe.sh"

# ═══════════════════════════════════════════════════════════════
#             Hyprpanel Restart Script (via systemd)
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/restart_hyprpanel.sh" << 'EOF'
#!/bin/bash

echo "🔄 Restarting hyprpanel via systemd..."

systemctl --user stop hyprpanel.service
sleep 0.5
systemctl --user start hyprpanel.service

echo "✅ Hyprpanel restarted"
EOF

chmod +x "$HOME/.config/hyprcandy/hooks/restart_hyprpanel.sh"

# ═══════════════════════════════════════════════════════════════
#             Systemd Service: Hyprpanel Launcher
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/systemd/user/hyprpanel.service" << 'EOF'
[Unit]
Description=Hyprpanel - Modern Hyprland panel
After=graphical-session.target hyprland-session.target
Wants=graphical-session.target
PartOf=graphical-session.target
Requisite=graphical-session.target

[Service]
Type=simple
ExecStart=/usr/bin/hyprpanel
Restart=on-failure
RestartSec=6
KillMode=mixed
KillSignal=SIGTERM
TimeoutStopSec=10

# Don't restart if manually stopped (allows keybind control)
RestartPreventExitStatus=143

[Install]
WantedBy=graphical-session.target
EOF
fi

# ═══════════════════════════════════════════════════════════════
#                Sync GTK, QT and KDE Icon Themes
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/update_icon_theme.sh" << 'EOF'
#!/bin/bash

GTK_FILE="$HOME/.config/gtk-3.0/settings.ini"
QT6CT_CONF="$HOME/.config/qt6ct/qt6ct.conf"
QT5CT_CONF="$HOME/.config/qt5ct/qt5ct.conf"
KDEGLOBALS="$HOME/.config/kdeglobals"
UC_COLORS="$HOME/.local/share/color-schemes/HyprCandy.colors"

ICON_THEME=$(grep "^gtk-icon-theme-name=" "$GTK_FILE" | cut -d'=' -f2- | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

if [ -z "$ICON_THEME" ]; then
    echo "⚠️  Could not read icon theme from $GTK_FILE"
    exit 1
fi

echo "🎨 Syncing icon theme: $ICON_THEME"

export QT_QPA_PLATFORMTHEME=qt6ct
export QT_ICON_THEME="$ICON_THEME"

# Keep user services and dbus-activated apps in sync with the new icon theme.
systemctl --user import-environment QT_QPA_PLATFORMTHEME QT_ICON_THEME 2>/dev/null || true
dbus-update-activation-environment --systemd QT_QPA_PLATFORMTHEME QT_ICON_THEME 2>/dev/null || true

for CONF in "$QT6CT_CONF" "$QT5CT_CONF"; do
    [ -f "$CONF" ] || continue
    if grep -q "^icon_theme=" "$CONF"; then
        sed -i "s|^icon_theme=.*|icon_theme=$ICON_THEME|" "$CONF"
    else
        sed -i "/^\[Appearance\]/a icon_theme=$ICON_THEME" "$CONF"
    fi
    echo "✅ $(basename $CONF) icon theme → $ICON_THEME"
done

for FILE in "$KDEGLOBALS" "$UC_COLORS"; do
    [ -f "$FILE" ] || continue
    if grep -q "^Theme=" "$FILE"; then
        sed -i "s|^Theme=.*|Theme=$ICON_THEME|" "$FILE"
    else
        sed -i "/^\[Icons\]/a Theme=$ICON_THEME" "$FILE"
    fi
    echo "✅ $(basename $FILE) icon theme → $ICON_THEME"
done

# Do not restart quickshell instances here.
# They hot-reload config; this hook only synchronizes theme config and env for new launches.
pkill -f "qs -c overview"

dbus-send --session --type=signal /kdeglobals \
    org.kde.kconfig.notify.ConfigChanged \
    'array:dict:string,variant:{"Icons":{"Theme":"'"$ICON_THEME"'"}}' 2>/dev/null || true

echo "✅ Icon theme synced to: $ICON_THEME"
EOF

chmod +x "$HOME/.config/hyprcandy/hooks/update_icon_theme.sh"

# ═══════════════════════════════════════════════════════════════
#      Watcher: React to GTK Font Changes via nwg-look
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/hyprcandy/hooks/watch_gtk_font.sh" << 'EOF'
#!/bin/bash

GTK_FILE="$HOME/.config/gtk-3.0/settings.ini"
ICON_HOOK="$HOME/.config/hyprcandy/hooks/update_icon_theme.sh"

while [ ! -f "$GTK_FILE" ]; do sleep 1; done

"$ICON_HOOK"

# Track previous values to avoid redundant hook calls
PREV_ICON=$(grep "^gtk-icon-theme-name=" "$GTK_FILE" | cut -d'=' -f2-)

inotifywait -m -e modify "$GTK_FILE" | while read -r path event file; do
    CUR_ICON=$(grep "^gtk-icon-theme-name=" "$GTK_FILE" | cut -d'=' -f2-)

    if [ "$CUR_ICON" != "$PREV_ICON" ]; then
        "$ICON_HOOK"
        PREV_ICON="$CUR_ICON"
    fi
done
EOF

chmod +x "$HOME/.config/hyprcandy/hooks/watch_gtk_font.sh"

# ═══════════════════════════════════════════════════════════════
#                  Systemd Service: Theme Syncer
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.config/systemd/user/theme-watcher.service" << 'EOF'
[Unit]
Description=Auto-update detected changes from nwg-look
After=graphical-session.target

[Service]
ExecStart=%h/.config/hyprcandy/hooks/watch_gtk_font.sh
Restart=on-failure

[Install]
WantedBy=default.target
EOF

# ═══════════════════════════════════════════════════════════════
#               		  Pinned Apps File 
# ═══════════════════════════════════════════════════════════════
PINNED_FILE="$HOME/.config/pinned"
if [ ! -f "$PINNED_FILE" ]; then
	cat > "$PINNED_FILE" << 'EOF'
org.gnome.Nautilus
org.gnome.DiskUtility
nwg-displays
nwg-look
EOF

else
	echo ""
fi

# ═══════════════════════════════════════════════════════════════
#               	  Desktop Pinned Apps File 
# ═══════════════════════════════════════════════════════════════
DESKTOP_FILE="$HOME/.config/desktop-pinned"
if [ ! -f "$DESKTOP_FILE" ]; then
	cat > "$DESKTOP_FILE" << 'EOF'
EOF

else
	echo ""
fi

mkdir -p "$HOME/.config/wallpaper"
# ═══════════════════════════════════════════════════════════════
#               		  	WALLPAPER
# ═══════════════════════════════════════════════════════════════
	cat > "$HOME/.config/wallpaper/wallpaper.ini" << 'EOF'
[Settings]
wallpaper = ~/Pictures/Wallhaven/1350454.png
folder = ~/Pictures/Wallhaven
monitors = All
fill = fill
sort = name
subfolders = True
show_hidden = False
awww_transition_type = any
awww_transition_step = 90
awww_transition_angle = 0
awww_transition_duration = 2
awww_transition_fps = 60
EOF

# ═══════════════════════════════════════════════════════════════
#               	POST SETUP CLEANUP
# ═══════════════════════════════════════════════════════════════
	cat > "$HOME/.config/hyprcandy/hooks/complete.sh" << 'EOF'
#!/bin/bash

bash -c "rm -rf ~/candyinstall ~/.hyprcandy/candyinstall"
EOF

chmod +x "$HOME/.config/hyprcandy/hooks/complete.sh"

# ═══════════════════════════════════════════════════════════════
#             		      Config
# ═══════════════════════════════════════════════════════════════

cat > "$HOME/.hyprcandy/.config/hyprcandy/hyprcandy-bar.conf" << 'EOF'
[cc-appearance-v1]
winBgAlpha=1

[cc-border-colors-v1]
activeBorderColor=
activeBorderMode=pywal
activeBorderPywalVar=$color6
activeBorderVar=$inverse_primary
inactiveBorderColor=
inactiveBorderMode=pywal
inactiveBorderPywalVar=$background
inactiveBorderVar=$background

[cc-cava-colors-v1]
endMode=matugen
endVar=$primary
glyphMode=wallust
glyphVar=$primary
startMode=wallust
startVar=$primary

[cc-color-regen-v1]
colorRegenEnabled=true

[cc-license-v1]
licenseKey=EB5AA4E7-F8F74BEC-984F1FDB-992FC1C6
licenseStatus=active
licensedEmail=contact@hyprcandy.slmail.me

[cc-tabs-v1]
activeBarSubTab=0
activeKbSubTab=0
activeTab=1

[cc-theme-v1]
currentTheme=scheme-smart

[cc-weather-loc-v1]
pinnedLat=
pinnedLon=
pinnedName=

[cc-wp-picker-v1]
wallpaperDir=

[dock]
autohide=false
autohide_delay=1
layer=top
margin_from_edge=6

[hyprland]
active_border=$color6
blur_passes=6
blur_size=1
gaps_out=20
inactive_border=$background
kb_layout=
opacity=0.90
rounding=10
xray=false

[qs-bar-config-v1]
activeWindowBgOpacity=0
activeWindowMinWidth=23
barAutoHide=false
barAutoHideDelay=5
barBorderAlpha=0.42000000000000004
barBorderAngle=45
barBorderGradient=false
barBorderMode=matugen
barBorderSecondMode=matugen
barBorderSecondVar=$outline_variant
barBorderSecondWallustVar=$color15
barBorderVar=$outline
barBorderWallustVar=$color0
barBorderWidth=1
barBottomLeftRadius=30
barBottomRightRadius=30
barEdgePaddingLeft=2
barEdgePaddingRight=2
barHeight=34
barMode=shell
barMonitors=[0]
barPad=8
barPosition=top
barRectBgStyle=glass
barTopLeftRadius=14
barTopRightRadius=14
batteryRadialSize=16
batteryRadialVisible=true
batteryRadialWidth=2
borderCava=false
borderClockDate=false
borderDistro=true
borderLeftGroup=false
borderMedia=false
borderRightGroup=false
borderStartMenu=true
borderStartTrash=true
borderWeatherBat=false
borderWs=true
cavaActiveOpacity=0.85
cavaAutoHide=true
cavaBarSpacing=0
cavaBgOpacity=0.5
cavaEndCustomColor=@Variant(\0\0\0\x43\x1\xff\xff\0\0\0\0\0\0\0\0)
cavaEndMode=matugen
cavaEndPywalVar=$color1
cavaEndVar=$primary
cavaEndWallustVar=$color0
cavaGlyphCustomColor=@Variant(\0\0\0\x43\x1\xff\xff\xff\xff\xff\xff\xff\xff\0\0)
cavaGradientEnabled=true
cavaGradientSplit=0.5
cavaInactiveOpacity=0
cavaStartCustomColor=@Variant(\0\0\0\x43\x1\xff\xff\xff\xff\xff\xff\xff\xff\0\0)
cavaStartMode=wallust
cavaStartPywalVar=$color4
cavaStartVar=$primary
cavaStartWallustVar=$color5
cavaStyle=columns
cavaTransparentWhenInactive=true
cavaWaveSmooth=true
cavaWaveThickness=2
cavaWidth=25
ccCustomIconPath=
ccGlyph=
ccGlyphColorA=1
ccIconMode=glyph
ccUseDistroIcon=true
clockDateBgOpacity=0.5
clockIconSize=32
clockTextSize=38
clockWorldCities="[{\"city\":\"London\",\"timezone\":\"Europe/London\"},{\"city\":\"New York\",\"timezone\":\"America/New_York\"},{\"city\":\"Tokyo\",\"timezone\":\"Asia/Tokyo\"},{\"city\":\"Dubai\",\"timezone\":\"Asia/Dubai\"}]"
desktopIconSize=56
desktopLabelRadius=10
desktopLabelSize=10
desktopVisible=true
distroBgOpacity=1
dockAutoHide=false
dockAutoHideDelay=1
dockBackgroundStyle=glass
dockBorderAlpha=0.45
dockBorderColorVar=on_secondary
dockBorderWidth=1
dockBottomLeftRadius=30
dockBottomRightRadius=30
dockButtonSpacing=0
dockIconSize=24
dockInnerPadding=8
dockLayer=top
dockMargin=6
dockPadding=4
dockPosition=bottom
dockRadius=30
dockReserveSpace=false
dockStartIcon=
dockStartIconScale=0.7999999999999999
dockStartIconSize=20
dockTopLeftRadius=30
dockTopRightRadius=30
dockTrashIconScale=0.75
dockTrashIconSize=16
dockVisible=true
eqExpanded=true
eqGains="[6,4,0,-2,1,3,4,5,4,3]"
eqPreset=Cinema
glyphSize=12
groupedBgOpacity=0
groupedSpacing=0
infoFontSize=12
infoGlyphSize=14
islandBgOpacityIsland=1
islandBgStyle=gradient
islandBorder=1
islandBorderAlpha=1
islandBorderAngle=45
islandBorderGradient=false
islandBorderMode=matugen
islandBorderSecondMode=matugen
islandBorderSecondVar=$outline_variant
islandBorderSecondWallustVar=$color15
islandBorderVar=$on_secondary
islandBorderWallustVar=$color5
islandRadius=30
islandSpacing=4
labelFontSize=10
launcherBorderRadius=20
launcherBorderWidth=1
launcherFixedTileHeight=78
launcherFixedTileWidth=90
launcherFrameHeight=640
launcherFrameHeightVert=680
launcherFrameWidth=1330
launcherFrameWidthVert=1285
launcherIconSize=48
launcherInnerBorderWidth=1
launcherInnerPadding=10
launcherListRadius=12
launcherSearchRadius=12
launcherSearchWidth=0.2
launcherTextFontSize=11
leftGroupBgOpacity=0.5
mediaBgOpacity=1
mediaCtlSize=11
mediaGlyphSize=10
mediaInfoFontSize=10
mediaPadBottom=2
mediaPadLeft=0
mediaPadRight=0
mediaPadTop=2
mediaThumbSize=22
modPadH=5
modPadV=2
moduleBgOpacity=0.5
moduleHeight=22
outerMarginBottom=0
outerMarginSide=6
outerMarginTop=6
rightGroupBgOpacity=0.5
shellArmThickness=8
shellCenterJunctionRadius=20
shellInnerRadius=20
shellModuleAutoHide=false
shellModuleAutoHideDelay=5
shellModuleSideMargin=6
shellPopupSideMargin=6
showBattery=true
showBluetooth=true
showCava=true
showClock=true
showDate=true
showDistro=true
showIdleInhibitor=true
showMediaPlayer=true
showNotifications=true
showOverview=true
showPowerProfiles=true
showTray=true
showUpdates=true
showWallpaper=true
showWeather=true
showWorkspaces=true
startMenuBgOpacity=1
tipBattery=true
tipClock=true
tipControlCenter=true
tipCpu=true
tipDate=true
tipDistro=true
tipGpu=true
tipIdleInhibitor=true
tipMedia=true
tipNetwork=true
tipNotifications=true
tipOverview=true
tipPower=true
tipPowerProfiles=true
tipRam=true
tipStartMenu=true
tipSystemTray=true
tipUpdates=true
tipVolume=true
tipWallpaper=true
tipWeather=true
trayBgOpacity=0
trayIconSz=24
trayItemPadH=3
trayItemSpacing=2
triCenterAutoHide=false
triCenterAutoHideDelay=1
triCenterBottomLeftRadius=20
triCenterBottomRightRadius=20
triCenterTopLeftRadius=20
triCenterTopRightRadius=20
triLeftAutoHide=false
triLeftAutoHideDelay=1
triLeftBottomLeftRadius=30
triLeftBottomRightRadius=10
triLeftTopLeftRadius=14
triLeftTopRightRadius=30
triModuleSideMargin=6
triPopupSideMargin=6
triRightAutoHide=false
triRightAutoHideDelay=1
triRightBottomLeftRadius=10
triRightBottomRightRadius=30
triRightTopLeftRadius=30
triRightTopRightRadius=14
ungroupedBgOpacity=0
weatherBatBgOpacity=1
weatherIconSize=18
wsActiveOpacity=1
wsBgOpacity=1
wsCount=2
wsDotActive=󰮯
wsDotEmpty=󰮯
wsDotPersistent=󰮯
wsEmptyOpacity=1
wsGlyphSize=12
wsIconMode=icon
wsIcons="[\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\"]"
wsMarginLeft=0
wsMarginRight=0
wsPadBottom=2
wsPadLeft=0
wsPadRight=0
wsPadTop=2
wsPersistentOpacity=1
wsSeparatorGlyph=
wsSeparatorOpacity=1
wsSeparatorPadLeft=0
wsSeparatorPadRight=3
wsSeparatorSize=14
wsSeparators=true
wsSpacing=4
EOF

# ═══════════════════════════════════════════════════════════════
#             		     Fastfetch Wrapper
# ═══════════════════════════════════════════════════════════════
    cat > "$HOME/.local/bin/fastfetch" << 'EOF'
#!/usr/bin/env bash
# HyprCandy fastfetch smart graphics wrapper
has_logo_flag=0
for arg in "$@"; do
    case "$arg" in
        --logo-type*|--kitty*|--iterm*|--sixel*|--chafa*|--file*|--raw*|-l|--logo)
            has_logo_flag=1
            break
            ;;
    esac
done

if [ "$has_logo_flag" -eq 0 ]; then
    if [ -n "$HYPRCANDY_WORKSPACE_TERM" ]; then
        exec /usr/bin/fastfetch --logo-type iterm "$@"
    elif [ -n "$KITTY_WINDOW_ID" ] || [ -n "$KITTY_PID" ] || [[ "${TERM:-}" == *"kitty"* ]]; then
        exec /usr/bin/fastfetch --logo-type kitty "$@"
    fi
fi

exec /usr/bin/fastfetch "$@"
EOF

find "$HOME/.config/hypr/scripts/" -name "*.sh" -exec chmod +x {} \;
find "$HOME/.config/hyprcandy/hooks/" -name "*.sh" -exec chmod +x {} \;
find "$HOME/.config/hyprcandy/scripts/" -name "*.sh" -exec chmod +x {} \;
find "$HOME/.config/quickshell/bar/" -maxdepth 1 -name "*.sh" -exec chmod +x {} \;
find "$HOME/.config/quickshell/bar/scripts/" -name "*.sh" -exec chmod +x {} \;
find "$HOME/.hyprcandy/GJS/hyprcandydock/" -name "*.sh" -exec chmod +x {} \;
find "$HOME/.config/quickshell/lockscreens/" -name "*.sh" -exec chmod +x {} \;
find "$HOME/.config/quickshell/wallpaper/" -name "*.sh" -exec chmod +x {} \;
mkdir -p "$HOME/.cache/quickshell/overview"
mkdir -p "$HOME/.cache/quickshell/wallpaper"

    # 🛠️ GNOME Window Button Layout Adjustment
    echo
    echo "🛠️ Disabling GNOME titlebar buttons..."

    # Check if 'gsettings' is available on the system
    if command -v gsettings >/dev/null 2>&1; then
        # Run the command to change the window button layout (e.g., remove minimize/maximize buttons)
        gsettings set org.gnome.desktop.wm.preferences button-layout ":close" \
            && echo "✅ GNOME button layout updated." \
            || echo "❌ Failed to update GNOME button layout."
    else
        echo "⚠️  'gsettings' not found. Skipping GNOME button layout configuration."
    fi
    
    # 📁 Copy background images to ~/Pictures
    echo
    echo "📁 Copying background images to ~/Pictures..."
    if [ -d "$hyprcandy_dir/Wallhaven" ]; then
        if [ -d "$HOME/Pictures" ]; then
            cp -r "$hyprcandy_dir/Wallhaven" "$HOME/Pictures/"
            cp -r "$hyprcandy_dir/Gifs" "$HOME/Pictures/"
            cp -r "$hyprcandy_dir/transparent.png" "$HOME/Pictures/"
            echo "✅ Backgrounds copied successfully to ~/Pictures"
        else
            echo "⚠️  Skipped copy: '$HOME/Pictures' directory does not exist."
        fi
    else
        echo "⚠️  'Wallhaven' folder not found in $hyprcandy_dir"
    fi

    # 🔐 Add sudoers entry for background script
    echo "🔄 Adding sddm background auto-update settings..."
    # Get the current username. The drop-in is per-user (…-$USERNAME) so
    # multiple HyprCandy accounts on one machine don't clobber each other's
    # rules (the shared SDDM theme files are intentionally global).
USERNAME=$(whoami)
    sudo rm -f /etc/sudoers.d/hyprcandy-background-$USERNAME

# Create the sudoers entries for background script and required commands
SUDOERS_ENTRIES=(
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/cp -r /home/$USERNAME/.icons/* /usr/share/icons/"
	"$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/magick * /usr/share/sddm/themes/sugar-candy/Backgrounds/*"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/sed -i s|^Background=*|* /usr/share/sddm/themes/sugar-candy/theme.conf"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/sed -i s|^BackgroundColor=*|* /usr/share/sddm/themes/sugar-candy/theme.conf"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/sed -i s|^AccentColor=*|* /usr/share/sddm/themes/sugar-candy/theme.conf"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/sed -i s|^CursorTheme=*|* /etc/sddm.conf.d/hyprcandy.conf"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/sed -i s|^CursorSize=*|* /etc/sddm.conf.d/hyprcandy.conf"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/sed -i s|^Inherits=*|* /usr/share/icons/default/index.theme"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/mkdir -p /usr/local/share/gtk3-reload"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/tee /usr/local/share/gtk3-reload/gtk3-reload.c"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/tee /usr/local/share/gtk3-reload/.gtk3-version"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/gcc * /usr/local/lib/gtk3-reload.so"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/gcc -shared -fPIC -o /usr/local/lib/gtk3-reload.so /usr/local/share/gtk3-reload/gtk3-reload.c *"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/dconf update"
    "$USERNAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/gpu_busy_percent"
    "$USERNAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/hwmon/hwmon*/temp*_input"
    "$USERNAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/mem_info_vram_total"
    "$USERNAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/mem_info_vram_used"
    "$USERNAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/mem_info_gtt_total"
    "$USERNAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/mem_info_gtt_used"
    "$USERNAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/product_name"
    "$USERNAME ALL=(ALL) NOPASSWD: /bin/cat /sys/class/drm/card*/device/address"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/readlink -f /sys/class/drm/card*/device/driver"
	"$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/chmod 644 /usr/share/sddm/themes/sugar-candy/Backgrounds/*"
	"$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/chvt"
    "$USERNAME ALL=(ALL) NOPASSWD: /home/$USERNAME/.config/quickshell/bar/scripts/hyprcandy-docker.sh"
    "$USERNAME ALL=(ALL) NOPASSWD: /home/$USERNAME/.config/quickshell/bar/scripts/hyprcandy-docker.sh *"
    "$USERNAME ALL=(ALL) NOPASSWD: /home/$USERNAME/.config/quickshell/bar/scripts/hotspot-toggle.sh"
    "$USERNAME ALL=(ALL) NOPASSWD: /home/$USERNAME/.config/quickshell/bar/scripts/hotspot-toggle.sh *"
    "$USERNAME ALL=(ALL) NOPASSWD: /home/$USERNAME/.config/quickshell/bar/scripts/user-manager.py"
    "$USERNAME ALL=(ALL) NOPASSWD: /home/$USERNAME/.config/quickshell/bar/scripts/user-manager.py *"
    "$USERNAME ALL=(ALL) NOPASSWD: /home/$USERNAME/.config/quickshell/bar/scripts/greeter-set.sh *"
    "$USERNAME ALL=(ALL) NOPASSWD: /home/$USERNAME/.config/quickshell/bar/scripts/greeter-sync.sh"
    "$USERNAME ALL=(ALL) NOPASSWD: /home/$USERNAME/.config/quickshell/bar/scripts/ollama-service.sh"
    "$USERNAME ALL=(ALL) NOPASSWD: /home/$USERNAME/.config/quickshell/bar/scripts/ollama-service.sh *"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/systemctl stop ollama"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/systemctl start ollama"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/systemctl restart ollama"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/systemctl status ollama"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/ln -sfn /home/$USERNAME/.hyprcandy/Greeter/themes/* /usr/share/sddm/themes/*"
    "$USERNAME ALL=(ALL) NOPASSWD: /usr/bin/install -m 644 /home/$USERNAME/.config/hyprcandy/user-icon.png /usr/share/sddm/faces/$USERNAME.face.icon"
    "Defaults env_keep += \"HC_PASS\""
)

# Add all entries to sudoers safely using visudo
printf '%s\n' "${SUDOERS_ENTRIES[@]}" | sudo EDITOR='tee -a' visudo -f /etc/sudoers.d/hyprcandy-background-$USERNAME > /dev/null 2>&1

# Set proper permissions on the sudoers file
sudo chmod 440 /etc/sudoers.d/hyprcandy-background-$USERNAME > /dev/null 2>&1

    echo "✅ Added sddm background auto-update settings successfully"
	
# Add custom cursors to /usr/share/icons 
echo "🔄 Adding custom cursors..."
sudo cp -r "$HOME"/.icons/* /usr/share/icons/
echo "✅ Cursors updated."

# Enabled SSD/NVME scheduled optimization
sudo systemctl enable --now fstrim.timer > /dev/null 2>&1
echo
}

# Function to enable display manager and prompt for reboot
enable_display_manager() {
    print_status "Enabling $DISPLAY_MANAGER display manager..."
    
    # Disable other display managers first
    print_status "Disabling other display managers..."
    sudo systemctl disable lightdm 2>/dev/null || true
    sudo systemctl disable lxdm 2>/dev/null || true
    if [ "$DISPLAY_MANAGER" != "sddm" ]; then
        sudo systemctl disable sddm 2>/dev/null || true
    fi
    if [ "$DISPLAY_MANAGER" != "gdm" ]; then
        sudo systemctl disable gdm 2>/dev/null || true
    fi
    
    # Enable the selected display manager
    if sudo systemctl enable "$DISPLAY_MANAGER_SERVICE"; then
        print_success "$DISPLAY_MANAGER has been enabled successfully!"
    else
        print_error "Failed to enable $DISPLAY_MANAGER. You may need to enable it manually."
        print_status "Run: sudo systemctl enable $DISPLAY_MANAGER_SERVICE"
    fi
    
    # Additional SDDM configuration if selected
    if [ "$DISPLAY_MANAGER" = "sddm" ]; then
        print_status "Configuring SDDM with the HyprCandy greeter theme..."

        # sddm merges conf.d alphabetically with last-wins; drop our own and the
        # legacy drop-in so hyprcandy.conf is the single source of truth, without
        # clobbering unrelated distro drop-ins.
        sudo mkdir -p /etc/sddm.conf.d/
        sudo rm -f /etc/sddm.conf.d/hyprcandy.conf /etc/sddm.conf.d/sugar-candy.conf

        # HyprCandy greeter themes: seed defaults, link tree, sync runtime files
        GT_DIR="$HOME/.hyprcandy/Greeter/themes"
        HC_CURRENT=""
        if [ -d "$GT_DIR/hyprcandy-1" ]; then
            if [ ! -f "$GT_DIR/hyprcandy-1/theme.conf" ]; then
                cat > "$GT_DIR/hyprcandy-1/theme.conf" << EOF
[General]
Background="../hyprcandy-shared/Backgrounds/current.jpg"
HeaderText="HyprCandy+"
FormPosition="center"
BlurRadius="55"
RoundCorners="20"
InterfaceShadowSize="6"
Font="Noto Sans"
FontSize=""
ScreenWidth=""
ScreenHeight=""
MainColor=""
AccentColor=""
BackgroundColor=""
HourFormat="HH:mm"
DateFormat="dddd, d of MMMM"
AllowEmptyPassword="false"
ForcePasswordFocus="true"
EOF
            fi
            chmod -R a+rX "$HOME/.hyprcandy/Greeter" 2>/dev/null || true
            sudo "$HOME/.config/quickshell/bar/scripts/greeter-set.sh" permit 2>/dev/null || true
            for th in "$GT_DIR"/*/; do
                [ -d "$th" ] || continue
                sudo ln -sfn "${th%/}" "/usr/share/sddm/themes/$(basename "$th")" 2>/dev/null || true
            done
            sudo "$HOME/.config/quickshell/bar/scripts/greeter-sync.sh" 2>/dev/null || true
            HC_CURRENT="hyprcandy-1"
        elif [ -d "/usr/share/sddm/themes/sugar-candy" ]; then
            HC_CURRENT="sugar-candy"
        fi

        if [ -n "$HC_CURRENT" ]; then
            sudo tee /etc/sddm.conf.d/hyprcandy.conf > /dev/null << EOF
[Theme]
Current=$HC_CURRENT
CursorTheme=geared-brass-32x
CursorSize=18
EOF
        fi

        # Legacy sugar-candy fallback seed (only when it is the active theme)
        if [ "$HC_CURRENT" = "sugar-candy" ] && [ -d "/usr/share/sddm/themes/sugar-candy" ]; then
            # Write full theme config to the sugar-candy theme directory
            sudo tee /usr/share/sddm/themes/sugar-candy/theme.conf > /dev/null << EOF
[General]
Background="Backgrounds/Mountain.png"
DimBackgroundImage="0.0"
ScaleImageCropped="true"
ScreenWidth="1366"
ScreenHeight="768"
FullBlur="false"
PartialBlur="true"
BlurRadius="55"
HaveFormBackground="true"
FormPosition="center"
BackgroundImageHAlignment="center"
BackgroundImageVAlignment="center"
MainColor="white"
AccentColor="#fb884f"
BackgroundColor="#243900"
OverrideLoginButtonTextColor=""
InterfaceShadowSize="6"
InterfaceShadowOpacity="0.6"
RoundCorners="20"
ScreenPadding="0"
Font="Noto Sans"
FontSize=""
ForceRightToLeft="false"
ForceLastUser="true"
ForcePasswordFocus="true"
ForceHideCompletePassword="false"
ForceHideVirtualKeyboardButton="false"
ForceHideSystemButtons="false"
AllowEmptyPassword="false"
AllowBadUsernames="false"
Locale=""
HourFormat="HH:mm"
DateFormat="dddd, d of MMMM"
HeaderText="󰫣 󰫢 󰫣"
TranslatePlaceholderUsername=""
TranslatePlaceholderPassword=""
TranslateShowPassword=""
TranslateLogin=""
TranslateLoginFailedWarning=""
TranslateCapslockWarning=""
TranslateSession=""
TranslateSuspend=""
TranslateHibernate=""
TranslateReboot=""
TranslateShutdown=""
TranslateVirtualKeyboardButton=""
EOF
            # ── Patch sugar-candy Main.qml for AnimatedImage gif support (once) ──────────
            MAIN_QML="/usr/share/sddm/themes/sugar-candy/Main.qml"

            if [[ -f "$MAIN_QML" ]]; then
                if grep -q "^\s*Image {" "$MAIN_QML"; then
                    sudo sed -i 's/^\(\s*\)Image {/\1AnimatedImage {/' "$MAIN_QML"
                    sudo sed -i '/id: backgroundImage/a\            playing: true' "$MAIN_QML"
                    echo "🎬 Patched Main.qml with AnimatedImage support"
                else
                    echo "✅ Main.qml already patched"
                fi
            fi

            print_success "SDDM configured to use Sugar Candy theme with custom auto-updating background"
        fi
        if [ "$HC_CURRENT" = "hyprcandy-1" ]; then
            print_success "SDDM configured to use the HyprCandy greeter theme"
        elif [ -z "$HC_CURRENT" ]; then
            print_warning "No greeter theme found. SDDM will use default theme."
        fi
    fi
}

sddm_nvidia() {
# Update power script with version with extra '--vt 2' logout flag for NVIDIA systems
cat > "$HOME/.config/hypr/scripts/power.sh" << 'EOF'
#!/bin/bash
#    ___                    
#   / _ \___ _    _____ ____
#  / ___/ _ \ |/|/ / -_) __/
# /_/   \___/__,__/\__/_/   
#                           

USERNAME=$(whoami)

if [[ "$1" == "exit" ]]; then
  echo ":: Exit"
  hyprshutdown --vt 2 -t 'Logging out...' --post-cmd "hyprctl dispatch hl.dsp.exit()" > /dev/null 2>&1
fi

if [[ "$1" == "lock" ]]; then
  echo ":: Lock"
  "$HOME/.config/hyprcandy/scripts/candylock.sh"
fi

if [[ "$1" == "reboot" ]]; then
  echo ":: Reboot"
  hyprshutdown -t 'Restarting...' --post-cmd 'reboot' > /dev/null 2>&1
fi

if [[ "$1" == "shutdown" ]]; then
  echo ":: Shutdown"
  hyprshutdown -t 'Shutting down...' --post-cmd 'shutdown -P 0' > /dev/null 2>&1
fi

if [[ "$1" == "suspend" ]]; then
  echo ":: Suspend"
  touch /tmp/.qs-candylock-sleep
  "$HOME/.config/hyprcandy/scripts/candylock.sh"
  rm -f /tmp/.qs-candylock-sleep
fi

if [[ "$1" == "hibernate" ]]; then
  echo ":: Hibernate"
  sleep 1
  systemctl hibernate
fi
EOF

print_success "SDDM configured for your NVIDIA GPU"
}

# Function to setup default custom config file
setup_custom_config() {
# Create the custom settings directory and files if it doesn't already exist
        if [ -d "$HOME/.config/hypr" ]; then
            touch "$HOME/.config/hypr/hyprviz.lua"

  # Add default content to the hyprland.lua file
		cat > "$HOME/.config/hypr/hyprland.lua" << 'EOF'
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
optional_dofile(home .. "/.config/custom/user-settings.lua", "HyprCandyPlus personal user-settings file")

-- Animation preset selected by ~/.config/hypr/scripts/animations.sh.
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
            cat > "$HOME/.config/hypr/hyprviz.lua" << 'EOF'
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

-- Core Hyprland config blocks
hl.config({
    input = {
        kb_layout = "",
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
            active_border = color5,
            inactive_border = background,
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
            passes = 5,
            new_optimizations = true,
            ignore_opacity = true,
            xray = 'false',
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
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = false,
        initial_workspace_tracking = 1,
    },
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
-- Visuallypresent the Gamemode keybind in the CC 
hl.bind("ALT + G", hl.dsp.exec_cmd("~/.config/hypr/scripts/gamemode.sh"), { description = "Toggle game-mode" })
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
        hl.dsp.exec_cmd("hyprctl reload")
        hl.exec_cmd("notify-send \"Game-mode\" \"Deactivated\" -t 2000")
    end
end)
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
hl.bind("CTRL + SHIFT + 1", hl.dsp.workspace.toggle_special("magic"), { description = "Toggle scratchpad/special workspace" })
hl.bind("CTRL + SHIFT + 2", hl.dsp.window.move({ workspace = "special:magic", follow = true }), { description = "Move window to special workspace 4 (Can be toggled with \"SUPER,1\")" })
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

return true
EOF
        fi
}

update_keybinds() {
    #local CONFIG_FILE="$HOME/.config/hyprcustom/custom_keybinds.conf"
    
    # 🎨 Update Hyprland custom config with current username  
    USERNAME=$(whoami)      
    HYPRLAND_CUSTOM="$HOME/.config/hypr/hyprviz.conf"
    echo "🎨 Updating Hyprland custom config with current username..."		
    
    if [ -f "$HYPRLAND_CUSTOM" ]; then
        sed -i "s|\$USERNAME|$USERNAME|g" "$HYPRLAND_CUSTOM"
        echo "✅ Updated custom config PATH with username: $USERNAME"
    else
        echo "⚠️  File not found: $HYPRLAND_CUSTOM"
    fi
    
    # Check if config file exists
    if [ ! -f "$CONFIG_FILE" ]; then
        print_error "Config file not found: $CONFIG_FILE"
        return 1
    fi
    
    # Optional: Create backup (uncomment if needed)
    # cp "$CONFIG_FILE" "${CONFIG_FILE}.backup.$(date +%Y%m%d_%H%M%S)"
    # echo -e "${GREEN}Backup created${NC}"
    
    # Check current panel configuration to avoid unnecessary changes
    if grep -q "waybar" "$CONFIG_FILE" && [ "$PANEL_CHOICE" = "waybar" ]; then
        print_warning "Keybinds already set for waybar"
        return 0
    elif grep -q "hyprpanel" "$CONFIG_FILE" && [ "$PANEL_CHOICE" = "hyprpanel" ]; then
        print_warning "Keybinds already set for hyprpanel"
        return 0
    fi
    
    if [ "$PANEL_CHOICE" = "waybar" ]; then
        # Replace hyprpanel with waybar
        sed -i 's/hyprpanel/waybar/g' "$CONFIG_FILE"
        # Also update specific script paths that might reference hyprpanel
        sed -i 's/kill_hyprpanel_safe\.sh/kill_waybar_safe.sh/g' "$CONFIG_FILE"
        sed -i 's/restart_hyprpanel\.sh/restart_waybar.sh/g' "$CONFIG_FILE"
        echo -e "${GREEN}Updated keybinds for waybar${NC}"
    else
        # Replace waybar with hyprpanel
        sed -i 's/waybar/hyprpanel/g' "$CONFIG_FILE"
        # Also update specific script paths that might reference waybar
        sed -i 's/kill_waybar_safe\.sh/kill_hyprpanel_safe.sh/g' "$CONFIG_FILE"
        sed -i 's/restart_waybar\.sh/restart_hyprpanel.sh/g' "$CONFIG_FILE"
        echo -e "${GREEN}Updated keybinds for hyprpanel${NC}"
    fi
}

update_custom() {
    local CUSTOM_CONFIG_FILE="$HOME/.config/hypr/hyprviz.conf"
    
    # Check if custom config file exists
    if [ ! -f "$CUSTOM_CONFIG_FILE" ]; then
        print_error "Custom config file not found: $CUSTOM_CONFIG_FILE"
        return 1
    fi
    
    # Optional: Create backup (uncomment if needed)
    # cp "$CUSTOM_CONFIG_FILE" "${CUSTOM_CONFIG_FILE}.backup.$(date +%Y%m%d_%H%M%S)"
    # echo -e "${GREEN}Custom config backup created${NC}"
    
    if [ "$PANEL_CHOICE" = "waybar" ]; then
        # Replace bar-0 with waybar in layer rules
        sed -i '18s/exec-once = systemctl --user start hyprpanel/exec-once = waybar \&/g' "$CUSTOM_CONFIG_FILE"
        sed -i '22s/exec-once = systemctl --user start hyprpanel-idle-monitor/exec-once = systemctl --user start waybar-idle-monitor/g' "$CUSTOM_CONFIG_FILE"
        
        # Handle awww-daemon line - uncomment if commented
        if grep -q "^#.*exec-once = awww-daemon &" "$CUSTOM_CONFIG_FILE"; then
            # Line is commented, uncomment it
            sed -i 's/^#\+\s*exec-once = awww-daemon &/exec-once = awww-daemon \&/g' "$CUSTOM_CONFIG_FILE"
        elif ! grep -q "^exec-once = awww-daemon &" "$CUSTOM_CONFIG_FILE"; then
            # Line doesn't exist at all, add it (optional - you might want to handle this case)
            echo "exec-once = awww-daemon &" >> "$CUSTOM_CONFIG_FILE"
        fi
        sed -i 's/layerrule = blur,bar-0/layerrule = blur,waybar/g' "$CUSTOM_CONFIG_FILE"
        sed -i 's/layerrule = ignorezero,bar-0/layerrule = ignorezero,waybar/g' "$CUSTOM_CONFIG_FILE"
        echo -e "${GREEN}Updated custom config layer rules for waybar${NC}"
    else
        # Replace bar-0 with hyprpanel in layer rules
        sed -i '18s/exec-once = waybar \&/exec-once = systemctl --user start hyprpanel/g' "$CUSTOM_CONFIG_FILE"
        sed -i '22s/exec-once = systemctl --user start waybar-idle-monitor/exec-once = systemctl --user start hyprpanel-idle-monitor/g' "$CUSTOM_CONFIG_FILE"
        
        # Handle awww-daemon line - comment if uncommented
        if grep -q "^exec-once = awww-daemon &" "$CUSTOM_CONFIG_FILE"; then
            # Line is uncommented, comment it
            sed -i 's/^exec-once = awww-daemon &#exec-once = awww-daemon \&/g' "$CUSTOM_CONFIG_FILE"
        fi
        
        sed -i 's/exec-once = awww-daemon &/#exec-once = awww-daemon \&/g' "$CUSTOM_CONFIG_FILE"
        sed -i 's/layerrule = blur,waybar/layerrule = blur,bar-0/g' "$CUSTOM_CONFIG_FILE"
        sed -i 's/layerrule = ignorezero,waybar/layerrule = ignorezero,bar-0/g' "$CUSTOM_CONFIG_FILE"
        echo -e "${GREEN}Updated custom config layer rules for hyprpanel${NC}"
    fi
}

select_layout() {
    if command -v fzf &>/dev/null; then
        echo -e "${CYAN}[i]${NC} Use arrow keys / type to search, Enter to confirm:" >&2
        localectl list-x11-keymap-layouts 2>/dev/null | \
            fzf --prompt="Keyboard layout > " \
                --height=40% \
                --layout=reverse \
                --border \
                --info=inline \
                --preview='echo "Selected: {}"' \
                --preview-window=up:1
    else
        echo -e "${CYAN}[i]${NC} Available layouts: $(localectl list-x11-keymap-layouts 2>/dev/null | tr '\n' ' ')" >&2
        local layout
        while true; do
            echo -e "${YELLOW}Enter layout code (e.g. us, gb, de, fr):${NC} " >&2
            read -r layout
            if [ -z "$layout" ]; then
                echo -e "${RED}[✗]${NC} Layout cannot be empty." >&2
            elif localectl list-x11-keymap-layouts 2>/dev/null | grep -qx "$layout"; then
                echo "$layout"
                return
            else
                echo -e "${RED}[✗]${NC} '$layout' is not valid. Hint: use 'gb' not 'uk'." >&2
            fi
        done
    fi
}

# Function to setup keyboard layout
select_keyboard_layout() {
echo "✅ Files and Apps setup complete"
CUSTOM_CONFIG_FILE="$HOME/.config/hypr/hyprviz.lua"

KEYBOARD_LAYOUT=$(select_layout)

if [ -z "$KEYBOARD_LAYOUT" ]; then
    print_error "No layout selected. Exiting."
    exit 1
fi

if ! localectl list-x11-keymap-layouts 2>/dev/null | grep -qx "$KEYBOARD_LAYOUT"; then
    print_error "'$KEYBOARD_LAYOUT' is not a valid XKB layout. Aborting."
    exit 1
fi

if [ ! -f "$CUSTOM_CONFIG_FILE" ]; then
    print_error "hyprviz.lua not found at $CUSTOM_CONFIG_FILE."
else
    sed -i "s/kb_layout = \"[^\"]*\"/kb_layout = \"$KEYBOARD_LAYOUT\"/" "$CUSTOM_CONFIG_FILE"
    print_status "Layout '$KEYBOARD_LAYOUT' applied."
fi

# WAYLAND_DISPLAY is inherited from the Hyprland session when called correctly.
# If somehow unset, derive it from the running compositor socket.
#if [ -z "$WAYLAND_DISPLAY" ]; then
#    export WAYLAND_DISPLAY=$(ls /run/user/$(id -u)/wayland-* 2>/dev/null | head -1 | xargs -I{} basename {})
#fi
pgrep -x awww-daemon > /dev/null 2>&1 || awww &
sleep 1
# Wait for awww-daemon socket — it may still be starting up
RETRIES=1
until timeout 2 awww query &>/dev/null || [ $RETRIES -eq 0 ]; do
    sleep 1
    (( RETRIES-- ))
done

# Start the correct services

echo "🔄 Setting up services..."
systemctl --user daemon-reload

sudo systemctl enable --now ufw

if [ "$PANEL_CHOICE" = "waybar" ]; then
    systemctl --user restart theme-watcher.service cursor-theme-watcher.service &>/dev/null
else
    systemctl --user restart hyprpanel-idle-monitor.service background-watcher.service theme-watcher.service cursor-theme-watcher.service &>/dev/null
fi
sudo systemctl enable coolercontrold
# tuned replaces power-profiles-daemon (tuned.service Conflicts=ppd); tuned-ppd
# serves the same org.freedesktop.UPower.PowerProfiles bus name, so the bar's
# PowerProfiles module and powerprofilesctl keep working unchanged.
sudo systemctl enable tuned
sudo systemctl enable tuned-ppd
sudo systemctl enable lactd
sudo systemctl enable switcheroo-control
sudo systemctl enable bluetooth
sudo systemctl enable pkgfile-update.timer
echo "✅ Services set..."

if timeout 2 awww query >/dev/null; then
	awww img "$(grep '^wallpaper' ~/.config/wallpaper/wallpaper.ini | cut -d= -f2 | sed "s|^ *||;s|^~|$HOME|")"
	sleep 1
    bash "$HOME/.config/hyprcandy/hooks/wallpaper_integration.sh"
    echo "✅ Initial background set"
	#sleep 0.5
	#qs -c bar >/dev/null
	#gjs "$HOME/.hyprcandy/GJS/candy-daemon.js" >/dev/null
	#gjs "$HOME/.hyprcandy/GJS/hyprcandydock/daemon.js" >/dev/null
	#bash "$HOME/.hyprcandy/GJS/hyprcandydock/autostart.sh" >/dev/null
else
    echo "Setting background..."
	#qs -c bar >/dev/null
	#gjs "$HOME/.hyprcandy/GJS/candy-daemon.js" >/dev/null
	#gjs "$HOME/.hyprcandy/GJS/hyprcandydock/daemon.js" >/dev/null
	#bash "$HOME/.hyprcandy/GJS/hyprcandydock/autostart.sh" >/dev/null
	awww-daemon &
	sleep 2
	awww img "$(grep '^wallpaper' ~/.config/wallpaper/wallpaper.ini | cut -d= -f2 | sed "s|^ *||;s|^~|$HOME|")"
	sleep 2
	bash "$HOME/.config/hyprcandy/hooks/wallpaper_integration.sh"
    echo "✅ Initial background set"
fi

    # 🔄 Reload Hyprland
    echo
    echo "🔄 Reloading Hyprland with 'hyprctl reload'..."
    if command -v hyprctl > /dev/null 2>&1; then
        if pgrep -x "Hyprland" > /dev/null; then
            hyprctl reload && echo "✅ Hyprland reloaded successfully." || echo "❌ Failed to reload Hyprland."
        else
            echo "ℹ️  Hyprland is not currently running. Configuration will be applied on next start and Hyprland login."
        fi
    else
        echo "⚠️  'hyprctl' not found. Skipping Hyprland reload. Run 'hyprctl reload' on next start and Hyprland login."
    fi

# Only create sentinel if xray is actually on in the running config
#XRAY_STATE=$(hyprctl getoption decoration:blur:xray -j 2>/dev/null | jq -r '.int // .value // 0')
#if [ "$XRAY_STATE" = "1" ]; then
    #touch "$HOME/.config/hyprcandy/settings/xray-on"
#else
    #rm -f "$HOME/.config/hyprcandy/settings/xray-on"
#fi

    hyprctl reload
    print_success "HyprCandy configuration setup completed!"  
}

# Function to prompt for reboot
prompt_reboot() {
    echo
    print_success "Installation and configuration completed!"
    print_status "All packages have been installed and Hyprcandy configurations have been deployed."
    print_status "The $DISPLAY_MANAGER display manager has been enabled."
    echo
    print_warning "Reboot is recommended on new installs to ensure all changes take effect properly."
    echo
    echo -e "${YELLOW}Would you like to reboot now? (n/Y)${NC}"
    read -r reboot_choice
    case "$reboot_choice" in
        [nN][oO]|[nN])
            echo "✅ Installation complete (reboot post install is advised)..."
            sleep 4
            bash "$HOME/.config/hyprcandy/hooks/complete.sh"
            return 0
            ;;
        *)
            print_status "Restarting system..."
            sleep 2
            bash "$HOME/.config/hyprcandy/hooks/complete.sh"
			sleep 0.5
			systemctl reboot
            ;;
    esac
}

# Main execution
main() {
    # Show multicolored ASCII art
    show_ascii_art
    
    print_status "This installer will set up a complete Hyprland environment with:"
    echo "  • Hyprland window manager and ecosystem"
    echo "  • Essential applications and utilities"
    echo "  • Pre-configured HyprCandy dotfiles"
    echo "  • Dynamically colored Hyprland environment"
    echo "  • Your choice of display manager (SDDM or GDM)"
    echo "  • Your choice of shell (Fish or Zsh) with comprehensive configuration"
    echo
    
    # Choose shell
    choose_shell
    echo

    # Choose a browser
    choose_browser
    echo

	# Choose desired hyprland package group
	choose_hyprland
	echo

    # Decide whether to install libroffice-fresh suite
    install_libreoffice
    echo
    
    # Check for AUR helper or install one
    check_or_install_aur_helper
    
    echo
    print_status "Using $AUR_HELPER as AUR helper"
    
    # Build package list based on display manager and shell choice
    build_package_list
    
    # Ask for confirmation
    echo -e "${YELLOW}This will install ${#packages[@]} packages and setup HyprCandy configuration. Continue? (n/Y)${NC}"
    read -r response
    case "$response" in
        [nN][oO]|[nN])
            print_status "Installation cancelled."
            exit 0
            ;;
        *)
            install_packages
            ;;
    esac
    
    echo
    print_status "Package installation completed!"

     # Setup shell configuration
    echo
    print_status "Setting up shell configuration..."
    if [ "$SHELL_CHOICE" = "fish" ]; then
        setup_fish
    elif [ "$SHELL_CHOICE" = "zsh" ]; then
        setup_zsh
    elif [ "$SHELL_CHOICE" = "bash" ]; then
        setup_bash
    fi
    
    # Automatically setup HyprCandy configuration
    print_status "Proceeding with HyprCandy configuration setup..."
    setup_hyprcandy
    
    # Enable display manager
    enable_display_manager
    
    # SDDM logout for NVIDIA
    #echo -e "${YELLOW}Is NVIDIA your iGPU/default GPU? (n/Y)${NC}"
    #read -r response
    #case "$response" in
        #[nN][oO]|[nN])
            #print_status "Skipping NVIDIA SDDM setup."
            #;;
        #*)
            #sddm_nvidia
            #;;
    #esac

    # Setup default custom config file
    setup_custom_config

    # Update keybinds based on choice
    #update_keybinds
    
    # Update custom config based on choice
    #update_custom

    # Setup GJS
    #setup_gjs

    # Setup keyboard layout
    select_keyboard_layout
    
    # Configuration management tips
    echo
    print_status "Configuration management tips:"
    #print_status "• Your HyprCandy configs are in: ~/.hyprcandy/"
    #print_status "• Minor updates: cd ~/.hyprcandy && git pull && stow */"
    #print_status "• Major updates: rerun the install script for updated apps and configs"
    #print_status "• To remove a config: cd ~/.hyprcandy && stow -D <config_name> -t $HOME"
    #print_status "• To reinstall a config: cd ~/.hyprcandy && stow -R <config_name> -t $HOME"
    
    # Display and wallpaper configuration notes
    echo
    echo -e "${CYAN}════════════════════════════════════════════════════════════════════════════════════════════════════════════${NC}"
    echo -e "${WHITE}                              🖥️  Post-Installation Configuration  🖼️${NC}"
    echo -e "${CYAN}════════════════════════════════════════════════════════════════════════════════════════════════════════════${NC}"
    echo
    print_status "Extra pointers:"
    echo
    echo -e "${PURPLE}🖥️ Display Configuration:${NC}"
    print_status "• Open controlcenter ${YELLOW}Display${NC} tab to configure monitor scaling, resolution, and positioning or use ${YELLOW}nwg-displays${NC}"
    echo
    echo -e "${PURPLE}🎨 Font, Icon And Cursor Theming:${NC}"
    print_status "• Open the application-finder with SUPER + A and search for ${YELLOW}GTK Settings${NC} application"
    print_status "• Prefered font to set through nwg-look is ${CYAN}CaskaydiaCove Nerd Font Mono Regular${NC} at size ${CYAN}10${NC}"
    print_status "• Use ${YELLOW}nwg-look${NC} to configure the system-font, tela-icons and cursor themes"
    echo
    echo -e "${PURPLE}🖥️ Shell Configuration:${NC}"
    #print_status "• Change your system shell by clicking the controlcenter 'System' tab 'Shell' chip"
    echo
	echo -e "${PURPLE}🪄 Enjoy the HyprCandyPlus setup 🙂 🪄${NC}"
	echo
    echo -e "${CYAN}════════════════════════════════════════════════════════════════════════════════════════════════════════════${NC}"
    
    # Prompt for reboot
    prompt_reboot
}

# Run main function
main "$@"
