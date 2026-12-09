#!/bin/bash

# Interface Gráfica Unificada para Linux Install Scripts
# Versão: 1.3-stable
# Usa interface nativa GTK 3 (gui/installer_gui.py) quando disponível,
# com fallback interativo (checklist) para Zenity e KDialog.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/config/config.conf"
GTK_APP="$SCRIPT_DIR/gui/installer_gui.py"
DESKTOP_FILE="$HOME/.local/share/applications/linux-install-scripts.desktop"

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

show_cli_help() {
    echo "Uso: $0 [opções]"
    echo ""
    echo "Opções:"
    echo "  --gtk                 Usar interface moderna GTK 3 (padrão quando disponível)"
    echo "  --zenity              Usar fallback via Zenity (checklist interativo)"
    echo "  --kdialog             Usar fallback via KDialog (checklist interativo)"
    echo "  --install-desktop     Criar atalho no menu de aplicativos (~/.local/share/applications)"
    echo "  --uninstall-desktop   Remover atalho do menu de aplicativos"
    echo "  --help, -h            Mostrar esta ajuda"
}

install_desktop_entry() {
    mkdir -p "$(dirname "$DESKTOP_FILE")"
    cat > "$DESKTOP_FILE" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Linux Install Scripts
Comment=Instalador, atualizador e diagnóstico automatizado para Linux
Exec=$SCRIPT_DIR/gui-install.sh
Path=$SCRIPT_DIR
Icon=system-software-install
Terminal=false
Categories=System;Settings;Utility;
Keywords=linux;install;setup;osint;gaming;dev;update;
EOF
    chmod +x "$DESKTOP_FILE"
    if command -v update-desktop-database &> /dev/null; then
        update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
    fi
    echo -e "${GREEN}✅ Atalho criado em: $DESKTOP_FILE${NC}"
}

uninstall_desktop_entry() {
    if [ -f "$DESKTOP_FILE" ]; then
        rm -f "$DESKTOP_FILE"
        if command -v update-desktop-database &> /dev/null; then
            update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
        fi
        echo -e "${GREEN}✅ Atalho removido: $DESKTOP_FILE${NC}"
    else
        echo -e "${YELLOW}ℹ️  Nenhum atalho encontrado em: $DESKTOP_FILE${NC}"
    fi
}

has_gtk_gui() {
    [ -f "$GTK_APP" ] && command -v python3 &> /dev/null && \
        python3 -c "import gi; gi.require_version('Gdk', '3.0'); gi.require_version('Gtk', '3.0'); from gi.repository import Gdk, Gtk" 2>/dev/null
}

# Atualizar chave booleana em config/config.conf
set_config_key() {
    local key="$1"
    local val="$2"
    if [ ! -f "$CONFIG_FILE" ]; then
        return 1
    fi
    if grep -qE "^${key}=" "$CONFIG_FILE"; then
        sed -i "s/^${key}=.*/${key}=${val}/" "$CONFIG_FILE"
    else
        echo "${key}=${val}" >> "$CONFIG_FILE"
    fi
}

# Ler valor booleano atual em config/config.conf (padrão: true)
get_config_key() {
    local key="$1"
    local val
    if [ -f "$CONFIG_FILE" ]; then
        val=$(grep -E "^${key}=" "$CONFIG_FILE" | tail -n 1 | cut -d'=' -f2 | tr '[:upper:]' '[:lower:]')
        if [ "$val" = "false" ]; then
            echo "FALSE"
            return
        fi
    fi
    echo "TRUE"
}

run_zenity() {
    zenity "$@" 2>/dev/null
}

run_kdialog() {
    kdialog "$@" 2>/dev/null
}

detect_fallback_tool() {
    if command -v kdialog &> /dev/null && { [ -n "${KDE_FULL_SESSION:-}" ] || [ "${XDG_CURRENT_DESKTOP:-}" = "KDE" ]; }; then
        echo "kdialog"
    elif command -v zenity &> /dev/null; then
        echo "zenity"
    elif command -v kdialog &> /dev/null; then
        echo "kdialog"
    else
        echo "none"
    fi
}

install_zenity() {
    echo -e "${YELLOW}⚠️ Zenity não encontrado. Tentando instalar...${NC}"
    if command -v zypper &> /dev/null; then
        sudo zypper install -y zenity
    elif command -v apt &> /dev/null; then
        sudo apt install -y zenity
    elif command -v dnf &> /dev/null; then
        sudo dnf install -y zenity
    elif command -v pacman &> /dev/null; then
        sudo pacman -S --noconfirm --needed zenity
    else
        echo -e "${RED}❌ Não foi possível instalar zenity automaticamente${NC}"
        return 1
    fi
}

# Checklist interativo de seleção de categorias/ferramentas (Zenity/KDialog)
select_and_install() {
    local gui_tool="$1"
    local all_keys=(
        INSTALL_ANTIGRAVITY INSTALL_CLAUDE_CODE INSTALL_CURSOR INSTALL_OPENCODE INSTALL_GEMINI_CLI INSTALL_OLLAMA
        INSTALL_VSCODE INSTALL_COMPILERS INSTALL_DEVELOPMENT_DEPS INSTALL_JAVA INSTALL_NODEJS INSTALL_DOCKER
        INSTALL_GH_CLI INSTALL_MODERN_CLI INSTALL_ZSH_STARSHIP INSTALL_UV INSTALL_LAZYTOOLS
        INSTALL_CHROME INSTALL_BRAVE INSTALL_FIREFOX
        INSTALL_STEAM INSTALL_LUTRIS INSTALL_HEROIC INSTALL_OSU INSTALL_WINBOAT INSTALL_PROTONUP_QT INSTALL_MANGOHUD
        INSTALL_SPOTIFY INSTALL_YTDLP INSTALL_OBS_STUDIO INSTALL_DISCORD
        INSTALL_ANYDESK INSTALL_HUION_DRIVER INSTALL_WIREGUARD INSTALL_FLATPAK INSTALL_SNAP INSTALL_FUN_TOOLS
        INSTALL_SECURITY_TOOLS INSTALL_OSINT_TOOLS INSTALL_TOR_PROXYCHAINS INSTALL_SUBFINDER INSTALL_NUCLEI INSTALL_EXIFTOOL
        ENABLE_ZRAM OPTIMIZE_SWAP ENABLE_TRIM ENABLE_GAMING_OPTIMIZATIONS CONFIGURE_FIREWALL
    )

    local selected_raw=""
    if [ "$gui_tool" = "kdialog" ]; then
        local args=()
        local k state
        for k in "${all_keys[@]}"; do
            if [ "$(get_config_key "$k")" = "TRUE" ]; then
                state="on"
            else
                state="off"
            fi
            args+=("$k" "$k" "$state")
        done
        selected_raw=$(run_kdialog --title "Selecionar Ferramentas - Linux Install Scripts" \
            --separate-output \
            --checklist "Marque os programas e otimizações que deseja instalar:" \
            "${args[@]}") || return 0
    else
        selected_raw=$(run_zenity --list --checklist \
            --title="Selecionar Ferramentas - Linux Install Scripts" \
            --text="Marque as ferramentas e otimizações desejadas (suas escolhas serão salvas em config/config.conf):" \
            --width=780 --height=600 \
            --separator=$'\n' \
            --column="Instalar" --column="Chave" --column="Ferramenta / Categoria" \
            "$(get_config_key INSTALL_ANTIGRAVITY)" "INSTALL_ANTIGRAVITY" "🤖 Antigravity (Google AI CLI)" \
            "$(get_config_key INSTALL_CLAUDE_CODE)" "INSTALL_CLAUDE_CODE" "🤖 Claude Code (Anthropic CLI)" \
            "$(get_config_key INSTALL_CURSOR)" "INSTALL_CURSOR" "🤖 Cursor (Editor com IA)" \
            "$(get_config_key INSTALL_OPENCODE)" "INSTALL_OPENCODE" "🤖 OpenCode (CLI de IA open-source)" \
            "$(get_config_key INSTALL_GEMINI_CLI)" "INSTALL_GEMINI_CLI" "🤖 Gemini CLI (Google AI no terminal)" \
            "$(get_config_key INSTALL_OLLAMA)" "INSTALL_OLLAMA" "🤖 Ollama (LLMs locais)" \
            "$(get_config_key INSTALL_VSCODE)" "INSTALL_VSCODE" "💻 Visual Studio Code + Extensões" \
            "$(get_config_key INSTALL_COMPILERS)" "INSTALL_COMPILERS" "💻 Compiladores (GCC, G++, CMake, Ninja, Git)" \
            "$(get_config_key INSTALL_DEVELOPMENT_DEPS)" "INSTALL_DEVELOPMENT_DEPS" "💻 Dependências de Desenvolvimento (GTK/USB/OpenSSL)" \
            "$(get_config_key INSTALL_JAVA)" "INSTALL_JAVA" "💻 Java (OpenJDK)" \
            "$(get_config_key INSTALL_NODEJS)" "INSTALL_NODEJS" "💻 Node.js & npm" \
            "$(get_config_key INSTALL_DOCKER)" "INSTALL_DOCKER" "💻 Docker & Docker Compose" \
            "$(get_config_key INSTALL_GH_CLI)" "INSTALL_GH_CLI" "💻 GitHub CLI (gh)" \
            "$(get_config_key INSTALL_MODERN_CLI)" "INSTALL_MODERN_CLI" "💻 CLI Moderna (ripgrep, fd, fzf, bat, btop, jq, tmux)" \
            "$(get_config_key INSTALL_ZSH_STARSHIP)" "INSTALL_ZSH_STARSHIP" "💻 Zsh + Starship Prompt" \
            "$(get_config_key INSTALL_UV)" "INSTALL_UV" "💻 uv (gerenciador Python rápido)" \
            "$(get_config_key INSTALL_LAZYTOOLS)" "INSTALL_LAZYTOOLS" "💻 lazygit & lazydocker" \
            "$(get_config_key INSTALL_CHROME)" "INSTALL_CHROME" "🌐 Google Chrome" \
            "$(get_config_key INSTALL_BRAVE)" "INSTALL_BRAVE" "🌐 Brave Browser" \
            "$(get_config_key INSTALL_FIREFOX)" "INSTALL_FIREFOX" "🌐 Mozilla Firefox" \
            "$(get_config_key INSTALL_STEAM)" "INSTALL_STEAM" "🎮 Steam" \
            "$(get_config_key INSTALL_LUTRIS)" "INSTALL_LUTRIS" "🎮 Lutris" \
            "$(get_config_key INSTALL_HEROIC)" "INSTALL_HEROIC" "🎮 Heroic Games Launcher" \
            "$(get_config_key INSTALL_OSU)" "INSTALL_OSU" "🎮 osu!" \
            "$(get_config_key INSTALL_WINBOAT)" "INSTALL_WINBOAT" "🎮 WinBoat + FreeRDP" \
            "$(get_config_key INSTALL_PROTONUP_QT)" "INSTALL_PROTONUP_QT" "🎮 ProtonUp-Qt (GE-Proton via Flatpak)" \
            "$(get_config_key INSTALL_MANGOHUD)" "INSTALL_MANGOHUD" "🎮 MangoHud (Overlay de FPS/GPU)" \
            "$(get_config_key INSTALL_SPOTIFY)" "INSTALL_SPOTIFY" "🎵 Spotify" \
            "$(get_config_key INSTALL_YTDLP)" "INSTALL_YTDLP" "🎵 yt-dlp" \
            "$(get_config_key INSTALL_OBS_STUDIO)" "INSTALL_OBS_STUDIO" "🎵 OBS Studio" \
            "$(get_config_key INSTALL_DISCORD)" "INSTALL_DISCORD" "🎵 Discord (Flatpak)" \
            "$(get_config_key INSTALL_ANYDESK)" "INSTALL_ANYDESK" "🛠️ AnyDesk" \
            "$(get_config_key INSTALL_HUION_DRIVER)" "INSTALL_HUION_DRIVER" "🛠️ Driver Oficial da Huion" \
            "$(get_config_key INSTALL_WIREGUARD)" "INSTALL_WIREGUARD" "🛠️ WireGuard VPN" \
            "$(get_config_key INSTALL_FLATPAK)" "INSTALL_FLATPAK" "🛠️ Flatpak + Flathub" \
            "$(get_config_key INSTALL_SNAP)" "INSTALL_SNAP" "🛠️ Snap (snapd)" \
            "$(get_config_key INSTALL_FUN_TOOLS)" "INSTALL_FUN_TOOLS" "🛠️ Ferramentas Divertidas (fortune, cowsay, cmatrix, nyancat)" \
            "$(get_config_key INSTALL_SECURITY_TOOLS)" "INSTALL_SECURITY_TOOLS" "🛡️ Suíte de Segurança (Nmap, Wireshark, Hydra, SQLMap, Gobuster, ffuf...)" \
            "$(get_config_key INSTALL_OSINT_TOOLS)" "INSTALL_OSINT_TOOLS" "🔍 Suíte OSINT (Sherlock, theHarvester, Recon-ng, SpiderFoot, Maigret...)" \
            "$(get_config_key INSTALL_TOR_PROXYCHAINS)" "INSTALL_TOR_PROXYCHAINS" "🛡️ Tor + Proxychains" \
            "$(get_config_key INSTALL_SUBFINDER)" "INSTALL_SUBFINDER" "🛡️ Subfinder (Enumeração de subdomínios)" \
            "$(get_config_key INSTALL_NUCLEI)" "INSTALL_NUCLEI" "🛡️ Nuclei (Scanner de vulnerabilidades)" \
            "$(get_config_key INSTALL_EXIFTOOL)" "INSTALL_EXIFTOOL" "🔍 ExifTool (Metadados OSINT)" \
            "$(get_config_key ENABLE_ZRAM)" "ENABLE_ZRAM" "⚙️ Swap com zram (zstd)" \
            "$(get_config_key OPTIMIZE_SWAP)" "OPTIMIZE_SWAP" "⚙️ Sysctl de Swap idempotente (/etc/sysctl.d/)" \
            "$(get_config_key ENABLE_TRIM)" "ENABLE_TRIM" "⚙️ TRIM automático para SSDs" \
            "$(get_config_key ENABLE_GAMING_OPTIMIZATIONS)" "ENABLE_GAMING_OPTIMIZATIONS" "⚙️ Otimizações para Jogos (Mesa, Vulkan, GameMode, DXVK)" \
            "$(get_config_key CONFIGURE_FIREWALL)" "CONFIGURE_FIREWALL" "⚙️ Firewall básico (ufw / firewalld)") || return 0
    fi

    if [ -z "$selected_raw" ]; then
        return 0
    fi

    # Salvar seleções em config.conf
    local k
    for k in "${all_keys[@]}"; do
        if printf '%s\n' "$selected_raw" | grep -qxF "$k"; then
            set_config_key "$k" "true"
        else
            set_config_key "$k" "false"
        fi
    done

    echo -e "${GREEN}✓ Seleções salvas em config/config.conf. Iniciando instalação...${NC}"
    (cd "$SCRIPT_DIR" && ./auto-install.sh)

    if [ "$gui_tool" = "kdialog" ]; then
        run_kdialog --title "Instalação Concluída" --msgbox "✅ Instalação concluída!"
    else
        run_zenity --info --title="Instalação Concluída" --text="✅ Instalação concluída!" --width=420
    fi
}

show_statistics() {
    local gui_tool="$1"
    local stats=""
    if command -v lsb_release &> /dev/null; then
        stats+="• Distribuição: $(lsb_release -d | cut -f2)\n"
    else
        stats+="• Sistema: $(uname -s) $(uname -r)\n"
    fi
    stats+="• Kernel: $(uname -r)\n"
    stats+="• Usuário: $USER\n"
    stats+="• Disco livre (/): $(df -h / | tail -1 | awk '{print $4}')\n"
    stats+="• Memória disponível: $(free -h | grep Mem | awk '{print $7}')\n"
    if command -v zypper &> /dev/null; then
        stats+="• Pacotes (Zypper): $(zypper packages --installed-only | wc -l)\n"
    elif command -v dpkg-query &> /dev/null; then
        stats+="• Pacotes (APT/dpkg): $(dpkg-query -f '.\n' -W | wc -l)\n"
    elif command -v rpm &> /dev/null; then
        stats+="• Pacotes (RPM): $(rpm -qa | wc -l)\n"
    elif command -v pacman &> /dev/null; then
        stats+="• Pacotes (Pacman): $(pacman -Q | wc -l)\n"
    fi
    if command -v flatpak &> /dev/null; then
        stats+="• Aplicativos Flatpak: $(flatpak list --app | wc -l)\n"
    fi

    if [ "$gui_tool" = "kdialog" ]; then
        run_kdialog --title "Estatísticas do Sistema" --msgbox "$stats"
    else
        run_zenity --info --title="Estatísticas do Sistema" --text="$stats" --width=500 --height=320
    fi
}

uninstall_programs() {
    local gui_tool="$1"
    local confirmed=false
    if [ "$gui_tool" = "kdialog" ]; then
        if run_kdialog --title "Desinstalar Programas" --yesno "Deseja executar ./uninstall.sh para remover os programas instalados?"; then
            confirmed=true
        fi
    else
        if run_zenity --question --title="Desinstalar Programas" --text="Deseja executar ./uninstall.sh para remover os programas instalados?" --width=460; then
            confirmed=true
        fi
    fi

    if [ "$confirmed" = true ]; then
        (cd "$SCRIPT_DIR" && ./uninstall.sh)
        if [ "$gui_tool" = "kdialog" ]; then
            run_kdialog --title "Desinstalação Concluída" --msgbox "✅ Desinstalação concluída!"
        else
            run_zenity --info --title="Desinstalação Concluída" --text="✅ Desinstalação concluída!" --width=420
        fi
    fi
}

run_fallback_loop() {
    local gui_tool="$1"
    while true; do
        local choice=""
        if [ "$gui_tool" = "kdialog" ]; then
            choice=$(run_kdialog --title "Linux Install Scripts v1.3-stable" \
                --menu "Selecione uma opção:" \
                "1" "🚀 Selecionar e Instalar Ferramentas" \
                "2" "🔄 Atualizar Todo o Ambiente (--update)" \
                "3" "🩺 Diagnóstico do Ambiente (--doctor)" \
                "4" "💾 Criar Backup de Configurações" \
                "5" "📌 Criar Atalho no Menu de Aplicativos" \
                "6" "📊 Estatísticas do Sistema" \
                "7" "🗑️ Desinstalar Programas" \
                "8" "🚪 Sair") || exit 0
        else
            choice=$(run_zenity --list \
                --title="Linux Install Scripts v1.3-stable" \
                --text="Selecione uma opção:" \
                --width=580 --height=440 \
                --column="Opção" --column="Descrição" \
                "1" "🚀 Selecionar e Instalar Ferramentas (checklist)" \
                "2" "🔄 Atualizar Todo o Ambiente (--update)" \
                "3" "🩺 Diagnóstico do Ambiente (--doctor)" \
                "4" "💾 Criar Backup de Configurações" \
                "5" "📌 Criar Atalho no Menu de Aplicativos" \
                "6" "📊 Estatísticas do Sistema" \
                "7" "🗑️ Desinstalar Programas" \
                "8" "🚪 Sair") || exit 0
        fi

        case "$choice" in
            "1") select_and_install "$gui_tool" ;;
            "2")
                (cd "$SCRIPT_DIR" && ./scripts/update.sh)
                ;;
            "3")
                (cd "$SCRIPT_DIR" && ./scripts/doctor.sh)
                ;;
            "4")
                (cd "$SCRIPT_DIR" && ./backup/backup.sh create)
                ;;
            "5")
                install_desktop_entry
                ;;
            "6") show_statistics "$gui_tool" ;;
            "7") uninstall_programs "$gui_tool" ;;
            *) exit 0 ;;
        esac
    done
}

main() {
    local forced_mode=""
    case "${1:-}" in
        "--gtk") forced_mode="gtk" ;;
        "--zenity") forced_mode="zenity" ;;
        "--kdialog") forced_mode="kdialog" ;;
        "--install-desktop")
            install_desktop_entry
            exit 0
            ;;
        "--uninstall-desktop")
            uninstall_desktop_entry
            exit 0
            ;;
        "--help"|"-h")
            show_cli_help
            exit 0
            ;;
        "") ;;
        *)
            echo -e "${RED}❌ Opção inválida: $1${NC}"
            show_cli_help
            exit 1
            ;;
    esac

    echo -e "${BLUE}🖥️  Linux Install Scripts - Instalador Gráfico v1.3-stable${NC}"
    echo "============================================================"

    # Verificar se há sessão gráfica (X11 ou Wayland)
    if [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]; then
        echo -e "${RED}❌ Erro: Interface gráfica não disponível (DISPLAY/WAYLAND_DISPLAY ausentes).${NC}"
        echo "Execute em um ambiente gráfico ou use a linha de comando:"
        echo "  ./auto-install.sh    - Instalação automática"
        echo "  ./uninstall.sh       - Desinstalação"
        exit 1
    fi

    # Preferir interface moderna GTK 3 quando disponível
    if [ "$forced_mode" = "gtk" ] || [ -z "$forced_mode" ]; then
        if has_gtk_gui; then
            echo -e "${GREEN}✅ Abrindo interface moderna GTK 3 (gui/installer_gui.py)...${NC}"
            chmod +x "$GTK_APP" 2>/dev/null || true
            exec python3 "$GTK_APP"
        elif [ "$forced_mode" = "gtk" ]; then
            echo -e "${RED}❌ GTK 3 (python3-gi) não disponível neste sistema.${NC}"
            echo "   Debian/Ubuntu: sudo apt install python3-gi gir1.2-gtk-3.0"
            echo "   openSUSE:      sudo zypper install python3-gobject-Gdk typelib-1_0-Gtk-3_0"
            exit 1
        fi
    fi

    # Fallback para Zenity / KDialog
    local gui_tool=""
    if [ "$forced_mode" = "zenity" ] || [ "$forced_mode" = "kdialog" ]; then
        gui_tool="$forced_mode"
    else
        gui_tool=$(detect_fallback_tool)
    fi

    if [ "$gui_tool" = "none" ] || ! command -v "$gui_tool" &> /dev/null; then
        if install_zenity; then
            gui_tool="zenity"
        else
            echo -e "${RED}❌ Nenhuma ferramenta gráfica encontrada (GTK3, Zenity ou KDialog).${NC}"
            exit 1
        fi
    fi

    echo -e "${GREEN}✅ Usando $gui_tool (modo fallback interativo)${NC}"
    run_fallback_loop "$gui_tool"
}

main "$@"
