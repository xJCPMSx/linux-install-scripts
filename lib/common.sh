#!/bin/bash
# shellcheck disable=SC2034

# Biblioteca compartilhada - Linux Install Scripts v1.2-stable
# Fornece logging, backup automático, perfis, dry-run, OSINT, ferramentas Go/AI,
# firewall, zram/sysctl, otimizações KDE/jogos e resumo real de execução.

COMMON_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT_DIR="$(cd "$COMMON_LIB_DIR/.." && pwd)"
BASHRC="${HOME}/.bashrc"

# Estado de execução e resumo real
DRY_RUN="${DRY_RUN:-false}"
INSTALL_PROFILE="${INSTALL_PROFILE:-}"
SUMMARY_INSTALLED=()
SUMMARY_SKIPPED=()
SUMMARY_FAILED=()
LOG_ACTIVE_FILE=""

# Cores padrão
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

# ============================================
# Logging persistente com rotação
# ============================================
init_logging() {
    local prefix="${1:-install}"
    local log_dir="${LOG_DIR:-$HOME/.linux-install-scripts/logs}"
    local max_files="${LOG_MAX_FILES:-5}"

    mkdir -p "$log_dir"
    local ts
    ts=$(date +"%Y%m%d-%H%M%S")
    LOG_ACTIVE_FILE="${log_dir}/${prefix}-${ts}.log"

    # Rotação simples mantendo os N logs mais recentes
    if [ "${LOG_ROTATION:-true}" = "true" ]; then
        local count
        count=$(find "$log_dir" -maxdepth 1 -type f -name "${prefix}-*.log" 2>/dev/null | wc -l)
        if [ "$count" -ge "$max_files" ]; then
            find "$log_dir" -maxdepth 1 -type f -name "${prefix}-*.log" -printf '%T@ %p\n' 2>/dev/null \
                | sort -n \
                | head -n "$((count - max_files + 1))" \
                | cut -d' ' -f2- \
                | xargs -r rm -f 2>/dev/null || true
        fi
    fi

    # Redireciona stdout e stderr para o arquivo de log mantendo saída no terminal
    if [ "${LOGGING_INITIALIZED:-false}" != "true" ]; then
        LOGGING_INITIALIZED=true
        exec > >(tee -a "$LOG_ACTIVE_FILE") 2>&1
        echo "📝 Log da execução: $LOG_ACTIVE_FILE"
    fi
}

record_installed() { SUMMARY_INSTALLED+=("$1"); }
record_skipped()   { SUMMARY_SKIPPED+=("$1"); }
record_failed()    { SUMMARY_FAILED+=("$1"); }

print_final_summary() {
    echo ""
    echo "=========================================="
    echo "📊 Relatório Final de Execução"
    echo "=========================================="
    echo "✓ Instalados/Aplicados (${#SUMMARY_INSTALLED[@]}): ${SUMMARY_INSTALLED[*]:-nenhum}"
    echo "• Já existentes (${#SUMMARY_SKIPPED[@]}): ${SUMMARY_SKIPPED[*]:-nenhum}"
    if [ "${#SUMMARY_FAILED[@]}" -gt 0 ]; then
        echo "✗ Falhas (${#SUMMARY_FAILED[@]}): ${SUMMARY_FAILED[*]}"
    else
        echo "✓ Falhas (0): nenhuma"
    fi
    if [ -n "$LOG_ACTIVE_FILE" ]; then
        echo "📝 Log completo salvo em: $LOG_ACTIVE_FILE"
    fi
    echo "=========================================="
}

# ============================================
# Configuração, Perfis e Dry-Run
# ============================================
load_common_config() {
    local config_file="${CONFIG_OVERRIDE:-$REPO_ROOT_DIR/config/config.conf}"
    if [ ! -f "$config_file" ] && [ -f "config/config.conf" ]; then
        config_file="config/config.conf"
    fi
    if [ -f "$config_file" ]; then
        # shellcheck source=/dev/null
        source <(grep -E '^[A-Za-z_][A-Za-z0-9_]*=' "$config_file") 2>/dev/null || true
        echo "✓ Configurações carregadas de $config_file"
    else
        echo "⚠️  Arquivo de configuração não encontrado: $config_file (usando padrões)"
    fi

    if [ -n "${INSTALL_PROFILE:-}" ]; then
        apply_profile_vars "$INSTALL_PROFILE"
    fi
}

disable_all_install_flags() {
    INSTALL_ANYDESK=false
    INSTALL_SPOTIFY=false
    INSTALL_VSCODE=false
    INSTALL_CURSOR=false
    INSTALL_CHROME=false
    INSTALL_BRAVE=false
    INSTALL_FIREFOX=false
    INSTALL_JAVA=false
    INSTALL_NODEJS=false
    INSTALL_OSU=false
    INSTALL_STEAM=false
    INSTALL_LUTRIS=false
    INSTALL_HEROIC=false
    INSTALL_WINBOAT=false
    INSTALL_PROTONUP_QT=false
    INSTALL_MANGOHUD=false
    INSTALL_OBS_STUDIO=false
    INSTALL_DISCORD=false
    INSTALL_COMPILERS=false
    INSTALL_DEVELOPMENT_DEPS=false
    INSTALL_DOCKER=false
    INSTALL_YTDLP=false
    INSTALL_HUION_DRIVER=false
    INSTALL_WIREGUARD=false
    INSTALL_FLATPAK=false
    INSTALL_SNAP=false
    INSTALL_FUN_TOOLS=false
    INSTALL_GH_CLI=false
    INSTALL_MODERN_CLI=false
    INSTALL_ZSH_STARSHIP=false
    INSTALL_UV=false
    INSTALL_LAZYTOOLS=false
    INSTALL_ANTIGRAVITY=false
    INSTALL_OPENCODE=false
    INSTALL_CLAUDE_CODE=false
    INSTALL_GEMINI_CLI=false
    INSTALL_OLLAMA=false
    INSTALL_SECURITY_TOOLS=false
    INSTALL_NMAP=false
    INSTALL_WIRESHARK=false
    INSTALL_JOHN=false
    INSTALL_HYDRA=false
    INSTALL_AIRCRACK=false
    INSTALL_SQLMAP=false
    INSTALL_NIKTO=false
    INSTALL_HASHCAT=false
    INSTALL_GOBUSTER=false
    INSTALL_FFUF=false
    INSTALL_SUBFINDER=false
    INSTALL_NUCLEI=false
    INSTALL_TOR_PROXYCHAINS=false
    INSTALL_OSINT_TOOLS=false
    INSTALL_SHERLOCK=false
    INSTALL_THEHARVESTER=false
    INSTALL_RECONNG=false
    INSTALL_SPIDERFOOT=false
    INSTALL_GHUNT=false
    INSTALL_PHONEINFOGA=false
    INSTALL_MAIGRET=false
    INSTALL_HOLEHE=false
    INSTALL_EXIFTOOL=false
    ENABLE_GAMING_OPTIMIZATIONS=false
    ENABLE_GAMEMODE=false
    ENABLE_VULKAN=false
    OPTIMIZE_MEMORY_GAMING=false
}

apply_profile_vars() {
    local profile="$1"
    case "$profile" in
        full)
            echo "🎯 Perfil ativo: Completo (full)"
            ;;
        dev-ai|dev)
            echo "🎯 Perfil ativo: Desenvolvimento & IA (dev-ai)"
            disable_all_install_flags
            INSTALL_COMPILERS=true
            INSTALL_DEVELOPMENT_DEPS=true
            INSTALL_VSCODE=true
            INSTALL_CURSOR=true
            INSTALL_JAVA=true
            INSTALL_NODEJS=true
            INSTALL_DOCKER=true
            INSTALL_CHROME=true
            INSTALL_FIREFOX=true
            INSTALL_FLATPAK=true
            INSTALL_GH_CLI=true
            INSTALL_MODERN_CLI=true
            INSTALL_UV=true
            INSTALL_LAZYTOOLS=true
            INSTALL_ANTIGRAVITY=true
            INSTALL_CLAUDE_CODE=true
            INSTALL_GEMINI_CLI=true
            INSTALL_OPENCODE=true
            INSTALL_OLLAMA=true
            ENABLE_ZRAM=true
            OPTIMIZE_SWAP=true
            ENABLE_TRIM=true
            CONFIGURE_FIREWALL=true
            ;;
        gaming)
            echo "🎯 Perfil ativo: Jogos & Multimídia (gaming)"
            disable_all_install_flags
            INSTALL_STEAM=true
            INSTALL_LUTRIS=true
            INSTALL_HEROIC=true
            INSTALL_OSU=true
            INSTALL_WINBOAT=true
            INSTALL_PROTONUP_QT=true
            INSTALL_MANGOHUD=true
            INSTALL_OBS_STUDIO=true
            INSTALL_DISCORD=true
            INSTALL_SPOTIFY=true
            INSTALL_YTDLP=true
            INSTALL_HUION_DRIVER=true
            INSTALL_FLATPAK=true
            ENABLE_GAMING_OPTIMIZATIONS=true
            ENABLE_GAMEMODE=true
            ENABLE_VULKAN=true
            OPTIMIZE_MEMORY_GAMING=true
            ENABLE_ZRAM=true
            OPTIMIZE_SWAP=true
            ;;
        sec-osint|security|osint)
            echo "🎯 Perfil ativo: Segurança & OSINT (sec-osint)"
            disable_all_install_flags
            INSTALL_WIREGUARD=true
            INSTALL_SECURITY_TOOLS=true
            INSTALL_NMAP=true
            INSTALL_WIRESHARK=true
            INSTALL_JOHN=true
            INSTALL_HYDRA=true
            INSTALL_AIRCRACK=true
            INSTALL_SQLMAP=true
            INSTALL_NIKTO=true
            INSTALL_HASHCAT=true
            INSTALL_GOBUSTER=true
            INSTALL_FFUF=true
            INSTALL_SUBFINDER=true
            INSTALL_NUCLEI=true
            INSTALL_TOR_PROXYCHAINS=true
            INSTALL_OSINT_TOOLS=true
            INSTALL_SHERLOCK=true
            INSTALL_THEHARVESTER=true
            INSTALL_RECONNG=true
            INSTALL_SPIDERFOOT=true
            INSTALL_GHUNT=true
            INSTALL_PHONEINFOGA=true
            INSTALL_MAIGRET=true
            INSTALL_HOLEHE=true
            INSTALL_EXIFTOOL=true
            CONFIGURE_FIREWALL=true
            ;;
        minimal)
            echo "🎯 Perfil ativo: Mínimo (minimal)"
            disable_all_install_flags
            INSTALL_COMPILERS=true
            INSTALL_MODERN_CLI=true
            INSTALL_GH_CLI=true
            INSTALL_FIREFOX=true
            ENABLE_ZRAM=true
            OPTIMIZE_SWAP=true
            ENABLE_TRIM=true
            CONFIGURE_FIREWALL=true
            ;;
        *)
            echo -e "${RED}❌ Perfil desconhecido: $profile${NC}"
            echo "Perfis válidos: full, dev-ai, gaming, sec-osint, minimal"
            exit 1
            ;;
    esac
}

print_dry_run_plan() {
    local distro_label="${1:-Linux}"
    echo ""
    echo "=========================================="
    echo "🧪 MODO DRY-RUN (Simulação - nenhuma alteração será feita)"
    echo "=========================================="
    echo "Distribuição alvo: $distro_label"
    echo "Perfil: ${INSTALL_PROFILE:-config.conf}"
    echo ""
    local all_vars=(
        INSTALL_COMPILERS INSTALL_DEVELOPMENT_DEPS INSTALL_VSCODE INSTALL_CURSOR
        INSTALL_JAVA INSTALL_NODEJS INSTALL_DOCKER INSTALL_GH_CLI INSTALL_MODERN_CLI
        INSTALL_ZSH_STARSHIP INSTALL_UV INSTALL_LAZYTOOLS
        INSTALL_ANTIGRAVITY INSTALL_CLAUDE_CODE INSTALL_GEMINI_CLI INSTALL_OPENCODE INSTALL_OLLAMA
        INSTALL_CHROME INSTALL_BRAVE INSTALL_FIREFOX
        INSTALL_STEAM INSTALL_LUTRIS INSTALL_HEROIC INSTALL_OSU INSTALL_WINBOAT
        INSTALL_PROTONUP_QT INSTALL_MANGOHUD INSTALL_OBS_STUDIO INSTALL_DISCORD
        INSTALL_SPOTIFY INSTALL_YTDLP
        INSTALL_ANYDESK INSTALL_HUION_DRIVER INSTALL_WIREGUARD INSTALL_FLATPAK INSTALL_SNAP INSTALL_FUN_TOOLS
        INSTALL_SECURITY_TOOLS INSTALL_NMAP INSTALL_WIRESHARK INSTALL_JOHN INSTALL_HYDRA
        INSTALL_AIRCRACK INSTALL_SQLMAP INSTALL_NIKTO INSTALL_HASHCAT INSTALL_GOBUSTER
        INSTALL_FFUF INSTALL_SUBFINDER INSTALL_NUCLEI INSTALL_TOR_PROXYCHAINS
        INSTALL_OSINT_TOOLS INSTALL_SHERLOCK INSTALL_THEHARVESTER INSTALL_RECONNG
        INSTALL_SPIDERFOOT INSTALL_GHUNT INSTALL_PHONEINFOGA INSTALL_MAIGRET INSTALL_HOLEHE INSTALL_EXIFTOOL
        ENABLE_TRIM OPTIMIZE_SWAP ENABLE_ZRAM CONFIGURE_FIREWALL DISABLE_UNNECESSARY_SERVICES
        OPTIMIZE_BOOT_TIME ENABLE_GAMING_OPTIMIZATIONS ENABLE_GAMEMODE ENABLE_VULKAN
        OPTIMIZE_MEMORY_GAMING DISABLE_KDE_WALLET
    )
    local enabled=()
    local disabled=()
    local v
    for v in "${all_vars[@]}"; do
        if [ "${!v:-true}" = "true" ]; then
            enabled+=("$v")
        else
            disabled+=("$v")
        fi
    done
    echo "▶ Habilitados (${#enabled[@]}):"
    for v in "${enabled[@]}"; do
        echo "   [✓] $v"
    done
    echo ""
    echo "⏭ Desabilitados (${#disabled[@]}):"
    for v in "${disabled[@]}"; do
        echo "   [ ] $v"
    done
    echo ""
    echo "💡 Execute sem --dry-run para aplicar estas alterações."
}

run_auto_backup() {
    if [ "${BACKUP_ENABLED:-true}" = "true" ] && [ "${BACKUP_BEFORE_INSTALL:-true}" = "true" ]; then
        if [ -x "$REPO_ROOT_DIR/backup/backup.sh" ]; then
            echo "💾 Criando backup automático antes da instalação..."
            "$REPO_ROOT_DIR/backup/backup.sh" create || echo "⚠️  Backup automático falhou, continuando instalação..."
        fi
    fi
}

# ============================================
# Utilitários de ambiente e PATH
# ============================================
add_to_bashrc() {
    local line="$1"
    if ! grep -qxF "$line" "$BASHRC" 2>/dev/null; then
        echo "$line" >> "$BASHRC"
    fi
}

ensure_local_bin_path() {
    mkdir -p "$HOME/.local/bin"
    if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
        export PATH="$HOME/.local/bin:$PATH"
        add_to_bashrc "export PATH=\"$HOME/.local/bin:\$PATH\""
    fi
}

fix_npm_prefix() {
    if [ -f "$HOME/.npmrc" ]; then
        sed -i '/^prefix=/d' "$HOME/.npmrc" 2>/dev/null || true
    fi
    unset npm_config_prefix 2>/dev/null || true
    export NPM_CONFIG_PREFIX="" 2>/dev/null || true
}

clean_legacy_sysctl() {
    [ -f /etc/sysctl.conf ] || return 0
    if grep -qE '^vm\.(swappiness|vfs_cache_pressure|dirty_ratio|dirty_background_ratio)=' /etc/sysctl.conf; then
        sudo cp /etc/sysctl.conf "/etc/sysctl.conf.bak-$(date +%F)"
        sudo sed -i -E '/^vm\.(swappiness|vfs_cache_pressure|dirty_ratio|dirty_background_ratio)=(10|50|15|5)$/d' /etc/sysctl.conf
    fi
}

# ============================================
# Firewall (UFW / firewalld)
# ============================================
configure_firewall_common() {
    local mode="${1:-ufw}" # ufw ou firewalld
    if [ "${CONFIGURE_FIREWALL:-true}" != "true" ]; then
        return 0
    fi
    echo "🛡️  Configurando Firewall ($mode)..."
    if [ "$mode" = "ufw" ]; then
        if command -v ufw &> /dev/null; then
            sudo ufw default deny incoming >/dev/null 2>&1 || true
            sudo ufw default allow outgoing >/dev/null 2>&1 || true
            sudo ufw --force enable >/dev/null 2>&1 || true
            echo "✓ Firewall UFW ativado (deny incoming / allow outgoing)"
            record_installed "Firewall (UFW)"
        else
            echo "⚠️  ufw não instalado"
            record_failed "Firewall (UFW)"
        fi
    else
        if command -v firewall-cmd &> /dev/null; then
            sudo systemctl enable --now firewalld >/dev/null 2>&1 || true
            echo "✓ Firewall firewalld ativado"
            record_installed "Firewall (firewalld)"
        else
            echo "⚠️  firewalld não instalado"
            record_failed "Firewall (firewalld)"
        fi
    fi
}

# ============================================
# Ferramentas cross-distro (IA, Terminal, Go, Flatpak)
# ============================================
install_ollama_common() {
    if [ "${INSTALL_OLLAMA:-false}" != "true" ]; then
        return 0
    fi
    echo "Instalando Ollama (LLMs locais)..."
    if command -v ollama &> /dev/null; then
        echo "✓ Ollama já está instalado"
        record_skipped "Ollama"
        return 0
    fi
    if curl -fsSL https://ollama.com/install.sh | sh; then
        echo "✓ Ollama instalado com sucesso"
        record_installed "Ollama"
    else
        echo "⚠️  Falha ao instalar Ollama"
        record_failed "Ollama"
    fi
}

install_gemini_cli_common() {
    if [ "${INSTALL_GEMINI_CLI:-true}" != "true" ]; then
        return 0
    fi
    echo "Instalando Gemini CLI..."
    if command -v gemini &> /dev/null; then
        echo "✓ Gemini CLI já está instalado"
        record_skipped "Gemini CLI"
        return 0
    fi
    if command -v npm &> /dev/null; then
        fix_npm_prefix
        if npm install -g @google/gemini-cli 2>/dev/null || sudo npm install -g @google/gemini-cli 2>/dev/null; then
            echo "✓ Gemini CLI instalado com sucesso"
            record_installed "Gemini CLI"
        else
            echo "⚠️  Falha ao instalar Gemini CLI"
            record_failed "Gemini CLI"
        fi
    else
        echo "⚠️  npm não disponível para instalar Gemini CLI"
        record_failed "Gemini CLI"
    fi
}

install_opencode_cli_common() {
    if [ "${INSTALL_OPENCODE:-true}" != "true" ]; then
        return 0
    fi
    echo "Instalando OpenCode CLI..."
    if command -v opencode &> /dev/null; then
        echo "✓ OpenCode CLI já está instalado"
        record_skipped "OpenCode"
        return 0
    fi
    if command -v npm &> /dev/null; then
        fix_npm_prefix
        if npm install -g opencode-ai 2>/dev/null || npm install -g opencode 2>/dev/null || sudo npm install -g opencode-ai 2>/dev/null; then
            echo "✓ OpenCode CLI instalado com sucesso"
            record_installed "OpenCode"
        else
            echo "⚠️  Falha ao instalar OpenCode CLI"
            record_failed "OpenCode"
        fi
    else
        echo "⚠️  npm não disponível para instalar OpenCode"
        record_failed "OpenCode"
    fi
}

install_uv_common() {
    if [ "${INSTALL_UV:-true}" != "true" ]; then
        return 0
    fi
    ensure_local_bin_path
    echo "Instalando uv (gerenciador Python rápido)..."
    if command -v uv &> /dev/null; then
        echo "✓ uv já está instalado"
        record_skipped "uv"
        return 0
    fi
    if curl -LsSf https://astral.sh/uv/install.sh | sh; then
        echo "✓ uv instalado com sucesso"
        record_installed "uv"
    else
        echo "⚠️  Falha ao instalar uv"
        record_failed "uv"
    fi
}

install_starship_common() {
    if [ "${INSTALL_ZSH_STARSHIP:-false}" != "true" ]; then
        return 0
    fi
    ensure_local_bin_path
    echo "Configurando Starship prompt..."
    if command -v starship &> /dev/null; then
        echo "✓ Starship já está instalado"
        record_skipped "Starship"
    else
        if curl -sS https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"; then
            echo "✓ Starship instalado com sucesso"
            record_installed "Starship"
        else
            echo "⚠️  Falha ao instalar Starship"
            record_failed "Starship"
        fi
    fi
    if command -v starship &> /dev/null; then
        # shellcheck disable=SC2016
        add_to_bashrc 'eval "$(starship init bash)"'
        if [ -f "$HOME/.zshrc" ] && ! grep -q 'starship init zsh' "$HOME/.zshrc" 2>/dev/null; then
            # shellcheck disable=SC2016
            echo 'eval "$(starship init zsh)"' >> "$HOME/.zshrc"
        fi
    fi
}

install_go_tool_common() {
    local name="$1"
    local bin="$2"
    local pkg="$3"
    ensure_local_bin_path
    echo "Instalando ${name}..."
    if command -v "$bin" &> /dev/null; then
        echo "✓ ${name} já está instalado"
        record_skipped "$name"
    else
        if command -v go &> /dev/null; then
            if go install "$pkg"; then
                echo "✓ ${name} instalado via Go"
                record_installed "$name"
            else
                echo "⚠️  Falha ao instalar ${name} via Go"
                record_failed "$name"
            fi
        else
            echo "⚠️  Go não disponível para instalar ${name}"
            record_failed "$name"
        fi
    fi
    if [ -x "$HOME/go/bin/$bin" ]; then
        ln -sf "$HOME/go/bin/$bin" "$HOME/.local/bin/$bin"
    fi
}

install_lazytools_common() {
    if [ "${INSTALL_LAZYTOOLS:-true}" != "true" ]; then
        return 0
    fi
    install_go_tool_common "lazygit" "lazygit" "github.com/jesseduffield/lazygit@latest"
    install_go_tool_common "lazydocker" "lazydocker" "github.com/jesseduffield/lazydocker@latest"
}

install_extra_go_security_common() {
    if [ "${INSTALL_SECURITY_TOOLS:-true}" != "true" ]; then
        return 0
    fi
    if [ "${INSTALL_SUBFINDER:-true}" = "true" ]; then
        install_go_tool_common "Subfinder" "subfinder" "github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest"
    fi
    if [ "${INSTALL_NUCLEI:-true}" = "true" ]; then
        install_go_tool_common "Nuclei" "nuclei" "github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest"
    fi
}

install_flatpak_app_common() {
    local label="$1"
    local app_id="$2"
    if ! command -v flatpak &> /dev/null; then
        echo "⚠️  Flatpak não disponível para instalar $label"
        record_failed "$label"
        return 0
    fi
    if flatpak list --user 2>/dev/null | grep -q "$app_id" || sudo flatpak list 2>/dev/null | grep -q "$app_id"; then
        echo "✓ $label já está instalado (Flatpak)"
        record_skipped "$label"
        return 0
    fi
    flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
    if flatpak install --user -y flathub "$app_id"; then
        echo "✓ $label instalado via Flatpak"
        record_installed "$label"
    else
        echo "⚠️  Falha ao instalar $label via Flatpak"
        record_failed "$label"
    fi
}

install_extra_gaming_media_common() {
    if [ "${INSTALL_PROTONUP_QT:-true}" = "true" ]; then
        install_flatpak_app_common "ProtonUp-Qt" "net.davidotek.pupgui2"
    fi
    if [ "${INSTALL_DISCORD:-false}" = "true" ]; then
        if command -v discord &> /dev/null || command -v vesktop &> /dev/null; then
            echo "✓ Discord/Vesktop já está instalado"
            record_skipped "Discord"
        else
            install_flatpak_app_common "Discord" "com.discordapp.Discord"
        fi
    fi
    if [ "${INSTALL_OBS_STUDIO:-false}" = "true" ]; then
        if command -v obs &> /dev/null; then
            echo "✓ OBS Studio já está instalado"
            record_skipped "OBS Studio"
        else
            install_flatpak_app_common "OBS Studio" "com.obsproject.Studio"
        fi
    fi
}

# ============================================
# Wrapper do Sherlock (compatibilidade --output / --folderoutput na v0.16+)
# ============================================
configure_sherlock_wrapper_common() {
    local sherlock_dir="$HOME/osint-tools/sherlock"
    if [ ! -x "$sherlock_dir/venv/bin/sherlock" ]; then
        return 1
    fi

    cat > "$sherlock_dir/sherlock-run.sh" << 'EOF'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"

# Sherlock v0.16+ exige --txt para gravar arquivos com --output/-o (ou --folderoutput/-fo sem --csv/--xlsx)
has_output=false
has_folderoutput=false
has_txt=false
has_no_txt=false
has_other_format=false
skip_next=false

for arg in "$@"; do
    if [ "$skip_next" = true ]; then
        skip_next=false
        continue
    fi
    case "$arg" in
        --)
            break
            ;;
        --site|--proxy|-p|--json|-j|--timeout)
            skip_next=true
            ;;
        -o|--output)
            has_output=true
            skip_next=true
            ;;
        --output=*|-o*)
            has_output=true
            ;;
        -fo|--folderoutput)
            has_folderoutput=true
            skip_next=true
            ;;
        --folderoutput=*|-fo*)
            has_folderoutput=true
            ;;
        --txt)
            has_txt=true
            ;;
        --no-txt)
            has_no_txt=true
            ;;
        --csv|--xlsx)
            has_other_format=true
            ;;
    esac
done

if [ "$has_txt" = false ] && [ "$has_no_txt" = false ]; then
    if [ "$has_output" = true ] || { [ "$has_folderoutput" = true ] && [ "$has_other_format" = false ]; }; then
        exec "$SCRIPT_DIR/venv/bin/sherlock" --txt "$@"
    fi
fi

exec "$SCRIPT_DIR/venv/bin/sherlock" "$@"
EOF

    chmod +x "$sherlock_dir/sherlock-run.sh"
    mkdir -p "$HOME/.local/bin"
    ln -sf "$sherlock_dir/sherlock-run.sh" "$HOME/.local/bin/sherlock"
}

