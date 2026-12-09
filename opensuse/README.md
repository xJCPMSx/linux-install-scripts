# Script de Instalação Automática - openSUSE

[![openSUSE](https://img.shields.io/badge/openSUSE-Supported-blue.svg)](https://www.opensuse.org/)
[![Leap](https://img.shields.io/badge/Leap-15.3+-green.svg)](https://www.opensuse.org/)
[![Tumbleweed](https://img.shields.io/badge/Tumbleweed-Supported-blue.svg)](https://www.opensuse.org/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](../LICENSE)
[![Version](https://img.shields.io/badge/Version-1.3--stable-green.svg)](https://github.com/xJCPMSx/linux-install-scripts)

## 🌍 Languages / Idiomas

- [🇺🇸 English](README-EN.md)
- [🇧🇷 Português](README.md) *(Atual)*

## 📋 Descrição

Script automatizado para instalação de programas essenciais no openSUSE, incluindo compiladores, ferramentas de desenvolvimento, ferramentas de IA, navegadores, editores de código e aplicativos.

## ✅ Distribuições Suportadas

- **openSUSE Leap 15.3+**
- **openSUSE Tumbleweed**

## 🎯 Programas Instalados

### 🤖 **Ferramentas de IA**
- **Antigravity** - CLI oficial de IA do Google (script oficial `agy`)
- **OpenCode** - CLI de desenvolvimento via npm (`opencode-ai`)
- **Claude Code** - CLI oficial da Anthropic via npm (`@anthropic-ai/claude-code`)
- **Gemini CLI** - CLI oficial do Google Gemini via npm (`@google/gemini-cli`)
- **Ollama** - Execução local de LLMs (opcional, `INSTALL_OLLAMA=false` por padrão)

### 🔧 **Ferramentas de Desenvolvimento**
- **Compiladores:** GCC, G++, Make, CMake, Ninja, Meson
- **Dependências de desenvolvimento:** `glib2-devel`, `libgusb-devel`, `gobject-introspection-devel`, `cairo-devel`, `libopenssl-devel`, `libgudev-1_0-devel`, `gtk-doc`
- **Linguagens:** Java (OpenJDK com fallback 21→17→11), Node.js, npm, Python3, **uv** (gerenciador Python rápido)
- **Produtividade CLI:** Git, **GitHub CLI (`gh`)**, **CLI Moderna** (`ripgrep`, `fd`, `fzf`, `bat`, `btop`, `jq`, `tmux`), **lazygit & lazydocker**, **Zsh + Starship** (opcional)
- **Editores:** VSCode (repositório oficial Microsoft/Zypper + extensões), Cursor (AppImage extraído em `~/Applications/cursor/`)

### 🌐 **Navegadores**
- **Google Chrome** - Navegador principal (repositório oficial RPM/Zypper)
- **Brave Browser** - Navegador privado (Flatpak com fallback para RPM)
- **Firefox** - Navegador alternativo (Flatpak com fallback para Zypper)

### 🎮 **Plataformas de Jogos & Otimização**
- **Steam** - Maior plataforma de jogos para PC (Zypper com fallback para Flatpak)
- **Lutris** - Gerenciador de jogos (Zypper com fallback para Flatpak)
- **Heroic Games Launcher** - Cliente Epic Games e GOG (Flatpak)
- **Osu!** - Jogo de ritmo (Flatpak com fallback para AppImage)
- **WinBoat** - Executa aplicativos Windows no Linux (AppImage + FreeRDP)
- **ProtonUp-Qt** - Gerenciador de versões GE-Proton / Wine-GE (Flatpak)
- **MangoHud** - Overlay de FPS, CPU e GPU em jogos
- **GameMode** - Otimização de performance
- **DXVK** - Variáveis de ambiente e compatibilidade DirectX para Vulkan

### 🎵 **Multimídia & Comunicação**
- **Spotify** - Streaming de música (Flatpak)
- **yt-dlp** - Download de vídeos (pip com fallback para Zypper)
- **OBS Studio** - Gravação e streaming (opcional, Flatpak)
- **Discord** - Comunicação para dev/gaming (opcional, Flatpak)

### 🛠️ **Ferramentas & Drivers**
- **AnyDesk** - Acesso remoto (Flatpak)
- **Docker e Docker Compose** - Containerização (pacotes do sistema via Zypper)
- **Driver Oficial da Huion** - Driver para tablets Huion (`opensuse/huion/`)
- **FreeRDP** - Protocolo RDP (dependência do WinBoat, Flatpak com fallback para Zypper)
- **WireGuard** - VPN moderna (`wireguard-tools`)
- **Fastfetch** - Informações do sistema (com fallback para Neofetch)
- **Ferramentas divertidas (opcional):** `fortune`, `cowsay`, `cmatrix`, `nyancat`

### 🔒 **Segurança & OSINT**
- **Nmap, Wireshark, John the Ripper, Hydra, Aircrack-ng**
- **SQLMap, Nikto, Hashcat, Gobuster, ffuf, Subfinder, Nuclei**
- **Tor + Proxychains (opcional), ExifTool**
- **SpiderFoot, Sherlock, theHarvester, Recon-ng, GHunt, PhoneInfoga, Maigret, Holehe**

## 🚀 Como Usar

### **🎯 Instalação Automática (Recomendado):**
```bash
git clone https://github.com/xJCPMSx/linux-install-scripts.git
cd linux-install-scripts
./auto-install.sh

# Perfis prontos e simulação (--dry-run)
./auto-install.sh --profile dev-ai --dry-run
./auto-install.sh --profile gaming

# Diagnóstico / auto-reparo e backup
./auto-install.sh --doctor --fix
./auto-install.sh --backup create
```

### **🖥️ Interface Gráfica:**
```bash
./gui-install.sh
```

### **📋 Instalação Manual:**
```bash
cd opensuse
chmod +x install-programs-opensuse.sh
./install-programs-opensuse.sh

# Opções úteis do script openSUSE
./install-programs-opensuse.sh --test             # Testar repositórios sem instalar
./install-programs-opensuse.sh --dry-run          # Simular sem modificar o sistema
./install-programs-opensuse.sh --profile dev-ai   # Aplicar perfil predefinido
./install-programs-opensuse.sh --help             # Mostrar ajuda
```

### **🗑️ Desinstalação:**
```bash
# Na raiz do projeto (completa ou seletiva)
./uninstall.sh
./uninstall.sh --only osint,gaming
```

## 🐳 Docker e Docker Compose

### **🔧 Instalação Automática:**
- **Docker e Docker Compose** instalados via pacotes oficiais do sistema (`zypper`)
- **Usuário adicionado ao grupo docker** (uso sem sudo após reboot)
- **Serviço habilitado e iniciado** automaticamente

### **💡 Como usar:**
```bash
docker --version
docker compose version
docker run hello-world
```

**⚠️ Importante:** Faça logout/login (ou reboot) após a instalação para usar Docker sem sudo.

## 🎮 Otimização para Jogos e Sistema

### **🔧 Configurações Automáticas:**
- **GameMode** - Otimização de CPU/GPU para jogos
- **DXVK** - Variáveis de ambiente para tradução DirectX→Vulkan (`DXVK_ASYNC=1`)
- **Mesa Drivers & Vulkan** - Drivers gráficos, `vulkan-tools` e `vulkan-validationlayers`
- **Gráficos Intel (`fix_intel_graphics`)** - Detecta GPU Intel, adiciona `i915.enable_psr=0` no GRUB, remove `xf86-video-intel` legado e instala `Mesa-libva`/`intel-vaapi-driver`
- **Swap com zram (`zstd`)** e arquivos `sysctl` idempotentes em `/etc/sysctl.d/`
- **KDE Plasma (`optimize_kde`)** - Desativa KDE Wallet, otimiza KWin/Qt e permissões do Flatpak quando KDE é detectado
- **Sistema** - Habilita `fstrim.timer` (TRIM para SSD), ajusta `GRUB_TIMEOUT=3` e desabilita serviços desnecessários (`bluetooth`, `cups`, `avahi-daemon`)
- **Firewall básico opcional (`CONFIGURE_FIREWALL`)** - Habilita e configura `firewalld` (zona padrão `public`)
- **Resumo final estruturado** - Lista itens instalados, pulados e falhas com log salvo em `/tmp/`

### **💡 Configurações Adicionais:**
```bash
# Habilitar GameMode para um jogo
gamemoderun steam

# Verificar Vulkan
vulkaninfo
```

## 🔒 WireGuard - VPN Moderna

### **🔧 Instalação Automática:**
- **VPN moderna, rápida e segura**
- **Instalado automaticamente** via zypper
- **Arquivos de configuração** em `/etc/wireguard/`

### **💡 Uso Básico:**
```bash
# Gerar chaves
sudo wg genkey | tee privatekey | wg pubkey > publickey

# Criar configuração
sudo nano /etc/wireguard/wg0.conf

# Iniciar/Parar VPN
sudo wg-quick up wg0
sudo wg-quick down wg0
```

## 📺 yt-dlp - Download de Vídeos

### **🔧 Instalação:**
- **Sucessor do youtube-dl** mais atualizado
- **Suporte a múltiplas plataformas**

### **💡 Uso Básico:**
```bash
# Download de vídeo
yt-dlp "URL_DO_VIDEO"

# Download áudio (MP3)
yt-dlp -x --audio-format mp3 "URL"

# Download qualidade específica
yt-dlp -f "best[height<=720]" "URL"
```

## 🔐 Ferramentas de Segurança - Guia Completo

### **🛡️ Nmap - Scanner de Rede**

```bash
# Scan básico
nmap 192.168.1.1

# Scan completo
nmap -sV -sC -p- 192.168.1.1

# Scan de rede (descoberta de hosts)
nmap -sn 192.168.1.0/24
```

### **📡 Wireshark - Analisador de Pacotes**

```bash
# Iniciar Wireshark
sudo wireshark

# Captura via CLI
sudo tshark -i eth0 -c 100
```

### **🔓 Hydra - Brute Force**

```bash
# SSH brute force
hydra -l usuario -P wordlist.txt ssh://192.168.1.1

# HTTP POST
hydra -l admin -P wordlist.txt 192.168.1.1 http-post-form "/login:user=^USER^&pass=^PASS^:F=incorrect"
```

### **💉 SQLMap - SQL Injection**

```bash
# Testar URL
sqlmap -u "http://alvo.com/pagina.php?id=1"

# Enumeração de databases
sqlmap -u "http://alvo.com/pagina.php?id=1" --dbs

# Extrair dados
sqlmap -u "http://alvo.com/pagina.php?id=1" -D db -T usuarios --dump
```

## 🔍 Ferramentas de OSINT - Guia Completo

### **📂 Localização das Ferramentas**

As ferramentas OSINT são instaladas em `~/osint-tools/` (e via `pipx`) e disponibilizadas globalmente em `~/.local/bin` via `PATH`:

```
~/osint-tools/
├── sherlock/
├── theHarvester/
├── recon-ng/
├── phoneinfoga/
└── spiderfoot/
```

### **🔎 Sherlock**

```bash
sherlock usuario
sherlock usuario --output resultados.txt
```

### **🌐 theHarvester**

```bash
theHarvester -d exemplo.com -b duckduckgo
theHarvester -d exemplo.com -b all -f resultados.html
```

### **🎯 Maigret**

```bash
# Apenas terminal (cria reports/ vazia se nenhum formato for informado)
maigret usuario

# Salvar relatórios em reports/ (TXT, HTML e CSV)
maigret usuario --txt --html --csv

# Salvar em JSON ou rodar em modo verbose
maigret usuario -J simple
maigret usuario -v
```

### **📧 Holehe**

```bash
holehe email@exemplo.com
holehe email@exemplo.com --only-used
```

### **📱 GHunt**

```bash
ghunt email email@exemplo.com
ghunt login
```

### **📞 PhoneInfoga**

```bash
phoneinfoga scan -n +5511999999999
phoneinfoga scanners
```

### **🕷️ SpiderFoot**

```bash
sf -l 127.0.0.1:5001
sfcli -s http://127.0.0.1:5001
```

**Acesse:** http://localhost:5001 para interface web

---

## ⚙️ Configuração

Edite `../config/config.conf` para personalizar:

```ini
[INSTALLATION]
INSTALL_ANYDESK=true
INSTALL_SPOTIFY=true
INSTALL_VSCODE=true
INSTALL_CURSOR=true
INSTALL_CHROME=true
INSTALL_BRAVE=true
INSTALL_FIREFOX=true
INSTALL_JAVA=true
INSTALL_NODEJS=true
INSTALL_OSU=true
INSTALL_STEAM=true
INSTALL_LUTRIS=true
INSTALL_HEROIC=true
INSTALL_DOCKER=true
INSTALL_HUION_DRIVER=true
INSTALL_WIREGUARD=true
INSTALL_YTDLP=true
INSTALL_FUN_TOOLS=true
INSTALL_ANTIGRAVITY=true
INSTALL_OPENCODE=true
INSTALL_CLAUDE_CODE=true
INSTALL_GEMINI_CLI=true
INSTALL_OLLAMA=false
INSTALL_GH_CLI=true
INSTALL_MODERN_CLI=true
INSTALL_ZSH_STARSHIP=false
INSTALL_UV=true
INSTALL_LAZYTOOLS=true
INSTALL_PROTONUP_QT=true
INSTALL_MANGOHUD=true
INSTALL_OBS_STUDIO=false
INSTALL_DISCORD=false

[GAMING]
INSTALL_WINBOAT=true
ENABLE_GAMEMODE=true

[SECURITY]
INSTALL_SECURITY_TOOLS=true
INSTALL_TOR_PROXYCHAINS=false
INSTALL_SUBFINDER=true
INSTALL_NUCLEI=true

[OSINT]
INSTALL_OSINT_TOOLS=true
INSTALL_EXIFTOOL=true

[SYSTEM_OPTIMIZATIONS]
ENABLE_TRIM=true
OPTIMIZE_SWAP=true
ENABLE_ZRAM=true
DISABLE_UNNECESSARY_SERVICES=true
OPTIMIZE_BOOT_TIME=true
CONFIGURE_FIREWALL=false

[GAMING_OPTIMIZATIONS]
ENABLE_GAMING_OPTIMIZATIONS=true
INSTALL_MESA_DRIVERS=true
ENABLE_VULKAN=true
```

## 📝 Notas

- ✅ Suporte ao openSUSE Leap e Tumbleweed (detecção automática de repositório Snappy)
- ✅ Otimização automática para jogos, gráficos Intel, KDE Plasma e zram
- ✅ Retrocompatibilidade mantida
- ✅ Ferramentas de Segurança e OSINT inclusas e expostas globalmente em `~/.local/bin`
- ⚠️ Reboot recomendado após Docker e Driver Huion

## 📄 Licença

MIT - Veja [LICENSE](../LICENSE)