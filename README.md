<!-- Markdown version -->
# Scripts de Instalação Linux

<p align="center">
  <img src="https://img.shields.io/badge/Version-1.2--stable-green.svg" alt="Version">
  <img src="https://img.shields.io/badge/Linux-Supported-brightgreen.svg" alt="Linux">
  <img src="https://img.shields.io/badge/Debian-11%20%7C%2012%20%7C%2013-A80030?logo=debian" alt="Debian">
  <img src="https://img.shields.io/badge/Ubuntu-24.04%2B-E95420?logo=ubuntu" alt="Ubuntu">
  <img src="https://img.shields.io/badge/openSUSE-Supported-35B44A?logo=opensuse" alt="openSUSE">
  <img src="https://img.shields.io/badge/Fedora-Supported-51A2DA?logo=fedora" alt="Fedora">
  <img src="https://img.shields.io/badge/Arch-Supported-1793D1?logo=archlinux" alt="Arch">
  <img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="License">
</p>

## 🌍 Languages / Idiomas

- [🇺🇸 English](README-EN.md)
- [🇧🇷 Português](README.md) *(Atual)*

## 📋 Descrição

Coleção de scripts automatizados para instalação de programas essenciais em diferentes distribuições Linux, incluindo compiladores, ferramentas de desenvolvimento, ferramentas de IA, navegadores, editores de código e aplicativos.

## ✅ Distribuições Suportadas

### **openSUSE**
- ✅ **openSUSE Leap 15.3+**
- ✅ **openSUSE Tumbleweed**

### **Debian/Ubuntu**
- ✅ **Debian 11+** (Bullseye, Bookworm, Trixie)
- ✅ **Ubuntu 24.04+** (incluindo 26.04 LTS e não-LTS)
- ✅ **Linux Mint 20+**
- ✅ **Pop!_OS 24.04+**
- ✅ **Elementary OS 6+**
- ✅ **Zorin OS 16+**
- ✅ **Kali Linux Rolling**

### **Fedora / Arch Linux**
- ✅ **Fedora / RHEL / CentOS / Rocky / AlmaLinux** (`dnf`)
- ✅ **Arch Linux / Manjaro / EndeavourOS / CachyOS** (`pacman`)

## 🎯 Scripts Disponíveis

### **🖥️ Instalação Automática (Recomendado):**
```bash
# Detecção automática de distribuição
git clone https://github.com/xJCPMSx/linux-install-scripts.git
cd linux-install-scripts
./auto-install.sh

# Opções avançadas do auto-install.sh
./auto-install.sh --profile dev-ai           # Perfis: full, dev-ai, gaming, sec-osint, minimal
./auto-install.sh --profile gaming --dry-run # Simular instalação sem modificar o sistema
./auto-install.sh --doctor                   # Diagnosticar saúde do ambiente
./auto-install.sh --doctor --fix             # Diagnosticar e auto-reparar symlinks/PATH
./auto-install.sh --backup                   # Criar backup das configurações atuais
./auto-install.sh --test-detect              # Testar detecção da distro sem instalar
./auto-install.sh --version                  # Mostrar versão
./auto-install.sh --help                     # Mostrar ajuda
```

### **🖼️ Interface Gráfica (GTK 3 com fallback Zenity / KDialog):**
```bash
# Abre a interface moderna com categorias, busca, perfis, Doctor, Backup,
# exportar/importar .conf, simulação (--dry-run) e desinstalação seletiva
./gui-install.sh

# Opções úteis
./gui-install.sh --gtk       # Forçar interface GTK 3
./gui-install.sh --zenity    # Forçar checklist via Zenity
./gui-install.sh --kdialog   # Forçar checklist via KDialog
```

### **📋 Instalação Manual por Distribuição:**

| Distribuição | Script | Documentação | Status |
|--------------|--------|--------------|--------|
| **Debian/Ubuntu** | `debian/install-programs-debian.sh` | [debian/README.md](debian/README.md) | ✅ Estável v1.2 |
| **openSUSE** | `opensuse/install-programs-opensuse.sh` | [opensuse/README.md](opensuse/README.md) | ✅ Estável v1.2 |
| **Fedora / RHEL** | `fedora/install-programs-fedora.sh` | — | ✅ Estável v1.2 |
| **Arch / Manjaro** | `arch/install-programs-arch.sh` | — | ✅ Estável v1.2 |

### **🗑️ Desinstalação (Completa ou Seletiva):**
```bash
# Desinstalação interativa completa
./uninstall.sh

# Desinstalação seletiva por chave
./uninstall.sh --only INSTALL_SHERLOCK,INSTALL_OLLAMA,INSTALL_STEAM
```

### **💾 Backup e Diagnóstico:**
```bash
# Criar, listar ou restaurar backups de configurações
./backup/backup.sh create
./backup/backup.sh list
./backup/backup.sh stats

# Verificar saúde do ambiente e reparar symlinks/PATH
./scripts/doctor.sh --fix
```

## 🗂️ Estrutura do Projeto

```
.
├── .github/
│   └── workflows/
│       └── ci.yml            # Pipeline CI (ShellCheck e teste de detecção)
├── arch/
│   └── install-programs-arch.sh
├── auto-install.sh           # CLI principal (detecção, perfis, dry-run, doctor, backup)
├── backup/
│   └── backup.sh             # Backup/restauração de configs e listas de pacotes
├── CHANGELOG.md              # Histórico de versões
├── config/
│   └── config.conf           # Configurações personalizáveis
├── debian/
│   ├── huion/                # Driver oficial da Huion
│   ├── install-programs-debian.sh
│   ├── README-EN.md
│   └── README.md
├── docker/
│   ├── docker-compose.yml    # Ambiente containerizado (portas 3000, 5000, 8080)
│   └── Dockerfile            # Imagem base Ubuntu 22.04
├── fedora/
│   └── install-programs-fedora.sh
├── gui/
│   └── installer_gui.py      # Interface gráfica moderna GTK 3
├── gui-install.sh            # Launcher GUI (GTK 3 + fallback Zenity / KDialog)
├── lib/
│   └── common.sh             # Biblioteca compartilhada (logging, perfis, dry-run, firewall, AI/CLI)
├── LICENSE
├── opensuse/
│   ├── huion/                # Driver oficial da Huion
│   ├── install-programs-opensuse.sh
│   ├── README-EN.md
│   └── README.md
├── README-EN.md
├── README.md
├── scripts/
│   └── doctor.sh             # Diagnóstico e auto-reparo (--doctor --fix)
└── uninstall.sh              # Desinstalação completa ou seletiva (--only)
```

## 🎯 Recursos Principais

### **🚀 Instalação Inteligente:**
- ✅ Detecção automática de distribuição Linux (Debian/Ubuntu, openSUSE, Fedora, Arch)
- ✅ Perfis prontos (`full`, `dev-ai`, `gaming`, `sec-osint`, `minimal`) e modo `--dry-run`
- ✅ Logging persistente com rotação em `~/.linux-install-scripts/logs/` e relatório final real
- ✅ Backup automático antes da instalação (`backup/backup.sh`) e verificador `--doctor --fix`
- ✅ Interface GTK 3 com busca, detecção de status, exportar/importar `.conf` e desinstalação seletiva

### **🤖 Ferramentas de IA (v1.2-stable):**
- ✅ Cursor - Editor de código com IA (`.deb` no Debian/Ubuntu; AppImage extraído no openSUSE)
- ✅ Antigravity - CLI oficial de IA do Google (APT no Debian/Ubuntu; script oficial `agy` nas demais)
- ✅ Claude Code (`@anthropic-ai/claude-code`), Gemini CLI (`@google/gemini-cli`) e OpenCode CLI
- ✅ Ollama - Execução de LLMs locais (opcional)

### **⌨️ Terminal & Produtividade Dev:**
- ✅ GitHub CLI (`gh`), `ripgrep`, `fd`, `fzf`, `bat`, `btop`, `jq`, `tmux`
- ✅ `uv` (gerenciador Python rápido), `lazygit`, `lazydocker` e `zsh` + `starship` (opcional)

### **🖥️ Ferramentas do Sistema:**
- ✅ Fastfetch/Neofetch - Informações do sistema (detecção automática com fallback)
- ✅ yt-dlp - Download de vídeos
- ✅ Docker e Docker Compose - Containerização
- ✅ Ferramentas divertidas - `fortune`, `cowsay`, `cmatrix`, `nyancat` (opcional)

### **🔒 Segurança & OSINT:**
- ✅ Nmap, Wireshark, John the Ripper, Hydra, Aircrack-ng, Tor + Proxychains
- ✅ SQLMap, Nikto, Hashcat, Gobuster, ffuf, Subfinder, Nuclei
- ✅ SpiderFoot, Sherlock, theHarvester, Recon-ng, GHunt, Holehe, Maigret, PhoneInfoga, ExifTool

### **🎮 Otimização para Jogos & Mídia:**
- ✅ Steam, Lutris, Heroic, Osu!, WinBoat, ProtonUp-Qt, MangoHud, OBS Studio, Discord
- ✅ GameMode, DXVK, Vulkan (retrocompatível)
- ✅ Otimização de GPU, Memória e gráficos Intel (openSUSE)

### **🔧 Configuração Automática:**
- ✅ Firewall automático (`ufw` no Debian/Arch; `firewalld` no openSUSE/Fedora)
- ✅ Docker e Docker Compose com usuário no grupo `docker`
- ✅ Driver Oficial da Huion para tablets
- ✅ WireGuard VPN
- ✅ Swap otimizado com **zram** (`zstd`) e `sysctl` idempotente em `/etc/sysctl.d/`
- ✅ TRIM automático para SSDs e otimizações de KDE Plasma (quando detectado)
- ✅ Java, Git, Node.js configurados automaticamente

## 📖 Guias de Uso Rápido

### **📂 Localização das Ferramentas OSINT**

As ferramentas de OSINT e Segurança são instaladas em:
```
~/osint-tools/
```

**Ferramentas disponíveis globalmente (via `~/.local/bin` no `PATH`):**
- `sherlock`, `maigret`, `holehe`, `ghunt`
- `theHarvester`, `recon-ng`, `phoneinfoga`
- `spiderfoot` / `sf` e `sfcli`

---

### **🔎 Sherlock - Busca de Username**

```bash
# Busca básica
sherlock usuario

# Salvar resultados em CSV
sherlock usuario --csv

# Salvar resultados em arquivo
sherlock usuario --output resultados.txt
```

### **🕷️ SpiderFoot - OSINT Automatizado**

```bash
# Iniciar interface web (porta 5001)
sf -l 127.0.0.1:5001

# CLI conectado ao servidor
sfcli -s http://127.0.0.1:5001
```
**Acesse:** http://localhost:5001 para interface gráfica

### **🎯 Maigret - Busca Avançada de Username**

```bash
# Busca exibindo apenas no terminal (cria reports/ vazia se nenhum formato for informado)
maigret usuario

# Salvar relatórios em reports/ (TXT, HTML e CSV)
maigret usuario --txt --html --csv

# Salvar em JSON
maigret usuario -J simple

# Modo verbose
maigret usuario -v
```

### **📞 PhoneInfoga - OSINT de Telefone**

```bash
# Scan básico
phoneinfoga scan -n +5511999999999

# Listar scanners disponíveis
phoneinfoga scanners
```

### **🛡️ Nmap - Scanner de Rede**

```bash
# Scan básico
nmap 192.168.1.1

# Scan completo com detecção de serviços
nmap -sV -sC -p- 192.168.1.1

# Scan de rede inteira (descoberta de hosts)
nmap -sn 192.168.1.0/24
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

### **🔓 Hydra - Brute Force**

```bash
# SSH brute force
hydra -l usuario -P wordlist.txt ssh://192.168.1.1

# HTTP POST
hydra -l admin -P wordlist.txt 192.168.1.1 http-post-form "/login:user=^USER^&pass=^PASS^:F=incorrect"
```

---

## 🧠 Inteligência de Fallback

### **Fastfetch / Neofetch**

O script detecta automaticamente o sistema operacional e instala a ferramenta de informações mais adequada:

| Sistema | Ferramenta |
|---------|------------|
| **Debian 13+** | Fastfetch |
| **Ubuntu 24.04+ (incl. 26.04)** | Fastfetch |
| **Debian 11/12** | Neofetch (fallback) |
| **openSUSE** | Fastfetch (fallback para Neofetch) |

**Lógica implementada (Debian/Ubuntu):**
```bash
source /etc/os-release
if [[ "$ID" == "debian" && "${VERSION_ID%%.*}" -ge 13 ]] || [[ "$ID" == "ubuntu" && "${VERSION_ID%%.*}" -ge 24 ]]; then
    apt_install fastfetch
else
    apt_install neofetch
fi
```

---

## 🐳 Ambiente Docker e CI

O repositório inclui um ambiente containerizado de testes/desenvolvimento em `docker/` e validação automatizada via GitHub Actions (`.github/workflows/ci.yml` com `shellcheck` e `./auto-install.sh --test-detect`):

```bash
# Construir e subir o ambiente Docker
cd docker
docker compose up -d linux-install-scripts

# Executar o serviço de teste de detecção
docker compose run --rm test-environment
```

---

## 📝 Notas Importantes

- ✅ Scripts testados e funcionais (v1.1-stable)
- ✅ Retrocompatibilidade com Debian 11, Ubuntu 24.04+
- ✅ Suporte completo ao Debian 13 (Trixie)
- ✅ Ferramentas de IA: Cursor, Antigravity, Claude Code (e OpenCode no openSUSE)
- ✅ Fallback inteligente para Fastfetch/Neofetch
- ✅ Swap com zram (`zstd`) e `sysctl` idempotente em `/etc/sysctl.d/`
- ⚠️ Reinicialização recomendada após Docker e Driver Huion

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](LICENSE) para mais detalhes.

---

**🎉 Scripts desenvolvidos para facilitar a configuração de ambientes de desenvolvimento em Linux!**