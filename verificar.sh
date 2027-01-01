#!/bin/sh
# Confere se está tudo instalado e se a memória é suficiente.
BASE="$HOME/.local/share/claude-tablet-bi"
PATH="$BASE/node/bin:$HOME/.local/bin:$PATH"
FALHAS=0

ok() { printf '[ok]    %s\n' "$*"; }
aviso() { printf '[aviso] %s\n' "$*"; }
falha() { printf '[FALHA] %s\n' "$*"; FALHAS=$((FALHAS + 1)); }

for c in claude node chromium Xvnc websockify openbox; do
    if command -v "$c" >/dev/null 2>&1; then ok "$c"; else falha "$c não encontrado"; fi
done
if [ -e "$BASE/node_modules/@playwright/mcp/cli.js" ]; then ok "controle do navegador"; else falha "Playwright MCP não encontrado"; fi
if [ -f "$HOME/powerbi/.mcp.json" ]; then ok "pasta powerbi"; else falha "pasta ~/powerbi sem configuração"; fi

MEM=$(awk '/^MemTotal/ { print int($2 / 1024) }' /proc/meminfo)
SWAP=$(awk '/^SwapTotal/ { print int($2 / 1024) }' /proc/meminfo)
if [ "$MEM" -ge 3800 ]; then
    ok "memória: $MEM MB"
else
    aviso "memória: $MEM MB (swap: $SWAP MB). O Claude Code pede 4 GB; se travar, rode: sh instalar.sh --swap"
fi
LIVRE=$(df -Pm "$HOME" | awk 'NR == 2 { print $4 }')
if [ "$LIVRE" -ge 2000 ]; then ok "espaço livre: $LIVRE MB"; else aviso "pouco espaço livre: $LIVRE MB"; fi

[ "$FALHAS" -eq 0 ]
