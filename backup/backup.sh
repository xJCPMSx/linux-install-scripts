#!/bin/bash

# Módulo de Backup e Restauração - Linux Install Scripts v1.3-stable
# Salva configurações críticas (~/.bashrc, ~/.gitconfig, /etc/default/grub,
# /etc/sysctl.d/, zram-generator.conf, config.conf e listas de pacotes).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CONFIG_FILE="$REPO_ROOT/config/config.conf"

ENV_BACKUP_DIR="${BACKUP_DIR:-}"
ENV_KEEP_BACKUPS="${KEEP_BACKUPS:-}"
BACKUP_DIR="$HOME/.linux-install-scripts/backup"
KEEP_BACKUPS=5

if [ -f "$CONFIG_FILE" ]; then
    # shellcheck source=/dev/null
    source <(grep -E '^(BACKUP_DIR|KEEP_BACKUPS)=' "$CONFIG_FILE") 2>/dev/null || true
    BACKUP_DIR="${BACKUP_DIR/\$HOME/$HOME}"
    BACKUP_DIR="${BACKUP_DIR/\$USER/${USER:-$(id -un)}}"
fi

[ -n "$ENV_BACKUP_DIR" ] && BACKUP_DIR="$ENV_BACKUP_DIR"
[ -n "$ENV_KEEP_BACKUPS" ] && KEEP_BACKUPS="$ENV_KEEP_BACKUPS"

show_help() {
    echo "Uso: $0 <comando> [argumento]"
    echo ""
    echo "Comandos:"
    echo "  create                               Cria um novo snapshot de configurações e listas de pacotes"
    echo "  list                                 Lista os backups disponíveis"
    echo "  restore <nome|--latest> [opções]     Restaura arquivos de usuário (~/.bashrc, ~/.gitconfig, config.conf)"
    echo "     --packages                        Também reinstala pacotes nativos, Flatpak e pipx salvos no snapshot"
    echo "     --dry-run                         Simula a restauração sem modificar arquivos nem instalar pacotes"
    echo "  stats                                Mostra estatísticas dos backups"
    echo "  prune                                Remove backups antigos além do limite KEEP_BACKUPS ($KEEP_BACKUPS)"
    echo "  --help, -h                           Mostra esta ajuda"
}

collect_backup_dirs() {
    shopt -s nullglob
    local d
    for d in "$BACKUP_DIR"/backup-*; do
        [ -d "$d" ] && printf '%s\n' "$d"
    done
    shopt -u nullglob
}

prune_backups() {
    mkdir -p "$BACKUP_DIR"
    local dirs=()
    mapfile -t dirs < <(collect_backup_dirs | sort)
    local count="${#dirs[@]}"
    if [ "$count" -gt "$KEEP_BACKUPS" ]; then
        local to_remove=$((count - KEEP_BACKUPS))
        echo "🧹 Removendo $to_remove backup(s) antigo(s) (mantendo os últimos $KEEP_BACKUPS)..."
        local i
        for ((i = 0; i < to_remove; i++)); do
            rm -rf "${dirs[$i]}"
            echo "   ✓ Removido: $(basename "${dirs[$i]}")"
        done
    fi
}

create_backup() {
    local ts
    ts=$(date +"%Y%m%d-%H%M%S")
    local dest="$BACKUP_DIR/backup-$ts"
    mkdir -p "$dest/user" "$dest/system" "$dest/packages"

    echo "💾 Criando backup em: $dest"

    # Arquivos do usuário
    for f in "$HOME/.bashrc" "$HOME/.profile" "$HOME/.zshrc" "$HOME/.gitconfig"; do
        if [ -f "$f" ]; then
            cp -p "$f" "$dest/user/$(basename "$f")" 2>/dev/null || true
        fi
    done

    if [ -f "$CONFIG_FILE" ]; then
        cp -p "$CONFIG_FILE" "$dest/user/config.conf" 2>/dev/null || true
    fi

    # Arquivos de sistema (somente leitura)
    for f in /etc/default/grub /etc/sysctl.conf /etc/systemd/zram-generator.conf \
             /etc/sysctl.d/90-linux-install-scripts-swap.conf \
             /etc/sysctl.d/91-linux-install-scripts-gaming.conf; do
        if [ -r "$f" ]; then
            cp "$f" "$dest/system/$(basename "$f")" 2>/dev/null || true
        fi
    done

    # Listas de pacotes instalados
    if command -v dpkg-query &> /dev/null; then
        dpkg-query -W -f='${Package}\t${Version}\n' > "$dest/packages/dpkg-packages.txt" 2>/dev/null || true
    fi
    if command -v apt-mark &> /dev/null; then
        apt-mark showmanual | sort > "$dest/packages/apt-manual.txt" 2>/dev/null || true
    fi
    if command -v rpm &> /dev/null; then
        rpm -qa --qf '%{NAME}\t%{VERSION}-%{RELEASE}\n' | sort > "$dest/packages/rpm-packages.txt" 2>/dev/null || true
    fi
    if command -v dnf &> /dev/null; then
        dnf repoquery --userinstalled --qf '%{name}' 2>/dev/null | sort -u > "$dest/packages/dnf-manual.txt" || true
    fi
    if command -v pacman &> /dev/null; then
        pacman -Qe > "$dest/packages/pacman-packages.txt" 2>/dev/null || true
        pacman -Qeq > "$dest/packages/pacman-explicit.txt" 2>/dev/null || true
    fi
    if command -v flatpak &> /dev/null; then
        flatpak list --app --columns=application,origin > "$dest/packages/flatpak-apps.txt" 2>/dev/null || true
    fi
    if command -v pipx &> /dev/null; then
        pipx list --short > "$dest/packages/pipx-packages.txt" 2>/dev/null || true
    fi

    cat > "$dest/metadata.txt" << EOF
created_at=$(date -Iseconds)
hostname=$(hostname 2>/dev/null || uname -n)
user=${USER:-$(id -un)}
kernel=$(uname -r)
EOF

    prune_backups
    echo "✓ Backup concluído com sucesso: backup-$ts"
}

list_backups() {
    mkdir -p "$BACKUP_DIR"
    echo "📋 Backups disponíveis em $BACKUP_DIR:"
    local found=0
    while IFS= read -r dir; do
        [ -z "$dir" ] && continue
        found=1
        local size
        size=$(du -sh "$dir" 2>/dev/null | cut -f1)
        echo "  • $(basename "$dir") ($size)"
    done < <(collect_backup_dirs | sort -r)

    if [ "$found" -eq 0 ]; then
        echo "  (nenhum backup encontrado)"
    fi
}

restore_packages() {
    local src="$1"
    local dry_run="$2"
    echo ""
    echo "📦 Restaurando pacotes a partir de $(basename "$src")/packages/..."

    # 1. Pacotes nativos
    if command -v apt-get &> /dev/null && [ -s "$src/packages/apt-manual.txt" ]; then
        local pkgs=()
        mapfile -t pkgs < <(grep -vE '^\s*(#|$)' "$src/packages/apt-manual.txt")
        echo "  • APT (manuais): ${#pkgs[@]} pacote(s)"
        if [ "$dry_run" = true ]; then
            echo "    [DRY-RUN] sudo apt-get install -y --ignore-missing <${#pkgs[@]} pacotes>"
        elif [ "${#pkgs[@]}" -gt 0 ]; then
            sudo apt-get update && sudo apt-get install -y --ignore-missing "${pkgs[@]}" || true
        fi
    elif command -v dnf &> /dev/null && [ -s "$src/packages/dnf-manual.txt" ]; then
        local pkgs=()
        mapfile -t pkgs < <(grep -vE '^\s*(#|$)' "$src/packages/dnf-manual.txt")
        echo "  • DNF (manuais): ${#pkgs[@]} pacote(s)"
        if [ "$dry_run" = true ]; then
            echo "    [DRY-RUN] sudo dnf install -y --skip-unavailable <${#pkgs[@]} pacotes>"
        elif [ "${#pkgs[@]}" -gt 0 ]; then
            sudo dnf install -y --skip-unavailable "${pkgs[@]}" || true
        fi
    elif command -v pacman &> /dev/null && { [ -s "$src/packages/pacman-explicit.txt" ] || [ -s "$src/packages/pacman-packages.txt" ]; }; then
        local pkg_file="$src/packages/pacman-explicit.txt"
        [ -s "$pkg_file" ] || pkg_file="$src/packages/pacman-packages.txt"
        local pkgs=()
        mapfile -t pkgs < <(awk '{print $1}' "$pkg_file" | grep -vE '^\s*$')
        echo "  • Pacman (explícitos): ${#pkgs[@]} pacote(s)"
        if [ "$dry_run" = true ]; then
            echo "    [DRY-RUN] sudo pacman -S --noconfirm --needed <${#pkgs[@]} pacotes>"
        elif [ "${#pkgs[@]}" -gt 0 ]; then
            sudo pacman -S --noconfirm --needed "${pkgs[@]}" || true
        fi
    elif command -v zypper &> /dev/null && [ -s "$src/packages/rpm-packages.txt" ]; then
        local pkgs=()
        mapfile -t pkgs < <(awk '{print $1}' "$src/packages/rpm-packages.txt" | grep -vE '^\s*$')
        echo "  • Zypper/RPM: ${#pkgs[@]} pacote(s)"
        if [ "$dry_run" = true ]; then
            echo "    [DRY-RUN] sudo zypper install -y --no-confirm <${#pkgs[@]} pacotes>"
        elif [ "${#pkgs[@]}" -gt 0 ]; then
            sudo zypper install -y "${pkgs[@]}" || true
        fi
    else
        echo "  ℹ️  Nenhuma lista de pacotes nativos compatível encontrada neste snapshot."
    fi

    # 2. Flatpak
    if command -v flatpak &> /dev/null && [ -s "$src/packages/flatpak-apps.txt" ]; then
        echo "  • Flatpak:"
        while IFS=$'\t' read -r app_id origin; do
            [ -z "$app_id" ] && continue
            local remote="${origin:-flathub}"
            if [ "$dry_run" = true ]; then
                echo "    [DRY-RUN] flatpak install --user -y $remote $app_id"
            else
                flatpak install --user -y "$remote" "$app_id" || true
            fi
        done < "$src/packages/flatpak-apps.txt"
    fi

    # 3. pipx
    if command -v pipx &> /dev/null && [ -s "$src/packages/pipx-packages.txt" ]; then
        echo "  • pipx:"
        while read -r pkg _; do
            [ -z "$pkg" ] && continue
            if [ "$dry_run" = true ]; then
                echo "    [DRY-RUN] pipx install $pkg"
            else
                pipx install "$pkg" || true
            fi
        done < "$src/packages/pipx-packages.txt"
    fi
}

restore_backup() {
    local name=""
    local with_packages=false
    local dry_run=false

    while [ $# -gt 0 ]; do
        case "$1" in
            --packages|-p) with_packages=true ;;
            --dry-run|-n) dry_run=true ;;
            --latest)
                local latest_dirs=()
                mapfile -t latest_dirs < <(collect_backup_dirs | sort -r)
                if [ "${#latest_dirs[@]}" -gt 0 ]; then
                    name=$(basename "${latest_dirs[0]}")
                fi
                ;;
            *)
                if [ -z "$name" ]; then
                    name="$1"
                fi
                ;;
        esac
        shift
    done

    if [ -z "$name" ]; then
        echo "❌ Informe o nome do backup para restaurar (ou use '--latest' / '$0 list')."
        exit 1
    fi
    local src="$BACKUP_DIR/$name"
    if [ ! -d "$src" ]; then
        echo "❌ Backup não encontrado: $src"
        exit 1
    fi

    echo "♻️  Restaurando arquivos de usuário de $name..."
    for f in .bashrc .profile .zshrc .gitconfig; do
        if [ -f "$src/user/$f" ]; then
            if [ "$dry_run" = true ]; then
                echo "   [DRY-RUN] Restauraria: ~/$f"
            else
                cp -p "$src/user/$f" "$HOME/$f"
                echo "   ✓ Restaurado: ~/$f"
            fi
        fi
    done
    if [ -f "$src/user/config.conf" ]; then
        if [ "$dry_run" = true ]; then
            echo "   [DRY-RUN] Restauraria: config/config.conf"
        else
            cp -p "$src/user/config.conf" "$CONFIG_FILE"
            echo "   ✓ Restaurado: config/config.conf"
        fi
    fi

    if [ "$with_packages" = true ]; then
        restore_packages "$src" "$dry_run"
    fi

    echo "ℹ️  Arquivos de sistema (GRUB/sysctl/zram) permanecem salvos em $src/system/ para restauração manual com sudo."
    echo "✓ Restauração concluída!"
}

show_stats() {
    mkdir -p "$BACKUP_DIR"
    local dirs=()
    mapfile -t dirs < <(collect_backup_dirs)
    local count="${#dirs[@]}"
    local total_size
    total_size=$(du -sh "$BACKUP_DIR" 2>/dev/null | cut -f1)
    echo "📊 Estatísticas de Backup"
    echo "  • Diretório: $BACKUP_DIR"
    echo "  • Total de backups: $count (limite: $KEEP_BACKUPS)"
    echo "  • Espaço ocupado: $total_size"
}

case "${1:-}" in
    create) create_backup ;;
    list) list_backups ;;
    restore)
        shift
        restore_backup "$@"
        ;;
    stats) show_stats ;;
    prune) prune_backups ;;
    --help|-h|"") show_help ;;
    *)
        echo "❌ Comando inválido: $1"
        show_help
        exit 1
        ;;
esac
