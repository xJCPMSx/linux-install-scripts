#!/bin/bash

# Atualizador centralizado do Linux Install Scripts
# Versão: 1.3-stable
# Atualiza pacotes da distribuição, Flatpak, Snap, CLIs de IA (npm), pipx, uv, ferramentas Go e repos OSINT.

set -uo pipefail

DRY_RUN=false
UPDATE_SYSTEM=true
UPDATE_APPS=true

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

UPDATED_ITEMS=()
SKIPPED_ITEMS=()
FAILED_ITEMS=()

show_help() {
    echo "Uso: $0 [opções]"
    echo ""
    echo "Opções:"
    echo "  --dry-run, -n      Simula as atualizações sem modificar o sistema"
    echo "  --no-system        Pula a atualização do gerenciador de pacotes da distro"
    echo "  --system-only      Atualiza apenas pacotes do sistema operacional"
    echo "  --help, -h         Mostra esta ajuda"
}

while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run|-n) DRY_RUN=true ;;
        --no-system) UPDATE_SYSTEM=false ;;
        --system-only) UPDATE_APPS=false ;;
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
    shift
done

run_step() {
    local label="$1"
    shift
    if [ "$DRY_RUN" = true ]; then
        echo -e "  ${CYAN}[DRY-RUN]${NC} ${label}: $*"
        SKIPPED_ITEMS+=("${label} (dry-run)")
        return 0
    fi
    echo -e "${BLUE}▶ Atualizando ${label}...${NC}"
    if "$@"; then
        echo -e "  ${GREEN}✓ ${label} atualizado${NC}"
        UPDATED_ITEMS+=("$label")
    else
        echo -e "  ${YELLOW}⚠️  Falha ao atualizar ${label}${NC}"
        FAILED_ITEMS+=("$label")
    fi
}

echo -e "${CYAN}==========================================${NC}"
echo -e "${CYAN}🔄 Linux Install Scripts - Atualizador v1.3${NC}"
echo -e "${CYAN}==========================================${NC}"
if [ "$DRY_RUN" = true ]; then
    echo -e "${YELLOW}Modo simulação (--dry-run) ativo.${NC}"
fi
echo ""

# 1. Gerenciador nativo da distribuição
if [ "$UPDATE_SYSTEM" = true ]; then
    if command -v apt-get &> /dev/null; then
        run_step "APT (Debian/Ubuntu)" bash -c "sudo apt-get update && sudo apt-get upgrade -y"
    elif command -v zypper &> /dev/null; then
        if grep -qi "tumbleweed" /etc/os-release 2>/dev/null; then
            run_step "Zypper (openSUSE Tumbleweed)" bash -c "sudo zypper refresh && sudo zypper dup -y"
        else
            run_step "Zypper (openSUSE Leap)" bash -c "sudo zypper refresh && sudo zypper update -y"
        fi
    elif command -v dnf &> /dev/null; then
        run_step "DNF (Fedora/RHEL)" sudo dnf upgrade -y
    elif command -v pacman &> /dev/null; then
        run_step "Pacman (Arch Linux)" sudo pacman -Syu --noconfirm
    else
        SKIPPED_ITEMS+=("Gerenciador nativo (não detectado)")
    fi
fi

if [ "$UPDATE_APPS" = true ]; then
    # 2. Flatpak
    if command -v flatpak &> /dev/null; then
        run_step "Flatpak (usuário/sistema)" flatpak update -y
    else
        SKIPPED_ITEMS+=("Flatpak (não instalado)")
    fi

    # 3. Snap
    if command -v snap &> /dev/null; then
        run_step "Snap" sudo snap refresh
    fi

    # 4. CLIs de IA via npm (apenas os já instalados)
    if command -v npm &> /dev/null; then
        NPM_PKGS=()
        command -v claude &> /dev/null && NPM_PKGS+=("@anthropic-ai/claude-code@latest")
        command -v gemini &> /dev/null && NPM_PKGS+=("@google/gemini-cli@latest")
        command -v opencode &> /dev/null && NPM_PKGS+=("opencode-ai@latest")
        if [ "${#NPM_PKGS[@]}" -gt 0 ]; then
            if [ -w "$(npm root -g 2>/dev/null || echo /nonexistent)" ]; then
                run_step "CLIs de IA (npm)" npm install -g "${NPM_PKGS[@]}"
            else
                run_step "CLIs de IA (npm)" sudo npm install -g "${NPM_PKGS[@]}"
            fi
        else
            SKIPPED_ITEMS+=("CLIs de IA npm (nenhuma instalada)")
        fi
    fi

    # 5. pipx
    if command -v pipx &> /dev/null; then
        run_step "pipx (pacotes Python CLI)" pipx upgrade-all
    fi

    # 6. uv
    if command -v uv &> /dev/null; then
        run_step "uv" uv self update
    fi

    # 7. Ferramentas Go instaladas
    if command -v go &> /dev/null; then
        declare -A GO_TOOLS=(
            ["gobuster"]="github.com/OJ/gobuster/v3@latest"
            ["ffuf"]="github.com/ffuf/ffuf/v2@latest"
            ["subfinder"]="github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest"
            ["nuclei"]="github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest"
            ["lazygit"]="github.com/jesseduffield/lazygit@latest"
            ["lazydocker"]="github.com/jesseduffield/lazydocker@latest"
        )
        for bin in gobuster ffuf subfinder nuclei lazygit lazydocker; do
            if [ -x "$HOME/go/bin/$bin" ] || command -v "$bin" &> /dev/null; then
                run_step "Go tool: $bin" go install "${GO_TOOLS[$bin]}"
                if [ "$DRY_RUN" != true ] && [ -x "$HOME/go/bin/$bin" ]; then
                    mkdir -p "$HOME/.local/bin"
                    ln -sf "$HOME/go/bin/$bin" "$HOME/.local/bin/$bin"
                fi
            fi
        done
    fi

    # 8. Repositórios OSINT em ~/osint-tools
    if [ -d "$HOME/osint-tools" ] && command -v git &> /dev/null; then
        for repo in "$HOME/osint-tools"/*; do
            if [ -d "$repo/.git" ]; then
                name=$(basename "$repo")
                run_step "OSINT git: $name" git -C "$repo" pull --ff-only
            fi
        done
    fi
fi

echo ""
echo -e "${CYAN}==========================================${NC}"
echo -e "${CYAN}📊 Resumo da Atualização${NC}"
echo -e "${CYAN}==========================================${NC}"
echo -e "${GREEN}✓ Atualizados (${#UPDATED_ITEMS[@]}):${NC} ${UPDATED_ITEMS[*]:-nenhum}"
echo -e "${BLUE}↷ Pulados/Simulados (${#SKIPPED_ITEMS[@]}):${NC} ${SKIPPED_ITEMS[*]:-nenhum}"
echo -e "${YELLOW}⚠ Falhas (${#FAILED_ITEMS[@]}):${NC} ${FAILED_ITEMS[*]:-nenhuma}"
echo ""

if [ "${#FAILED_ITEMS[@]}" -gt 0 ]; then
    exit 1
fi
exit 0
