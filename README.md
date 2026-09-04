# Customização CachyOS + Hyprland

Configuração personalizada do CachyOS com Hyprland, Quickshell end4-pC e tema Material You.

## O que está incluído

| Arquivo | Descrição |
|---|---|
| `installar-sistema.sh` | Script de instalação completa pós-formatação |
| `customizar-sddm.sh` | Customiza o SDDM com cores Material You |
| `restaurar-sddm.sh` | Restaura o SDDM do backup |
| `corrigir-sddm.sh` | Corrige configurações do SDDM |
| `limpar-sistema.sh` | Limpa cache e arquivos desnecessários |
| `POS-INSTALACAO.md` | Guia pós-instalação |

## Como usar

### Após formatação
```bash
chmod +x installar-sistema.sh
./installar-sistema.sh
```

### Customizar SDDM
```bash
./customizar-sddm.sh
```

### Restaurar SDDM
```bash
./restaurar-sddm.sh
```

## Stack

- **OS:** CachyOS (Arch Linux)
- **Compositor:** Hyprland
- **Shell:** Quickshell end4-pC
- **Tema SDDM:** catppuccin-mocha-teal (Material You)
- **Terminal:** Kitty
- **Navegador:** Brave
- **Áudio:** PipeWire
- **Bluetooth:** BlueZ + BlueDevil
- **Rede:** NetworkManager

## Hardware

- Lenovo IdeaPad 320-15IKB
- Intel i5-8250U
- NVIDIA MX150 + Intel UHD 620
- 19.43 GiB RAM
- 447 GiB btrfs
