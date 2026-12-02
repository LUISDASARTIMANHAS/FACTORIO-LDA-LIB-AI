# Tarefas de implementação: demonstrações de navegação

**Status:** tarefas 01 e 02 implementadas; a tarefa 03 está implementada e aguarda validação manual em partida real.

Este conjunto descreve como demonstrar A* e Dijkstra no Factorio sem misturar regras do jogo aos algoritmos puros. Cada tarefa pode ser passada a um desenvolvedor; a tarefa 03 depende dos contratos das tarefas 01 e 02.

## Ordem e dependências

1. [Adaptadores runtime](./01-adaptadores-runtime.md): converte uma área limitada do mundo em grade e grafo.
2. [Rastreamento dos algoritmos](./02-rastreamento-algoritmos.md): disponibiliza, sob demanda, os nós expandidos para visualização, preservando o comportamento padrão.
3. [Demo jogável](./03-demo-jogavel.md): declara a entidade, executa os modos de demonstração e exibe a rota e os resultados.

As tarefas 01 e 02 podem ser desenvolvidas em paralelo. Não implemente algoritmos futuros neste escopo. A arquitetura deve permitir adaptadores runtime específicos no futuro, mantendo cada algoritmo puro e sem acesso direto a `game`, `surface`, `storage` ou APIs semelhantes.

## Critérios comuns

- Leia e siga [AGENTS.md](../../AGENTS.md); não altere trabalho local preexistente.
- Use as APIs e protótipos compatíveis com o Factorio declarado em `info.json`; não introduza dependências de Space Age.
- Mantenha determinismo em multiplayer, limite o custo por execução e use logs do projeto sem logar cada célula dentro de loops.
- Documente qualquer função pública nova em `usage.md`, com exemplo funcional. Atualize README e changelog conforme as regras do projeto.
- Valide a sintaxe de todo Lua alterado e execute `lua tests/navigation.lua`. Testes fora do jogo não substituem o teste real no Factorio; descreva claramente o que foi e não foi verificado.

## Resultado esperado do conjunto

O jogador poderá executar cada algoritmo em dois cenários: uma grade pequena e determinística, e uma área limitada do terreno real. A entidade marcadora percorrerá o caminho calculado, enquanto a rota, os nós expandidos e um resumo de custo e contagem de busca tornam o processo observável. A demo não deve alterar tiles, entidades ou estruturas do mapa.
