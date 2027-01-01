// Guarda a senha da tela só neste navegador, depois que a conexão dá certo,
// e a preenche nas próximas vezes. Para esquecer, limpe os dados do site localhost:6080.
(() => {
    const CHAVE = 'claude-tablet-bi.senha-da-tela';
    const raiz = document.documentElement;
    let digitada = null;
    let tentou = false;

    // O noVNC envia pelo clique do botão (o Enter também passa por ele) e logo limpa o campo.
    document.addEventListener('click', (e) => {
        if (e.target.id === 'noVNC_credentials_button') {
            digitada = document.getElementById('noVNC_password_input').value;
        }
    }, true);

    new MutationObserver(() => {
        if (!raiz.classList.contains('noVNC_connected')) return;
        // Conectou: se a conexão cair (o Android pausa o Chrome em segundo plano), pode preencher de novo.
        tentou = false;
        if (digitada) {
            localStorage.setItem(CHAVE, digitada);
            digitada = null;
        }
    }).observe(raiz, { attributes: true, attributeFilter: ['class'] });

    document.addEventListener('DOMContentLoaded', () => {
        const janela = document.getElementById('noVNC_credentials_dlg');
        new MutationObserver(() => {
            const salva = localStorage.getItem(CHAVE);
            // Uma tentativa por conexão: se a senha mudou, a janela volta para digitar.
            if (tentou || !salva || !janela.classList.contains('noVNC_open')) return;
            tentou = true;
            document.getElementById('noVNC_password_input').value = salva;
            document.getElementById('noVNC_credentials_button').click();
        }).observe(janela, { attributes: true, attributeFilter: ['class'] });
    });
})();
