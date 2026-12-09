# Como reconstruir o ZeusPhoto

Este repositório guarda as alterações do ZeusPhoto sobre uma revisão fixa do código de origem. Aplique o patch sobre uma cópia limpa. Os nomes internos de alguns pacotes e formatos continuam iguais para manter a compatibilidade; o produto instalado é ZeusPhoto.

1. Baixe a [revisão de origem](https://github.com/storytold/photocraft/tree/5e815e9579a8bd2184095881f0141609437ca69c) e a [revisão de idiomas](https://github.com/storytold/craft-i18n/tree/e56d26244bbac099bfd42e23fb12f78a4be418a7).
2. Baixe `ZeusPhoto-Marca.zip` junto com o instalador da mesma Release. Execute `python preparar.py PASTA_ORIGEM PASTA_IDIOMAS ZeusPhoto-Marca.zip`.
3. Defina `CRAFT_I18N_DIR` como a pasta absoluta de idiomas e compile o desktop com `cargo build --locked --release -p photocraft --bin photocraft` para Windows x64. O nome do pacote Rust permanece interno. Renomeie o executável gerado para `ZeusPhoto.exe` ao montar o instalador.
4. O modelo `ZeusPhoto.nsi` compila com NSIS 3.11 x64. Junte os arquivos de licença em `payload/Licencas-e-creditos.zip`. Extraia `header.bmp` e `welcome.bmp` do pacote de marca. Os caminhos do modelo são relativos à pasta de instalação do script; mantenha o ícone no caminho declarado ou ajuste só o caminho.

Para cada mudança: alterar a fonte versionada, testar, aumentar a versão, compilar e publicar uma Release estável com o instalador e notas. Preserve o ícone, a pasta de preferências e o identificador do ZeusPhoto. Não inclua fotos, credenciais ou arquivos pessoais.

A versão 0.24.6 inclui o manifesto Win32 no recurso RT_MANIFEST nº 1. Mantenha a dependência de Microsoft.Windows.Common-Controls 6.0.0.0: ela permite que o Windows resolva TaskDialog e TaskDialogIndirect na abertura.
