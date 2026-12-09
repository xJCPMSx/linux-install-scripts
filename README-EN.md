<!-- Markdown version -->
# Linux Installation Scripts

<p align="center">
  <img src="https://img.shields.io/badge/Version-1.1--stable-green.svg" alt="Version">
  <img src="https://img.shields.io/badge/Linux-Supported-brightgreen.svg" alt="Linux">
  <img src="https://img.shields.io/badge/Debian-11%20%7C%2012%20%7C%2013-A80030?logo=debian" alt="Debian">
  <img src="https://img.shields.io/badge/Ubuntu-24.04%2B-E95420?logo=ubuntu" alt="Ubuntu">
  <img src="https://img.shields.io/badge/openSUSE-Supported-35B44A?logo=opensuse" alt="openSUSE">
  <img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="License">
</p>

## 🌍 Languages / Idiomas

- [🇺🇸 English](README-EN.md) *(Current)*
- [🇧🇷 Português](README.md)

## 📋 Description

Collection of automated scripts for installing essential programs on different Linux distributions, including compilers, development tools, AI tools, browsers, code editors, and applications.

## ✅ Supported Distributions

### **openSUSE**
- ✅ **openSUSE Leap 15.3+**
- ✅ **openSUSE Tumbleweed**

### **Debian/Ubuntu**
- ✅ **Debian 11+** (Bullseye, Bookworm, Trixie)
- ✅ **Ubuntu 24.04+** (including 26.04 LTS and non-LTS)
- ✅ **Linux Mint 20+**
- ✅ **Pop!_OS 24.04+**
- ✅ **Elementary OS 6+**
- ✅ **Zorin OS 16+**
- ✅ **Kali Linux Rolling**

## 🎯 Available Scripts

### **🖥️ Automatic Installation (Recommended):**
```bash
# Automatic distribution detection
git clone https://github.com/xJCPMSx/linux-install-scripts.git
cd linux-install-scripts
./auto-install.sh

# Useful auto-install.sh options
./auto-install.sh --test-detect   # Test distro detection without installing
./auto-install.sh --version       # Show version
./auto-install.sh --help          # Show help
```

### **🖼️ Graphical Interface (GTK 3 with Zenity / KDialog fallback):**
```bash
# Opens the modern UI with categories, search, presets and per-tool selection
./gui-install.sh

# Useful options
./gui-install.sh --gtk       # Force GTK 3 interface
./gui-install.sh --zenity    # Force Zenity checklist
./gui-install.sh --kdialog   # Force KDialog checklist
```

### **📋 Manual Installation by Distribution:**

| Distribution | Script | Documentation | Status |
|--------------|--------|---------------|--------|
| **Debian/Ubuntu** | `debian/install-programs-debian.sh` | [debian/README-EN.md](debian/README-EN.md) | ✅ Stable v1.1 |
| **openSUSE** | `opensuse/install-programs-opensuse.sh` | [opensuse/README-EN.md](opensuse/README-EN.md) | ✅ Stable v1.1 |

### **🗑️ Uninstallation:**
```bash
./uninstall.sh
```

## 🗂️ Project Structure

```
.
├── .github/
│   └── workflows/
│       └── ci.yml            # CI pipeline (ShellCheck and detection test)
├── auto-install.sh           # Automatic distribution detection
├── CHANGELOG.md              # Version history
├── config/
│   └── config.conf           # Customizable settings
├── debian/
│   ├── huion/                # Official Huion driver
│   ├── install-programs-debian.sh
│   ├── README-EN.md
│   └── README.md
├── docker/
│   ├── docker-compose.yml    # Containerized environment (ports 3000, 5000, 8080)
│   └── Dockerfile            # Ubuntu 22.04 base image
├── gui/
│   └── installer_gui.py      # Modern GTK 3 graphical interface
├── gui-install.sh            # GUI launcher (GTK 3 + Zenity / KDialog fallback)
├── LICENSE
├── opensuse/
│   ├── huion/                # Official Huion driver
│   ├── install-programs-opensuse.sh
│   ├── README-EN.md
│   └── README.md
├── README-EN.md
├── README.md
└── uninstall.sh              # Uninstallation script
```

## 🎯 Key Features

### **🚀 Smart Installation:**
- ✅ Automatic Linux distribution detection
- ✅ Selective installation - only non-installed programs
- ✅ Customizable configuration via `config/config.conf`
- ✅ Robust fallback - multiple sources (repositories, Flatpak, Snap, AppImage)
- ✅ Automatic cleanup of repository conflicts
- ✅ Informative messages throughout the process

### **🤖 AI Tools (v1.1-stable):**
- ✅ Cursor - AI Code Editor (`.deb` on Debian/Ubuntu; extracted AppImage on openSUSE)
- ✅ Antigravity - Official Google AI CLI (APT repository on Debian/Ubuntu; official `agy` script on openSUSE)
- ✅ Claude Code - Official Anthropic CLI via npm (`@anthropic-ai/claude-code`)
- ✅ OpenCode - Development CLI via npm (openSUSE only)

### **🖥️ System Tools:**
- ✅ Fastfetch/Neofetch - System information (automatic detection with fallback)
- ✅ yt-dlp - Video download
- ✅ Docker and Docker Compose - Containerization
- ✅ Fun tools - `fortune`, `cowsay`, `cmatrix`, `nyancat` (optional)

### **🔒 Security & OSINT:**
- ✅ Nmap, Wireshark, John the Ripper, Hydra, Aircrack-ng
- ✅ SQLMap, Nikto, Hashcat, Gobuster, ffuf
- ✅ SpiderFoot, Sherlock, theHarvester, Recon-ng, GHunt, Holehe, Maigret, PhoneInfoga

### **🎮 Gaming Optimization:**
- ✅ Steam, Lutris, Heroic, Osu!, WinBoat
- ✅ GameMode, DXVK, Vulkan (backward compatible)
- ✅ GPU, Memory and Intel graphics optimization (openSUSE)

### **🔧 Automatic Configuration:**
- ✅ Docker and Docker Compose with user in `docker` group
- ✅ Official Huion Driver for tablets
- ✅ WireGuard VPN
- ✅ Optimized swap with **zram** (`zstd`) and idempotent `sysctl` in `/etc/sysctl.d/`
- ✅ Automatic TRIM for SSDs and KDE Plasma optimizations (when detected)
- ✅ Java, Git, Node.js automatically configured

## 📖 Quick Usage Guides

### **📂 OSINT Tools Location**

OSINT and Security tools are installed in:
```
~/osint-tools/
```

**Globally available tools (via `~/.local/bin` in `PATH`):**
- `sherlock`, `maigret`, `holehe`, `ghunt`
- `theHarvester`, `recon-ng`, `phoneinfoga`
- `spiderfoot` / `sf` and `sfcli`

---

### **🔎 Sherlock - Username Search**

```bash
# Basic search
sherlock username

# CSV output
sherlock username --csv

# Save results
sherlock username --output results.txt
```

### **🕷️ SpiderFoot - Automated OSINT**

```bash
# Start web interface (port 5001)
sf -l 127.0.0.1:5001

# CLI connected to server
sfcli -s http://127.0.0.1:5001
```
**Access:** http://localhost:5001 for web interface

### **🎯 Maigret - Advanced Username Search**

```bash
# Detailed search
maigret username

# Verbose mode
maigret username -v
```

### **📞 PhoneInfoga - Phone OSINT**

```bash
# Basic scan
phoneinfoga scan -n +5511999999999

# List available scanners
phoneinfoga scanners
```

### **🛡️ Nmap - Network Scanner**

```bash
# Basic scan
nmap 192.168.1.1

# Full scan with service detection
nmap -sV -sC -p- 192.168.1.1

# Scan entire network (host discovery)
nmap -sn 192.168.1.0/24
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

### **🔓 Hydra - Brute Force**

```bash
# SSH brute force
hydra -l user -P wordlist.txt ssh://192.168.1.1

# HTTP POST
hydra -l admin -P wordlist.txt 192.168.1.1 http-post-form "/login:user=^USER^&pass=^PASS^:F=incorrect"
```

---

## 🧠 Fallback Intelligence

### **Fastfetch / Neofetch**

The script automatically detects the operating system and installs the most appropriate system information tool:

| System | Tool |
|--------|------|
| **Debian 13+** | Fastfetch |
| **Ubuntu 24.04+ (incl. 26.04)** | Fastfetch |
| **Debian 11/12** | Neofetch (fallback) |
| **openSUSE** | Fastfetch (fallback to Neofetch) |

**Implemented logic (Debian/Ubuntu):**
```bash
source /etc/os-release
if [[ "$ID" == "debian" && "${VERSION_ID%%.*}" -ge 13 ]] || [[ "$ID" == "ubuntu" && "${VERSION_ID%%.*}" -ge 24 ]]; then
    apt_install fastfetch
else
    apt_install neofetch
fi
```

---

## 🐳 Docker Environment and CI

The repository includes a containerized testing/development environment in `docker/` and automated validation via GitHub Actions (`.github/workflows/ci.yml` with `shellcheck` and `./auto-install.sh --test-detect`):

```bash
# Build and start the Docker environment
cd docker
docker compose up -d linux-install-scripts

# Run the detection test service
docker compose run --rm test-environment
```

---

## 📝 Important Notes

- ✅ Scripts tested and functional (v1.1-stable)
- ✅ Backward compatibility with Debian 11, Ubuntu 24.04+
- ✅ Full Debian 13 (Trixie) support
- ✅ AI Tools: Cursor, Antigravity, Claude Code (and OpenCode on openSUSE)
- ✅ Smart fallback for Fastfetch/Neofetch
- ✅ Swap with zram (`zstd`) and idempotent `sysctl` in `/etc/sysctl.d/`
- ⚠️ Reboot recommended after Docker and Huion Driver

## 📄 License

This project is under MIT license. See [LICENSE](LICENSE) for more details.

---

**🎉 Scripts developed to facilitate development environment setup on Linux!**