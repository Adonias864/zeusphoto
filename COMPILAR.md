# Como reconstruir o ZeusPhoto

Este repositório guarda as alterações do ZeusPhoto sobre uma revisão fixa do código de origem. Aplique o patch sobre uma cópia limpa. Os nomes internos de alguns pacotes e formatos continuam iguais para manter a compatibilidade; o produto instalado é ZeusPhoto.

1. Baixe a [revisão de origem](https://github.com/storytold/photocraft/tree/5e815e9579a8bd2184095881f0141609437ca69c) e a [revisão de idiomas](https://github.com/storytold/craft-i18n/tree/e56d26244bbac099bfd42e23fb12f78a4be418a7).
2. Baixe `ZeusPhoto-Marca.zip` junto com o instalador da mesma Release. Execute `python preparar.py PASTA_ORIGEM PASTA_IDIOMAS ZeusPhoto-Marca.zip`.
3. Defina `CRAFT_I18N_DIR` como a pasta absoluta de idiomas e compile o desktop com `cargo build --locked --release -p photocraft --bin photocraft` para Windows x64. O nome do pacote Rust permanece interno. Renomeie o executável gerado para `ZeusPhoto.exe` ao montar o instalador.
4. O modelo `ZeusPhoto.nsi` compila com NSIS 3.11 x64. Junte os arquivos de licença em `payload/Licencas-e-creditos.zip`. Extraia `header.bmp` e `welcome.bmp` do pacote de marca. Os caminhos do modelo são relativos à pasta de instalação do script; mantenha o ícone no caminho declarado ou ajuste só o caminho.

Para cada mudança: alterar a fonte versionada, testar, aumentar a versão, compilar e publicar uma Release estável com o instalador e notas. Preserve o ícone, a pasta de preferências e o identificador do ZeusPhoto. Não inclua fotos, credenciais ou arquivos pessoais.

A versão 0.24.6 inclui o manifesto Win32 no recurso RT_MANIFEST nº 1. Mantenha a dependência de Microsoft.Windows.Common-Controls 6.0.0.0: ela permite que o Windows resolva TaskDialog e TaskDialogIndirect na abertura.

## Canal de atualizações do ZeusPhoto para Windows (0.24.7+)

Para compilar o instalador deste canal, defina `PHOTOCRAFT_OVERRIDE_VERSION` com a mesma versão estável N.N.N declarada no pacote do app e no instalador. O nome, o ícone e a pasta de preferências são estáveis. O manifesto Win32 deve continuar embutido no executável.

Após conferir o instalador, execute `python assinar-atualizacao.py N.N.N ZeusPhoto-Instalador-Windows-x64.exe CAMINHO_DA_CHAVE_ED25519_PRIVADA` com a chave privada correspondente à chave pública embutida no programa. A chave privada nunca vai ao repositório nem aos arquivos de instalação. Publique, na mesma Release estável `vN.N.N`, o instalador, o pacote de marca, `zeusphoto-update-v1.json` e `zeusphoto-update-v1.json.sig`. Publique todos juntos; não substitua os arquivos de uma versão já anunciada. A assinatura deste canal protege a atualização dentro do app; não é assinatura Authenticode do Windows.

O programa consulta o canal, mas só baixa o instalador ao clicar em **Atualizar agora**. A instalação exige dados autenticados, versão mais recente, tamanho e SHA-256 iguais ao manifesto e encerramento normal sem trabalho não salvo. A instalação por cima preserva projetos, preferências e atalhos. O instalador só substitui o executável depois da saída do processo antigo e tenta recuperar o executável anterior se não conseguir relançar.

A tela de abertura (0.24.8+) é um recurso BITMAP nº 771, incorporado no executável. `preparar.py` copia o bitmap do ZIP da marca; o PNG aprovado também fica no ZIP como original. A janela encerra quando o editor desenha seus primeiros quadros e não impõe tempo mínimo de espera.
