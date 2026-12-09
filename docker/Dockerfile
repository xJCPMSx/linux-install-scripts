# Dockerfile para Linux Install Scripts
# Versão: 1.3-stable

# Usar imagem base Ubuntu 24.04 LTS
FROM ubuntu:24.04

# Metadados
LABEL maintainer="xJCPMSx"
LABEL version="1.3-stable"
LABEL description="Linux Install Scripts - Containerizado"

# Variáveis de ambiente
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=America/Sao_Paulo
ENV LANG=pt_BR.UTF-8
ENV LANGUAGE=pt_BR:pt
ENV LC_ALL=pt_BR.UTF-8

# Configurar retries do APT para evitar falhas transitórias de rede/espelhos no CI
RUN printf 'Acquire::Retries "5";\nAcquire::http::Timeout "30";\nAcquire::https::Timeout "30";\n' \
    > /etc/apt/apt.conf.d/80-retries

# Instalar dependências básicas, CLI moderna, compiladores e Java 21 LTS
RUN set -e; \
    PKGS="curl wget git vim nano htop tree unzip tar sudo jq tmux ripgrep fzf \
          ca-certificates gnupg lsb-release software-properties-common apt-transport-https \
          build-essential gcc g++ make cmake ninja-build openjdk-21-jdk-headless"; \
    (apt-get update && apt-get install -y --no-install-recommends --fix-missing $PKGS) \
    || (sleep 3 && apt-get update && apt-get install -y --no-install-recommends --fix-missing $PKGS); \
    rm -rf /var/lib/apt/lists/*

# Instalar Node.js (LTS)
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && (apt-get install -y --no-install-recommends --fix-missing nodejs || (apt-get update && apt-get install -y --no-install-recommends nodejs)) \
    && rm -rf /var/lib/apt/lists/*

# Adicionar repositórios oficiais assinados (VSCode, Chrome, Firefox Mozilla APT, Brave)
# Nota: Flatpak e Snap não funcionam bem em containers Docker devido às restrições de namespace
RUN set -e; \
    install -d -m 0755 /usr/share/keyrings; \
    curl -fsSL --retry 3 --connect-timeout 15 --max-time 60 https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor -o /usr/share/keyrings/packages.microsoft.gpg; \
    echo "deb [arch=amd64,arm64,armhf signed-by=/usr/share/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" > /etc/apt/sources.list.d/vscode.list; \
    curl -fsSL --retry 3 --connect-timeout 15 --max-time 60 https://dl.google.com/linux/linux_signing_key.pub | gpg --dearmor -o /usr/share/keyrings/google-chrome.gpg; \
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome.gpg] https://dl.google.com/linux/chrome/deb/ stable main" > /etc/apt/sources.list.d/google-chrome.list; \
    curl -fsSL --retry 3 --connect-timeout 15 --max-time 60 https://packages.mozilla.org/apt/repo-signing-key.gpg | gpg --dearmor -o /usr/share/keyrings/packages.mozilla.org.gpg; \
    echo "deb [signed-by=/usr/share/keyrings/packages.mozilla.org.gpg] https://packages.mozilla.org/apt mozilla main" > /etc/apt/sources.list.d/mozilla.list; \
    printf 'Package: *\nPin: origin packages.mozilla.org\nPin-Priority: 1000\n' > /etc/apt/preferences.d/mozilla; \
    curl -fsSL --retry 3 --connect-timeout 15 --max-time 60 -o /usr/share/keyrings/brave-browser-archive-keyring.gpg https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg; \
    echo "deb [signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg] https://brave-browser-apt-release.s3.brave.com/ stable main" > /etc/apt/sources.list.d/brave-browser-release.list; \
    (apt-get update && apt-get install -y --no-install-recommends --fix-missing code google-chrome-stable firefox brave-browser) \
    || (sleep 3 && apt-get update && apt-get install -y --no-install-recommends --fix-missing code google-chrome-stable firefox brave-browser); \
    rm -rf /var/lib/apt/lists/*

# Criar usuário não-root
RUN useradd -m -s /bin/bash developer \
    && usermod -aG sudo developer \
    && echo "developer ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Configurar diretório de trabalho
WORKDIR /home/developer/workspace

# Copiar scripts
COPY . /home/developer/linux-install-scripts/
RUN chown -R developer:developer /home/developer/linux-install-scripts

# Configurar Git
RUN git config --global user.name "Developer" \
    && git config --global user.email "developer@example.com"

# Expor portas (se necessário)
EXPOSE 3000 8080 5000

# Comando padrão
CMD ["/bin/bash"]
