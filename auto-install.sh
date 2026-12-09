#!/bin/bash

# Script de Detecção Automática e Instalação
# Detecta a distribuição Linux e executa o script apropriado
# Versão: 1.3-stable

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="1.3-stable"

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

DRY_RUN=false
PROFILE=""
RUN_DOCTOR=false
DOCTOR_FIX=false
RUN_BACKUP=false
RUN_UPDATE=false

show_help() {
    echo -e "${CYAN}========================================${NC}"
    echo -e "${CYAN}🚀 Auto-Install Linux Scripts v${VERSION}${NC}"
    echo -e "${CYAN}========================================${NC}"
    echo ""
    echo -e "${YELLOW}Uso: $0 [opções]${NC}"
    echo ""
    echo -e "${BLUE}Opções:${NC}"
    echo -e "${GREEN}  --dry-run, -n${NC}              Simular instalação/atualização sem modificar o sistema"
    echo -e "${GREEN}  --profile, -p <perfil>${NC}     Usar perfil (full, dev-ai, gaming, sec-osint, minimal)"
    echo -e "${GREEN}  --update, -u${NC}               Atualizar sistema, Flatpak, CLIs de IA, pipx, uv, Go e OSINT"
    echo -e "${GREEN}  --doctor [--fix]${NC}           Verificar saúde do ambiente (e auto-reparar com --fix)"
    echo -e "${GREEN}  --backup${NC}                   Criar backup das configurações antes de instalar"
    echo -e "${GREEN}  --test-detect, -t${NC}          Testar detecção de distribuição"
    echo -e "${GREEN}  --version, -v${NC}              Mostrar versão"
    echo -e "${GREEN}  --help, -h${NC}                 Mostrar esta ajuda"
    echo ""
    echo -e "${BLUE}Exemplos:${NC}"
    echo -e "${CYAN}  $0                             # Instalação completa/config.conf${NC}"
    echo -e "${CYAN}  $0 --profile dev-ai --dry-run  # Simular perfil Dev & IA${NC}"
    echo -e "${CYAN}  $0 --update                    # Atualizar todo o ambiente${NC}"
    echo -e "${CYAN}  $0 --doctor --fix              # Diagnosticar e reparar symlinks/PATH${NC}"
    echo -e "${CYAN}  $0 --backup                    # Criar snapshot de backup${NC}"
    echo ""
}

show_version() {
    echo -e "${CYAN}Auto-Install Linux Scripts v${VERSION}${NC}"
    echo -e "${BLUE}Data: $(date)${NC}"
    echo -e "${BLUE}Sistema: $(uname -s) $(uname -r)${NC}"
}

show_header() {
    echo -e "${CYAN}========================================${NC}"
    echo -e "${CYAN}🚀 Auto-Install Linux Scripts${NC}"
    echo -e "${CYAN}========================================${NC}"
    echo -e "${BLUE}📅 Data: $(date)${NC}"
    echo -e "${BLUE}🐧 Sistema: $(uname -s) $(uname -r)${NC}"
    echo -e "${BLUE}🔧 Versão: Auto-Detection v${VERSION}${NC}"
    echo ""
}

detect_distribution() {
    echo -e "${YELLOW}🔍 Detectando distribuição Linux...${NC}"

    if [ -f /etc/os-release ]; then
        # shellcheck source=/dev/null
        . /etc/os-release
        DISTRO=$ID
        DISTRO_VERSION=${VERSION_ID:-}
    elif [ -f /etc/redhat-release ]; then
        DISTRO="rhel"
        DISTRO_VERSION=""
    elif [ -f /etc/debian_version ]; then
        DISTRO="debian"
        DISTRO_VERSION=""
    else
        DISTRO="unknown"
        DISTRO_VERSION=""
    fi

    echo -e "${GREEN}✓ Distribuição detectada: $DISTRO${NC}"
    if [ -n "$DISTRO_VERSION" ]; then
        echo -e "${GREEN}✓ Versão: $DISTRO_VERSION${NC}"
    fi
    echo ""
}

run_appropriate_script() {
    local extra_args=()
    if [ "$DRY_RUN" = true ]; then
        extra_args+=("--dry-run")
    fi
    if [ -n "$PROFILE" ]; then
        extra_args+=("--profile" "$PROFILE")
    fi

    local target=""
    case "$DISTRO" in
        opensuse|opensuse-leap|opensuse-tumbleweed)
            echo -e "${BLUE}🎯 Executando script para openSUSE...${NC}"
            target="$SCRIPT_DIR/opensuse/install-programs-opensuse.sh"
            ;;
        debian|ubuntu|linuxmint|pop|elementary|zorin|kali)
            echo -e "${BLUE}🎯 Executando script para Debian/Ubuntu...${NC}"
            target="$SCRIPT_DIR/debian/install-programs-debian.sh"
            ;;
        fedora|rhel|centos|rocky|almalinux)
            echo -e "${BLUE}🎯 Executando script para Fedora/RHEL...${NC}"
            target="$SCRIPT_DIR/fedora/install-programs-fedora.sh"
            ;;
        arch|manjaro|endeavouros|cachyos)
            echo -e "${BLUE}🎯 Executando script para Arch Linux / derivados...${NC}"
            target="$SCRIPT_DIR/arch/install-programs-arch.sh"
            ;;
        *)
            echo -e "${RED}❌ Distribuição não suportada: $DISTRO${NC}"
            echo -e "${YELLOW}💡 Distribuições suportadas:${NC}"
            echo -e "${CYAN}   - Debian/Ubuntu e derivados (Mint, Pop!_OS, Elementary, Zorin, Kali)${NC}"
            echo -e "${CYAN}   - openSUSE (Leap, Tumbleweed)${NC}"
            echo -e "${CYAN}   - Fedora / RHEL / CentOS${NC}"
            echo -e "${CYAN}   - Arch Linux / Manjaro / EndeavourOS${NC}"
            exit 1
            ;;
    esac

    if [ -f "$target" ]; then
        chmod +x "$target"
        "$target" "${extra_args[@]}"
    else
        echo -e "${RED}❌ Script não encontrado: $target${NC}"
        exit 1
    fi
}

show_support_info() {
    echo ""
    echo -e "${PURPLE}📞 Suporte e Informações:${NC}"
    echo -e "${CYAN}🔗 Repositório: https://github.com/xJCPMSx/linux-install-scripts${NC}"
    echo -e "${CYAN}📋 Issues: https://github.com/xJCPMSx/linux-install-scripts/issues${NC}"
    echo -e "${CYAN}📖 Documentação: README.md${NC}"
    echo ""
}

test_detection() {
    echo -e "${CYAN}🧪 Testando detecção de distribuição...${NC}"
    echo ""
    detect_distribution
    echo -e "${GREEN}✅ Teste de detecção concluído com sucesso!${NC}"
    echo -e "${BLUE}📋 Distribuição detectada: $DISTRO${NC}"
    if [ -n "$DISTRO_VERSION" ]; then
        echo -e "${BLUE}📋 Versão: $DISTRO_VERSION${NC}"
    fi
    echo ""
}

check_sudo() {
    if ! command -v sudo &> /dev/null; then
        echo -e "${RED}❌ Erro: 'sudo' não está instalado. Este script requer privilégios de administrador.${NC}"
        exit 1
    fi
}

# Processar argumentos
while [ $# -gt 0 ]; do
    case "$1" in
        --test-detect|-t)
            test_detection
            exit 0
            ;;
        --help|-h)
            show_help
            exit 0
            ;;
        --version|-v)
            show_version
            exit 0
            ;;
        --dry-run|-n)
            DRY_RUN=true
            ;;
        --profile|-p)
            if [ -z "${2:-}" ]; then
                echo -e "${RED}❌ Informe o nome do perfil após $1${NC}"
                exit 1
            fi
            PROFILE="$2"
            shift
            ;;
        --doctor)
            RUN_DOCTOR=true
            ;;
        --fix)
            DOCTOR_FIX=true
            ;;
        --backup)
            RUN_BACKUP=true
            ;;
        --update|-u)
            RUN_UPDATE=true
            ;;
        *)
            echo -e "${RED}❌ Argumento inválido: $1${NC}"
            echo -e "${YELLOW}💡 Use --help para ver as opções disponíveis${NC}"
            exit 1
            ;;
    esac
    shift
done

if [ "$RUN_UPDATE" = true ]; then
    chmod +x "$SCRIPT_DIR/scripts/update.sh" 2>/dev/null || true
    if [ "$DRY_RUN" = true ]; then
        exec "$SCRIPT_DIR/scripts/update.sh" --dry-run
    else
        exec "$SCRIPT_DIR/scripts/update.sh"
    fi
fi

if [ "$RUN_DOCTOR" = true ]; then
    chmod +x "$SCRIPT_DIR/scripts/doctor.sh" 2>/dev/null || true
    if [ "$DOCTOR_FIX" = true ]; then
        exec "$SCRIPT_DIR/scripts/doctor.sh" --fix
    else
        exec "$SCRIPT_DIR/scripts/doctor.sh"
    fi
fi

if [ "$RUN_BACKUP" = true ]; then
    chmod +x "$SCRIPT_DIR/backup/backup.sh" 2>/dev/null || true
    exec "$SCRIPT_DIR/backup/backup.sh" create
fi

if [ "$DRY_RUN" != true ]; then
    check_sudo
    if [ "$EUID" -eq 0 ]; then
        echo -e "${YELLOW}⚠️  Aviso: Executando diretamente como root.${NC}"
        echo -e "${YELLOW}💡 É recomendado executar como usuário comum (o script pedirá sudo quando necessário).${NC}"
        echo ""
    fi
fi

show_header
detect_distribution
run_appropriate_script
show_support_info
