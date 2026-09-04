#!/bin/bash
# Corrigir SDDM - restaurar configs corretas

THEME="/usr/share/sddm/themes/catppuccin-mocha-teal"

echo "Restaurando theme.conf do tema..."
sudo tee "$THEME/theme.conf" > /dev/null << 'EOF'
[General]
Font="Inter"
FontSize=10
ClockEnabled="true"
CustomBackground="true"
LoginBackground="true"
DimBackgroundImage="0.3"
Background="backgrounds/wall.png"
UserIcon="false"
EOF

echo "Restaurando /etc/sddm.conf.d/theme.conf..."
sudo tee /etc/sddm.conf.d/theme.conf > /dev/null << 'EOF'
[General]
DisplayServer=wayland

[Theme]
Current=catppuccin-mocha-teal
EOF

echo "Pronto!"
echo ""
echo "Para aplicar, reinicie o SDDM:"
echo "  sudo systemctl restart sddm"
echo ""
read -p "Reiniciar agora? (s/N): " choice
if [ "$choice" = "s" ] || [ "$choice" = "S" ]; then
    sudo systemctl restart sddm
fi
