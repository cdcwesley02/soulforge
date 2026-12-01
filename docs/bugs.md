# bugs.md — Soul Forge

Problemas encontrados na rodada de testes de 30/11/2026.

## Status

| Item | Descrição | Status |
|---|---|---|
| B1 | Botão da habilidade cobre a prévia do confronto | ✅ Corrigido (30/11/2026) |
| B2 | Textos das unidades pequenos demais para celular | ✅ Corrigido (30/11/2026) |
| B3 | Registro não diz o time de cada unidade | ✅ Corrigido (30/11/2026) |
| B4 | ATK e SPD dos campeões aparecem, mas não têm efeito | ✅ Corrigido (30/11/2026) |
| B5 | Texto da prévia do confronto muito pequeno em 405 × 720 | ✅ Corrigido |
| B6 | Tocar num campeão protegido mantém a prévia do alvo anterior | ✅ Corrigido |
| B7 | Vida cortada nas unidades depois da escala ×10 | ✅ Corrigido (30/11/2026) |
| B8 | Caixa da prévia gigante no primeiro quadro (tela cheia) | ✅ Corrigido (30/11/2026) |
| B9 | Rótulos de guerreiros vizinhos se encostam ("BER3 · 3BER4 · 3") | ✅ Corrigido (01/12/2026) |
| B10 | "IA jogando..." fica no topo depois do fim do duelo | ✅ Corrigido (01/12/2026) |
| B11 | A prévia quebra a linha entre a unidade e o time ("Fênix" / "Azul") | ✅ Corrigido (01/12/2026) |
| B12 | Avisos flutuantes da mesma unidade nascem um em cima do outro | ✅ Corrigido (01/12/2026) |
| B13 | Aviso da Prece mostra sempre "+30", mesmo curando menos | ✅ Corrigido (01/12/2026) |
| B14 | Prévia elemental anunciava reações e revides que não aconteciam | ✅ Corrigido (01/12/2026) |
| B15 | Cinco imagens obrigatórias ausentes em uma cópia limpa do Git | ✅ Corrigido (01/12/2026) |
| B16 | Prévia do contra-ataque extra diverge do confronto real | ✅ Corrigido (01/12/2026) |
| B17 | IA deixa passar vitória imediata por reação elemental | ✅ Corrigido (01/12/2026) |
| B18 | Painel de baús ou runas permite confirmar combate com a prévia escondida | ✅ Corrigido (01/12/2026) |
| B19 | Abate por Veneno perde o crédito de XP do guerreiro | ✅ Corrigido (01/12/2026) |
| B20 | Simulação atribui ao crítico abates já garantidos pela reação | ✅ Corrigido (01/12/2026) |
| B21 | Vida de peão fica abaixo do mínimo de 14 px reais | ✅ Corrigido (01/12/2026) |
| B22 | Jogar novamente pula o draft | ✅ Corrigido (01/12/2026) |
| B23 | Fênix, Regeneração e Vampirismo anunciam mais cura do que aplicam | ✅ Corrigido (01/12/2026) |
| B24 | Runa Contra-ataque multiplica ATK antes da DEF | ✅ Corrigido (01/12/2026) |
| B25 | Vampirismo inclui o dano excedente ao finalizar um alvo | ✅ Corrigido (01/12/2026) |
| B26 | O arrasto e a aplicação direta de baú usam regras diferentes para peões | ✅ Corrigido (01/12/2026) |
| B27 | Prévia longa ultrapassava a faixa central | ✅ Corrigido (01/12/2026) |

Os bugs corrigidos têm cobertura na suíte de regressão. Para rodar todos, veja [REGRESSAO.md](REGRESSAO.md).
| D1 | Runas elementais quase nunca ativam | Ajuste implementado |
| D2 | Baús decidem o duelo | Ajuste implementado |
| D3 | Ares forte demais | Ajuste implementado |
| D4 | Evolução por slots quase não pesa | Ajuste implementado |
| D5 | Peões pesam pouco no combate | Ajuste implementado |
| D6 | Vantagem de quem joga primeiro | Ajuste implementado |
| D7 | SPD pesa pouco nas escolhas | Ajuste implementado |

## Teste no celular

- O jogador relatou ter concluído um duelo no celular sem encontrar problemas.

## Verificação da arena com anéis separados

- Conferidos na janela de 405 × 720 o fundo da Arena da Floresta, os anéis dos dois times e a seleção de guerreiro e peão. O duelo de teste terminou na rodada 7.

## Validação de Terra, Vento e Trevas

- Os testes dirigidos confirmaram que as três reduções podem coexistir e duram até o fim do próximo turno da unidade atingida. Reaplicar um elemento renova o prazo sem aumentar a redução.
- A ordem dos golpes e o dano consideram as penalidades ativas. A Forja limpa as penalidades e preserva os bônus permanentes e as runas equipadas.
- As 12 verificações dirigidas passaram. Os 45 duelos entre IAs terminaram em 4 a 13 rodadas, sem erro de GDScript.

## Verificação dos indicadores de runas

- Na janela de 405 × 720, guerreiros de nível 1 a 4 exibiram um losango por slot. Os slots ocupados usaram as cores das runas e seguiram a ordem dos nomes no painel do guerreiro.

## Ajustes de equilíbrio

| Item | Regra após os ajustes de 30/11/2026 |
|---|---|
| D1 | Elementos ativam com 2 acúmulos, com exceção do Gelo, que exige 3. A IA dá preferência a golpes que avançam ou completam o acúmulo. |
| D2 | Um baú por turno próprio. O de Diamante custa 2 diamantes e tem 70% de chance de bônus Incomum, 25% Raro, 4% Épico e 1% Lendário. |
| D3 | A Fúria de Ares dá +2 ATK aos guerreiros até o fim do turno. O bônus entra na prévia e no dano real. |
| D4 | Duas puxadas de runa por turno próprio, com o mesmo limite de três puxadas guardadas e quatro runas na mão. |
| D5 | Peões têm 5 ATK e chegam dois a cada duas rodadas, a partir da terceira. |
| D6 | O segundo time começa com 3 de ouro, 2 diamantes e 1 puxada de runa a mais. Seus guerreiros vivos recuperam até 4 PV no primeiro turno. |
| D7 | SPD inicial dos guerreiros vai de 4 a 7. A IA dá mais valor a bônus de SPD que mudariam a ordem de golpes. |

### Validação dos ajustes

Foram comparados 90 duelos IA contra IA antes e 90 depois, com as mesmas sementes e dez partidas por combinação ordenada de campeões.

| Medida | Antes | Depois |
|---|---:|---:|
| Ativações elementais | 12 | 1.119 |
| Baús abertos por duelo | 29,1 | 14,3 |
| Vitórias por lado que usou Ares | 44/60 | 30/60 |
| Runas equipadas | 1.427 | 2.277 |
| Participação dos peões no dano direto | 11,5% | 17,9% |
| Vitórias do primeiro time | 62/90 (69%) | 53/90 (59%) |
| Bônus de SPD escolhidos pela IA | 7,9% | 42,1% |

Após o ajuste, 1.209 runas ocuparam o segundo slot ou um slot posterior. Os 90 duelos terminaram em 4 a 16 rodadas. O primeiro time venceu 30/45 em um conjunto de sementes e 23/45 no outro, com vantagem no total.

Os testes dirigidos passaram nas 22 verificações. Na janela do Godot em 405 × 720, a prévia foi limpa ao tocar no campeão protegido e o ataque exigiu nova confirmação. Os cliques foram enviados pelo roteiro, e a posição do tabuleiro permaneceu estável entre a seleção e a prévia. A validação em aparelho Android continua pendente.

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

Nenhum arquivo do jogo foi alterado durante aquela rodada de testes. Os bugs B1 a B4 foram corrigidos depois, na mesma data. Os números originais de D1 a D7 abaixo descrevem as regras anteriores aos ajustes.

---

## Bugs de interface

### B1. O botão da habilidade cobre a prévia do confronto — ✅ Corrigido
- **Onde:** tela de duelo, faixa do meio do tabuleiro.
- **O que acontece:** o botão da habilidade do campeão (ex.: "Fúria da Guerra (2)") fica por cima do tabuleiro, do lado direito, e corta o texto da prévia. Aparece "G1 (SPD 5) golpeia primeiro: −5 em P · revide" e o resto some atrás do botão.
- **Como reproduzir no Godot:** F5 → Jogar contra IA → escolha um campeão → toque num guerreiro seu → toque num inimigo. O texto da prévia aparece cortado à direita.
- **Gravidade:** alta. A prévia é a principal informação para decidir o ataque.
- **Correção:** o botão saiu de cima do tabuleiro e foi para a fileira de baixo, ao lado de "Runas e Baús" e "Encerrar turno" (`game.gd`, `_build_ui`). A prévia agora aparece inteira, em até duas linhas.
- **Hoje:** a tela em tela cheia trocou os botões por círculos sobre o tabuleiro. A prévia fica na faixa do meio do campo, e o círculo da habilidade fica na lateral direita, fora dela.
- **Teste de regressão:** `tests/regression_b01.gd`. Em 4 formatos de tela, nenhum círculo pode cobrir a prévia, o painel de escolhas ou uma posição de unidade. Em 30/11/2026 o teste encontrou o B8.

### B2. Os textos dentro das unidades ficam pequenos demais para celular — ✅ Corrigido
- **Onde:** tabuleiro Arena da Floresta.
- **O que acontece:** os rótulos das unidades ("G1", "P", nível) e os números de vida dentro dos círculos ficam muito pequenos. Na janela de teste (405×720) já ficam difíceis de ler, e num celular real devem ficar ainda piores.
- **Como reproduzir no Godot:** F5 → inicie um duelo e veja os círculos das unidades.
- **Gravidade:** média.
- **Correção:** o nome passou de 21 para 28 e a vida de 18 para 24 (em unidades da arte; o campeão foi de 27/22 para 34/28), com tamanho mínimo de 14 px na tela (`MIN_UNIT_FONT` em `battlefield.gd`). A barra de vida foi para a borda de baixo da unidade, para não riscar o número de vida.
- **Teste de regressão:** `tests/regression_b02.gd`. Os textos das unidades não podem ficar abaixo de 14 px em nenhuma escala do tabuleiro.

### B3. O registro de eventos não diz de qual time é cada unidade — ✅ Corrigido
- **Onde:** registro na parte de baixo da tela (e o log interno).
- **O que acontece:** as linhas aparecem como "G4 enfrenta G4 — G4 é mais rápido e golpeia primeiro", sem dizer qual é o Azul e qual é o Vermelho.
- **Como reproduzir no Godot:** jogue um turno e leia o registro quando um guerreiro enfrentar o guerreiro do mesmo número do outro lado.
- **Gravidade:** baixa.
- **Correção:** nova função `who()` em `game.gd`. O registro e a prévia do confronto mostram o time: "G2 Azul enfrenta P Vermelho".
- **Regressão em 30/11/2026:** ao enxugar os textos da tela cheia, a prévia voltou a usar `short_label()` e mostrava "G4 golpeia 1º: −20 em G4". O teste pegou o problema, e a prévia voltou a usar `who()`.
- **Teste de regressão:** `tests/regression_b03.gd`. Confere `who()`, a prévia e o registro de um confronto entre "G4 Azul" e "G4 Vermelho".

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
- **Hoje:** com a tela cheia, os power-ups são arrastados até a unidade. `can_drop_on()` usa `powerup_useful()`, então ATK e SPD não podem ser soltos no campeão.
- **Teste de regressão:** `tests/regression_b04.gd`. Cobre `powerup_useful`, o arrasto (`can_drop_on`/`drop_on`), `choose_powerup` (o caminho da IA) e a linha "PV … DEF …" da escolha de campeão.

### B5. Texto da prévia do confronto muito pequeno em 405 × 720 — ✅ Corrigido
- **Onde:** faixa central da Arena da Floresta, durante a seleção de alvo.
- **Como reproduzir:** abra um duelo na janela padrão de 405 × 720, selecione um guerreiro Azul e depois um peão Vermelho. Leia a ordem do ataque, o dano e o revide na faixa amarela.
- **Resultado observado:** o texto cabe na faixa, mas fica difícil de ler. A fonte da prévia em `battlefield.gd` (`_draw_queue`) acompanha a escala do tabuleiro e fica em torno de 8 px na captura. A faixa de rodada e turno usa escala semelhante.
- **Gravidade:** média. A prévia informa quem golpeia primeiro e quanto dano cada lado recebe.
- **Correção:** a prévia e o indicador de turno aparecem no painel abaixo do tabuleiro. A fonte da prévia passou para 25 unidades do layout, cerca de 14 px na janela padrão.
- **Regressão em 30/11/2026:** a tela cheia criou a caixa da prévia com fonte 21 e o aviso rápido com 22, o que dá cerca de 12 px reais. O teste pegou o problema, e as duas fontes voltaram para 25.
- **Teste de regressão:** `tests/regression_b05.gd`. Mede o tamanho real (fonte × escala da janela) da prévia e do aviso rápido em 405 × 720.

### B6. Tocar num campeão protegido mantém a prévia do alvo anterior — ✅ Corrigido
- **Como reproduzir:** no primeiro turno, selecione um guerreiro Azul, toque uma vez num peão Vermelho para abrir a prévia e, sem confirmar, toque no campeão Vermelho ainda protegido pelos guerreiros.
- **Resultado observado:** o registro diz “Esse alvo está protegido”, mas a faixa mantém o confronto com o peão e o painel continua pedindo “Toque de novo em P para confirmar o ataque”. O fluxo em `game.gd` (`_on_unit_pressed`) retorna sem limpar `preview_target`.
- **Resultado esperado:** ao tocar num alvo protegido, limpar a prévia anterior e indicar a proteção, mantendo o guerreiro selecionado para escolher outro alvo.
- **Gravidade:** baixa. O campeão continua protegido, mas o alvo que permanece armado para confirmação pode passar despercebido.
- **Correção:** `_on_unit_pressed()` limpa a prévia ao tocar num alvo protegido. O guerreiro continua selecionado e o próximo alvo precisa de uma nova prévia antes da confirmação.

### B7. Vida cortada nas unidades depois da escala ×10 — ✅ Corrigido
- **Onde:** tabuleiro, texto de vida dentro dos guerreiros e peões.
- **Como reproduzir:** com `STAT_SCALE = 10`, inicie um duelo e veja os números de vida das unidades.
- **Resultado observado:** "80/" em vez de "80/80" e "160/16" em vez de "160/160". `_draw_text` em `battlefield.gd` limitava o texto à largura do círculo e cortava o que passava.
- **Gravidade:** média. A vida é a informação mais consultada no tabuleiro.
- **Correção:** `_fit_health()` escolhe o texto que cabe: "160/220" no tamanho normal, depois com fonte menor (até `MIN_UNIT_FONT`) e, se ainda não couber, só a vida atual ("160"), já que a barra mostra a proporção. `_draw_text` não corta mais o texto. Em 720 × 1280, guerreiros e peões mostram a vida atual e os campeões mostram "400/400".
- **Teste de regressão:** `tests/regression_b07.gd`. O texto tem que ser sempre inteiro e caber na unidade nas escalas reais de tela cheia, inclusive com vida 9870/9990 e as marcas de gelo e veneno.

### B8. A caixa da prévia ficava gigante no primeiro quadro — ✅ Corrigido
- **Onde:** caixa da prévia do confronto na faixa do meio (tela cheia).
- **Como foi encontrado:** pelo teste de regressão do B1, em 30/11/2026. A caixa media 580 × 1927 px e passava por cima dos círculos.
- **Causa:** o texto da prévia tem quebra de linha automática. Antes de receber uma largura, o Label quebra letra por letra, e `get_combined_minimum_size()` devolve uma altura enorme. Nas capturas de janela isso não aparecia porque a tela se ajeitava alguns quadros depois, mas podia piscar.
- **Correção:** `_layout_middle()` em `game.gd` fixa a largura do texto (`custom_minimum_size.x`) antes de medir a altura da caixa.
- **Teste de regressão:** `tests/regression_b01.gd`, que confere a prévia logo depois de abrir.

---

### Caça de bugs de 01/12/2026 (B9–B13)
Foram 60 duelos IA contra IA com draft em `tests/hunt_bugs.gd`, 420 rodadas no total. O caçador confere a cada quadro:
- vida, posições, Forja, runas, stacks, recargas, moedas e a ordem dos turnos;
- em 550 confrontos, se a prévia bate com o dano real;
- o layout do tabuleiro.

Depois, 3 duelos foram assistidos com captura de tela. As regras do sistema não tiveram nenhuma falha. Os bugs encontrados foram visuais:

- **B9.** Com o nível no rótulo ("BER3 · 3"), guerreiros vizinhos tinham os rótulos encostados.
  - **Correção:** o rótulo mostra só a sigla e a posição (`Battlefield.unit_title`). O nível continua visível pelos losangos de runa.
- **B10.** Quando o duelo acabava no turno da IA, `busy` ficava ligado e o topo da tela de fim dizia "IA jogando...".
  - **Correção:** `_game_over()` desliga `busy` e o topo mostra "fim do duelo".
- **B11.** A quebra de linha da prévia separava "Fênix" de "Azul".
  - **Correção:** `who()` une a unidade e o time com espaço não separável.
- **B12.** Vários avisos na mesma unidade nasciam no mesmo ponto.
  - **Correção:** cada aviso novo nasce 28 px (da arte) acima dos que ainda estão na unidade.
  - **Limitação:** um aviso antigo que já subiu ainda pode cruzar um novo.
- **B13.** A Prece mostrava "+30" mesmo curando menos.
  - **Correção:** o aviso mostra a cura real.

Observação de ritmo, não é bug: um duelo terminou na rodada 3. Com 3 guerreiros na Forja, o campeão ficou exposto cedo.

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
- **01/12/2026, com classes e draft:** quem joga primeiro agora sai do cara ou coroa do draft (quem escolhe primeiro joga em segundo), e o bônus de segundo time segue igual. Em 500 duelos IA contra IA (`tests/sim_draft.gd`), quem jogou primeiro venceu 51,8%, sem empates. Num segundo lote de 500, com um lado sorteando as classes, foram 54,0%. Nenhum número precisou de ajuste.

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

## Regressão automatizada

- B6 tem um teste em [tests/regression_b06.gd](../tests/regression_b06.gd). Ele passa no Godot 4.7.2 e verifica que tocar no campeão protegido limpa o alvo anterior, preserva o guerreiro selecionado e exige uma nova confirmação. Veja o [comando e as coberturas pendentes](REGRESSAO.md).

## Auditoria de 01/12/2026

### B14. A prévia elemental anuncia reações e revides que não acontecem

- **Status:** corrigido. A prévia do jogador executa os golpes em cópias das unidades, inclusive a resolução de reações, para obter dano, derrotas e revides. A estimativa de golpes diretos usada pela IA continua como antes.
- **Impacto:** o jogador confirma ataques com informação errada sobre a reação e o dano que receberá.
- **Reprodução no Godot:** com o atacante mais rápido, equipe Fogo e deixe dois stacks de Fogo no alvo. A prévia anuncia Inferno com Proteção ativa ou com PV abaixo do dano direto. Em ambos os casos, o ataque gera zero explosões. Em outro confronto, use Gelo com dois stacks de Gelo e um defensor que sobreviva ao primeiro golpe. A prévia anuncia revide, mas Prisão de Gelo o impede. Os três cenários foram reproduzidos no Godot 4.7.2.
- **Causa:** `band_lines()` verifica se o atacante terá a vez de golpear e chama `predict_reaction()` sem considerar bloqueio ou morte pelo dano direto. `preview()` calcula o revide antes dos efeitos de reação. O caçador de bugs exclui confrontos elementais da comparação com a prévia.
- **Regressão:** [regression_b14.gd](../tests/regression_b14.gd) compara prévia e execução em sete cenários, incluindo bloqueio, golpe letal, reação letal, congelamento, reação neutra para o revide, redução de ATK e reação do defensor mais rápido. Também verifica se a prévia mantém o estado do duelo. Falhou com o código original e passou com a correção, junto com os outros 18 testes. O caçador também completou 30 duelos IA contra IA (198 rodadas e 279 confrontos elegíveis ao comparador), sem ocorrências nas verificações instrumentadas.

### Resultado das simulações

Estado auditado: `27efb4f`, Godot 4.7.2 headless no Windows. O Godot emitiu um aviso de acesso ao repositório de certificados do Windows. As execuções locais terminaram com código 0 e a suíte imprimiu as 18 confirmações.

- **Suíte:** 18/18 passaram, incluindo draft, primeiro turno, passivas e reações.
- **Caçador (semente 777):** 100 duelos, 597 rodadas e 870 confrontos elegíveis ao comparador de dano, sem ocorrências nas verificações instrumentadas; metade com classes selecionadas por IA, metade com classes sorteadas.
- **Telemetria (semente 2026):** 300 duelos de draft IA contra IA, de 3 a 14 rodadas, 300 com vencedor e com pelo menos uma reação. Execução baseada em `tests/sim_draft.gd`, acumulando `game.reaction_stats` no fim de cada duelo.
- **Barra:** 3.873 reações (12,91 por duelo). Foram 2.020 pares comuns, 360 pares ★, 574 explosões puras e 919 Rupturas. Pares foram 61,5% do total. Os 46 resultados distintos apareceram. Houve 64 transformações (0,21 por duelo).
- **Cobertura dirigida:** as 729 sequências ordenadas de três stacks, após aplicar a transformação, produziram 46 resultados distintos, todos com três stacks na classificação.
- **Equilíbrio:** primeiro time 49,0% (147/300). Berserker 58,1% de vitória por escolha (limite discutido de 60%; amostra anterior 61,1%). Guardião 44,3%. Por escolha de campeão, Ares 58,1%, Fênix 43,9% e Merlin 46,0%. Essas taxas dependem dos drafts e companheiros selecionados pela IA.

A resolução de reações passou nas verificações executadas. O B14 foi identificado durante a auditoria e corrigido depois das simulações. A versão atual de draft, barra e arrasto precisa de reteste em aparelho.

## Auditoria de cobertura e balanceamento de 01/12/2026

- A suíte voltou a passar em 19 de 19 scripts. Os bugs B1–B14 estão mapeados a 13 scripts, com B8 coberto pelo teste do B1. Os outros seis scripts cobrem funcionalidades. O guia do cofre registra os 14 casos e as limitações de validação em aparelho.
- A amostra de 300 duelos com a barra de 3 stacks indica Berserker 58,1%, Guardião 44,3%, Assassino 48,4%, Mago 49,7% e Curandeiro 50,6% de vitória por escolha. A IA prioriza ATK + SPD para distribuir recursos, e a avaliação de confrontos estima dano direto e proximidade da explosão. Esses resultados dependem da composição, do campeão e das escolhas da IA.
- No teste dirigido em unidades de valor base, Berserker com ATK 9 aplicou 8 de dano a um peão de 8 PV. Com ATK 8, aplicou 7. Reduzir sua Fúria de +2 para +1 num cenário isolado preservou a vitória contra o Assassino iniciando de ambos os lados. O mesmo teste manteve vitória do Berserker contra o Guardião isolado. A comparação de Escudo vizinho mostrou 8 de dano por golpe do Berserker ao Mago isolado, 7 com +1 DEF e 6 com +2 DEF, sem Fúria ou outros bônus.
- Propostas para uma rodada de balanceamento: avaliar Fúria +1 separadamente de Escudo vizinho +2, com formações, posições, campeões, primeiros turnos e sementes pareados. Medir o contraponto do Guardião em formação, além do confronto isolado. As regras e os valores em produção seguem vigentes.

Os critérios para avaliar as propostas estão no [plano de balanceamento](specs/plano-de-balanceamento.md).

## Rodada experimental de balanceamento de 01/12/2026

Em 4.000 duelos, Fúria +1 teve efeito insuficiente na taxa de vitória do Berserker. Escudo +2 melhorou o Guardião e reduziu a taxa do Berserker, mas a vitória de quem começa ficou em 42,4%, abaixo da meta. A compensação do segundo time vira a próxima variável a isolar no D6. Veja [resultados e reprodução](specs/resultados-do-balanceamento.md).

## Validação da animação de confronto em 01/12/2026

A suíte passou em 20 de 20 testes após a mudança. O teste novo cobre a confirmação, o avanço do defensor mais rápido, o revide cancelado pelo Gelo, a vitória após a animação e o próximo turno da IA. O caçador completou 20 duelos e 199 confrontos elegíveis ao comparador, sem ocorrências nas verificações instrumentadas.

No editor, aperte F5, abra um duelo e selecione um guerreiro e um inimigo. O primeiro toque no alvo abre a prévia. Ao confirmar, observe a ida ao centro, o avanço de cada unidade na hora do golpe e o retorno dos sobreviventes. A conferência visual em aparelho segue pendente.

## Ajuste visual da arena em 01/12/2026

Slots vazios de stacks ficaram mais transparentes e os guerreiros passaram de 94 × 80 para 98 × 84 na escala da arte. Dois slots do Vermelho foram deslocados em 3 px para manter folga. A captura de 540 × 960 mostrou a barra com slots vazios e preenchidos. A suíte passou em 20 de 20 testes. O caçador concluiu 20 duelos com 199 confrontos elegíveis e nenhuma ocorrência.

A formação de guerreiros foi aberta em 30 px na horizontal, na escala da arte, para separar melhor os anéis. A suíte passou em 20 de 20. O caçador completou 10 duelos e verificou 107 confrontos elegíveis, sem ocorrências. Conferido em janela de 540 × 960.

Os campeões passaram de 152 × 124 para 168 × 136 na escala da arte. O teste B1 passou a medir os raios atuais e verificou os controles em quatro formatos de tela. A suíte passou em 20 de 20. A captura em janela foi feita a 540 × 960.

A formação dos guerreiros foi aberta em mais 20 px na horizontal na escala da arte. A captura em janela de 540 × 960 confirmou a separação visual. Passaram as 20 regressões, incluindo a geometria dos controles em quatro formatos de tela.

## Animação de recompensas em 01/12/2026

A moeda e o diamante caem na posição da derrota, quicam, exibem o valor e somem automaticamente. O teste dirigido cobre a derrota direta de um peão e a derrota elemental de um guerreiro. Conferidos moeda e diamante juntos em janela de 540 × 960.

## Visual dos ataques de peões em 01/12/2026

O peão vai até a frente do alvo no fim do turno e volta ao slot após o impacto. O teste aciona o botão de fim de turno e cobre peão, guerreiro sem peões do outro lado e campeão exposto. O alvo fica na própria posição e o golpe continua sem revide.

Passaram as 22 regressões e os 10 duelos instrumentados, com 107 confrontos elegíveis ao comparador e nenhuma ocorrência.

## Validação da runa Impacto Crítico em 01/12/2026

A suíte passou em 23 de 23 testes. O ensaio registrou 314 críticos em 2.000 golpes com a runa, ou 15,7%. Foram concluídos 30 duelos instrumentados, com 305 confrontos elegíveis ao comparador e nenhuma ocorrência. O comparador de dano direto passou a aceitar cada resultado crítico previsto. A prévia com crítico nos dois lados e reações elementais coube na faixa do meio em quatro formatos de janela.

## Crítico base por classe em 01/12/2026

Os 23 testes passaram e os 30 duelos instrumentados terminaram sem ocorrências nas verificações. O Guardião registrou 111 críticos em 2.000 golpes com chance base de 5% e 399 em 2.000 com a runa e chance de 20%. O draft e a seleção no duelo mostram os percentuais. Os valores por classe são provisórios para observar o efeito no balanceamento.

## Comportamento da IA com o crítico em 01/12/2026

Comparação pareada em [sim_critical.gd](../tests/sim_critical.gd), com 1.500 cenários. Cada cenário teve os mesmos drafts, campeões e sementes, jogado com e sem crítico. Sem crítico, a chance base é 0 e a runa Impacto Crítico sai do saquinho. Os 3.000 duelos terminaram com vencedor, e o caçador completou 30 duelos sem ocorrências.

- **Frequência real:** Assassino 10,9%, Berserker 6,1%, Guardião 5,7%, Curandeiro 5,3% e Mago 5,0% dos golpes. A diferença para a chance base vem da runa. Foram 4,9 críticos por duelo, 81% no ataque e 19% no revide. Peões e campeões não dão crítico.
- **Peso no duelo:** o crítico acrescentou 48 de dano efetivo por duelo. Em média, 0,78 abate por duelo só aconteceu por causa do crítico: 672 peões, 423 guerreiros e 79 campeões. Em cerca de 5% dos duelos, um crítico derrubou o campeão.
- **Equilíbrio:** as taxas por classe mudaram no máximo 1,5 ponto percentual entre os dois braços.
  - Com e sem crítico: Assassino 47,9% / 47,2%, Berserker 59,4% / 60,8%, Curandeiro 51,0% / 52,5%, Guardião 45,3% / 44,3% e Mago 48,0% / 47,9%.
  - Quem começa: 47,3% / 45,6%.
  - Duração: 5,93 / 5,90 rodadas.
- **Decisões de combate da IA:** ela pontua cada ataque pela média dos resultados com e sem crítico. Em 4,8% das 81.571 decisões, o crítico mudou o ataque escolhido. Em 11,4% delas, a IA escolheu um ataque que só abateria o alvo com crítico, e 19,7% desses alvos caíram por algum efeito.
- **Runas da IA:** a IA escolheu a Impacto Crítico em 27,2% das vezes em que ela foi oferecida.
  - A escolha é sorteada, sem valorizar o crítico.
  - Ela foi mais para o Assassino (643) e o Berserker (479), porque a IA equipa primeiro os guerreiros com maior ATK + SPD. O Mago recebeu 76.
- **Leitura:** nos valores atuais, o crítico muda pouco o equilíbrio e adiciona variação pontual. O vencedor mudou em 38% dos cenários pareados, mas isso mede a sensibilidade ao sorteio, não o efeito do crítico, porque desligá-lo altera a sequência de números aleatórios do duelo.

## Contra-ataque extra em 01/12/2026

Implementada a opção B da chance de contra-ataque. O revide continua garantido e, depois da troca, o defensor guerreiro que sobreviveu tem chance de golpear de novo. A chance por classe é Guardião 15%, Berserker 10%, Curandeiro 10%, Assassino 5% e Mago 5%. A runa Contra-ataque soma +15 p.p. A prévia mostra a chance e o dano, e a IA inclui o golpe extra na média dos resultados.

O teste [regression_counter.gd](../tests/regression_counter.gd) cobre a regra. Os testes do B14 e do Impacto Crítico passaram a zerar o contra-ataque extra, para isolar o mecanismo que cada um verifica. A suíte passou em 24 de 24. O caçador completou 30 duelos e conferiu 343 confrontos, sem ocorrências.

Foi feita uma comparação pareada com `sim_critical.gd -- 500 <semente> contra`, em 1.500 cenários jogados com e sem contra-ataque extra, ambos com crítico. Os 3.000 duelos terminaram com vencedor.

- **Frequência:** 1,32 contra-ataque extra por duelo, em 5,2% dos confrontos contra guerreiros. Por classe defensora: Guardião 967, Curandeiro 554, Mago 293, Berserker 90 e Assassino 78. O golpe extra derrubou o atacante em 0,06 duelo por partida.
- **Equilíbrio, com e sem:**
  - Guardião 46,0% / 44,4%, Berserker 58,8% / 60,1%, Curandeiro 52,3% / 52,1%, Assassino 47,7% / 47,8% e Mago 47,5% / 47,9%.
  - Quem começa: 44,3% / 46,2%.
  - Duração: 5,80 / 5,89 rodadas.
- **IA:** passou a atacar guerreiros 3% menos (25,2 contra 26,0 ataques por duelo), porque evita defensores com mais chance de contra-ataque.
- **Leitura:** o contra-ataque extra reforça a identidade defensiva do Guardião e puxa levemente o Berserker para baixo. Quem começa ficou em 44,3%, perto do piso de 45%, e deve ser acompanhado junto com a compensação do segundo time.

## Revisão geral do código em 01/12/2026

Versão `16766f3`, Godot 4.7.2 no Windows, sem janela. Os 24 scripts de regressão terminaram com sua mensagem de sucesso. O caçador concluiu 20 duelos, 123 rodadas e 190 confrontos elegíveis ao comparador, sem ocorrências. O comparador exclui runas elementais e Vampirismo. Os casos abaixo descrevem a versão anterior às correções B15–B27. Vieram da inspeção do código e de cenários dirigidos adicionais. A medição de tela usa a escala da janela. O teste em aparelho físico continua pendente.

### Entrega e combate

- **B15 · Alta.** Uma cópia extraída com `git archive 16766f3`, importada no Godot, falhou ao abrir `scenes/game.tscn`. O motor apontou cinco PNGs ausentes e falha de compilação de `game.gd`. O fundo e os quatro anéis são obrigatórios nos `preload` de `scripts/battlefield.gd:7`. A regra `/assets/` em `.gitignore:4` cobre todos eles e o Git não rastreia nenhum arquivo nessa pasta.
- **B16 · Alta.** A prévia do golpe extra divergiu em quatro cenários. Os ensaios fixaram o sorteio do extra em 100% para observar o ramo, exceto no caso do Gelo, que usou a chance natural do Guardião.
  - **Fogo.** Com a barra inicialmente vazia, um Mago com Fogo deixou dois stacks no primeiro golpe e detonou Inferno no extra. O resultado previsto somava 20 de dano e nenhuma reação. O confronto retirou 110 PV. A escolha da simulação em `game.gd:274` só consulta a primeira aplicação de cada lado sobre a barra inicial.
  - **Proteção.** Entre dois Guardiões, o primeiro revide consumiu o escudo do atacante. O extra causou 10, embora a prévia lhe atribuísse zero. O cálculo direto em `game.gd:419` consulta o escudo original. O cálculo da chance crítica do extra também consulta esse estado.
  - **Gelo.** Um Guardião com Gelo completou a barra de um defensor com dois stacks. A tela mostrou “sem revide” e “Contra-ataque extra (15%) −0” no mesmo confronto. A execução congelou o defensor e impediu ambos os golpes. A enumeração em `game.gd:299` usa o estado anterior ao congelamento.
  - **Vampirismo.** Com dois Guardiões, atacante com Vampirismo e vida cheia, o resultado numérico da prévia somou 30 de dano recebido. Foram dois golpes de 10. Em `game.gd:372` a diferença de vida já inclui o extra, que volta a ser somado em `game.gd:384`.
- **B17 · Alta.** Um Mago com Fogo podia atacar Ares exposto, com 80 PV e um stack de Fogo, ou um Curandeiro com 30 PV. A IA escolheu o Curandeiro. Executar o ataque em Ares venceu o duelo no mesmo golpe. A avaliação em `game.gd:1203` usa dano direto e acrescenta um bônus pela proximidade da explosão. O abate por reação fica fora do bônus de vitória.
- **B18 · Média.** Com os baús abertos, selecionar um guerreiro e tocar duas vezes no mesmo inimigo executou o ataque. O alvo ficou confirmado enquanto a prévia estava invisível. `_update_info_box` esconde a prévia com o painel aberto, mas `_on_unit_pressed` continua aceitando o toque de confirmação.
- **B19 · Média.** Um Guardião com Veneno completou a barra de um guerreiro com 30 PV. O alvo sobreviveu ao golpe e morreu no início do turno. O time ganhou um diamante e o Guardião vivo recebeu zero dos três XP previstos por abate. O estado de Veneno guarda duração e dano. Ao processar a morte em `game.gd:809`, o jogo passa `null` no lugar do autor.

### Medição e interface

- **B20 · Média.** No simulador, um Guardião com Fogo atingiu outro com 50 PV e dois stacks de Fogo. Tanto o golpe normal quanto o crítico mataram por Inferno. O contador atribuiu um abate exclusivo ao crítico. `tests/crit_duel.gd:73` compara o dano direto normal à vida anterior e consulta a morte após as reações. A estimativa histórica de 0,78 abate decidido por crítico por duelo precisa de nova medição.
- **B21 · Média.** Em 405 × 720, a vida de um peão inicial usou fonte 16 no espaço lógico. O fator de tela 0,5625 resultou em **9 px reais**, abaixo do mínimo de 14. `tests/regression_b02.gd` mede o valor lógico devolvido por `_fit_health`. A regressão B5 já usa a conversão para pixels reais na prévia.
- **B22 · Fluxo a confirmar.** Acionar o botão “Jogar novamente” da tela de resultado carregou diretamente `scenes/game.tscn`, preservando as classes, os campeões e o primeiro time em `GameConfig`. O botão chama `reload_current_scene()` em `game.gd:1607`. O GDD prevê draft antes de cada duelo. Confirmar se o botão deve iniciar novo draft ou oferecer uma revanche com as mesmas equipes.
- **B23 · Baixa.** Fênix mostrou “+60” sobre um Guardião que permaneceu em 240/240 PV. Regeneração e Vampirismo também exibem a cura calculada antes do limite de vida. Em `game.gd:729`, `:801` e `:527`, o aviso usa o valor nominal. A Prece já mostra a variação real de PV.

### Divergências de regra a decidir

- **B24.** O GDD descreve a runa Contra-ataque como +50% de dano no revide. Em um confronto entre Guardiões, equipar a runa mudou o revide de 10 para 20. `game.gd:186` multiplica o ATK antes de subtrair a DEF e aplicar o piso de dano. Aplicar o bônus aos 10 de dano final produziria 15. A regressão do crítico pressupõe a fórmula atual.
- **B25.** Um Berserker com 50 PV e Vampirismo acertou um golpe de 70 em um Guardião com 2 PV. O Berserker terminou com 85 PV. `game.gd:525` usa metade do golpe calculado. Se “metade do dano causado” no GDD se referir à vida efetivamente removida, a cura desse golpe seria 1.
- **B26.** O baú instrui o jogador a arrastar o bônus até uma unidade sua. Dar +40 de vida a um peão aliado foi recusado por `can_drop_on` em `game.gd:1124` e aceito por `choose_powerup` no mesmo estado. O GDD diz “uma unidade”. É preciso definir os alvos para que instrução, gesto e regra concordem.

### Lacunas nas verificações automáticas

- O comando de regressão em `docs/REGRESSAO.md` verifica apenas o código de saída. Com `--quit-after`, o próprio guia reconhece que o motor pode sair com zero sem completar um teste. Nesta revisão foram conferidas também as mensagens finais.
- Em `tests/regression_counter.gd`, o cenário de peão cria o defensor antes de chamar `_duo()`, que reconstrói `game.units`. O confronto então recebe um peão fora do campo e o caso não confere o dano. A verificação isolada do percentual do peão continua válida.

## Correções B15–B27

Entrega de 01/12/2026. O índice do Git passou a incluir a arena e os quatro anéis com suas configurações de importação. Uma pasta nova, montada com os arquivos de projeto e sem cache do Godot, passou pelos testes de draft, entrada no duelo, nova partida, arrasto de baú e prévia longa.

**Combate e IA.** A prévia e a IA avaliam as mesmas alternativas. A simulação preserva os efeitos dos golpes anteriores ao calcular o extra. O Mago do B16 passou a anunciar Inferno e o dano correspondente. A IA do B17 passou a escolher a vitória imediata. O Veneno guarda a autoria do efeito ativo. Os avisos de cura usam a quantidade recuperada.

**Decisões confirmadas pelo Igor.** Jogar novamente abre um novo draft. Contra-ataque soma 50% ao dano após DEF e piso, antes do crítico. Vampirismo recupera metade dos PV retirados pelo golpe direto. Peões aliados podem receber os quatro bônus do baú. O GDD registra as regras.

**Interface.** Com runas ou baús abertos, os toques nas unidades ficam reservados à escolha de cartas. A fonte de vida usa a escala da janela. Nos anéis pequenos, os peões exibem a vida centralizada. Na conferência visual apareceu B27. A prévia ocupava 241 unidades lógicas em uma faixa de 225,4. Agora o painel ocupa até 225 e permite rolar o texto. A arena e a prévia foram conferidas na janela renderizada de 405 × 720.

**Validação no Godot 4.7.2.**

- Passaram 36 regressões GDScript e a verificação de recursos B15 no Git. Os testes B16–B26 também falharam pelos motivos esperados em uma cópia isolada de `16766f3`. B15 falhou antes de incluir as imagens no índice, e B27 falhou antes de limitar o painel. O [catálogo](REGRESSAO.md) contém os arquivos e comandos.
- O caçador ampliado conferiu 3.171 confrontos em 60 duelos completos e 350 rodadas, sem ocorrências. Um ensaio adicional de 2.500 confrontos sorteados verificou a soma das probabilidades, a preservação do tabuleiro ao consultar a prévia e os PV finais dos combatentes. Foram zero divergências.
- O simulador de crítico passou a comparar o resultado do golpe incluindo as reações. Em 50 cenários pareados, semente 202612019, todos os 100 duelos terminaram. No braço com crítico, 35 abates dependeram dele (24 peões, 10 guerreiros e um campeão), ou 0,70 por duelo nesta amostra. O valor histórico de 0,78 foi calculado com a atribuição anterior.
- O teste de baú exercitou o arrasto com eventos de entrada no viewport. Toque físico e execução em aparelho móvel seguem pendentes.
