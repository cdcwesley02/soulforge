# bugs.md — Soul Forge

Problemas encontrados na rodada de testes de 30/11/2026.

## Status

| Item | Descrição | Status |
|---|---|---|
| B1 | Botão da habilidade cobre a prévia do confronto | ✅ Corrigido (30/11/2026) |
| B2 | Textos das unidades pequenos demais para celular | ✅ Corrigido (30/11/2026) |
| B3 | Registro não diz o time de cada unidade | ✅ Corrigido (30/11/2026) |
| B4 | ATK e SPD dos campeões aparecem, mas não têm efeito | ✅ Corrigido (30/11/2026) |
| B5 | Texto da prévia do confronto muito pequeno em 405 × 720 | ⏳ Em aberto |
| B6 | Tocar num campeão protegido mantém a prévia do alvo anterior | ⏳ Em aberto |
| D1 | Runas elementais quase nunca ativam | ⏳ Em aberto |
| D2 | Baús decidem o duelo | ⏳ Em aberto |
| D3 | Ares forte demais | ⏳ Em aberto |
| D4 | Evolução por slots quase não pesa | ⏳ Em aberto |
| D5 | Peões pesam pouco no combate | ⏳ Em aberto |
| D6 | Vantagem de quem joga primeiro | ⏳ Em aberto |
| D7 | SPD pesa pouco nas escolhas | ⏳ Em aberto |

## Reteste de 30/11/2026

- 45 duelos IA contra IA no Godot 4.7.2, com cinco partidas para cada combinação ordenada de campeões. Todos terminaram em 4 a 12 rodadas, sem erros de GDScript. O Azul, que começa, venceu 31 de 45 (69%). O resultado reforça a observação de D6 nesta amostra.
- Dois cenários com a janela aberta em 405 × 720 no renderizador Compatibility, repetidos para conferir a guarda do campeão. Um roteiro acionou os mesmos manipuladores usados pela interface e capturou a prévia, a loja e a tela final. Os dois duelos terminaram na rodada 8. O teste usou a interface renderizada no Windows; toque físico e Android ficaram fora da cobertura.
- A prévia coube em duas linhas sem sobrepor o botão de habilidade (B1). A prévia e o registro distinguiram Azul de Vermelho (B3), e a loja bloqueou bônus de ATK e SPD para Ares e Fênix (B4).

## Como foi testado na rodada anterior

- 180 duelos IA contra IA, numa versão do jogo que registra tudo o que acontece:
  - 90 normais, cobrindo todas as combinações de campeões.
  - 90 em que um dos lados nunca usa runas nem baús.
- 37 testes dirigidos, cada um montando uma situação à mão para conferir uma regra. Todos passaram.
- 1 duelo jogado na janela real do Godot, por cliques, até a tela final.

Nenhuma regra quebrou: não houve erro de script, travamento nem partida sem fim, e a prévia do confronto bateu com o resultado real em todos os 7.315 confrontos. Por isso a lista abaixo se divide em **bugs de interface** (algo aparece errado na tela) e **problemas de design e equilíbrio** (a regra funciona como está escrita, mas o resultado não é o desejado).

Nenhum arquivo do jogo foi alterado durante a rodada de testes. Os bugs B1 a B4 foram corrigidos depois, na mesma data; os problemas de design D1 a D7 continuam em aberto.

---

## Bugs de interface

### B1. O botão da habilidade cobre a prévia do confronto — ✅ Corrigido
- **Onde:** tela de duelo, faixa do meio do tabuleiro.
- **O que acontece:** o botão da habilidade do campeão (ex.: "Fúria da Guerra (2)") fica por cima do tabuleiro, do lado direito, e corta o texto da prévia. Aparece "G1 (SPD 5) golpeia primeiro: −5 em P · revide" e o resto some atrás do botão.
- **Como reproduzir no Godot:** F5 → Jogar contra IA → escolha um campeão → toque num guerreiro seu → toque num inimigo. O texto da prévia aparece cortado à direita.
- **Gravidade:** alta. A prévia é a principal informação para decidir o ataque.
- **Correção:** o botão saiu de cima do tabuleiro e foi para a fileira de baixo, ao lado de "Runas e Baús" e "Encerrar turno" (`game.gd`, `_build_ui`). A prévia agora aparece inteira, em até duas linhas.

### B2. Os textos dentro das unidades ficam pequenos demais para celular — ✅ Corrigido
- **Onde:** tabuleiro Arena da Floresta.
- **O que acontece:** os rótulos das unidades ("G1", "P", nível) e os números de vida dentro dos círculos ficam muito pequenos. Na janela de teste (405×720) já ficam difíceis de ler, e num celular real devem ficar ainda piores.
- **Como reproduzir no Godot:** F5 → inicie um duelo e veja os círculos das unidades.
- **Gravidade:** média.
- **Correção:** o nome passou de 21 para 28 e a vida de 18 para 24 (em unidades da arte; o campeão foi de 27/22 para 34/28), com tamanho mínimo de 14 px na tela (`MIN_UNIT_FONT` em `battlefield.gd`). A barra de vida foi para a borda de baixo da unidade, para não riscar o número de vida.

### B3. O registro de eventos não diz de qual time é cada unidade — ✅ Corrigido
- **Onde:** registro na parte de baixo da tela (e o log interno).
- **O que acontece:** as linhas aparecem como "G4 enfrenta G4 — G4 é mais rápido e golpeia primeiro", sem dizer qual é o Azul e qual é o Vermelho.
- **Como reproduzir no Godot:** jogue um turno e leia o registro quando um guerreiro enfrentar o guerreiro do mesmo número do outro lado.
- **Gravidade:** baixa.
- **Correção:** nova função `who()` em `game.gd`. O registro e a prévia do confronto mostram o time: "G2 Azul enfrenta P Vermelho".

### B4. A tela mostra ATK e SPD dos campeões, mas esses números não fazem nada — ✅ Corrigido
- **Onde:** carta do campeão e tela de escolha de campeão.
- **O que acontece:** o campeão não ataca (`engage()` ignora campeões) e não revida (`can_counter()` retorna falso para campeões). Então o ATK e o SPD dele nunca entram em conta. A Fênix, por exemplo, mostra SPD 7, mas isso não muda nada no jogo.
- **Como conferir:** em `scripts/game.gd`, veja `engage()` e `can_counter()`.
- **Gravidade:** média. Confunde o jogador e pesa na escolha do campeão.
- **Problema extra encontrado:** um power-up de ATK ou SPD aplicado no campeão era gasto sem efeito nenhum.
- **Correção:**
  - A escolha de campeão mostra só PV e DEF (`menu.gd`).
  - Na loja, quando o destino é o campeão, as opções de ATK e SPD aparecem como "(sem efeito no campeão)" e ficam bloqueadas (`powerup_useful()` em `game.gd`). Os 3 power-ups de um baú sempre têm atributos diferentes, então sempre sobra DEF ou Vida.
  - Os valores de ATK e SPD dos campeões continuam em `game_data.gd`, com uma nota explicando que hoje não têm efeito. Nenhum valor de equilíbrio foi alterado.

### B5. Texto da prévia do confronto muito pequeno em 405 × 720 — ⏳ Em aberto
- **Onde:** faixa central da Arena da Floresta, durante a seleção de alvo.
- **Como reproduzir:** abra um duelo na janela padrão de 405 × 720, selecione um guerreiro Azul e depois um peão Vermelho. Leia a ordem do ataque, o dano e o revide na faixa amarela.
- **Resultado observado:** o texto cabe na faixa, mas fica difícil de ler. A fonte da prévia em `battlefield.gd` (`_draw_queue`) acompanha a escala do tabuleiro e fica em torno de 8 px na captura. A faixa de rodada e turno usa escala semelhante.
- **Gravidade:** média. A prévia informa quem golpeia primeiro e quanto dano cada lado recebe.

### B6. Tocar num campeão protegido mantém a prévia do alvo anterior — ⏳ Em aberto
- **Como reproduzir:** no primeiro turno, selecione um guerreiro Azul, toque uma vez num peão Vermelho para abrir a prévia e, sem confirmar, toque no campeão Vermelho ainda protegido pelos guerreiros.
- **Resultado observado:** o registro diz “Esse alvo está protegido”, mas a faixa mantém o confronto com o peão e o painel continua pedindo “Toque de novo em P para confirmar o ataque”. O fluxo em `game.gd` (`_on_unit_pressed`) retorna sem limpar `preview_target`.
- **Resultado esperado:** ao tocar num alvo protegido, limpar a prévia anterior e indicar a proteção, mantendo o guerreiro selecionado para escolher outro alvo.
- **Gravidade:** baixa. O campeão continua protegido, mas o alvo que permanece armado para confirmação pode passar despercebido.

---

## Problemas de design e equilíbrio

### D1. As runas elementais quase nunca ativam
- **Números:** cerca de 876 runas elementais equipadas em 90 duelos e só 24 ativações, uma a cada 36 runas.

| Elemento | Ativações em 90 duelos |
|---|---|
| Veneno | 6 |
| Fogo | 5 |
| Vento | 5 |
| Raio | 2 |
| Luz | 2 |
| Trevas | 2 |
| Gelo | 1 |
| Terra | 1 |

- **Causa:** os stacks contam no alvo e exigem de 3 a 5 golpes no mesmo alvo, todos vindos de guerreiros com aquele mesmo elemento. Antes disso o alvo morre (peões têm 8 de vida) ou renasce na Forja, que zera os stacks (`Unit.revive()`). A IA também não concentra ataques num alvo só.
- **Efeito:** um dos sistemas centrais do documento de design praticamente não aparece na partida.
- **Ideias:** limites menores (2 ou 3), 2 stacks por golpe, ou um efeito pequeno a cada golpe somado ao efeito grande no limite.

### D2. Os baús decidem o duelo
- **Números:**
  - O lado que não usa runas nem baús perdeu 84 de 90 duelos.
  - Cada duelo abre cerca de 29 baús: 19 de Ouro e 10 de Diamante.
  - Nas escolhas de power-up, ATK saiu em 58% das vezes, Vida em 26%, DEF em 8% e SPD em 8%.
- **Causa:** os baús não têm limite nem custo crescente, e os bônus são permanentes. Quem abate mais ganha mais ouro e diamantes, fica mais forte e abate ainda mais.
- **Ideias:** custo que aumenta a cada baú aberto, limite de baús por turno, ou tornar DEF e SPD mais atraentes.

### D3. Ares está forte demais
- **Números:** vitórias por partida jogada.

| Campeão | Vitórias |
|---|---|
| Ares | 67% |
| Merlin | 43% |
| Fênix | 40% |

- **Causa:** o "+2 ATK em todos os guerreiros" de Fúria da Guerra é permanente e se acumula a cada uso (a cada 4 turnos).
- **Ligação com o roadmap:** é o item "decidir quais efeitos são permanentes e quais duram X rodadas".

### D4. A evolução por slots quase não pesa
- **Números:** o nível 4 apareceu em 71 de 90 duelos, mas só entra 1 runa por rodada. Quase toda runa foi equipada assim que saiu do saquinho; ao longo dos 90 duelos, só 5 vezes uma runa ficou na mão esperando slot no fim de uma rodada.
- **Efeito:** faltar slot nunca é o problema, então subir de nível não muda a estratégia.

### D5. Os peões pesam pouco no combate
- **Números:**
  - Causam 12% do dano total.
  - Finalizaram o campeão em 2 de 90 duelos.
- **O que acontece:**
  - Na rodada 1, os guerreiros dos dois lados gastam todas as ações matando peões.
  - Como o ouro vai para quem derrota o peão, invocar 2 peões por rodada alimenta principalmente o adversário.
- **Ligação com o roadmap:** é o item "revisar o ritmo de invocação de peões".

### D6. Quem joga primeiro ainda tem vantagem
- **Números:** o time Azul, que sempre começa, venceu 51 de 90 duelos (57%). Na versão anterior, quando o campeão ainda atacava e não havia Forja, eram 81%.
- **Ideias:** dar algo a quem joga em segundo (uma puxada de runa extra ou ouro inicial) ou sortear quem começa.

### D7. O SPD pesa menos do que deveria nas escolhas
- **Números:** o defensor golpeou primeiro em só 11% dos confrontos. A IA evita atacar unidades mais rápidas, e SPD foi escolhido em só 8% dos power-ups.
- **Observação:** a faixa de SPD dos guerreiros (2 a 9) cria diferenças grandes por sorte, e isso já está no roadmap. Vale rever junto como tornar o SPD atraente nos baús.

---

## O que foi verificado e está funcionando

- Ordem do confronto por SPD, com empate favorecendo quem ataca.
- Contra-ataque (revide ×1,5), Penetração (metade da DEF), Proteção (bloqueia o 1º golpe e volta no turno do dono), Vampirismo e Regeneração.
- Os 8 elementos ativando no limite certo:
  - Fogo, Terra, Vento e Trevas aplicam o efeito descrito.
  - Raio também atinge os vizinhos.
  - Veneno tira 2 de vida por 3 turnos.
  - Gelo congela: a unidade perde a vez, não revida e o acúmulo zera depois.
- Guarda do campeão (exposto com 3 guerreiros ou menos).
- Forja: o guerreiro volta depois de 2 turnos, com vida cheia e as runas; na 2ª morte, espera 3 turnos.
- Saquinho: no máximo 3 puxadas guardadas e 4 runas na mão.
- Baús: 3 opções, não abre outro com escolha pendente e o custo é descontado.
- Limite de 8 peões.
- Duração dos duelos: de 5 a 19 rodadas, com mediana de 8, e nenhum duelo travado.
