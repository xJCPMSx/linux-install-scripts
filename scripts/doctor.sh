#!/bin/bash

# Verificador de Saúde e Auto-Reparo (--doctor) - Linux Install Scripts v1.2-stable
# Verifica PATH, symlinks OSINT/Go, wrappers, Docker, zram, sysctl, TRIM, Firewall,
# Vulkan, GameMode, Tor e Driver Huion. Use --fix para reparar problemas comuns.

set -u

DOCTOR_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$DOCTOR_DIR/../lib/common.sh" ]; then
    # shellcheck source=/dev/null
    source "$DOCTOR_DIR/../lib/common.sh"
fi

FIX_MODE=false
for arg in "$@"; do
    case "$arg" in
        --fix|-f) FIX_MODE=true ;;
        --help|-h)
            echo "Uso: $0 [--fix]"
            echo "  --fix, -f   Repara automaticamente PATH, wrappers e symlinks quebrados em ~/.local/bin"
            exit 0
            ;;
    esac
done

OK_COUNT=0
WARN_COUNT=0
FIXED_COUNT=0

ok()    { echo "  [✓] $1"; OK_COUNT=$((OK_COUNT + 1)); }
warn()  { echo "  [!] $1"; WARN_COUNT=$((WARN_COUNT + 1)); }
fixed() { echo "  [🔧] $1"; FIXED_COUNT=$((FIXED_COUNT + 1)); }

echo "=========================================="
echo "🩺 Linux Install Scripts - Doctor"
echo "=========================================="
echo "Modo auto-reparo (--fix): $FIX_MODE"
echo ""

# 1. PATH e ~/.local/bin
echo "1. Ambiente & PATH:"
if [ -d "$HOME/.local/bin" ]; then
    ok "$HOME/.local/bin existe"
else
    if [ "$FIX_MODE" = true ]; then
        mkdir -p "$HOME/.local/bin"
        fixed "Criado diretório $HOME/.local/bin"
    else
        warn "$HOME/.local/bin não existe"
    fi
fi

if [[ ":$PATH:" == *":$HOME/.local/bin:"* ]]; then
    ok "$HOME/.local/bin está no PATH atual"
else
    if [ "$FIX_MODE" = true ]; then
        # shellcheck disable=SC2016
        if ! grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.bashrc" 2>/dev/null; then
            # shellcheck disable=SC2016
            echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
        fi
        fixed "Adicionado $HOME/.local/bin ao $HOME/.bashrc (execute: source ~/.bashrc)"
    else
        warn "$HOME/.local/bin não está no PATH atual"
    fi
fi

# 2. Wrappers e Symlinks OSINT
echo ""
echo "2. Ferramentas OSINT (symlinks globais):"
check_osint_link() {
    local name="$1"
    local target="$2"
    local link="$HOME/.local/bin/$name"
    if [ ! -e "$target" ]; then
        return 0
    fi
    if [ -x "$link" ] && [ "$(readlink -f "$link")" = "$(readlink -f "$target")" ]; then
        ok "$name -> $link"
    else
        if [ "$FIX_MODE" = true ]; then
            mkdir -p "$HOME/.local/bin"
            ln -sf "$target" "$link"
            fixed "Symlink reparado: $link -> $target"
        elif [ -e "$link" ]; then
            warn "$name em $link aponta para $(readlink -f "$link") (esperado: $target; use --fix)"
        else
            warn "$name instalado em $target mas ausente em ~/.local/bin (use --fix)"
        fi
    fi
}

if [ -x "$HOME/osint-tools/sherlock/venv/bin/sherlock" ]; then
    if ! grep -q -- '--txt' "$HOME/osint-tools/sherlock/sherlock-run.sh" 2>/dev/null; then
        if [ "$FIX_MODE" = true ]; then
            if declare -f configure_sherlock_wrapper_common > /dev/null 2>&1; then
                configure_sherlock_wrapper_common
                fixed "Wrapper sherlock-run.sh atualizado com suporte automático a --txt para --output"
            fi
        else
            warn "sherlock-run.sh desatualizado (sem --txt automático para --output; use --fix)"
        fi
    fi
    check_osint_link "sherlock" "$HOME/osint-tools/sherlock/sherlock-run.sh"
fi

if [ -x "$HOME/osint-tools/theHarvester/venv/bin/theHarvester" ]; then
    check_osint_link "theHarvester" "$HOME/osint-tools/theHarvester/venv/bin/theHarvester"
    check_osint_link "theharvester" "$HOME/osint-tools/theHarvester/venv/bin/theHarvester"
fi

if [ -x "$HOME/osint-tools/recon-ng/recon-ng-run.sh" ]; then
    check_osint_link "recon-ng" "$HOME/osint-tools/recon-ng/recon-ng-run.sh"
fi

if [ -x "$HOME/osint-tools/spiderfoot/spiderfoot-run.sh" ]; then
    check_osint_link "spiderfoot" "$HOME/osint-tools/spiderfoot/spiderfoot-run.sh"
    check_osint_link "sf" "$HOME/osint-tools/spiderfoot/spiderfoot-run.sh"
fi

if [ -x "$HOME/osint-tools/spiderfoot/spiderfoot-cli.sh" ]; then
    check_osint_link "sfcli" "$HOME/osint-tools/spiderfoot/spiderfoot-cli.sh"
fi

if [ -x "$HOME/osint-tools/phoneinfoga/phoneinfoga" ]; then
    check_osint_link "phoneinfoga" "$HOME/osint-tools/phoneinfoga/phoneinfoga"
fi

for tool in ghunt maigret holehe exiftool; do
    if command -v "$tool" &> /dev/null; then
        ok "$tool disponível ($(command -v "$tool"))"
    else
        warn "$tool não encontrado no PATH"
    fi
done

# 3. Ferramentas Go
echo ""
echo "3. Ferramentas Go (Segurança & Produtividade):"
for gbin in gobuster ffuf subfinder nuclei lazygit lazydocker; do
    if [ -x "$HOME/go/bin/$gbin" ]; then
        check_osint_link "$gbin" "$HOME/go/bin/$gbin"
    elif command -v "$gbin" &> /dev/null; then
        ok "$gbin disponível ($(command -v "$gbin"))"
    fi
done

# 4. Docker
echo ""
echo "4. Docker:"
if command -v docker &> /dev/null; then
    ok "Docker instalado ($(docker --version 2>/dev/null | head -n 1))"
    if id -nG "$USER" 2>/dev/null | grep -qw docker; then
        ok "Usuário $USER pertence ao grupo docker"
    else
        warn "Usuário $USER não está no grupo docker (execute: sudo usermod -aG docker $USER)"
    fi
    if systemctl is-active --quiet docker 2>/dev/null; then
        ok "Serviço docker ativo"
    else
        warn "Serviço docker inativo"
    fi
else
    warn "Docker não instalado"
fi

# 5. Swap zram, sysctl, TRIM e Firewall
echo ""
echo "5. Sistema, Swap & Segurança:"
if [ -f /etc/systemd/zram-generator.conf ]; then
    ok "zram-generator configurado (/etc/systemd/zram-generator.conf)"
    if command -v zramctl &> /dev/null && [ -n "$(zramctl --noheadings 2>/dev/null)" ]; then
        ok "Dispositivo zram ativo"
    else
        warn "zram-generator configurado mas dispositivo zram0 ainda não está ativo (reinicie ou rode systemctl restart systemd-zram-setup@zram0)"
    fi
else
    warn "zram não configurado"
fi

if [ -f /etc/sysctl.d/90-linux-install-scripts-swap.conf ]; then
    ok "sysctl de swap em /etc/sysctl.d/90-linux-install-scripts-swap.conf"
else
    warn "Arquivo /etc/sysctl.d/90-linux-install-scripts-swap.conf ausente"
fi

if [ -f /etc/sysctl.conf ] && grep -qE '^vm\.(swappiness|vfs_cache_pressure|dirty_ratio|dirty_background_ratio)=' /etc/sysctl.conf 2>/dev/null; then
    warn "Entradas legadas detectadas em /etc/sysctl.conf"
else
    ok "Sem entradas legadas conflitantes em /etc/sysctl.conf"
fi

if systemctl is-enabled --quiet fstrim.timer 2>/dev/null; then
    ok "fstrim.timer (TRIM SSD) habilitado"
else
    warn "fstrim.timer não habilitado"
fi

if command -v ufw &> /dev/null; then
    if sudo -n ufw status 2>/dev/null | grep -qi "Status: active"; then
        ok "Firewall UFW ativo"
    else
        ok "UFW instalado (verifique status com: sudo ufw status)"
    fi
elif command -v firewall-cmd &> /dev/null; then
    if systemctl is-active --quiet firewalld 2>/dev/null; then
        ok "Firewall firewalld ativo"
    else
        warn "firewalld instalado mas inativo"
    fi
else
    warn "Nenhum firewall (ufw/firewalld) instalado"
fi

# 6. Jogos & Drivers
echo ""
echo "6. Jogos & Drivers:"
for bin in vulkaninfo gamemoderun mangohud tor; do
    if command -v "$bin" &> /dev/null || [ -x "/usr/sbin/$bin" ]; then
        ok "$bin disponível"
    else
        warn "$bin não instalado"
    fi
done

if [ -f /usr/lib/huiontablet/huiontablet ]; then
    ok "Driver Oficial Huion instalado"
fi

echo ""
echo "=========================================="
echo "Resumo Doctor: ✓ $OK_COUNT OK | ! $WARN_COUNT avisos | 🔧 $FIXED_COUNT reparados"
echo "=========================================="

