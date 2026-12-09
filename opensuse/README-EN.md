# Automatic Installation Script - openSUSE

[![openSUSE](https://img.shields.io/badge/openSUSE-Supported-blue.svg)](https://www.opensuse.org/)
[![Leap](https://img.shields.io/badge/Leap-15.3+-green.svg)](https://www.opensuse.org/)
[![Tumbleweed](https://img.shields.io/badge/Tumbleweed-Supported-blue.svg)](https://www.opensuse.org/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](../LICENSE)
[![Version](https://img.shields.io/badge/Version-1.3--stable-green.svg)](https://github.com/xJCPMSx/linux-install-scripts)

## 🌍 Languages / Idiomas

- [🇺🇸 English](README-EN.md) *(Current)*
- [🇧🇷 Português](README.md)

## 📋 Description

Automated script for installing essential programs on openSUSE, including compilers, development tools, AI tools, browsers, code editors, and applications.

## ✅ Supported Distributions

- **openSUSE Leap 15.3+**
- **openSUSE Tumbleweed**

## 🎯 Installed Programs

### 🤖 **AI Tools**
- **Antigravity** - Official Google AI CLI (official `agy` script)
- **OpenCode** - Development CLI via npm (`opencode-ai`)
- **Claude Code** - Official Anthropic CLI via npm (`@anthropic-ai/claude-code`)
- **Gemini CLI** - Official Google Gemini CLI via npm (`@google/gemini-cli`)
- **Ollama** - Local LLM runner (optional, `INSTALL_OLLAMA=false` by default)

### 🔧 **Development Tools**
- **Compilers:** GCC, G++, Make, CMake, Ninja, Meson
- **Development dependencies:** `glib2-devel`, `libgusb-devel`, `gobject-introspection-devel`, `cairo-devel`, `libopenssl-devel`, `libgudev-1_0-devel`, `gtk-doc`
- **Languages:** Java (OpenJDK with 21→17→11 fallback), Node.js, npm, Python3, **uv** (fast Python manager)
- **CLI Productivity:** Git, **GitHub CLI (`gh`)**, **Modern CLI** (`ripgrep`, `fd`, `fzf`, `bat`, `btop`, `jq`, `tmux`), **lazygit & lazydocker**, **Zsh + Starship** (optional)
- **Editors:** VSCode (official Microsoft/Zypper repository + extensions), Cursor (AppImage extracted to `~/Applications/cursor/`)

### 🌐 **Browsers**
- **Google Chrome** - Main browser (official RPM/Zypper repository)
- **Brave Browser** - Privacy-focused browser (Flatpak with RPM fallback)
- **Firefox** - Alternative browser (Flatpak with Zypper fallback)

### 🎮 **Gaming Platforms & Optimization**
- **Steam** - Largest PC gaming platform (Zypper with Flatpak fallback)
- **Lutris** - Game manager (Zypper with Flatpak fallback)
- **Heroic Games Launcher** - Epic Games and GOG client (Flatpak)
- **Osu!** - Rhythm game (Flatpak with AppImage fallback)
- **WinBoat** - Run Windows apps on Linux (AppImage + FreeRDP)
- **ProtonUp-Qt** - GE-Proton / Wine-GE version manager (Flatpak)
- **MangoHud** - In-game FPS, CPU and GPU overlay
- **GameMode** - Performance optimization
- **DXVK** - Environment variables and DirectX to Vulkan compatibility

### 🎵 **Multimedia & Communication**
- **Spotify** - Music streaming (Flatpak)
- **yt-dlp** - Video download (pip with Zypper fallback)
- **OBS Studio** - Recording and streaming (optional, Flatpak)
- **Discord** - Dev/gaming communication (optional, Flatpak)

### 🛠️ **Tools & Drivers**
- **AnyDesk** - Remote access (Flatpak)
- **Docker and Docker Compose** - Containerization (system packages via Zypper)
- **Official Huion Driver** - Driver for Huion tablets (`opensuse/huion/`)
- **FreeRDP** - RDP protocol (WinBoat dependency, Flatpak with Zypper fallback)
- **WireGuard** - Modern VPN (`wireguard-tools`)
- **Fastfetch** - System information (with fallback to Neofetch)
- **Fun tools (optional):** `fortune`, `cowsay`, `cmatrix`, `nyancat`

### 🔒 **Security & OSINT**
- **Nmap, Wireshark, John the Ripper, Hydra, Aircrack-ng**
- **SQLMap, Nikto, Hashcat, Gobuster, ffuf, Subfinder, Nuclei**
- **Tor + Proxychains (optional), ExifTool**
- **SpiderFoot, Sherlock, theHarvester, Recon-ng, GHunt, PhoneInfoga, Maigret, Holehe**

## 🚀 How to Use

### **🎯 Automatic Installation (Recommended):**
```bash
git clone https://github.com/xJCPMSx/linux-install-scripts.git
cd linux-install-scripts
./auto-install.sh

# Ready-to-use profiles and simulation (--dry-run)
./auto-install.sh --profile dev-ai --dry-run
./auto-install.sh --profile gaming

# Diagnostics / auto-repair and backup
./auto-install.sh --doctor --fix
./auto-install.sh --backup create
```

### **🖥️ Graphical Interface:**
```bash
./gui-install.sh
```

### **📋 Manual Installation:**
```bash
cd opensuse
chmod +x install-programs-opensuse.sh
./install-programs-opensuse.sh

# Useful openSUSE script options
./install-programs-opensuse.sh --test             # Test repositories without installing
./install-programs-opensuse.sh --dry-run          # Simulate without modifying the system
./install-programs-opensuse.sh --profile dev-ai   # Apply predefined profile
./install-programs-opensuse.sh --help             # Show help
```

### **🗑️ Uninstallation:**
```bash
# In project root (full or selective)
./uninstall.sh
./uninstall.sh --only osint,gaming
```

## 🐳 Docker and Docker Compose

### **🔧 Automatic Installation:**
- **Docker and Docker Compose** installed via official system packages (`zypper`)
- **User added to docker group** (use without sudo after reboot)
- **Service enabled and started** automatically

### **💡 How to Use:**
```bash
docker --version
docker compose version
docker run hello-world
```

**⚠️ Important:** Log out/login (or reboot) after installation to use Docker without sudo.

## 🎮 Gaming and System Optimization

### **🔧 Automatic Settings:**
- **GameMode** - CPU/GPU optimization for games
- **DXVK** - Environment variables for DirectX→Vulkan translation (`DXVK_ASYNC=1`)
- **Mesa Drivers & Vulkan** - Graphics drivers, `vulkan-tools` and `vulkan-validationlayers`
- **Intel Graphics (`fix_intel_graphics`)** - Detects Intel GPU, adds `i915.enable_psr=0` to GRUB, removes legacy `xf86-video-intel` and installs `Mesa-libva`/`intel-vaapi-driver`
- **Swap with zram (`zstd`)** and idempotent `sysctl` files in `/etc/sysctl.d/`
- **KDE Plasma (`optimize_kde`)** - Disables KDE Wallet, optimizes KWin/Qt and Flatpak permissions when KDE is detected
- **System** - Enables `fstrim.timer` (TRIM for SSDs), sets `GRUB_TIMEOUT=3` and disables unnecessary services (`bluetooth`, `cups`, `avahi-daemon`)
- **Optional basic firewall (`CONFIGURE_FIREWALL`)** - Enables and configures `firewalld` (`public` default zone)
- **Structured final summary** - Lists installed, skipped and failed items with log saved in `/tmp/`

### **💡 Additional Settings:**
```bash
# Enable GameMode for a game
gamemoderun steam

# Check Vulkan
vulkaninfo
```

## 🔒 WireGuard - Modern VPN

### **🔧 Automatic Installation:**
- **Modern, fast and secure VPN**
- **Automatically installed** via zypper
- **Configuration files** in `/etc/wireguard/`

### **💡 Basic Usage:**
```bash
# Generate keys
sudo wg genkey | tee privatekey | wg pubkey > publickey

# Create configuration
sudo nano /etc/wireguard/wg0.conf

# Start/Stop VPN
sudo wg-quick up wg0
sudo wg-quick down wg0
```

## 📺 yt-dlp - Video Download

### **🔧 Installation:**
- **youtube-dl successor** more updated
- **Multi-platform support**

### **💡 Basic Usage:**
```bash
# Video download
yt-dlp "VIDEO_URL"

# Audio only (MP3)
yt-dlp -x --audio-format mp3 "URL"

# Specific quality
yt-dlp -f "best[height<=720]" "URL"
```

## 🔐 Security Tools - Complete Guide

### **🛡️ Nmap - Network Scanner**

```bash
# Basic scan
nmap 192.168.1.1

# Full scan
nmap -sV -sC -p- 192.168.1.1

# Network scan (host discovery)
nmap -sn 192.168.1.0/24
```

### **📡 Wireshark - Packet Analyzer**

```bash
# Start Wireshark
sudo wireshark

# CLI capture
sudo tshark -i eth0 -c 100
```

### **🔓 Hydra - Brute Force**

```bash
# SSH brute force
hydra -l user -P wordlist.txt ssh://192.168.1.1

# HTTP POST
hydra -l admin -P wordlist.txt 192.168.1.1 http-post-form "/login:user=^USER^&pass=^PASS^:F=incorrect"
```

### **💉 SQLMap - SQL Injection**

```bash
# Test URL
sqlmap -u "http://target.com/page.php?id=1"

# Database enumeration
sqlmap -u "http://target.com/page.php?id=1" --dbs

# Dump data
sqlmap -u "http://target.com/page.php?id=1" -D db -T users --dump
```

## 🔍 OSINT Tools - Complete Guide

### **📂 Tool Locations**

OSINT tools are installed in `~/osint-tools/` (and via `pipx`) and exposed globally in `~/.local/bin` via `PATH`:

```
~/osint-tools/
├── sherlock/
├── theHarvester/
├── recon-ng/
├── phoneinfoga/
└── spiderfoot/
```

### **🔎 Sherlock**

```bash
sherlock username
sherlock username --output results.txt
```

### **🌐 theHarvester**

```bash
theHarvester -d example.com -b duckduckgo
theHarvester -d example.com -b all -f results.html
```

### **🎯 Maigret**

```bash
# Terminal only (creates an empty reports/ folder if no report format is specified)
maigret username

# Save reports to reports/ (TXT, HTML, and CSV)
maigret username --txt --html --csv

# Save as JSON or run in verbose mode
maigret username -J simple
maigret username -v
```

### **📧 Holehe**

```bash
holehe email@example.com
holehe email@example.com --only-used
```

### **📱 GHunt**

```bash
ghunt email email@example.com
ghunt login
```

### **📞 PhoneInfoga**

```bash
phoneinfoga scan -n +5511999999999
phoneinfoga scanners
```

### **🕷️ SpiderFoot**

```bash
sf -l 127.0.0.1:5001
sfcli -s http://127.0.0.1:5001
```

**Access:** http://localhost:5001 for web interface

---

## ⚙️ Configuration

Edit `../config/config.conf` to customize:

```ini
[INSTALLATION]
INSTALL_ANYDESK=true
INSTALL_SPOTIFY=true
INSTALL_VSCODE=true
INSTALL_CURSOR=true
INSTALL_CHROME=true
INSTALL_BRAVE=true
INSTALL_FIREFOX=true
INSTALL_JAVA=true
INSTALL_NODEJS=true
INSTALL_OSU=true
INSTALL_STEAM=true
INSTALL_LUTRIS=true
INSTALL_HEROIC=true
INSTALL_DOCKER=true
INSTALL_HUION_DRIVER=true
INSTALL_WIREGUARD=true
INSTALL_YTDLP=true
INSTALL_FUN_TOOLS=true
INSTALL_ANTIGRAVITY=true
INSTALL_OPENCODE=true
INSTALL_CLAUDE_CODE=true
INSTALL_GEMINI_CLI=true
INSTALL_OLLAMA=false
INSTALL_GH_CLI=true
INSTALL_MODERN_CLI=true
INSTALL_ZSH_STARSHIP=false
INSTALL_UV=true
INSTALL_LAZYTOOLS=true
INSTALL_PROTONUP_QT=true
INSTALL_MANGOHUD=true
INSTALL_OBS_STUDIO=false
INSTALL_DISCORD=false

[GAMING]
INSTALL_WINBOAT=true
ENABLE_GAMEMODE=true

[SECURITY]
INSTALL_SECURITY_TOOLS=true
INSTALL_TOR_PROXYCHAINS=false
INSTALL_SUBFINDER=true
INSTALL_NUCLEI=true

[OSINT]
INSTALL_OSINT_TOOLS=true
INSTALL_EXIFTOOL=true

[SYSTEM_OPTIMIZATIONS]
ENABLE_TRIM=true
OPTIMIZE_SWAP=true
ENABLE_ZRAM=true
DISABLE_UNNECESSARY_SERVICES=true
OPTIMIZE_BOOT_TIME=true
CONFIGURE_FIREWALL=false

[GAMING_OPTIMIZATIONS]
ENABLE_GAMING_OPTIMIZATIONS=true
INSTALL_MESA_DRIVERS=true
ENABLE_VULKAN=true
```

## 📝 Notes

- ✅ Support for openSUSE Leap and Tumbleweed (automatic Snappy repository detection)
- ✅ Automatic optimization for gaming, Intel graphics, KDE Plasma and zram
- ✅ Backward compatibility maintained
- ✅ Security and OSINT tools included and exposed globally in `~/.local/bin`
- ⚠️ Reboot recommended after Docker and Huion Driver

## 📄 License

MIT - See [LICENSE](../LICENSE)