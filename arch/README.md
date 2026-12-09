# Script de Instalação Automática - Arch Linux / Derivados

[![Arch Linux](https://img.shields.io/badge/Arch%20Linux-Rolling-1793D1?style=flat&logo=arch-linux)](https://archlinux.org/)
[![Manjaro](https://img.shields.io/badge/Manjaro%20%7C%20EndeavourOS-Supported-35BF5C?style=flat)](https://manjaro.org/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](../LICENSE)
[![Version](https://img.shields.io/badge/Version-1.3--stable-green.svg)](https://github.com/xJCPMSx/linux-install-scripts)

## 🌍 Languages / Idiomas

- [🇺🇸 English](README-EN.md)
- [🇧🇷 Português](README.md) *(Atual)*

## 📋 Descrição

Script automatizado para configuração de ambientes completos em Arch Linux e derivados via `pacman`, Flatpak, `pipx`, `npm` e Go, compartilhando perfis CLI, modo `--dry-run`, backup automático e resumo estruturado via [lib/common.sh](../lib/common.sh).

## ✅ Distribuições Suportadas

- **Arch Linux** (Rolling)
- **Manjaro Linux**
- **EndeavourOS**
- **CachyOS**

## 🎯 Programas Instalados

### 🤖 **Ferramentas de IA**
- **Antigravity** - CLI oficial de IA do Google (script oficial `agy`)
- **Claude Code** - CLI oficial da Anthropic via npm (`@anthropic-ai/claude-code`)
- **OpenCode** - CLI de IA open-source via npm (`opencode-ai`)
- **Gemini CLI** - CLI oficial do Google Gemini via npm (`@google/gemini-cli`)
- **Ollama** - Execução local de LLMs (opcional, `INSTALL_OLLAMA=false` por padrão)

### 🔧 **Ferramentas de Desenvolvimento & Terminal**
- **Compiladores:** `base-devel`, `gcc`, `cmake`, `ninja`, `meson`, `git`
- **Dependências de desenvolvimento:** `glib2`, `libgusb`, `gobject-introspection`, `cairo`, `openssl`, `gtk-doc`
- **Linguagens:** Java (`jdk21-openjdk` com fallback para `jdk-openjdk`), Node.js, npm, Python, `python-pip`, `python-pipx`, **uv**
- **Containers:** Docker (`docker`, `docker-compose`, `docker-buildx`), serviço habilitado e usuário no grupo `docker`
- **Produtividade CLI:** **GitHub CLI (`github-cli`)**, **CLI Moderna** (`ripgrep`, `fd`, `fzf`, `bat`, `btop`, `jq`, `tmux`), **lazygit & lazydocker** (Pacman com fallback Go), **Zsh + Starship** (opcional), Fastfetch
- **Editores:** VSCode (Flatpak)

### 🌐 **Navegadores**
- **Google Chrome** - Flatpak (`com.google.Chrome`)
- **Brave Browser** - Flatpak (`com.brave.Browser`)
- **Mozilla Firefox** - Pacman (`firefox`)

### 🎮 **Jogos, Multimídia & Utilitários**
- **Steam, Heroic Games Launcher, osu!** - Flatpak (Flathub)
- **Lutris** - Pacman (com fallback para Flatpak)
- **ProtonUp-Qt** - Gerenciador GE-Proton / Wine-GE (Flatpak)
- **MangoHud & GameMode** - Pacman (`mangohud`, `gamemode`)
- **Spotify, OBS Studio (opcional), Discord (opcional), AnyDesk** - Flatpak
- **yt-dlp & WireGuard** - Pacman (`yt-dlp`, `wireguard-tools`)

### 🔒 **Segurança & OSINT**
- **Pacman:** Nmap, Wireshark (`wireshark-qt`, usuário adicionado ao grupo `wireshark`), John the Ripper, Hydra, Aircrack-ng, Hashcat, Tor + Proxychains (`tor`, `proxychains-ng`), ExifTool (`perl-image-exiftool`)
- **Go (`~/.local/bin`):** Gobuster, ffuf, Subfinder, Nuclei
- **pipx (`~/.local/bin`):** SQLMap, Sherlock, GHunt, Maigret, Holehe

### ⚙️ **Otimizações de Sistema**
- **TRIM automático** (`fstrim.timer`)
- **Swap com zram (`zstd`)** via `zram-generator` (`/etc/systemd/zram-generator.conf`) e `sysctl` idempotente em `/etc/sysctl.d/90-linux-install-scripts-swap.conf`
- **Firewall opcional (`CONFIGURE_FIREWALL`)** via `ufw`

## 🚀 Como Usar

### **🎯 Instalação Automática (Recomendado):**
```bash
git clone https://github.com/xJCPMSx/linux-install-scripts.git
cd linux-install-scripts

./auto-install.sh
./auto-install.sh --profile dev-ai --dry-run
./auto-install.sh --update
./auto-install.sh --doctor --fix
```

### **🖥️ Interface Gráfica:**
```bash
./gui-install.sh
```

### **📋 Instalação Manual:**
```bash
cd arch
chmod +x install-programs-arch.sh
./install-programs-arch.sh

# Opções úteis
./install-programs-arch.sh --dry-run
./install-programs-arch.sh --profile dev-ai
./install-programs-arch.sh --help
```

### **🗑️ Desinstalação:**
```bash
cd ..
./uninstall.sh
./uninstall.sh --only osint,gaming
```

## 📋 Pré-requisitos

- **Sistema:** Arch Linux, Manjaro, EndeavourOS ou CachyOS (`pacman`)
- **Permissões:** Acesso `sudo`
- **Conexão:** Internet estável

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](../LICENSE) para mais detalhes.
