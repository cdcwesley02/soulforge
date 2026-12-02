# Planilha de balanceamento

Versão de 02/12/2026, montada a partir de `scripts/game_data.gd` e das simulações registradas em [bugs.md](../bugs.md) e nos [resultados do balanceamento](resultados-do-balanceamento.md). Ela cumpre o item da Fase 2 do [roadmap](../ROADMAP.md). Serve de base para as próximas decisões de balanceamento.

**Escala.** As tabelas usam o valor base do GDD. No jogo, vida, ATK, DEF, SPD, dano e cura valem o base × 10 (`STAT_SCALE`). Os percentuais de crítico e de contra-ataque não mudam com a escala.

## 1. Metas

| Meta | Faixa | Estado atual |
| --- | --- | --- |
| Vitória por escolha de cada classe | Até 60% | Cumprida: a maior é o Berserker, com 58,5% (500 duelos, 02/12). Ele fica entre 58% e 61% em todas as versões, perto do limite. |
| Vitória de quem joga primeiro | 45% a 55% | Cumprida: 49,6% (500 duelos, 02/12). Nas medições de 01/12 ficou entre 44% e 46%, então a amostra ainda oscila. |
| IA de draft contra um time sorteado | Acima de 50% | Cumprida: 55,6% (500 duelos, 01/12). Não medida depois do draft novo. |
| Duração média | Sem meta fixa. Referência de 5,5 a 6,5 rodadas | 5,7 a 5,9 rodadas nas últimas medições de 01/12 |

## 2. Atributos das unidades

### Guerreiros (classes)

| Classe | Vida | ATK | DEF | SPD | Crítico | Bônus crítico | Contra-ataque extra | Passiva |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| Guardião | 24 | 4 | 4 | 3 | 5% | +30% | 15% | Escudo vizinho: +1 DEF nos aliados ao lado |
| Assassino | 14 | 8 | 1 | 9 | 10% | +40% | 5% | Execução: +2 ATK contra alvo com metade da vida ou menos |
| Berserker | 20 | 8,5 | 1 | 5 | 5% | +40% | 10% | Fúria: +2 ATK com metade da vida ou menos |
| Mago | 14 | 5 | 1 | 5 | 5% | +35% | 5% | Arcano: runa elemental inicial e 2 stacks por golpe |
| Curandeiro | 18 | 4 | 2 | 4 | 5% | +30% | 10% | Prece: cura 3 do aliado mais ferido no início do turno |
| **Soma de ATK + DEF + SPD** | | | | | | | | Guardião 11, Assassino 18, Berserker 14,5, Mago 11, Curandeiro 10 |

### Campeões (provisórios) e peão

| Unidade | Vida | ATK | DEF | SPD | Habilidade | Recarga |
| --- | ---: | ---: | ---: | ---: | --- | ---: |
| Ares | 40 | 7 | 3 | 5 | Guerreiros aliados +2 ATK até o fim do turno | 4 |
| Fênix | 36 | 5 | 2 | 7 | Cura 6 de todos os aliados | 4 |
| Merlin | 32 | 6 | 2 | 6 | 4 de dano, ignorando DEF, em todos os peões e guerreiros inimigos | 5 |
| Peão | 8 | 5 | 1 | 0 | Ataca sozinho no fim do turno, sem revide | — |

Campeões não atacam nem revidam. ATK e SPD deles não têm efeito hoje. A habilidade começa com 2 rodadas de recarga.

### Valores ajustáveis

| Grupo | Valor |
| --- | --- |
| Dano | ATK − DEF, mínimo 1 |
| Guarda do campeão | Exposto com 3 guerreiros inimigos vivos ou menos |
| Forja | Espera de 2 turnos, +1 a cada nova derrota do mesmo guerreiro |
| Segundo time | +3 ouro, +2 diamantes, +1 puxada e cura de até 4 no primeiro turno |
| Peões | Começam 4, +2 a cada 2 rodadas, máximo 8 |
| Runas | 2 puxadas por turno, até 3 guardadas, 3 opções por puxada |
| Crítico (runa Impacto Crítico) | +15 p.p. de chance e bônus de pelo menos +40% |
| Contra-ataque (runa) | Revide +50% e +15 p.p. de contra-ataque extra |
| Reações | Barra de 3, força 1,5 × efeito base; Ruptura 2 por elemento diferente |

## 3. Confrontos pelos números

As tabelas abaixo usam só os atributos, **sem passivas, crítico, contra-ataque extra, runas, peões nem campeões**. Elas mostram a base sobre a qual as passivas trabalham.

### Dano por golpe (atacante na linha, defensor na coluna)

| Atacante \ Defensor | Guardião | Assassino | Berserker | Mago | Curandeiro |
| --- | ---: | ---: | ---: | ---: | ---: |
| **Guardião** | 1 | 3 | 3 | 3 | 2 |
| **Assassino** | 4 | 7 | 7 | 7 | 6 |
| **Berserker** | 4,5 | 7,5 | 7,5 | 7,5 | 6,5 |
| **Mago** | 1 | 4 | 4 | 4 | 3 |
| **Curandeiro** | 1 | 3 | 3 | 3 | 2 |

### Golpes para derrubar

| Atacante \ Defensor | Guardião | Assassino | Berserker | Mago | Curandeiro |
| --- | ---: | ---: | ---: | ---: | ---: |
| **Guardião** | 24 | 5 | 7 | 5 | 9 |
| **Assassino** | 6 | 2 | 3 | 2 | 3 |
| **Berserker** | 6 | 2 | 3 | 2 | 3 |
| **Mago** | 24 | 4 | 5 | 4 | 6 |
| **Curandeiro** | 24 | 5 | 7 | 5 | 9 |

Com o Escudo vizinho (+1 DEF no defensor), o Guardião passa a precisar de 7 golpes no Assassino e 10 no Berserker. Contra um Guardião protegido pelo bônus de um aliado, o Berserker causa 3,5 de dano base e precisa de 7 golpes.

### Quem golpeia primeiro

O mais rápido golpeia primeiro, e no empate quem ataca. Pela ordem de SPD: Assassino 9 → Berserker 5 = Mago 5 → Curandeiro 4 → Guardião 3. O Assassino sempre golpeia primeiro, e o Guardião nunca, exceto quando ataca alguém com o mesmo SPD.

### Duelo um contra um

Simulação simples: os dois trocam ataques alternados até alguém cair. A linha é quem ataca primeiro.

| Quem ataca primeiro \ Oponente | Guardião | Assassino | Berserker | Mago | Curandeiro |
| --- | --- | --- | --- | --- | --- |
| **Guardião** | — | vence | perde | vence | vence |
| **Assassino** | perde | — | perde | vence | vence |
| **Berserker** | vence | vence | — | vence | vence |
| **Mago** | perde | perde | perde | — | perde |
| **Curandeiro** | perde | perde | perde | vence | — |

**Leitura:**

- **O Berserker vence todas as classes** no um contra um, inclusive o Guardião, que o jogo trata como o contra dele.
  - O Guardião causa 3 por golpe e precisa de 7 golpes para derrubar o Berserker. O Berserker causa 4,5 e derruba o Guardião em 6, ou em 7 se o Guardião receber Escudo vizinho.
  - A Fúria (+2 ATK) só aumenta essa vantagem.
  - A IA do draft escolhe o Guardião para responder ao Berserker (`CLASS_COUNTERS`), e essa resposta não funciona pelos números.
- **O Mago perde todos** sem as reações, porque o papel dele depende das explosões da barra. As reações ignoram DEF, e é assim que ele fura o Guardião.
- **Contra o Guardião, quase todos causam 1 de dano.** Guardião, Mago e Curandeiro precisam de 24 golpes para derrubar um Guardião só com dano direto.

### Campeões e peões

Golpes para derrubar cada campeão quando ele fica exposto, e um peão (8 de vida, DEF 1).

| Atacante | Ares (40, DEF 3) | Fênix (36, DEF 2) | Merlin (32, DEF 2) | Peão |
| --- | ---: | ---: | ---: | ---: |
| Guardião | 40 | 18 | 16 | 3 |
| Assassino | 8 | 6 | 6 | 2 |
| Berserker | 8 | 6 | 5 | 2 |
| Mago | 20 | 12 | 11 | 2 |
| Curandeiro | 40 | 18 | 16 | 3 |

O Berserker causa 7,5 de dano base ao peão de 8 PV e precisa de dois golpes. Com Fúria ativa, causa 9,5 e pode derrubá-lo em um golpe. O ataque do peão (5) tira 1 do Guardião, 3 do Curandeiro e 4 das demais classes.

### Peso do crítico no dano médio

| Classe | Multiplicador médio do dano direto |
| --- | ---: |
| Guardião | ×1,015 |
| Assassino | ×1,040 |
| Berserker | ×1,020 |
| Mago | ×1,018 |
| Curandeiro | ×1,015 |

Sem a runa, o crítico muda o dano médio em no máximo 4%. O peso dele aparece nos abates pontuais (0,78 por duelo), não na média.

## 4. Resultados das simulações

Vitória por escolha da classe e de quem joga primeiro. As amostras usam o draft da IA nos dois times.

| Data | Versão do jogo | Duelos | Quem começa | Guardião | Assassino | Berserker | Mago | Curandeiro | Rodadas |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 01/12 | Classes e draft | 500 | 51,8% | 43,7% | 48,4% | 58,6% | 51,4% | 48,1% | — |
| 01/12 | Barra de reações de 3 | 500 | 46,0% | 42,9% | 47,4% | **61,1%** | 48,7% | 52,7% | — |
| 01/12 | Auditoria do Codex | 300 | 49,0% | 44,3% | 48,4% | 58,1% | 49,7% | 50,6% | — |
| 01/12 | Crítico por classe | 1.500 | 47,3% | 45,3% | 47,9% | 59,4% | 48,0% | 51,0% | 5,93 |
| 01/12 | Contra-ataque extra | 1.500 | **44,3%** | 46,0% | 47,7% | 58,8% | 47,5% | 52,3% | 5,80 |
| 01/12 | Escudo +1, controle completo | 1.500 | **44,1%** | 46,4% | — | 58,2% | — | — | 5,69 |
| 02/12 | Antes de C1, pares ★ (`sim_draft.gd`) | 500 | 49,6% | 44,8% | 48,0% | 58,5% | 48,6% | 51,9% | — |
| 02/12 | Controle com ATK 9 (`sim_balance.gd`) | 500 | 45,20% | 46,24% | 47,93% | 57,98% | 46,08% | 55,12% | 5,684 |
| 02/12 | C1, ATK 8,5 (adotado) | 500 | 48,60% | 51,35% | 49,94% | 50,53% | 45,73% | 54,13% | 5,810 |
| 02/12 | C2, bônus menor do segundo time | 500 | 49,80% | 44,96% | 48,23% | 57,98% | 50,13% | 49,50% | 5,562 |
| 02/12 | C1 + C2 | 500 | 52,40% | 52,03% | 51,18% | 48,66% | 46,78% | 50,99% | 5,868 |

Valores em negrito ficaram fora da meta.

C1, C2 e C1 + C2 foram medidos cada um em 500 pares contra o controle com ATK 9. A decisão de adotar C1 usa esses resultados gravados. [Plano e intervalos de confiança](../planos/2026-12-02-berserker-e-quem-joga-primeiro.md#resultado-preenchido-pelo-executor)

### Campeões

| Data | Duelos | Ares | Fênix | Merlin |
| --- | ---: | ---: | ---: | ---: |
| 01/12 (auditoria) | 300 | 58,1% | 43,9% | 46,0% |
| 01/12 (classes e draft) | 500 | 53,5% | 46,6% | 50,4% |
| 02/12 (antes de C1, `sim_draft.gd`) | 500 | 49,4% | 53,3% | 47,5% |
| 02/12 (controle com ATK 9, `sim_balance.gd`) | 500 | 51,79% | 52,68% | 45,43% |
| 02/12 (C1 adotado) | 500 | 51,79% | 49,70% | 48,48% |
| 02/12 (C2) | 500 | 52,68% | 50,00% | 47,26% |
| 02/12 (C1 + C2) | 500 | 52,68% | 50,30% | 46,95% |

### Variantes testadas (Escudo vizinho e segundo time)

Escudo +2 e compensação do segundo time, nos controles e conjuntos pareados dos [resultados](resultados-do-balanceamento.md#escudo-2-e-compensação-do-segundo-time).

| Variante | Duelos | Quem começa | Guardião | Berserker | Rodadas |
| --- | ---: | ---: | ---: | ---: | ---: |
| Escudo +1, bônus oficial (atual) | 1.500 | 44,1% | 46,4% | 58,2% | 5,69 |
| Escudo +2, bônus oficial | 1.500 | 45,1% | 49,5% | 54,3% | 5,96 |
| Escudo +2, economia menor (2 ouro, 1 diamante) | 1.149 | 49,4% | 49,9% | 52,8% | 5,97 |
| Escudo +2, sem puxada extra | 1.169 | 48,1% | 50,2% | 52,8% | 6,01 |
| Fúria +1 (Escudo +1) | 500 | 44,6% | 43,6% | 60,8% | 5,94 |

### Variantes testadas (limite de ataques por turno)

Medição de 02/12 com a configuração dos pares ★ e a compensação oficial. Cada variante foi pareada com os mesmos cenários do limite 6. Todos os duelos tiveram vencedor. As taxas em negrito ficaram fora da meta. [Plano e resultados pareados](../planos/2026-12-02-limite-de-ataques-por-turno.md#resultados-pareados)

| Limite | Duelos pareados | Quem começa | Guardião | Assassino | Berserker | Mago | Curandeiro | Rodadas |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 4 ataques | 211 | **32,70%** | 45,06% | 45,81% | **62,33%** | 42,58% | **60,61%** | 6,540 |
| 3 ataques | 225 | **37,33%** | 47,80% | 46,34% | 59,89% | 42,41% | 58,70% | 8,196 |

## 5. Diagnóstico e alavancas

| Problema | Evidência | Alavanca já medida | Alavanca ainda não medida |
| --- | --- | --- | --- |
| Berserker forte demais | 57,98% no controle com ATK 9. Com ATK 8,5, ainda vence as outras classes no um contra um pelos atributos | C1 adotado: 50,53%, −7,45 p.p. (IC 95% pareado de −10,86 a −4,14) | ATK 8,5 → 8, DEF 1 → 0 ou Vida 20 → 18 |
| Guardião perde para o Berserker no um contra um | Precisa de 7 golpes base, enquanto o Berserker precisa de 6 | Com C1, a vitória por escolha do Guardião foi a 51,35% (+5,11 p.p.). O ganho passou 0,11 p.p. do limite inicial do ensaio, e Wesley optou por adotar C1 | ATK 4 → 5 (3 → 4 de dano em quem tem DEF 1) |
| Vantagem da ordem de jogo | 45,20% no controle de `sim_balance.gd` e 49,6% na medição anterior de `sim_draft.gd` | 48,60% com C1. C2 sozinho chegou a 49,80%, com o IC da diferença pareada tocando zero | Rever a cura inicial junto com o Escudo +2 |
| Mago depende das reações | Perde todos os confrontos diretos, mas fica perto de 48% graças à barra | — | Acompanhar a força dos pares ★ novos |
| Diferença entre campeões | Com C1, Ares 51,79%, Fênix 49,70% e Merlin 48,48% | — | Fica para os campeões originais |

**Limite de ataques.** Com 4, a taxa do Berserker subiu 5,16 p.p. em relação ao limite 6 (IC 95% pareado de +0,38 a +10,10). Berserker e Curandeiro passaram de 60%, e quem começa venceu 32,70%. Com 3, a diferença do Berserker foi de +2,32 p.p. (IC 95% de −2,67 a +7,37), e o único critério descumprido foi a taxa de quem começa (37,33%, abaixo do piso de 45%). Wesley manteve 6, a mesma regra usada na medição de C1. [Critérios da decisão](../planos/2026-12-02-limite-de-ataques-por-turno.md#critério-de-escolha)

**Compensação do segundo time.** Wesley manteve 3 de ouro, 2 diamantes, 1 puxada e 4 de cura. Com C1 + C2, quem começa venceu 52,40%, com IC de Wilson de 48,02% a 56,74%. C2 fica em observação. O Escudo +2 com economia menor continua uma avaliação separada, com o draft contra o time sorteado pendente. [Medição de C1 e C2](../planos/2026-12-02-berserker-e-quem-joga-primeiro.md#resultado-preenchido-pelo-executor)

## 6. Como atualizar

1. Atualize as tabelas de atributos quando `GameData.CLASSES`, `GameData.CHAMPIONS` ou `PAWN_STATS` mudarem. As tabelas de confronto saem dessas contas: dano = max(1, ATK − DEF), golpes = vida ÷ dano, arredondado para cima.
2. Depois de cada mudança de regra, rode `& $godot --headless --path . --max-fps 1000 --script res://tests/sim_draft.gd -- 500` e acrescente uma linha na seção 4. Para comparar variantes de forma pareada, use `sim_balance.gd` (classes e economia) e `sim_critical.gd` (crítico e contra-ataque).
3. Marque em negrito o que ficar fora das metas e revise a seção 5.
