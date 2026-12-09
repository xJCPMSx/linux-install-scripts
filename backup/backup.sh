#!/bin/bash

# Módulo de Backup e Restauração - Linux Install Scripts v1.2-stable
# Salva configurações críticas (~/.bashrc, ~/.gitconfig, /etc/default/grub,
# /etc/sysctl.d/, zram-generator.conf, config.conf e listas de pacotes).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CONFIG_FILE="$REPO_ROOT/config/config.conf"

BACKUP_DIR="${BACKUP_DIR:-$HOME/.linux-install-scripts/backup}"
KEEP_BACKUPS="${KEEP_BACKUPS:-5}"

if [ -f "$CONFIG_FILE" ]; then
    # shellcheck source=/dev/null
    source <(grep -E '^(BACKUP_DIR|KEEP_BACKUPS)=' "$CONFIG_FILE") 2>/dev/null || true
    BACKUP_DIR="${BACKUP_DIR/\$HOME/$HOME}"
    BACKUP_DIR="${BACKUP_DIR/\$USER/$USER}"
fi

show_help() {
    echo "Uso: $0 <comando> [argumento]"
    echo ""
    echo "Comandos:"
    echo "  create           Cria um novo snapshot de configurações e listas de pacotes"
    echo "  list             Lista os backups disponíveis"
    echo "  restore <nome>   Restaura arquivos de usuário (~/.bashrc, ~/.gitconfig, config.conf)"
    echo "  stats            Mostra estatísticas dos backups"
    echo "  prune            Remove backups antigos além do limite KEEP_BACKUPS ($KEEP_BACKUPS)"
    echo "  --help, -h       Mostra esta ajuda"
}

prune_backups() {
    mkdir -p "$BACKUP_DIR"
    local count
    count=$(find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d -name "backup-*" 2>/dev/null | wc -l)
    if [ "$count" -gt "$KEEP_BACKUPS" ]; then
        local to_remove
        to_remove=$((count - KEEP_BACKUPS))
        echo "🧹 Removendo $to_remove backup(s) antigo(s) (mantendo os últimos $KEEP_BACKUPS)..."
        find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d -name "backup-*" -printf '%T@ %p\n' 2>/dev/null \
            | sort -n \
            | head -n "$to_remove" \
            | cut -d' ' -f2- \
            | while IFS= read -r dir; do
                rm -rf "$dir"
                echo "   ✓ Removido: $(basename "$dir")"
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
    if command -v rpm &> /dev/null; then
        rpm -qa --qf '%{NAME}\t%{VERSION}-%{RELEASE}\n' | sort > "$dest/packages/rpm-packages.txt" 2>/dev/null || true
    fi
    if command -v pacman &> /dev/null; then
        pacman -Qe > "$dest/packages/pacman-packages.txt" 2>/dev/null || true
    fi
    if command -v flatpak &> /dev/null; then
        flatpak list --app --columns=application,origin > "$dest/packages/flatpak-apps.txt" 2>/dev/null || true
    fi
    if command -v pipx &> /dev/null; then
        pipx list --short > "$dest/packages/pipx-packages.txt" 2>/dev/null || true
    fi

    cat > "$dest/metadata.txt" << EOF
created_at=$(date -Iseconds)
hostname=$(hostname)
user=$USER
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
    done < <(find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d -name "backup-*" 2>/dev/null | sort -r)

    if [ "$found" -eq 0 ]; then
        echo "  (nenhum backup encontrado)"
    fi
}

restore_backup() {
    local name="${1:-}"
    if [ -z "$name" ]; then
        echo "❌ Informe o nome do backup para restaurar (use '$0 list')."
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
            cp -p "$src/user/$f" "$HOME/$f"
            echo "   ✓ Restaurado: ~/$f"
        fi
    done
    if [ -f "$src/user/config.conf" ]; then
        cp -p "$src/user/config.conf" "$CONFIG_FILE"
        echo "   ✓ Restaurado: config/config.conf"
    fi
    echo "ℹ️  Arquivos de sistema (GRUB/sysctl/zram) permanecem salvos em $src/system/ para restauração manual com sudo."
    echo "✓ Restauração concluída!"
}

show_stats() {
    mkdir -p "$BACKUP_DIR"
    local count
    count=$(find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d -name "backup-*" 2>/dev/null | wc -l)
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
    restore) restore_backup "${2:-}" ;;
    stats) show_stats ;;
    prune) prune_backups ;;
    --help|-h|"") show_help ;;
    *)
        echo "❌ Comando inválido: $1"
        show_help
        exit 1
        ;;
esac
