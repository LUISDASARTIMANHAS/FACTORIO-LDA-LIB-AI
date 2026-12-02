# Instruções para agentes

## Contexto do projeto

- Este repositório contém a LDA-LIB-AI, uma biblioteca/mod para Factorio. Use `info.json` como fonte de verdade para o nome do mod e a versão-alvo do Factorio.
- O projeto é focado em algoritmos de inteligência computacional aplicáveis a mods do Factorio. Não introduza funcionalidades sem relação com esse objetivo.
- O código é Lua e deve permanecer compatível com a versão de Lua suportada pela versão do Factorio declarada em `info.json`.

## Idioma

- Use português brasileiro em documentação, changelog, comentários explicativos e mensagens dirigidas aos usuários.
- Preserve nomes de API e identificadores já estabelecidos, mesmo quando estiverem em inglês.
- Mantenha nomes de algoritmos conhecidos, como Dijkstra e A*, em sua forma convencional.

## Organização e implementação

- Mantenha cada algoritmo em seu próprio módulo dentro da área de domínio correspondente, atualmente `algorithms/navigation/`.
- Mantenha os algoritmos independentes das APIs do Factorio quando não precisarem delas. Integrações com `game`, `script`, `storage` e outras APIs devem ficar em adaptadores apropriados.
- Exponha APIs públicas por `init.lua` e não anuncie funções que ainda não estejam implementadas.
- Preserve determinismo para compatibilidade com multiplayer e não presuma APIs ou comportamentos do Factorio sem verificá-los.
- Valide entradas e informe erros de forma explícita. Não altere os dados recebidos sem que o contrato da função determine isso.

## Logs e erros

- Todas as funções Lua, públicas ou auxiliares, devem registrar informações de depuração nos logs do Factorio usando `log()`. Inclua contexto conciso que identifique o módulo/função e o resultado ou estado relevante; não despeje grids, matrizes ou estruturas grandes nos logs.
- Em algoritmos puros, preserve a independência do Factorio centralizando a chamada a `log()` em um adaptador/logger apropriado. Quando executada no Factorio, a função ainda deve produzir seu registro de depuração.
- Não registre uma mensagem por iteração de loops internos de busca. Registre o início/resultado da operação ou eventos pontuais que ajudem a diagnosticar o fluxo sem inundar `factorio-current.log`.
- Use `error()` para entradas inválidas ou estados inesperados que impeçam a função de produzir um resultado válido. Inclua contexto útil; o erro não deve ser capturado e ignorado.
- Não use `error()` para resultados normais do algoritmo, como ausência de caminho. Nesses casos, retorne o resultado/status documentado e registre a informação com `log()`.

## Documentação e changelog

- Escreva e mantenha a documentação do projeto em português.
- `usage.md` é o catálogo central e completo da API pública Lua. Documente nele todas as funções públicas, com assinatura, parâmetros, retornos, erros relevantes, instruções de uso e ao menos um exemplo funcional para cada função.
- Atualize `usage.md` na mesma alteração em que uma função pública for adicionada, modificada ou removida. Funções auxiliares locais não são APIs públicas.
- Atualize `changelog.txt` em toda alteração relacionada ao mod/Factorio, incluindo código, API, compatibilidade, configuração e documentação de uso. Registre a data e descreva a alteração no formato existente; use uma seção `Unreleased` quando não houver lançamento de versão.
- Não altere a versão em `info.json` apenas para registrar trabalho não lançado. Mantenha a versão do changelog alinhada a `info.json` quando preparar um lançamento.
- Mantenha o `README.md` alinhado com os algoritmos disponíveis e os módulos ainda planejados.

## Validação

- Para alterações Lua, valide a sintaxe dos arquivos modificados com `lua -e "assert(loadfile([[arquivo.lua]]))"`.
- Ao alterar algoritmos de navegação, execute `lua tests/navigation.lua` e atualize ou adicione casos para o comportamento novo.
- Não afirme que testes ou validações foram executados se não foram.