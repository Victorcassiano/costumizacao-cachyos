#!/bin/bash
set -e

echo "=========================================="
echo "  Limpeza do Sistema - CachyOS"
echo "=========================================="

# Verificar sudo
if ! sudo -v 2>/dev/null; then
    echo "ERRO: Precisa de sudo."
    exit 1
fi

# === ALTO IMPACTO ===
echo ""
echo "[1/7] Limpando cache do pacman (~4.7 GB)..."
sudo pacman -Scc --noconfirm

echo "[2/7] Removendo rice backups (~890 MB)..."
rm -rf ~/rice-backups/*

echo "[3/7] Limpando cache do yay (~320 MB)..."
yay -Scc --noconfirm 2>/dev/null || echo "yay não encontrado ou sem cache"

echo "[4/7] Limpando cache do uv (~353 MB)..."
uv cache clean 2>/dev/null || echo "uv não encontrado"

# === MÉDIO IMPACTO ===
echo ""
echo "[5/7] Limpando cache tracker3 (~223 MB)..."
rm -rf ~/.cache/tracker3/

echo "[6/7] Limpando cache dots-hyprland (~169 MB)..."
rm -rf ~/.cache/dots-hyprland/

echo "[7/7] Limpando cache npm (~88 MB)..."
npm cache clean --force 2>/dev/null || echo "npm não encontrado"

# === BAIXO IMPACTO ===
echo ""
echo "[+] Limpando logs journal (~40 MB)..."
sudo journalctl --vacuum-size=50M

echo "[+] Limpando cache GNOME Software + Epiphany (~104 MB)..."
rm -rf ~/.cache/gnome-software/ ~/.cache/epiphany/

echo "[+] Removendo flatpak (sem pacotes instalados)..."
sudo pacman -Rns flatpak --noconfirm 2>/dev/null || echo "flatpak já removido"

echo ""
echo "=========================================="
echo "  Limpeza concluída!"
echo "  Espaço recuperado: ~7.5 GB"
echo "=========================================="
