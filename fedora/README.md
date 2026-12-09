# Script de Instalação Automática - Fedora / RHEL

[![Fedora](https://img.shields.io/badge/Fedora-40%2B-294172?style=flat&logo=fedora)](https://fedoraproject.org/)
[![RHEL](https://img.shields.io/badge/RHEL%20%7C%20Rocky%20%7C%20Alma-Supported-EE0000?style=flat)](https://www.redhat.com/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](../LICENSE)
[![Version](https://img.shields.io/badge/Version-1.3--stable-green.svg)](https://github.com/xJCPMSx/linux-install-scripts)

## 🌍 Languages / Idiomas

- [🇺🇸 English](README-EN.md)
- [🇧🇷 Português](README.md) *(Atual)*

## 📋 Descrição

Script automatizado para configuração de ambientes completos em sistemas baseados em Fedora/RHEL/CentOS via `dnf`, Flatpak, `pipx`, `npm` e Go, compartilhando perfis CLI, modo `--dry-run`, backup automático e resumo estruturado via [lib/common.sh](../lib/common.sh).

## ✅ Distribuições Suportadas

- **Fedora Workstation / Server:** 40+
- **RHEL / CentOS Stream / Rocky Linux / AlmaLinux**

## 🎯 Programas Instalados

### 🤖 **Ferramentas de IA**
- **Antigravity** - CLI oficial de IA do Google (script oficial `agy`)
- **Claude Code** - CLI oficial da Anthropic via npm (`@anthropic-ai/claude-code`)
- **OpenCode** - CLI de IA open-source via npm (`opencode-ai`)
- **Gemini CLI** - CLI oficial do Google Gemini via npm (`@google/gemini-cli`)
- **Ollama** - Execução local de LLMs (opcional, `INSTALL_OLLAMA=false` por padrão)

### 🔧 **Ferramentas de Desenvolvimento & Terminal**
- **Compiladores:** `gcc`, `gcc-c++`, `make`, `cmake`, `ninja-build`, `meson`, `git`
- **Dependências de desenvolvimento:** `glib2-devel`, `libgusb-devel`, `gobject-introspection-devel`, `cairo-devel`, `openssl-devel`, `libgudev-devel`, `gtk-doc`
- **Linguagens:** Java (`java-21-openjdk` com fallback para `java-17-openjdk`), Node.js, npm, Python3, `pip`, **uv**
- **Containers:** Docker CE (`docker-ce`, `docker-compose-plugin`, com fallback `moby-engine`), usuário adicionado ao grupo `docker`
- **Produtividade CLI:** **GitHub CLI (`gh`)**, **CLI Moderna** (`ripgrep`, `fd-find`, `fzf`, `bat`, `btop`, `jq`, `tmux`), **lazygit & lazydocker** (via Go), **Zsh + Starship** (opcional), Fastfetch
- **Editores:** VSCode (Flatpak)

### 🌐 **Navegadores**
- **Google Chrome** - Flatpak (`com.google.Chrome`)
- **Brave Browser** - Flatpak (`com.brave.Browser`)
- **Mozilla Firefox** - DNF (`firefox`)

### 🎮 **Jogos, Multimídia & Utilitários**
- **Steam, Lutris, Heroic Games Launcher, osu!** - Flatpak (Flathub)
- **ProtonUp-Qt** - Gerenciador GE-Proton / Wine-GE (Flatpak)
- **MangoHud & GameMode** - DNF (`mangohud`, `gamemode`)
- **Spotify, OBS Studio (opcional), Discord (opcional), AnyDesk** - Flatpak
- **yt-dlp & WireGuard** - DNF (`yt-dlp`, `wireguard-tools`)

### 🔒 **Segurança & OSINT**
- **DNF:** Nmap, Wireshark (usuário adicionado ao grupo `wireshark`), John the Ripper, Hydra, Aircrack-ng, Hashcat, Tor + Proxychains (`tor`, `proxychains-ng`), ExifTool (`perl-Image-ExifTool`)
- **Go (`~/.local/bin`):** Gobuster, ffuf, Subfinder, Nuclei
- **pipx (`~/.local/bin`):** SQLMap, Sherlock, GHunt, Maigret, Holehe

### ⚙️ **Otimizações de Sistema**
- **TRIM automático** (`fstrim.timer`)
- **Swap com zram (`zstd`)** via `zram-generator` (`/etc/systemd/zram-generator.conf`) e `sysctl` idempotente em `/etc/sysctl.d/90-linux-install-scripts-swap.conf`
- **Firewall opcional (`CONFIGURE_FIREWALL`)** via `firewalld`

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
cd fedora
chmod +x install-programs-fedora.sh
./install-programs-fedora.sh

# Opções úteis
./install-programs-fedora.sh --dry-run
./install-programs-fedora.sh --profile dev-ai
./install-programs-fedora.sh --help
```

### **🗑️ Desinstalação:**
```bash
cd ..
./uninstall.sh
./uninstall.sh --only osint,gaming
```

## 📋 Pré-requisitos

- **Sistema:** Fedora 40+ ou derivado com `dnf`
- **Permissões:** Acesso `sudo`
- **Conexão:** Internet estável

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](../LICENSE) para mais detalhes.
