# Automatic Installation Script - Arch Linux / Derivatives

[![Arch Linux](https://img.shields.io/badge/Arch%20Linux-Rolling-1793D1?style=flat&logo=arch-linux)](https://archlinux.org/)
[![Manjaro](https://img.shields.io/badge/Manjaro%20%7C%20EndeavourOS-Supported-35BF5C?style=flat)](https://manjaro.org/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](../LICENSE)
[![Version](https://img.shields.io/badge/Version-1.3--stable-green.svg)](https://github.com/xJCPMSx/linux-install-scripts)

## 🌍 Languages / Idiomas

- [🇺🇸 English](README-EN.md) *(Current)*
- [🇧🇷 Português](README.md)

## 📋 Description

Automated script for setting up complete environments on Arch Linux and derivatives via `pacman`, Flatpak, `pipx`, `npm`, and Go, sharing CLI profiles, `--dry-run` mode, automatic backups, and structured summaries via [lib/common.sh](../lib/common.sh).

## ✅ Supported Distributions

- **Arch Linux** (Rolling)
- **Manjaro Linux**
- **EndeavourOS**
- **CachyOS**

## 🎯 Installed Programs

### 🤖 **AI Tools**
- **Antigravity** - Official Google AI CLI (official `agy` script)
- **Claude Code** - Official Anthropic CLI via npm (`@anthropic-ai/claude-code`)
- **OpenCode** - Open-source AI CLI via npm (`opencode-ai`)
- **Gemini CLI** - Official Google Gemini CLI via npm (`@google/gemini-cli`)
- **Ollama** - Local LLM runner (optional, `INSTALL_OLLAMA=false` by default)

### 🔧 **Development & Terminal Tools**
- **Compilers:** `base-devel`, `gcc`, `cmake`, `ninja`, `meson`, `git`
- **Development dependencies:** `glib2`, `libgusb`, `gobject-introspection`, `cairo`, `openssl`, `gtk-doc`
- **Languages:** Java (`jdk21-openjdk` with fallback to `jdk-openjdk`), Node.js, npm, Python, `python-pip`, `python-pipx`, **uv**
- **Containers:** Docker (`docker`, `docker-compose`, `docker-buildx`), service enabled and user added to `docker` group
- **CLI Productivity:** **GitHub CLI (`github-cli`)**, **Modern CLI** (`ripgrep`, `fd`, `fzf`, `bat`, `btop`, `jq`, `tmux`), **lazygit & lazydocker** (Pacman with Go fallback), **Zsh + Starship** (optional), Fastfetch
- **Editors:** VSCode (Flatpak)

### 🌐 **Browsers**
- **Google Chrome** - Flatpak (`com.google.Chrome`)
- **Brave Browser** - Flatpak (`com.brave.Browser`)
- **Mozilla Firefox** - Pacman (`firefox`)

### 🎮 **Gaming, Multimedia & Utilities**
- **Steam, Heroic Games Launcher, osu!** - Flatpak (Flathub)
- **Lutris** - Pacman (with Flatpak fallback)
- **ProtonUp-Qt** - GE-Proton / Wine-GE manager (Flatpak)
- **MangoHud & GameMode** - Pacman (`mangohud`, `gamemode`)
- **Spotify, OBS Studio (optional), Discord (optional), AnyDesk** - Flatpak
- **yt-dlp & WireGuard** - Pacman (`yt-dlp`, `wireguard-tools`)

### 🔒 **Security & OSINT**
- **Pacman:** Nmap, Wireshark (`wireshark-qt`, user added to `wireshark` group), John the Ripper, Hydra, Aircrack-ng, Hashcat, Tor + Proxychains (`tor`, `proxychains-ng`), ExifTool (`perl-image-exiftool`)
- **Go (`~/.local/bin`):** Gobuster, ffuf, Subfinder, Nuclei
- **pipx (`~/.local/bin`):** SQLMap, Sherlock, GHunt, Maigret, Holehe

### ⚙️ **System Optimizations**
- **Automatic TRIM** (`fstrim.timer`)
- **Swap with zram (`zstd`)** via `zram-generator` (`/etc/systemd/zram-generator.conf`) and idempotent `sysctl` in `/etc/sysctl.d/90-linux-install-scripts-swap.conf`
- **Optional firewall (`CONFIGURE_FIREWALL`)** via `ufw`

## 🚀 How to Use

### **🎯 Automatic Installation (Recommended):**
```bash
git clone https://github.com/xJCPMSx/linux-install-scripts.git
cd linux-install-scripts

./auto-install.sh
./auto-install.sh --profile dev-ai --dry-run
./auto-install.sh --update
./auto-install.sh --doctor --fix
```

### **🖥️ Graphical Interface:**
```bash
./gui-install.sh
```

### **📋 Manual Installation:**
```bash
cd arch
chmod +x install-programs-arch.sh
./install-programs-arch.sh

# Useful options
./install-programs-arch.sh --dry-run
./install-programs-arch.sh --profile dev-ai
./install-programs-arch.sh --help
```

### **🗑️ Uninstallation:**
```bash
cd ..
./uninstall.sh
./uninstall.sh --only osint,gaming
```

## 📋 Prerequisites

- **System:** Arch Linux, Manjaro, EndeavourOS or CachyOS (`pacman`)
- **Permissions:** `sudo` access
- **Connection:** Stable internet

## 📄 License

This project is under the MIT license. See the [LICENSE](../LICENSE) file for more details.
