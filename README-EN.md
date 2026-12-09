<!-- Markdown version -->
# Linux Installation Scripts

<p align="center">
  <img src="https://img.shields.io/badge/Version-1.3--stable-green.svg" alt="Version">
  <img src="https://img.shields.io/badge/Linux-Supported-brightgreen.svg" alt="Linux">
  <img src="https://img.shields.io/badge/Debian-11%20%7C%2012%20%7C%2013-A80030?logo=debian" alt="Debian">
  <img src="https://img.shields.io/badge/Ubuntu-24.04%2B-E95420?logo=ubuntu" alt="Ubuntu">
  <img src="https://img.shields.io/badge/openSUSE-Supported-35B44A?logo=opensuse" alt="openSUSE">
  <img src="https://img.shields.io/badge/Fedora-Supported-51A2DA?logo=fedora" alt="Fedora">
  <img src="https://img.shields.io/badge/Arch-Supported-1793D1?logo=archlinux" alt="Arch">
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

### **Fedora / Arch Linux**
- ✅ **Fedora / RHEL / CentOS / Rocky / AlmaLinux** (`dnf`)
- ✅ **Arch Linux / Manjaro / EndeavourOS / CachyOS** (`pacman`)

## 🎯 Available Scripts

### **🖥️ Automatic Installation (Recommended):**
```bash
# Automatic distribution detection
git clone https://github.com/xJCPMSx/linux-install-scripts.git
cd linux-install-scripts
./auto-install.sh

# Advanced auto-install.sh options
./auto-install.sh --profile dev-ai           # Profiles: full, dev-ai, gaming, sec-osint, minimal
./auto-install.sh --profile gaming --dry-run # Simulate installation without modifying the system
./auto-install.sh --update                   # Update OS, Flatpak, AI CLIs, pipx, uv, Go and OSINT
./auto-install.sh --update --dry-run         # Simulate updates without modifying the system
./auto-install.sh --doctor                   # Run environment health diagnostics
./auto-install.sh --doctor --fix             # Diagnose and auto-repair symlinks/PATH
./auto-install.sh --backup                   # Create a configuration backup snapshot
./auto-install.sh --test-detect              # Test distro detection without installing
./auto-install.sh --version                  # Show version
./auto-install.sh --help                     # Show help
```

### **🖼️ Graphical Interface (GTK 3 with Zenity / KDialog fallback):**
```bash
# Opens the modern UI with categories, search, presets, Doctor, Backup (+ restore),
# Updater (--update), .desktop shortcut, export/import .conf, --dry-run and selective uninstall
./gui-install.sh

# Useful options
./gui-install.sh --gtk                 # Force GTK 3 interface
./gui-install.sh --zenity              # Force Zenity checklist
./gui-install.sh --kdialog             # Force KDialog checklist
./gui-install.sh --install-desktop     # Create app-menu shortcut (~/.local/share/applications)
./gui-install.sh --uninstall-desktop   # Remove app-menu shortcut
```

### **📋 Manual Installation by Distribution:**

| Distribution | Script | Documentation | Status |
|--------------|--------|---------------|--------|
| **Debian/Ubuntu** | `debian/install-programs-debian.sh` | [debian/README-EN.md](debian/README-EN.md) | ✅ Stable v1.3 |
| **openSUSE** | `opensuse/install-programs-opensuse.sh` | [opensuse/README-EN.md](opensuse/README-EN.md) | ✅ Stable v1.3 |
| **Fedora / RHEL** | `fedora/install-programs-fedora.sh` | [fedora/README-EN.md](fedora/README-EN.md) | ✅ Stable v1.3 |
| **Arch / Manjaro** | `arch/install-programs-arch.sh` | [arch/README-EN.md](arch/README-EN.md) | ✅ Stable v1.3 |

### **🗑️ Uninstallation (Full or Selective):**
```bash
# Full interactive uninstallation
./uninstall.sh

# Selective uninstallation by key
./uninstall.sh --only INSTALL_SHERLOCK,INSTALL_OLLAMA,INSTALL_STEAM
```

### **💾 Backup, Restore and Diagnostics:**
```bash
# Create, list, inspect or restore backups (configs and packages)
./backup/backup.sh create
./backup/backup.sh list
./backup/backup.sh stats
./backup/backup.sh restore --latest                  # Restore user configuration files
./backup/backup.sh restore --latest --packages       # Restore configs + packages (native/Flatpak/pipx)
./backup/backup.sh restore --latest --packages --dry-run

# Update everything in one command
./scripts/update.sh

# Check environment health and repair symlinks/PATH
./scripts/doctor.sh --fix
```

## 🗂️ Project Structure

```
.
├── .github/
│   └── workflows/
│       └── ci.yml            # CI pipeline (ShellCheck, multi-distro Docker tests and build)
├── arch/
│   ├── install-programs-arch.sh
│   ├── README-EN.md
│   └── README.md
├── auto-install.sh           # Main CLI (detection, profiles, dry-run, update, doctor, backup)
├── backup/
│   └── backup.sh             # Config and package-list backup/restore (--packages)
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
│   └── Dockerfile            # Ubuntu 24.04 LTS base image
├── fedora/
│   ├── install-programs-fedora.sh
│   ├── README-EN.md
│   └── README.md
├── gui/
│   └── installer_gui.py      # Modern GTK 3 graphical interface
├── gui-install.sh            # GUI launcher (GTK 3, Zenity/KDialog and .desktop shortcut)
├── lib/
│   └── common.sh             # Shared library (logging, profiles, dry-run, firewall, AI/CLI)
├── LICENSE
├── opensuse/
│   ├── huion/                # Official Huion driver
│   ├── install-programs-opensuse.sh
│   ├── README-EN.md
│   └── README.md
├── README-EN.md
├── README.md
├── scripts/
│   ├── doctor.sh             # Diagnostics and auto-repair (--doctor --fix)
│   └── update.sh             # Centralized updater (--update)
└── uninstall.sh              # Full or selective uninstallation (--only)
```

## 🎯 Key Features

### **🚀 Smart Installation:**
- ✅ Automatic Linux distribution detection (Debian/Ubuntu, openSUSE, Fedora, Arch)
- ✅ Ready-to-use profiles (`full`, `dev-ai`, `gaming`, `sec-osint`, `minimal`) and `--dry-run` mode
- ✅ Persistent logging with rotation in `~/.linux-install-scripts/logs/` and real final report
- ✅ Automatic pre-install backup (`backup/backup.sh`) and `--doctor --fix` health checker
- ✅ GTK 3 GUI with search, live status detection, `.conf` export/import and selective uninstall

### **🤖 AI Tools (v1.2-stable):**
- ✅ Cursor - AI Code Editor (`.deb` on Debian/Ubuntu; extracted AppImage on openSUSE)
- ✅ Antigravity - Official Google AI CLI (APT on Debian/Ubuntu; official `agy` script elsewhere)
- ✅ Claude Code (`@anthropic-ai/claude-code`), Gemini CLI (`@google/gemini-cli`) and OpenCode CLI
- ✅ Ollama - Run local LLMs (optional)

### **⌨️ Terminal & Dev Productivity:**
- ✅ GitHub CLI (`gh`), `ripgrep`, `fd`, `fzf`, `bat`, `btop`, `jq`, `tmux`
- ✅ `uv` (fast Python manager), `lazygit`, `lazydocker` and `zsh` + `starship` (optional)

### **🖥️ System Tools:**
- ✅ Fastfetch/Neofetch - System information (automatic detection with fallback)
- ✅ yt-dlp - Video download
- ✅ Docker and Docker Compose - Containerization
- ✅ Fun tools - `fortune`, `cowsay`, `cmatrix`, `nyancat` (optional)

### **🔒 Security & OSINT:**
- ✅ Nmap, Wireshark, John the Ripper, Hydra, Aircrack-ng, Tor + Proxychains
- ✅ SQLMap, Nikto, Hashcat, Gobuster, ffuf, Subfinder, Nuclei
- ✅ SpiderFoot, Sherlock, theHarvester, Recon-ng, GHunt, Holehe, Maigret, PhoneInfoga, ExifTool

### **🎮 Gaming & Media Optimization:**
- ✅ Steam, Lutris, Heroic, Osu!, WinBoat, ProtonUp-Qt, MangoHud, OBS Studio, Discord
- ✅ GameMode, DXVK, Vulkan (backward compatible)
- ✅ GPU, Memory and Intel graphics optimization (openSUSE)

### **🔧 Automatic Configuration:**
- ✅ Automatic firewall (`ufw` on Debian/Arch; `firewalld` on openSUSE/Fedora)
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
# Terminal-only search (creates an empty reports/ folder if no report format is specified)
maigret username

# Save reports to reports/ (TXT, HTML, and CSV)
maigret username --txt --html --csv

# Save as JSON
maigret username -J simple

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