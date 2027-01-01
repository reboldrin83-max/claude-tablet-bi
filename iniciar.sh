#!/bin/sh
# Liga a tela do navegador e abre o Claude Code.
# Uso: bi            (tela + Claude)
#      bi --so-tela  (só a tela)
set -eu

BASE="$HOME/.local/share/claude-tablet-bi"
PASTA="$HOME/powerbi"
CONFIG="$HOME/.config/claude-tablet-bi"
TELA=":7"
PORTA_VNC=5907
PORTA_WEB=6080
PATH="$BASE/node/bin:$HOME/.local/bin:$PATH"
export PATH
export DISPLAY="$TELA"

[ -s "$CONFIG/vnc.senha" ] || { echo "Rode primeiro: sh instalar.sh" >&2; exit 1; }

if ! pgrep -f "Xvnc $TELA" >/dev/null; then
    setsid nohup Xvnc "$TELA" -geometry "${BI_RESOLUCAO:-1440x900}" -depth 24 \
        -localhost=1 -rfbport "$PORTA_VNC" -SecurityTypes VncAuth -rfbauth "$CONFIG/vnc.senha" \
        > "$BASE/tela.log" 2>&1 < /dev/null &
    sleep 2
fi
if ! pgrep -x openbox >/dev/null; then
    setsid nohup openbox > "$BASE/janelas.log" 2>&1 < /dev/null &
fi
if ! pgrep -f "websockify.*$PORTA_WEB" >/dev/null; then
    setsid nohup websockify --web /usr/share/novnc "127.0.0.1:$PORTA_WEB" "127.0.0.1:$PORTA_VNC" \
        > "$BASE/web.log" 2>&1 < /dev/null &
    sleep 1
fi

if ! curl -fsS -o /dev/null "http://127.0.0.1:$PORTA_WEB/tela.html"; then
    echo "A tela não abriu. Veja os arquivos .log em $BASE" >&2
    exit 1
fi

cat <<FIM

Tela do navegador: abra no Chrome do tablet
  http://localhost:$PORTA_WEB/tela.html?resize=scale
Senha da tela: $(cat "$CONFIG/senha.txt")

Se o Android perguntar, permita a porta $PORTA_WEB e recuse a $PORTA_VNC.

FIM

[ "${1:-}" != "--so-tela" ] || exit 0
cd "$PASTA"
exec claude
