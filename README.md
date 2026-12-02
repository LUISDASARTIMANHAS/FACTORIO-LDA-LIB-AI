# LDA-AI — Biblioteca de Inteligência Artificial para Factorio

**Uma biblioteca modular de inteligência computacional para Factorio.**

A LDA-AI é uma biblioteca independente e extensível, desenvolvida para fornecer algoritmos reutilizáveis, técnicas de inteligência computacional e sistemas autônomos para mods do Factorio.

O projeto tem como objetivo disponibilizar aos desenvolvedores um conjunto abrangente de ferramentas para implementar comportamentos inteligentes, sistemas de navegação, agentes autônomos, redes neurais e algoritmos de otimização.

## Visão do Projeto

O principal objetivo da LDA-AI é tornar técnicas avançadas de inteligência computacional acessíveis aos desenvolvedores de mods do Factorio, por meio de implementações modulares, reutilizáveis e eficientes.

Em vez de se concentrar em uma única técnica de inteligência artificial, a LDA-AI pretende reunir algoritmos clássicos, técnicas de aprendizado de máquina, computação bioinspirada e sistemas inteligentes de tomada de decisão em uma arquitetura unificada.

## Módulos Implementados e Planejados

O projeto será organizado em subsistemas independentes.

| Módulo | Descrição | Status |
|---|---|---|
| Navigation | Busca de caminhos, planejamento de rotas e navegação | Parcial — Dijkstra e A* |
| Statistics | Métricas agregadas do runtime e painel para jogadores | Implementado |
| Agents | Agentes autônomos e comportamento de NPCs | Planejado |
| Neural Computing | Redes neurais e reconhecimento de padrões | Planejado |
| Evolutionary Computing | Algoritmos genéticos e otimização evolutiva | Planejado |
| Decision Systems | Tomada de decisão inteligente e planejamento | Planejado |

### Navigation — Navegação e Pathfinding

Algoritmos implementados:

- A* (A-Star)
- Dijkstra
- Adaptadores internos de amostragem do terreno e conversao para grid/grafo
- Rastreamento opcional deterministico de celulas expandidas pelo A* e vertices visitados pelo Dijkstra

Algoritmos e funcionalidades planejadas:

- Busca em Largura (BFS)
- Weighted A*
- Navegação baseada em grafos
- Navegação baseada em grids
- Motores personalizados de pathfinding
- Integração com o sistema nativo de navegação do Factorio
- Planejamento dinâmico de rotas

#### Demonstrações jogáveis de navegação — Implementadas

O comando `/lda-ai-demo <grade|mundo> <astar|dijkstra>` executa uma demonstração visual em uma grade fixa ou no terreno próximo ao jogador. Use `/lda-ai-demo cancel` para cancelar a demonstração ativa do jogador. O cenário `mundo` requer uma entidade selecionada e uma área caminhável válida. A entidade marcadora percorre a rota calculada enquanto a expansão da busca é exibida apenas ao jogador que iniciou a demo.

### Statistics — Estatísticas do Runtime

O painel acessível pelo botão **Estatísticas** na barra superior mostra métricas acumuladas da partida. A navegação registra automaticamente chamadas, caminhos encontrados ou ausentes, custo e tamanho dos caminhos; sistemas adicionais podem registrar contadores pela API `LDA_AI.statistics.increment`.

### Autonomous Agents — Agentes Autônomos

Funcionalidades planejadas:

- Máquinas de Estados Finitos (FSM)
- Árvores de Comportamento (Behavior Trees)
- Planejamento Orientado a Objetivos (GOAP)
- Percepção e memória dos agentes
- Gerenciamento de comportamentos autônomos
- Sistemas multiagentes

### Neural Computing — Computação Neural

Algoritmos e técnicas planejadas:

- Perceptron
- Perceptron Multicamadas (MLP)
- WiSARD
- RNSP
- RNSP-MPLN
- Reconhecimento de padrões
- Avaliação de modelos neurais

### Evolutionary Computing — Computação Evolutiva

Algoritmos e técnicas planejadas:

- Algoritmos Genéticos
- Otimização por Enxame de Partículas (PSO)
- Sistemas Imunológicos Artificiais (SIA)
- Redes neurais evolutivas
- Otimização multiobjetivo

### Decision Systems — Sistemas de Decisão

Funcionalidades planejadas:

- Lógica Fuzzy
- Sistemas baseados em regras
- Planejamento inteligente
- Otimização de decisões
- Avaliação de riscos

## Arquitetura

A LDA-AI utiliza uma arquitetura modular, projetada para separar as implementações dos algoritmos das integrações específicas com o Factorio.

O projeto seguirá três princípios arquiteturais principais:

**1. Núcleo Independente (Core)**

Os algoritmos matemáticos e as estruturas computacionais deverão permanecer independentes do Factorio sempre que possível.

**2. Adaptadores para o Factorio (Adapters)**

Adaptadores específicos serão responsáveis pela integração com as APIs do Factorio, incluindo entidades, superfícies, eventos e sistemas de execução.

**3. Interfaces Unificadas**

Os subsistemas disponibilizarão interfaces consistentes, permitindo que os desenvolvedores utilizem diferentes algoritmos sem depender de suas implementações internas.

## Princípios de Desenvolvimento

- **Modularidade:** cada subsistema poderá ser utilizado independentemente.
- **Extensibilidade:** possibilidade de implementar algoritmos e adaptadores personalizados.
- **Desempenho:** execução eficiente e controle de recursos computacionais.
- **Determinismo:** compatibilidade com o multiplayer e cálculos reproduzíveis.
- **Reutilização:** algoritmos independentes de aplicações específicas.
- **Manutenibilidade:** código organizado, documentado e de fácil evolução.
- **Compatibilidade:** integração com o ecossistema de mods do Factorio.

## Tecnologias

- Lua
- Factorio 2.1
- APIs oficiais do Factorio
- Algoritmos de inteligência computacional

## Compatibilidade

| Requisito | Versão |
|---|---|
| Factorio | 2.1 |
| Linguagem | Lua |
| Dependência principal | Base |

## Integração com a LDA-LIB

A LDA-AI é desenvolvida como uma biblioteca independente, podendo ser integrada à LDA-LIB, o framework principal do ecossistema LDA.

Essa separação permite que os sistemas de inteligência computacional evoluam independentemente, mantendo uma arquitetura organizada e facilitando sua reutilização em diferentes projetos.

## Estado do Desenvolvimento

**Projeto em fase de implementação.** Dijkstra, A*, a API de métricas e o painel de estatísticas estão implementados. Os demais módulos e algoritmos continuam planejados.

Consulte [usage.md](./usage.md) para o catálogo completo da API Lua, com instruções e exemplos de uso. Veja também [docs/navigation.md](./docs/navigation.md) para detalhes dos algoritmos de navegação.

## Licença

Este projeto será distribuído sob a licença GNU General Public License v3.0 (GPL-3.0).

Consulte o arquivo `LICENSE` para obter os termos completos de utilização, modificação e distribuição.

---

**LDA-AI — Inteligência computacional modular para o ecossistema Factorio.**