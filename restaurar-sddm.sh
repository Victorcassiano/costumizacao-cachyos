#!/bin/bash
# Restaurar SDDM do backup
BACKUP="$HOME/rice-backups/sddm-backup-20260904-144353"
THEME="/usr/share/sddm/themes/catppuccin-mocha-teal"

echo "Restaurando SDDM do backup..."
sudo cp -a "$BACKUP"/* "$THEME/"
echo "Tema restaurado!"

echo ""
echo "Para aplicar, reinicie o SDDM:"
echo "  sudo systemctl restart sddm"
echo ""
read -p "Reiniciar agora? (s/N): " choice
if [ "$choice" = "s" ] || [ "$choice" = "S" ]; then
    sudo systemctl restart sddm
fi
