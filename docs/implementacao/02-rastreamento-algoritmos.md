# Tarefa 02 — Rastreamento dos algoritmos de navegação

**Status:** implementada
**Pré-requisitos:** nenhum

## Objetivo

Permitir que as demos mostrem a ordem de expansão da busca, além do caminho final, sem tornar mais caros ou alterar os resultados das chamadas normais de A* e Dijkstra.

## Escopo

- A* deve poder fornecer, quando solicitado, a sequência ordenada das células expandidas.
- Dijkstra deve poder fornecer, quando solicitado, a sequência ordenada dos vértices visitados. A tarefa 01 fornecerá a conversão de vértices para células e posições do mundo.
- A captura deve ser opcional; chamadas existentes sem essa opção preservam o comportamento, formato e custo de memória atuais.
- Não registre cada expansão individual nos logs do Factorio. Use os logs e as métricas agregadas existentes para início, conclusão, falha e totais.
- Mantenha critérios de desempate determinísticos para que a mesma entrada resulte na mesma sequência.

## Compatibilidade e API

Prefira uma opção interna ou opcional compatível com as assinaturas atuais. Não altere o contrato padrão apenas para atender à demo. Se for necessária uma nova função pública ou uma alteração pública:

1. siga o registro canônico em `api/registry.lua` e `api/modules.lua`;
2. atualize `usage.md` com assinatura, parâmetros, resultados, erros/status e exemplo funcional;
3. mantenha exemplos sem captura para demonstrar que o uso existente continua válido.

## Testes de aceitação

- Com captura desabilitada, os resultados atuais permanecem iguais, incluindo custo, caminho e status.
- Com captura habilitada, a sequência é ordenada, determinística e coerente com a quantidade de nós expandidos/visitados.
- Casos de caminho trivial, sem caminho e erro de entrada não retornam um rastreamento enganoso.
- Os testes cobrem tanto A* quanto Dijkstra e não dependem de APIs do Factorio.
- `lua tests/navigation.lua` continua passando.

## Entrega

Atualize os testes de navegação e a documentação da API somente se o contrato público mudar. Registre no resumo de implementação qualquer decisão de compatibilidade e o custo máximo de memória da captura na área limitada pela tarefa 01.

## Implementação

- A* aceita `options.capture = true` como quarto argumento opcional e inclui `trace` com as células expandidas em uma tabela de resultado bem-sucedida.
- Dijkstra aceita `options.capture = true` como quarto argumento opcional e inclui `trace` com os vértices visitados em uma tabela de resultado bem-sucedida.
- Sem `capture = true`, os resultados preservam os contratos atuais e não incluem `trace`.
- Casos `no_path` e `invalid_endpoint` continuam retornando somente `nil, status`; não há rastreamento enganoso nesses casos.
- A captura ocupa no máximo uma entrada por célula ou vértice visitado. Na área máxima da tarefa 01, A* usa no máximo 400 registros e Dijkstra usa no máximo 400 registros de vértices.
