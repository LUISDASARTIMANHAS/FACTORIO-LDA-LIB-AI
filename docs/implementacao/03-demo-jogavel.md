# Tarefa 03 — Demo jogável de navegação

**Status:** implementada (depende de validação manual em partida real)
**Pré-requisitos:** contratos das tarefas [01](./01-adaptadores-runtime.md) e [02](./02-rastreamento-algoritmos.md)

## Objetivo

Entregar ao jogador uma maneira explícita de executar A* ou Dijkstra em uma grade fixa ou em terreno real, acompanhar visualmente a busca e ver uma entidade marcadora percorrer a rota.

## Interface proposta

Registrar um comando de runtime, por exemplo:

```text
/lda-ai-demo <grade|mundo> <astar|dijkstra>
```

- `grade`: usa uma grade fixa pequena, com obstáculos e início/destino conhecidos.
- `mundo`: usa a posição do jogador como início e a posição da entidade selecionada como destino. Se não houver entidade selecionada ou não for possível encontrar uma célula caminhável adequada perto do destino, informe o motivo e não inicie a demo.
- Cada execução pertence ao jogador que a iniciou. Não exponha dados de outros jogadores.
- O comando não deve ser executado automaticamente na criação do mundo ou em cada entrada de jogador.

Os nomes e a sintaxe finais podem seguir o padrão já adotado pelo projeto, mas os dois modos e os dois algoritmos são obrigatórios.

## Entidade e visualização

- Adicione um protótipo visual próprio para a entidade marcadora, sem item craftável e sem receita. Use um asset existente compatível ou um sprite simples já disponível no projeto; não exija arquivos externos.
- A entidade é apenas um marcador: não toma decisões, não coleta itens e não altera o mapa.
- Mostre a rota final e a ordem de expansão/visita com marcadores visuais limitados à área pesquisada. Mantenha o desenho restrito ao jogador solicitante.
- Exiba resumo legível com algoritmo, cenário, resultado, custo, comprimento do caminho e quantidade de nós expandidos/visitados.
- Mova a entidade passo a passo ao longo do caminho calculado, com intervalo fixo entre passos. A falha de `teleport` deve encerrar a demo explicitamente, sem alegar conclusão bem-sucedida.
- Evite criar um novo botão da GUI para este escopo; o comando deixa a demo acessível sem acoplar o exemplo ao painel de estatísticas.

## Ciclo de vida e multiplayer

- Persista somente o estado mínimo necessário em `storage`, identificado por `player_index`, com referências de entidade/renderização validadas antes do uso.
- Registre o processamento por tick somente enquanto houver demos ativas; desregistre quando todas terminarem ou forem canceladas.
- Limpe a entidade e os desenhos no sucesso, falha, cancelamento e remoção do jogador. Não deixe handlers ativos sem trabalho.
- Percorra jogadores/demos numa ordem determinística. Não use aleatoriedade.
- Limite cada demo à área máxima definida na tarefa 01 e ao número de desenhos compatível com essa área.
- Não altere terreno, entidades do jogador, inventário ou estado persistente do cenário além do estado mínimo da própria demo.

## Testes de aceitação

- Os quatro pares cenário/algoritmo (`grade`/`mundo` × A*/Dijkstra) são executáveis.
- Entradas ausentes/inválidas, destino bloqueado, caminho inexistente, entidade destruída e falha no movimento resultam em mensagem clara e limpeza.
- Uma demo em andamento não interfere nas de outro jogador; cancelar/terminar uma remove somente os próprios recursos.
- Não há tick handler ativo quando nenhuma demo está em execução.
- O protótipo é carregado no estágio data correto e não adiciona item ou receita.
- Testes automatizados mockam as APIs runtime relevantes; a documentação lista comandos exatos e os passos para validar manualmente no Factorio.

## Entrega

Integre o protótipo pelo ponto de entrada data-stage existente e o comando/eventos pelos módulos runtime canônicos. Atualize README, documentação de uso e changelog. Não declare validação in-game sem executar os comandos em uma partida real.
