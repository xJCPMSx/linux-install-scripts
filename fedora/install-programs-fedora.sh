#!/bin/bash

# Script de Instalação Automática para Fedora / RHEL / CentOS
# Versão: 1.2-stable

SCRIPT_BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
source "$SCRIPT_BASE_DIR/../lib/common.sh"

dnf_install() {
    sudo dnf install -y --skip-unavailable "$@" 2>/dev/null || sudo dnf install -y "$@"
}

dnf_step() {
    local label="$1"
    shift
    if dnf_install "$@"; then
        record_installed "$label"
    else
        record_failed "$label"
    fi
}

while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run|-n) DRY_RUN=true ;;
        --profile|-p)
            export INSTALL_PROFILE="${2:-}"
            shift || true
            ;;
        --help|-h)
            echo "Uso: $0 [--dry-run] [--profile <full|dev-ai|gaming|sec-osint|minimal>]"
            exit 0
            ;;
    esac
    shift || true
done

echo -e "${BLUE}==========================================${NC}"
echo "🚀 Script de Instalação Automática - Fedora v1.2-stable"
echo -e "${BLUE}==========================================${NC}"

load_common_config

if [ "$DRY_RUN" = "true" ]; then
    print_dry_run_plan "Fedora"
    exit 0
fi

if ! command -v dnf &> /dev/null; then
    echo -e "${RED}✗ Erro: dnf não encontrado. Este script requer Fedora/RHEL.${NC}"
    exit 1
fi

init_logging "install-fedora"
run_auto_backup
ensure_local_bin_path

echo "Atualizando sistema..."
sudo dnf upgrade -y || true

# Dependências básicas + Fastfetch
dnf_install curl wget git ca-certificates gnupg2 python3-pip python3-virtualenv fastfetch || dnf_install neofetch || true

# Flatpak + Flathub
if [ "${INSTALL_FLATPAK:-true}" = "true" ]; then
    dnf_install flatpak || true
    flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
    record_installed "Flatpak"
fi

# Compiladores e deps de dev
if [ "${INSTALL_COMPILERS:-true}" = "true" ]; then
    dnf_step "Compiladores" gcc gcc-c++ make cmake ninja-build meson git
fi

if [ "${INSTALL_DEVELOPMENT_DEPS:-true}" = "true" ]; then
    dnf_step "Deps de Desenvolvimento" glib2-devel libgusb-devel gobject-introspection-devel cairo-devel openssl-devel libgudev-devel gtk-doc
fi

# Java e Node.js
if [ "${INSTALL_JAVA:-true}" = "true" ] && ! command -v java &> /dev/null; then
    if dnf_install java-21-openjdk java-21-openjdk-devel || dnf_install java-17-openjdk java-17-openjdk-devel; then
        record_installed "Java"
    else
        record_failed "Java"
    fi
fi

if [ "${INSTALL_NODEJS:-true}" = "true" ] && ! command -v node &> /dev/null; then
    dnf_step "Node.js" nodejs npm
fi

# Docker
if [ "${INSTALL_DOCKER:-true}" = "true" ]; then
    if ! command -v docker &> /dev/null; then
        dnf_install dnf-plugins-core || true
        sudo dnf config-manager addrepo --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo 2>/dev/null || \
            sudo dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo 2>/dev/null || true
        dnf_install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin || dnf_install moby-engine docker-compose || true
        sudo usermod -aG docker "$USER" 2>/dev/null || true
        sudo systemctl enable --now docker 2>/dev/null || true
        record_installed "Docker"
    else
        record_skipped "Docker"
    fi
fi

# Terminal & Produtividade
if [ "${INSTALL_GH_CLI:-true}" = "true" ] && ! command -v gh &> /dev/null; then
    dnf_step "GitHub CLI" gh
fi
if [ "${INSTALL_MODERN_CLI:-true}" = "true" ]; then
    dnf_step "Utilitários Modernos" ripgrep fd-find fzf bat btop jq tmux
fi
if [ "${INSTALL_ZSH_STARSHIP:-false}" = "true" ]; then
    dnf_install zsh || true
    install_starship_common
fi
install_uv_common
if [ "${INSTALL_LAZYTOOLS:-true}" = "true" ]; then
    if ! command -v go &> /dev/null; then
        dnf_install golang || true
    fi
    install_lazytools_common
fi

# Editores e Navegadores
if [ "${INSTALL_VSCODE:-true}" = "true" ]; then
    install_flatpak_app_common "VSCode" "com.visualstudio.code"
fi
if [ "${INSTALL_CHROME:-true}" = "true" ] && ! command -v google-chrome &> /dev/null; then
    install_flatpak_app_common "Google Chrome" "com.google.Chrome"
fi
if [ "${INSTALL_BRAVE:-true}" = "true" ] && ! command -v brave-browser &> /dev/null; then
    install_flatpak_app_common "Brave Browser" "com.brave.Browser"
fi
if [ "${INSTALL_FIREFOX:-true}" = "true" ] && ! command -v firefox &> /dev/null; then
    dnf_step "Firefox" firefox
fi

# Ferramentas de IA
if [ "${INSTALL_ANTIGRAVITY:-true}" = "true" ] && ! command -v agy &> /dev/null && ! command -v antigravity &> /dev/null; then
    if curl -fsSL https://antigravity.google/cli/install.sh | bash; then
        record_installed "Antigravity"
    else
        record_failed "Antigravity"
    fi
fi
if [ "${INSTALL_CLAUDE_CODE:-true}" = "true" ] && ! command -v claude &> /dev/null; then
    fix_npm_prefix
    if npm install -g @anthropic-ai/claude-code || sudo npm install -g @anthropic-ai/claude-code; then
        record_installed "Claude Code"
    else
        record_failed "Claude Code"
    fi
fi
install_opencode_cli_common
install_gemini_cli_common
install_ollama_common

# Jogos & Multimídia
if [ "${INSTALL_SPOTIFY:-true}" = "true" ]; then
    install_flatpak_app_common "Spotify" "com.spotify.Client"
fi
if [ "${INSTALL_YTDLP:-true}" = "true" ] && ! command -v yt-dlp &> /dev/null; then
    dnf_step "yt-dlp" yt-dlp
fi
if [ "${INSTALL_ANYDESK:-true}" = "true" ]; then
    install_flatpak_app_common "AnyDesk" "com.anydesk.Anydesk"
fi
if [ "${INSTALL_STEAM:-true}" = "true" ]; then
    install_flatpak_app_common "Steam" "com.valvesoftware.Steam"
fi
if [ "${INSTALL_LUTRIS:-true}" = "true" ]; then
    install_flatpak_app_common "Lutris" "net.lutris.Lutris"
fi
if [ "${INSTALL_HEROIC:-true}" = "true" ]; then
    install_flatpak_app_common "Heroic" "com.heroicgameslauncher.hgl"
fi
if [ "${INSTALL_OSU:-true}" = "true" ]; then
    install_flatpak_app_common "osu!" "com.github.ppy.osu"
fi
if [ "${INSTALL_MANGOHUD:-true}" = "true" ]; then
    dnf_step "MangoHud/GameMode" mangohud gamemode
fi
install_extra_gaming_media_common

# WireGuard & Segurança
if [ "${INSTALL_WIREGUARD:-true}" = "true" ]; then
    dnf_step "WireGuard" wireguard-tools
fi

if [ "${INSTALL_SECURITY_TOOLS:-true}" = "true" ]; then
    if [ "${INSTALL_NMAP:-true}" = "true" ]; then dnf_step "Nmap" nmap; fi
    if [ "${INSTALL_WIRESHARK:-true}" = "true" ]; then
        dnf_step "Wireshark" wireshark
        sudo usermod -aG wireshark "$USER" 2>/dev/null || true
    fi
    if [ "${INSTALL_JOHN:-true}" = "true" ]; then dnf_step "John the Ripper" john; fi
    if [ "${INSTALL_HYDRA:-true}" = "true" ]; then dnf_step "Hydra" hydra; fi
    if [ "${INSTALL_AIRCRACK:-true}" = "true" ]; then dnf_step "Aircrack-ng" aircrack-ng; fi
    if [ "${INSTALL_HASHCAT:-true}" = "true" ]; then dnf_step "Hashcat" hashcat; fi
    if [ "${INSTALL_TOR_PROXYCHAINS:-true}" = "true" ]; then dnf_step "Tor + Proxychains" tor proxychains-ng; fi
    if [ "${INSTALL_SQLMAP:-true}" = "true" ]; then
        if ! command -v pipx &> /dev/null; then
            dnf_install pipx || true
        fi
        pipx ensurepath 2>/dev/null || true
        pipx install sqlmap 2>/dev/null || true
    fi
    if [ "${INSTALL_GOBUSTER:-true}" = "true" ] || [ "${INSTALL_FFUF:-true}" = "true" ] || [ "${INSTALL_SUBFINDER:-true}" = "true" ] || [ "${INSTALL_NUCLEI:-true}" = "true" ]; then
        if ! command -v go &> /dev/null; then
            dnf_install golang || true
        fi
        if [ "${INSTALL_GOBUSTER:-true}" = "true" ]; then
            install_go_tool_common "Gobuster" "gobuster" "github.com/OJ/gobuster/v3@latest"
        fi
        if [ "${INSTALL_FFUF:-true}" = "true" ]; then
            install_go_tool_common "ffuf" "ffuf" "github.com/ffuf/ffuf/v2@latest"
        fi
        install_extra_go_security_common
    fi
fi

# OSINT
if [ "${INSTALL_OSINT_TOOLS:-true}" = "true" ]; then
    if ! command -v pipx &> /dev/null; then
        dnf_install pipx || true
    fi
    pipx ensurepath 2>/dev/null || true
    if [ "${INSTALL_SHERLOCK:-true}" = "true" ]; then pipx install sherlock-project 2>/dev/null || true; fi
    if [ "${INSTALL_GHUNT:-true}" = "true" ]; then pipx install ghunt 2>/dev/null || true; fi
    if [ "${INSTALL_MAIGRET:-true}" = "true" ]; then pipx install maigret 2>/dev/null || true; fi
    if [ "${INSTALL_HOLEHE:-true}" = "true" ]; then pipx install holehe 2>/dev/null || true; fi
    if [ "${INSTALL_EXIFTOOL:-true}" = "true" ]; then dnf_step "ExifTool" perl-Image-ExifTool; fi
fi

# Otimizações de sistema
if [ "${ENABLE_TRIM:-true}" = "true" ]; then
    sudo systemctl enable --now fstrim.timer 2>/dev/null || true
fi
if [ "${OPTIMIZE_SWAP:-true}" = "true" ]; then
    clean_legacy_sysctl
    if [ "${ENABLE_ZRAM:-true}" = "true" ]; then
        dnf_install zram-generator || true
        sudo tee /etc/systemd/zram-generator.conf >/dev/null <<'EOF'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
swap-priority = 100
fs-type = swap
EOF
        sudo systemctl daemon-reload 2>/dev/null || true
        SWAPPINESS=180
    else
        SWAPPINESS=10
    fi
    sudo tee /etc/sysctl.d/90-linux-install-scripts-swap.conf >/dev/null <<EOF
vm.swappiness = ${SWAPPINESS}
vm.vfs_cache_pressure = 50
EOF
    sudo sysctl --system >/dev/null 2>&1 || true
fi
if [ "${CONFIGURE_FIREWALL:-true}" = "true" ]; then
    if ! command -v firewall-cmd &> /dev/null; then
        dnf_install firewalld || true
    fi
    configure_firewall_common firewalld
fi

print_final_summary
