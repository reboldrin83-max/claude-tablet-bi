#!/bin/sh
# Instala o Claude Code e um Chromium com tela no Terminal Linux do Android (Debian).
# Uso: sh instalar.sh [--swap]
set -eu

MCP_VERSAO="0.0.88"
NODE_MINIMO=20
NODE_LINHA="v22"

BASE="$HOME/.local/share/claude-tablet-bi"
PASTA="$HOME/powerbi"
CONFIG="$HOME/.config/claude-tablet-bi"
ORIGEM=$(cd "$(dirname "$0")" && pwd)

passo() { printf '\n==> %s\n' "$*"; }
erro() { printf '\nERRO: %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" -ne 0 ] || erro "rode com o seu usuário normal, sem sudo."
command -v apt-get >/dev/null 2>&1 || erro "este instalador só funciona em Debian ou Ubuntu."
case "$(uname -m)" in
    aarch64|arm64) NODE_ARCH=arm64 ;;
    x86_64|amd64) NODE_ARCH=x64 ;;
    *) erro "processador não suportado: $(uname -m)" ;;
esac

passo "Instalando pacotes do sistema"
sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates curl xz-utils procps openssl \
    chromium fonts-liberation fonts-noto-color-emoji \
    tigervnc-standalone-server tigervnc-tools openbox novnc websockify

if [ "${1:-}" = "--swap" ] && [ ! -e /swapfile ]; then
    passo "Criando 2 GB de memória de troca (swap)"
    sudo dd if=/dev/zero of=/swapfile bs=1M count=2048
    sudo chmod 600 /swapfile
    sudo mkswap /swapfile
    sudo swapon /swapfile
    grep -q '^/swapfile ' /etc/fstab || echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab >/dev/null
fi

mkdir -p "$BASE" "$PASTA/.claude" "$CONFIG" "$HOME/.local/bin"
chmod 700 "$CONFIG"

versao_node() { "$1" -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0; }

passo "Preparando o Node.js"
if [ -x "$BASE/node/bin/node" ] && [ "$(versao_node "$BASE/node/bin/node")" -ge "$NODE_MINIMO" ]; then
    echo "Já instalado."
else
    # Direto de nodejs.org, porque o Debian 12 traz uma versão antiga demais.
    TMP=$(mktemp -d)
    trap 'rm -rf "$TMP"' EXIT
    URL="https://nodejs.org/dist/latest-$NODE_LINHA.x"
    curl -fsSL "$URL/SHASUMS256.txt" -o "$TMP/SHASUMS256.txt"
    ARQ=$(awk -v s="linux-$NODE_ARCH.tar.xz" 'index($2, s) { print $2; exit }' "$TMP/SHASUMS256.txt")
    [ -n "$ARQ" ] || erro "não achei o Node.js para linux-$NODE_ARCH."
    curl -fL "$URL/$ARQ" -o "$TMP/$ARQ"
    (cd "$TMP" && grep " $ARQ\$" SHASUMS256.txt | sha256sum -c -) || erro "o download do Node.js veio corrompido."
    rm -rf "$BASE/node"
    mkdir -p "$BASE/node"
    tar -xJf "$TMP/$ARQ" -C "$BASE/node" --strip-components=1
fi
PATH="$BASE/node/bin:$HOME/.local/bin:$PATH"
export PATH

passo "Instalando o controle do navegador (Playwright MCP $MCP_VERSAO)"
PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 npm install --prefix "$BASE" --no-fund --no-audit "@playwright/mcp@$MCP_VERSAO"

passo "Instalando o Claude Code"
if command -v claude >/dev/null 2>&1; then
    echo "Já instalado: $(claude --version)"
else
    curl -fsSL https://claude.ai/install.sh -o "$BASE/instalar-claude.sh"
    bash "$BASE/instalar-claude.sh"
    rm -f "$BASE/instalar-claude.sh"
fi

passo "Configurando a pasta $PASTA"
# Não sobrescreve o que você já tiver personalizado.
for a in CLAUDE.md .mcp.json .claude/settings.json; do
    if [ -e "$PASTA/$a" ]; then echo "Mantido: $a"; else cp "$ORIGEM/modelo/$a" "$PASTA/$a"; fi
done

# No Termux o Android não permite o isolamento interno do Chromium, e sem isto ele não abre.
if [ "${CTB_TERMUX:-}" = 1 ] && ! grep -q -- '--no-sandbox' "$PASTA/.mcp.json"; then
    sed -i 's|"--executable-path"|"--no-sandbox", "--executable-path"|' "$PASTA/.mcp.json"
fi

if [ ! -s "$CONFIG/vnc.senha" ]; then
    (umask 077; openssl rand -hex 4 > "$CONFIG/senha.txt"; vncpasswd -f < "$CONFIG/senha.txt" > "$CONFIG/vnc.senha")
fi

# Página do noVNC que lembra a senha da tela neste navegador.
sudo install -m 644 "$ORIGEM/lembrar-senha.js" /usr/share/novnc/lembrar-senha.js
sed 's|</head>|<script src="lembrar-senha.js?v=2"></script></head>|' /usr/share/novnc/vnc.html | sudo tee /usr/share/novnc/tela.html >/dev/null
grep -q lembrar-senha.js /usr/share/novnc/tela.html || erro "não consegui criar a página da tela."

for s in iniciar parar verificar; do
    cp "$ORIGEM/$s.sh" "$BASE/$s.sh"
    chmod +x "$BASE/$s.sh"
done
ln -sf "$BASE/iniciar.sh" "$HOME/.local/bin/bi"
ln -sf "$BASE/parar.sh" "$HOME/.local/bin/bi-parar"
ln -sf "$BASE/verificar.sh" "$HOME/.local/bin/bi-verificar"
# shellcheck disable=SC2016
grep -qs 'claude-tablet-bi' "$HOME/.bashrc" || echo 'export PATH="$HOME/.local/bin:$PATH" # claude-tablet-bi' >> "$HOME/.bashrc"

passo "Verificação"
"$BASE/verificar.sh" || true

printf '\nPronto! Feche e abra o terminal, e digite: bi\n'
