# Guia Pós-Instalação

Após rodar `~/Desktop/installar-sistema.sh`, siga estes passos:

---

## 1. Reiniciar o sistema
```bash
sudo reboot
```

## 2. Login no SDDM
- Na tela de login, selecione **Hyprland** no seletor de sessão
- Faça login com seu usuário

## 3. Copiar dotfiles do Quickshell
Se o script não restaurou automaticamente:
```bash
# Copie do backup anterior (se disponível)
cp -a ~/Desktop/dotfiles-backup/quickshell/end4-pC ~/.config/quickshell/

# Ou copie de outro PC/pendrive
# cp -a /mnt/pendrive/quickshell/end4-pC ~/.config/quickshell/
```

## 4. Reiniciar o Quickshell
```bash
pkill quickshell && qs -c end4-pC &
```

## 5. Customizar o SDDM
Rode o script de customização do tema:
```bash
~/Desktop/customizar-sddm.sh
```
Depois reinicie o SDDM:
```bash
sudo systemctl restart sddm
```

## 6. Habilitar linger (para serviços do usuário)
```bash
sudo loginctl enable-linger $(whoami)
```

## 7. Configurar Flatpak apps
Se quiser Spotify, VS Code etc:
```bash
flatpak install flathub com.spotify.Client
flatpak install flathub com.visualstudio.code
```

## 8. Sincronizar desktop entries do Flatpak
```bash
~/.local/bin/flatpak-desktop-sync.sh
```

## 9. Verificar se tudo funciona
- [ ] SDDM inicia com tema customizado
- [ ] Hyprland carrega com quickshell
- [ ] Relógio aparece no painel
- [ ] WiFi funciona (NetworkManager)
- [ ] Bluetooth funciona (bluedevil)
- [ ] Áudio funciona (pipewire)
- [ ] Screenshots funcionam (grim + slurp)
- [ ] Clipboard funciona (cliphist)
- [ ] Terminal abre (kitty)
- [ ] Navegador abre (brave)

## 10. Restaurar wallpapers e imagens
Copie suas imagens de volta:
```bash
cp -a ~/Desktop/dotfiles-backup/Pictures ~/Pictures 2>/dev/null
```

## Troubleshooting

### Quickshell não inicia
```bash
# Verificar erros
qs -c end4-pC 2>&1

# Reiniciar
killall qs quickshell && qs -c end4-pC &
```

### SDDM não mostra tema customizado
```bash
# Verificar config
cat /etc/sddm.conf.d/theme.conf

# Reiniciar SDDM
sudo systemctl restart sddm
```

### SDDM mostra duas telas de login (duplo login)
O script já configura `DisplayServer=x11` para evitar este problema. Se ainda ocorrer:
```bash
# Verificar se DisplayServer=x11
cat /etc/sddm.conf.d/theme.conf

# Se estiver como wayland, corrija:
sudo sed -i 's/DisplayServer=wayland/DisplayServer=x11/' /etc/sddm.conf.d/theme.conf
sudo systemctl restart sddm
```

### Ícones não aparecem no launcher
```bash
# Rebuild do cache de ícones
gtk-update-icon-cache -f ~/.local/share/icons/hicolor/
```

### Apps Flatpak não aparecem no launcher
```bash
# Sincronizar desktop entries
~/.local/bin/flatpak-desktop-sync.sh
```

---

**Backup importante:** Antes de formatar novamente, salve:
- `~/.config/hypr/`
- `~/.config/quickshell/end4-pC/`
- `~/.config/kitty/`
- `~/.config/fontconfig/`
- `~/.config/kdeglobals`
- `~/.local/share/applications/`
- `~/.local/bin/flatpak-desktop-sync.sh`
- `/usr/share/sddm/themes/catppuccin-mocha-teal/`
- `/etc/sddm.conf.d/theme.conf`
- `~/Desktop/installar-sistema.sh`
- `~/Desktop/customizar-sddm.sh`
- `~/Desktop/restaurar-sddm.sh`
