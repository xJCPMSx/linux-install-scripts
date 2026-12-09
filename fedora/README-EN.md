# Automatic Installation Script - Fedora / RHEL

[![Fedora](https://img.shields.io/badge/Fedora-40%2B-294172?style=flat&logo=fedora)](https://fedoraproject.org/)
[![RHEL](https://img.shields.io/badge/RHEL%20%7C%20Rocky%20%7C%20Alma-Supported-EE0000?style=flat)](https://www.redhat.com/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](../LICENSE)
[![Version](https://img.shields.io/badge/Version-1.3--stable-green.svg)](https://github.com/xJCPMSx/linux-install-scripts)

## 🌍 Languages / Idiomas

- [🇺🇸 English](README-EN.md) *(Current)*
- [🇧🇷 Português](README.md)

## 📋 Description

Automated script for setting up complete environments on Fedora/RHEL/CentOS-based systems via `dnf`, Flatpak, `pipx`, `npm`, and Go, sharing CLI profiles, `--dry-run` mode, automatic backups, and structured summaries via [lib/common.sh](../lib/common.sh).

## ✅ Supported Distributions

- **Fedora Workstation / Server:** 40+
- **RHEL / CentOS Stream / Rocky Linux / AlmaLinux**

## 🎯 Installed Programs

### 🤖 **AI Tools**
- **Antigravity** - Official Google AI CLI (official `agy` script)
- **Claude Code** - Official Anthropic CLI via npm (`@anthropic-ai/claude-code`)
- **OpenCode** - Open-source AI CLI via npm (`opencode-ai`)
- **Gemini CLI** - Official Google Gemini CLI via npm (`@google/gemini-cli`)
- **Ollama** - Local LLM runner (optional, `INSTALL_OLLAMA=false` by default)

### 🔧 **Development & Terminal Tools**
- **Compilers:** `gcc`, `gcc-c++`, `make`, `cmake`, `ninja-build`, `meson`, `git`
- **Development dependencies:** `glib2-devel`, `libgusb-devel`, `gobject-introspection-devel`, `cairo-devel`, `openssl-devel`, `libgudev-devel`, `gtk-doc`
- **Languages:** Java (`java-21-openjdk` with fallback to `java-17-openjdk`), Node.js, npm, Python3, `pip`, **uv**
- **Containers:** Docker CE (`docker-ce`, `docker-compose-plugin`, fallback `moby-engine`), user added to `docker` group
- **CLI Productivity:** **GitHub CLI (`gh`)**, **Modern CLI** (`ripgrep`, `fd-find`, `fzf`, `bat`, `btop`, `jq`, `tmux`), **lazygit & lazydocker** (via Go), **Zsh + Starship** (optional), Fastfetch
- **Editors:** VSCode (Flatpak)

### 🌐 **Browsers**
- **Google Chrome** - Flatpak (`com.google.Chrome`)
- **Brave Browser** - Flatpak (`com.brave.Browser`)
- **Mozilla Firefox** - DNF (`firefox`)

### 🎮 **Gaming, Multimedia & Utilities**
- **Steam, Lutris, Heroic Games Launcher, osu!** - Flatpak (Flathub)
- **ProtonUp-Qt** - GE-Proton / Wine-GE manager (Flatpak)
- **MangoHud & GameMode** - DNF (`mangohud`, `gamemode`)
- **Spotify, OBS Studio (optional), Discord (optional), AnyDesk** - Flatpak
- **yt-dlp & WireGuard** - DNF (`yt-dlp`, `wireguard-tools`)

### 🔒 **Security & OSINT**
- **DNF:** Nmap, Wireshark (user added to `wireshark` group), John the Ripper, Hydra, Aircrack-ng, Hashcat, Tor + Proxychains (`tor`, `proxychains-ng`), ExifTool (`perl-Image-ExifTool`)
- **Go (`~/.local/bin`):** Gobuster, ffuf, Subfinder, Nuclei
- **pipx (`~/.local/bin`):** SQLMap, Sherlock, GHunt, Maigret, Holehe

### ⚙️ **System Optimizations**
- **Automatic TRIM** (`fstrim.timer`)
- **Swap with zram (`zstd`)** via `zram-generator` (`/etc/systemd/zram-generator.conf`) and idempotent `sysctl` in `/etc/sysctl.d/90-linux-install-scripts-swap.conf`
- **Optional firewall (`CONFIGURE_FIREWALL`)** via `firewalld`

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
cd fedora
chmod +x install-programs-fedora.sh
./install-programs-fedora.sh

# Useful options
./install-programs-fedora.sh --dry-run
./install-programs-fedora.sh --profile dev-ai
./install-programs-fedora.sh --help
```

### **🗑️ Uninstallation:**
```bash
cd ..
./uninstall.sh
./uninstall.sh --only osint,gaming
```

## 📋 Prerequisites

- **System:** Fedora 40+ or `dnf`-based derivative
- **Permissions:** `sudo` access
- **Connection:** Stable internet

## 📄 License

This project is under the MIT license. See the [LICENSE](../LICENSE) file for more details.
