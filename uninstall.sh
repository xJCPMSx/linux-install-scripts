#!/bin/bash

# Script de Desinstalação - Linux Installation Scripts v1.2-stable
# Suporta desinstalação completa (padrão) ou seletiva (--only chave1,chave2,...)

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

ONLY_KEYS=""
ASSUME_YES=false
DISTRO="unknown"
DISTRO_VERSION=""

show_help() {
    echo "Uso: $0 [opções]"
    echo ""
    echo "Opções:"
    echo "  --only <chaves>   Remove apenas as chaves informadas (separadas por vírgula)"
    echo "                    Ex.: --only INSTALL_SHERLOCK,INSTALL_STEAM,INSTALL_OLLAMA"
    echo "  --yes, -y         Não pedir confirmação interativa"
    echo "  --help, -h        Mostrar esta ajuda"
}

while [ $# -gt 0 ]; do
    case "$1" in
        --only)
            ONLY_KEYS="${2:-}"
            shift || true
            ;;
        --yes|-y)
            ASSUME_YES=true
            ;;
        --help|-h)
            show_help
            exit 0
            ;;
        *)
            echo -e "${RED}❌ Opção inválida: $1${NC}"
            show_help
            exit 1
            ;;
    esac
    shift || true
done

show_header() {
    echo -e "${CYAN}========================================${NC}"
    echo -e "${CYAN}🗑️  Script de Desinstalação Linux${NC}"
    echo -e "${CYAN}========================================${NC}"
    echo -e "${BLUE}📅 Data: $(date)${NC}"
    echo -e "${BLUE}🐧 Sistema: $(uname -s) $(uname -r)${NC}"
    echo -e "${BLUE}🔧 Versão: Uninstall v1.2-stable${NC}"
    echo ""
}

detect_distribution() {
    if [ -f /etc/os-release ]; then
        # shellcheck source=/dev/null
        . /etc/os-release
        DISTRO=$ID
        DISTRO_VERSION=${VERSION_ID:-}
    elif [ -f /etc/redhat-release ]; then
        DISTRO="rhel"
    elif [ -f /etc/debian_version ]; then
        DISTRO="debian"
    fi
    echo -e "${GREEN}✓ Distribuição detectada: $DISTRO ${DISTRO_VERSION}${NC}"
}

pkg_remove() {
    case "$DISTRO" in
        debian|ubuntu|linuxmint|pop|elementary|zorin|kali)
            sudo apt-get remove -y "$@" 2>/dev/null || true
            ;;
        opensuse|opensuse-leap|opensuse-tumbleweed)
            sudo zypper --non-interactive remove "$@" 2>/dev/null || true
            ;;
        fedora|rhel|centos|rocky|almalinux)
            sudo dnf remove -y "$@" 2>/dev/null || true
            ;;
        arch|manjaro|endeavouros|cachyos)
            sudo pacman -Rns --noconfirm "$@" 2>/dev/null || true
            ;;
    esac
}

flatpak_remove() {
    local app_id="$1"
    if command -v flatpak &> /dev/null; then
        flatpak uninstall --user -y "$app_id" 2>/dev/null || true
        sudo flatpak uninstall --system -y "$app_id" 2>/dev/null || true
    fi
}

# Remove uma única ferramenta pela sua chave do config.conf
remove_single_key() {
    local key="$1"
    echo -e "${YELLOW}🗑️  Removendo: $key...${NC}"
    case "$key" in
        INSTALL_ANYDESK)
            pkg_remove anydesk
            flatpak_remove com.anydesk.Anydesk
            ;;
        INSTALL_SPOTIFY)
            pkg_remove spotify-client
            flatpak_remove com.spotify.Client
            sudo snap remove spotify 2>/dev/null || true
            ;;
        INSTALL_VSCODE)
            pkg_remove code
            flatpak_remove com.visualstudio.code
            ;;
        INSTALL_CURSOR)
            pkg_remove cursor
            rm -rf ~/Applications/cursor ~/Applications/cursor.AppImage ~/.local/share/applications/cursor.desktop ~/.local/share/icons/cursor.svg ~/.local/share/icons/hicolor/scalable/apps/cursor.svg 2>/dev/null || true
            ;;
        INSTALL_CHROME)
            pkg_remove google-chrome-stable
            flatpak_remove com.google.Chrome
            ;;
        INSTALL_BRAVE)
            pkg_remove brave-browser
            flatpak_remove com.brave.Browser
            ;;
        INSTALL_FIREFOX)
            pkg_remove firefox MozillaFirefox
            flatpak_remove org.mozilla.firefox
            ;;
        INSTALL_JAVA)
            pkg_remove openjdk-11-jdk openjdk-17-jdk openjdk-21-jdk openjdk-25-jdk default-jdk java-11-openjdk java-17-openjdk java-21-openjdk jdk21-openjdk
            ;;
        INSTALL_NODEJS)
            pkg_remove nodejs npm
            ;;
        INSTALL_DOCKER)
            sudo systemctl stop docker 2>/dev/null || true
            sudo systemctl disable docker 2>/dev/null || true
            pkg_remove docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin docker docker-compose
            ;;
        INSTALL_YTDLP)
            pkg_remove yt-dlp
            pip3 uninstall -y yt-dlp 2>/dev/null || true
            ;;
        INSTALL_GH_CLI)
            pkg_remove gh github-cli
            ;;
        INSTALL_MODERN_CLI)
            pkg_remove ripgrep fd-find fd fzf bat btop jq tmux
            rm -f ~/.local/bin/fd ~/.local/bin/bat 2>/dev/null || true
            ;;
        INSTALL_ZSH_STARSHIP)
            rm -f ~/.local/bin/starship 2>/dev/null || true
            pkg_remove zsh starship
            ;;
        INSTALL_UV)
            rm -f ~/.local/bin/uv ~/.local/bin/uvx 2>/dev/null || true
            ;;
        INSTALL_LAZYTOOLS)
            rm -f ~/go/bin/lazygit ~/go/bin/lazydocker ~/.local/bin/lazygit ~/.local/bin/lazydocker 2>/dev/null || true
            pkg_remove lazygit lazydocker
            ;;
        INSTALL_ANTIGRAVITY)
            pkg_remove antigravity
            sudo rm -f /etc/apt/sources.list.d/antigravity.list /etc/apt/keyrings/antigravity-repo-key.gpg 2>/dev/null || true
            rm -f ~/.local/bin/agy 2>/dev/null || true
            pip3 uninstall -y antigravity 2>/dev/null || true
            ;;
        INSTALL_CLAUDE_CODE)
            npm uninstall -g @anthropic-ai/claude-code 2>/dev/null || sudo npm uninstall -g @anthropic-ai/claude-code 2>/dev/null || true
            ;;
        INSTALL_OPENCODE)
            npm uninstall -g opencode-ai opencode 2>/dev/null || sudo npm uninstall -g opencode-ai opencode 2>/dev/null || true
            ;;
        INSTALL_GEMINI_CLI)
            npm uninstall -g @google/gemini-cli 2>/dev/null || sudo npm uninstall -g @google/gemini-cli 2>/dev/null || true
            ;;
        INSTALL_OLLAMA)
            sudo systemctl stop ollama 2>/dev/null || true
            sudo systemctl disable ollama 2>/dev/null || true
            sudo rm -f /usr/local/bin/ollama /etc/systemd/system/ollama.service 2>/dev/null || true
            ;;
        INSTALL_OSU)
            flatpak_remove com.github.ppy.osu
            rm -f ~/Applications/osu.AppImage ~/.local/share/applications/osu.desktop ~/.local/share/icons/osu.svg 2>/dev/null || true
            ;;
        INSTALL_STEAM)
            pkg_remove steam steam-installer
            flatpak_remove com.valvesoftware.Steam
            ;;
        INSTALL_LUTRIS)
            pkg_remove lutris
            flatpak_remove net.lutris.Lutris
            ;;
        INSTALL_HEROIC)
            flatpak_remove com.heroicgameslauncher.hgl
            ;;
        INSTALL_WINBOAT)
            pkg_remove freerdp3-x11 freerdp2-x11 freerdp
            flatpak_remove com.freerdp.FreeRDP
            rm -f ~/Applications/WinBoat.AppImage ~/.local/share/applications/winboat.desktop ~/.local/share/icons/winboat.svg 2>/dev/null || true
            ;;
        INSTALL_PROTONUP_QT)
            flatpak_remove net.davidotek.pupgui2
            ;;
        INSTALL_MANGOHUD)
            pkg_remove mangohud
            ;;
        INSTALL_OBS_STUDIO)
            pkg_remove obs-studio
            flatpak_remove com.obsproject.Studio
            ;;
        INSTALL_DISCORD)
            flatpak_remove com.discordapp.Discord
            ;;
        INSTALL_HUION_DRIVER)
            sudo killall huionCore huiontablet 2>/dev/null || true
            sudo rm -rf /usr/lib/huiontablet /usr/share/applications/huiontablet.desktop /usr/share/icons/huiontablet.png /etc/xdg/autostart/huiontablet.desktop /usr/lib/udev/rules.d/20-huion.rules 2>/dev/null || true
            ;;
        INSTALL_WIREGUARD)
            pkg_remove wireguard wireguard-tools
            ;;
        INSTALL_FUN_TOOLS)
            pkg_remove fortune-mod fortune cowsay cmatrix nyancat
            ;;
        INSTALL_NMAP) pkg_remove nmap ;;
        INSTALL_WIRESHARK) pkg_remove wireshark wireshark-qt ;;
        INSTALL_JOHN) pkg_remove john ;;
        INSTALL_HYDRA) pkg_remove hydra ;;
        INSTALL_AIRCRACK) pkg_remove aircrack-ng ;;
        INSTALL_SQLMAP)
            pipx uninstall sqlmap 2>/dev/null || true
            pip3 uninstall -y sqlmap 2>/dev/null || true
            ;;
        INSTALL_NIKTO)
            pkg_remove nikto
            rm -rf ~/.local/share/nikto ~/.local/bin/nikto 2>/dev/null || true
            ;;
        INSTALL_HASHCAT) pkg_remove hashcat ;;
        INSTALL_GOBUSTER) rm -f ~/go/bin/gobuster ~/.local/bin/gobuster 2>/dev/null || true ;;
        INSTALL_FFUF) rm -f ~/go/bin/ffuf ~/.local/bin/ffuf 2>/dev/null || true ;;
        INSTALL_SUBFINDER) rm -f ~/go/bin/subfinder ~/.local/bin/subfinder 2>/dev/null || true ;;
        INSTALL_NUCLEI) rm -f ~/go/bin/nuclei ~/.local/bin/nuclei 2>/dev/null || true ;;
        INSTALL_TOR_PROXYCHAINS) pkg_remove tor proxychains4 proxychains-ng ;;
        INSTALL_SHERLOCK)
            rm -rf ~/osint-tools/sherlock ~/.local/bin/sherlock 2>/dev/null || true
            pipx uninstall sherlock-project 2>/dev/null || true
            ;;
        INSTALL_THEHARVESTER)
            rm -rf ~/osint-tools/theHarvester ~/.local/bin/theHarvester ~/.local/bin/theharvester 2>/dev/null || true
            ;;
        INSTALL_RECONNG)
            rm -rf ~/osint-tools/recon-ng ~/.local/bin/recon-ng 2>/dev/null || true
            ;;
        INSTALL_SPIDERFOOT)
            rm -rf ~/osint-tools/spiderfoot ~/.local/bin/spiderfoot ~/.local/bin/sf ~/.local/bin/sfcli 2>/dev/null || true
            ;;
        INSTALL_GHUNT) pipx uninstall ghunt 2>/dev/null || true ;;
        INSTALL_PHONEINFOGA)
            rm -rf ~/osint-tools/phoneinfoga ~/.local/bin/phoneinfoga 2>/dev/null || true
            ;;
        INSTALL_MAIGRET) pipx uninstall maigret 2>/dev/null || true ;;
        INSTALL_HOLEHE) pipx uninstall holehe 2>/dev/null || true ;;
        INSTALL_EXIFTOOL) pkg_remove libimage-exiftool-perl exiftool perl-Image-ExifTool perl-image-exiftool ;;
        *)
            echo "⚠️  Chave não mapeada para remoção individual: $key"
            ;;
    esac
}

confirm_uninstall() {
    if [ "$ASSUME_YES" = true ]; then
        return 0
    fi
    if [ -n "$ONLY_KEYS" ]; then
        echo -e "${YELLOW}⚠️  Serão removidos apenas os seguintes itens:${NC}"
        echo -e "${RED}   $ONLY_KEYS${NC}"
    else
        echo -e "${YELLOW}⚠️  ATENÇÃO: Esta operação removerá TODOS os programas instalados pelos scripts.${NC}"
        echo -e "${CYAN}💡 Dica: use '$0 --only CHAVE1,CHAVE2' ou a GUI para desinstalação seletiva.${NC}"
    fi
    echo ""
    read -r -p "Deseja continuar? (s/N): " -n 1
    echo
    if [[ ! $REPLY =~ ^[Ss]$ ]]; then
        echo -e "${BLUE}❌ Desinstalação cancelada.${NC}"
        exit 0
    fi
}

main() {
    show_header
    detect_distribution
    confirm_uninstall

    if [ -n "$ONLY_KEYS" ]; then
        local IFS=','
        read -r -a keys_arr <<< "$ONLY_KEYS"
        local k
        for k in "${keys_arr[@]}"; do
            k="${k// /}"
            [ -n "$k" ] && remove_single_key "$k"
        done
    else
        local all_keys=(
            INSTALL_ANYDESK INSTALL_SPOTIFY INSTALL_VSCODE INSTALL_CURSOR
            INSTALL_CHROME INSTALL_BRAVE INSTALL_FIREFOX INSTALL_JAVA INSTALL_NODEJS
            INSTALL_DOCKER INSTALL_YTDLP INSTALL_GH_CLI INSTALL_MODERN_CLI
            INSTALL_ZSH_STARSHIP INSTALL_UV INSTALL_LAZYTOOLS
            INSTALL_ANTIGRAVITY INSTALL_CLAUDE_CODE INSTALL_OPENCODE INSTALL_GEMINI_CLI INSTALL_OLLAMA
            INSTALL_OSU INSTALL_STEAM INSTALL_LUTRIS INSTALL_HEROIC INSTALL_WINBOAT
            INSTALL_PROTONUP_QT INSTALL_MANGOHUD INSTALL_OBS_STUDIO INSTALL_DISCORD
            INSTALL_HUION_DRIVER INSTALL_WIREGUARD INSTALL_FUN_TOOLS
            INSTALL_NMAP INSTALL_WIRESHARK INSTALL_JOHN INSTALL_HYDRA INSTALL_AIRCRACK
            INSTALL_SQLMAP INSTALL_NIKTO INSTALL_HASHCAT INSTALL_GOBUSTER INSTALL_FFUF
            INSTALL_SUBFINDER INSTALL_NUCLEI INSTALL_TOR_PROXYCHAINS
            INSTALL_SHERLOCK INSTALL_THEHARVESTER INSTALL_RECONNG INSTALL_SPIDERFOOT
            INSTALL_GHUNT INSTALL_PHONEINFOGA INSTALL_MAIGRET INSTALL_HOLEHE INSTALL_EXIFTOOL
        )
        local k
        for k in "${all_keys[@]}"; do
            remove_single_key "$k"
        done
        rm -rf ~/osint-tools 2>/dev/null || true
    fi

    if command -v flatpak &> /dev/null; then
        flatpak uninstall --unused -y 2>/dev/null || true
    fi

    echo ""
    echo -e "${GREEN}✅ Desinstalação concluída com sucesso!${NC}"
}

main
