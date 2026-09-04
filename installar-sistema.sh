#!/bin/bash
# ============================================================
# Script de Instalação - CachyOS + Hyprland + Quickshell
# Configuração personalizada de victor
# Data: $(date +%Y-%m-%d)
# ============================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$SCRIPT_DIR/dotfiles-backup"
HOME_DIR="$HOME"

print_header() {
    echo -e "${CYAN}"
    echo "╔══════════════════════════════════════════════╗"
    echo "║   Instalação Customizada - CachyOS/Hyprland  ║"
    echo "║   Configuração de victor                     ║"
    echo "╚══════════════════════════════════════════════╝"
    echo -e "${NC}"
}

print_step() {
    echo -e "\n${GREEN}[PASSO $1/10]${NC} $2"
}

print_info() {
    echo -e "${CYAN}  →${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}  ⚠${NC} $1"
}

confirm() {
    read -p "$(echo -e ${YELLOW}'  Continuar? (s/N): '${NC})" choice
    case "$choice" in
        s|S) return 0 ;;
        *) echo "  Abortado."; exit 1 ;;
    esac
}

# ============================================================
# PASSO 1: Instalar pacotes pacman
# ============================================================
install_pacman_packages() {
    print_step 1 "Instalando pacotes do sistema"

    local PACKAGES=(
        # Base
        base base-devel bash-completion sudo which less diffutils man-db man-pages texinfo

        # Kernel e firmware
        linux-cachyos linux-cachyos-headers linux-cachyos-lts linux-cachyos-lts-headers
        linux-firmware intel-ucode

        # NVIDIA
        nvidia-580xx-dkms nvidia-580xx-settings nvidia-580xx-utils nvidia-prime
        lib32-nvidia-580xx-utils lib32-opencl-nvidia-580xx opencl-nvidia-580xx
        libva-nvidia-driver vulkan-icd-loader lib32-vulkan-icd-loader

        # Intel GPU
        intel-media-driver intel-media-sdk vulkan-intel lib32-vulkan-intel mesa-utils

        # Sistema
        btrfs-progs snapper efibootmgr grub grub-btrfs-support grub-hook os-prober
        cryptsetup device-mapper lvm2 dmraid mdadm jfsutils nilfs-utils xfsprogs
        dosfstools e2fsprogs exfatprogs f2fs-tools mtools
        hwdetect hwinfo hdparm lsscsi sg3_utils smartmontools ethtool
        usbutils usb_modeswitch dmidecode cpupower logrotate plocate reflector
        pkgfile rebuild-detector pacman-contrib s-nail

        # Hyprland e dependências
        quickshell sddm sddm-kcm nwg-look
        xdg-desktop-portal-gnome xorg-server xorg-xinit xorg-xrandr

        # Áudio
        pipewire-alsa alsa-utils alsa-plugins alsa-firmware sof-firmware

        # Bluetooth
        bluez bluez-utils bluez-libs bluez-obex bluez-hid2hci bluedevil

        # Rede
        networkmanager networkmanager-openvpn wpa_supplicant iwd netctl modemmanager
        dnsmasq nfs-utils nss-mdns xl2tpd bind

        # Fontes
        inter-font cantarell-fonts noto-fonts noto-fonts-cjk noto-fonts-emoji
        ttf-bitstream-vera ttf-dejavu ttf-liberation ttf-meslo-nerd ttf-opensans
        mainstream-fonts-themes

        # Temas e ícones
        sassc mainstream-portal

        # Apps GNOME
        gnome-shell gnome-session gnome-settings-daemon gnome-shell-extensions
        gnome-shell-extension-appindicator gnome-software gnome-system-monitor
        gnome-text-editor gnome-calculator gnome-calendar gnome-clocks
        gnome-disk-utility gnome-color-manager gnome-remote-desktop gnome-user-share
        gnome-menus gnome-backgrounds nautilus sushi malcontent tecla

        # Terminal
        ghostty nano nano-syntax-highlighting

        # Mídia
        vlc vlc-plugins-all gst-libav gst-plugin-pipewire gst-plugins-bad
        gst-plugins-ugly gst-plugin-va gst-thumbnailers ffmpegthumbnailer loupe papers

        # Utilitários
        fastfetch duf unrar unzip pv git openssh
        copyq cliphist

        # GVFS
        gvfs gvfs-afc gvfs-dnssd gvfs-goa gvfs-gphoto2 gvfs-mtp
        gvfs-nfs gvfs-onedrive gvfs-smb gvfs-wsdd

        # Plymouth
        plymouth cachyos-plymouth-theme cachyos-plymouth-bootanimation

        # CachyOS
        cachyos-keyring cachyos-mirrorlist cachyos-v3-mirrorlist cachyos-v4-mirrorlist
        cachyos-hooks cachyos-hello cachyos-settings cachyos-packageinstaller
        cachyos-rate-mirrors cachyos-kernel-manager cachyos-fish-config
        cachyos-gnome-settings cachyos-grub-theme cachyos-wallpapers cachyos-picom-config

        # Qt/KDE
        qt6-multimedia qt6-multimedia-ffmpeg qt6-positioning syntax-highlighting
        discover plasma-nm plasma-pa systemsettings

        # Illogical-impulse (quickshell)
        illogical-impulse-hyprland illogical-impulse-basic illogical-impulse-widgets
        illogical-impulse-audio illogical-impulse-backlight illogical-impulse-python
        illogical-impulse-screencapture illogical-impulse-toolkit
        illogical-impulse-bibata-modern-classic-bin illogical-impulse-microtex-git

        # Python
        python python-defusedxml python-packaging

        # Rust
        rust

        # Diversos
        glib2-devel libgsf libopenraw libdvdcss poppler-glib grilo-plugins
        appmenu-gtk-module power-profiles-daemon realtime-privileges switcheroo-control
        lsb-release perl
    )

    print_info "Instalando ${#PACKAGES[@]} pacotes..."
    sudo pacman -S --needed --noconfirm "${PACKAGES[@]}"
    print_info "Pacotes pacman instalados!"
}

# ============================================================
# PASSO 2: Instalar yay (AUR helper)
# ============================================================
install_yay() {
    print_step 2 "Instalando yay (AUR helper)"

    if command -v yay &>/dev/null; then
        print_info "yay já está instalado"
        return
    fi

    print_info "Clonando yay-bin do AUR..."
    git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin
    cd /tmp/yay-bin
    makepkg -si --noconfirm
    cd "$SCRIPT_DIR"
    rm -rf /tmp/yay-bin
    print_info "yay instalado!"
}

# ============================================================
# PASSO 3: Instalar pacotes AUR
# ============================================================
install_aur_packages() {
    print_step 3 "Instalando pacotes AUR"

    local AUR_PACKAGES=(
        brave-bin
        pamac-aur
        opencode
    )

    print_info "Instalando ${#AUR_PACKAGES[@]} pacotes AUR..."
    yay -S --needed --noconfirm "${AUR_PACKAGES[@]}"
    print_info "Pacotes AUR instalados!"
}

# ============================================================
# PASSO 4: Configurar SDDM
# ============================================================
setup_sddm() {
    print_step 4 "Configurando SDDM"

    # Habilitar SDDM
    sudo systemctl enable sddm.service

    # Criar diretório de configuração
    sudo mkdir -p /etc/sddm.conf.d

    # theme.conf do sistema
    sudo tee /etc/sddm.conf.d/theme.conf > /dev/null << 'SDDMCONF'
[General]
DisplayServer=wayland

[Theme]
Current=catppuccin-mocha-teal
SDDMCONF

    print_info "Configuração do SDDM aplicada"
}

# ============================================================
# PASSO 5: Copiar dotfiles Hyprland
# ============================================================
setup_hyprland() {
    print_step 5 "Configurando Hyprland"

    # Criar diretórios
    mkdir -p "$HOME_DIR/.config/hypr/hyprland"
    mkdir -p "$HOME_DIR/.config/hypr/custom"
    mkdir -p "$HOME_DIR/.config/hypr/hyprlock"

    # === hyprland.conf ===
    cat > "$HOME_DIR/.config/hypr/hyprland.conf" << 'HYPRLAND_CONF'
# Força decorações do servidor (não travam)
decoration {
    active_opacity = 1.0
    inactive_opacity = 1.0
    fullscreen_opacity = 1.0
}

# Remove sombras de janelas CSD (Client-Side Decorations)
windowrulev2 = suppressevent maximize, class:.*
windowrulev2 = suppressevent minimize, class:.*
#exec-once = hyprlock
# exec-once = hypridle
autogenerated = 0
HYPRLAND_CONF

    # === hypridle.conf ===
    cat > "$HOME_DIR/.config/hypr/hypridle.conf" << 'HYPRLAND_IDLE'
$lock_cmd = hyprctl dispatch 'hl.dsp.global("quickshell:lock")' & pidof qs quickshell hyprlock || hyprlock
# $lock_cmd = pidof hyprlock || hyprlock
$suspend_cmd = systemctl suspend || loginctl suspend

general {
    lock_cmd = $lock_cmd
    before_sleep_cmd = loginctl lock-session
    after_sleep_cmd = hyprctl dispatch 'hl.dsp.global("quickshell:lockFocus")'
    inhibit_sleep = 3
}

listener {
    timeout = 300 # 5mins
    on-timeout = loginctl lock-session
}

listener {
    timeout = 600 # 10mins
    on-timeout = hyprctl dispatch 'hl.dsp.dpms({ action = "disable" })'
    on-resume = hyprctl dispatch 'hl.dsp.dpms({ action = "enable" })'
}

listener {
    timeout = 900 # 15mins
    on-timeout = $suspend_cmd
}
HYPRLAND_IDLE

    # === hyprlock.conf ===
    cat > "$HOME_DIR/.config/hypr/hyprlock.conf" << 'HYPRLAND_LOCK'
source=~/.config/hypr/hyprlock/colors.conf

background {
    color = rgba(181818FF)
}
input-field {
    monitor =
    size = 250, 50
    outline_thickness = 2
    dots_size = 0.1
    dots_spacing = 0.3
    outer_color = $entry_border_color
    inner_color = $entry_background_color
    font_color = $entry_color
    fade_on_empty = true

    position = 0, 20
    halign = center
    valign = center
}

label {
    monitor =
    text = $LAYOUT
    color = $text_color
    font_size = 14
    font_family = $font_family
    position = -30, 30
    halign = right
    valign = bottom
}

label { # Caps Lock Warning
    monitor =
    text = cmd[update:250] ${XDG_CONFIG_HOME:-$HOME/.config}/hypr/hyprlock/check-capslock.sh
    color = $text_color
    font_size = 13
    font_family = $font_family
    position = 0, -25
    halign = center
    valign = center
}


label { # Clock
    monitor =
    text = $TIME
    color = $text_color
    font_size = 65
    font_family = $font_family_clock

    position = 0, 300
    halign = center
    valign = center
}
label { # Date
    monitor =
    text = cmd[update:5000] date +"%A, %B %d"
    color = $text_color
    font_size = 17
    font_family = $font_family_clock

    position = 0, 240
    halign = center
    valign = center
}

label { # User
    monitor =
    text =   $USER
    color = $text_color
    outline_thickness = 2
    dots_size = 0.2 # Scale of input-field height, 0.2 - 0.8
    dots_spacing = 0.2 # Scale of dots' absolute size, 0.0 - 1.0
    dots_center = true
    font_size = 20
    font_family = $font_family
    position = 0, 50
    halign = center
    valign = bottom
}

label { # Status
    monitor =
    text = cmd[update:5000] ${XDG_CONFIG_HOME:-$HOME/.config}/hypr/hyprlock/status.sh
    color = $text_color
    font_size = 14
    font_family = $font_family

    position = 30, -30
    halign = left
    valign = top
}
HYPRLAND_LOCK

    # === hyprlock/colors.conf ===
    cat > "$HOME_DIR/.config/hypr/hyprlock/colors.conf" << 'HYPRLOCK_COLORS'
# This configuration is generated by matugen
# Changing these variables with matugen still will overwrite them.

$text_color = rgba(f1dcf3FF)
$entry_background_color = rgba(23172711)
$entry_border_color = rgba(968e9555)
$entry_color = rgba(f1dcf3FF)
$font_family = Google Sans Flex Medium
$font_family_clock = Google Sans Flex Medium
$font_material_symbols = Material Symbols Rounded

$background_image = /home/victor/.config/quickshell/end4-pC/assets/images/default_wallpaper.png
HYPRLOCK_COLORS

    # === hyprland/env.lua ===
    cat > "$HOME_DIR/.config/hypr/hyprland/env.lua" << 'HYPR_ENV'
local home_dir = os.getenv("HOME")

-- Wayland
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- Cursor
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "24")

-- Applications
local xdg_data_dirs_old = os.getenv("XDG_DATA_DIRS") or ""
hl.env("XDG_DATA_DIRS", home_dir .. "/.local/share:" .. home_dir .. "/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:/usr/local/share:/usr/share:" .. xdg_data_dirs_old)

-- Themes
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("XDG_MENU_PREFIX", "plasma-")

-- Virtual environment
hl.env("ILLOGICAL_IMPULSE_VIRTUAL_ENV", home_dir .. "/.local/state/quickshell/.venv")
HYPR_ENV

    # === hyprland/execs.lua ===
    cat > "$HOME_DIR/.config/hypr/hyprland/execs.lua" << 'HYPR_EXECS'
-- put former exec-once commands inside the func and former exec commands outside
hl.on("hyprland.start", function ()

    -- Core components
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("dbus-update-activation-environment --all")
    hl.exec_cmd("sleep 1 && dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

    -- QuickShell
    hl.exec_cmd("qs -c $qsConfig")

    -- Clipboard: history
    hl.exec_cmd("wl-paste --type text --watch bash -c 'cliphist store && qs -c $qsConfig ipc call cliphistService update'")
    hl.exec_cmd("wl-paste --type image --watch bash -c 'cliphist store && qs -c $qsConfig ipc call cliphistService update'")

    -- Cursor
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 24")
end)
HYPR_EXECS

    # === hyprland/variables.lua ===
    cat > "$HOME_DIR/.config/hypr/hyprland/variables.lua" << 'HYPR_VARIABLES'
-- Default variables
-- Copy these to ~/.config/hypr/custom/variables.lua to make changes in a dotfiles-update-friendly manner

-- The folder within ~/.config/quickshell containing the config
hl.env("qsConfig", "end4-pC")

-- Apps
-- PULL REQUESTS ADDING MORE WILL NOT BE ACCEPTED, CONFIG FOR YOURSELF
terminal = "~/.config/hypr/hyprland/scripts/launch_first_available.sh 'foot' 'kitty -1' 'alacritty' 'wezterm' 'konsole' 'kgx' 'uxterm' 'xterm'"
fileManager = "~/.config/hypr/hyprland/scripts/launch_first_available.sh 'dolphin' 'nautilus' 'nemo' 'thunar' 'kitty -1 fish -c yazi'"
browser = "~/.config/hypr/hyprland/scripts/launch_first_available.sh 'google-chrome-stable' 'zen-browser' 'firefox' 'brave' 'chromium' 'microsoft-edge-stable' 'opera' 'librewolf'"
codeEditor = "~/.config/hypr/hyprland/scripts/launch_first_available.sh 'windsurf' 'antigravity' 'code' 'codium' 'cursor' 'zed' 'zedit' 'zeditor' 'kate' 'gnome-text-editor' 'emacs' 'command -v nvim && kitty -1 nvim' 'command -v micro && kitty -1 micro'"
officeSoftware = "~/.config/hypr/hyprland/scripts/launch_first_available.sh 'wps' 'onlyoffice-desktopeditors' 'libreoffice'"
textEditor = "~/.config/hypr/hyprland/scripts/launch_first_available.sh 'kate' 'gnome-text-editor' 'emacs'"
volumeMixer = "~/.config/hypr/hyprland/scripts/launch_first_available.sh 'pavucontrol-qt' 'pavucontrol'"
settingsApp = "XDG_CURRENT_DESKTOP=gnome ~/.config/hypr/hyprland/scripts/launch_first_available.sh 'qs -p ~/.config/quickshell/$qsConfig/settings.qml' 'systemsettings' 'gnome-control-center' 'better-control'"
taskManager = "~/.config/hypr/hyprland/scripts/launch_first_available.sh 'gnome-system-monitor' 'plasma-systemmonitor --page-name Processes' 'command -v btop && kitty -1 fish -c btop'"

workspaceGroupSize = 10
HYPR_VARIABLES

    # === hyprland/general.lua ===
    cat > "$HOME_DIR/.config/hypr/hyprland/general.lua" << 'HYPR_GENERAL'
-- MONITOR CONFIG
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1
})

hl.gesture({
    fingers = 3,
    direction = "swipe",
    action = "move"
})
hl.gesture({
    fingers = 3,
    direction = "pinch",
    action = "fullscreen"
})
hl.gesture({
    fingers = 4,
    direction = "horizontal",
    action = "workspace"
})
hl.gesture({
    fingers = 4,
    direction = "up",
    action = function()
        hl.dispatch(hl.dsp.global("quickshell:overviewWorkspacesToggle"))
    end
})
hl.gesture({
    fingers = 4,
    direction = "down",
    action = function()
        hl.dispatch(hl.dsp.global("quickshell:overviewWorkspacesToggle"))
    end
})

hl.config({
    gestures = {
        workspace_swipe_distance = 700,
        workspace_swipe_cancel_ratio = 0.2,
        workspace_swipe_min_speed_to_force = 5,
        workspace_swipe_direction_lock = true,
        workspace_swipe_direction_lock_threshold = 10,
        workspace_swipe_create_new = true
    },
    general = {
        -- Gaps clean
        gaps_in = 6,
        gaps_out = 8,
        gaps_workspaces = 50,

        border_size = 1,

        col = {
            active_border = "rgba(0DB7D455)",
            inactive_border = "rgba(31313600)"
        },
        resize_on_border = true,

        no_focus_fallback = true,
        allow_tearing = true, -- This just allows the `immediate` window rule to work
        snap = {
            enabled = true,
            window_gap = 4,
            monitor_gap = 5,
            respect_gaps = true
        }
    },
    decoration = {
        -- Glassmorphism: squircle suave
        rounding_power = 2.5,
        rounding = 20,

        blur = {
            enabled = true,
            xray = true,
            special = false,
            new_optimizations = true,
            size = 20,
            passes = 4,
            brightness = 0.9,
            noise = 0.02,
            contrast = 0.8,
            vibrancy = 0.6,
            vibrancy_darkness = 0.4,
            popups = false,
            popups_ignorealpha = 0.6,
            input_methods = true,
            input_methods_ignorealpha = 0.8
        },
        shadow = {
            enabled = true,
            range = 20,
            offset = {0, 2},
            render_power = 10,
            color = "rgba(00000020)"

        },
        -- Dim
        dim_inactive = true,
        dim_strength = 0.08,
        dim_special = 0.2
    },
    animations = {
        enabled = true
    },
    dwindle = {
        preserve_split = true,
        smart_split = false,
        smart_resizing = false
        -- precise_mouse_move = true,
    },
})
-- Curves
hl.curve("expressiveFastSpatial", {
    type = "bezier",
    points = {{0.42, 1.67}, {0.21, 0.90}}
})
hl.curve("expressiveSlowSpatial", {
    type = "bezier",
    points = {{0.39, 1.29}, {0.35, 0.98}}
})
hl.curve("expressiveDefaultSpatial", {
    type = "bezier",
    points = {{0.38, 1.21}, {0.22, 1.00}}
})
hl.curve("emphasizedDecel", {
    type = "bezier",
    points = {{0.05, 0.7}, {0.1, 1}}
})
hl.curve("emphasizedAccel", {
    type = "bezier",
    points = {{0.3, 0}, {0.8, 0.15}}
})
hl.curve("standardDecel", {
    type = "bezier",
    points = {{0, 0}, {0, 1}}
})
hl.curve("menu_decel", {
    type = "bezier",
    points = {{0.1, 1}, {0, 1}}
})
hl.curve("menu_accel", {
    type = "bezier",
    points = {{0.52, 0.03}, {0.72, 0.08}}
})
hl.curve("stall", {
    type = "bezier",
    points = {{1, -0.1}, {0.7, 0.85}}
})
-- Configs
-- windows
hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 3,
    bezier = "emphasizedDecel",
    style = "popin 80%"
})
hl.animation({
    leaf = "fadeIn",
    enabled = true,
    speed = 3,
    bezier = "emphasizedDecel"
})
hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 2,
    bezier = "emphasizedDecel",
    style = "popin 90%"
})
hl.animation({
    leaf = "fadeOut",
    enabled = true,
    speed = 2,
    bezier = "emphasizedDecel"
})
hl.animation({
    leaf = "windowsMove",
    enabled = true,
    speed = 3,
    bezier = "emphasizedDecel",
    style = "slide"
})
hl.animation({
    leaf = "border",
    enabled = true,
    speed = 10,
    bezier = "emphasizedDecel"
})

-- layers
hl.animation({
    leaf = "layersIn",
    enabled = true,
    speed = 2.7,
    bezier = "emphasizedDecel",
    style = "popin 93%"
})
hl.animation({
    leaf = "layersOut",
    enabled = true,
    speed = 2.4,
    bezier = "menu_accel",
    style = "popin 94%"
})
-- fade
hl.animation({
    leaf = "fadeLayersIn",
    enabled = true,
    speed = 0.5,
    bezier = "menu_decel"
})
hl.animation({
    leaf = "fadeLayersOut",
    enabled = true,
    speed = 2.7,
    bezier = "stall"
})
-- workspaces
hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 7,
    bezier = "menu_decel",
    style = "slide"
})
-- specialWorkspace
hl.animation({
    leaf = "specialWorkspaceIn",
    enabled = true,
    speed = 2.8,
    bezier = "emphasizedDecel",
    style = "slidevert"
})
hl.animation({
    leaf = "specialWorkspaceOut",
    enabled = true,
    speed = 1.2,
    bezier = "emphasizedAccel",
    style = "slidevert"
})
-- zoom
hl.animation({
    leaf = "zoomFactor",
    enabled = true,
    speed = 3,
    bezier = "standardDecel"
})

hl.config({
    input = {
        kb_layout = "br",
        numlock_by_default = true,
        repeat_delay = 250,
        repeat_rate = 35,

        follow_mouse = 1,
        off_window_axis_events = 2,

        touchpad = {
            natural_scroll = true,
            disable_while_typing = true,
            clickfinger_behavior = true,
            scroll_factor = 0.7
        }
    },

    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        vrr = 0,
        mouse_move_enables_dpms = true,
        key_press_enables_dpms = true,
        animate_manual_resizes = false,
        animate_mouse_windowdragging = false,
        enable_swallow = false,
        swallow_regex = "(foot|kitty|allacritty|Alacritty)",
        on_focus_under_fullscreen = 2,
        allow_session_lock_restore = true,
        session_lock_xray = true,
        initial_workspace_tracking = false,
        focus_on_activate = true
    },

    binds = {
        scroll_event_delay = 0,
        hide_special_on_workspace_change = true
    },

    cursor = {
        zoom_factor = 1,
        zoom_rigid = false,
        zoom_disable_aa = true,
        hotspot_padding = 1
    },

    xwayland = {
        force_zero_scaling = true
    }
})
HYPR_GENERAL

    # === hyprland/colors.lua ===
    cat > "$HOME_DIR/.config/hypr/hyprland/colors.lua" << 'HYPR_COLORS'
hl.config({
    general = {
        col = {
            active_border   = "rgba(4b454b77)",
            inactive_border = "rgba(1d1b1c33)",
        },
    },
    misc = {
        background_color = "rgba(141314FF)",
    },
})

hl.window_rule({
    match        = { pin = 1 },
    border_color = "rgba(d4c0d7AA) rgba(d4c0d777)",
})
HYPR_COLORS

    # === custom/general.lua ===
    cat > "$HOME_DIR/.config/hypr/custom/general.lua" << 'CUSTOM_GENERAL'
hl.config({ general = { gaps_in = 0, gaps_out = 0, border_size = 0 } })
CUSTOM_GENERAL

    # === custom/keybinds.lua ===
    cat > "$HOME_DIR/.config/hypr/custom/keybinds.lua" << 'CUSTOM_KEYBINDS'
hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"})
hl.bind("SUPER + I", hl.dsp.exec_cmd("qs -c end4-pC ipc call settings toggle"), {description = "App: Quickshell Settings"})
hl.bind("SUPER + SHIFT + I", hl.dsp.exec_cmd("systemsettings"), {description = "App: System Settings"})
hl.bind("SUPER + SHIFT + Q", hl.dsp.window.close(), {description = "Window: Close"})
hl.bind("SUPER + Backspace", hl.dsp.window.move({workspace = "special:special", follow = false}), {description = "Window: Minimize"})
hl.bind("SUPER + SHIFT + Backspace", hl.dsp.workspace.toggle_special("special"), {description = "Window: Restore minimized"})
CUSTOM_KEYBINDS

    print_info "Dotfiles Hyprland configurados!"
}

# ============================================================
# PASSO 6: Copiar configurações diversas
# ============================================================
setup_configs() {
    print_step 6 "Configurando dotfiles diversos"

    # === Kitty ===
    mkdir -p "$HOME_DIR/.config/kitty"
    cat > "$HOME_DIR/.config/kitty/kitty.conf" << 'KITTY_CONF'
# Theming
include ~/.local/state/quickshell/user/generated/terminal/kitty-theme.conf

# Font
font_family      JetBrains Mono Nerd Font
font_size 11.0

# Cursor
cursor_shape beam
cursor_trail 1

# Glassmorphism - Transparência
background_opacity 0.85
dynamic_background_opacity yes

# Padding clean
window_margin_width 15
single_window_margin_width -1

# Sem confirmação de fechamento
confirm_os_window_close 0

# Shell fish
shell fish

# Copy
map ctrl+c    copy_or_interrupt

# Search
map ctrl+f   launch --location=hsplit --allow-remote-control kitty +kitten search.py @active-kitty-window-id
map kitty_mod+f   launch --location=hsplit --allow-remote-control kitty +kitten search.py @active-kitty-window-id

# Scroll & Zoom
map page_up    scroll_page_up
map page_down    scroll_page_down

map ctrl+plus  change_font_size all +1
map ctrl+equal  change_font_size all +1
map ctrl+kp_add  change_font_size all +1
map ctrl+minus       change_font_size all -1
map ctrl+underscore       change_font_size all -1
map ctrl+kp_subtract       change_font_size all -1
map ctrl+0 change_font_size all 0
map ctrl+kp_0 change_font_size all 0
KITTY_CONF

    # === Fontconfig ===
    mkdir -p "$HOME_DIR/.config/fontconfig"
    cat > "$HOME_DIR/.config/fontconfig/fonts.conf" << 'FONTCOFF'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<fontconfig>
    <match target="font">
        <edit name="rgba" mode="assign">
            <const>rgb</const>
        </edit>
        <edit name="hinting" mode="assign">
            <bool>true</bool>
        </edit>
        <edit name="hintstyle" mode="assign">
            <const>hintslight</const>
        </edit>
        <edit name="antialias" mode="assign">
            <bool>true</bool>
        </edit>
    </match>
</fontconfig>
FONTCOFF

    # === kdeglobals (botões) ===
    mkdir -p "$HOME_DIR/.config"
    cat > "$HOME_DIR/.config/kdeglobals" << 'KDEGLOBALS'
[General]
XftAntialias=true
XftHintStyle=hintslight
XftHinting=true
XftSubPixelOrder=rgb

[KDE]
widgetStyle=Breeze

[Theme]
name=breeze-dark
port=false

[KWin]
BorderlessMaximizedWindows=true

[Window decorations]
CloseOnDoubleClickOnMenu=Disable
BorderlessMaximizedWindows=true
KDEGLOBALS

    print_info "Configurações diversas copiadas!"
}

# ============================================================
# PASSO 7: Configurar Flatpak
# ============================================================
setup_flatpak() {
    print_step 7 "Configurando Flatpak"

    if ! command -v flatpak &>/dev/null; then
        print_info "Instalando flatpak..."
        sudo pacman -S --needed --noconfirm flatpak
    fi

    print_info "Adicionando Flathub..."
    flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

    print_info "Flatpak configurado!"
}

# ============================================================
# PASSO 8: Habilitar serviços
# ============================================================
setup_services() {
    print_step 8 "Habilitando serviços"

    local SERVICES=(
        sddm.service
        bluetooth.service
        NetworkManager.service
    )

    for service in "${SERVICES[@]}"; do
        print_info "Habilitando $service..."
        sudo systemctl enable "$service" 2>/dev/null || print_warn "$service não encontrado"
    done

    print_info "Serviços habilitados!"
}

# ============================================================
# PASSO 9: Aplicar customizações
# ============================================================
setup_customizations() {
    print_step 9 "Aplicando customizações"

    # XDG Desktop Dir
    mkdir -p "$HOME_DIR/Desktop"
    if [ -f "$HOME_DIR/.config/user-dirs.dirs" ]; then
        sed -i 's/^XDG_DESKTOP_DIR=.*/XDG_DESKTOP_DIR="$HOME\/Desktop"/' "$HOME_DIR/.config/user-dirs.dirs"
    else
        echo 'XDG_DESKTOP_DIR="$HOME/Desktop"' > "$HOME_DIR/.config/user-dirs.dirs"
    fi

    # Desktop entry para Configurações
    mkdir -p "$HOME_DIR/.local/share/applications"
    cat > "$HOME_DIR/.local/share/applications/org.gnome.Settings.desktop" << 'SETTINGS_DESKTOP'
[Desktop Entry]
Type=Application
Name=Configurações
Name[pt_BR]=Configurações
Comment=System settings
GenericName=Settings
Icon=systemsettings
Exec=systemsettings
Terminal=false
Categories=System;Qt;
MimeType=
X-GNOME-Autostart-enabled=false
SETTINGS_DESKTOP

    print_info "Customizações aplicadas!"
}

# ============================================================
# PASSO 10: Copiar dotfiles do Quickshell
# ============================================================
setup_quickshell() {
    print_step 10 "Configurando Quickshell"

    if [ -d "$BACKUP_DIR/quickshell" ]; then
        print_info "Restaurando dotfiles do Quickshell..."
        mkdir -p "$HOME_DIR/.config/quickshell"
        cp -a "$BACKUP_DIR/quickshell/"* "$HOME_DIR/.config/quickshell/"
        print_info "Quickshell configurado!"
    else
        print_warn "Diretório de backup do Quickshell não encontrado em $BACKUP_DIR/quickshell"
        print_warn "Copie manualmente ~/.config/quickshell/end4-pC/ após a instalação"
    fi
}

# ============================================================
# FUNÇÃO PRINCIPAL
# ============================================================
main() {
    print_header

    echo -e "${YELLOW}Este script vai instalar e configurar:${NC}"
    echo "  • ~236 pacotes do sistema"
    echo "  • Pacotes AUR (brave, pamac, opencode)"
    echo "  • SDDM com tema catppuccin-mocha-teal"
    echo "  • Hyprland com quickshell end4-pC"
    echo "  • Dotfiles personalizados"
    echo "  • Flatpak + Flathub"
    echo "  • Serviços do sistema"
    echo ""

    confirm

    install_pacman_packages
    install_yay
    install_aur_packages
    setup_sddm
    setup_hyprland
    setup_configs
    setup_flatpak
    setup_services
    setup_customizations
    setup_quickshell

    echo ""
    echo -e "${GREEN}╔══════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║   Instalação concluída com sucesso!         ║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${CYAN}Próximos passos:${NC}"
    echo "  1. Reinicie o sistema: sudo reboot"
    echo "  2. No SDDM, selecione Hyprland"
    echo "  3. Para customizar o SDDM, rode: ~/Desktop/customizar-sddm.sh"
    echo "  4. Copie ~/.config/quickshell/end4-pC/ se necessário"
    echo ""
    echo -e "${YELLOW}NOTA: Se algo não funcionar, os backups estão em:${NC}"
    echo "  ~/rice-backups/"
}

# Executar
main "$@"
