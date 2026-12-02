# Tarefa 01 — Adaptadores runtime de navegação

**Status:** implementada
**Pré-requisitos:** nenhum

## Objetivo

Adicionar a integração que transforma dados do Factorio em entradas aceitas pelos algoritmos de navegação existentes. A* continua recebendo uma grade de `0` (livre) e `1` (bloqueado); Dijkstra continua recebendo uma matriz de adjacência com custos positivos e `0` para ausência de aresta.

Os algoritmos devem permanecer puros. Somente este adaptador pode consultar superfície, entidades e outras APIs runtime do Factorio.

## Escopo

1. Amostrar uma região pequena e limitada do terreno real e produzir:
   - a grade e sua origem em coordenadas do mundo;
   - início e destino convertidos para coordenadas de grade;
   - um mapeamento estável entre cada célula caminhável e o índice do vértice.
2. Converter as mesmas células caminháveis em um grafo para Dijkstra:
   - somente vizinhos ortogonais;
   - custo `1` por movimento;
   - sem arestas para células bloqueadas ou fora da região.
3. Fornecer também a grade fixa da demo por uma fixture determinística, sem consultar o Factorio.

## Contrato e limites

- Defina interfaces internas claras para `sample_world`, `grid_to_graph` e conversões entre coordenadas do mundo, célula e vértice. Não acrescente APIs públicas à biblioteca sem necessidade.
- Use a verificação de posicionamento apropriada para a entidade de demonstração ou para o personagem; respeite colisões reais e valide os nomes de protótipo contra a versão alvo.
- Limite a amostragem a no máximo `20 × 20` células por execução. Rejeite regiões maiores explicitamente; não reduza silenciosamente a região nem produza uma busca parcial com aparência de sucesso.
- Fixe origem, dimensões, regra de arredondamento e ordem dos vértices para que o mapeamento seja reproduzível.
- Trate início/destino bloqueados, coordenadas inválidas e ausência de células caminháveis com mensagem/status explícito.
- Não altere o mundo durante a amostragem. Não crie entidades nem mova o jogador.
- Mantenha a API genérica o bastante para futuros adaptadores, mas implemente somente A* e Dijkstra neste trabalho.

## Testes de aceitação

- Com uma superfície mockada, células caminháveis e bloqueadas geram exatamente os valores esperados na grade.
- A conversão para grafo cria somente arestas ortogonais válidas, com pesos `1`, e mantém o mapeamento determinístico.
- Casos de borda cobrem início/destino bloqueados, sem caminho, região fora dos limites e tamanho acima do limite.
- A fixture fixa produz resultados estáveis e não consulta objetos do Factorio.
- Nenhum teste deve depender de mapa, recursos aleatórios ou ordem de iteração não determinística.

## Entrega

Inclua os módulos runtime e testes focados nos caminhos existentes do projeto. Informe separadamente quais cenários foram verificados por teste automatizado e quais ainda requerem uma sessão real do Factorio.

## Implementação

- `runtime/navigation_adapters.lua`: amostragem limitada, conversões de coordenadas e grade para grafo.
- `runtime/navigation_fixture.lua`: grade fixa determinística, sem consulta a APIs do Factorio.
- Nenhuma função destes módulos foi exportada por `init.lua`; os adaptadores são interfaces internas.

O arredondamento é fixo em `math.floor` com origem no canto superior esquerdo e células de `1 × 1`. Os vértices camináveis são numerados em leitura linha por linha, da esquerda para a direita e de cima para baixo.
