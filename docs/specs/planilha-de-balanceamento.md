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
| Berserker | 20 | 9 | 1 | 5 | 5% | +40% | 10% | Fúria: +2 ATK com metade da vida ou menos |
| Mago | 14 | 5 | 1 | 5 | 5% | +35% | 5% | Arcano: runa elemental inicial e 2 stacks por golpe |
| Curandeiro | 18 | 4 | 2 | 4 | 5% | +30% | 10% | Prece: cura 3 do aliado mais ferido no início do turno |
| **Soma de ATK + DEF + SPD** | | | | | | | | Guardião 11, Assassino 18, Berserker 15, Mago 11, Curandeiro 10 |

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
| **Berserker** | 5 | 8 | 8 | 8 | 7 |
| **Mago** | 1 | 4 | 4 | 4 | 3 |
| **Curandeiro** | 1 | 3 | 3 | 3 | 2 |

### Golpes para derrubar

| Atacante \ Defensor | Guardião | Assassino | Berserker | Mago | Curandeiro |
| --- | ---: | ---: | ---: | ---: | ---: |
| **Guardião** | 24 | 5 | 7 | 5 | 9 |
| **Assassino** | 6 | 2 | 3 | 2 | 3 |
| **Berserker** | 5 | 2 | 3 | 2 | 3 |
| **Mago** | 24 | 4 | 5 | 4 | 6 |
| **Curandeiro** | 24 | 5 | 7 | 5 | 9 |

Com o Escudo vizinho (+1 DEF no defensor), o Guardião passa a precisar de 7 golpes no Assassino e 10 no Berserker. O Berserker continua derrubando o Guardião em 6.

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
  - O Guardião causa só 3 por golpe e precisa de 7 golpes para derrubar o Berserker. O Berserker derruba o Guardião em 5, ou em 6 com o Escudo.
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
| Berserker | 7 | 6 | 5 | 1 |
| Mago | 20 | 12 | 11 | 2 |
| Curandeiro | 40 | 18 | 16 | 3 |

O Berserker é o único que derruba um peão em um golpe. O ataque do peão (5) tira 1 do Guardião, 3 do Curandeiro e 4 das demais classes.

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
| **02/12** | **Atual (B15–B27, draft novo, pares ★)** | **500** | **49,6%** | **44,8%** | **48,0%** | **58,5%** | **48,6%** | **51,9%** | — |

Valores em negrito ficaram fora da meta.

### Campeões

| Data | Duelos | Ares | Fênix | Merlin |
| --- | ---: | ---: | ---: | ---: |
| 01/12 (auditoria) | 300 | 58,1% | 43,9% | 46,0% |
| 01/12 (classes e draft) | 500 | 53,5% | 46,6% | 50,4% |
| **02/12 (atual)** | **500** | **49,4%** | **53,3%** | **47,5%** |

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
| Berserker forte demais | Cerca de 58% a 61% nas medições da configuração oficial ao longo das versões. Vence todos no um contra um | Escudo +2 reduz para cerca de 53%. Fúria +1 quase não muda (60,8%) | ATK 9 → 8 (deixaria de derrubar peão em 1 golpe e passaria a 6 golpes no Guardião), DEF 1 → 0 ou Vida 20 → 18 |
| Guardião fraco e não segura o Berserker | De 43% a 46%. Perde para o Berserker no um contra um | Escudo +2 leva a cerca de 50% | ATK 4 → 5 (3 → 4 de dano em quem tem DEF 1) |
| Quem começa vence pouco | De 44% a 46% nas últimas versões | Escudo +2 com economia menor leva a 49,4% | Rever a cura inicial junto com o Escudo +2 |
| Mago depende das reações | Perde todos os confrontos diretos, mas fica perto de 48% graças à barra | — | Acompanhar a força dos pares ★ novos |
| Diferença entre campeões | Ares ficou entre 53% e 58% em 01/12. Na versão atual, os três ficaram entre 47,5% e 53,3% | — | Fica para os campeões originais |

**Limite de ataques.** Com 4, a taxa do Berserker subiu 5,16 p.p. em relação ao limite 6 (IC 95% pareado de +0,38 a +10,10). Berserker e Curandeiro passaram de 60%, e quem começa venceu 32,70%. Com 3, a diferença do Berserker foi de +2,32 p.p. (IC 95% de −2,67 a +7,37), e o único critério descumprido foi a taxa de quem começa (37,33%, abaixo do piso de 45%). Wesley decidiu manter 6, e o plano do Berserker pode retomar a partir dessa regra. [Critérios da decisão](../planos/2026-12-02-limite-de-ataques-por-turno.md#critério-de-escolha)

**Candidata mais completa até agora:** Escudo +2 com economia menor (2 de ouro, 1 diamante, 1 puxada e 4 de cura). Ela cumpriu as quatro metas na amostra parcial. Falta repetir com sementes novas e medir a IA de draft contra o time sorteado, que segue pendente com o Planejador.

## 6. Como atualizar

1. Atualize as tabelas de atributos quando `GameData.CLASSES`, `GameData.CHAMPIONS` ou `PAWN_STATS` mudarem. As tabelas de confronto saem dessas contas: dano = max(1, ATK − DEF), golpes = vida ÷ dano, arredondado para cima.
2. Depois de cada mudança de regra, rode `& $godot --headless --path . --max-fps 1000 --script res://tests/sim_draft.gd -- 500` e acrescente uma linha na seção 4. Para comparar variantes de forma pareada, use `sim_balance.gd` (classes e economia) e `sim_critical.gd` (crítico e contra-ataque).
3. Marque em negrito o que ficar fora das metas e revise a seção 5.
