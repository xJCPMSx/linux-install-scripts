#!/usr/bin/env python3
"""
Interface Gráfica Moderna (GTK 3) para Linux Install Scripts v1.3-stable.
Permite selecionar ferramentas por categoria ou perfil, detectar o que já está
instalado, exportar/importar perfis, criar/restaurar backups (incluindo pacotes),
atualizar todo o ambiente (--update), criar atalho no menu (.desktop), executar
diagnóstico (--doctor), simular (--dry-run), instalar e desinstalar seletivamente.
"""

import os
import re
import shutil
import signal
import subprocess
import sys
import threading
from dataclasses import dataclass
from pathlib import Path
from typing import Callable, Dict, List, Optional, Tuple

import gi

gi.require_version("Gdk", "3.0")
gi.require_version("Gtk", "3.0")
from gi.repository import Gdk, GLib, Gtk, Pango  # noqa: E402

APP_VERSION = "1.3-stable"
SCRIPT_DIR = Path(__file__).resolve().parent
REPO_ROOT = SCRIPT_DIR.parent
CONFIG_PATH = REPO_ROOT / "config" / "config.conf"
AUTO_INSTALL_PATH = REPO_ROOT / "auto-install.sh"
UNINSTALL_PATH = REPO_ROOT / "uninstall.sh"
BACKUP_PATH = REPO_ROOT / "backup" / "backup.sh"
DOCTOR_PATH = REPO_ROOT / "scripts" / "doctor.sh"
UPDATE_PATH = REPO_ROOT / "scripts" / "update.sh"
GUI_LAUNCHER_PATH = REPO_ROOT / "gui-install.sh"
DESKTOP_ENTRY_PATH = Path.home() / ".local" / "share" / "applications" / "linux-install-scripts.desktop"

ANSI_ESCAPE_RE = re.compile(r"\x1B(?:[@-Z\\-_]|\[[0-?]*[ -/]*[@-~])")


@dataclass
class ToolItem:
    key: str
    name: str
    category: str
    description: str
    method_debian: str
    method_opensuse: str
    kind: str = "tool"  # "tool" or "optimization"
    only_family: Optional[str] = None


def detect_distro() -> Tuple[str, str, str]:
    """Retorna (id, pretty_name, family: debian|opensuse|fedora|arch|other)."""
    distro_id = "unknown"
    pretty = "Linux"
    os_release = Path("/etc/os-release")
    if os_release.exists():
        data: Dict[str, str] = {}
        for line in os_release.read_text(errors="ignore").splitlines():
            if "=" in line and not line.strip().startswith("#"):
                k, v = line.split("=", 1)
                data[k.strip()] = v.strip().strip('"').strip("'")
        distro_id = data.get("ID", "unknown").lower()
        pretty = data.get("PRETTY_NAME") or f"{distro_id} {data.get('VERSION_ID', '')}".strip()

    if distro_id in {"debian", "ubuntu", "linuxmint", "pop", "elementary", "zorin", "kali"}:
        family = "debian"
    elif distro_id in {"opensuse", "opensuse-leap", "opensuse-tumbleweed"}:
        family = "opensuse"
    elif distro_id in {"fedora", "rhel", "centos", "rocky", "almalinux"}:
        family = "fedora"
    elif distro_id in {"arch", "manjaro", "endeavouros", "cachyos"}:
        family = "arch"
    else:
        family = "other"
    return distro_id, pretty, family


def _get_flatpak_apps() -> set:
    apps = set()
    if not shutil.which("flatpak"):
        return apps
    try:
        out = subprocess.check_output(
            ["flatpak", "list", "--app", "--columns=application"],
            text=True,
            stderr=subprocess.DEVNULL,
            timeout=4,
        )
        apps.update(line.strip() for line in out.splitlines() if line.strip())
    except Exception:
        pass
    return apps


def _get_dpkg_installed() -> set:
    pkgs = set()
    if not shutil.which("dpkg-query"):
        return pkgs
    try:
        out = subprocess.check_output(
            ["dpkg-query", "-W", "-f=${Package}\n"],
            text=True,
            stderr=subprocess.DEVNULL,
            timeout=4,
        )
        pkgs.update(line.strip() for line in out.splitlines() if line.strip())
    except Exception:
        pass
    return pkgs


def _get_rpm_installed() -> set:
    pkgs = set()
    if not shutil.which("rpm"):
        return pkgs
    try:
        out = subprocess.check_output(
            ["rpm", "-qa", "--qf", "%{NAME}\n"],
            text=True,
            stderr=subprocess.DEVNULL,
            timeout=5,
        )
        pkgs.update(line.strip() for line in out.splitlines() if line.strip())
    except Exception:
        pass
    return pkgs


def _get_pacman_installed() -> set:
    pkgs = set()
    if not shutil.which("pacman"):
        return pkgs
    try:
        out = subprocess.check_output(
            ["pacman", "-Qq"],
            text=True,
            stderr=subprocess.DEVNULL,
            timeout=4,
        )
        pkgs.update(line.strip() for line in out.splitlines() if line.strip())
    except Exception:
        pass
    return pkgs


class InstallDetector:
    """Detecta rapidamente quais ferramentas e otimizações já estão presentes no sistema."""

    def __init__(self) -> None:
        self.home = Path.home()
        self.flatpaks: set = set()
        self.dpkg_pkgs: set = set()
        self.rpm_pkgs: set = set()
        self.pacman_pkgs: set = set()
        self.refresh_caches()

    def refresh_caches(self) -> None:
        self.flatpaks = _get_flatpak_apps()
        self.dpkg_pkgs = _get_dpkg_installed()
        self.rpm_pkgs = _get_rpm_installed()
        self.pacman_pkgs = _get_pacman_installed()

    def has_cmd(self, *names: str) -> bool:
        extra_dirs = (
            self.home / ".local" / "bin",
            self.home / "go" / "bin",
            Path("/usr/sbin"),
            Path("/sbin"),
            Path("/usr/local/sbin"),
        )
        for name in names:
            if shutil.which(name):
                return True
            if any((d / name).exists() for d in extra_dirs):
                return True
        return False

    def has_flatpak(self, app_id: str) -> bool:
        return app_id in self.flatpaks

    def has_pkg(self, *names: str) -> bool:
        return any(n in self.dpkg_pkgs or n in self.rpm_pkgs or n in self.pacman_pkgs for n in names)

    def has_path(self, *paths: Path) -> bool:
        return any(p.exists() for p in paths)

    def _service_is_enabled(self, unit: str) -> Optional[bool]:
        if not shutil.which("systemctl"):
            return None
        try:
            res = subprocess.run(
                ["systemctl", "is-enabled", unit],
                text=True,
                stdout=subprocess.PIPE,
                stderr=subprocess.DEVNULL,
                timeout=2,
            )
            out = res.stdout.strip()
            if out == "enabled":
                return True
            if out in {"disabled", "masked", "static", "indirect", "not-found"} or res.returncode != 0:
                return False
        except Exception:
            pass
        return None

    def _grub_timeout_optimized(self) -> Optional[bool]:
        grub = Path("/etc/default/grub")
        if not grub.exists():
            return None
        try:
            last_val = None
            for line in grub.read_text(errors="ignore").splitlines():
                s = line.strip()
                if s.startswith("GRUB_TIMEOUT="):
                    last_val = s.split("=", 1)[1].strip().strip('"').strip("'")
            return last_val == "3"
        except Exception:
            return None

    def _services_disabled(self) -> Optional[bool]:
        if not shutil.which("systemctl"):
            return None
        for svc in ("bluetooth", "cups", "avahi-daemon"):
            if self._service_is_enabled(svc) is True:
                return False
        return True

    def _firewall_configured(self) -> Optional[bool]:
        if self.has_cmd("ufw"):
            if self._service_is_enabled("ufw") is True:
                return True
            ufw_conf = Path("/etc/ufw/ufw.conf")
            if ufw_conf.exists() and "ENABLED=yes" in ufw_conf.read_text(errors="ignore"):
                return True
            return False
        if self.has_cmd("firewall-cmd"):
            return self._service_is_enabled("firewalld") is True
        return False

    def _gaming_env_configured(self) -> bool:
        bashrc = self.home / ".bashrc"
        if not bashrc.exists():
            return False
        text = bashrc.read_text(errors="ignore")
        return "MESA_GL_THREAD=1" in text or "DXVK_ASYNC=1" in text

    def _kde_wallet_disabled(self) -> Optional[bool]:
        is_kde = bool(os.environ.get("KDE_FULL_SESSION")) or os.environ.get("XDG_CURRENT_DESKTOP", "").upper() == "KDE"
        if not is_kde:
            return None
        kwalletrc = self.home / ".config" / "kwalletrc"
        if not kwalletrc.exists():
            return False
        return "Enabled=false" in kwalletrc.read_text(errors="ignore")

    def is_installed(self, key: str) -> Optional[bool]:
        h = self.home
        osint = h / "osint-tools"
        checks: Dict[str, Callable[[], Optional[bool]]] = {
            # IA
            "INSTALL_ANTIGRAVITY": lambda: self.has_cmd("antigravity", "agy") or self.has_path(Path("/usr/bin/antigravity")),
            "INSTALL_CLAUDE_CODE": lambda: self.has_cmd("claude"),
            "INSTALL_GEMINI_CLI": lambda: self.has_cmd("gemini"),
            "INSTALL_OPENCODE": lambda: self.has_cmd("opencode"),
            "INSTALL_OLLAMA": lambda: self.has_cmd("ollama"),
            "INSTALL_CURSOR": lambda: self.has_cmd("cursor") or self.has_path(h / "Applications/cursor/cursor", h / "Applications/cursor.AppImage"),
            # Desenvolvimento
            "INSTALL_VSCODE": lambda: self.has_cmd("code") or self.has_flatpak("com.visualstudio.code"),
            "INSTALL_COMPILERS": lambda: self.has_cmd("gcc", "g++") and self.has_cmd("cmake") and self.has_cmd("git"),
            "INSTALL_DEVELOPMENT_DEPS": lambda: self.has_pkg("libglib2.0-dev", "glib2-devel", "glib2"),
            "INSTALL_JAVA": lambda: self.has_cmd("java"),
            "INSTALL_NODEJS": lambda: self.has_cmd("node") and self.has_cmd("npm"),
            "INSTALL_DOCKER": lambda: self.has_cmd("docker"),
            # Terminal & Produtividade
            "INSTALL_GH_CLI": lambda: self.has_cmd("gh"),
            "INSTALL_MODERN_CLI": lambda: self.has_cmd("rg") and self.has_cmd("fzf") and self.has_cmd("btop") and self.has_cmd("jq"),
            "INSTALL_ZSH_STARSHIP": lambda: self.has_cmd("zsh") and self.has_cmd("starship"),
            "INSTALL_UV": lambda: self.has_cmd("uv"),
            "INSTALL_LAZYTOOLS": lambda: self.has_cmd("lazygit") and self.has_cmd("lazydocker"),
            # Navegadores
            "INSTALL_CHROME": lambda: self.has_cmd("google-chrome", "google-chrome-stable") or self.has_flatpak("com.google.Chrome"),
            "INSTALL_BRAVE": lambda: self.has_cmd("brave", "brave-browser") or self.has_flatpak("com.brave.Browser"),
            "INSTALL_FIREFOX": lambda: self.has_cmd("firefox") or self.has_flatpak("org.mozilla.firefox"),
            # Jogos & Multimídia
            "INSTALL_STEAM": lambda: self.has_cmd("steam") or self.has_flatpak("com.valvesoftware.Steam"),
            "INSTALL_LUTRIS": lambda: self.has_cmd("lutris") or self.has_flatpak("net.lutris.Lutris"),
            "INSTALL_HEROIC": lambda: self.has_cmd("heroic") or self.has_flatpak("com.heroicgameslauncher.hgl"),
            "INSTALL_OSU": lambda: self.has_cmd("osu", "osu!") or self.has_flatpak("com.github.ppy.osu") or self.has_path(h / "Applications/osu.AppImage"),
            "INSTALL_WINBOAT": lambda: self.has_cmd("winboat") or self.has_path(h / "Applications/WinBoat.AppImage"),
            "INSTALL_PROTONUP_QT": lambda: self.has_flatpak("net.davidotek.pupgui2") or self.has_cmd("pupgui2"),
            "INSTALL_MANGOHUD": lambda: self.has_cmd("mangohud") or self.has_pkg("mangohud"),
            "INSTALL_OBS_STUDIO": lambda: self.has_cmd("obs") or self.has_flatpak("com.obsproject.Studio"),
            "INSTALL_DISCORD": lambda: self.has_cmd("discord", "vesktop") or self.has_flatpak("com.discordapp.Discord"),
            "INSTALL_SPOTIFY": lambda: self.has_cmd("spotify") or self.has_flatpak("com.spotify.Client") or self.has_pkg("spotify-client"),
            "INSTALL_YTDLP": lambda: self.has_cmd("yt-dlp"),
            # Sistema & Drivers
            "INSTALL_ANYDESK": lambda: self.has_cmd("anydesk") or self.has_flatpak("com.anydesk.Anydesk"),
            "INSTALL_HUION_DRIVER": lambda: self.has_cmd("huiontablet") or self.has_path(Path("/usr/lib/huiontablet/huiontablet")),
            "INSTALL_WIREGUARD": lambda: self.has_cmd("wg", "wg-quick"),
            "INSTALL_FLATPAK": lambda: self.has_cmd("flatpak"),
            "INSTALL_SNAP": lambda: self.has_cmd("snap"),
            "INSTALL_FUN_TOOLS": lambda: self.has_cmd("fortune") and self.has_cmd("cowsay") and self.has_cmd("cmatrix"),
            # Segurança
            "INSTALL_NMAP": lambda: self.has_cmd("nmap"),
            "INSTALL_WIRESHARK": lambda: self.has_cmd("wireshark"),
            "INSTALL_JOHN": lambda: self.has_cmd("john") or self.has_pkg("john"),
            "INSTALL_HYDRA": lambda: self.has_cmd("hydra"),
            "INSTALL_AIRCRACK": lambda: self.has_cmd("aircrack-ng"),
            "INSTALL_SQLMAP": lambda: self.has_cmd("sqlmap"),
            "INSTALL_NIKTO": lambda: self.has_cmd("nikto"),
            "INSTALL_HASHCAT": lambda: self.has_cmd("hashcat"),
            "INSTALL_GOBUSTER": lambda: self.has_cmd("gobuster"),
            "INSTALL_FFUF": lambda: self.has_cmd("ffuf"),
            "INSTALL_SUBFINDER": lambda: self.has_cmd("subfinder"),
            "INSTALL_NUCLEI": lambda: self.has_cmd("nuclei"),
            "INSTALL_TOR_PROXYCHAINS": lambda: self.has_cmd("tor") and self.has_cmd("proxychains4", "proxychains"),
            # OSINT
            "INSTALL_SHERLOCK": lambda: self.has_cmd("sherlock") or self.has_path(osint / "sherlock/venv/bin/sherlock"),
            "INSTALL_THEHARVESTER": lambda: self.has_cmd("theHarvester", "theharvester") or self.has_path(osint / "theHarvester/venv/bin/theHarvester"),
            "INSTALL_RECONNG": lambda: self.has_cmd("recon-ng") or self.has_path(osint / "recon-ng/recon-ng"),
            "INSTALL_SPIDERFOOT": lambda: self.has_cmd("spiderfoot", "sf") or self.has_path(osint / "spiderfoot/sf.py"),
            "INSTALL_GHUNT": lambda: self.has_cmd("ghunt"),
            "INSTALL_PHONEINFOGA": lambda: self.has_cmd("phoneinfoga") or self.has_path(osint / "phoneinfoga/phoneinfoga"),
            "INSTALL_MAIGRET": lambda: self.has_cmd("maigret"),
            "INSTALL_HOLEHE": lambda: self.has_cmd("holehe"),
            "INSTALL_EXIFTOOL": lambda: self.has_cmd("exiftool"),
            # Otimizações
            "ENABLE_ZRAM": lambda: self.has_path(Path("/etc/systemd/zram-generator.conf")),
            "OPTIMIZE_SWAP": lambda: self.has_path(Path("/etc/sysctl.d/90-linux-install-scripts-swap.conf")),
            "ENABLE_TRIM": lambda: self._service_is_enabled("fstrim.timer"),
            "CONFIGURE_FIREWALL": self._firewall_configured,
            "OPTIMIZE_BOOT_TIME": self._grub_timeout_optimized,
            "DISABLE_UNNECESSARY_SERVICES": self._services_disabled,
            "ENABLE_GAMING_OPTIMIZATIONS": self._gaming_env_configured,
            "OPTIMIZE_MEMORY_GAMING": lambda: self.has_path(Path("/etc/sysctl.d/91-linux-install-scripts-gaming.conf")),
            "ENABLE_GAMEMODE": lambda: self.has_cmd("gamemoderun"),
            "ENABLE_VULKAN": lambda: self.has_cmd("vulkaninfo"),
            "DISABLE_KDE_WALLET": self._kde_wallet_disabled,
        }
        fn = checks.get(key)
        if fn is None:
            return None
        try:
            return fn()
        except Exception:
            return None


CATEGORIES = [
    ("all", "📋", "Todas as Ferramentas", "Visão geral de todos os itens disponíveis para instalação e otimização."),
    ("ai", "🤖", "Ferramentas de IA", "CLIs de IA, LLMs locais e editores assistidos por inteligência artificial."),
    ("dev", "💻", "Desenvolvimento", "Compiladores, linguagens, editores de código e containers."),
    ("terminal", "⌨️", "Terminal & CLI", "Utilitários modernos de produtividade no terminal e gestão Git/Python."),
    ("browsers", "🌐", "Navegadores", "Navegadores web principais e focados em privacidade."),
    ("gaming", "🎮", "Jogos & Multimídia", "Launchers de jogos, GE-Proton, overlay FPS, streaming e mídia."),
    ("system", "🛠️", "Sistema & Drivers", "Acesso remoto, VPN, empacotadores universais e drivers."),
    ("security", "🛡️", "Segurança (Pentest)", "Auditoria de rede, web, senhas, Wi-Fi, anonimato Tor e reconhecimento."),
    ("osint", "🔍", "OSINT", "Ferramentas de inteligência de fontes abertas (expostas em ~/.local/bin)."),
    ("optimizations", "⚙️", "Otimizações", "Firewall, zram, sysctl, SSD TRIM, KDE Plasma e performance para jogos."),
]


TOOLS: List[ToolItem] = [
    # IA
    ToolItem("INSTALL_ANTIGRAVITY", "Antigravity", "ai", "CLI oficial de IA do Google.", "APT oficial", "Script oficial (agy)"),
    ToolItem("INSTALL_CLAUDE_CODE", "Claude Code", "ai", "CLI oficial da Anthropic para engenharia de software com IA.", "npm global", "npm global"),
    ToolItem("INSTALL_GEMINI_CLI", "Gemini CLI", "ai", "CLI oficial do Google Gemini (@google/gemini-cli).", "npm global", "npm global"),
    ToolItem("INSTALL_OPENCODE", "OpenCode", "ai", "CLI de desenvolvimento assistido por IA.", "npm global", "npm global"),
    ToolItem("INSTALL_OLLAMA", "Ollama (LLMs Locais)", "ai", "Executa modelos de IA localmente na sua máquina.", "Script oficial", "Script oficial"),
    ToolItem("INSTALL_CURSOR", "Cursor", "ai", "Editor de código com IA integrada.", ".deb oficial", "AppImage extraído"),
    # Desenvolvimento
    ToolItem("INSTALL_VSCODE", "Visual Studio Code", "dev", "Editor de código da Microsoft + extensões úteis.", "Flatpak", "Zypper (Microsoft)"),
    ToolItem("INSTALL_COMPILERS", "Compiladores & Git", "dev", "GCC, G++, Make, CMake, Ninja, build-essential e Git.", "APT", "Zypper"),
    ToolItem("INSTALL_DEVELOPMENT_DEPS", "Deps de Desenvolvimento", "dev", "Bibliotecas GLib, Cairo, OpenSSL, USB/udev e gtk-doc (libfprint).", "APT", "Zypper"),
    ToolItem("INSTALL_JAVA", "Java (OpenJDK)", "dev", "JDK/JRE com fallback automático de versão e update-alternatives.", "APT (11→25)", "Zypper (21→11)"),
    ToolItem("INSTALL_NODEJS", "Node.js & npm", "dev", "Runtime JavaScript LTS e gerenciador de pacotes npm.", "NodeSource APT", "Zypper"),
    ToolItem("INSTALL_DOCKER", "Docker & Compose", "dev", "Containerização com serviço habilitado e usuário no grupo docker.", "Docker CE APT", "Zypper"),
    # Terminal & CLI
    ToolItem("INSTALL_GH_CLI", "GitHub CLI (gh)", "terminal", "Gerencie PRs, issues, releases e repositórios direto do terminal.", "APT", "Zypper"),
    ToolItem("INSTALL_MODERN_CLI", "CLI Moderno (rg, fd, fzf, bat, btop, jq, tmux)", "terminal", "Suite moderna de busca, visualização, monitoramento e multiplexação.", "APT", "Zypper"),
    ToolItem("INSTALL_ZSH_STARSHIP", "Zsh + Starship Prompt", "terminal", "Shell Zsh com prompt Starship rápido e personalizável.", "APT + Script", "Zypper + Script"),
    ToolItem("INSTALL_UV", "uv (Python rápido)", "terminal", "Gerenciador de pacotes e ambientes virtuais Python em Rust.", "Script oficial", "Script oficial"),
    ToolItem("INSTALL_LAZYTOOLS", "lazygit & lazydocker", "terminal", "Interfaces TUI intuitivas para gerenciar Git e containers Docker.", "Go → ~/.local/bin", "Go → ~/.local/bin"),
    # Navegadores
    ToolItem("INSTALL_CHROME", "Google Chrome", "browsers", "Navegador principal do Google.", "APT oficial", "RPM/Zypper oficial"),
    ToolItem("INSTALL_BRAVE", "Brave Browser", "browsers", "Navegador focado em privacidade e bloqueio de rastreadores.", "Flatpak / APT", "Flatpak / RPM"),
    ToolItem("INSTALL_FIREFOX", "Mozilla Firefox", "browsers", "Navegador open-source alternativo.", "APT", "Flatpak / Zypper"),
    # Jogos & Multimídia
    ToolItem("INSTALL_STEAM", "Steam", "gaming", "Plataforma de jogos para PC com suporte a Proton.", "APT / Flatpak", "Zypper / Flatpak"),
    ToolItem("INSTALL_LUTRIS", "Lutris", "gaming", "Gerenciador unificado para jogos Linux, Wine, GOG e emuladores.", "APT / Flatpak", "Zypper / Flatpak"),
    ToolItem("INSTALL_HEROIC", "Heroic Games Launcher", "gaming", "Cliente open-source para Epic Games Store e GOG.", "Flatpak", "Flatpak"),
    ToolItem("INSTALL_OSU", "osu!", "gaming", "Jogo de ritmo multiplataforma.", "Flatpak / AppImage", "Flatpak / AppImage"),
    ToolItem("INSTALL_WINBOAT", "WinBoat + FreeRDP", "gaming", "Executa aplicativos Windows no Linux (inclui dependência FreeRDP).", "AppImage + APT", "AppImage + Flatpak"),
    ToolItem("INSTALL_PROTONUP_QT", "ProtonUp-Qt", "gaming", "Instala e gerencia versões GE-Proton para Steam, Lutris e Heroic.", "Flatpak", "Flatpak"),
    ToolItem("INSTALL_MANGOHUD", "MangoHud", "gaming", "Overlay Vulkan/OpenGL de FPS, CPU, GPU e temperaturas em jogos.", "APT", "Zypper"),
    ToolItem("INSTALL_OBS_STUDIO", "OBS Studio", "gaming", "Gravação de tela e transmissão ao vivo.", "Flatpak", "Flatpak"),
    ToolItem("INSTALL_DISCORD", "Discord", "gaming", "Comunicação por voz, texto e vídeo para comunidades e jogos.", "Flatpak", "Flatpak"),
    ToolItem("INSTALL_SPOTIFY", "Spotify", "gaming", "Cliente de streaming de música.", "Flatpak", "Flatpak"),
    ToolItem("INSTALL_YTDLP", "yt-dlp", "gaming", "Download de vídeos e áudios de diversas plataformas.", "pip / APT", "pip / Zypper"),
    # Sistema & Drivers
    ToolItem("INSTALL_ANYDESK", "AnyDesk", "system", "Acesso remoto rápido entre computadores.", "Flatpak", "Flatpak"),
    ToolItem("INSTALL_HUION_DRIVER", "Driver Oficial Huion", "system", "Driver oficial, regras udev e atalhos para mesas digitalizadoras Huion.", "Driver local", "Driver local"),
    ToolItem("INSTALL_WIREGUARD", "WireGuard VPN", "system", "VPN moderna, leve e segura no kernel Linux.", "APT", "Zypper"),
    ToolItem("INSTALL_FLATPAK", "Flatpak + Flathub", "system", "Suporte a aplicativos Flatpak e repositório Flathub.", "APT", "Zypper"),
    ToolItem("INSTALL_SNAP", "Snap (snapd)", "system", "Gerenciador de pacotes Snap.", "APT", "Zypper (Snappy)"),
    ToolItem("INSTALL_FUN_TOOLS", "Ferramentas Divertidas", "system", "Utilitários de terminal: fortune, cowsay, cmatrix e nyancat.", "APT", "Zypper"),
    # Segurança
    ToolItem("INSTALL_NMAP", "Nmap", "security", "Scanner de rede, portas e detecção de serviços.", "APT", "Zypper"),
    ToolItem("INSTALL_WIRESHARK", "Wireshark", "security", "Analisador de protocolos e tráfego de rede (usuário no grupo wireshark).", "APT", "Zypper"),
    ToolItem("INSTALL_JOHN", "John the Ripper", "security", "Auditoria e quebra de hashes de senhas.", "APT", "Zypper"),
    ToolItem("INSTALL_HYDRA", "Hydra", "security", "Testes de autenticação e força bruta em serviços de rede.", "APT", "Zypper"),
    ToolItem("INSTALL_AIRCRACK", "Aircrack-ng", "security", "Suíte completa para auditoria de redes Wi-Fi.", "APT", "Zypper"),
    ToolItem("INSTALL_SQLMAP", "SQLMap", "security", "Detecção e exploração automatizada de SQL Injection.", "pipx", "pipx"),
    ToolItem("INSTALL_NIKTO", "Nikto", "security", "Scanner de vulnerabilidades em servidores web.", "APT / Git", "Git (~/.local/bin)"),
    ToolItem("INSTALL_HASHCAT", "Hashcat", "security", "Recuperação avançada de senhas com aceleração GPU/CPU.", "APT", "Zypper"),
    ToolItem("INSTALL_GOBUSTER", "Gobuster", "security", "Força bruta rápida de diretórios, DNS e vhosts (Go).", "Go → ~/.local/bin", "Go → ~/.local/bin"),
    ToolItem("INSTALL_FFUF", "ffuf", "security", "Fuzzer web de alta performance escrito em Go.", "Go → ~/.local/bin", "Go → ~/.local/bin"),
    ToolItem("INSTALL_SUBFINDER", "Subfinder", "security", "Descoberta passiva ultrarrápida de subdomínios (ProjectDiscovery).", "Go → ~/.local/bin", "Go → ~/.local/bin"),
    ToolItem("INSTALL_NUCLEI", "Nuclei", "security", "Scanner de vulnerabilidades baseado em templates (ProjectDiscovery).", "Go → ~/.local/bin", "Go → ~/.local/bin"),
    ToolItem("INSTALL_TOR_PROXYCHAINS", "Tor + Proxychains", "security", "Proxy SOCKS5 Tor (127.0.0.1:9050) + roteamento via proxychains4.", "APT", "Zypper"),
    # OSINT
    ToolItem("INSTALL_SHERLOCK", "Sherlock", "osint", "Busca de usernames em centenas de redes sociais (comando global sherlock).", "venv → ~/.local/bin", "venv → ~/.local/bin"),
    ToolItem("INSTALL_THEHARVESTER", "theHarvester", "osint", "Coleta de emails, subdomínios e hosts de fontes públicas.", "venv → ~/.local/bin", "venv → ~/.local/bin"),
    ToolItem("INSTALL_RECONNG", "Recon-ng", "osint", "Framework modular de reconhecimento OSINT.", "venv → ~/.local/bin", "venv → ~/.local/bin"),
    ToolItem("INSTALL_SPIDERFOOT", "SpiderFoot (sf / sfcli)", "osint", "Automação OSINT com interface web (porta 5001) e CLI.", "venv → ~/.local/bin", "venv → ~/.local/bin"),
    ToolItem("INSTALL_GHUNT", "GHunt", "osint", "Investigação OSINT de contas e IDs Google.", "pipx", "pipx"),
    ToolItem("INSTALL_PHONEINFOGA", "PhoneInfoga", "osint", "Coleta de informações sobre números de telefone.", "Binário → ~/.local/bin", "Binário → ~/.local/bin"),
    ToolItem("INSTALL_MAIGRET", "Maigret", "osint", "Busca avançada de usernames com relatórios em HTML/JSON.", "pipx", "pipx"),
    ToolItem("INSTALL_HOLEHE", "Holehe", "osint", "Verifica em mais de 120 sites se um email possui cadastro.", "pipx", "pipx"),
    ToolItem("INSTALL_EXIFTOOL", "ExifTool", "osint", "Leitura e análise de metadados EXIF/IPTC/XMP em imagens, PDFs e vídeos.", "APT", "Zypper"),
    # Otimizações
    ToolItem("CONFIGURE_FIREWALL", "Firewall Automático (UFW / firewalld)", "optimizations", "Ativa firewall com padrão seguro (deny incoming / allow outgoing).", "UFW", "firewalld", kind="optimization"),
    ToolItem("ENABLE_ZRAM", "Swap com zram (zstd)", "optimizations", "Cria swap comprimido em RAM (metade da RAM, prioridade 100).", "systemd-zram", "zram-generator", kind="optimization"),
    ToolItem("OPTIMIZE_SWAP", "Sysctl de Swap Idempotente", "optimizations", "Ajusta swappiness e vfs_cache_pressure em /etc/sysctl.d/.", "sysctl.d", "sysctl.d", kind="optimization"),
    ToolItem("ENABLE_TRIM", "TRIM Automático para SSD", "optimizations", "Habilita o timer systemd fstrim.timer.", "systemd", "systemd", kind="optimization"),
    ToolItem("OPTIMIZE_BOOT_TIME", "Otimizar Tempo de Boot", "optimizations", "Ajusta GRUB_TIMEOUT=3 de forma idempotente.", "GRUB", "GRUB", kind="optimization"),
    ToolItem("DISABLE_UNNECESSARY_SERVICES", "Desabilitar Serviços Extras", "optimizations", "Desativa bluetooth, cups e avahi-daemon na inicialização.", "systemd", "systemd", kind="optimization"),
    ToolItem("ENABLE_GAMING_OPTIMIZATIONS", "Otimizações de Jogos", "optimizations", "Aplica variáveis de performance Mesa, GPU, Wine, Steam, Lutris e DXVK.", "~/.bashrc + sysctl", "~/.bashrc + sysctl", kind="optimization"),
    ToolItem("ENABLE_GAMEMODE", "GameMode", "optimizations", "Otimiza governor de CPU e prioridade durante jogos.", "APT", "Zypper", kind="optimization"),
    ToolItem("ENABLE_VULKAN", "Vulkan Tools & Layers", "optimizations", "Instala vulkan-tools e bibliotecas Vulkan adequadas à distro.", "APT", "Zypper", kind="optimization"),
    ToolItem("OPTIMIZE_MEMORY_GAMING", "Memória para Jogos (sysctl)", "optimizations", "Configura dirty_ratio=15 e dirty_background_ratio=5 em /etc/sysctl.d/.", "sysctl.d", "sysctl.d", kind="optimization"),
    ToolItem("DISABLE_KDE_WALLET", "Desativar KDE Wallet (KDE)", "optimizations", "Desativa e mascara kwalletd5/kwalletd6 em sessões KDE Plasma.", "KDE Plasma", "KDE Plasma", kind="optimization"),
]

SECURITY_KEYS = {t.key for t in TOOLS if t.category == "security"}
OSINT_KEYS = {t.key for t in TOOLS if t.category == "osint"}

PRESETS: Dict[str, Tuple[str, set]] = {
    "dev_ai": (
        "💻 Dev & IA",
        {
            "INSTALL_ANTIGRAVITY", "INSTALL_CLAUDE_CODE", "INSTALL_GEMINI_CLI", "INSTALL_OPENCODE",
            "INSTALL_OLLAMA", "INSTALL_CURSOR", "INSTALL_VSCODE", "INSTALL_COMPILERS",
            "INSTALL_DEVELOPMENT_DEPS", "INSTALL_JAVA", "INSTALL_NODEJS", "INSTALL_DOCKER",
            "INSTALL_GH_CLI", "INSTALL_MODERN_CLI", "INSTALL_UV", "INSTALL_LAZYTOOLS",
            "INSTALL_CHROME", "INSTALL_FIREFOX", "INSTALL_FLATPAK",
            "CONFIGURE_FIREWALL", "ENABLE_ZRAM", "OPTIMIZE_SWAP", "ENABLE_TRIM",
        },
    ),
    "gaming": (
        "🎮 Jogos & Mídia",
        {
            "INSTALL_STEAM", "INSTALL_LUTRIS", "INSTALL_HEROIC", "INSTALL_OSU",
            "INSTALL_WINBOAT", "INSTALL_PROTONUP_QT", "INSTALL_MANGOHUD", "INSTALL_OBS_STUDIO",
            "INSTALL_DISCORD", "INSTALL_SPOTIFY", "INSTALL_YTDLP", "INSTALL_HUION_DRIVER",
            "INSTALL_FLATPAK", "ENABLE_GAMING_OPTIMIZATIONS", "ENABLE_GAMEMODE",
            "ENABLE_VULKAN", "OPTIMIZE_MEMORY_GAMING", "ENABLE_ZRAM", "OPTIMIZE_SWAP",
        },
    ),
    "sec_osint": (
        "🔒 Segurança & OSINT",
        SECURITY_KEYS | OSINT_KEYS | {"INSTALL_WIREGUARD", "CONFIGURE_FIREWALL"},
    ),
}


def read_config_values(path: Path) -> Dict[str, bool]:
    values: Dict[str, bool] = {}
    if not path.exists():
        return values
    for line in path.read_text(errors="ignore").splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("#") or stripped.startswith("["):
            continue
        if "=" in stripped:
            k, v = stripped.split("=", 1)
            v_clean = v.strip().lower()
            if v_clean in {"true", "false"}:
                values[k.strip()] = v_clean == "true"
    return values


def write_config_values(path: Path, updates: Dict[str, bool]) -> None:
    """Atualiza chaves booleanas em config.conf preservando comentários e seções."""
    final_updates = dict(updates)
    final_updates["INSTALL_SECURITY_TOOLS"] = any(final_updates.get(k, False) for k in SECURITY_KEYS)
    final_updates["INSTALL_OSINT_TOOLS"] = any(final_updates.get(k, False) for k in OSINT_KEYS)

    lines = path.read_text(errors="ignore").splitlines() if path.exists() else []
    seen = set()
    new_lines: List[str] = []

    for line in lines:
        stripped = line.strip()
        if stripped and not stripped.startswith("#") and not stripped.startswith("[") and "=" in stripped:
            k = stripped.split("=", 1)[0].strip()
            if k in final_updates:
                val = "true" if final_updates[k] else "false"
                new_lines.append(f"{k}={val}")
                seen.add(k)
                continue
        new_lines.append(line)

    missing = [k for k in final_updates if k not in seen]
    if missing:
        new_lines.append("")
        new_lines.append("# Chaves adicionadas pela interface gráfica")
        for k in missing:
            val = "true" if final_updates[k] else "false"
            new_lines.append(f"{k}={val}")

    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(new_lines) + "\n")


CSS = b"""
window {
    font-size: 13px;
}
.sidebar-box {
    border-right: 1px solid @borders;
    background-color: @theme_base_color;
}
.sidebar-list {
    background-color: transparent;
}
.sidebar-row {
    padding: 8px 12px;
    border-radius: 8px;
    margin: 2px 8px;
}
.sidebar-row:selected {
    background-color: alpha(@theme_selected_bg_color, 0.16);
    color: @theme_fg_color;
}
.count-pill {
    font-size: 11px;
    font-weight: 600;
    padding: 2px 8px;
    border-radius: 999px;
    background-color: alpha(@theme_fg_color, 0.09);
}
.preset-bar {
    padding: 10px 14px;
    border-bottom: 1px solid @borders;
    background-color: alpha(@theme_base_color, 0.6);
}
.preset-btn {
    border-radius: 999px;
    padding: 4px 11px;
    font-size: 12px;
}
.cat-header {
    padding: 14px 18px 10px 18px;
    border-bottom: 1px solid @borders;
}
.cat-title {
    font-size: 17px;
    font-weight: 700;
}
.cat-subtitle {
    font-size: 12px;
    opacity: 0.72;
}
.tool-list {
    background-color: transparent;
}
.tool-row {
    padding: 10px 14px;
    margin: 4px 14px;
    border-radius: 10px;
    border: 1px solid alpha(@borders, 0.75);
    background-color: @theme_base_color;
}
.tool-row:hover {
    border-color: alpha(@theme_selected_bg_color, 0.65);
}
.tool-name {
    font-weight: 700;
    font-size: 13.5px;
}
.tool-desc {
    font-size: 12px;
    opacity: 0.78;
}
.badge-installed {
    background-color: rgba(22, 163, 74, 0.16);
    color: #15803d;
    border: 1px solid rgba(22, 163, 74, 0.35);
    border-radius: 999px;
    padding: 2px 9px;
    font-size: 11px;
    font-weight: 700;
}
.badge-missing {
    background-color: alpha(@theme_fg_color, 0.07);
    opacity: 0.75;
    border-radius: 999px;
    padding: 2px 9px;
    font-size: 11px;
    font-weight: 600;
}
.badge-method {
    background-color: rgba(37, 99, 235, 0.12);
    color: #2563eb;
    border-radius: 6px;
    padding: 1px 7px;
    font-size: 10.5px;
    font-weight: 600;
}
.badge-distro-warn {
    background-color: rgba(217, 119, 6, 0.16);
    color: #b45309;
    border-radius: 6px;
    padding: 1px 7px;
    font-size: 10.5px;
    font-weight: 600;
}
.footer-bar {
    padding: 12px 18px;
    border-top: 1px solid @borders;
    background-color: @theme_base_color;
}
.install-cta {
    font-weight: 700;
    padding: 8px 16px;
    border-radius: 8px;
}
.log-view {
    font-family: monospace;
    font-size: 12px;
    background-color: #111827;
    color: #e5e7eb;
    padding: 12px;
}
.log-view text {
    background-color: #111827;
    color: #e5e7eb;
}
.toast-label {
    color: #16a34a;
    font-weight: 600;
    font-size: 12px;
}
"""


class InstallerWindow(Gtk.Window):
    def __init__(self) -> None:
        super().__init__(title="Linux Install Scripts")
        self.set_default_size(1140, 740)
        self.set_size_request(900, 580)
        self.set_position(Gtk.WindowPosition.CENTER)

        self.distro_id, self.distro_pretty, self.distro_family = detect_distro()
        self.detector = InstallDetector()
        self.installed_map: Dict[str, Optional[bool]] = {}
        self.selected_map: Dict[str, bool] = {}
        self.current_category = "all"
        self.search_text = ""

        self.active_proc: Optional[subprocess.Popen] = None
        self.sudo_keepalive_stop = threading.Event()
        self.pulse_source_id: Optional[int] = None

        self._load_initial_state()
        self._apply_css()
        self._build_ui()
        self._refresh_all_views()

        self.connect("delete-event", self._on_close_request)

    def _load_initial_state(self) -> None:
        cfg = read_config_values(CONFIG_PATH)
        for tool in TOOLS:
            self.installed_map[tool.key] = self.detector.is_installed(tool.key)
            if tool.only_family and self.distro_family != "other" and tool.only_family != self.distro_family:
                self.selected_map[tool.key] = False
            else:
                self.selected_map[tool.key] = cfg.get(tool.key, True)

    def _apply_css(self) -> None:
        provider = Gtk.CssProvider()
        provider.load_from_data(CSS)
        screen = Gdk.Screen.get_default()
        if screen is not None:
            Gtk.StyleContext.add_provider_for_screen(
                screen, provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
            )

    def _build_ui(self) -> None:
        header = Gtk.HeaderBar()
        header.set_show_close_button(True)
        header.props.title = "Linux Install Scripts"
        header.props.subtitle = f"v{APP_VERSION} • {self.distro_pretty}"
        self.set_titlebar(header)

        # Ações à esquerda
        btn_uninstall = Gtk.Button(label="🗑️ Desinstalar")
        btn_uninstall.set_tooltip_text("Desinstalação seletiva de ferramentas instaladas")
        btn_uninstall.connect("clicked", self._on_selective_uninstall_clicked)
        header.pack_start(btn_uninstall)

        btn_doctor = Gtk.Button(label="🩺 Doctor")
        btn_doctor.set_tooltip_text("Diagnosticar ambiente e reparar symlinks/PATH")
        btn_doctor.connect("clicked", self._on_doctor_clicked)
        header.pack_start(btn_doctor)

        btn_backup = Gtk.Button(label="💾 Backup")
        btn_backup.set_tooltip_text("Criar ou restaurar backups de configurações e pacotes")
        btn_backup.connect("clicked", self._on_backup_clicked)
        header.pack_start(btn_backup)

        btn_update = Gtk.Button(label="🔄 Atualizar")
        btn_update.set_tooltip_text("Atualizar sistema, Flatpak, CLIs de IA, pipx, uv, Go e OSINT")
        btn_update.connect("clicked", self._on_update_clicked)
        header.pack_start(btn_update)

        # Ações à direita
        btn_refresh = Gtk.Button(label="↻ Reverificar")
        btn_refresh.set_tooltip_text("Reverificar ferramentas já instaladas no sistema")
        btn_refresh.connect("clicked", self._on_refresh_clicked)
        header.pack_end(btn_refresh)

        btn_stats = Gtk.Button(label="📊 Sistema")
        btn_stats.set_tooltip_text("Ver informações e estatísticas do sistema")
        btn_stats.connect("clicked", self._on_show_stats)
        header.pack_end(btn_stats)

        self.btn_desktop_shortcut = Gtk.Button(
            label="📌 Remover Atalho" if DESKTOP_ENTRY_PATH.exists() else "📌 Atalho Menu"
        )
        self.btn_desktop_shortcut.set_tooltip_text(
            "Criar ou remover atalho no menu de aplicativos (~/.local/share/applications)"
        )
        self.btn_desktop_shortcut.connect("clicked", self._on_toggle_desktop_shortcut)
        header.pack_end(self.btn_desktop_shortcut)

        btn_export = Gtk.Button(label="📤 Exportar")
        btn_export.set_tooltip_text("Exportar seleção atual para um arquivo .conf")
        btn_export.connect("clicked", self._on_export_profile)
        header.pack_end(btn_export)

        btn_import = Gtk.Button(label="📥 Importar")
        btn_import.set_tooltip_text("Importar seleção de um arquivo .conf")
        btn_import.connect("clicked", self._on_import_profile)
        header.pack_end(btn_import)

        self.stack = Gtk.Stack()
        self.stack.set_transition_type(Gtk.StackTransitionType.SLIDE_LEFT_RIGHT)
        self.stack.set_transition_duration(200)
        self.add(self.stack)

        self.stack.add_named(self._build_selector_page(), "selector")
        self.stack.add_named(self._build_runner_page(), "runner")
        self.stack.set_visible_child_name("selector")

    def _build_selector_page(self) -> Gtk.Widget:
        root = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)

        top_bar = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        top_bar.get_style_context().add_class("preset-bar")

        preset_label = Gtk.Label(label="Perfis:")
        preset_label.set_opacity(0.75)
        top_bar.pack_start(preset_label, False, False, 0)

        presets_ui = [
            ("🚀 Completo", self._preset_all),
            ("💻 Dev & IA", lambda _b: self._apply_preset("dev_ai")),
            ("🎮 Jogos & Mídia", lambda _b: self._apply_preset("gaming")),
            ("🔒 Segurança & OSINT", lambda _b: self._apply_preset("sec_osint")),
            ("✨ Só faltantes", self._preset_missing),
            ("🧹 Limpar", self._preset_none),
        ]
        for label, cb in presets_ui:
            btn = Gtk.Button(label=label)
            btn.get_style_context().add_class("preset-btn")
            btn.connect("clicked", cb)
            top_bar.pack_start(btn, False, False, 0)

        self.search_entry = Gtk.SearchEntry()
        self.search_entry.set_placeholder_text("Buscar ferramenta (ex.: ollama, sherlock, ufw)...")
        self.search_entry.set_size_request(260, -1)
        self.search_entry.connect("search-changed", self._on_search_changed)
        top_bar.pack_end(self.search_entry, False, False, 0)

        root.pack_start(top_bar, False, False, 0)

        body = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=0)

        sidebar_scroll = Gtk.ScrolledWindow()
        sidebar_scroll.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
        sidebar_scroll.set_size_request(248, -1)
        sidebar_scroll.get_style_context().add_class("sidebar-box")

        self.sidebar_list = Gtk.ListBox()
        self.sidebar_list.set_selection_mode(Gtk.SelectionMode.SINGLE)
        self.sidebar_list.get_style_context().add_class("sidebar-list")
        self.sidebar_list.connect("row-selected", self._on_category_selected)

        self.cat_count_labels: Dict[str, Gtk.Label] = {}
        self.cat_rows: Dict[str, Gtk.ListBoxRow] = {}

        for cat_id, icon, title, _desc in CATEGORIES:
            row = Gtk.ListBoxRow()
            row.cat_id = cat_id  # type: ignore[attr-defined]
            row.get_style_context().add_class("sidebar-row")

            hbox = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
            lbl_icon = Gtk.Label(label=icon)
            lbl_title = Gtk.Label(label=title, xalign=0)
            lbl_count = Gtk.Label(label="0/0")
            lbl_count.get_style_context().add_class("count-pill")

            hbox.pack_start(lbl_icon, False, False, 0)
            hbox.pack_start(lbl_title, True, True, 0)
            hbox.pack_end(lbl_count, False, False, 0)
            row.add(hbox)
            self.sidebar_list.add(row)
            self.cat_count_labels[cat_id] = lbl_count
            self.cat_rows[cat_id] = row

        sidebar_scroll.add(self.sidebar_list)
        body.pack_start(sidebar_scroll, False, False, 0)

        right_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)

        cat_header = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12)
        cat_header.get_style_context().add_class("cat-header")

        cat_text_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
        self.lbl_cat_title = Gtk.Label(xalign=0)
        self.lbl_cat_title.get_style_context().add_class("cat-title")
        self.lbl_cat_desc = Gtk.Label(xalign=0)
        self.lbl_cat_desc.get_style_context().add_class("cat-subtitle")
        cat_text_box.pack_start(self.lbl_cat_title, False, False, 0)
        cat_text_box.pack_start(self.lbl_cat_desc, False, False, 0)
        cat_header.pack_start(cat_text_box, True, True, 0)

        btn_cat_all = Gtk.Button(label="✓ Marcar todos")
        btn_cat_all.connect("clicked", lambda _b: self._toggle_visible_tools(True))
        btn_cat_missing = Gtk.Button(label="✨ Só faltantes")
        btn_cat_missing.connect("clicked", self._select_visible_missing)
        btn_cat_none = Gtk.Button(label="✕ Desmarcar")
        btn_cat_none.connect("clicked", lambda _b: self._toggle_visible_tools(False))

        cat_actions = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=6)
        cat_actions.set_valign(Gtk.Align.CENTER)
        cat_actions.pack_start(btn_cat_all, False, False, 0)
        cat_actions.pack_start(btn_cat_missing, False, False, 0)
        cat_actions.pack_start(btn_cat_none, False, False, 0)
        cat_header.pack_end(cat_actions, False, False, 0)

        right_box.pack_start(cat_header, False, False, 0)

        tools_scroll = Gtk.ScrolledWindow()
        tools_scroll.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)

        self.tools_list = Gtk.ListBox()
        self.tools_list.set_selection_mode(Gtk.SelectionMode.NONE)
        self.tools_list.get_style_context().add_class("tool-list")
        self.tools_list.connect("row-activated", self._on_tool_row_activated)
        tools_scroll.add(self.tools_list)
        right_box.pack_start(tools_scroll, True, True, 0)

        body.pack_start(right_box, True, True, 0)
        root.pack_start(body, True, True, 0)

        footer = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        footer.get_style_context().add_class("footer-bar")

        summary_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
        self.lbl_summary = Gtk.Label(xalign=0)
        self.lbl_toast = Gtk.Label(xalign=0)
        self.lbl_toast.get_style_context().add_class("toast-label")
        summary_box.pack_start(self.lbl_summary, False, False, 0)
        summary_box.pack_start(self.lbl_toast, False, False, 0)
        footer.pack_start(summary_box, True, True, 0)

        btn_save = Gtk.Button(label="💾 Salvar config")
        btn_save.connect("clicked", self._on_save_config_clicked)
        footer.pack_end(btn_save, False, False, 0)

        btn_dry_run = Gtk.Button(label="🧪 Simular")
        btn_dry_run.set_tooltip_text("Mostra o plano de execução (--dry-run) sem modificar o sistema")
        btn_dry_run.connect("clicked", self._on_dry_run_clicked)
        footer.pack_end(btn_dry_run, False, False, 0)

        self.btn_install = Gtk.Button(label="🚀 Instalar Selecionados")
        self.btn_install.get_style_context().add_class("suggested-action")
        self.btn_install.get_style_context().add_class("install-cta")
        self.btn_install.connect("clicked", self._on_install_clicked)
        footer.pack_end(self.btn_install, False, False, 0)

        root.pack_start(footer, False, False, 0)
        self.sidebar_list.select_row(self.cat_rows["all"])
        return root

    def _build_runner_page(self) -> Gtk.Widget:
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
        box.set_border_width(18)

        self.lbl_run_title = Gtk.Label(xalign=0)
        self.lbl_run_title.get_style_context().add_class("cat-title")
        self.lbl_run_step = Gtk.Label(xalign=0)
        self.lbl_run_step.get_style_context().add_class("cat-subtitle")

        self.progress_bar = Gtk.ProgressBar()
        self.progress_bar.set_show_text(True)

        box.pack_start(self.lbl_run_title, False, False, 0)
        box.pack_start(self.lbl_run_step, False, False, 0)
        box.pack_start(self.progress_bar, False, False, 0)

        log_scroll = Gtk.ScrolledWindow()
        log_scroll.set_policy(Gtk.PolicyType.AUTOMATIC, Gtk.PolicyType.AUTOMATIC)
        log_scroll.set_shadow_type(Gtk.ShadowType.IN)

        self.log_view = Gtk.TextView()
        self.log_view.set_editable(False)
        self.log_view.set_cursor_visible(False)
        self.log_view.set_wrap_mode(Gtk.WrapMode.WORD_CHAR)
        self.log_view.get_style_context().add_class("log-view")
        self.log_buffer = self.log_view.get_buffer()
        log_scroll.add(self.log_view)
        box.pack_start(log_scroll, True, True, 0)

        btn_bar = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        self.btn_cancel_run = Gtk.Button(label="⏹️ Cancelar")
        self.btn_cancel_run.get_style_context().add_class("destructive-action")
        self.btn_cancel_run.connect("clicked", self._on_cancel_run)
        btn_bar.pack_start(self.btn_cancel_run, False, False, 0)

        self.btn_doctor_fix = Gtk.Button(label="🔧 Auto-Reparar (--fix)")
        self.btn_doctor_fix.set_no_show_all(True)
        self.btn_doctor_fix.connect("clicked", self._on_doctor_fix_clicked)
        btn_bar.pack_start(self.btn_doctor_fix, False, False, 0)

        btn_copy_log = Gtk.Button(label="📋 Copiar Log")
        btn_copy_log.connect("clicked", self._on_copy_log)
        btn_bar.pack_end(btn_copy_log, False, False, 0)

        self.btn_back = Gtk.Button(label="← Voltar para Seleção")
        self.btn_back.get_style_context().add_class("suggested-action")
        self.btn_back.set_sensitive(False)
        self.btn_back.connect("clicked", self._on_back_to_selector)
        btn_bar.pack_end(self.btn_back, False, False, 0)

        box.pack_start(btn_bar, False, False, 0)
        return box

    def _is_tool_available_on_distro(self, tool: ToolItem) -> bool:
        if tool.only_family and self.distro_family != "other":
            return tool.only_family == self.distro_family
        return True

    def _visible_tools(self) -> List[ToolItem]:
        query = self.search_text.strip().lower()
        result = []
        for t in TOOLS:
            if query:
                haystack = f"{t.name} {t.description} {t.category} {t.key}".lower()
                if query in haystack:
                    result.append(t)
            else:
                if self.current_category == "all" or t.category == self.current_category:
                    result.append(t)
        return result

    def _rebuild_tools_list(self) -> None:
        for child in self.tools_list.get_children():
            self.tools_list.remove(child)

        query = self.search_text.strip()
        if query:
            self.lbl_cat_title.set_text(f'Resultados para "{query}"')
            self.lbl_cat_desc.set_text("Mostrando ferramentas correspondentes em todas as categorias.")
        else:
            for cid, icon, title, desc in CATEGORIES:
                if cid == self.current_category:
                    self.lbl_cat_title.set_text(f"{icon} {title}")
                    self.lbl_cat_desc.set_text(desc)
                    break

        items = self._visible_tools()
        if not items:
            empty_row = Gtk.ListBoxRow()
            empty_row.set_activatable(False)
            lbl = Gtk.Label(label="Nenhuma ferramenta encontrada com esse filtro.")
            lbl.set_margin_top(36)
            lbl.set_margin_bottom(36)
            lbl.set_opacity(0.65)
            empty_row.add(lbl)
            self.tools_list.add(empty_row)
            self.tools_list.show_all()
            return

        for tool in items:
            available = self._is_tool_available_on_distro(tool)
            row = Gtk.ListBoxRow()
            row.tool = tool  # type: ignore[attr-defined]
            row.get_style_context().add_class("tool-row")

            hbox = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12)
            check = Gtk.CheckButton()
            check.set_active(self.selected_map.get(tool.key, False))
            check.set_sensitive(available)
            check.set_valign(Gtk.Align.CENTER)
            check.connect("toggled", self._on_checkbox_toggled, tool.key)
            row.checkbox = check  # type: ignore[attr-defined]
            hbox.pack_start(check, False, False, 0)

            info_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=3)
            title_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)

            lbl_name = Gtk.Label(label=tool.name, xalign=0)
            lbl_name.get_style_context().add_class("tool-name")
            title_row.pack_start(lbl_name, False, False, 0)

            method = tool.method_opensuse if self.distro_family == "opensuse" else tool.method_debian
            lbl_method = Gtk.Label(label=method)
            lbl_method.get_style_context().add_class("badge-method")
            title_row.pack_start(lbl_method, False, False, 0)

            if not available and tool.only_family:
                lbl_only = Gtk.Label(label=f"Somente {tool.only_family}")
                lbl_only.get_style_context().add_class("badge-distro-warn")
                title_row.pack_start(lbl_only, False, False, 0)

            lbl_desc = Gtk.Label(label=tool.description, xalign=0)
            lbl_desc.set_line_wrap(True)
            lbl_desc.set_ellipsize(Pango.EllipsizeMode.END)
            lbl_desc.get_style_context().add_class("tool-desc")

            info_box.pack_start(title_row, False, False, 0)
            info_box.pack_start(lbl_desc, False, False, 0)
            hbox.pack_start(info_box, True, True, 0)

            installed = self.installed_map.get(tool.key)
            if installed is True:
                badge_text = "✓ Aplicado" if tool.kind == "optimization" else "✓ Instalado"
                badge = Gtk.Label(label=badge_text)
                badge.get_style_context().add_class("badge-installed")
                badge.set_valign(Gtk.Align.CENTER)
                hbox.pack_end(badge, False, False, 0)
            elif installed is False:
                badge_text = "Pendente" if tool.kind == "optimization" else "Não instalado"
                badge = Gtk.Label(label=badge_text)
                badge.get_style_context().add_class("badge-missing")
                badge.set_valign(Gtk.Align.CENTER)
                hbox.pack_end(badge, False, False, 0)
            elif tool.key == "DISABLE_KDE_WALLET":
                badge = Gtk.Label(label="Somente KDE")
                badge.get_style_context().add_class("badge-distro-warn")
                badge.set_valign(Gtk.Align.CENTER)
                hbox.pack_end(badge, False, False, 0)

            row.set_sensitive(available)
            row.add(hbox)
            self.tools_list.add(row)

        self.tools_list.show_all()

    def _update_counters(self) -> None:
        total_selected = 0
        total_missing_selected = 0
        total_installed = 0

        for cid, _icon, _title, _desc in CATEGORIES:
            cat_tools = [
                t for t in TOOLS
                if self._is_tool_available_on_distro(t) and (cid == "all" or t.category == cid)
            ]
            sel = sum(1 for t in cat_tools if self.selected_map.get(t.key, False))
            self.cat_count_labels[cid].set_text(f"{sel}/{len(cat_tools)}")

        for t in TOOLS:
            if not self._is_tool_available_on_distro(t):
                continue
            status = self.installed_map.get(t.key)
            if status is True:
                total_installed += 1
            if self.selected_map.get(t.key, False):
                total_selected += 1
                if status is False:
                    total_missing_selected += 1

        self.lbl_summary.set_markup(
            f"<b>{total_selected}</b> itens selecionados  •  "
            f"<b>{total_missing_selected}</b> novos/pendentes  •  "
            f"{total_installed} já detectados no sistema"
        )
        self.btn_install.set_label(f"🚀 Instalar Selecionados ({total_selected})")
        self.btn_install.set_sensitive(total_selected > 0)

    def _refresh_all_views(self) -> None:
        self._rebuild_tools_list()
        self._update_counters()

    def _show_toast(self, message: str) -> None:
        self.lbl_toast.set_text(message)
        GLib.timeout_add_seconds(4, lambda: self.lbl_toast.set_text("") or False)

    # ---- Eventos de Seleção ----
    def _on_category_selected(self, _listbox: Gtk.ListBox, row: Optional[Gtk.ListBoxRow]) -> None:
        if row is None:
            return
        self.current_category = getattr(row, "cat_id", "all")
        self._rebuild_tools_list()

    def _on_search_changed(self, entry: Gtk.SearchEntry) -> None:
        self.search_text = entry.get_text()
        self._rebuild_tools_list()

    def _on_tool_row_activated(self, _listbox: Gtk.ListBox, row: Gtk.ListBoxRow) -> None:
        checkbox = getattr(row, "checkbox", None)
        if checkbox is not None and checkbox.get_sensitive():
            checkbox.set_active(not checkbox.get_active())

    def _on_checkbox_toggled(self, checkbox: Gtk.CheckButton, key: str) -> None:
        self.selected_map[key] = checkbox.get_active()
        self._update_counters()

    def _toggle_visible_tools(self, value: bool) -> None:
        for tool in self._visible_tools():
            if self._is_tool_available_on_distro(tool):
                self.selected_map[tool.key] = value
        self._refresh_all_views()

    def _select_visible_missing(self, _btn: Gtk.Button) -> None:
        count = 0
        for tool in self._visible_tools():
            if self._is_tool_available_on_distro(tool):
                is_missing = self.installed_map.get(tool.key) is False
                self.selected_map[tool.key] = is_missing
                if is_missing:
                    count += 1
        self._refresh_all_views()
        if count == 0:
            self._show_toast("✓ Todos os itens desta visualização já estão instalados/aplicados!")
        else:
            self._show_toast(f"Selecionados {count} itens faltantes nesta visualização.")

    def _preset_all(self, _btn: Gtk.Button) -> None:
        for tool in TOOLS:
            self.selected_map[tool.key] = self._is_tool_available_on_distro(tool)
        self._refresh_all_views()
        self._show_toast("Perfil Completo aplicado.")

    def _preset_none(self, _btn: Gtk.Button) -> None:
        for tool in TOOLS:
            self.selected_map[tool.key] = False
        self._refresh_all_views()
        self._show_toast("Seleção limpa.")

    def _preset_missing(self, _btn: Gtk.Button) -> None:
        count = 0
        for tool in TOOLS:
            if not self._is_tool_available_on_distro(tool):
                self.selected_map[tool.key] = False
            else:
                is_missing = self.installed_map.get(tool.key) is False
                self.selected_map[tool.key] = is_missing
                if is_missing:
                    count += 1
        self._refresh_all_views()
        if count == 0:
            self._show_toast("✓ Tudo já está instalado e aplicado neste sistema!")
        else:
            self._show_toast(f"Selecionados {count} itens ainda não instalados/aplicados.")

    def _apply_preset(self, preset_id: str) -> None:
        label, keys = PRESETS[preset_id]
        for tool in TOOLS:
            if not self._is_tool_available_on_distro(tool):
                self.selected_map[tool.key] = False
            else:
                self.selected_map[tool.key] = tool.key in keys
        self._refresh_all_views()
        self._show_toast(f"Perfil {label} aplicado.")

    def _on_refresh_clicked(self, _btn: Gtk.Button) -> None:
        self._show_toast("Reverificando pacotes instalados...")

        def worker() -> None:
            self.detector.refresh_caches()
            new_map = {t.key: self.detector.is_installed(t.key) for t in TOOLS}

            def finish() -> bool:
                self.installed_map = new_map
                self._refresh_all_views()
                self._show_toast("✓ Status de instalação atualizado.")
                return False

            GLib.idle_add(finish)

        threading.Thread(target=worker, daemon=True).start()

    def _on_save_config_clicked(self, _btn: Gtk.Button) -> None:
        try:
            write_config_values(CONFIG_PATH, self.selected_map)
            self._show_toast(f"✓ Configurações salvas em {CONFIG_PATH.relative_to(REPO_ROOT)}")
        except Exception as exc:
            self._show_error("Erro ao salvar configuração", str(exc))

    # ---- Exportar / Importar Perfil ----
    def _on_export_profile(self, _btn: Gtk.Button) -> None:
        dlg = Gtk.FileChooserDialog(
            title="Exportar Perfil (.conf)",
            parent=self,
            action=Gtk.FileChooserAction.SAVE,
        )
        dlg.add_buttons(
            Gtk.STOCK_CANCEL, Gtk.ResponseType.CANCEL,
            Gtk.STOCK_SAVE, Gtk.ResponseType.OK,
        )
        dlg.set_do_overwrite_confirmation(True)
        dlg.set_current_name("meu-perfil-linux.conf")
        if dlg.run() == Gtk.ResponseType.OK:
            dest = Path(dlg.get_filename())
            try:
                if CONFIG_PATH.exists():
                    dest.write_text(CONFIG_PATH.read_text(errors="ignore"))
                write_config_values(dest, self.selected_map)
                self._show_toast(f"📤 Perfil exportado para {dest.name}")
            except Exception as exc:
                self._show_error("Erro ao exportar perfil", str(exc))
        dlg.destroy()

    def _on_import_profile(self, _btn: Gtk.Button) -> None:
        dlg = Gtk.FileChooserDialog(
            title="Importar Perfil (.conf)",
            parent=self,
            action=Gtk.FileChooserAction.OPEN,
        )
        dlg.add_buttons(
            Gtk.STOCK_CANCEL, Gtk.ResponseType.CANCEL,
            Gtk.STOCK_OPEN, Gtk.ResponseType.OK,
        )
        flt = Gtk.FileFilter()
        flt.set_name("Arquivos de configuração (*.conf)")
        flt.add_pattern("*.conf")
        dlg.add_filter(flt)
        if dlg.run() == Gtk.ResponseType.OK:
            src = Path(dlg.get_filename())
            try:
                loaded = read_config_values(src)
                for tool in TOOLS:
                    if tool.key in loaded and self._is_tool_available_on_distro(tool):
                        self.selected_map[tool.key] = loaded[tool.key]
                self._refresh_all_views()
                self._show_toast(f"📥 Perfil importado de {src.name}")
            except Exception as exc:
                self._show_error("Erro ao importar perfil", str(exc))
        dlg.destroy()

    # ---- Atualizador & Atalho .desktop ----
    def _on_update_clicked(self, _btn: Gtk.Button) -> None:
        dlg = Gtk.MessageDialog(
            transient_for=self,
            flags=Gtk.DialogFlags.MODAL,
            message_type=Gtk.MessageType.QUESTION,
            buttons=Gtk.ButtonsType.NONE,
            text="🔄 Atualizador Centralizado (--update)",
        )
        dlg.format_secondary_text(
            "Atualiza pacotes da distribuição, Flatpak, Snap, CLIs de IA (npm), "
            "pipx, uv, ferramentas Go e repositórios OSINT.\n\n"
            "Deseja simular (--dry-run) ou executar a atualização real agora?"
        )
        dlg.add_button("Cancelar", Gtk.ResponseType.CANCEL)
        dlg.add_button("🔍 Simular (--dry-run)", Gtk.ResponseType.APPLY)
        btn_go = dlg.add_button("🔄 Atualizar Tudo", Gtk.ResponseType.OK)
        btn_go.get_style_context().add_class("suggested-action")
        resp = dlg.run()
        dlg.destroy()

        if resp == Gtk.ResponseType.APPLY:
            self.btn_doctor_fix.hide()
            self._run_script(
                title="🔍 Simulação de Atualização (--update --dry-run)",
                cmd=["bash", str(UPDATE_PATH), "--dry-run"],
                stdin_text=None,
                need_sudo=False,
            )
        elif resp == Gtk.ResponseType.OK:
            self.btn_doctor_fix.hide()
            self._run_script(
                title="🔄 Atualizando Todo o Ambiente (--update)",
                cmd=["bash", str(UPDATE_PATH)],
                stdin_text=None,
                need_sudo=True,
            )

    def _on_toggle_desktop_shortcut(self, _btn: Gtk.Button) -> None:
        removing = DESKTOP_ENTRY_PATH.exists()
        flag = "--uninstall-desktop" if removing else "--install-desktop"
        try:
            subprocess.run(["bash", str(GUI_LAUNCHER_PATH), flag], check=True)
            if removing:
                self.btn_desktop_shortcut.set_label("📌 Atalho Menu")
                self._show_toast("🗑️ Atalho removido do menu de aplicativos")
            else:
                self.btn_desktop_shortcut.set_label("📌 Remover Atalho")
                self._show_toast("📌 Atalho adicionado ao menu de aplicativos")
        except Exception as exc:
            self._show_error("Atalho no Menu", str(exc))

    # ---- Doctor & Backup ----
    def _on_doctor_clicked(self, _btn: Gtk.Button) -> None:
        self.btn_doctor_fix.show()
        self._run_script(
            title="🩺 Diagnóstico do Ambiente (--doctor)",
            cmd=["bash", str(DOCTOR_PATH)],
            stdin_text=None,
            need_sudo=False,
        )

    def _on_doctor_fix_clicked(self, _btn: Gtk.Button) -> None:
        self.btn_doctor_fix.hide()
        self._run_script(
            title="🔧 Auto-Reparo do Ambiente (--doctor --fix)",
            cmd=["bash", str(DOCTOR_PATH), "--fix"],
            stdin_text=None,
            need_sudo=False,
        )

    def _on_backup_clicked(self, _btn: Gtk.Button) -> None:
        try:
            stats = subprocess.check_output(["bash", str(BACKUP_PATH), "stats"], text=True, stderr=subprocess.STDOUT)
            listing = subprocess.check_output(["bash", str(BACKUP_PATH), "list"], text=True, stderr=subprocess.STDOUT)
        except Exception as exc:
            self._show_error("Backup", str(exc))
            return

        has_backups = "(nenhum backup encontrado)" not in listing
        dlg = Gtk.MessageDialog(
            transient_for=self,
            flags=Gtk.DialogFlags.MODAL,
            message_type=Gtk.MessageType.INFO,
            buttons=Gtk.ButtonsType.NONE,
            text="💾 Gerenciamento de Backups",
        )
        dlg.format_secondary_text(f"{stats.strip()}\n\n{listing.strip()}")
        dlg.add_button("Fechar", Gtk.ResponseType.CLOSE)
        if has_backups:
            dlg.add_button("♻️ Restaurar Configs (último)", 101)
            dlg.add_button("📦 Restaurar + Pacotes (último)", 102)
        btn_new = dlg.add_button("💾 Criar Novo Backup Agora", Gtk.ResponseType.OK)
        btn_new.get_style_context().add_class("suggested-action")
        resp = dlg.run()
        dlg.destroy()

        if resp == Gtk.ResponseType.OK:
            self.btn_doctor_fix.hide()
            self._run_script(
                title="💾 Criando Backup de Configurações",
                cmd=["bash", str(BACKUP_PATH), "create"],
                stdin_text=None,
                need_sudo=False,
            )
        elif resp == 101:
            self.btn_doctor_fix.hide()
            self._run_script(
                title="♻️ Restaurando Último Backup (Configurações)",
                cmd=["bash", str(BACKUP_PATH), "restore", "--latest"],
                stdin_text=None,
                need_sudo=False,
            )
        elif resp == 102:
            self.btn_doctor_fix.hide()
            self._run_script(
                title="📦 Restaurando Último Backup (Configurações + Pacotes)",
                cmd=["bash", str(BACKUP_PATH), "restore", "--latest", "--packages"],
                stdin_text=None,
                need_sudo=True,
            )

    # ---- Estatísticas do Sistema ----
    def _on_show_stats(self, _btn: Gtk.Button) -> None:
        lines = [
            f"Distribuição: {self.distro_pretty}",
            f"Kernel: {os.uname().release}",
            f"Usuário: {os.environ.get('USER', 'desconhecido')}",
        ]
        try:
            disk = shutil.disk_usage("/")
            lines.append(f"Espaço livre (/): {disk.free / (1024**3):.1f} GB de {disk.total / (1024**3):.1f} GB")
        except Exception:
            pass
        try:
            mem_out = subprocess.check_output(["free", "-h"], text=True)
            for ln in mem_out.splitlines():
                if ln.startswith("Mem:"):
                    parts = ln.split()
                    if len(parts) >= 7:
                        lines.append(f"Memória RAM disponível: {parts[6]} de {parts[1]}")
        except Exception:
            pass
        if self.detector.dpkg_pkgs:
            lines.append(f"Pacotes APT/dpkg: {len(self.detector.dpkg_pkgs)}")
        if self.detector.rpm_pkgs:
            lines.append(f"Pacotes RPM/Zypper/DNF: {len(self.detector.rpm_pkgs)}")
        if self.detector.pacman_pkgs:
            lines.append(f"Pacotes Pacman: {len(self.detector.pacman_pkgs)}")
        if self.detector.flatpaks:
            lines.append(f"Aplicativos Flatpak: {len(self.detector.flatpaks)}")

        installed_count = sum(1 for v in self.installed_map.values() if v is True)
        lines.append(f"Itens do catálogo já instalados/aplicados: {installed_count}/{len(TOOLS)}")

        dlg = Gtk.MessageDialog(
            transient_for=self,
            flags=0,
            message_type=Gtk.MessageType.INFO,
            buttons=Gtk.ButtonsType.CLOSE,
            text="📊 Estatísticas do Sistema",
        )
        dlg.format_secondary_text("\n".join(lines))
        dlg.run()
        dlg.destroy()

    # ---- Autenticação sudo ----
    def _ensure_sudo_authenticated(self) -> bool:
        if os.geteuid() == 0:
            return True
        if subprocess.run(["sudo", "-n", "true"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0:
            return True

        error_msg = ""
        for _attempt in range(3):
            dlg = Gtk.Dialog(
                title="Autenticação Necessária",
                transient_for=self,
                flags=Gtk.DialogFlags.MODAL,
            )
            dlg.add_button("Cancelar", Gtk.ResponseType.CANCEL)
            ok_btn = dlg.add_button("Autenticar", Gtk.ResponseType.OK)
            ok_btn.get_style_context().add_class("suggested-action")
            dlg.set_default_response(Gtk.ResponseType.OK)
            dlg.set_default_size(400, -1)

            content = dlg.get_content_area()
            content.set_border_width(16)
            content.set_spacing(10)

            lbl = Gtk.Label(
                label="Digite sua senha de administrador (sudo) para instalar/remover pacotes do sistema:",
                xalign=0,
            )
            lbl.set_line_wrap(True)
            content.pack_start(lbl, False, False, 0)

            if error_msg:
                lbl_err = Gtk.Label(xalign=0)
                lbl_err.set_markup(f'<span foreground="#dc2626"><b>{GLib.markup_escape_text(error_msg)}</b></span>')
                content.pack_start(lbl_err, False, False, 0)

            entry = Gtk.Entry()
            entry.set_visibility(False)
            entry.set_activates_default(True)
            entry.set_placeholder_text("Senha do usuário atual")
            content.pack_start(entry, False, False, 0)

            dlg.show_all()
            response = dlg.run()
            password = entry.get_text()
            dlg.destroy()

            if response != Gtk.ResponseType.OK:
                return False

            res = subprocess.run(
                ["sudo", "-S", "-v"],
                input=password + "\n",
                text=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            if res.returncode == 0:
                return True
            error_msg = "Senha incorreta. Tente novamente."

        self._show_error("Falha na autenticação", "Não foi possível validar a senha sudo após 3 tentativas.")
        return False

    def _start_sudo_keepalive(self) -> None:
        self.sudo_keepalive_stop.clear()

        def keepalive() -> None:
            while not self.sudo_keepalive_stop.wait(45):
                subprocess.run(["sudo", "-n", "true"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

        threading.Thread(target=keepalive, daemon=True).start()

    # ---- Simulação (--dry-run), Instalação e Desinstalação Seletiva ----
    def _on_dry_run_clicked(self, _btn: Gtk.Button) -> None:
        try:
            write_config_values(CONFIG_PATH, self.selected_map)
        except Exception as exc:
            self._show_error("Erro ao salvar config.conf", str(exc))
            return
        self.btn_doctor_fix.hide()
        self._run_script(
            title="🧪 Simulação de Instalação (--dry-run)",
            cmd=["bash", str(AUTO_INSTALL_PATH), "--dry-run"],
            stdin_text=None,
            need_sudo=False,
        )

    def _on_install_clicked(self, _btn: Gtk.Button) -> None:
        selected_tools = [
            t for t in TOOLS
            if self._is_tool_available_on_distro(t) and self.selected_map.get(t.key, False)
        ]
        if not selected_tools:
            return

        dlg = Gtk.MessageDialog(
            transient_for=self,
            flags=Gtk.DialogFlags.MODAL,
            message_type=Gtk.MessageType.QUESTION,
            buttons=Gtk.ButtonsType.YES_NO,
            text=f"Confirmar instalação de {len(selected_tools)} itens?",
        )
        preview = ", ".join(t.name for t in selected_tools[:10])
        if len(selected_tools) > 10:
            preview += f" e mais {len(selected_tools) - 10}..."
        dlg.format_secondary_text(
            f"Suas escolhas serão salvas em config/config.conf antes da execução.\n\nItens: {preview}"
        )
        resp = dlg.run()
        dlg.destroy()
        if resp != Gtk.ResponseType.YES:
            return

        try:
            write_config_values(CONFIG_PATH, self.selected_map)
        except Exception as exc:
            self._show_error("Erro ao salvar config.conf", str(exc))
            return

        if not self._ensure_sudo_authenticated():
            return

        self.btn_doctor_fix.hide()
        self._run_script(
            title="🚀 Executando Instalação Selecionada",
            cmd=["bash", str(AUTO_INSTALL_PATH)],
            stdin_text=None,
            need_sudo=True,
        )

    def _on_selective_uninstall_clicked(self, _btn: Gtk.Button) -> None:
        installed_tools = [
            t for t in TOOLS
            if t.kind == "tool" and self.installed_map.get(t.key) is True
        ]
        if not installed_tools:
            self._show_toast("Nenhuma ferramenta instalada do catálogo para remover.")
            return

        dlg = Gtk.Dialog(
            title="🗑️ Desinstalação Seletiva",
            transient_for=self,
            flags=Gtk.DialogFlags.MODAL,
        )
        dlg.set_default_size(540, 480)
        dlg.add_button("Cancelar", Gtk.ResponseType.CANCEL)
        rm_btn = dlg.add_button("🗑️ Remover Selecionados", Gtk.ResponseType.OK)
        rm_btn.get_style_context().add_class("destructive-action")

        content = dlg.get_content_area()
        content.set_border_width(14)
        content.set_spacing(10)

        lbl = Gtk.Label(
            label="Marque apenas as ferramentas que deseja desinstalar (somente itens detectados no sistema):",
            xalign=0,
        )
        lbl.set_line_wrap(True)
        content.pack_start(lbl, False, False, 0)

        scroll = Gtk.ScrolledWindow()
        scroll.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
        listbox = Gtk.ListBox()
        listbox.set_selection_mode(Gtk.SelectionMode.NONE)

        checks: List[Tuple[str, Gtk.CheckButton]] = []
        for t in installed_tools:
            row = Gtk.ListBoxRow()
            hbox = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
            hbox.set_border_width(6)
            cb = Gtk.CheckButton(label=f"{t.name} — {t.description}")
            hbox.pack_start(cb, True, True, 0)
            row.add(hbox)
            listbox.add(row)
            checks.append((t.key, cb))

        scroll.add(listbox)
        content.pack_start(scroll, True, True, 0)
        dlg.show_all()

        resp = dlg.run()
        to_remove = [k for k, cb in checks if cb.get_active()]
        dlg.destroy()

        if resp != Gtk.ResponseType.OK or not to_remove:
            return

        if not self._ensure_sudo_authenticated():
            return

        self.btn_doctor_fix.hide()
        self._run_script(
            title=f"🗑️ Removendo {len(to_remove)} ferramenta(s)",
            cmd=["bash", str(UNINSTALL_PATH), "--yes", "--only", ",".join(to_remove)],
            stdin_text=None,
            need_sudo=True,
        )

    def _run_script(self, title: str, cmd: List[str], stdin_text: Optional[str], need_sudo: bool = True) -> None:
        self.lbl_run_title.set_text(title)
        self.lbl_run_step.set_text("Iniciando...")
        self.progress_bar.set_text("Executando...")
        self.log_buffer.set_text("")
        self.btn_back.set_sensitive(False)
        self.btn_cancel_run.set_sensitive(True)
        self.stack.set_visible_child_name("runner")

        if self.pulse_source_id is not None:
            GLib.source_remove(self.pulse_source_id)
        self.pulse_source_id = GLib.timeout_add(140, self._pulse_progress)

        if need_sudo:
            self._start_sudo_keepalive()

        def worker() -> None:
            exit_code = -1
            try:
                env = os.environ.copy()
                env["PYTHONUNBUFFERED"] = "1"
                self.active_proc = subprocess.Popen(
                    cmd,
                    cwd=str(REPO_ROOT),
                    stdin=subprocess.PIPE if stdin_text is not None else subprocess.DEVNULL,
                    stdout=subprocess.PIPE,
                    stderr=subprocess.STDOUT,
                    text=True,
                    bufsize=1,
                    env=env,
                    start_new_session=True,
                )
                if stdin_text is not None and self.active_proc.stdin is not None:
                    try:
                        self.active_proc.stdin.write(stdin_text)
                        self.active_proc.stdin.flush()
                        self.active_proc.stdin.close()
                    except Exception:
                        pass

                assert self.active_proc.stdout is not None
                for raw_line in self.active_proc.stdout:
                    clean = ANSI_ESCAPE_RE.sub("", raw_line)
                    GLib.idle_add(self._append_log_line, clean)

                exit_code = self.active_proc.wait()
            except Exception as exc:
                GLib.idle_add(self._append_log_line, f"\n[ERRO] {exc}\n")
            finally:
                self.sudo_keepalive_stop.set()
                self.active_proc = None
                GLib.idle_add(self._on_run_finished, exit_code)

        threading.Thread(target=worker, daemon=True).start()

    def _pulse_progress(self) -> bool:
        self.progress_bar.pulse()
        return True

    def _append_log_line(self, line: str) -> bool:
        end_iter = self.log_buffer.get_end_iter()
        self.log_buffer.insert(end_iter, line)
        mark = self.log_buffer.create_mark(None, self.log_buffer.get_end_iter(), False)
        self.log_view.scroll_to_mark(mark, 0.0, False, 0.0, 1.0)

        stripped = line.strip()
        if stripped.startswith(("Instalando ", "Configurando ", "Removendo ", "Aplicando ", "🔍", "🔒", "🤖", "🎮", "🩺", "💾")):
            self.lbl_run_step.set_text(stripped[:110])
        return False

    def _on_run_finished(self, exit_code: int) -> bool:
        if self.pulse_source_id is not None:
            GLib.source_remove(self.pulse_source_id)
            self.pulse_source_id = None

        self.progress_bar.set_fraction(1.0)
        self.btn_cancel_run.set_sensitive(False)
        self.btn_back.set_sensitive(True)

        if exit_code == 0:
            self.progress_bar.set_text("Concluído com sucesso!")
            self.lbl_run_step.set_text("✅ Processo finalizado sem erros.")
        else:
            self.progress_bar.set_text(f"Finalizado (código {exit_code})")
            self.lbl_run_step.set_text(f"⚠️ Processo encerrado com código {exit_code}. Verifique o log acima.")

        self._on_refresh_clicked(self.btn_back)
        return False

    def _on_cancel_run(self, _btn: Gtk.Button) -> None:
        if self.active_proc is None:
            return
        try:
            os.killpg(os.getpgid(self.active_proc.pid), signal.SIGTERM)
            self._append_log_line("\n⚠️ Processo cancelado pelo usuário.\n")
        except Exception:
            pass

    def _on_copy_log(self, _btn: Gtk.Button) -> None:
        start, end = self.log_buffer.get_bounds()
        text = self.log_buffer.get_text(start, end, True)
        clipboard = Gtk.Clipboard.get(Gdk.SELECTION_CLIPBOARD)
        clipboard.set_text(text, -1)
        self.lbl_run_step.set_text("📋 Log copiado para a área de transferência.")

    def _on_back_to_selector(self, _btn: Gtk.Button) -> None:
        self.btn_doctor_fix.hide()
        self.stack.set_visible_child_name("selector")
        self._on_refresh_clicked(_btn)

    def _on_close_request(self, _win: Gtk.Window, _event: Gdk.Event) -> bool:
        if self.active_proc is not None:
            dlg = Gtk.MessageDialog(
                transient_for=self,
                flags=Gtk.DialogFlags.MODAL,
                message_type=Gtk.MessageType.WARNING,
                buttons=Gtk.ButtonsType.YES_NO,
                text="Uma operação ainda está em andamento.",
            )
            dlg.format_secondary_text("Deseja cancelar o processo em execução e fechar a janela?")
            resp = dlg.run()
            dlg.destroy()
            if resp != Gtk.ResponseType.YES:
                return True
            self._on_cancel_run(self.btn_cancel_run)
        Gtk.main_quit()
        return False

    def _show_error(self, title: str, message: str) -> None:
        dlg = Gtk.MessageDialog(
            transient_for=self,
            flags=Gtk.DialogFlags.MODAL,
            message_type=Gtk.MessageType.ERROR,
            buttons=Gtk.ButtonsType.CLOSE,
            text=title,
        )
        dlg.format_secondary_text(message)
        dlg.run()
        dlg.destroy()


def main() -> int:
    if not os.environ.get("DISPLAY") and not os.environ.get("WAYLAND_DISPLAY"):
        print("❌ Nenhuma sessão gráfica detectada (DISPLAY / WAYLAND_DISPLAY ausentes).", file=sys.stderr)
        return 1
    win = InstallerWindow()
    win.show_all()
    Gtk.main()
    return 0


if __name__ == "__main__":
    sys.exit(main())
