#!/bin/sh
# Desliga a tela e o navegador. O login do Power BI continua salvo.
pkill -f 'claude-tablet-bi/perfil' || true
pkill -f 'websockify.*6080' || true
pkill -x openbox || true
pkill -f 'Xvnc :7' || true
echo "Tela desligada."
