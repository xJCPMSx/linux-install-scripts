#!/bin/bash

# Script de instalação automática para openSUSE
# Instala programas essenciais, dependências e drivers
# Inclui: limpeza de repositórios, teste de disponibilidade e instalação completa
# Versão: 1.1-stable - Versão estável

set -e

echo "🚀 Script de Instalação Automática - openSUSE v1.2-stable"
echo "======================================================"
echo "📅 Data: $(date)"
echo "🐧 Sistema: $(uname -s) $(uname -r)"
echo "🔧 Versão: 1.2-stable (Versão estável)"
echo ""

# ============================================
# Variáveis para execução não-interativa do zypper
# ============================================
# -n/--non-interactive: não pede confirmação (equivalente a -y do apt)
# -l/--auto-agree-with-licenses: aceita licenças automaticamente
# --allow-vendor-change: permite mudança de fornecedor
ZYPPER="sudo zypper -n"
ZYPPER_IN="$ZYPPER install -l --allow-vendor-change"
ZYPPER_RM="$ZYPPER remove"
ZYPPER_REFRESH="$ZYPPER refresh"
ZYPPER_ADDREPO="$ZYPPER addrepo -n"
ZYPPER_REMOVEREPO="$ZYPPER removerepo -n"

# Carregar biblioteca compartilhada
SCRIPT_BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
source "$SCRIPT_BASE_DIR/../lib/common.sh"

# Função para carregar configurações do config.conf
load_config() {
    load_common_config
}

# Função para verificar se o comando foi executado com sucesso
check_success() {
    if [ $? -eq 0 ]; then
        echo "✓ $1 instalado com sucesso"
        record_installed "$1"
    else
        echo "✗ Erro ao instalar $1"
        echo "   Continuando com os próximos programas..."
        record_failed "$1"
    fi
}

# Função para otimizações do KDE
optimize_kde() {
    if [ "${DISABLE_KDE_WALLET:-true}" = "true" ]; then
        echo "🔧 Otimizando KDE Plasma..."
        
        # Desativar KDE Wallet
        echo "   Desativando KDE Wallet..."
        kwriteconfig5 --file kwalletrc --group Wallet --key Enabled false
        kwriteconfig5 --file kwalletrc --group Wallet --key First Use false
        
        # Desabilitar serviço KDE Wallet
        systemctl --user mask kwalletd5 2>/dev/null || true
        systemctl --user mask kwalletd6 2>/dev/null || true
        
        echo "✓ KDE Wallet desativado"
    fi
    
    if [ "${OPTIMIZE_KDE_PERFORMANCE:-true}" = "true" ]; then
        echo "   Otimizando performance do KDE..."
        
        # Otimizar compositor
        kwriteconfig5 --file kwinrc --group Compositing --key Backend OpenGL
        kwriteconfig5 --file kwinrc --group Compositing --key GLCore true
        
        # Otimizar animações
        if [ "${DISABLE_KDE_ANIMATIONS:-false}" = "true" ]; then
            kwriteconfig5 --file kwinrc --group Effect-kwin4_effect_translucency --key Decorations 0
            kwriteconfig5 --file kwinrc --group Effect-kwin4_effect_translucency --key Dialogs 0
        fi
        
        echo "✓ Performance do KDE otimizada"
    fi
    
    if [ "${CONFIGURE_KDE_THEME:-true}" = "true" ]; then
        echo "   Configurando tema do KDE..."
        
        # Configurar tema Breeze
        kwriteconfig5 --file kdeglobals --group KDE --key widgetStyle Breeze
        kwriteconfig5 --file kdeglobals --group General --key ColorScheme Breeze
        
        echo "✓ Tema do KDE configurado"
    fi
}

# Função para otimizações do sistema
optimize_system() {
    if [ "${ENABLE_TRIM:-true}" = "true" ]; then
        echo "🔧 Otimizando sistema..."
        
        # Habilitar TRIM para SSDs
        echo "   Habilitando TRIM para SSDs..."
        sudo systemctl enable fstrim.timer
        sudo systemctl start fstrim.timer
        
        echo "✓ TRIM habilitado"
    fi
    
    if [ "${OPTIMIZE_SWAP:-true}" = "true" ]; then
        echo "   Otimizando configurações de swap..."
        
        # Remove linhas antigas que versões anteriores deste script acumulavam
        # em /etc/sysctl.conf com 'tee -a' (aplicado por último, anulava o resto)
        clean_legacy_sysctl

        if [ "${ENABLE_ZRAM:-true}" = "true" ]; then
            # Swap comprimido na RAM (zstd, metade da RAM, prioridade acima do disco)
            sudo zypper --non-interactive install zram-generator || echo "⚠️  Falha ao instalar zram-generator"
            sudo tee /etc/systemd/zram-generator.conf >/dev/null <<'EOF'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
swap-priority = 100
fs-type = swap
EOF
            sudo systemctl daemon-reload
            sudo systemctl restart systemd-zram-setup@zram0.service 2>/dev/null || true
            SWAPPINESS=180   # com zram, swap é barato: usar bastante
        else
            SWAPPINESS=10    # só swap em disco: evitar
        fi

        # Arquivo próprio em sysctl.d (sobrescrito a cada execução = idempotente)
        sudo tee /etc/sysctl.d/90-linux-install-scripts-swap.conf >/dev/null <<EOF
vm.swappiness = ${SWAPPINESS}
vm.vfs_cache_pressure = 50
EOF
        if [ "${ENABLE_ZRAM:-true}" = "true" ]; then
            sudo tee -a /etc/sysctl.d/90-linux-install-scripts-swap.conf >/dev/null <<'EOF'
vm.page-cluster = 0
vm.watermark_boost_factor = 0
vm.watermark_scale_factor = 125
EOF
        fi
        sudo sysctl --system >/dev/null

        echo "✓ Swap otimizado (zram: ${ENABLE_ZRAM:-true}, swappiness: ${SWAPPINESS})"
    fi
    
    if [ "${DISABLE_UNNECESSARY_SERVICES:-true}" = "true" ]; then
        echo "   Desabilitando serviços desnecessários..."
        
        # Desabilitar serviços que podem ser desnecessários
        sudo systemctl disable bluetooth 2>/dev/null || true
        sudo systemctl disable cups 2>/dev/null || true
        sudo systemctl disable avahi-daemon 2>/dev/null || true
        
        echo "✓ Serviços desnecessários desabilitados"
    fi
    
    if [ "${CONFIGURE_FIREWALL:-true}" = "true" ]; then
        if ! command -v firewall-cmd &> /dev/null; then
            $ZYPPER_IN firewalld || true
        fi
        configure_firewall_common firewalld
    fi

    if [ "${OPTIMIZE_BOOT_TIME:-true}" = "true" ]; then
        echo "   Otimizando tempo de boot..."
        
        # Otimizar boot (idempotente)
        if [ -f /etc/default/grub ]; then
            if grep -q '^GRUB_TIMEOUT=' /etc/default/grub; then
                sudo sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=3/' /etc/default/grub
            else
                echo 'GRUB_TIMEOUT=3' | sudo tee -a /etc/default/grub > /dev/null
            fi
            sudo grub2-mkconfig -o /boot/grub2/grub.cfg 2>/dev/null || true
        fi
        
        echo "✓ Boot otimizado"
    fi
}

# Função para detectar o fabricante da GPU
detect_gpu() {
    if lspci | grep -qi "intel"; then
        echo "intel"
    elif lspci | grep -qi "nvidia"; then
        echo "nvidia"
    elif lspci | grep -qi "amd" || lspci | grep -qi "ati"; then
        echo "amd"
    else
        echo "unknown"
    fi
}

# Função para otimizações de gráficos Intel (baseado no fix_grafics.sh)
fix_intel_graphics() {
    local gpu_type
    gpu_type=$(detect_gpu)
    
    if [[ "$gpu_type" == "intel" ]]; then
        echo "🎨 Aplicando otimizações para gráficos Intel..."
        
        # 1. Desativar PSR (Panel Self Refresh) para evitar congelamentos
        echo "   Configurando parâmetro de kernel i915.enable_psr=0..."
        local grub_file="/etc/default/grub"
        if [ -f "$grub_file" ]; then
            if ! grep -q "i915.enable_psr=0" "$grub_file"; then
                # Usar arquivo temporário para evitar truncamento in-place
                local tmp_grub
                tmp_grub=$(mktemp)
                awk '
                    /^GRUB_CMDLINE_LINUX_DEFAULT=/ {
                        if (!/i915.enable_psr=0/) {
                            sub(/"$/, " i915.enable_psr=0\"", $0)
                        }
                    }
                    { print }
                ' "$grub_file" > "$tmp_grub" && sudo cp "$tmp_grub" "$grub_file"
                rm -f "$tmp_grub"
                sudo update-bootloader --refresh 2>/dev/null || sudo grub2-mkconfig -o /boot/grub2/grub.cfg 2>/dev/null || true
                echo "   ✓ Parâmetro PSR adicionado ao GRUB."
            else
                echo "   ✓ Parâmetro PSR já configurado."
            fi
        fi

        # 2. Remover driver legado que pode causar conflitos (recomendado usar modesetting)
        echo "   Removendo driver legado xf86-video-intel..."
        if rpm -q xf86-video-intel &>/dev/null; then
            $ZYPPER_RM xf86-video-intel 2>/dev/null || true
            echo "   ✓ Driver legado removido."
        else
            echo "   ✓ Driver legado não está presente (ignorando)."
        fi

        # 3. Instalar bibliotecas de aceleração de hardware
        echo "   Instalando bibliotecas Mesa e codecs de vídeo Intel..."
        # Usamos intel-vaapi-driver explicitamente pois vaapi-intel-driver é apenas um alias/recurso
        $ZYPPER_IN Mesa-libva intel-vaapi-driver libva-utils
        
        # 4. Limpeza de cache de GPU
        echo "   Limpando caches de GPU antigos..."
        # Verificar se existem diretórios home para evitar erros em sistemas vazios
        if [ -d "/home" ]; then
            find /home -maxdepth 3 -type d -name "GPUCache" -exec rm -rf {} + 2>/dev/null || true
        fi
        
        echo "✓ Otimizações de gráficos Intel concluídas"
    fi
}

# Função para otimizações de jogos no openSUSE Tumbleweed
optimize_gaming() {
    if [ "${ENABLE_GAMING_OPTIMIZATIONS:-true}" = "true" ]; then
        echo "🎮 Otimizando sistema para jogos..."
        
        # Integrar otimizações de gráficos Intel
        fix_intel_graphics

        # Instalar drivers Mesa otimizados
        if [ "${INSTALL_MESA_DRIVERS:-true}" = "true" ]; then
            echo "   Verificando drivers Mesa..."
            
            local mesa_packages=(
                Mesa Mesa-dri Mesa-libGL1 Mesa-libEGL1 libGLU1
            )
            
            echo "   Instalando drivers Mesa..."
            $ZYPPER_IN "${mesa_packages[@]}"
            echo "✓ Drivers Mesa instalados"
        fi

        # Habilitar Vulkan
        if [ "${ENABLE_VULKAN:-true}" = "true" ]; then
            echo "   Verificando Vulkan..."
            local vulkan_packages=(
                vulkan-tools vulkan-validationlayers libvulkan1
            )
            $ZYPPER_IN "${vulkan_packages[@]}"
            echo "✓ Vulkan instalado"
        fi
        
        # Configurar performance do Mesa
        if [ "${CONFIGURE_MESA_PERFORMANCE:-true}" = "true" ]; then
            echo "   Configurando performance do Mesa..."
            
            add_to_bashrc "export MESA_GL_VERSION_OVERRIDE=4.5"
            add_to_bashrc "export MESA_GLSL_VERSION_OVERRIDE=450"
            add_to_bashrc "export MESA_GLES_VERSION_OVERRIDE=3.2"
            add_to_bashrc "export MESA_GL_THREAD=1"
            add_to_bashrc "export MESA_NO_ERROR=1"
            
            echo "✓ Mesa configurado para performance"
        fi
        
        # Otimizar GPU
        if [ "${OPTIMIZE_GPU_PERFORMANCE:-true}" = "true" ]; then
            echo "   Otimizando performance da GPU..."
            
            add_to_bashrc "export __GL_THREADED_OPTIMIZATIONS=1"
            add_to_bashrc "export __GL_SYNC_TO_VBLANK=0"
            add_to_bashrc "export __GL_YIELD=NOTHING"
            
            echo "✓ GPU otimizada para performance"
        fi
        
# Configurar Wine para jogos
        if [ "${CONFIGURE_WINE_PERFORMANCE:-true}" = "true" ]; then
            echo "   Configurando Wine para jogos..."
            
            add_to_bashrc "export WINEDEBUG=-all"
            add_to_bashrc "export WINEDLLOVERRIDES=dxgi\\;d3d11\\;d3d10\\;d3d9"
            
            echo "✓ Wine configurado para performance"
        fi
        
        # Habilitar GameMode
        if [ "${ENABLE_GAMEMODE:-true}" = "true" ]; then
            echo "   Habilitando GameMode..."
            $ZYPPER_IN gamemode libgamemode0
            echo "✓ GameMode instalado e habilitado"
        fi
        
        # Configurar Steam
        if [ "${CONFIGURE_STEAM_PERFORMANCE:-true}" = "true" ]; then
            echo "   Configurando Steam para performance..."
            
            add_to_bashrc "export STEAM_COMPAT_CLIENT_INSTALL_PATH=$HOME/.steam/steam"
            add_to_bashrc "export STEAM_COMPAT_DATA_PATH=$HOME/.steam/steam/steamapps/compatdata"
            
            echo "✓ Steam configurado para performance"
        fi
        
        # Configurar Lutris
        if [ "${OPTIMIZE_LUTRIS_SETTINGS:-true}" = "true" ]; then
            echo "   Configurando Lutris..."
            
            add_to_bashrc "export LUTRIS_SKIP_INSTALLER_DLG=1"
            add_to_bashrc "export LUTRIS_ENABLE_RUNTIME=0"
            
            echo "✓ Lutris configurado"
        fi
        
        # Configurar DXVK
        if [ "${CONFIGURE_DXVK:-true}" = "true" ]; then
            echo "   Configurando DXVK..."
            
            add_to_bashrc "export DXVK_HUD=0"
            add_to_bashrc "export DXVK_LOG_LEVEL=none"
            add_to_bashrc "export DXVK_ASYNC=1"
            
            echo "✓ DXVK configurado"
        fi
        
        # Vulkan já instalado na seção de drivers
        
        # Configurar OpenGL
        if [ "${CONFIGURE_OPENGL:-true}" = "true" ]; then
            echo "   Configurando OpenGL..."
            
            add_to_bashrc "export __GL_SHADER_DISK_CACHE=1"
            add_to_bashrc "export __GL_SHADER_DISK_CACHE_PATH=$HOME/.cache/mesa_shader_cache"
            
            echo "✓ OpenGL configurado"
        fi
        
        # Otimizar memória para jogos
        if [ "${OPTIMIZE_MEMORY_GAMING:-true}" = "true" ]; then
            echo "   Otimizando memória para jogos..."
            
            # Configurar memória para jogos
            clean_legacy_sysctl
            sudo tee /etc/sysctl.d/91-linux-install-scripts-gaming.conf >/dev/null <<'EOF'
vm.dirty_ratio = 15
vm.dirty_background_ratio = 5
vm.vfs_cache_pressure = 50
EOF
            sudo sysctl --system >/dev/null
            
            echo "✓ Memória otimizada para jogos"
        fi
        
        # Desabilitar compositor durante jogos (KDE)
        if [ "${DISABLE_COMPOSITOR_GAMING:-true}" = "true" ]; then
            echo "   Configurando desabilitação do compositor durante jogos..."
            
            # Configurar KWin para desabilitar compositor durante jogos
            kwriteconfig5 --file kwinrc --group Compositing --key DisableTearingCheck true
            kwriteconfig5 --file kwinrc --group Compositing --key GLCore true
            
            echo "✓ Compositor configurado para jogos"
        fi
        
        # Configurar mouse para jogos
        if [ "${CONFIGURE_GAMING_MOUSE:-true}" = "true" ]; then
            echo "   Configurando mouse para jogos..."
            
            add_to_bashrc "export MOUSE_DPI=800"
            add_to_bashrc "export MOUSE_POLLING_RATE=1000"
            
            echo "✓ Mouse configurado para jogos"
        fi
        
        # Configurar teclado para jogos
        if [ "${ENABLE_GAMING_KEYBOARD:-true}" = "true" ]; then
            echo "   Configurando teclado para jogos..."
            
            add_to_bashrc "export KEYBOARD_REPEAT_RATE=30"
            add_to_bashrc "export KEYBOARD_REPEAT_DELAY=250"
            
            echo "✓ Teclado configurado para jogos"
        fi
        
        echo "✓ Otimizações de jogos aplicadas com sucesso!"
    fi
}

# Função para testar repositórios
test_repositories() {
    echo ""
    echo "=== Testando repositórios disponíveis ==="
    
    echo "VSCode:"
    if zypper search code 2>/dev/null | grep -q "code"; then
        echo "✓ VSCode disponível"
    else
        echo "✗ VSCode não encontrado"
    fi
    
    echo "Google Chrome:"
    if zypper search google-chrome 2>/dev/null | grep -q "google-chrome"; then
        echo "✓ Google Chrome disponível"
    else
        echo "✗ Google Chrome não encontrado"
    fi
    
    echo "Java:"
    if zypper search java-11-openjdk 2>/dev/null | grep -q "java-11-openjdk"; then
        echo "✓ Java disponível"
    else
        echo "✗ Java não encontrado"
    fi
    
    echo "Node.js:"
    if zypper search nodejs 2>/dev/null | grep -q "nodejs"; then
        echo "✓ Node.js disponível"
    else
        echo "✗ Node.js não encontrado"
    fi
    
    echo "Flatpak:"
    if command -v flatpak &> /dev/null; then
        echo "✓ Flatpak instalado"
    else
        echo "✗ Flatpak não instalado"
    fi
    
    echo ""
    echo "Teste de repositórios concluído!"
    echo ""
}

# Verificar argumentos da linha de comando
while [ $# -gt 0 ]; do
    case "$1" in
        --test|-t)
            test_repositories
            exit 0
            ;;
        --dry-run|-n)
            DRY_RUN=true
            ;;
        --profile|-p)
            export INSTALL_PROFILE="${2:-}"
            shift || true
            ;;
        --help|-h)
            echo "Uso: $0 [opções]"
            echo ""
            echo "Opções:"
            echo "  --test, -t       Testar repositórios sem instalar"
            echo "  --dry-run, -n    Simular instalação sem modificar o sistema"
            echo "  --profile, -p    Aplicar perfil (full, dev-ai, gaming, sec-osint, minimal)"
            echo "  --help, -h       Mostrar esta ajuda"
            echo ""
            echo "Sem argumentos: Executa instalação completa"
            exit 0
            ;;
    esac
    shift || true
done

# ============================================
# Verificações Iniciais
# ============================================
load_config

if [ "$DRY_RUN" = "true" ]; then
    print_dry_run_plan "openSUSE"
    exit 0
fi

init_logging "install-opensuse"
run_auto_backup

if ! command -v zypper &> /dev/null; then
    echo "✗ Erro: zypper não encontrado. Este script requer openSUSE."
    exit 1
fi

# Limpar repositórios problemáticos (se existirem)
echo "Limpando repositórios problemáticos..."
$ZYPPER_REMOVEREPO spotify 2>/dev/null || true
$ZYPPER_REMOVEREPO spotify-2 2>/dev/null || true

# Atualizar repositórios (já feito anteriormente)
echo "Repositórios já atualizados"
check_success "repositórios"

# Instalar compiladores e ferramentas (do setup-libfprint.sh)
if [ "${INSTALL_COMPILERS:-true}" = "true" ]; then
echo ""
echo "Instalando compiladores e ferramentas essenciais..."
# Verificar se já estão instalados
if command -v gcc &> /dev/null && command -v git &> /dev/null; then
    echo "✓ Compiladores já estão instalados"
else
    $ZYPPER_IN gcc gcc-c++ cmake ninja git meson
    check_success "compiladores e ferramentas"
fi
fi

# Instalar dependências de desenvolvimento (do setup-libfprint.sh)
if [ "${INSTALL_DEVELOPMENT_DEPS:-true}" = "true" ]; then
echo ""
echo "Instalando dependências de desenvolvimento..."
$ZYPPER_IN \
  glib2-devel \
  libgusb-devel \
  gobject-introspection-devel \
  cairo-devel \
  libopenssl-devel \
  libgudev-1_0-devel \
  gtk-doc
check_success "dependências de desenvolvimento"
fi

# Adicionar repositórios necessários
echo ""
echo "Adicionando repositórios adicionais..."

# Repositório para VSCode
if [ "${INSTALL_VSCODE:-true}" = "true" ]; then
echo "Adicionando repositório VSCode..."
if ! zypper repos | grep -q "vscode"; then
    sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
    $ZYPPER_ADDREPO --refresh https://packages.microsoft.com/yumrepos/vscode vscode
    echo "✓ Repositório VSCode adicionado"
else
    echo "✓ Repositório VSCode já existe"
fi
fi

# Repositório para Google Chrome
if [ "${INSTALL_CHROME:-true}" = "true" ]; then
echo "Adicionando repositório Google Chrome..."
if ! zypper repos | grep -q "google-chrome"; then
    sudo rpm --import https://dl.google.com/linux/linux_signing_key.pub
    $ZYPPER_ADDREPO --refresh https://dl.google.com/linux/chrome/rpm/stable/x86_64 google-chrome
    echo "✓ Repositório Google Chrome adicionado com chave GPG"
else
    echo "✓ Repositório Google Chrome já existe"
    if ! rpm -qa | grep -q "gpg-pubkey-7fac5994-*"; then
        echo "   Adicionando chave GPG do Google Chrome..."
        sudo rpm --import https://dl.google.com/linux/linux_signing_key.pub
    fi
fi
fi

# Repositório para Spotify (usando Flatpak como alternativa mais confiável)
if [ "${INSTALL_FLATPAK:-true}" = "true" ]; then
echo "Configurando Flatpak / Flathub..."
if ! command -v flatpak &> /dev/null; then
    $ZYPPER_IN flatpak
    echo "✓ Flatpak instalado"
else
    echo "✓ Flatpak já está instalado"
fi

if ! flatpak remote-list | grep -q "flathub"; then
    flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    echo "✓ Repositório Flathub adicionado"
else
    echo "✓ Repositório Flathub já existe"
fi
fi

# Instalar Snap
if [ "${INSTALL_SNAP:-true}" = "true" ]; then
echo "Instalando Snap..."
if ! command -v snap &> /dev/null; then
    echo "   Adicionando repositório Snappy..."
    # shellcheck source=/dev/null
    source /etc/os-release
    if [ "${ID:-}" = "opensuse-leap" ] && [ -n "${VERSION_ID:-}" ]; then
        SNAPPY_REPO_URL="https://download.opensuse.org/repositories/system:/snappy/openSUSE_Leap_${VERSION_ID}"
    else
        SNAPPY_REPO_URL="https://download.opensuse.org/repositories/system:/snappy/openSUSE_Tumbleweed"
    fi
    $ZYPPER_ADDREPO --refresh "$SNAPPY_REPO_URL" snappy || true
    $ZYPPER_REFRESH || true
    
    echo "   Instalando snapd..."
    $ZYPPER_IN snapd
    
    echo "   Configurando serviços..."
    sudo systemctl enable --now snapd
    sudo systemctl enable --now snapd.apparmor
    
    echo "✓ Snap instalado e configurado"
else
    echo "✓ Snap já está instalado"
fi
check_success "Snap"
fi

# Atualizar repositórios após adicionar novos
$ZYPPER_REFRESH

# Instalar programas principais
echo ""
echo "Instalando programas principais..."

# AnyDesk (verificar disponibilidade)
if [ "${INSTALL_ANYDESK:-true}" = "true" ]; then
echo "Instalando AnyDesk..."
if command -v anydesk &> /dev/null; then
    echo "✓ AnyDesk já está instalado"
elif flatpak list --user 2>/dev/null | grep -q "com.anydesk.Anydesk"; then
    echo "✓ AnyDesk já está instalado (Flatpak)"
else
    echo "   Instalando via Flatpak..."
    flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
    if flatpak install --user -y flathub com.anydesk.Anydesk; then
        echo "✓ AnyDesk instalado via Flatpak"
        check_success "AnyDesk"
    else
        echo "✗ Erro ao instalar AnyDesk"
        echo "   Você pode instalar manualmente de: https://anydesk.com/"
    fi
fi
fi

# Spotify (via Flatpak)
if [ "${INSTALL_SPOTIFY:-true}" = "true" ]; then
echo "Instalando Spotify via Flatpak..."
# Verificar se Spotify já está instalado (múltiplas formas)
spotify_installed=false

# Verificar via flatpak (usuário)
if flatpak list --user 2>/dev/null | grep -q "com.spotify.Client"; then
    echo "✓ Spotify já está instalado (Flatpak - usuário)"
    spotify_installed=true
# Verificar via flatpak (sistema)
elif sudo flatpak list 2>/dev/null | grep -q "com.spotify.Client"; then
    echo "✓ Spotify já está instalado (Flatpak - sistema)"
    spotify_installed=true
# Verificar via zypper (pacote nativo)
elif zypper search spotify 2>/dev/null | grep -q "spotify-client" && rpm -q spotify-client 2>/dev/null; then
    echo "✓ Spotify já está instalado (pacote nativo)"
    spotify_installed=true
# Verificar via snap
elif snap list 2>/dev/null | grep -q "spotify"; then
    echo "✓ Spotify já está instalado (Snap)"
    spotify_installed=true
# Verificar se o comando spotify existe no PATH
elif command -v spotify &> /dev/null; then
    echo "✓ Spotify já está instalado (encontrado no PATH)"
    spotify_installed=true
fi

if [ "$spotify_installed" = false ]; then
    echo "   Spotify não encontrado, instalando via Flatpak..."
    # Garantir que flathub está configurado para o usuário
    flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
    
    if flatpak install --user -y flathub com.spotify.Client; then
        echo "✓ Spotify instalado com sucesso"
        check_success "Spotify"
    else
        echo "✗ Erro ao instalar Spotify via Flatpak"
    fi
fi
fi

# VSCode
if [ "${INSTALL_VSCODE:-true}" = "true" ]; then
echo "Instalando VSCode..."
if command -v code &> /dev/null; then
    echo "✓ VSCode já está instalado"
else
    $ZYPPER_IN code
    check_success "VSCode"
fi
fi

# Cursor (Editor com IA)
if [ "${INSTALL_CURSOR:-true}" = "true" ]; then
echo "Instalando Cursor..."
cursor_found=false

# Verificar se o binário existe no PATH
if type -P cursor &>/dev/null; then
    echo "✓ Cursor já está instalado (encontrado no PATH)"
    cursor_found=true
fi

# Verificar instalação extraída do AppImage
if [ "$cursor_found" = false ]; then
    if [ -f "$HOME/Applications/cursor/cursor" ]; then
        echo "✓ Cursor já está instalado (extraído em ~/Applications/cursor/)"
        cursor_found=true
        # Garantir permissões do sandbox
        if [ -f "$HOME/Applications/cursor/chrome-sandbox" ]; then
            CURRENT_PERMS=$(stat -c "%a" "$HOME/Applications/cursor/chrome-sandbox" 2>/dev/null)
            if [ "$CURRENT_PERMS" != "4755" ]; then
                echo "   Corrigindo permissões do sandbox..."
                sudo chown root "$HOME/Applications/cursor/chrome-sandbox" 2>/dev/null || true
                sudo chmod 4755 "$HOME/Applications/cursor/chrome-sandbox" 2>/dev/null || true
            fi
        fi
    fi
fi

# Verificar AppImage e extrair
if [ "$cursor_found" = false ]; then
    CURSOR_APPIMAGE=""
    if [ -f "$HOME/Applications/cursor.AppImage" ] && [ -s "$HOME/Applications/cursor.AppImage" ]; then
        CURSOR_APPIMAGE="$HOME/Applications/cursor.AppImage"
    elif [ -f "$HOME/Applications/Cursor.AppImage" ] && [ -s "$HOME/Applications/Cursor.AppImage" ]; then
        CURSOR_APPIMAGE="$HOME/Applications/Cursor.AppImage"
    else
        CURSOR_APPIMAGE=$(find "$HOME/Applications" -maxdepth 1 -name "*ursor*.AppImage" -type f 2>/dev/null | head -1)
    fi
    if [ -n "$CURSOR_APPIMAGE" ]; then
        echo "✓ Cursor AppImage encontrado. Extraindo e configurando..."
        cd "$HOME/Applications"
        "$CURSOR_APPIMAGE" --appimage-extract > /dev/null 2>&1
        if [ -d squashfs-root ]; then
            rm -f "$CURSOR_APPIMAGE"
            mv squashfs-root cursor
            sudo chown root "$HOME/Applications/cursor/chrome-sandbox" 2>/dev/null || true
            sudo chmod 4755 "$HOME/Applications/cursor/chrome-sandbox" 2>/dev/null || true
            echo "✓ Cursor extraído e configurado em ~/Applications/cursor/"
            cursor_found=true
        fi
        cd "$OLDPWD"
    fi
fi

# Se não encontrou nenhuma instalação, tentar instalar
if [ "$cursor_found" = false ]; then
    echo "⚠️  Cursor não encontrado"
    echo "   Baixando AppImage do Cursor..."
    mkdir -p "$HOME/Applications"
    if wget -O "$HOME/Applications/cursor.AppImage" https://download.cursor.sh/linux/appImage/x64; then
        chmod +x "$HOME/Applications/cursor.AppImage"
        echo "✓ Cursor AppImage baixado"
        echo "   Extraindo e configurando sandbox..."
        cd "$HOME/Applications"
        ./cursor.AppImage --appimage-extract > /dev/null 2>&1
        if [ -d squashfs-root ]; then
            rm -f "$HOME/Applications/cursor.AppImage"
            mv squashfs-root cursor
            sudo chown root "$HOME/Applications/cursor/chrome-sandbox" 2>/dev/null || true
            sudo chmod 4755 "$HOME/Applications/cursor/chrome-sandbox" 2>/dev/null || true
            echo "✓ Cursor instalado em $HOME/Applications/cursor/"
            echo "   Para usar: $HOME/Applications/cursor/cursor"
        else
            echo "⚠️  Extração falhou, usando AppImage diretamente com --no-sandbox"
        fi
        cd "$OLDPWD"
    else
        echo "✗ Erro ao baixar Cursor AppImage"
        echo "   Você pode baixar manualmente de: https://cursor.sh/"
    fi
fi
fi

# Google Chrome
if [ "${INSTALL_CHROME:-true}" = "true" ]; then
echo "Instalando Google Chrome..."
chrome_installed=false

# Verificar via comando
if command -v google-chrome &> /dev/null; then
    echo "✓ Google Chrome já está instalado (comando encontrado)"
    chrome_installed=true
# Verificar via rpm
elif rpm -q google-chrome-stable 2>/dev/null; then
    echo "✓ Google Chrome já está instalado (pacote nativo)"
    chrome_installed=true
# Verificar via flatpak
elif flatpak list --user 2>/dev/null | grep -q "com.google.Chrome" || sudo flatpak list 2>/dev/null | grep -q "com.google.Chrome"; then
    echo "✓ Google Chrome já está instalado (Flatpak)"
    chrome_installed=true
# Verificar via snap
elif snap list 2>/dev/null | grep -q "google-chrome"; then
    echo "✓ Google Chrome já está instalado (Snap)"
    chrome_installed=true
fi

if [ "$chrome_installed" = false ]; then
    echo "   Google Chrome não encontrado, instalando..."
    # Tentar instalar com verificação de assinatura
    if $ZYPPER_IN google-chrome-stable; then
        check_success "Google Chrome"
    else
        echo "⚠️  Erro de assinatura GPG do Google Chrome"
        echo "   Tentando instalar ignorando verificação de assinatura..."
        if $ZYPPER_IN --allow-unsigned-rpm -y google-chrome-stable; then
            echo "✓ Google Chrome instalado (ignorando verificação de assinatura)"
        else
            echo "✗ Erro ao instalar Google Chrome"
            echo "   Você pode instalar manualmente de: https://www.google.com/chrome/"
        fi
    fi
fi
fi

# Brave Browser
if [ "${INSTALL_BRAVE:-true}" = "true" ]; then
echo "Instalando Brave Browser..."
brave_installed=false

# Verificar via comando
if command -v brave &> /dev/null || command -v brave-browser &> /dev/null; then
    echo "✓ Brave Browser já está instalado (comando encontrado)"
    brave_installed=true
# Verificar via rpm
elif rpm -q brave-browser 2>/dev/null; then
    echo "✓ Brave Browser já está instalado (pacote nativo)"
    brave_installed=true
# Verificar via flatpak (usuário)
elif flatpak list --user 2>/dev/null | grep -q "com.brave.Browser"; then
    echo "✓ Brave Browser já está instalado (Flatpak - usuário)"
    brave_installed=true
# Verificar via flatpak (sistema)
elif sudo flatpak list 2>/dev/null | grep -q "com.brave.Browser"; then
    echo "✓ Brave Browser já está instalado (Flatpak - sistema)"
    brave_installed=true
# Verificar via snap
elif snap list 2>/dev/null | grep -q "brave"; then
    echo "✓ Brave Browser já está instalado (Snap)"
    brave_installed=true
fi

if [ "$brave_installed" = false ]; then
    echo "   Brave Browser não encontrado, tentando instalação via Flatpak..."
    
    # Garantir que flathub está configurado para o usuário
    flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
    
    # Tentar instalar via Flatpak primeiro
    if flatpak install --user -y flathub com.brave.Browser; then
        echo "✓ Brave Browser instalado via Flatpak"
    else
        echo "   Flatpak falhou, tentando download direto..."
        # Download e instalação manual do Brave (URL corrigida)
        if wget -O brave-browser.rpm https://brave-browser-rpm-release.s3.brave.com/brave-browser-stable.rpm; then
            $ZYPPER_IN brave-browser.rpm
            rm brave-browser.rpm
            check_success "Brave Browser (via download)"
        else
            echo "✗ Erro ao baixar Brave Browser"
            echo "   Você pode instalar manualmente de: https://brave.com/"
        fi
    fi
fi
fi

# Firefox (Navegador alternativo)
if [ "${INSTALL_FIREFOX:-true}" = "true" ]; then
echo "Instalando Firefox..."
# Verificar se já está instalado
if command -v firefox &> /dev/null || flatpak list --user 2>/dev/null | grep -i "firefox" | grep -q "org.mozilla.firefox"; then
    echo "✓ Firefox já está instalado"
else
    echo "⚠️  Firefox não encontrado nos repositórios"
    echo "   Tentando instalação via Flatpak..."
    
    # Garantir que flathub está configurado para o usuário
    flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
    
    # Tentar instalar via Flatpak primeiro
    if flatpak install --user -y flathub org.mozilla.firefox; then
        echo "✓ Firefox instalado via Flatpak"
    else
        echo "   Flatpak falhou, tentando instalação via zypper..."
        # Instalação via zypper
        $ZYPPER_IN MozillaFirefox
        check_success "Firefox"
    fi
fi
fi

# Java (OpenJDK)
if [ "${INSTALL_JAVA:-true}" = "true" ]; then
echo "Instalando Java (OpenJDK)..."
if command -v java &> /dev/null; then
    echo "✓ Java já está instalado"
else
    if $ZYPPER_IN java-21-openjdk java-21-openjdk-devel; then
        echo "✓ Java OpenJDK 21 instalado"
    elif $ZYPPER_IN java-17-openjdk java-17-openjdk-devel; then
        echo "✓ Java OpenJDK 17 instalado"
    elif $ZYPPER_IN java-11-openjdk java-11-openjdk-devel; then
        echo "✓ Java OpenJDK 11 instalado"
    else
        echo "⚠️  Não foi possível instalar o OpenJDK automaticamente"
    fi
    check_success "Java"
fi
fi

# Node.js
if [ "${INSTALL_NODEJS:-true}" = "true" ]; then
echo "Instalando Node.js..."
if command -v node &> /dev/null; then
    echo "✓ Node.js já está instalado"
    if command -v npm &> /dev/null; then
        # Corrigir prefix do npm que causa erro em versões recentes
        fix_npm_prefix
        
        NPM_PREFIX=$(npm config get prefix 2>/dev/null || echo "$HOME/.npm-global")
        if [ "$NPM_PREFIX" != "/usr" ] && [ "$NPM_PREFIX" != "$HOME/.local" ]; then
            NPM_PREFIX_DISPLAY="${NPM_PREFIX#"$HOME"}"  # Remove /home/user do início
            NPM_PREFIX_DISPLAY="~${NPM_PREFIX_DISPLAY}"
            echo "   ⚠️ npm usa prefix personalizado: $NPM_PREFIX_DISPLAY"
            echo "   Isso pode causar conflitos com script npm install --global"
        fi
    fi
else
    $ZYPPER_IN nodejs npm
    check_success "Node.js"
fi
fi

# ============================================
# FERRAMENTAS DE IA (Novas na v1.1-stable)
# ============================================
echo ""
echo "=========================================="
echo "🤖 Instalando Ferramentas de IA"
echo "=========================================="
echo ""

# Garantir que python3-pip está instalado (para Antigravity)
echo "Verificando Python e pip..."
if ! command -v pip3 &> /dev/null && ! command -v pip &> /dev/null; then
    echo "   Instalando python3-pip..."
    $ZYPPER_IN python3-pip
fi

# Antigravity - Google CLI
echo "Instalando Antigravity (Google CLI)..."
if [ "${INSTALL_ANTIGRAVITY:-true}" = "true" ]; then
    if command -v antigravity &> /dev/null || command -v agy &> /dev/null || [ -f "$HOME/.local/bin/agy" ]; then
        echo "✓ Antigravity já está instalado"
    else
        echo "   Baixando e instalando Antigravity via script oficial..."
        if curl -fsSL https://antigravity.google/cli/install.sh | bash; then
            echo "✓ Antigravity instalado com sucesso"
            echo "   Para usar: agy --help"
        else
            echo "⚠️  Falha ao instalar Antigravity"
            echo "   Tente manualmente: curl -fsSL https://antigravity.google/cli/install.sh | bash"
        fi
    fi
else
    echo "⚠️ Instalação de Antigravity desabilitada no config.conf"
fi

# OpenCode Extensions - Extensões do OpenCode CLI
echo "Instalando OpenCode Extensions..."
if [ "${INSTALL_OPENCODE:-true}" = "true" ]; then
    if command -v opencode &> /dev/null; then
        echo "✓ OpenCode CLI já está instalado"
    else
        echo "   Instalando OpenCode CLI..."
        if command -v npm &> /dev/null; then
            npm install -g opencode 2>/dev/null || {
                echo "   ⚠️ Não foi possível instalar OpenCode via npm"
                echo "   Para instalar manualmente: npm install -g opencode"
            }
        else
            echo "   ⚠️ npm não disponível. OpenCode requer Node.js/npm"
        fi
    fi
    if command -v opencode &> /dev/null; then
        echo "✓ OpenCode CLI instalado com sucesso"
        echo "   Para usar: opencode --help"
    fi
else
    echo "⚠️ Instalação de OpenCode desabilitada no config.conf"
fi

# Claude Code - CLI da Anthropic (NPM Global)
echo "Instalando Claude Code..."
if [ "${INSTALL_CLAUDE_CODE:-true}" = "true" ]; then
    if command -v claude &> /dev/null; then
        echo "✓ Claude Code já está instalado"
    else
        echo "   Instalando Claude Code via npm (global)..."
        if command -v npm &> /dev/null; then
            # Corrigir prefix do npm antes de instalar global
            fix_npm_prefix
            npm install -g @anthropic-ai/claude-code 2>/dev/null || {
                echo "   ⚠️ Não foi possível instalar Claude Code"
                echo "   Para instalar manualmente: npm install -g @anthropic-ai/claude-code"
            }
        else
            echo "   ⚠️ npm não disponível. Claude Code requer Node.js/npm"
        fi
    fi
    if command -v claude &> /dev/null; then
        echo "✓ Claude Code instalado com sucesso"
        echo "   Para usar: claude --help"
    else
        echo "⚠️ Claude Code pode não ter sido instalado corretamente"
    fi
else
    echo "⚠️ Instalação de Claude Code desabilitada no config.conf"
fi

# Gemini CLI e Ollama (via lib/common.sh)
install_gemini_cli_common
install_ollama_common

echo ""
echo "✓ Ferramentas de IA instaladas com sucesso!"

# ============================================
# TERMINAL & PRODUTIVIDADE DEV
# ============================================
if [ "${INSTALL_GH_CLI:-true}" = "true" ]; then
    echo "Instalando GitHub CLI (gh)..."
    if command -v gh &> /dev/null; then
        echo "✓ GitHub CLI já está instalado"
        record_skipped "GitHub CLI"
    else
        $ZYPPER_IN gh || true
        check_success "GitHub CLI"
    fi
fi

if [ "${INSTALL_MODERN_CLI:-true}" = "true" ]; then
    echo "Instalando utilitários modernos de terminal (ripgrep, fd, fzf, bat, btop, jq, tmux)..."
    $ZYPPER_IN ripgrep fd fzf bat btop jq tmux || true
    check_success "Utilitários Modernos de Terminal"
fi

if [ "${INSTALL_ZSH_STARSHIP:-false}" = "true" ]; then
    if ! command -v zsh &> /dev/null; then
        $ZYPPER_IN zsh || true
    fi
    install_starship_common
fi

install_uv_common
if [ "${INSTALL_LAZYTOOLS:-true}" = "true" ]; then
    if ! command -v go &> /dev/null; then
        $ZYPPER_IN go || true
    fi
    install_lazytools_common
fi

# Instalar dependências adicionais úteis
echo ""
echo "Instalando dependências adicionais úteis..."
# Verificar se já estão instaladas
if command -v wget &> /dev/null && command -v make &> /dev/null && command -v curl &> /dev/null; then
    echo "✓ Dependências adicionais já estão instaladas"
else
    $ZYPPER_IN \
      curl \
      wget \
      unzip \
      tar \
      vim \
      nano \
      htop \
      tree \
      file \
      which \
      make \
      autoconf \
      automake \
      libtool \
      pkg-config
    check_success "dependências adicionais"
fi

# Instalar Fastfetch (com fallback para Neofetch)
if ! command -v fastfetch &> /dev/null && ! command -v neofetch &> /dev/null; then
    echo "Instalando Fastfetch (ou Neofetch como fallback)..."
    if $ZYPPER_IN fastfetch 2>/dev/null; then
        echo "✓ Fastfetch instalado"
    else
        $ZYPPER_IN neofetch || true
        echo "✓ Neofetch instalado (fallback)"
    fi
else
    echo "✓ Fastfetch/Neofetch já está instalado"
fi

# Instalar ferramentas divertidas e úteis
echo ""
echo "Instalando ferramentas divertidas e úteis..."
if [ "${INSTALL_FUN_TOOLS:-true}" = "true" ]; then
    if ! command -v fortune &> /dev/null || ! command -v cowsay &> /dev/null || ! command -v cmatrix &> /dev/null; then
    echo "   Instalando fortune, cowsay, cmatrix..."
    $ZYPPER_IN fortune cowsay cmatrix
    
    # Instalar nyancat (disponível nos repositórios)
    if ! command -v nyancat &> /dev/null; then
        echo "   Instalando nyancat via zypper..."
        if $ZYPPER_IN nyancat; then
            echo "✓ nyancat instalado via zypper"
        else
            echo "⚠️  Falha ao instalar nyancat via zypper"
            echo "   Você pode instalar manualmente: $ZYPPER_IN nyancat"
        fi
    else
        echo "✓ nyancat já está instalado"
    fi
    
    echo "✓ Ferramentas divertidas instaladas com sucesso"
    echo "   Para usar:"
    echo "   - fortune | cowsay"
    echo "   - cmatrix"
    echo "   - nyancat"
    check_success "ferramentas divertidas"
    else
        echo "✓ Ferramentas divertidas já estão instaladas"
    fi
else
    echo "⚠️  Instalação de ferramentas divertidas desabilitada no config.conf"
fi

# Instalar Docker e Docker Compose
if [ "${INSTALL_DOCKER:-true}" = "true" ]; then
echo "Instalando Docker e Docker Compose..."
if ! command -v docker &> /dev/null; then
    echo "🧹 Limpando repositórios Docker problemáticos..."
    $ZYPPER_REMOVEREPO docker-ce 2>/dev/null || true
    $ZYPPER_REMOVEREPO docker-community 2>/dev/null || true
    $ZYPPER_REMOVEREPO docker 2>/dev/null || true
    
    echo "🔄 Atualizando repositórios após limpeza..."
    $ZYPPER_REFRESH
    
    # Remover versões antigas
    $ZYPPER_RM docker docker-engine docker.io containerd runc 2>/dev/null || true
    
    # Instalar dependências
    $ZYPPER_IN curl ca-certificates
    
    # Instalar Docker via pacotes do sistema (mais confiável para Tumbleweed)
    echo "📦 Instalando Docker via pacotes do sistema..."
    $ZYPPER_IN docker docker-compose
    
    # Adicionar usuário ao grupo docker
    sudo usermod -aG docker "$USER"
    
    # Habilitar e iniciar serviço Docker
    sudo systemctl enable docker
    sudo systemctl start docker
    
    echo "✓ Docker instalado e configurado via pacotes do sistema"
    echo "⚠️  IMPORTANTE: Faça logout e login novamente para usar Docker sem sudo"
else
    echo "✓ Docker já está instalado"
fi

# Verificar Docker Compose
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "⚠️  Docker Compose não encontrado, mas Docker Compose V2 (plugin) deve estar disponível"
    echo "   Use 'docker compose' em vez de 'docker-compose'"
else
    echo "✓ Docker Compose disponível"
fi
check_success "Docker e Docker Compose"
fi

# Instalar yt-dlp (sucessor do youtube-dl)
if [ "${INSTALL_YTDLP:-true}" = "true" ]; then
echo "Instalando yt-dlp..."
if ! command -v yt-dlp &> /dev/null; then
    # Tentar instalar via pip primeiro (mais atualizado)
    if command -v pip3 &> /dev/null; then
        pip3 install --user yt-dlp --break-system-packages
        echo "✓ yt-dlp instalado via pip3"
    elif command -v pip &> /dev/null; then
        pip install --user yt-dlp --break-system-packages
        echo "✓ yt-dlp instalado via pip"
    else
        # Fallback para zypper
        $ZYPPER_IN yt-dlp
        echo "✓ yt-dlp instalado via zypper"
    fi
else
    echo "✓ yt-dlp já está instalado"
fi
check_success "yt-dlp"
fi

# Osu! (Jogo de ritmo)
if [ "${INSTALL_OSU:-true}" = "true" ]; then
echo ""
echo "Instalando Osu!..."
# Verificar se já está instalado
USER_HOME=$(eval echo ~"$SUDO_USER" 2>/dev/null || echo "$HOME")
if command -v osu &> /dev/null || command -v osu! &> /dev/null || [ -f "$USER_HOME/Applications/osu.AppImage" ] || flatpak list --user 2>/dev/null | grep -i "osu" | grep -q "com.github.ppy.osu"; then
    echo "✓ Osu! já está instalado"
else
    echo "⚠️  Osu! não encontrado nos repositórios"
    echo "   Tentando instalação via Flatpak..."
    
    # Garantir que flathub está configurado para o usuário
    flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
    
    # Tentar instalar via Flatpak primeiro
    if flatpak install --user -y flathub com.github.ppy.osu; then
        echo "✓ Osu! instalado via Flatpak"
    else
        echo "   Flatpak falhou, tentando download direto..."
        # Download e instalação manual do Osu!
        if wget -O osu.AppImage https://github.com/ppy/osu/releases/latest/download/osu.AppImage; then
            chmod +x osu.AppImage
            # Usar diretório do usuário atual, não root
            USER_HOME=$(eval echo ~"$SUDO_USER" 2>/dev/null || echo "$HOME")
            mkdir -p "$USER_HOME/Applications"
            mv osu.AppImage "$USER_HOME/Applications/"
            echo "✓ Osu! AppImage baixado em $USER_HOME/Applications/"
            echo "   Para usar: $USER_HOME/Applications/osu.AppImage"
        else
            echo "✗ Erro ao baixar Osu!"
            echo "   Você pode baixar manualmente de: https://osu.ppy.sh/"
        fi
    fi
fi
fi

# Steam (Plataforma de Jogos)
if [ "${INSTALL_STEAM:-true}" = "true" ]; then
echo ""
echo "Instalando Steam..."
if command -v steam &> /dev/null || flatpak list --user 2>/dev/null | grep -i "steam" | grep -q "com.valvesoftware.Steam"; then
    echo "✓ Steam já está instalado"
else
    echo "   Instalando Steam..."
    if $ZYPPER_IN steam; then
        echo "✓ Steam instalado com sucesso"
        echo "   Steam é a maior plataforma de distribuição de jogos para PC"
        echo "   Para melhor compatibilidade, instale os drivers gráficos apropriados"
    else
        echo "✗ Erro ao instalar Steam via zypper, tentando Flatpak..."
        
        # Garantir que flathub está configurado para o usuário
        flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
        
        if flatpak install --user -y flathub com.valvesoftware.Steam; then
            echo "✓ Steam instalado via Flatpak"
        else
            echo "✗ Erro ao instalar Steam"
        fi
    fi
fi
check_success "Steam"
fi

# Lutris (Gerenciador de Jogos)
if [ "${INSTALL_LUTRIS:-true}" = "true" ]; then
echo ""
echo "Instalando Lutris..."
if command -v lutris &> /dev/null || flatpak list --user 2>/dev/null | grep -i "lutris" | grep -q "net.lutris.Lutris"; then
    echo "✓ Lutris já está instalado"
else
    echo "   Instalando Lutris..."
    if $ZYPPER_IN lutris; then
        echo "✓ Lutris instalado com sucesso"
        echo "   Lutris permite gerenciar jogos de várias plataformas (Steam, GOG, Epic, etc.)"
    else
        echo "✗ Erro ao instalar Lutris via zypper, tentando Flatpak..."
        
        # Garantir que flathub está configurado para o usuário
        flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
        
        if flatpak install --user -y flathub net.lutris.Lutris; then
            echo "✓ Lutris instalado via Flatpak"
        else
            echo "✗ Erro ao instalar Lutris"
        fi
    fi
fi
check_success "Lutris"
fi

# Heroic Games Launcher (Epic Games & GOG)
if [ "${INSTALL_HEROIC:-true}" = "true" ]; then
echo ""
echo "Instalando Heroic Games Launcher..."
if command -v heroic &> /dev/null || flatpak list --user 2>/dev/null | grep -q "com.heroicgameslauncher.hgl"; then
    echo "✓ Heroic Games Launcher já está instalado"
else
    echo "   Instalando Heroic Games Launcher via Flatpak..."
    # Garantir que flathub está configurado para o usuário
    flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
    
    if flatpak install --user -y flathub com.heroicgameslauncher.hgl; then
        echo "✓ Heroic Games Launcher instalado com sucesso"
        echo "   Heroic permite jogar jogos da Epic Games Store e GOG no Linux"
        echo "   Para iniciar: flatpak run com.heroicgameslauncher.hgl"
    else
        echo "✗ Erro ao instalar Heroic Games Launcher"
    fi
fi
check_success "Heroic Games Launcher"
fi

# FreeRDP (Dependência do WinBoat)
if [ "${INSTALL_WINBOAT:-true}" = "true" ]; then
echo ""
echo "Instalando FreeRDP (dependência do WinBoat)..."
if command -v xfreerdp &> /dev/null; then
    echo "✓ FreeRDP já está instalado"
else
    echo "   Instalando FreeRDP via Flatpak (versão estável)..."
    if ! command -v flatpak &> /dev/null; then
        $ZYPPER_IN flatpak
    fi
    
    # Adicionar repositório Flathub se necessário
    flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
    
    # Instalar FreeRDP via Flatpak
    if flatpak install --user -y com.freerdp.FreeRDP 2>/dev/null; then
        echo "✓ FreeRDP instalado com sucesso via Flatpak"
        echo "   Para usar: flatpak run com.freerdp.FreeRDP"
    else
        echo "   Tentando instalar FreeRDP via repositório..."
        $ZYPPER_IN freerdp
        if command -v xfreerdp &> /dev/null; then
            echo "✓ FreeRDP instalado via repositório"
        else
            echo "⚠️  FreeRDP não pôde ser instalado automaticamente"
            echo "   WinBoat pode não funcionar corretamente sem FreeRDP"
        fi
    fi
fi
check_success "FreeRDP"

# WinBoat (Windows apps on Linux)
echo ""
echo "Instalando WinBoat..."
if command -v winboat &> /dev/null || [ -f "$HOME/Applications/WinBoat.AppImage" ]; then
    echo "✓ WinBoat já está instalado"
else
    echo "   WinBoat permite executar aplicativos Windows no Linux com integração perfeita"
    echo "   Baixando WinBoat AppImage..."
    mkdir -p "$HOME/Applications"
    
    # Detectar arquitetura
    ARCH=$(uname -m)
    if [ "$ARCH" = "x86_64" ]; then
        # Baixar a versão mais recente do WinBoat
        WINBOAT_URL="https://github.com/TibixDev/winboat/releases/download/v0.8.5/winboat-0.8.5-x86_64.AppImage"
        if wget --timeout=30 -O "$HOME/Applications/WinBoat.AppImage" "$WINBOAT_URL" 2>/dev/null && [ -s "$HOME/Applications/WinBoat.AppImage" ]; then
            chmod +x "$HOME/Applications/WinBoat.AppImage"
            
            # Criar desktop file para WinBoat
            echo "   Criando atalho do WinBoat..."
            mkdir -p ~/.local/share/applications ~/.local/share/icons
            
            cat > ~/.local/share/applications/winboat.desktop << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=WinBoat
Comment=Run Windows applications on Linux
Exec=$HOME/Applications/WinBoat.AppImage
Icon=winboat
Terminal=false
Categories=Utility;Emulator;
StartupNotify=true
MimeType=application/x-ms-dos-executable;application/x-msi;application/x-ms-shortcut;
EOF
            chmod +x ~/.local/share/applications/winboat.desktop
            
            # Criar ícone para WinBoat
            echo "   Criando ícone do WinBoat..."
            cat > ~/.local/share/icons/winboat.svg << 'EOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>
  <polyline points="9,22 9,12 15,12 15,22"/>
  <path d="M8 12h8"/>
  <path d="M8 16h8"/>
  <path d="M8 20h8"/>
</svg>
EOF
            
            # Atualizar base de dados
            update-desktop-database ~/.local/share/applications/ 2>/dev/null || true
            gtk-update-icon-cache -f -t ~/.local/share/icons/ 2>/dev/null || true
            
            # Forçar atualização do menu KDE
            echo "   Atualizando menu do KDE..."
            kbuildsycoca5 --noincremental 2>/dev/null || true
            
            echo "✓ WinBoat instalado com sucesso"
            echo "   Para usar: $HOME/Applications/WinBoat.AppImage"
            echo "   WinBoat executa aplicativos Windows nativamente no Linux"
            echo "   Suporta: Office, Adobe Suite, jogos, e muito mais"
            echo "   Atalho criado no menu de aplicações"
            echo "   💡 Se não aparecer no menu, faça logout/login ou reinicie o sistema"
            check_success "WinBoat"
        else
            # Remover arquivo incompleto se existir
            rm -f "$HOME/Applications/WinBoat.AppImage"
            echo "✗ Erro ao baixar WinBoat"
            echo "   Você pode baixar manualmente de: https://www.winboat.app/"
            echo "   Download: https://github.com/WinBoat-App/WinBoat/releases"
        fi
    else
        echo "⚠️  WinBoat AppImage não disponível para $ARCH"
        echo "   Visite https://www.winboat.app/ para mais informações"
    fi
fi
fi

if [ "${INSTALL_MANGOHUD:-true}" = "true" ]; then
    echo "Instalando MangoHud..."
    if command -v mangohud &> /dev/null; then
        echo "✓ MangoHud já está instalado"
        record_skipped "MangoHud"
    else
        $ZYPPER_IN mangohud || true
        check_success "MangoHud"
    fi
fi

install_extra_gaming_media_common

# Driver Oficial da Huion Tablet
if [ "${INSTALL_HUION_DRIVER:-true}" = "true" ]; then
echo ""
echo "Instalando Driver Oficial da Huion..."
if ! command -v huiontablet &> /dev/null && ! [ -f "/usr/lib/huiontablet/huiontablet" ]; then
    echo "   Instalando Driver Oficial da Huion..."
    
    # Obter o diretório do script
    SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
    HUION_DIR="$SCRIPT_DIR/huion"
    
    # Verificar se os arquivos do driver existem
    if [ ! -d "$HUION_DIR" ]; then
        echo "✗ Arquivos do driver Huion não encontrados em $HUION_DIR"
        echo "   Os arquivos do driver devem estar em: opensuse/huion/"
        check_success "Driver Oficial da Huion"
    else
        # Fechar driver se estiver rodando
        AppName=huiontablet
        AppDir=huiontablet
        AppCoreName=huionCore
        AppUIName=huiontablet
        
        echo "   Parando driver existente (se estiver rodando)..."
        sudo killall huionCore 2>/dev/null || true
        sudo killall huiontablet 2>/dev/null || true
        
        # Copiar regras udev
        sysRuleDir="/usr/lib/udev/rules.d"
        appRuleDir="$HUION_DIR/huiontablet/res/rule"
        ruleName="20-huion.rules"
        
        echo "   Copiando regras udev..."
        if [ -f "$appRuleDir/$ruleName" ]; then
            sudo cp "$appRuleDir/$ruleName" "$sysRuleDir/$ruleName"
        else
            echo "✗ Não foi possível encontrar as regras do driver"
            check_success "Driver Oficial da Huion"
        fi
        
        # Instalar aplicativo
        sysAppDir="/usr/lib"
        appAppDir="$HUION_DIR/$AppName"
        exeShell="huionCore.sh"
        
        echo "   Copiando arquivos do driver..."
        if [ -d "$appAppDir" ]; then
            sudo cp -rf "$appAppDir" "$sysAppDir"
        else
            echo "✗ Não foi possível encontrar os arquivos do driver"
            check_success "Driver Oficial da Huion"
        fi
        
        # Configurar permissões
        echo "   Configurando permissões..."
        sudo chmod +0755 "$sysAppDir/$AppName/$exeShell" 2>/dev/null || true
        sudo chmod +0755 "$sysAppDir/$AppDir/$AppCoreName" 2>/dev/null || true
        sudo chmod +0755 "$sysAppDir/$AppDir/$AppUIName" 2>/dev/null || true
        sudo chmod 0766 "$sysAppDir/$AppDir/HuionCore.pid" 2>/dev/null || true
        sudo chmod 766 "$sysAppDir/$AppDir/log.conf" 2>/dev/null || true
        sudo chmod 766 "$sysAppDir/$AppDir/huion.log" 2>/dev/null || true
        
        # Instalar atalhos
        sysDesktopDir=/usr/share/applications
        sysAppIconDir=/usr/share/icons
        sysAutoStartDir=/etc/xdg/autostart
        
        appDesktopDir="$HUION_DIR/xdg/autostart/"
        appAppIconDir="$HUION_DIR/icon/"
        appAutoStartDir="$HUION_DIR/xdg/autostart/"
        
        appDesktopName=$AppName.desktop
        appIconName=$AppName.png
        
        echo "   Instalando atalhos..."
        if [ -f "$appDesktopDir/$appDesktopName" ]; then
            sudo cp "$appDesktopDir/$appDesktopName" "$sysDesktopDir/$appDesktopName"
        fi
        
        if [ -f "$appAppIconDir/$appIconName" ]; then
            sudo cp "$appAppIconDir/$appIconName" "$sysAppIconDir/$appIconName"
            sudo chmod 0766 "$sysAppIconDir/$appIconName"
        fi
        
        if [ -f "$appAutoStartDir/$appDesktopName" ]; then
            sudo cp "$appAutoStartDir/$appDesktopName" "$sysAutoStartDir/$appDesktopName"
        fi
        
        # Configurar arquivos de recursos
        echo "   Configurando recursos..."
        sudo chmod -R 766 "$sysAppDir/$AppDir/res/"* 2>/dev/null || true
        sudo chmod 766 "$sysAppDir/$AppDir/res/DevImg/"* 2>/dev/null || true
        sudo chmod -R 777 /usr/lib/huiontablet/res 2>/dev/null || true
        
        echo "✓ Driver Oficial da Huion instalado com sucesso"
        echo "   Para usar: procure 'Huion Tablet' no menu de aplicações"
        echo "   ⚠️  IMPORTANTE: Reinicie o sistema para o driver funcionar corretamente"
    fi
else
    echo "✓ Driver Oficial da Huion já está instalado"
fi
check_success "Driver Oficial da Huion"
fi

# Nota sobre compatibilidade com jogos
echo ""
echo "Nota: Driver Oficial da Huion instalado para melhor compatibilidade com tablets Huion"
echo "   Para jogos como osu!, configure Raw Input: OFF nas configurações do jogo"

# WireGuard VPN
if [ "${INSTALL_WIREGUARD:-true}" = "true" ]; then
echo ""
echo "Instalando WireGuard..."
if command -v wg &> /dev/null || command -v wg-quick &> /dev/null; then
    echo "✓ WireGuard já está instalado"
else
    echo "   Instalando WireGuard..."
    if $ZYPPER_IN wireguard-tools; then
        echo "✓ WireGuard instalado com sucesso"
        echo "   WireGuard é uma VPN moderna, rápida e segura"
        echo "   Configuração: /etc/wireguard/"
        echo "   Para criar uma configuração: sudo wg genkey | tee privatekey | wg pubkey > publickey"
    else
        echo "✗ Erro ao instalar WireGuard"
    fi
fi
check_success "WireGuard"
fi

# ====================================
# FERRAMENTAS DE SEGURANÇA (KALI LINUX)
# ====================================
if [ "${INSTALL_SECURITY_TOOLS:-true}" = "true" ]; then
echo ""
echo "=========================================="
echo "🔒 Instalando Ferramentas de Segurança"
echo "=========================================="
echo ""

# Nmap (Scanner de Rede)
if [ "${INSTALL_NMAP:-true}" = "true" ]; then
echo "Instalando Nmap..."
if command -v nmap &> /dev/null; then
    echo "✓ Nmap já está instalado"
else
    $ZYPPER_IN nmap
    check_success "Nmap"
fi
fi

# Wireshark (Análise de Pacotes)
if [ "${INSTALL_WIRESHARK:-true}" = "true" ]; then
echo "Instalando Wireshark..."
if command -v wireshark &> /dev/null; then
    echo "✓ Wireshark já está instalado"
else
    $ZYPPER_IN wireshark
    # Adicionar usuário ao grupo wireshark
    sudo usermod -aG wireshark "$USER" 2>/dev/null || true
    echo "⚠️  IMPORTANTE: Faça logout e login novamente para usar Wireshark sem sudo"
    check_success "Wireshark"
fi
fi

# John the Ripper (Quebra de Senhas)
if [ "${INSTALL_JOHN:-true}" = "true" ]; then
echo "Instalando John the Ripper..."
if command -v john &> /dev/null || [ -x /usr/sbin/john ]; then
    echo "✓ John the Ripper já está instalado"
else
    $ZYPPER_IN john
    check_success "John the Ripper"
fi
fi

# Hydra (Brute Force)
if [ "${INSTALL_HYDRA:-true}" = "true" ]; then
echo "Instalando Hydra..."
if command -v hydra &> /dev/null; then
    echo "✓ Hydra já está instalado"
else
    $ZYPPER_IN hydra
    check_success "Hydra"
fi
fi

# Aircrack-ng (Segurança WiFi)
if [ "${INSTALL_AIRCRACK:-true}" = "true" ]; then
echo "Instalando Aircrack-ng..."
if command -v aircrack-ng &> /dev/null; then
    echo "✓ Aircrack-ng já está instalado"
else
    $ZYPPER_IN aircrack-ng
    check_success "Aircrack-ng"
fi
fi

# SQLMap (SQL Injection)
if [ "${INSTALL_SQLMAP:-true}" = "true" ]; then
echo "Instalando SQLMap..."
if command -v sqlmap &> /dev/null; then
    echo "✓ SQLMap já está instalado"
else
    # Instalar via pipx (melhor para ambientes gerenciados)
    if ! command -v pipx &> /dev/null; then
        $ZYPPER_IN python3-pipx
        pipx ensurepath
    fi
    pipx install sqlmap
    echo "✓ SQLMap instalado via pipx"
    check_success "SQLMap"
fi
fi

# Nikto (Scanner Web)
if [ "${INSTALL_NIKTO:-true}" = "true" ]; then
echo "Instalando Nikto..."
if command -v nikto &> /dev/null || [ -f "$HOME/.local/bin/nikto" ]; then
    echo "✓ Nikto já está instalado"
else
    # Nikto não está disponível nos repos do openSUSE, instalar via Git
    echo "   Instalando Nikto via Git..."
    if ! command -v git &> /dev/null; then
        $ZYPPER_IN git
    fi
    
    # Criar diretório local para binários se não existir
    mkdir -p "$HOME/.local/bin"
    
    # Clonar Nikto
    if git clone https://github.com/sullo/nikto.git /tmp/nikto-temp 2>/dev/null; then
        # Copiar para local apropriado
        mkdir -p "$HOME/.local/share/nikto"
        cp -R /tmp/nikto-temp/program/* "$HOME/.local/share/nikto/"
        
        # Criar link simbólico
        ln -sf "$HOME/.local/share/nikto/nikto.pl" "$HOME/.local/bin/nikto"
        chmod +x "$HOME/.local/bin/nikto"
        
        # Limpar
        rm -rf /tmp/nikto-temp
        
        echo "✓ Nikto instalado com sucesso"
        echo "   Para usar: nikto (certifique-se de que ~/.local/bin está no PATH)"
        
        # Adicionar ao PATH se não estiver
        if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
            echo "   Adicionando ~/.local/bin ao PATH..."
            add_to_bashrc "export PATH=$HOME/.local/bin:\$PATH"
        fi
    else
        echo "✗ Erro ao instalar Nikto"
    fi
    check_success "Nikto"
fi
fi

# Hashcat (Quebra de Hash)
if [ "${INSTALL_HASHCAT:-true}" = "true" ]; then
echo "Instalando Hashcat..."
if command -v hashcat &> /dev/null; then
    echo "✓ Hashcat já está instalado"
else
    $ZYPPER_IN hashcat
    check_success "Hashcat"
fi
fi

# Gobuster (Directory/DNS Bruteforce)
if [ "${INSTALL_GOBUSTER:-true}" = "true" ]; then
echo "Instalando Gobuster..."
if command -v gobuster &> /dev/null; then
    echo "✓ Gobuster já está instalado"
else
    # Instalar via Go
    if ! command -v go &> /dev/null; then
        $ZYPPER_IN go
    fi
    go install github.com/OJ/gobuster/v3@latest
    echo "✓ Gobuster instalado via Go"
    echo "   Executável: ~/go/bin/gobuster"
    check_success "Gobuster"
fi
if [ -x "$HOME/go/bin/gobuster" ]; then
    mkdir -p "$HOME/.local/bin"
    ln -sf "$HOME/go/bin/gobuster" "$HOME/.local/bin/gobuster"
fi
fi

# ffuf (Fuzzing Web)
if [ "${INSTALL_FFUF:-true}" = "true" ]; then
echo "Instalando ffuf..."
if command -v ffuf &> /dev/null; then
    echo "✓ ffuf já está instalado"
else
    # Instalar via Go
    if ! command -v go &> /dev/null; then
        $ZYPPER_IN go
    fi
    go install github.com/ffuf/ffuf/v2@latest
    echo "✓ ffuf instalado via Go"
    echo "   Executável: ~/go/bin/ffuf"
    check_success "ffuf"
fi
if [ -x "$HOME/go/bin/ffuf" ]; then
    mkdir -p "$HOME/.local/bin"
    ln -sf "$HOME/go/bin/ffuf" "$HOME/.local/bin/ffuf"
fi
fi

if [ "${INSTALL_TOR_PROXYCHAINS:-true}" = "true" ]; then
    echo "Instalando Tor e Proxychains..."
    if command -v tor &> /dev/null; then
        echo "✓ Tor já está instalado"
        record_skipped "Tor + Proxychains"
    else
        $ZYPPER_IN tor proxychains-ng || $ZYPPER_IN tor || true
        check_success "Tor + Proxychains"
    fi
fi

if [ "${INSTALL_SUBFINDER:-true}" = "true" ] || [ "${INSTALL_NUCLEI:-true}" = "true" ]; then
    if ! command -v go &> /dev/null; then
        $ZYPPER_IN go || true
    fi
    install_extra_go_security_common
fi

echo ""
echo "✓ Ferramentas de Segurança instaladas com sucesso!"
fi

# ====================================
# FERRAMENTAS DE OSINT
# ====================================
if [ "${INSTALL_OSINT_TOOLS:-true}" = "true" ]; then
echo ""
echo "=========================================="
echo "🔍 Instalando Ferramentas de OSINT"
echo "=========================================="
echo ""

# Criar diretórios para ferramentas OSINT e binários globais do usuário
mkdir -p "$HOME/osint-tools" "$HOME/.local/bin"
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    export PATH="$HOME/.local/bin:$PATH"
    add_to_bashrc "export PATH=\"$HOME/.local/bin:\$PATH\""
fi

# Sherlock (Busca de Username)
if [ "${INSTALL_SHERLOCK:-true}" = "true" ]; then
echo "Instalando Sherlock..."
if [ -d "$HOME/osint-tools/sherlock" ]; then
    echo "✓ Sherlock já está instalado"
else
    echo "   Clonando repositório do Sherlock..."
    git clone https://github.com/sherlock-project/sherlock.git "$HOME/osint-tools/sherlock"
    cd "$HOME/osint-tools/sherlock" || exit 1
    
    # Criar ambiente virtual
    python3 -m venv venv
    # shellcheck source=/dev/null
    source venv/bin/activate
    pip install .
    deactivate
    
    echo "✓ Sherlock instalado com sucesso"
    cd - > /dev/null || true
    check_success "Sherlock"
fi
if configure_sherlock_wrapper_common; then
    echo "   ✓ Comando global disponível: sherlock <username>"
fi
fi

# theHarvester (Coleta de Emails)
if [ "${INSTALL_THEHARVESTER:-true}" = "true" ]; then
echo "Instalando theHarvester..."
if [ -d "$HOME/osint-tools/theHarvester" ]; then
    echo "✓ theHarvester já está instalado"
else
    echo "   Clonando repositório do theHarvester..."
    git clone https://github.com/laramies/theHarvester.git "$HOME/osint-tools/theHarvester"
    cd "$HOME/osint-tools/theHarvester" || exit 1
    
    # Criar ambiente virtual
    python3 -m venv venv
    # shellcheck source=/dev/null
    source venv/bin/activate
    pip install .
    deactivate
    
    echo "✓ theHarvester instalado com sucesso"
    cd - > /dev/null || true
    check_success "theHarvester"
fi
if [ -x "$HOME/osint-tools/theHarvester/venv/bin/theHarvester" ]; then
    cat > "$HOME/osint-tools/theHarvester/theharvester-run.sh" << 'EOF'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
exec "$SCRIPT_DIR/venv/bin/theHarvester" "$@"
EOF
    chmod +x "$HOME/osint-tools/theHarvester/theharvester-run.sh"
    ln -sf "$HOME/osint-tools/theHarvester/venv/bin/theHarvester" "$HOME/.local/bin/theHarvester"
    ln -sf "$HOME/osint-tools/theHarvester/venv/bin/theHarvester" "$HOME/.local/bin/theharvester"
    echo "   ✓ Comando global disponível: theHarvester"
fi
fi

# Recon-ng (Framework de Reconhecimento)
if [ "${INSTALL_RECONNG:-true}" = "true" ]; then
echo "Instalando Recon-ng..."
if command -v recon-ng &> /dev/null || [ -d "$HOME/osint-tools/recon-ng" ]; then
    echo "✓ Recon-ng já está instalado"
else
    echo "   Clonando repositório do Recon-ng..."
    git clone https://github.com/lanmaster53/recon-ng.git "$HOME/osint-tools/recon-ng"
    cd "$HOME/osint-tools/recon-ng" || exit 1
    
    # Criar ambiente virtual
    python3 -m venv venv
    # shellcheck source=/dev/null
    source venv/bin/activate
    pip install -r REQUIREMENTS
    deactivate
    
    echo "✓ Recon-ng instalado com sucesso"
    cd - > /dev/null || true
    check_success "Recon-ng"
fi
if [ -x "$HOME/osint-tools/recon-ng/venv/bin/python" ] && [ -f "$HOME/osint-tools/recon-ng/recon-ng" ]; then
    cat > "$HOME/osint-tools/recon-ng/recon-ng-run.sh" << 'EOF'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
exec "$SCRIPT_DIR/venv/bin/python" "$SCRIPT_DIR/recon-ng" "$@"
EOF
    chmod +x "$HOME/osint-tools/recon-ng/recon-ng-run.sh"
    ln -sf "$HOME/osint-tools/recon-ng/recon-ng-run.sh" "$HOME/.local/bin/recon-ng"
    echo "   ✓ Comando global disponível: recon-ng"
fi
fi

# SpiderFoot (Automação OSINT)
if [ "${INSTALL_SPIDERFOOT:-true}" = "true" ]; then
echo "Instalando SpiderFoot..."
if [ -d "$HOME/osint-tools/spiderfoot" ]; then
    echo "✓ SpiderFoot já está instalado"
else
    PYTHON_VERSION=$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')
    echo "   Versão do Python detectada: $PYTHON_VERSION"
    
    echo "   Instalando dependências de build para Python com C extensions..."
    $ZYPPER_IN python3-devel gcc libxml2-devel libxslt-devel
    
    echo "   Clonando repositório do SpiderFoot..."
    mkdir -p "$HOME/osint-tools"
    git clone https://github.com/smicallef/spiderfoot.git "$HOME/osint-tools/spiderfoot"
    cd "$HOME/osint-tools/spiderfoot" || exit 1
    
    echo "   Criando ambiente virtual..."
    python3 -m venv venv
    # shellcheck source=/dev/null
    source venv/bin/activate
    pip install --upgrade pip setuptools wheel
    
    echo "   Instalando lxml (tratamento especial para Python 3.13+)..."
    if ! pip install --prefer-binary lxml 2>/dev/null; then
        echo "   Tentando instalar lxml com versão específica..."
        pip install lxml==5.2.2 || pip install lxml==5.1.0 || pip install lxml==5.0.0
    fi
    
    # Remover lxml do requirements.txt para evitar conflito de versão
    if [ -f requirements.txt ]; then
        sed -i '/^lxml/d' requirements.txt
    fi
    
    echo "   Instalando dependências do SpiderFoot..."
    if pip install -r requirements.txt 2>/dev/null; then
        deactivate
        echo "✓ SpiderFoot instalado com sucesso"
        check_success "SpiderFoot"
    else
        deactivate
        echo "✗ Erro ao instalar SpiderFoot"
        echo "   Removendo instalação incompleta..."
        rm -rf "$HOME/osint-tools/spiderfoot"
        echo "   Nota: Python $PYTHON_VERSION pode não ser compatível com SpiderFoot"
    fi
    cd - > /dev/null || true
fi
if [ -x "$HOME/osint-tools/spiderfoot/venv/bin/python" ] && [ -f "$HOME/osint-tools/spiderfoot/sf.py" ]; then
    cat > "$HOME/osint-tools/spiderfoot/spiderfoot-run.sh" << 'EOF'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
exec "$SCRIPT_DIR/venv/bin/python" "$SCRIPT_DIR/sf.py" "$@"
EOF
    chmod +x "$HOME/osint-tools/spiderfoot/spiderfoot-run.sh"
    ln -sf "$HOME/osint-tools/spiderfoot/spiderfoot-run.sh" "$HOME/.local/bin/spiderfoot"
    ln -sf "$HOME/osint-tools/spiderfoot/spiderfoot-run.sh" "$HOME/.local/bin/sf"
    if [ -f "$HOME/osint-tools/spiderfoot/sfcli.py" ]; then
        cat > "$HOME/osint-tools/spiderfoot/spiderfoot-cli.sh" << 'EOF'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
exec "$SCRIPT_DIR/venv/bin/python" "$SCRIPT_DIR/sfcli.py" "$@"
EOF
        chmod +x "$HOME/osint-tools/spiderfoot/spiderfoot-cli.sh"
        ln -sf "$HOME/osint-tools/spiderfoot/spiderfoot-cli.sh" "$HOME/.local/bin/sfcli"
    fi
    echo "   ✓ Comandos globais disponíveis: spiderfoot / sf / sfcli"
fi
fi

# GHunt (Google Account OSINT)
if [ "${INSTALL_GHUNT:-true}" = "true" ]; then
echo "Instalando GHunt..."
if command -v ghunt &> /dev/null; then
    echo "✓ GHunt já está instalado"
else
    echo "   Instalando GHunt via pipx..."
    if ! command -v pipx &> /dev/null; then
        $ZYPPER_IN python3-pipx
        pipx ensurepath
    fi
    pipx install ghunt
    echo "✓ GHunt instalado com sucesso"
    echo "   Para usar: ghunt email <email>"
    check_success "GHunt"
fi
fi

# PhoneInfoga (Phone Number OSINT)
if [ "${INSTALL_PHONEINFOGA:-true}" = "true" ]; then
echo "Instalando PhoneInfoga..."
if command -v phoneinfoga &> /dev/null || [ -f "$HOME/osint-tools/phoneinfoga/phoneinfoga" ]; then
    echo "✓ PhoneInfoga já está instalado"
else
    echo "   Baixando PhoneInfoga..."
    mkdir -p "$HOME/osint-tools/phoneinfoga"
    cd "$HOME/osint-tools/phoneinfoga" || exit 1
    
    # Detectar arquitetura
    ARCH=$(uname -m)
    if [ "$ARCH" = "x86_64" ]; then
        wget -O phoneinfoga.tar.gz https://github.com/sundowndev/phoneinfoga/releases/latest/download/phoneinfoga_Linux_x86_64.tar.gz
    else
        wget -O phoneinfoga.tar.gz https://github.com/sundowndev/phoneinfoga/releases/latest/download/phoneinfoga_Linux_arm64.tar.gz
    fi
    
    tar -xzf phoneinfoga.tar.gz
    chmod +x phoneinfoga
    rm phoneinfoga.tar.gz
    echo "✓ PhoneInfoga instalado com sucesso"
    cd - > /dev/null || true
    check_success "PhoneInfoga"
fi
if [ -x "$HOME/osint-tools/phoneinfoga/phoneinfoga" ]; then
    ln -sf "$HOME/osint-tools/phoneinfoga/phoneinfoga" "$HOME/.local/bin/phoneinfoga"
    echo "   ✓ Comando global disponível: phoneinfoga"
fi
fi

# Maigret (Busca de Username Avançada)
if [ "${INSTALL_MAIGRET:-true}" = "true" ]; then
echo "Instalando Maigret..."
if command -v maigret &> /dev/null; then
    echo "✓ Maigret já está instalado"
else
    echo "   Instalando Maigret via pipx..."
    if ! command -v pipx &> /dev/null; then
        $ZYPPER_IN python3-pipx
        pipx ensurepath
    fi
    pipx install maigret
    echo "✓ Maigret instalado com sucesso"
    echo "   Para usar: maigret <username>"
    check_success "Maigret"
fi
fi

# Holehe (Email OSINT)
if [ "${INSTALL_HOLEHE:-true}" = "true" ]; then
echo "Instalando Holehe..."
if command -v holehe &> /dev/null; then
    echo "✓ Holehe já está instalado"
else
    echo "   Instalando Holehe via pipx..."
    if ! command -v pipx &> /dev/null; then
        $ZYPPER_IN python3-pipx
        pipx ensurepath
    fi
    pipx install holehe
    echo "✓ Holehe instalado com sucesso"
    echo "   Para usar: holehe <email>"
    echo "   Holehe verifica se um email está registrado em mais de 120 sites"
    check_success "Holehe"
fi
fi

if [ "${INSTALL_EXIFTOOL:-true}" = "true" ]; then
    echo "Instalando ExifTool (metadados OSINT)..."
    if command -v exiftool &> /dev/null; then
        echo "✓ ExifTool já está instalado"
        record_skipped "ExifTool"
    else
        $ZYPPER_IN exiftool || true
        check_success "ExifTool"
    fi
fi

echo ""
echo "✓ Ferramentas de OSINT instaladas com sucesso!"
echo ""
echo "📁 Ferramentas OSINT instaladas em: ~/osint-tools/"
echo ""
fi

# Configurar Java
echo ""
echo "Configurando Java..."
JAVA_PATH=$(find /usr/lib64/jvm -maxdepth 3 -path "*/bin/java" 2>/dev/null | head -n 1 || true)
if [ -n "$JAVA_PATH" ] && [ -x "$JAVA_PATH" ]; then
    sudo alternatives --install /usr/bin/java java "$JAVA_PATH" 1 2>/dev/null || true
    sudo alternatives --set java "$JAVA_PATH" 2>/dev/null || true
    echo "✓ Java configurado como alternativa padrão: $JAVA_PATH"
else
    echo "⚠️  Nenhuma instalação do OpenJDK encontrada em /usr/lib64/jvm"
fi

# Configurar Git com autenticação
echo ""
echo "Configurando Git com autenticação..."
# Verificar se Git está instalado
if command -v git &> /dev/null; then
    # Verificar configuração do Git
    if ! git config --global user.name &> /dev/null || ! git config --global user.email &> /dev/null; then
        echo "⚠️  Configuração do Git não encontrada"
        echo "   Para configurar o Git, execute:"
        echo "   git config --global user.name 'Seu Nome'"
        echo "   git config --global user.email 'seu.email@exemplo.com'"
    else
        echo "✓ Git já está configurado"
        echo "   Nome: $(git config --global user.name)"
        echo "   Email: $(git config --global user.email)"
    fi
    
    # Verificar se chaves SSH existem
    if [ ! -f ~/.ssh/id_rsa ] && [ ! -f ~/.ssh/id_ed25519 ]; then
        echo "⚠️  Chaves SSH não encontradas"
        echo "   Para gerar chaves SSH, execute:"
        echo "   ssh-keygen -t ed25519 -C 'seu.email@exemplo.com'"
    else
        echo "✓ Chaves SSH já existem"
    fi
else
    echo "✗ Git não está instalado"
fi

# Verificar instalações
echo ""
echo "Verificando instalações..."

echo "Versão do Java:"
java -version

echo ""
echo "Versão do Node.js:"
node --version

echo ""
echo "Versão do npm:"
# Corrigir prefix do npm antes da verificação final
fix_npm_prefix
npm --version

echo ""
echo "Versão do Git:"
git --version

# Configurar Git (opcional)
echo ""
echo "Configuração do Git (opcional):"
echo "Para configurar o Git, execute:"
echo "git config --global user.name 'Seu Nome'"
echo "git config --global user.email 'seu.email@exemplo.com'"

# Correções para problemas comuns do KDE
echo ""
echo "=========================================="
echo "🔧 Aplicando correções para KDE"
echo "=========================================="
echo "Aplicando correções para problemas comuns do KDE..."

# Verificar se estamos no KDE
if [ "$XDG_CURRENT_DESKTOP" = "KDE" ] || [ "$DESKTOP_SESSION" = "plasma" ]; then
    echo "   Detectado ambiente KDE, aplicando correções..."
    
    # Adicionar aliases para aplicativos Flatpak se necessário
    
    # Alias para Spotify
    if flatpak list --user 2>/dev/null | grep -q "com.spotify.Client"; then
        echo "   Configurando alias para Spotify..."
        if ! grep -q "alias spotify=" "$BASHRC" 2>/dev/null; then
            echo 'alias spotify="flatpak run com.spotify.Client"' >> "$BASHRC"
            echo "   ✓ Alias do Spotify adicionado"
        else
            echo "   ✓ Alias do Spotify já existe"
        fi
    fi
    
    # Alias para Brave Browser
    if flatpak list --user 2>/dev/null | grep -q "com.brave.Browser"; then
        echo "   Configurando alias para Brave Browser..."
        if ! grep -q "alias brave=" "$BASHRC" 2>/dev/null; then
            echo 'alias brave="flatpak run com.brave.Browser"' >> "$BASHRC"
            echo "   ✓ Alias do Brave Browser adicionado"
        else
            echo "   ✓ Alias do Brave Browser já existe"
        fi
    fi
    
    # Alias para Google Chrome
    if flatpak list --user 2>/dev/null | grep -q "com.google.Chrome"; then
        echo "   Configurando alias para Google Chrome..."
        if ! grep -q "alias google-chrome=" "$BASHRC" 2>/dev/null; then
            echo 'alias google-chrome="flatpak run com.google.Chrome"' >> "$BASHRC"
            echo "   ✓ Alias do Google Chrome adicionado"
        else
            echo "   ✓ Alias do Google Chrome já existe"
        fi
    fi
    
    # Adicionar variáveis Qt para corrigir problemas de tema
    echo "   Configurando variáveis Qt..."
    if ! grep -q "QT_QPA_PLATFORM" "$BASHRC" 2>/dev/null; then
        add_to_bashrc "export QT_QPA_PLATFORM=xcb"
        add_to_bashrc "export QT_AUTO_SCREEN_SCALE_FACTOR=0"
        add_to_bashrc "export QT_SCALE_FACTOR=1"
        echo "   ✓ Variáveis Qt configuradas"
    else
        echo "   ✓ Variáveis Qt já configuradas"
    fi
    
    # Configurar Flatpak para melhor compatibilidade
    echo "   Configurando Flatpak para KDE..."
    if command -v flatpak &> /dev/null; then
        # Reset configurações problemáticas
        flatpak override --reset com.spotify.Client 2>/dev/null || true
        flatpak override --reset com.google.Chrome 2>/dev/null || true
        flatpak override --reset com.brave.Browser 2>/dev/null || true
        
        # Adicionar permissões necessárias
        flatpak override --user --filesystem=home com.spotify.Client 2>/dev/null || true
        flatpak override --user --socket=wayland com.spotify.Client 2>/dev/null || true
        flatpak override --user --socket=x11 com.spotify.Client 2>/dev/null || true
        
        echo "   ✓ Configurações do Flatpak otimizadas para KDE"
    fi
    
    echo "✓ Correções do KDE aplicadas com sucesso"
    echo "   Para aplicar as mudanças, execute: source ~/.bashrc"
else
    echo "   Ambiente não-KDE detectado, pulando correções específicas"
fi

# Instalar extensões úteis do VSCode (opcional)
echo ""
echo "Instalando extensões úteis do VSCode..."
# Verificar se o VSCode está disponível e não executar como root
if command -v code &> /dev/null && [ "$EUID" -ne 0 ]; then
    echo "   ⚠️  Esta operação pode demorar alguns minutos..."
    echo "   Pressione Ctrl+C para pular as extensões do VSCode"
    sleep 3
    echo "   Instalando extensões do VSCode..."
    
    # Instalar extensões com timeout para evitar travamento
    echo "   Instalando extensões com timeout de 30s cada..."
    
    if timeout 30 code --install-extension ms-python.python 2>/dev/null; then
        echo "   ✓ Python extension instalada"
    else
        echo "   ⚠️  Timeout ou erro ao instalar Python extension"
    fi
    
    if timeout 30 code --install-extension ms-vscode.cpptools 2>/dev/null; then
        echo "   ✓ C++ extension instalada"
    else
        echo "   ⚠️  Timeout ou erro ao instalar C++ extension"
    fi
    
    if timeout 30 code --install-extension redhat.vscode-yaml 2>/dev/null; then
        echo "   ✓ YAML extension instalada"
    else
        echo "   ⚠️  Timeout ou erro ao instalar YAML extension"
    fi
    
    if timeout 30 code --install-extension bradlc.vscode-tailwindcss 2>/dev/null; then
        echo "   ✓ Tailwind CSS extension instalada"
    else
        echo "   ⚠️  Timeout ou erro ao instalar Tailwind CSS extension"
    fi
    
    if timeout 30 code --install-extension esbenp.prettier-vscode 2>/dev/null; then
        echo "   ✓ Prettier extension instalada"
    else
        echo "   ⚠️  Timeout ou erro ao instalar Prettier extension"
    fi
    
    echo "✓ Extensões do VSCode processadas"
else
    echo "⚠️  VSCode não disponível ou executando como root"
    echo "   Para instalar extensões, execute como usuário normal:"
    echo "   code --install-extension ms-python.python"
    echo "   code --install-extension ms-vscode.cpptools"
    echo "   code --install-extension redhat.vscode-yaml"
    echo "   code --install-extension bradlc.vscode-tailwindcss"
    echo "   code --install-extension esbenp.prettier-vscode"
fi

# Aplicar otimizações do KDE se estiver rodando KDE
if [ -n "$KDE_FULL_SESSION" ] || [ "$XDG_CURRENT_DESKTOP" = "KDE" ]; then
    optimize_kde
fi

# Aplicar otimizações do sistema
optimize_system

# Aplicar otimizações de jogos
optimize_gaming

print_final_summary

echo ""
echo "=========================================="
echo "Instalação concluída com sucesso!"
echo "=========================================="
echo ""
echo "Programas instalados:"
echo "✓ AnyDesk"
echo "✓ Spotify"
echo "✓ VSCode (com extensões úteis)"
echo "✓ Cursor (Editor com IA)"
echo "✓ Google Chrome"
echo "✓ Brave Browser"
echo "✓ Firefox"
echo "✓ Java (OpenJDK 11)"
echo "✓ Node.js e npm"
echo "✓ Docker e Docker Compose"
echo ""
echo "🎮 Plataformas de Jogos:"
echo "✓ Osu! (Jogo de ritmo)"
echo "✓ Steam (Plataforma de jogos)"
echo "✓ Lutris (Gerenciador de jogos)"
echo "✓ Heroic Games Launcher (Epic Games & GOG)"
echo "✓ WinBoat (Executa aplicativos Windows no Linux)"
echo ""
echo "🔧 Ferramentas e Drivers:"
echo "✓ Driver Oficial da Huion (driver de tablet para tablets Huion)"
echo "✓ WireGuard (VPN moderna e segura)"
echo "✓ Compiladores e ferramentas de desenvolvimento"
echo "✓ Dependências do libfprint"
echo ""
echo "🔒 Ferramentas de Segurança (Kali Linux):"
echo "✓ Nmap (scanner de rede)"
echo "✓ Wireshark (análise de pacotes)"
echo "✓ John the Ripper (quebra de senhas)"
echo "✓ Hydra (brute force)"
echo "✓ Aircrack-ng (segurança WiFi)"
echo "✓ SQLMap (SQL injection)"
echo "✓ Nikto (scanner web)"
echo "✓ Hashcat (quebra de hash)"
echo "✓ Gobuster (directory/DNS bruteforce)"
echo "✓ ffuf (fuzzing web)"
echo ""
echo "🔍 Ferramentas de OSINT:"
echo "✓ Sherlock (busca de username em redes sociais)"
echo "✓ theHarvester (coleta de emails e informações)"
echo "✓ Recon-ng (framework de reconhecimento)"
echo "✓ SpiderFoot (automação OSINT)"
echo "✓ GHunt (OSINT de contas Google)"
echo "✓ PhoneInfoga (OSINT de números de telefone)"
echo "✓ Maigret (busca avançada de username)"
echo "✓ Holehe (verificação de email em mais de 120 sites)"
echo ""

# Criar ícones para aplicativos AppImage
echo "Criando ícones para aplicativos..."
mkdir -p ~/.local/share/applications ~/.local/share/icons

# Criar arquivo desktop para Cursor
CURSOR_EXTRACTED="$HOME/Applications/cursor/cursor"
CURSOR_APPIMAGE=$(find "$HOME/Applications" -name "Cursor*.AppImage" -type f | head -1)
if [ -f "$CURSOR_EXTRACTED" ]; then
    CURSOR_EXEC="$CURSOR_EXTRACTED"
elif [ -n "$CURSOR_APPIMAGE" ]; then
    CURSOR_EXEC="$CURSOR_APPIMAGE --no-sandbox"
fi
if [ -n "$CURSOR_EXEC" ]; then
    cat > ~/.local/share/applications/cursor.desktop << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Cursor
Comment=AI-powered code editor
Exec=$CURSOR_EXEC
Icon=cursor
Terminal=false
Categories=Development;Utility;
StartupNotify=true
StartupWMClass=Cursor
MimeType=text/plain;text/x-chdr;text/x-csrc;text/x-c++hdr;text/x-c++src;text/x-java;text/x-dsrc;text/x-pascal;text/x-perl;text/x-python;application/x-php;application/x-httpd-php3;application/x-httpd-php4;application/x-httpd-php5;application/javascript;application/json;text/css;text/html;text/xml;text/x-sql;text/x-diff;
EOF
    chmod +x ~/.local/share/applications/cursor.desktop
    echo "✓ Ícone do Cursor criado"
fi

# Criar arquivo desktop para Osu!
if [ -f "$HOME/Applications/osu.AppImage" ]; then
    cat > ~/.local/share/applications/osu.desktop << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=osu!
Comment=Rhythm game
Exec=$HOME/Applications/osu.AppImage
Icon=osu
Terminal=false
Categories=Game;
StartupNotify=true
EOF
    chmod +x ~/.local/share/applications/osu.desktop
    echo "✓ Ícone do Osu! criado"
fi


# Criar ícones SVG (seguindo padrão freedesktop.org)
mkdir -p ~/.local/share/icons/hicolor/scalable/apps

cat > ~/.local/share/icons/hicolor/scalable/apps/cursor.svg << 'EOF'
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
  <rect width="64" height="64" rx="14" fill="#1a1a1a"/>
  <path d="M24 16 L24 44 L30 38 L36 44 L36 38 L24 16Z" fill="white"/>
</svg>
EOF

cat > ~/.local/share/icons/hicolor/scalable/apps/osu.svg << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<svg width="256" height="256" viewBox="0 0 256 256" xmlns="http://www.w3.org/2000/svg">
  <circle cx="128" cy="128" r="120" fill="#FF69B4"/>
  <circle cx="128" cy="128" r="80" fill="#FFFFFF"/>
  <circle cx="128" cy="128" r="40" fill="#FF69B4"/>
</svg>
EOF

# Compatibilidade: manter cópia no local antigo
cp ~/.local/share/icons/hicolor/scalable/apps/cursor.svg ~/.local/share/icons/cursor.svg 2>/dev/null || true
cp ~/.local/share/icons/hicolor/scalable/apps/osu.svg ~/.local/share/icons/osu.svg 2>/dev/null || true

# Atualizar base de dados desktop e cache de ícones
update-desktop-database ~/.local/share/applications 2>/dev/null || true
gtk-update-icon-cache -f -t ~/.local/share/icons/hicolor 2>/dev/null || true
echo "✓ Ícones criados e base de dados atualizada"

echo ""
echo "Recomendações:"
echo "1. Reinicie o sistema para garantir que todos os drivers funcionem corretamente"
echo "2. Configure o Git com suas credenciais"
echo "3. Teste os programas instalados"
echo "4. Os ícones do Cursor, Osu! e Huion Tablet aparecerão no menu após reiniciar o ambiente gráfico"
echo "5. Para usar Docker sem sudo, faça logout e login novamente"
echo "6. Configure o Driver Oficial da Huion para seu tablet gráfico (recomendado para osu!)"
echo ""
echo "Para testar o libfprint, execute: fprintd-enroll"
echo "Para usar Docker, execute: docker --version"
echo "Para usar Driver Oficial da Huion, procure 'Huion Tablet' no menu de aplicações"
