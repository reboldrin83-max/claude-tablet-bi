# Claude no tablet para o Power BI

Roda o **Claude Code dentro do próprio tablet Android**, com um navegador Chromium que ele controla para consultar o Power BI web. Não precisa de PC nem de chave de API: usa o login do seu plano Claude (Pro ou superior).

> Experimental. Há dois caminhos: o **Termux** (recomendado) e o **Terminal Linux** do Android, que é novo e trava em alguns aparelhos.

## Como funciona

```
Tablet Android
├── Termux ou Terminal (Debian)
│   ├── Claude Code ......... você conversa aqui
│   └── Chromium ............ o Claude abre o Power BI aqui
└── Chrome do tablet ........ mostra a tela do Chromium (localhost:6080)
```

## O que precisa

- Tablet ARM de 64 bits, de preferência com 8 GB de RAM
- Uns 6 GB livres
- Plano Claude Pro, Max, Team ou Enterprise
- Conta do Power BI que possa entrar pelo navegador

## Instalar pelo Termux

1. Instale o **Termux** pela [página oficial no GitHub](https://github.com/termux/termux-app/releases) (arquivo `arm64-v8a`). O Play Protect avisa que ele foi feito para um Android mais antigo; leia e decida se quer continuar.
2. Abra o Termux e rode, um de cada vez (se ele perguntar sobre um arquivo de configuração, aperte Enter):

```sh
pkg upgrade -y && pkg install -y git
```

```sh
git clone https://github.com/reboldrin83-max/claude-tablet-bi && bash claude-tablet-bi/termux.sh
```

O Debian fica separado dos arquivos do tablet. Feche o Claude para desligar também a tela do navegador. Depois disso, abrir o Termux já liga o Claude e, com o login feito, mostra o navegador.

## Instalar pelo Terminal Linux do Android

No Lenovo Idea Tab (TB336FU, Android 17) este caminho **não funcionou**: o Debian trava ao ligar.

1. No tablet, abra **Opções do desenvolvedor** e ative o **ambiente de desenvolvimento Linux** (o nome varia conforme o aparelho).
2. Abra o app **Terminal** e espere ele baixar o Debian.
3. Baixe este repositório como ZIP e extraia na pasta **Downloads** do tablet.
4. No Terminal, entre na pasta extraída, que aparece em `/mnt/shared`, e rode:

```sh
cd /mnt/shared/claude-tablet-bi
sh instalar.sh
```

Se a verificação final avisar que há pouca memória, rode `sh instalar.sh --swap`.

## Usar

1. No Terminal, digite `bi`. Na primeira vez, entre com a sua conta Claude e aprove o servidor `playwright`.
2. Abra no Chrome do tablet o endereço que aparecer e digite a senha mostrada. O Chrome guarda essa senha depois da primeira vez.
3. Peça: **"Abra o Power BI"**. Faça o login da Microsoft você mesmo, na tela do navegador.
4. Peça o que quiser, por exemplo: *"Resuma a página de vendas do relatório X"*.

| Comando | O que faz |
|---|---|
| `bi` | Liga a tela e abre o Claude |
| `bi-parar` | Desliga a tela e o navegador |
| `bi-verificar` | Confere a instalação e a memória |

## Segurança

- O Claude pede sua aprovação para clicar, digitar e abrir páginas. Leia antes de aceitar.
- O que ele lê na tela do Power BI é enviado à Anthropic pela sua conta. Confira se a sua empresa permite.
- O login do Power BI fica salvo no tablet. Use bloqueio de tela.
- No Termux, o Chromium roda sem o isolamento interno dele (`--no-sandbox`), porque o Android não permite. Use esse navegador só para o Power BI, não para navegar em sites desconhecidos.
- A tela do navegador só atende no próprio aparelho e tem senha.

## Problemas comuns

- **A empresa bloqueia o login:** algumas exigem aparelho gerenciado. Só o TI pode liberar; não tente contornar.
- **Travando ou fechando sozinho:** falta memória. Feche outros apps. No Terminal Linux, aumente **Configurações > Avançadas > Tamanho da memória** para 4 GB ou use `--swap`.
- **`localhost:6080` não abre:** no Terminal Linux, permita a porta 6080 nas configurações do app.
