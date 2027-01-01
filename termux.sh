#!/data/data/com.termux/files/usr/bin/bash
# Instala tudo pelo Termux, em um Debian separado dos arquivos do tablet.
# Uso (no Termux): bash termux.sh
set -euo pipefail

ORIGEM=$(cd "$(dirname "$0")" && pwd)
SISTEMA="debian"
USUARIO="tablet"

passo() { printf '\n==> %s\n' "$*"; }
no_debian() { proot-distro login "$SISTEMA" --isolated "$@"; }

[ -n "${TERMUX_VERSION:-}" ] || { echo "Este arquivo é só para o Termux. No Debian, use instalar.sh." >&2; exit 1; }
export DEBIAN_FRONTEND=noninteractive
termux-wake-lock || true

if ! command -v proot-distro >/dev/null 2>&1; then
    passo "Atualizando o Termux"
    pkg update -y
    apt-get -y -o Dpkg::Options::=--force-confold full-upgrade
    pkg install -y proot-distro
fi

if ! no_debian -- true >/dev/null 2>&1; then
    passo "Baixando o Debian"
    proot-distro install "$SISTEMA"
fi

passo "Preparando o usuário do Debian"
# shellcheck disable=SC2016 # quem expande é o sh dentro do Debian
no_debian -- env DEBIAN_FRONTEND=noninteractive sh -eu -c '
    command -v sudo >/dev/null 2>&1 || { apt-get update; apt-get install -y --no-install-recommends sudo; }
    id "$1" >/dev/null 2>&1 || useradd -m -s /bin/bash "$1"
    echo "$1 ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/$1"
    chmod 440 "/etc/sudoers.d/$1"
' sh "$USUARIO"

no_debian --user "$USUARIO" --bind "$ORIGEM:/instalador" --env CTB_TERMUX=1 -- sh /instalador/instalar.sh

passo "Criando os comandos bi e bi-verificar no Termux"
cat > "$PREFIX/bin/bi-verificar" <<FIM
#!$PREFIX/bin/bash
# claude-tablet-bi
exec proot-distro login $SISTEMA --isolated --user $USUARIO -- /home/$USUARIO/.local/bin/bi-verificar "\$@"
FIM
cat > "$PREFIX/bin/bi" <<FIM
#!$PREFIX/bin/bash
# claude-tablet-bi: liga tudo e mostra o navegador no Chrome, ao lado do Termux se der.
debian() { proot-distro login $SISTEMA --isolated --user $USUARIO --env CTB_TERMUX=1 -- "\$@"; }
termux-wake-lock || true
# No primeiro uso o Chrome não abre sozinho, para não cobrir o login do Claude.
if debian test -s /home/$USUARIO/.claude/.credentials.json; then
    (
        for _ in \$(seq 30); do
            if (exec 3<>/dev/tcp/127.0.0.1/6080) 2>/dev/null; then
                sleep 1
                am start -a android.intent.action.VIEW -f 0x10001000 \\
                    -d 'http://localhost:6080/tela.html?resize=scale&autoconnect=true&reconnect=true'
                break
            fi
            sleep 1
        done
    ) >/dev/null 2>&1 &
fi
debian /home/$USUARIO/.local/bin/bi "\$@"
FIM
chmod +x "$PREFIX/bin/bi" "$PREFIX/bin/bi-verificar"

# Abrir o Termux já liga o Claude. Com ele ligado, novas sessões abrem normais.
if ! grep -qs 'claude-tablet-bi' "$HOME/.bashrc"; then
    cat >> "$HOME/.bashrc" <<'FIM'
# claude-tablet-bi: início automático (apague estas linhas para desligar)
if [[ $- == *i* ]] && ! pgrep -f 'Xvnc :7' >/dev/null; then bi; fi
FIM
fi

printf '\nTERMUX_PRONTO. Feche e abra o Termux, ou digite: bi\n'
