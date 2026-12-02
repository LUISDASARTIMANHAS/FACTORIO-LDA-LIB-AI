# Regras obrigatorias do projeto

Estas regras sao requisitos para toda alteracao neste repositorio. Antes de concluir uma tarefa, confira a secao "Checklist obrigatorio". Se uma instrucao do usuario entrar em conflito com estas regras, esclareca o conflito antes de alterar o projeto.

## 1. Idioma

- Escreva documentacao, changelog, comentarios explicativos e mensagens dirigidas aos usuarios em portugues brasileiro.
- Preserve nomes tecnicos, de algoritmos, APIs e identificadores existentes, mesmo quando estiverem em ingles.
- Nao traduza nomes oficiais do Factorio, nomes de prototipos ou identificadores da API.

## 2. Escopo: Factorio

- Este projeto e uma biblioteca/mod de algoritmos de inteligencia computacional para Factorio. Mantenha cada implementacao relacionada a esse objetivo; nao adicione funcionalidades alheias ao jogo ou a biblioteca.
- Trate `info.json` como fonte de verdade para nome do mod, versao, dependencias e versao do Factorio. Nao invente versoes, APIs, eventos, prototipos ou contratos.
- Mantenha compatibilidade com Lua e APIs da versao do Factorio indicada em `info.json`.
- Separe algoritmos puros das integracoes com o Factorio. Use APIs como `game`, `script`, `storage` e `data` somente no estagio apropriado e em modulos de integracao.
- Preserve determinismo para multiplayer. Nao use estado global mutavel, aleatoriedade nao controlada ou ordem nao deterministica em resultados publicos.
- Valide entradas, preserve dados recebidos e retorne ou lance erros de maneira explicita conforme o contrato da funcao.

## 3. Estrutura e API publica

- Mantenha um arquivo Lua por algoritmo, dentro do dominio correspondente. Os algoritmos de navegacao ficam em `algorithms/navigation/`.
- O ponto de entrada publico e `init.lua`. Exporte nele somente modulos e funcoes implementados.
- Nao deixe `require()` para arquivos inexistentes, nao crie stubs que aparentem implementar uma API e nao anuncie funcionalidades ainda planejadas como prontas.
- Reutilize `algorithms/logger.lua` para gravacao de diagnosticos. Nao duplique adaptadores de log.

## 4. Logs e erros: obrigatorio em todas as funcoes

- Toda funcao Lua, publica ou auxiliar, DEVE produzir diagnostico nos logs do Factorio usando `log()` diretamente ou `algorithms.logger`. Nao ha excecao para funcoes privadas.
- Cada chamada de funcao deve registrar contexto suficiente para identificar modulo e funcao e indicar inicio, resultado, estado relevante ou falha. Nao registre matrizes, grids, tabelas inteiras, credenciais ou dados sensiveis.
- Os logs devem chegar ao arquivo de log do Factorio. Nao substitua `log()` por `print()` nem silencie a chamada em execucao no jogo.
- Nao gere uma linha de log a cada iteracao de busca ou loop interno. Registre o inicio e o resultado agregado da funcao; para respeitar ambas as regras, nao chame helpers instrumentados em loops internos: incorpore a operacao simples ao loop ou reorganize o fluxo.
- Quando uma entrada invalida ou estado inesperado impedir um resultado valido, registre contexto com `log()` e lance `error()` com uma mensagem util. Nao capture e ignore esse erro.
- Resultados normais, como `no_path` ou `invalid_endpoint` quando definidos pelo contrato, NAO sao erros fatais: registre-os com `log()` e retorne o status documentado. Nao use `error()` para esses casos.
- Em testes fora do Factorio, substitua `log()` por um mock de teste. Nunca desative ou ignore os logs na execucao do mod.

## 5. Documentacao e changelog

- Mantenha a documentacao do projeto em portugues brasileiro.
- `usage.md` e o catalogo central e completo de todas as funcoes publicas Lua. Para cada funcao, documente assinatura, parametros, retornos, erros/status, como carrega-la e pelo menos um exemplo funcional.
- Ao adicionar, alterar, renomear ou remover uma funcao publica, atualize `usage.md` na mesma tarefa. A documentacao deve refletir exatamente o comportamento e os logs/error da implementacao.
- Atualize `README.md` para distinguir claramente funcionalidades implementadas das planejadas.
- Atualize `changelog.txt` em toda alteracao do projeto relacionada ao Factorio, incluindo codigo, API, comportamento, compatibilidade, configuracao e documentacao. Use portugues brasileiro, data no formato existente e uma secao `Unreleased` para trabalho ainda nao lancado.
- Nao altere a versao de `info.json` para trabalho nao lancado. Ao preparar um lancamento, alinhe a versao e o changelog deliberadamente.

## 6. Seguranca e preservacao do ambiente

- Antes de editar, verifique `git status` e preserve todas as alteracoes staged e unstaged preexistentes. Nao reverta, sobrescreva, faca stage ou commit de trabalho do usuario sem pedido explicito.
- Nunca mostre, leia para a resposta, copie ou grave valores de `.env`, chaves, tokens ou outras credenciais.
- NAO execute `autoupdate.cmd` sem pedido explicito do usuario. O script pode alterar `.env`, apagar um ZIP existente, copiar arquivos para um caminho configurado localmente e iniciar o Steam/Factorio. Inspecione e confirme os efeitos antes de qualquer execucao autorizada.

## 7. Validacao obrigatoria

- Para cada arquivo Lua alterado, valide a sintaxe com `lua -e "assert(loadfile([[caminho/do/arquivo.lua]]))"`.
- Se alterar qualquer algoritmo de navegacao, execute `lua tests/navigation.lua` e inclua testes para o comportamento novo ou alterado.
- Se alterar somente documentacao, nao declare testes de codigo; execute ao menos `git diff --check`.
- Informe claramente comandos executados e resultados. Nunca afirme que o mod foi testado no Factorio se o jogo nao foi executado.

## Checklist obrigatorio antes de concluir

1. A alteracao esta em portugues e dentro do escopo de Factorio?
2. Todas as funcoes Lua alteradas produzem logs adequados com `log()` e usam `error()` somente para falhas reais?
3. `usage.md` documenta cada funcao publica afetada, com exemplo funcional?
4. `changelog.txt` recebeu uma entrada em portugues?
5. Os testes e validacoes exigidos foram executados e reportados?
6. As alteracoes staged/unstaged preexistentes e os arquivos locais foram preservados?
