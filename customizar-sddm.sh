#!/bin/bash
set -e

# Detectar home real do usuario (mesmo com sudo)
REAL_HOME=$(getent passwd ${SUDO_USER:-$USER} | cut -d: -f6)

THEME_DIR="/usr/share/sddm/themes/catppuccin-mocha-teal"
BACKUP_DIR="$REAL_HOME/rice-backups/sddm-backup-$(date +%Y%m%d-%H%M%S)"
ORIG_BACKUP="$REAL_HOME/rice-backups/sddm-backup-20260902-001428/theme"

echo "=========================================="
echo "  Customizar SDDM - Material You Theme"
echo "=========================================="
echo "Home detectado: $REAL_HOME"

# Verificar sudo
if ! sudo -v 2>/dev/null; then
    echo "ERRO: Precisa de sudo."
    exit 1
fi

# Verificar se existe backup original
if [ ! -d "$ORIG_BACKUP" ]; then
    echo "ERRO: Backup original não encontrado em $ORIG_BACKUP"
    echo "Listando backups disponíveis:"
    ls -la "$REAL_HOME/rice-backups/" 2>/dev/null || echo "Nenhum backup encontrado"
    exit 1
fi

# === PASSO 1: Restaurar originais ===
echo "[1/4] Restaurando arquivos originais..."
sudo cp -a "$ORIG_BACKUP"/* "$THEME_DIR/"
echo "Originais restaurados!"

# === PASSO 2: Backup do estado atual ===
echo "[2/4] Criando backup do estado atual..."
sudo mkdir -p "$BACKUP_DIR"
sudo cp -a "$THEME_DIR" "$BACKUP_DIR/theme"
sudo cp /etc/sddm.conf.d/theme.conf "$BACKUP_DIR/theme.conf" 2>/dev/null || true
echo "Backup salvo em $BACKUP_DIR"

# === PASSO 3: Trocar cores via sed ===
echo "[3/4] Aplicando cores Material You..."

# Cores:
# Catppuccin          -> Material You
# #1E1E2E (Base)      -> #141314 (Background)
# #181825 (Mantle)    -> #1d1b1c (Surface Container Low)
# #313244 (Surface0)  -> #211f20 (Surface Container)
# #45475A (Surface1)  -> #2b292b (Surface Container High)
# #585B70 (Surface2)  -> #363436 (Surface Container Highest)
# #6C7086 (Overlay0)  -> #4e4351 (Primary Container)
# #A6ADC8 (Subtext0)  -> #4e4351 (Primary Container)
# #CDD6F4 (Text)      -> #e7e1e3 (On Background)
# #94E2D5 (Teal)      -> #d1c2d2 (Primary)
# #11111B (Crust)     -> #372d3a (On Primary) / #e7e1e3 (icons)
# #F38BA8 (Red)       -> #504255 (Tertiary Container)
# #F5E0DC (Rosewater) -> #d4c0d7 (Tertiary)

# Main.qml - fundo
sudo sed -i 's/#1E1E2E/#141314/g' "$THEME_DIR/Main.qml"

# Clock.qml - cor do texto
sudo sed -i 's/#CDD6F4/#e7e1e3/g' "$THEME_DIR/Components/Clock.qml"

# UserField.qml
sudo sed -i 's/#CDD6F4/#e7e1e3/g' "$THEME_DIR/Components/UserField.qml"
sudo sed -i 's/#313244/#211f20/g' "$THEME_DIR/Components/UserField.qml"
sudo sed -i 's/#45475A/#2b292b/g' "$THEME_DIR/Components/UserField.qml"
sudo sed -i 's/#6C7086/#4e4351/g' "$THEME_DIR/Components/UserField.qml"

# PasswordField.qml
sudo sed -i 's/#CDD6F4/#e7e1e3/g' "$THEME_DIR/Components/PasswordField.qml"
sudo sed -i 's/#313244/#211f20/g' "$THEME_DIR/Components/PasswordField.qml"
sudo sed -i 's/#45475A/#2b292b/g' "$THEME_DIR/Components/PasswordField.qml"
sudo sed -i 's/#6C7086/#4e4351/g' "$THEME_DIR/Components/PasswordField.qml"

# LoginPanel.qml
sudo sed -i 's/#181825/#1d1b1c/g' "$THEME_DIR/Components/LoginPanel.qml"
sudo sed -i 's/#94E2D5/#d1c2d2/g' "$THEME_DIR/Components/LoginPanel.qml"
sudo sed -i 's/#11111B/#372d3a/g' "$THEME_DIR/Components/LoginPanel.qml"
sudo sed -i 's/#A6ADC8/#4e4351/g' "$THEME_DIR/Components/LoginPanel.qml"

# SessionPanel.qml
sudo sed -i 's/#CDD6F4/#e7e1e3/g' "$THEME_DIR/Components/SessionPanel.qml"
sudo sed -i 's/#313244/#211f20/g' "$THEME_DIR/Components/SessionPanel.qml"
sudo sed -i 's/#45475A/#2b292b/g' "$THEME_DIR/Components/SessionPanel.qml"
sudo sed -i 's/#585B70/#363436/g' "$THEME_DIR/Components/SessionPanel.qml"

# PowerButton.qml
sudo sed -i 's/#F38BA8/#504255/g' "$THEME_DIR/Components/PowerButton.qml"
sudo sed -i 's/#F5E0DC/#d4c0d7/g' "$THEME_DIR/Components/PowerButton.qml"
sudo sed -i 's/#11111B/#e7e1e3/g' "$THEME_DIR/Components/PowerButton.qml"

# RebootButton.qml
sudo sed -i 's/#F38BA8/#504255/g' "$THEME_DIR/Components/RebootButton.qml"
sudo sed -i 's/#F5E0DC/#d4c0d7/g' "$THEME_DIR/Components/RebootButton.qml"
sudo sed -i 's/#11111B/#e7e1e3/g' "$THEME_DIR/Components/RebootButton.qml"

# SleepButton.qml
sudo sed -i 's/#F38BA8/#504255/g' "$THEME_DIR/Components/SleepButton.qml"
sudo sed -i 's/#F5E0DC/#d4c0d7/g' "$THEME_DIR/Components/SleepButton.qml"
sudo sed -i 's/#11111B/#e7e1e3/g' "$THEME_DIR/Components/SleepButton.qml"

# === PASSO 4: Configurações finais ===
echo "[4/4] Aplicando configurações finais..."

# theme.conf - fonte, layout, wallpaper
sudo tee "$THEME_DIR/theme.conf" > /dev/null << 'THEMECONF'
[General]
Font="Inter"
FontSize=10
ClockEnabled="true"
CustomBackground="true"
LoginBackground="true"
DimBackgroundImage="0.3"
Background="backgrounds/wall.png"
UserIcon="false"

# Uncomment this option to show the last letter of the password
# for the number of milliseconds specified
# PasswordShowLastLetter=1000
THEMECONF

# Copiar wallpaper do Hyprland
WALLPAPER="$REAL_HOME/.config/quickshell/end4-pC/assets/images/default_wallpaper.png"
if [ -f "$WALLPAPER" ]; then
    sudo cp "$WALLPAPER" "$THEME_DIR/backgrounds/wall.png"
    echo "Wallpaper copiado!"
else
    echo "AVISO: Wallpaper não encontrado, mantendo o atual."
fi

echo ""
echo "=========================================="
echo "  PRONTO! Reinicie o SDDM:"
echo "  sudo systemctl restart sddm"
echo ""
echo "  Para reverter:"
echo "  sudo cp -a $BACKUP_DIR/theme/* $THEME_DIR/"
echo "  sudo cp $BACKUP_DIR/theme.conf /etc/sddm.conf.d/theme.conf"
echo "  sudo systemctl restart sddm"
echo "=========================================="
