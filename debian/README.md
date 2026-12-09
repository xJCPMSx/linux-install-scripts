# Script de Instalação Automática - Debian/Ubuntu

[![Debian](https://img.shields.io/badge/Debian-11%20%7C%2012%20%7C%2013-A80030?style=flat&logo=debian)](https://www.debian.org/)
[![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04%2B-E95420?style=flat&logo=ubuntu)](https://ubuntu.com/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](../LICENSE)
[![Version](https://img.shields.io/badge/Version-1.2--stable-green.svg)](https://github.com/xJCPMSx/linux-install-scripts)

## 🌍 Languages / Idiomas

- [🇺🇸 English](README-EN.md)
- [🇧🇷 Português](README.md) *(Atual)*

## 📋 Descrição

Script automatizado para instalação de programas essenciais em sistemas baseados em Debian/Ubuntu, incluindo compiladores, ferramentas de desenvolvimento, ferramentas de IA, navegadores, editores de código e aplicativos.

## ✅ Distribuições Suportadas

- **Debian:** 11 (Bullseye), 12 (Bookworm), 13 (Trixie)
- **Ubuntu:** 24.04+, 26.04+
- **Linux Mint:** 20+
- **Pop!_OS:** 24.04+
- **Elementary OS:** 6+
- **Zorin OS:** 16+
- **Kali Linux:** Rolling

## 🎯 Programas Instalados

### 🤖 **Ferramentas de IA**
- **Antigravity** - CLI oficial de IA do Google (via repositório APT oficial)
- **Claude Code** - CLI oficial da Anthropic via npm (`@anthropic-ai/claude-code`)
- **OpenCode** - CLI de IA open-source via npm (`opencode-ai`)
- **Gemini CLI** - CLI oficial do Google Gemini via npm (`@google/gemini-cli`)
- **Ollama** - Execução local de LLMs (opcional, `INSTALL_OLLAMA=false` por padrão)

### 🔧 **Ferramentas de Desenvolvimento**
- **Compiladores:** GCC, G++, Make, CMake, Ninja, build-essential
- **Dependências de desenvolvimento:** `libglib2.0-dev`, `libcairo2-dev`, `libssl-dev`, `libgusb-dev`, `libgirepository1.0-dev`, `libgudev-1.0-dev`, `gtk-doc-tools`
- **Linguagens:** Java (OpenJDK com fallback automático 11→17→21→25→default), Node.js, npm, Python3, pip, **uv** (gerenciador Python rápido)
- **Produtividade CLI:** Git, **GitHub CLI (`gh`)**, **CLI Moderna** (`ripgrep`, `fd-find`, `fzf`, `bat`, `btop`, `jq`, `tmux`), **lazygit & lazydocker**, **Zsh + Starship** (opcional)
- **Editores:** VSCode (via Flatpak), Cursor (pacote `.deb` oficial - Editor com IA)

### 🌐 **Navegadores**
- **Google Chrome** - Navegador principal (repositório APT oficial)
- **Brave Browser** - Navegador privado (Flatpak com fallback para repositório APT)
- **Firefox** - Navegador alternativo (APT)

### 🎮 **Plataformas de Jogos & Otimização**
- **Steam** - Maior plataforma de distribuição de jogos para PC (APT com fallback para Flatpak)
- **Lutris** - Gerenciador de jogos (APT com fallback para Flatpak)
- **Heroic Games Launcher** - Cliente para Epic Games Store e GOG (Flatpak)
- **Osu!** - Jogo de ritmo (Flatpak com fallback para AppImage)
- **WinBoat** - Executa aplicativos Windows no Linux (AppImage)
- **ProtonUp-Qt** - Gerenciador de versões GE-Proton / Wine-GE (Flatpak)
- **MangoHud** - Overlay de FPS, CPU e GPU em jogos
- **GameMode** - Otimização de performance para jogos
- **DXVK** - Variáveis de ambiente e compatibilidade DirectX para Vulkan
- **Vulkan** - API gráfica moderna (retrocompatível com Debian 11/12)

### 🎵 **Multimídia & Comunicação**
- **Spotify** - Streaming de música (Flatpak; detecta instalações prévias via Flatpak/APT/Snap)
- **yt-dlp** - Download de vídeos (via pip com fallback para APT)
- **OBS Studio** - Gravação e streaming (opcional, Flatpak)
- **Discord** - Comunicação para dev/gaming (opcional, Flatpak)

### 🛠️ **Ferramentas & Drivers**
- **AnyDesk** - Acesso remoto (Flatpak)
- **Docker e Docker Compose** - Containerização (repositório oficial Docker CE + plugin `docker compose`)
- **Driver Oficial da Huion** - Driver para tablets Huion (Kamvas, Inspiroy, etc.)
- **WireGuard** - VPN moderna e segura
- **FreeRDP 3** - Protocolo RDP moderno (`freerdp3-x11`, com fallback `freerdp2-x11`, dependência do WinBoat)
- **Fastfetch** - Ferramenta de informações do sistema (Debian 13+ e Ubuntu 24.04+, fallback para Neofetch em sistemas antigos)
- **Ferramentas divertidas (opcional):** `fortune-mod`, `cowsay`, `cmatrix`, `nyancat`

### 🔒 **Segurança & OSINT (Kali Linux Tools)**
- **Nmap** - Scanner de rede
- **Wireshark** - Analisador de pacotes
- **John the Ripper** - Quebra de senhas
- **Hydra** - Brute force
- **Aircrack-ng** - Segurança WiFi
- **SQLMap** - SQL Injection
- **Nikto** - Scanner web
- **Hashcat** - Quebra de hash
- **Gobuster** - Directory/DNS bruteforce (Go, linkado em `~/.local/bin`)
- **ffuf** - Fuzzing web (Go, linkado em `~/.local/bin`)
- **Subfinder & Nuclei** - Enumeração de subdomínios e scanner de vulnerabilidades (ProjectDiscovery via Go, linkados em `~/.local/bin`)
- **Tor + Proxychains** - Roteamento anônimo (opcional)
- **ExifTool** - Inspeção de metadados de arquivos/imagens
- **SpiderFoot** - Automação OSINT
- **Sherlock** - Busca de username em redes sociais
- **theHarvester** - Coleta de emails e informações
- **Recon-ng** - Framework de reconhecimento OSINT
- **GHunt** - OSINT de contas Google
- **PhoneInfoga** - OSINT de números de telefone
- **Maigret** - Busca avançada de username
- **Holehe** - Verificação de email em mais de 120 sites

## 🚀 Como Usar

### **🎯 Instalação Automática (Recomendado):**
```bash
# Clone o repositório
git clone https://github.com/xJCPMSx/linux-install-scripts.git
cd linux-install-scripts

# Detecção automática (executa script do Debian/Ubuntu)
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
# Interface gráfica interativa (GTK 3 + fallback Zenity/KDialog)
./gui-install.sh
```

### **📋 Instalação Manual:**
```bash
# Executar script específico do Debian/Ubuntu
cd debian
chmod +x install-programs-debian.sh
./install-programs-debian.sh

# Opções úteis do script Debian/Ubuntu
./install-programs-debian.sh --dry-run                # Simular sem modificar o sistema
./install-programs-debian.sh --profile dev-ai         # Aplicar perfil predefinido
./install-programs-debian.sh --help                   # Mostrar ajuda
```

## 📋 Pré-requisitos

- **Sistema:** Debian 11+, Ubuntu 24.04+, Linux Mint 20+, Pop!_OS 24.04+, Elementary OS 6+, Zorin OS 16+, Kali Linux Rolling
- **Permissões:** Acesso sudo
- **Conexão:** Internet estável
- **Espaço:** ~3GB para instalação completa

## 🎯 Características Principais

### **🚀 Instalação Inteligente:**
- ✅ **Detecção automática** da distribuição Debian/Ubuntu
- ✅ **Suporte completo ao Debian 13 (Trixie)** com correções de GPG e repositórios
- ✅ **Instalação seletiva** - apenas programas não instalados
- ✅ **Fallback robusto** - múltiplas fontes (repositórios, Flatpak, Snap, AppImage, .deb)
- ✅ **Retrocompatibilidade** - mantém suporte a Debian 11, Ubuntu 24.04+
- ✅ **Limpeza automática** de conflitos de repositórios
- ✅ **Mensagens informativas** durante todo o processo

### **🔧 Configuração Automática:**
- ✅ **Repositórios** oficiais adicionados (Chrome, Docker, etc.)
- ✅ **Chaves GPG** importadas automaticamente
- ✅ **Java** com fallback múltiplo automático
- ✅ **Git** preparado para uso com SSH
- ✅ **Docker** com usuário adicionado ao grupo
- ✅ **Extensões VSCode** instaladas automaticamente (nativo ou Flatpak)
- ✅ **Otimização automática** para jogos (Mesa, GPU, GameMode, DXVK, Vulkan)
- ✅ **Swap otimizado com zram (`zstd`)** e arquivos `sysctl` idempotentes em `/etc/sysctl.d/`
- ✅ **Otimizações de KDE Plasma** (desativa KDE Wallet, configura KWin/Qt/Flatpak quando KDE é detectado)
- ✅ **Habilitar TRIM** automaticamente para SSDs e ajustar `GRUB_TIMEOUT=3`
- ✅ **Desabilitar serviços desnecessários** (bluetooth, cups, avahi-daemon)
- ✅ **Firewall básico opcional (`CONFIGURE_FIREWALL`)** com `ufw` (deny incoming / allow outgoing)
- ✅ **Resumo final estruturado** (instalados, pulados, falhas) + logs em `/tmp/`

## 🗂️ Estrutura do Projeto

```
.
├── arch/
│   └── install-programs-arch.sh    # Script para Arch Linux e derivados
├── auto-install.sh                 # Detecção automática, perfis CLI, --dry-run, --doctor, --backup
├── backup/
│   └── backup.sh                   # Snapshot e restauração de configs e listas de pacotes
├── CHANGELOG.md                    # Histórico de versões
├── config/
│   └── config.conf                 # Configurações personalizáveis
├── debian/
│   ├── huion/                      # Driver oficial da Huion
│   ├── install-programs-debian.sh
│   ├── README-EN.md
│   └── README.md
├── docker/
│   ├── docker-compose.yml
│   └── Dockerfile
├── fedora/
│   └── install-programs-fedora.sh  # Script para Fedora e derivados
├── gui/
│   └── installer_gui.py            # Interface gráfica moderna GTK 3
├── gui-install.sh                  # Launcher GUI (GTK 3 + fallback Zenity / KDialog)
├── lib/
│   └── common.sh                   # Biblioteca compartilhada (perfis, dry-run, resumo, helpers)
├── LICENSE
├── opensuse/
│   ├── huion/
│   ├── install-programs-opensuse.sh
│   ├── README-EN.md
│   └── README.md
├── README-EN.md
├── README.md
├── scripts/
│   └── doctor.sh                   # Diagnóstico e auto-reparo (--fix)
└── uninstall.sh                    # Desinstalação completa ou seletiva (--only)
```

## 🐳 Docker e Docker Compose

### **🔧 Instalação Automática:**
- **Docker CE** instalado via repositório oficial
- **Docker Compose** disponível como plugin (`docker compose`)
- **Usuário adicionado ao grupo docker** (uso sem sudo após reboot)
- **Serviço habilitado e iniciado** automaticamente

### **💡 Como usar:**
```bash
# Verificar instalação
docker --version
docker compose version

# Executar container de teste
docker run hello-world
```

**⚠️ Importante:** Faça logout/login (ou reboot) após a instalação para usar Docker sem sudo.

## 🎮 Driver Oficial da Huion

### **🔧 Instalação Automática:**
- **Driver oficial** incluído no repositório (`debian/huion/`)
- **Instalação integrada** no script
- **Ícone criado** no menu de aplicações
- **Regras udev** configuradas automaticamente
- **Melhor compatibilidade** com tablets Huion

### **💡 Modelos Suportados:**
- INSPIROY H430P, H640P, H950P, H1060P
- KAMVAS GT-191, GT-221, Pro 16, Pro 22, Pro 24
- E muitos outros modelos Huion

### **📝 Como usar:**
```bash
# Após instalação, procure "Huion Tablet" no menu de aplicações
# Configure área de trabalho, botões e sensibilidade
# Para osu!: configure Raw Input: OFF nas configurações do jogo
```

**⚠️ Importante:** Reinicie o sistema após a instalação do driver para funcionamento correto.

## 📺 yt-dlp - Download de Vídeos

### **🔧 Instalação:**
- **Sucessor do youtube-dl** mais atualizado e mantido
- **Suporte a múltiplas plataformas** (YouTube, Vimeo, Twitch, SoundCloud, etc.)
- **Instalação via pip** (sempre a versão mais recente)

### **💡 Uso Básico:**
```bash
# Download de vídeo
yt-dlp "https://www.youtube.com/watch?v=VIDEO_ID"

# Download apenas do áudio (MP3)
yt-dlp -x --audio-format mp3 "URL_DO_VIDEO"

# Download em qualidade específica
yt-dlp -f "best[height<=720]" "URL_DO_VIDEO"

# Download de playlist completa
yt-dlp "URL_DA_PLAYLIST"
```

## 🔒 WireGuard - VPN Moderna

### **🔧 Instalação Automática:**
- **VPN moderna, rápida e segura**
- **Configuração simplificada** comparado a OpenVPN
- **Instalado automaticamente** via apt (wireguard wireguard-tools)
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

# Habilitar no boot
sudo systemctl enable wg-quick@wg0

# Ver status
sudo wg show
```

## 🔐 Ferramentas de Segurança - Guia Completo

### **🛡️ Nmap - Scanner de Rede**

O Nmap é a ferramenta padrão para reconhecimento de rede e scanning de portas.

```bash
# Scan básico de portas
nmap 192.168.1.1

# Scan de portas específicas
nmap -p 22,80,443 192.168.1.1

# Scan completo com detecção de serviços e versões
nmap -sV -sC -p- 192.168.1.1

# Scan de rede inteira (descoberta de hosts)
nmap -sn 192.168.1.0/24

# Scan stealthy (SYN)
nmap -sS 192.168.1.1

# Scan UDP
nmap -sU 192.168.1.1

# Detectar sistema operacional
nmap -O 192.168.1.1

# Output para arquivo
nmap -oN scan.txt 192.168.1.1
```

### **📡 Wireshark - Analisador de Pacotes**

Capture e analise tráfego de rede em tempo real.

```bash
# Iniciar Wireshark (modo gráfico)
sudo wireshark

# Captura de interface específica
sudo wireshark -i eth0

# Captura com filtro específico
sudo wireshark -i eth0 -f "port 80"

# Salvar captura para arquivo
sudo wireshark -i eth0 -w captura.pcap

# Análise via CLI (tshark)
sudo tshark -i eth0 -c 100
```

### **🔓 Hydra - Brute Force**

Ferramenta de força bruta para testes de autenticação.

```bash
# Brute force em SSH
hydra -l usuario -P wordlist.txt ssh://192.168.1.1

# Brute force em HTTP POST
hydra -l admin -P wordlist.txt 192.168.1.1 http-post-form "/login:user=^USER^&pass=^PASS^:F=incorrect"

# Brute force em FTP
hydra -l ftp -P wordlist.txt ftp://192.168.1.1

# Brute force em MySQL
hydra -l root -P wordlist.txt 192.168.1.1 mysql

# Usar arquivo de usuários
hydra -L usuarios.txt -P wordlist.txt ssh://192.168.1.1
```

### **💉 SQLMap - SQL Injection**

Automatiza a detecção e exploração de vulnerabilidades SQL Injection.

```bash
# Testar URL para SQLi
sqlmap -u "http://alvo.com/pagina.php?id=1"

# Enumeração de databases
sqlmap -u "http://alvo.com/pagina.php?id=1" --dbs

# Listar tabelas de uma database
sqlmap -u "http://alvo.com/pagina.php?id=1" -D nome_db --tables

# Extrair dados de uma tabela
sqlmap -u "http://alvo.com/pagina.php?id=1" -D nome_db -T usuarios --dump

# Obter shell interativo
sqlmap -u "http://alvo.com/pagina.php?id=1" --os-shell

# Usar Tor para anonimato
sqlmap -u "http://alvo.com/pagina.php?id=1" --tor --tor-type=SOCKS5
```

## 🔍 Ferramentas de OSINT - Guia Completo

### **📂 Localização das Ferramentas**

As ferramentas OSINT são instaladas em `~/osint-tools/` (e via `pipx`) e disponibilizadas globalmente em `~/.local/bin` via `PATH`:

```
~/osint-tools/
├── sherlock/          # Sherlock
├── theHarvester/      # theHarvester
├── recon-ng/          # Recon-ng
├── phoneinfoga/       # PhoneInfoga
└── spiderfoot/        # SpiderFoot
```

**Ferramentas disponíveis globalmente:**
- `sherlock`, `maigret`, `holehe`, `ghunt`
- `theHarvester`, `recon-ng`, `phoneinfoga`
- `spiderfoot` / `sf` e `sfcli`

### **🔎 Sherlock - Busca de Username**

Encontre contas em redes sociais por username.

```bash
# Busca básica
sherlock usuario

# Busca com saída em CSV
sherlock usuario --csv

# Busca com timeout personalizado
sherlock usuario --timeout 10

# Salvar resultados em arquivo
sherlock usuario --output resultados.txt
```

### **🌐 theHarvester - Coleta de Emails**

Colete emails, subdomínios e IPs de fontes públicas.

```bash
# Coleta básica de emails/subdomínios
theHarvester -d exemplo.com -b duckduckgo

# Múltiplas fontes públicas
theHarvester -d exemplo.com -b crtsh,hackertarget,yahoo

# Coleta com DNS lookup
theHarvester -d exemplo.com -b shodan -n

# Salvar resultados
theHarvester -d exemplo.com -b all -f resultados.html

# Limite de resultados
theHarvester -d exemplo.com -b duckduckgo -l 100
```

### **🎯 Maigret - Busca Avançada de Username**

Versão avançada do Sherlock com mais plataformas. Por padrão, `maigret usuario` exibe os resultados apenas no terminal (a pasta `reports/` só recebe arquivos quando uma flag de formato como `--txt`, `--html`, `--csv`, `--pdf` ou `-J` é informada).

```bash
# Busca básica (apenas terminal)
maigret usuario

# Salvar relatórios em reports/ (TXT, HTML e CSV)
maigret usuario --txt --html --csv

# Busca detalhada (verbose)
maigret usuario -v

# Busca sem barra de progresso
maigret usuario --no-progressbar

# Salvar em JSON
maigret usuario -J simple

# Usar proxy
maigret usuario --proxy socks5://127.0.0.1:9050
```

### **📧 Holehe - Verificação de Email**

Verifique se um email existe em mais de 120 serviços.

```bash
# Verificação básica
holehe email@exemplo.com

# Apenas serviços encontrados
holehe email@exemplo.com --only-used

# Sem cores no terminal
holehe email@exemplo.com --no-color

# Timeout personalizado
holehe email@exemplo.com -T 5
```

### **📱 GHunt - OSINT de Contas Google**

Extraia informações de contas Google pelo email ou ID.

```bash
# Informações por email
ghunt email email@exemplo.com

# Informações por ID do Google
ghunt gaia 1182...ID

# Autenticação / configurar cookies
ghunt login
```

### **📞 PhoneInfoga - OSINT de Telefone**

Colete informações sobre números de telefone.

```bash
# Scan básico
phoneinfoga scan -n +5511999999999

# Listar scanners disponíveis
phoneinfoga scanners

# Iniciar interface web
phoneinfoga serve -p 5000
```

### **🕷️ SpiderFoot - Automação OSINT**

Interface web para OSINT automatizado.

```bash
# Iniciar interface web (porta 5001)
sf -l 127.0.0.1:5001

# Scan via linha de comando
sf -s example.com -m sfp_arin,sfp_dnsresolve

# Conectar via CLI ao servidor web
sfcli -s http://127.0.0.1:5001
```

**Acesse:** http://localhost:5001 para interface gráfica

---

## ⚙️ Configuração Personalizada

Edite o arquivo `../config/config.conf` para personalizar a instalação:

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
INSTALL_CLAUDE_CODE=true
INSTALL_OPENCODE=true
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
```

Depois execute:
```bash
./install-programs-debian.sh
```

## 🗑️ Desinstalação

Para remover todos os programas instalados ou apenas categorias específicas:

```bash
# Na raiz do projeto
cd ..
./uninstall.sh
./uninstall.sh --only osint,gaming
```

## 📝 Notas Importantes

- ✅ **Instalação inteligente** - Detecta programas já instalados
- ✅ **Múltiplas tentativas** - Tenta diferentes métodos de instalação
- ✅ **Retrocompatibilidade** - Suporte a Debian 11, Ubuntu 24.04+
- ✅ **Suporte Debian 13 (Trixie)** - Correções completas de repositórios e GPG
- ✅ **Fastfetch** como padrão (Neofetch fallback em sistemas antigos)
- ✅ **FreeRDP 3** - Compatibilidade com Debian 13
- ⚠️ **Reboot recomendado** após instalação do Docker e Driver Huion
- ⚠️ **VSCode:** Instalado via Flatpak para evitar conflitos
- ⚠️ **Spotify:** Instalado via Flatpak (detecta instalações prévias via Flatpak/APT/Snap)
- ⚠️ **Java:** Fallback múltiplo automático (11→17→21→25→default)

## 🔗 Links Úteis

- **Repositório:** https://github.com/xJCPMSx/linux-install-scripts
- **Issues:** https://github.com/xJCPMSx/linux-install-scripts/issues

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](../LICENSE) para mais detalhes.

---

**🎉 Desenvolvido para facilitar a configuração de ambientes de desenvolvimento em sistemas baseados em Debian/Ubuntu!**