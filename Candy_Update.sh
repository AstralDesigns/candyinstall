#!/bin/bash

# HyprCandy Installer Script
# This script installs Hyprland and related packages across multiple distributions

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
DISPLAY_MANAGER="sddm"
DISPLAY_MANAGER_SERVICE="sddm"
SHELL_CHOICE="skip"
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
    echo "   • Highly customizable manually"
    echo "   • Waypaper integration: loads colors through waypaper backgrounds"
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

choose_browser() {
    echo -e "${CYAN}Choose your browser:${NC}"
        echo "1) Brave (Seamless integration with HyprCandy GTK and Qt theme, fast, secure and privacy-focused)"
        echo "2) Firefox (Themed through python-pywalfox by running 'pywalfox update', open-source and privacy-focused)"
        echo "3) Zen Browser (Themed through zen mods and python-pywalfox, open-source and privacy-focused)"
        echo "4) Librewolf (Open-source browser with a focus on privacy, highly customizable manually)"
        echo "5) Other (Install your own browser post-installation)"
        
        while true; do
            read -rp "Enter 1, 2, 3, 4 or 5: " browser_choice
            case $browser_choice in
                1) BROWSER_CHOICE="brave"; break ;;
                2) BROWSER_CHOICE="firefox"; break ;;
                3) BROWSER_CHOICE="zen-browser-bin"; break ;;
                4) BROWSER_CHOICE="librewolf"; break ;;
                5) BROWSER_CHOICE="other"; break ;;
                *) print_error "Invalid choice. Please enter 1, 2, 3, 4 or 5." ;;
            esac
        done
    
    echo -e "${GREEN}Browser selected: $BROWSER_CHOICE${NC}"
}

# Function to choose shell
choose_shell() {
    echo -e "${CYAN}Switch shell or${NC} ${GREEN}Skip${NC} ${CYAN}(This can also regenerate HyprCandy's default shell setup):${NC}"
    echo "1) Fish - A modern shell with builtin fzf search, intelligent autosuggestions and syntax highlighting (Fisher plugins + Starship prompt)"
    echo "2) Zsh - Powerful shell with extensive customization (Zsh plugins + Oh My Zsh + Starship prompt)"
	echo "3) Skip shell selection"
    echo
    
    while true; do
        echo -e "${YELLOW}Enter your choice (1 for Fish, 2 for Zsh, 3 Skip):${NC}"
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
		SHELL_CHOICE="skip"
		print_status "Skipping shell selection..."
                break
                ;;
            *)
                print_error "Invalid choice. Please enter 1, 2 or 3."
                ;;
        esac
    done
}

# Function to install yay
install_yay() {
    print_status "Installing yay..."
    local temp_dir=$(mktemp -d)
    cd "$temp_dir"
    git clone https://aur.archlinux.org/yay.git
    cd yay
    makepkg -si --noconfirm
    cd /
    rm -rf "$temp_dir"
    print_success "yay installed successfully!"
}

# Function to install paru
install_paru() {
    print_status "Installing paru..."
    local temp_dir=$(mktemp -d)
    cd "$temp_dir"
    git clone https://aur.archlinux.org/paru.git
    cd paru
    makepkg -si --noconfirm
    cd /
    rm -rf "$temp_dir"
    print_success "paru installed successfully!"
}

# Function to check or install appropriate package manager
check_or_install_package_manager() {
    print_status "Setting up package manager"
            if command -v yay >/dev/null 2>&1; then
                AUR_HELPER="yay"
                print_success "yay is already installed"
            elif command -v paru >/dev/null 2>&1; then
                AUR_HELPER="paru"
                print_success "paru is already installed"
            else
                print_status "No AUR helper found. Choose one to install:"
                echo "1) paru (default, recommended)"
                echo "2) yay"
                
                while true; do
                    read -p "Enter your choice (1-2): " choice
                    case $choice in
                        1|"")
                            print_status "Ensuring base-devel and git are installed..."
                            sudo pacman -S --needed --noconfirm base-devel git
                            install_paru
                            AUR_HELPER="paru"
                            break
                            ;;
                        2)
                            print_status "Ensuring base-devel and git are installed..."
                            sudo pacman -S --needed --noconfirm base-devel git
                            install_yay
                            AUR_HELPER="yay"
                            break
                            ;;
                        *)
                            print_error "Invalid choice. Please enter 1 or 2."
                            ;;
                    esac
                done
            fi
}

# Function to build package list
build_package_list() {
    # Initialize the main package array
    packages=(
        # Hyprland ecosystem
        "hyprland"
        "hyprcursor"
        "hyprpaper"
        "hyprpicker"
        "xdg-desktop-portal-hyprland"
        "hypridle"
        "hyprlock"
        "hyprland-protocols"
        "hyprland-qt-support"
        "hyprland-qtutils"
        "hyprlang"
        "hyprpolkitagent"
        "hyprsunset"
        "hyprsysteminfo"
        "hyprutils"
        "hyprwayland-scanner"
        "hyprgraphics"
        "hyprviz-bin"
        
        # Packages
        "pacman-contrib"
        "octopi"
        
        # Dependacies
        "meson" 
        "cpio" 
        "cmake"
        
        # GNOME components
        #"mutter"
        #"gnome-session"
        #"gnome-control-center"
        "gnome-system-monitor"
        "gnome-calendar"
        #"gnome-tweaks"
        "gnome-weather"
        #"gnome-software"
        "gnome-calculator"
        #"gnome-terminal"
        #"extension-manager"
        "evince"
        "flatpak"
        
        # Terminals and file manager
        "kitty"
        "nautilus"
        
        # Qt and GTK theming
        "qt5ct-kde"
        "qt6ct-kde"
        "nwg-look"
        
        # System utilities
        "power-profiles-daemon"
        "bluez"
        "bluez-utils"
        "blueman"
        "nwg-displays"
        "uwsm"
        
        # Wallpaper and screenshot tools
        "awww-bin"
        "grimblast-git"
        "wob"
        "wf-recorder"
        "slurp"
        "satty"
        
        # System tools
        "gnome-disk-utility"
        "brightnessctl"
        "playerctl"
        
        # System monitoring
        "btop"
        "nvtop"
        "htop"
        
        # Customization and theming
        "matugen-bin"
        
        # Editors
        "gedit"
        "neovim"
        "micro"
        
        # Utilities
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
        "jq"
        
        # Fonts
        "ttf-dejavu-sans-code"
        "ttf-cascadia-code-nerd"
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
        
        # Theming
        "adw-gtk-theme"
        # The variant the dotfiles select. -all (15 packages, 689k paths, 2.7 GiB on disk) is
        # not ensured any more; system-update.sh offers it to anyone who wants to pick another
        # icon theme in GTK Settings. An install that already has -all keeps it (this list
        # is only ever passed to `-S --needed`).
        "tela-circle-icon-theme-black"
        "bibata-cursor-theme-bin"
        
        # System info
        "fastfetch"
        
        # GTK libraries
        "gtkmm-4.0"
        "gtksourceview3"
        "gtksourceview4"
        "gtksourceview5"
        
        # Fun stuff
        "cmatrix"
        "pipes.sh"
        "asciiquarium"
        "tty-clock"
        
        # Configuration management
        "stow"
        
        # Extra
        "spotify-launcher"
        "equibop-bin"
    )
    
    # Add display manager packages
    if [ "$DISPLAY_MANAGER" = "sddm" ]; then
        packages+=("sddm" "sddm-sugar-candy-git")
        print_status "Added SDDM to package list"
    elif [ "$DISPLAY_MANAGER" = "gdm" ]; then
        packages+=("gdm" "gdm-settings")
        print_status "Added GDM to package list"
    fi
    
    # Add shell packages
    if [ "$SHELL_CHOICE" = "fish" ]; then
        packages+=(
            "fish"
            "fisher"
            "starship"
        )
        print_status "Added Fish shell to package list"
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
        print_status "Added Zsh to package list"
    elif [ "$SHELL_CHOICE" = "skip" ]; then
        echo
    fi
    
    # Add panel packages (Waybar for all, Hyprpanel only for Arch)
    if [ "$PANEL_CHOICE" = "waybar" ]; then
        packages+=(
            "waybar"
        )
        print_status "Added Waybar to package list"
    else
        # Hyprpanel (Arch only)
        packages+=(
            "ags-hyprpanel-git"
            "mako"
        )
        print_status "Added Hyprpanel to package list"
    fi
    
    # Add browser packages
    if [ "$BROWSER_CHOICE" = "brave" ]; then
        packages+=("brave-bin")
        print_status "Added Brave to package list"
    elif [ "$BROWSER_CHOICE" = "firefox" ]; then
        packages+=("firefox" "python-pywalfox")
        print_status "Added Firefox to package list"
    elif [ "$BROWSER_CHOICE" = "zen-browser-bin" ]; then
        packages+=("zen-browser-bin" "python-pywalfox")
        print_status "Added Zen Browser to package list"
    elif [ "$BROWSER_CHOICE" = "librewolf" ]; then
        packages+=("librewolf" "python-pywalfox")
        print_status "Added Librewolf to package list"
    fi
    
    print_success "Package list built with ${#packages[@]} packages"
}

# Function to install packages
install_packages() {
    print_status "Installing packages using $AUR_HELPER..."
    
    local installed=0
    local failed=()
    local skipped=()
        
        # Try to install all packages at once
        if $AUR_HELPER -S --needed --noconfirm "${packages[@]}" 2>&1 | tee /tmp/install.log; then
            print_success "Package installation completed"
            installed=${#packages[@]}
        else
            print_warning "Some packages failed. Installing individually to identify issues..."
            
            # Install individually to identify failures
            for pkg in "${packages[@]}"; do
                print_status "Installing $pkg..."
                if $AUR_HELPER -S --needed --noconfirm "$pkg" 2>/dev/null; then
                    ((installed++))
                    print_success "$pkg installed"
                else
                    failed+=("$pkg")
                    print_error "Failed to install $pkg"
                fi
            done
        fi
        
        # Handle notification daemon conflicts for Arch only
        print_status "Checking for notification daemon conflicts..."
        if [ "$PANEL_CHOICE" = "waybar" ]; then
            if pacman -Qi mako >/dev/null 2>&1; then
                print_status "Removing mako (using SwayNC with Waybar)..."
                $AUR_HELPER -R --noconfirm mako 2>/dev/null || true 
            fi
        else
            if pacman -Qi swaync >/dev/null 2>&1; then
                print_status "Removing swaync (using mako with Hyprpanel)..."
                $AUR_HELPER -R --noconfirm swaync 2>/dev/null || true
            fi
        fi
    
    # Summary
    echo
    print_success "Installation completed!"
    print_status "Successfully installed: $installed packages"
    
    if [ ${#skipped[@]} -gt 0 ]; then
        print_warning "Skipped ${#skipped[@]} packages"
    fi
    
    if [ ${#failed[@]} -gt 0 ]; then
        print_warning "Failed to install ${#failed[@]} packages:"
        printf '  - %s\n' "${failed[@]}"
        echo
        print_status "You can try installing failed packages manually later"
    fi
}

# Function to setup Fish shell configuration
setup_fish() {
    print_status "Setting up Fish shell configuration..."
    
# Install Fish and Starship if not present
if ! command -v fish &> /dev/null; then
    print_status "Installing Fish and Starship..."
    $AUR_HELPER -S --noconfirm fish starship
    print_success "Fish and Starship installed"
else
    print_status "Fish already installed, skipping..."
fi

# Set fish as default shell
# Done after install to ensure fish is available regardless of prior state
FISH_PATH="$(command -v fish)"
if [[ -z "$FISH_PATH" ]]; then
    print_error "Fish not found after install, cannot set default shell"
    exit 1
fi

if ! grep -qF "$FISH_PATH" /etc/shells; then
    echo "$FISH_PATH" | tee -a /etc/shells
fi

chsh -s "$FISH_PATH"
print_success "Fish set as default shell"

# Fisher setup — install plugins fresh or just update if already configured
if ! fish -c "type fisher" &> /dev/null; then
    print_status "Installing Fisher and plugins..."
    mkdir -p ~/.config/fish/functions
    curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish \
        -o ~/.config/fish/functions/fisher.fish

    fish -c "
        fisher install jorgebucaran/fisher
        fisher install \
            jorgebucaran/nvm.fish \
            jorgebucaran/autopair.fish \
            jethrokuan/z \
            patrickf1/fzf.fish \
            franciscolourenco/done
        fisher update
    "
    print_success "Fisher and plugins installed"
else
    print_status "Fisher already installed, updating..."
    fish -c "fisher update"
    print_success "Fisher is up to date"
fi
    
    # Configure Starship prompt
    if command -v starship &> /dev/null; then
        print_status "Configuring Starship prompt for Fish..."
        
        # Add Starship to Fish config
        echo 'starship init fish | source' >> "$USER_HOME/.config/fish/config.fish"
        
        # Create Starship config (same as Fish setup)
        mkdir -p "$USER_HOME/.config"
        cat > "$USER_HOME/.config/starship.toml" << 'EOF'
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
    cat > "$USER_HOME/.config/fish/config.fish" << 'EOF'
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
#alias hyprcandy="cd .hyprcandy && git pull && stow --ignore='Candy' --ignore='Candy-Images' --ignore='Dock-SVGs' --ignore='Gifs' --ignore='Logo' --ignore='transparent.png' --ignore='GJS' --ignore='Candy.desktop' --ignore='HyprCandy.png' --ignore='candy-daemon.js' --ignore='candy-launcher.sh' --ignore='toggle-control-center.sh' --ignore='toggle-media-player.sh' --ignore='toggle-system-monitor.sh' --ignore='toggle-weather-widget.sh' --ignore='toggle-hyprland-settings.sh' --ignore='candy-system-monitor.js' --ignore='resources' --ignore='src' --ignore='meson.build' --ignore='README.md' --ignore='run.log' --ignore='test_layout.js' --ignore='test_media_menu.js' --ignore='toggle.js' --ignore='toggle-main.js' --ignore='~' --ignore='candy-main.js' --ignore='gjs-media-player.desktop' --ignore='gjs-toggle-controls.desktop' --ignore='main.js' --ignore='media-main.js' --ignore='SEEK_FEATURE.md' --ignore='setup-custom-icon.sh' --ignore='weather-main.js' */"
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

# Function to setup Zsh configuration
setup_zsh() {
    print_status "Setting up Zsh shell configuration..."
    
    # Set Zsh as default shell
if ! command -v zsh &> /dev/null; then
    print_status "Zsh not found, installing..."
    $AUR_HELPER -S --noconfirm zsh zsh-completions zsh-autosuggestions \
        zsh-history-substring-search zsh-syntax-highlighting starship oh-my-zsh-git
else
    print_status "Zsh already installed, setting as default shell..."
fi

ZSH_PATH="$(command -v zsh)"
if [[ -z "$ZSH_PATH" ]]; then
    print_error "Zsh not found after install, cannot set default shell"
    exit 1
fi

# Ensure zsh is in /etc/shells before chsh
if ! grep -qF "$ZSH_PATH" /etc/shells; then
    echo "$ZSH_PATH" | tee -a /etc/shells
fi

chsh -s "$ZSH_PATH"
print_success "Zsh set as default shell"
    
    # Install Oh My Zsh if not already installed
    if [ ! -d "$USER_HOME/.oh-my-zsh" ]; then
        print_status "Installing Oh My Zsh..."
        RUNZSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
        print_success "Oh My Zsh installed"
    fi
    
    # Configure Starship prompt
    if command -v starship &> /dev/null; then
        print_status "Configuring Starship prompt for Zsh..."
        
        # Create Starship config (same as Fish setup)
        mkdir -p "$USER_HOME/.config"
        cat > "$USER_HOME/.config/starship.toml" << 'EOF'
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
        cat > "$USER_HOME/.zshrc" << 'EOF'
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

#alias hyprcandy="cd .hyprcandy && git pull && stow --ignore='Candy' --ignore='Candy-Images' --ignore='Dock-SVGs' --ignore='Gifs' --ignore='Logo' --ignore='transparent.png' --ignore='GJS' --ignore='Candy.desktop' --ignore='HyprCandy.png' --ignore='candy-daemon.js' --ignore='candy-launcher.sh' --ignore='toggle-control-center.sh' --ignore='toggle-media-player.sh' --ignore='toggle-system-monitor.sh' --ignore='toggle-weather-widget.sh' --ignore='candy-system-monitor.js' --ignore='toggle-hyprland-settings.sh' --ignore='resources' --ignore='src' --ignore='meson.build' --ignore='README.md' --ignore='run.log' --ignore='test_layout.js' --ignore='test_media_menu.js' --ignore='toggle.js' --ignore='toggle-main.js' --ignore='~' --ignore='candy-main.js' --ignore='gjs-media-player.desktop' --ignore='gjs-toggle-controls.desktop' --ignore='main.js' --ignore='media-main.js' --ignore='SEEK_FEATURE.md' --ignore='setup-custom-icon.sh' --ignore='weather-main.js' */"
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
alias autoremove="sudo pacman -Rs $(pacman -Qtdq)"
alias c="clear"
alias h="history"
alias j="jobs -l"
alias df="df -h"
alias du="du -h"
alias mkdir="mkdir -pv"
alias wget="wget -c"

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
# Retro-fit ~/.cargo/bin onto PATH for the invoking user's current login shell
# when its rc predates that block. This updater runs as root under pkexec, so
# resolve the user's real shell + home instead of $SHELL / $HOME.
ensure_cargo_path() {
    local _sh rc marker
    marker="# HyprCandy: cargo bin on PATH"
    _sh="$(basename "$(getent passwd "$USER_NAME" | cut -d: -f7)")"
    case "$_sh" in
        fish) rc="$USER_HOME/.config/fish/config.fish" ;;
        zsh)  rc="$USER_HOME/.zshrc" ;;
        bash) rc="$USER_HOME/.bashrc" ;;
        *)    return 0 ;;
    esac
    [ -f "$rc" ] || return 0
    grep -qF "$marker" "$rc" && return 0
    if [ "$_sh" = "fish" ]; then
        printf '\n%s\nif test -d ~/.cargo/bin\n    set -x PATH ~/.cargo/bin $PATH\nend\n' "$marker" >> "$rc"
    else
        printf '\n%s\ncase ":$PATH:" in\n  *":$HOME/.cargo/bin:"*) ;;\n  *) [ -d "$HOME/.cargo/bin" ] && export PATH="$HOME/.cargo/bin:$PATH" ;;\nesac\n' "$marker" >> "$rc"
    fi
    print_status "Added cargo bin to PATH in $rc"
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
    
    # Install display manager packages
    if [ "$DISPLAY_MANAGER" = "sddm" ]; then
        if pacman -Qi sddm &>/dev/null; then
            #$AUR_HELPER -R --noconfirm swww
			#$AUR_HELPER -R --noconfirm wlogout
			#$AUR_HELPER -R --noconfirm waybar
			$AUR_HELPER -R --noconfirm qt5ct-kde
			$AUR_HELPER -R --noconfirm qt6ct-kde
			$AUR_HELPER -R --noconfirm hyprcandy-plus
			$AUR_HELPER -R --noconfirm noctalia-qs 2>/dev/null || true   # purge legacy fork pkg (superseded by hyprcandy-qs)
            $AUR_HELPER -R --noconfirm wallust
			$AUR_HELPER -S --noconfirm hostapd ollama bubblewrap pkgfile
            #$AUR_HELPER -S --noconfirm quickshell-git --rebuild
            print_status "Dependencies are up to date"
        else
            echo ""
        fi
    elif [ "$DISPLAY_MANAGER" = "gdm" ]; then
        if pacman -Qi gdm &>/dev/null; then
            $AUR_HELPER -R --noconfirm swww
			$AUR_HELPER -R --noconfirm wlogout
			$AUR_HELPER -R --noconfirm waypaper
			$AUR_HELPER -R --noconfirm waypaper-git
            $AUR_HELPER -S --noconfirm gdm gdm-settings
            print_status "Installed GDM packages"
        else
            echo ""
        fi
    fi

    # Cargo-installed binaries (cargo-update, wallust) need ~/.cargo/bin on the
    # PATH of whichever login shell the user already runs.
    ensure_cargo_path
    # `cargo install` must build into the INVOKING USER's ~/.cargo/bin — the
    # spot ensure_cargo_path just added to their login PATH. This updater runs
    # fully as root under pkexec, so a bare `cargo install` writes /root/.cargo
    # and leaves root-owned binaries the session can't find (and pollutes shared
    # dirs). Drop to $USER_NAME so HOME/CARGO_HOME resolve to the user, matching
    # the su - pattern cleanup() uses. Falls back to inline when not root.
    if [ "$(id -u)" = "0" ] && [ -n "$USER_NAME" ]; then
        su - "$USER_NAME" -c 'cargo install cargo-update wallust'
    else
        cargo install cargo-update wallust
    fi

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
		echo "✅ Clone complete"
	else
		echo "⚠️  Clone failed (no network or DNS?) — $UPDATE_DIR was not created; keeping the existing ~/.hyprcandy"
		UPDATE_CLONE_FAILED=1
	fi
fi

# Folders with user-specific changes — never overwritten on update > "hyprcandydock"
SKIP_DIRS=("background" "background.png" "custom" "fastfetch" "gtk-3.0" "gtk-4.0" "hypr" "hyprcandy" "qt5ct" "qt6ct")

echo "📦 Merging update into ~/.hyprcandy (skipping: ${SKIP_DIRS[*]})..."

# Build rsync exclude args
EXCLUDES=()
for dir in "${SKIP_DIRS[@]}"; do
    EXCLUDES+=(--exclude="**/$dir/")
done

# rsync: copy everything from the update clone into the live dotfiles dir,
# skipping the protected folders. Stow symlinks already point here so the
# running environment picks up changes immediately — no re-stow needed.
if [ "${UPDATE_CLONE_FAILED:-0}" -eq 1 ]; then
    echo "⚠️  Skipping the merge — no $UPDATE_DIR to merge from (the clone above failed)."
else
rsync -a \
    "${EXCLUDES[@]}" \
    --exclude='.git/' \
    "$UPDATE_DIR/" "$HYPRCANDY_DIR/" && echo "✅ Update merged"
fi

# ── Home-root dots: never link, only clean up ──
# The rsync merge refreshes EXISTING stowed trees in place. Packaging-only dirs
# (iso-seeds/, ISO/) are merged for repo parity but must never be stowed into
# $HOME (install.sh, .firstboot.sh and the ISO pre-stow all ignore them).
# .firstboot.sh joins that list: the unit ExecStarts $HYPRCANDY_DIR/.firstboot.sh
# (i.e. %h/.hyprcandy/.firstboot.sh), so a home-root entry has no consumer - older
# stows linked it and firstboot §11 deleted it at first login. It used to be
# re-linked here "for parity with fresh installs", which re-created clutter on every
# update; now only the stray LINK is dropped, never a real file (that is the user's).
if [ -L "$USER_HOME/.firstboot.sh" ]; then rm -f "$USER_HOME/.firstboot.sh"; fi

# transparent.png must never live in $HOME (only the real Pictures/ copy);
# older firstboot stows linked it. Drop the stray symlink, never a real file.
if [ -L "$USER_HOME/transparent.png" ]; then rm -f "$USER_HOME/transparent.png"; fi

# ── custom lua: link shipped files once on older real-dir installs ──
# ~/.config/custom predates the repo shipping it, so older homes hold a REAL
# dir (possibly with a real custom.lua full of user binds). Never clobber a
# real file; only link what is absent. Stowed installs already see the repo
# files through the directory symlink and skip both links.
if [ -d "$HYPRCANDY_DIR/.config/custom" ]; then
    mkdir -p "$USER_HOME/.config/custom"
    for f in custom.lua user-settings.lua; do
        if [ -f "$HYPRCANDY_DIR/.config/custom/$f" ] && [ ! -e "$USER_HOME/.config/custom/$f" ] && [ ! -L "$USER_HOME/.config/custom/$f" ]; then
            ln -s "$HYPRCANDY_DIR/.config/custom/$f" "$USER_HOME/.config/custom/$f"
        fi
    done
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
print_status "Fetching prebuilt patched quickshell (hyprcandy-qs, QtWebEngine)..."
if curl -fL "$HC_QS_URL" -o "$HC_QS_PKG"; then
    if sudo pacman -U --noconfirm --overwrite='*' "$HC_QS_PKG"; then
        # pacman -U cannot see Qt ABI drift: the PKGBUILD deps are unversioned,
        # so a prebuilt from an older Qt installs cleanly and then dies at
        # runtime ("symbol lookup error ... undefined symbol ... version Qt_6",
        # e.g. QMenu::resizeEvent dropped in qt6-base 6.12). Resolve every
        # symbol before trusting it; on drift, rebuild against the installed Qt.
        if ldd -r /usr/bin/qs 2>&1 | grep -q 'undefined symbol'; then
            print_warning "Prebuilt hyprcandy-qs doesn't match installed Qt (ABI drift) - rebuilding from source..."
        else
            print_success "hyprcandy-qs installed (prebuilt) - embedded browser enabled."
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

# Symlink new wallust folder
ln -sf "$USER_HOME/.hyprcandy/.config/wallust/" "$USER_HOME/.config"

### ✅ Setup mako config, hook scripts and needed services
echo "📁 Updating HyprCandyPlus scripts..."

# ═══════════════════════════════════════════════════════════════
#                    Updates Patch Notes
# ═══════════════════════════════════════════════════════════════

	cat > "$USER_HOME/.config/hypr/scripts/notify.sh" << 'EOF'
#!/bin/bash

notify-send " HC+ Update Complete" "LATEST:   
 Switched from wallust aur package to cargo
  package with new cargo packages handling.
 Added tooltips to bar modules where relevant.
 New agent-app keybinds to toggle left & right
  panels + open files, app-wide tooltips, file
  and directory watching and other patches.
 Shell type can now be changed by clicking the
  interactive 'Shell' chip in the control-center
  'System' tab which launches a shell-switcher
  terminal instance with options for zsh, fish
  and bash. 
 Updated launcher agent-app with improved text
  contrast, increased file-type linting and file
  git statuc tracking.
 Fixed media-playback resume from desktop sleep
  state on the web-search tab browser.
 Updatd the HC+ workspace themeing and agentic
  logic: agents can create memories when prompted
  to remember something and that chat flow is
  improved to handle reversion of changes, user
  qued prompts to steer the agent and new agent
  instructions and tools for the agent's loop.
 Added preview mode scrolling to the wallpaper
  popup right-click preview UI and enhanced the
  the display of Wallhaven search results with
  pagination & auto-load of results on scroll.
 Added a new 'Display' settings tab to the
  control center and move the 'Dock' tab logic
  under the Bar sub-stack.
 Fixed 'suspension' and 'hibernation' from the
  startmenu and lock-screen.
  - When triggered from the start-menu popup, the
  process now correctly transitions to the lock-
  screen prior to sleep or hibernation.
 Fixed media playback disconnecting on launcher
  web-search tab when launcher is hidden. 
 Wallpaper popup image-preview on right-click of
  thumbnails as well as image deletion logic has
  been added.
 Migrating screen recorder from wf-recorder to
  gpu-screen-recorder with added 'stream' option
  in the recorder popup.
 Fixed masking of new cava styles in the bar cava
  modules.
 Migrated the dock and launcher from GJS to
  Quickshell for reduced cpu usage and faster
  animations plus unified theming.
 Updated the launcher's web-search tabto a full
  browser experience with the same focus on secirty
  and privacy.
 Added 6 sound profiles to the media-player popup.
 Minor shell and feature fixes:
  - Contflicting auto-hide in tri & shell modes.
    - Restored center-island auto-hide.
  - Cava color in popup not being vsisible.

RECENT:
 Auto-start/stop SearXNG-docker.
 Improved integration of cloud-model-providers.
 Added Wallhaven integration to the wallpaper-picker
  and extra awww-walpaper engine options on the bottom
  row.
 App-launcer bookmarks now autostart the backend 
  SearXNG docker container.
 Significantly reduced web view CPU usage including on
  video-playback.
 Bookmarks support added to launcher's web search tab."
EOF

chmod +x "$USER_HOME/.config/hypr/scripts/notify.sh"

# ── Drop pre-Lua x-ray leftovers ─────────────────────────────────────────────
# X-ray state now lives in hyprcandy-bar.conf and reaches Hyprland through
# bar/scripts/hyprland-lua-state.sh -> hyprviz-state.lua. The retired
# hypr/scripts/xray.sh sedded a ~/.config/hypr/hyprviz.conf that no longer
# exists (and its layer-rule/OR behaviour is what made the Control Center pill
# look dead), so remove the script and both historical sentinel paths.
rm -f "$USER_HOME/.config/hypr/scripts/xray.sh" \
      "$USER_HOME/.config/hyprcandy/settings/xray-on" \
      "$USER_HOME/.config/hyprcandy/xray.state"

# ── Retire lock-watcher.service ──────────────────────────────────────────────
# Its only action was a SIGUSR2 waybar refresh after a candylock unlock; this is
# a Quickshell-only shell (waybar is neither packaged nor configured), and the
# unit's ExecStart script came solely from install.sh's PANEL_CHOICE=waybar
# branch while the stowed .service shipped for everyone. Installed sessions
# therefore re-started a unit with a missing executable (203/EXEC, retried by
# Restart=on-failure) on every graphical session. Disable it before deleting so
# the wants symlink does not dangle, then drop unit, script and symlink.
systemctl --user disable --now lock-watcher.service >/dev/null 2>&1 || true
rm -f "$USER_HOME/.config/systemd/user/lock-watcher.service" \
      "$USER_HOME/.config/hypr/scripts/lock-watcher.sh" \
      "$USER_HOME/.config/systemd/user/graphical-session.target.wants/lock-watcher.service"
systemctl --user daemon-reload >/dev/null 2>&1 || true

# ── Retire the duplicate update poller ────────────────────────────────────────
# .config/quickshell/bar/scripts/system-update.sh was an older copy of the bar's
# update poller. Nothing ever ran it: every caller resolves Config.scriptsDir
# (.config/quickshell/Config.qml:1438 = ~/.config/hyprcandy/scripts) and
# UpdatesPopup.qml shells out to that path by name. It survived because stow
# delivers the whole tree, which made it a decoy - edit it and the bar ignores
# you. BOTH copies are removed: stow links whole directories here (~/.config/quickshell
# -> ~/.hyprcandy/.config/quickshell, which is how the ISO pre-stow ships it too), so
# the first path resolves through that link and deletes the repo file itself; the second
# covers installs where ~/.config/quickshell is a real directory holding per-file links.
# The merge above is an rsync without --delete, so nothing else would ever take the
# repo-side copy back out again.
# hc-update-check.sh is the same decoy for the HC+ side, and a live hazard: the
# bar's scan owner runs Config.scriptsDir/hc-update-check.sh, while this copy still
# carries the pre-fix order that returns on ~/.config/hyprcandy/hc-update-state
# BEFORE pulling, i.e. the version that froze HC+ detection. Same two paths, same
# reason.
rm -f "$USER_HOME/.config/quickshell/bar/scripts/system-update.sh" \
      "$USER_HOME/.config/quickshell/bar/scripts/hc-update-check.sh" \
      "$HYPRCANDY_DIR/.config/quickshell/bar/scripts/system-update.sh" \
      "$HYPRCANDY_DIR/.config/quickshell/bar/scripts/hc-update-check.sh"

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

    # 🛠️ GNOME Window Button Layout Adjustment
    #echo
    #echo "🛠️ Disabling GNOME titlebar buttons..."

    # Check if 'gsettings' is available on the system
    #if command -v gsettings >/dev/null 2>&1; then
        # Run the command to change the window button layout (e.g., remove minimize/maximize buttons)
        #gsettings set org.gnome.desktop.wm.preferences button-layout ":close" \
            #&& echo "✅ GNOME button layout updated." \
            #|| echo "❌ Failed to update GNOME button layout."
    #else
       #echo "⚠️  'gsettings' not found. Skipping GNOME button layout configuration."
    #fi

	# 🔐 Add sudoers entry for background script
    echo "🔄 Adding sddm background auto-update settings..."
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

    echo "✅ Added sddm background auto-update settings successfully"
	
# Add custom cursors
echo "🔄 Adding custom cursors..."
cp -r "$USER_HOME"/.icons/* /usr/share/icons/
echo "✅ Cursors updated."

# Enabled SSD/NVME scheduled optimization
systemctl enable --now fstrim.timer > /dev/null 2>&1
echo
}

# Function to enable display manager and prompt for reboot
enable_display_manager() {
    print_status "Setting up $DISPLAY_MANAGER display manager..."
    
    # Additional SDDM configuration if selected
    if [ "$DISPLAY_MANAGER" = "sddm" ]; then
        print_status "Configuring SDDM with the HyprCandy greeter theme..."
        
        # conf.d is owned by the post-rsync greeter block (cursor-preserving);
        # here we only ensure the dir exists and drop the legacy drop-in so it
        # can never override hyprcandy.conf.
        mkdir -p /etc/sddm.conf.d/
        rm -f /etc/sddm.conf.d/sugar-candy.conf

        # HyprCandy greeter theme tree: seed defaults, permit traverse, link, sync
        GT_DIR="$USER_HOME/.hyprcandy/Greeter/themes"
        HC_SCRIPTS="$USER_HOME/.config/quickshell/bar/scripts"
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
            chmod -R a+rX "$USER_HOME/.hyprcandy/Greeter" 2>/dev/null || true
            HC_GREETER_HOME="$USER_HOME" bash "$HC_SCRIPTS/greeter-set.sh" permit 2>/dev/null || true
            for th in "$GT_DIR"/*/; do
                [ -d "$th" ] || continue
                _dst="/usr/share/sddm/themes/$(basename "$th")"
                # drop a stale real-dir copy so the symlink can replace it
                [ -d "$_dst" ] && [ ! -L "$_dst" ] && rm -rf "$_dst" 2>/dev/null || true
                ln -sfn "${th%/}" "$_dst" 2>/dev/null || true
            done
            if [ -f "$HC_SCRIPTS/greeter-sync.sh" ]; then
                HC_GREETER_HOME="$USER_HOME" bash "$HC_SCRIPTS/greeter-sync.sh" 2>/dev/null || true
            fi
            HC_CURRENT="hyprcandy-1"
        elif [ -d "/usr/share/sddm/themes/sugar-candy" ]; then
            HC_CURRENT="sugar-candy"
        fi

        # conf.d Current is applied by the post-rsync greeter block above
        # (cursor-preserving); enable_display_manager only seeds theme files.

        # Legacy sugar-candy fallback seed (only when it is the active theme)
        if [ "$HC_CURRENT" = "sugar-candy" ] && [ -d "/usr/share/sddm/themes/sugar-candy" ]; then
#            tee /etc/sddm.conf.d/sugar-candy.conf > /dev/null << EOF
#[Theme]
#Current=sugar-candy
#CursorTheme=Bibata-Modern-Classic
#CursorSize=18
#EOF
            # Write full theme config to the sugar-candy theme directory
            tee /usr/share/sddm/themes/sugar-candy/theme.conf > /dev/null << EOF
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
                    sed -i 's/^\(\s*\)Image {/\1AnimatedImage {/' "$MAIN_QML"
                    sed -i '/id: backgroundImage/a\            playing: true' "$MAIN_QML"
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
hl.env("XCURSOR_THEME", "geared-steel-32x")
hl.env("XCURSOR_SIZE", "18")
hl.env("HYPRCURSOR_THEME", "geared-steel-32x")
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

setup_gjs() {
# Create the GJS directory and files if they don't already exist
if [ ! -d "$USER_HOME/.hyprcandy/GJS/src" ]; then
    mkdir -p "$USER_HOME/.hyprcandy/GJS/src"
    echo "📁 Created the GJS directory"
fi

cd "$USER_HOME/.hyprcandy/GJS"
rm -f toggle-control-center.sh toggle-media-player.sh toggle-system-monitor.sh toggle-weather-widget.sh
cd "$USER_HOME"

cat > "$USER_HOME/.hyprcandy/GJS/toggle-control-center.sh" << 'EOF'
#!/bin/bash

# Toggle Candy Utils - Fast launch (daemon stays running)
# No killing - daemon persists for instant widget launches

PID_FILE="$HOME/.cache/hyprcandy/pids/candy-daemon.pid"
DAEMON_SCRIPT="$HOME/.hyprcandy/GJS/candy-daemon.js"
TOGGLE_DIR="$HOME/.cache/hyprcandy/toggle"

mkdir -p "$TOGGLE_DIR"

# Start daemon if not running (0.3s sleep for faster launch)
if ! [ -f "$PID_FILE" ] || ! kill -0 "$(cat "$PID_FILE" 2>/dev/null)" 2>/dev/null; then
    gjs "$DAEMON_SCRIPT" &
    sleep 0.3
fi

# Toggle widget
touch "$TOGGLE_DIR/toggle-utils"
EOF
chmod +x "$USER_HOME/.hyprcandy/GJS/toggle-control-center.sh"

cat > "$USER_HOME/.hyprcandy/GJS/toggle-system-monitor.sh" << 'EOF'
#!/bin/bash

# Toggle System Monitor - Fast launch (daemon stays running)

PID_FILE="$HOME/.cache/hyprcandy/pids/candy-daemon.pid"
DAEMON_SCRIPT="$HOME/.hyprcandy/GJS/candy-daemon.js"
TOGGLE_DIR="$HOME/.cache/hyprcandy/toggle"

mkdir -p "$TOGGLE_DIR"

if ! [ -f "$PID_FILE" ] || ! kill -0 "$(cat "$PID_FILE" 2>/dev/null)" 2>/dev/null; then
    gjs "$DAEMON_SCRIPT" &
    sleep 0.3
fi

touch "$TOGGLE_DIR/toggle-system"
EOF
chmod +x "$USER_HOME/.hyprcandy/GJS/toggle-system-monitor.sh"

cat > "$USER_HOME/.hyprcandy/GJS/toggle-media-player.sh" << 'EOF'
#!/bin/bash

# Toggle Media Player - Fast launch (daemon stays running)

PID_FILE="$HOME/.cache/hyprcandy/pids/candy-daemon.pid"
DAEMON_SCRIPT="$HOME/.hyprcandy/GJS/candy-daemon.js"
TOGGLE_DIR="$HOME/.cache/hyprcandy/toggle"

mkdir -p "$TOGGLE_DIR"

if ! [ -f "$PID_FILE" ] || ! kill -0 "$(cat "$PID_FILE" 2>/dev/null)" 2>/dev/null; then
    gjs "$DAEMON_SCRIPT" &
    sleep 0.3
fi

touch "$TOGGLE_DIR/toggle-media"
EOF
chmod +x "$USER_HOME/.hyprcandy/GJS/toggle-media-player.sh"

cat > "$USER_HOME/.hyprcandy/GJS/toggle-weather-widget.sh" << 'EOF'
#!/bin/bash

# Toggle Weather Widget - Fast launch (daemon stays running)

PID_FILE="$HOME/.cache/hyprcandy/pids/candy-daemon.pid"
DAEMON_SCRIPT="$HOME/.hyprcandy/GJS/candy-daemon.js"
TOGGLE_DIR="$HOME/.cache/hyprcandy/toggle"

mkdir -p "$TOGGLE_DIR"

if ! [ -f "$PID_FILE" ] || ! kill -0 "$(cat "$PID_FILE" 2>/dev/null)" 2>/dev/null; then
    gjs "$DAEMON_SCRIPT" &
    sleep 0.3
fi

touch "$TOGGLE_DIR/toggle-weather"
EOF
chmod +x "$USER_HOME/.hyprcandy/GJS/toggle-weather-widget.sh"

find "$USER_HOME/.hyprcandy/GJS" -name "*.sh" -exec chmod +x {} \;
chmod +x "$USER_HOME/.hyprcandy/GJS/candy-daemon.js"

echo "✅ Files and Apps setup complete"
}

# Function to cleanup post update
cleanup() {
    echo
    _inv_uid="${PKEXEC_UID:-${SUDO_UID:-$(id -u)}}"
    USER_NAME=$(getent passwd "$_inv_uid" | cut -d: -f1)
    USER_HOME=$(getent passwd "$_inv_uid" | cut -d: -f6)
    
    [ -z "$USER_HOME" ] && USER_HOME="$HOME"
    [ -z "$USER_NAME" ] && USER_NAME="$USER"
    
    systemctl enable pkgfile-update.timer

    ### ✅ Setup mako config, hook scripts and needed services
    echo "📁 Creating background hook scripts..."
    bash "$USER_HOME/.config/quickshell/bar/scripts/webproxy/hcproxy enable"
    
    # Clear persisted update state; sentinels are cleaned up by Quickshell after agent build
    rm -f "$USER_HOME/.config/hyprcandy/hc-update-state"

    # Rebuild agent-app frontend so new npm dependencies (e.g. @xterm/xterm) are
    # bundled into dist/. Runs as the invoking user so node_modules aren't root-owned.
    _AGENT_APP="$USER_HOME/.hyprcandy/GJS/hyprcandydock/agent-app"
    if [ -f "$_AGENT_APP/build.sh" ]; then
        echo "🔨 Rebuilding agent-app frontend..."
        if [ "$(id -u)" = "0" ] && [ -n "$USER_NAME" ]; then
            su - "$USER_NAME" -c "cd '$_AGENT_APP' && bash build.sh" || echo "⚠️  agent-app build failed — workspace will use previous dist"
        else
            (cd "$_AGENT_APP" && bash build.sh) || echo "⚠️  agent-app build failed — workspace will use previous dist"
        fi
    fi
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
    if [ -n "$USER_NAME" ]; then
        su - "$USER_NAME" -c "rm -f ~/.config/hyprcandy/hc-update-state"
        su - "$USER_NAME" -c "USER_HOME=$USER_HOME bash '$USER_HOME/.config/hypr/scripts/notify.sh'"
        su - "$USER_NAME" -c "USER_HOME=$USER_HOME bash '$USER_HOME/.config/hyprcandy/hooks/complete.sh'"
    fi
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
    show_ascii_art 
    echo
    
    # Choose display manager first
    #choose_display_manager
    #echo

    #detect distro
    #detect_distro
    #echo

    # Choose a panel
    #choose_panel
    #echo
    
    # Choose shell
    #choose_shell
    #echo

    # Check for AUR helper or install one
    check_or_install_package_manager
    echo
    
    if [ "$SHELL_CHOICE" = "fish" ]; then
        setup_fish
    elif [ "$SHELL_CHOICE" = "zsh" ]; then
        setup_zsh
    elif [ "$SHELL_CHOICE" = "skip" ]; then
        echo
    fi
    
    # Automatically setup HyprCandy configuration
    setup_hyprcandy
    echo

    # Enable display manager
    enable_display_manager

    # Setup default custom config file
    #setup_custom_config
    #echo
    
    # Update keybinds based on choice
    #update_keybinds
    
    # Update custom config based on choice
    #update_custom

    # Setup GJS
    #setup_gjs
    echo
    
    # Function to cleanup post update
    cleanup
}

# Run main function
main "$@"
