# Automatic Installation Script - Debian/Ubuntu

[![Debian](https://img.shields.io/badge/Debian-11%20%7C%2012%20%7C%2013-A80030?style=flat&logo=debian)](https://www.debian.org/)
[![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04%2B-E95420?style=flat&logo=ubuntu)](https://ubuntu.com/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](../LICENSE)
[![Version](https://img.shields.io/badge/Version-1.3--stable-green.svg)](https://github.com/xJCPMSx/linux-install-scripts)

## 🌍 Languages / Idiomas

- [🇺🇸 English](README-EN.md) *(Current)*
- [🇧🇷 Português](README.md)

## 📋 Description

Automated script for installing essential programs on Debian/Ubuntu-based systems, including compilers, development tools, AI tools, browsers, code editors, and applications.

## ✅ Supported Distributions

- **Debian:** 11 (Bullseye), 12 (Bookworm), 13 (Trixie)
- **Ubuntu:** 24.04+, 26.04+
- **Linux Mint:** 20+
- **Pop!_OS:** 24.04+
- **Elementary OS:** 6+
- **Zorin OS:** 16+
- **Kali Linux:** Rolling

## 🎯 Installed Programs

### 🤖 **AI Tools**
- **Antigravity** - Official Google AI CLI (via official APT repository)
- **Claude Code** - Official Anthropic CLI via npm (`@anthropic-ai/claude-code`)
- **OpenCode** - Open-source AI CLI via npm (`opencode-ai`)
- **Gemini CLI** - Official Google Gemini CLI via npm (`@google/gemini-cli`)
- **Ollama** - Local LLM runner (optional, `INSTALL_OLLAMA=false` by default)

### 🔧 **Development Tools**
- **Compilers:** GCC, G++, Make, CMake, Ninja, build-essential
- **Development dependencies:** `libglib2.0-dev`, `libcairo2-dev`, `libssl-dev`, `libgusb-dev`, `libgirepository1.0-dev`, `libgudev-1.0-dev`, `gtk-doc-tools`
- **Languages:** Java (OpenJDK with automatic fallback 11→17→21→25→default), Node.js, npm, Python3, pip, **uv** (fast Python manager)
- **CLI Productivity:** Git, **GitHub CLI (`gh`)**, **Modern CLI** (`ripgrep`, `fd-find`, `fzf`, `bat`, `btop`, `jq`, `tmux`), **lazygit & lazydocker**, **Zsh + Starship** (optional)
- **Editors:** VSCode (via Flatpak), Cursor (official `.deb` package - AI-powered editor)

### 🌐 **Browsers**
- **Google Chrome** - Main browser (official APT repository)
- **Brave Browser** - Privacy-focused browser (Flatpak with APT repository fallback)
- **Firefox** - Alternative browser (APT)

### 🎮 **Gaming Platforms & Optimization**
- **Steam** - Largest PC gaming distribution platform (APT with Flatpak fallback)
- **Lutris** - Game manager (APT with Flatpak fallback)
- **Heroic Games Launcher** - Client for Epic Games Store and GOG (Flatpak)
- **Osu!** - Rhythm game (Flatpak with AppImage fallback)
- **WinBoat** - Run Windows apps on Linux (AppImage)
- **ProtonUp-Qt** - GE-Proton / Wine-GE version manager (Flatpak)
- **MangoHud** - In-game FPS, CPU and GPU overlay
- **GameMode** - Performance optimization for games
- **DXVK** - Environment variables and DirectX to Vulkan compatibility
- **Vulkan** - Modern graphics API (backward compatible with Debian 11/12)

### 🎵 **Multimedia & Communication**
- **Spotify** - Music streaming (Flatpak; detects existing Flatpak/APT/Snap installations)
- **yt-dlp** - Video downloader (via pip with APT fallback)
- **OBS Studio** - Recording and streaming (optional, Flatpak)
- **Discord** - Dev/gaming communication (optional, Flatpak)

### 🛠️ **Tools & Drivers**
- **AnyDesk** - Remote desktop (Flatpak)
- **Docker and Docker Compose** - Containerization (official Docker CE repository + `docker compose` plugin)
- **Official Huion Driver** - Driver for Huion tablets (Kamvas, Inspiroy, etc.)
- **WireGuard** - Modern and secure VPN
- **FreeRDP 3** - Modern RDP protocol (`freerdp3-x11`, fallback `freerdp2-x11`, WinBoat dependency)
- **Fastfetch** - System information tool (Debian 13+ and Ubuntu 24.04+, fallback to Neofetch on older systems)
- **Fun tools (optional):** `fortune-mod`, `cowsay`, `cmatrix`, `nyancat`

### 🔒 **Security & OSINT (Kali Linux Tools)**
- **Nmap** - Network scanner
- **Wireshark** - Packet analyzer
- **John the Ripper** - Password cracker
- **Hydra** - Brute force
- **Aircrack-ng** - WiFi security
- **SQLMap** - SQL Injection
- **Nikto** - Web scanner
- **Hashcat** - Hash cracker
- **Gobuster** - Directory/DNS bruteforce (Go, symlinked in `~/.local/bin`)
- **ffuf** - Web fuzzing (Go, symlinked in `~/.local/bin`)
- **Subfinder & Nuclei** - Subdomain enumeration and vulnerability scanner (ProjectDiscovery via Go, symlinked in `~/.local/bin`)
- **Tor + Proxychains** - Anonymous routing (optional)
- **ExifTool** - File/image metadata inspection
- **SpiderFoot** - OSINT automation
- **Sherlock** - Username search on social networks
- **theHarvester** - Email and information gathering
- **Recon-ng** - OSINT reconnaissance framework
- **GHunt** - Google account OSINT
- **PhoneInfoga** - Phone number OSINT
- **Maigret** - Advanced username search
- **Holehe** - Email verification on 120+ sites

## 🚀 How to Use

### **🎯 Automatic Installation (Recommended):**
```bash
# Clone the repository
git clone https://github.com/xJCPMSx/linux-install-scripts.git
cd linux-install-scripts

# Automatic detection (runs Debian/Ubuntu script)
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
# Interactive graphical interface (GTK 3 + Zenity/KDialog fallback)
./gui-install.sh
```

### **📋 Manual Installation:**
```bash
# Run specific Debian/Ubuntu script
cd debian
chmod +x install-programs-debian.sh
./install-programs-debian.sh

# Useful Debian/Ubuntu script options
./install-programs-debian.sh --dry-run                # Simulate without modifying the system
./install-programs-debian.sh --profile dev-ai         # Apply predefined profile
./install-programs-debian.sh --help                   # Show help
```

## 📋 Prerequisites

- **System:** Debian 11+, Ubuntu 24.04+, Linux Mint 20+, Pop!_OS 24.04+, Elementary OS 6+, Zorin OS 16+, Kali Linux Rolling
- **Permissions:** sudo access
- **Connection:** Stable internet
- **Space:** ~3GB for complete installation

## 🎯 Key Features

### **🚀 Smart Installation:**
- ✅ **Automatic detection** of Debian/Ubuntu distribution
- ✅ **Full Debian 13 (Trixie) support** with GPG and repository fixes
- ✅ **Selective installation** - only non-installed programs
- ✅ **Robust fallback** - multiple sources (repositories, Flatpak, Snap, AppImage, .deb)
- ✅ **Backward compatibility** - maintains support for Debian 11, Ubuntu 24.04+
- ✅ **Automatic cleanup** of repository conflicts
- ✅ **Informative messages** throughout the process

### **🔧 Automatic Configuration:**
- ✅ **Official repositories** added (Chrome, Docker, etc.)
- ✅ **GPG keys** imported automatically
- ✅ **Java** with automatic multiple fallback
- ✅ **Git** prepared for SSH usage
- ✅ **Docker** with user added to docker group
- ✅ **VSCode extensions** installed automatically (native or Flatpak)
- ✅ **Automatic optimization** for games (Mesa, GPU, GameMode, DXVK, Vulkan)
- ✅ **Optimized swap with zram (`zstd`)** and idempotent `sysctl` files in `/etc/sysctl.d/`
- ✅ **KDE Plasma optimizations** (disables KDE Wallet, configures KWin/Qt/Flatpak when KDE is detected)
- ✅ **TRIM automatically enabled** for SSDs and `GRUB_TIMEOUT=3` configured
- ✅ **Unnecessary services disabled** (bluetooth, cups, avahi-daemon)
- ✅ **Optional basic firewall (`CONFIGURE_FIREWALL`)** with `ufw` (deny incoming / allow outgoing)
- ✅ **Structured final summary** (installed, skipped, failed) + logs in `/tmp/`

## 🗂️ Project Structure

```
.
├── arch/
│   └── install-programs-arch.sh    # Script for Arch Linux and derivatives
├── auto-install.sh                 # Automatic detection, CLI profiles, --dry-run, --doctor, --backup
├── backup/
│   └── backup.sh                   # Snapshot and restore of configs and package lists
├── CHANGELOG.md                    # Version history
├── config/
│   └── config.conf                 # Customizable settings
├── debian/
│   ├── huion/                      # Official Huion driver
│   ├── install-programs-debian.sh
│   ├── README-EN.md
│   └── README.md
├── docker/
│   ├── docker-compose.yml
│   └── Dockerfile
├── fedora/
│   └── install-programs-fedora.sh  # Script for Fedora and derivatives
├── gui/
│   └── installer_gui.py            # Modern GTK 3 graphical interface
├── gui-install.sh                  # GUI launcher (GTK 3 + Zenity / KDialog fallback)
├── lib/
│   └── common.sh                   # Shared library (profiles, dry-run, summary, helpers)
├── LICENSE
├── opensuse/
│   ├── huion/
│   ├── install-programs-opensuse.sh
│   ├── README-EN.md
│   └── README.md
├── README-EN.md
├── README.md
├── scripts/
│   └── doctor.sh                   # Diagnostics and auto-repair (--fix)
└── uninstall.sh                    # Full or selective uninstallation (--only)
```

## 🐳 Docker and Docker Compose

### **🔧 Automatic Installation:**
- **Docker CE** installed via official repository
- **Docker Compose** available as plugin (`docker compose`)
- **User added to docker group** (use without sudo after reboot)
- **Service enabled and started** automatically

### **💡 How to Use:**
```bash
# Check installation
docker --version
docker compose version

# Run test container
docker run hello-world
```

**⚠️ Important:** Log out/login (or reboot) after installation to use Docker without sudo.

## 🎮 Official Huion Driver

### **🔧 Automatic Installation:**
- **Official driver** included in repository (`debian/huion/`)
- **Integrated installation** in script
- **Icon created** in application menu
- **udev rules** configured automatically
- **Better compatibility** with Huion tablets

### **💡 Supported Models:**
- INSPIROY H430P, H640P, H950P, H1060P
- KAMVAS GT-191, GT-221, Pro 16, Pro 22, Pro 24
- And many other Huion models

### **📝 How to Use:**
```bash
# After installation, look for "Huion Tablet" in application menu
# Configure work area, buttons and sensitivity
# For osu!: configure Raw Input: OFF in game settings
```

**⚠️ Important:** Restart the system after driver installation for proper functioning.

## 📺 yt-dlp - Video Download

### **🔧 Installation:**
- **youtube-dl successor** more updated and maintained
- **Multi-platform support** (YouTube, Vimeo, Twitch, SoundCloud, etc.)
- **Installation via pip** (always the latest version)

### **💡 Basic Usage:**
```bash
# Download video
yt-dlp "https://www.youtube.com/watch?v=VIDEO_ID"

# Download audio only (MP3)
yt-dlp -x --audio-format mp3 "VIDEO_URL"

# Download specific quality
yt-dlp -f "best[height<=720]" "VIDEO_URL"

# Download full playlist
yt-dlp "PLAYLIST_URL"
```

## 🔒 WireGuard - Modern VPN

### **🔧 Automatic Installation:**
- **Modern, fast and secure VPN**
- **Simplified configuration** compared to OpenVPN
- **Automatically installed** via apt (wireguard wireguard-tools)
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

# Enable on boot
sudo systemctl enable wg-quick@wg0

# Check status
sudo wg show
```

## 🔐 Security Tools - Complete Guide

### **🛡️ Nmap - Network Scanner**

Nmap is the standard tool for network reconnaissance and port scanning.

```bash
# Basic port scan
nmap 192.168.1.1

# Scan specific ports
nmap -p 22,80,443 192.168.1.1

# Full scan with service/version detection
nmap -sV -sC -p- 192.168.1.1

# Scan entire network (host discovery)
nmap -sn 192.168.1.0/24

# Stealthy (SYN) scan
nmap -sS 192.168.1.1

# UDP scan
nmap -sU 192.168.1.1

# OS detection
nmap -O 192.168.1.1

# Output to file
nmap -oN scan.txt 192.168.1.1
```

### **📡 Wireshark - Packet Analyzer**

Capture and analyze network traffic in real time.

```bash
# Start Wireshark (graphical mode)
sudo wireshark

# Capture on specific interface
sudo wireshark -i eth0

# Capture with specific filter
sudo wireshark -i eth0 -f "port 80"

# Save capture to file
sudo wireshark -i eth0 -w capture.pcap

# CLI analysis (tshark)
sudo tshark -i eth0 -c 100
```

### **🔓 Hydra - Brute Force**

Brute force tool for authentication testing.

```bash
# SSH brute force
hydra -l user -P wordlist.txt ssh://192.168.1.1

# HTTP POST brute force
hydra -l admin -P wordlist.txt 192.168.1.1 http-post-form "/login:user=^USER^&pass=^PASS^:F=incorrect"

# FTP brute force
hydra -l ftp -P wordlist.txt ftp://192.168.1.1

# MySQL brute force
hydra -l root -P wordlist.txt 192.168.1.1 mysql

# Use user file
hydra -L users.txt -P wordlist.txt ssh://192.168.1.1
```

### **💉 SQLMap - SQL Injection**

Automates detection and exploitation of SQL Injection vulnerabilities.

```bash
# Test URL for SQLi
sqlmap -u "http://target.com/page.php?id=1"

# Enumerate databases
sqlmap -u "http://target.com/page.php?id=1" --dbs

# List tables in database
sqlmap -u "http://target.com/page.php?id=1" -D db_name --tables

# Dump data from table
sqlmap -u "http://target.com/page.php?id=1" -D db_name -T users --dump

# Get interactive shell
sqlmap -u "http://target.com/page.php?id=1" --os-shell

# Use Tor for anonymity
sqlmap -u "http://target.com/page.php?id=1" --tor --tor-type=SOCKS5
```

## 🔍 OSINT Tools - Complete Guide

### **📂 Tool Locations**

OSINT tools are installed in `~/osint-tools/` (and via `pipx`) and exposed globally in `~/.local/bin` via `PATH`:

```
~/osint-tools/
├── sherlock/          # Sherlock
├── theHarvester/      # theHarvester
├── recon-ng/          # Recon-ng
├── phoneinfoga/       # PhoneInfoga
└── spiderfoot/        # SpiderFoot
```

**Globally available tools:**
- `sherlock`, `maigret`, `holehe`, `ghunt`
- `theHarvester`, `recon-ng`, `phoneinfoga`
- `spiderfoot` / `sf` and `sfcli`

### **🔎 Sherlock - Username Search**

Find accounts on social networks by username.

```bash
# Basic search
sherlock username

# CSV output
sherlock username --csv

# Custom timeout
sherlock username --timeout 10

# Save results to a file
sherlock username --output results.txt
```

### **🌐 theHarvester - Email Collection**

Collect emails, subdomains and IPs from public sources.

```bash
# Basic email/subdomain collection
theHarvester -d example.com -b duckduckgo

# Multiple public sources
theHarvester -d example.com -b crtsh,hackertarget,yahoo

# Collection with DNS lookup
theHarvester -d example.com -b shodan -n

# Save results
theHarvester -d example.com -b all -f results.html

# Limit results
theHarvester -d example.com -b duckduckgo -l 100
```

### **🎯 Maigret - Advanced Username Search**

Advanced version of Sherlock with more platforms. By default, `maigret username` prints results only to the terminal (the `reports/` folder remains empty unless a format flag such as `--txt`, `--html`, `--csv`, `--pdf`, or `-J` is provided).

```bash
# Basic search (terminal only)
maigret username

# Save reports to reports/ (TXT, HTML, and CSV)
maigret username --txt --html --csv

# Verbose search
maigret username -v

# Without progress bar
maigret username --no-progressbar

# Save to JSON
maigret username -J simple

# Use proxy
maigret username --proxy socks5://127.0.0.1:9050
```

### **📧 Holehe - Email Verification**

Check if an email exists on 120+ services.

```bash
# Basic verification
holehe email@example.com

# Only found services
holehe email@example.com --only-used

# Disable colored output
holehe email@example.com --no-color

# Custom timeout
holehe email@example.com -T 5
```

### **📱 GHunt - Google Account OSINT**

Extract information from Google accounts by email or ID.

```bash
# Email information
ghunt email email@example.com

# Google ID information
ghunt gaia 1182...ID

# Authentication / configure cookies
ghunt login
```

### **📞 PhoneInfoga - Phone OSINT**

Collect information about phone numbers.

```bash
# Basic scan
phoneinfoga scan -n +5511999999999

# List available scanners
phoneinfoga scanners

# Start web interface
phoneinfoga serve -p 5000
```

### **🕷️ SpiderFoot - OSINT Automation**

Web interface for automated OSINT.

```bash
# Start web interface (port 5001)
sf -l 127.0.0.1:5001

# Command-line scan
sf -s example.com -m sfp_arin,sfp_dnsresolve

# Connect CLI to web server
sfcli -s http://127.0.0.1:5001
```

**Access:** http://localhost:5001 for web interface

---

## ⚙️ Custom Configuration

Edit the `../config/config.conf` file to customize installation:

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
INSTALL_CLAUDE_CODE=true
INSTALL_OPENCODE=true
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
```

Then run:
```bash
./install-programs-debian.sh
```

## 🗑️ Uninstallation

To remove all installed programs or only specific categories:

```bash
# In project root
cd ..
./uninstall.sh
./uninstall.sh --only osint,gaming
```

## 📝 Important Notes

- ✅ **Smart installation** - Detects already installed programs
- ✅ **Multiple attempts** - Tries different installation methods
- ✅ **Backward compatibility** - Support for Debian 11, Ubuntu 24.04+
- ✅ **Debian 13 (Trixie) support** - Complete repository and GPG fixes
- ✅ **Fastfetch** as default (Neofetch fallback on older systems)
- ✅ **FreeRDP 3** - Debian 13 compatibility
- ⚠️ **Reboot recommended** after Docker and Huion Driver installation
- ⚠️ **VSCode:** Installed via Flatpak to avoid conflicts
- ⚠️ **Spotify:** Installed via Flatpak (detects existing Flatpak/APT/Snap installations)
- ⚠️ **Java:** Automatic multiple fallback (11→17→21→25→default)

## 🔗 Useful Links

- **Repository:** https://github.com/xJCPMSx/linux-install-scripts
- **Issues:** https://github.com/xJCPMSx/linux-install-scripts/issues

## 📄 License

This project is under MIT license. See [LICENSE](../LICENSE) file for more details.

---

**🎉 Developed to facilitate development environment setup on Debian/Ubuntu-based systems!**