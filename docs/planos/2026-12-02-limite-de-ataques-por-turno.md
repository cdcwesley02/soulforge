# Plano: Limite de ataques por turno

- **Data:** 2026-12-02
- **Status:** concluído
- **Decisão da Fase C (2026-12-02, Wesley):** manter `ATTACKS_PER_TURN = 6`. O código do limite fica no jogo, sem mudar a jogabilidade. A Fase C se resume à documentação, e o plano do Berserker volta a valer.
- **Aprovação (2026-12-02, Wesley):** aprovadas todas as recomendações: R1 a R9 como na coluna "Recomendação", IA gulosa, critério de escolha com teto de 9 rodadas e este plano antes do plano do Berserker, que fica suspenso. A aprovação cobre as Fases A e B. A Fase C só começa depois que o Wesley escolher o número; a confirmação do Igor sobre o GDD fica para esse momento.
- **Pedido:** Limitar a um número fixo (por exemplo 3) os ataques de guerreiros no turno de cada time. O jogador escolhe quais guerreiros atacam e os demais ficam parados. O objetivo é deixar o turno mais estratégico e reduzir a avalanche de ataques que favorece composições ofensivas como a do Berserker. O número é escolhido pelo Wesley depois da medição pareada de 6 (atual), 4 e 3.
- **Contexto:**
  - GDD seção 4, passo 3 (`docs/GDD.md:53`): "O jogador escolhe, na ordem que quiser, cada guerreiro e o campeão para agir uma vez". A regra nova diverge do GDD; a decisão final precisa do Igor.
  - Planilha `docs/specs/planilha-de-balanceamento.md` (sem commit): pelos atributos, o Berserker vence todas as classes no um contra um; Berserker entre 58% e 61% em todas as versões; quem joga primeiro entre 44% e 50%; duração de 5,7 a 5,9 rodadas.
  - Cofre: `Projeto/Decisões e pendências.md` ("Em aberto": Berserker e quem joga primeiro; "Em observação": efeitos ★ e quem joga primeiro).
  - Código:
    - `scripts/unit.gd:31` `acted` (já agiu no turno).
    - `scripts/game.gd`: `ready_units` (127), `highlighted_targets` (150), `engage` marca `att.acted = true` (481), habilidade do campeão marca `acted` (819), `_start_turn` limpa `acted` e trata o congelado (847–875), `_ai_turn` (1254) e `_ai_best_action` (1291), faixa e círculos da interface (`_update_ui`, 1974).
    - `scripts/battlefield.gd:445–476`: cinza nos guerreiros que já agiram e destaque nos prontos.
    - `scripts/menu.gd:15`: "No seu turno, cada guerreiro pode atacar uma vez." e `menu.gd:42`: "Abrir baús e equipar runas não gasta a ação."
    - Simulação: `tests/sim_balance.gd` (variante `referencia`, `--rotulo`, `MAX_FRAMES := 600` por duelo), `tests/balance_duel.gd` (estende `game.gd`), `tests/analyze_balance.gd` (pareamento por índice), `tests/crit_duel.gd:107` (usa `ready_units`).
  - Dados já gravados: `.godot/balance-referencia-20261201--estrela-250.jsonl` (250 duelos da configuração oficial atual, com os ★, semente 20261201). Serve de base pareada para o limite 6, sem custo.
  - Tempo de referência: 250 duelos com 6 ataques levaram 8 min 19,6 s.

## Regra proposta (recomendação e alternativas)

| # | Questão | Recomendação | Alternativa |
| --- | --- | --- | --- |
| R1 | Onde fica o limite | Constante `ATTACKS_PER_TURN` em `game_data.gd`, lida por uma variável `attacks_per_turn` em `game.gd` (como `star_extras`), para simulação e testes trocarem o valor sem mudar a constante. Durante a implementação e a medição, a constante fica em **6** (jogo igual ao de hoje). | — |
| R2 | A habilidade do campeão conta? | **Não conta.** O campeão já não ataca, tem recarga de 4 ou 5 turnos e a Fúria de Ares (+2 ATK nos guerreiros) perderia valor se custasse um dos ataques. | Conta como uma das ações. Deixa o turno mais apertado, mas enfraquece os campeões de forma desigual (Ares mais que Merlin). |
| R3 | Baús e runas | **Continuam sem gastar ação**, como hoje. | — |
| R4 | Peões | **Continuam atacando sozinhos no fim do turno, fora do limite.** | — |
| R5 | Mesmo guerreiro mais de uma vez | **Não.** Cada guerreiro ataca no máximo uma vez por turno (o `acted` continua valendo). | — |
| R6 | Congelados | **Perdem a vez como hoje e não gastam um dos ataques.** Se sobrarem menos guerreiros prontos que o limite, o turno simplesmente tem menos ataques. | O congelado gasta um ataque do limite (pune mais o Gelo e a Glaciação). |
| R7 | Revide e contra-ataque extra | **Não contam.** Só conta o ataque iniciado pelo time do turno. | — |
| R8 | Ataques não usados | **Não acumulam** para o turno seguinte. | — |
| R9 | Primeiro turno de cada time | **Mesmo limite.** | Limite menor para quem joga primeiro no turno 1 (alavanca extra para a vantagem de quem começa; fica para depois se a medição pedir). |

## Interações a avaliar

| Sistema | Efeito esperado com limite 3 ou 4 | Como verificar |
| --- | --- | --- |
| Guarda do campeão (exposto com ≤ 3 guerreiros) | Menos derrubadas por turno: o campeão fica exposto mais tarde e o duelo alonga. | Rodadas médias e rodada da primeira exposição (`first_exposed`, já gravado no JSONL). |
| Forja (volta em 2 turnos, +1 por morte) | Com menos ataques, a Forja devolve guerreiros quase no ritmo em que caem. Risco de duelos que não terminam. | Duelos sem vencedor (o simulador corta em `MAX_FRAMES`); se aparecerem, parar e voltar ao Planejador. |
| Segundo time (D6) e quem joga primeiro | O primeiro turno de quem começa causa menos dano, então a vantagem de começar deve cair. A compensação `SECOND_TEAM_*` pode ficar grande demais. | Vitória de quem joga primeiro (meta de 45% a 55%). |
| Fúria (Berserker) e Execução (Assassino) | Continuam fortes por ataque, mas menos ataques diluem a avalanche. O Berserker deve cair. | Vitória por escolha do Berserker e do Assassino. |
| Escudo vizinho (Guardião) e Prece (Curandeiro) | Passivas que não dependem de atacar ganham peso relativo. | Vitória por escolha do Guardião e do Curandeiro. |
| Arcano (Mago) | 2 stacks por golpe passam a valer mais por ataque; a barra do inimigo enche mais devagar no geral. | Vitória do Mago e reações por duelo (`reaction_names`). |
| Barra de reações e pares ★ | Menos golpes por turno: menos reações por rodada, mas talvez parecidas por duelo, que fica mais longo. | Reações por duelo e por nome. |
| Crítico e contra-ataque extra | Mesmas chances por golpe; cada abate decidido pesa mais quando há poucos ataques. | Sem métrica nova; olhar a variação das classes. |
| Duração | Mais rodadas por duelo. | Rodadas médias e tempo real por duelo. |

## IA

- **Recomendado:** manter o laço guloso de `_ai_turn`. Ele já escolhe, uma de cada vez, a melhor ação entre todos os guerreiros prontos; com o limite, `ready_units` passa a voltar vazio quando os ataques acabam e o laço termina sozinho. Com isso a IA usa os ataques nos confrontos de maior pontuação, e com limite 6 o comportamento fica idêntico ao atual, o que permite medir a equivalência.
- **Alternativa (fora deste plano):** escolher o melhor conjunto de N ataques de uma vez, considerando quem guardar para o turno seguinte e se vale atacar com nota negativa. É mais cara e muda a IA também com limite 6, então só vale se a medição mostrar a IA desperdiçando ataques.

## Interface

- Indicador de ataques restantes, sempre visível no turno de quem joga: "Ataques 2/3" na faixa do topo, perto do turno atual.
- Quando o limite acaba: os guerreiros que não atacaram ficam com o mesmo cinza dos que já agiram (`battlefield.gd`), o toque num deles mostra um balão curto ("Limite de ataques do turno atingido") e o círculo de encerrar turno ganha destaque. O turno não encerra sozinho, como hoje.
- "Como jogar" (`menu.gd:15`): "No seu turno, até %d guerreiros podem atacar, cada um uma vez." com o valor da constante. Manter a frase dos baús e runas.
- GDD seção 4: atualizar só na fase de adoção, com o número escolhido.

## Fora do escopo

- Mudar qualquer valor de `game_data.gd` além da constante nova, que fica em 6 até a decisão. Não mexer em `SECOND_TEAM_*`, classes, Fúria, Escudo, `STAR_*` ou campeões.
- IA por conjunto de ataques (alternativa acima).
- Limite diferente no primeiro turno (R9, alternativa).
- Peões, baús, saquinho e Forja: nenhuma regra muda.
- Cofre (o Planejador atualiza no fechamento).

## Regra de custo (vale para o Executor e o Revisor)

- Antes de cada simulação, escrever no "Resultado" o número de duelos e o tempo estimado. Nenhuma execução pode passar de **10 min**; se a estimativa passar, reduzir o lote pela regra da tarefa 7 ou parar e avisar o Planejador.
- Cada simulação roda **uma vez**, em segundo plano, com limite de tempo no processo (12 min para os lotes da tarefa 7, 3 min para os lotes curtos), sem consultar a saída parcial e sem repetir ou ampliar a amostra.
- No máximo **2 tentativas de correção** por tarefa. Na terceira falha, parar e registrar no plano.
- Resultado ambíguo não justifica nova rodada: registrar e parar.

## Tarefas

### Fase A — Implementação com o limite em 6 (jogo igual ao de hoje)

- [x] **1. Teste do limite (falhando)**
  - Arquivos: novo `tests/regression_attack_limit.gd` (`extends SceneTree`, entra na suíte `regression_*`).
  - O que fazer: montar a situação à mão com `attacks_per_turn = 3` e 6 guerreiros prontos, e cobrir:
    - depois de 3 ataques, `ready_units` volta vazio, um 4º `engage` pelo caminho do jogador é recusado e `highlighted_targets` fica vazio;
    - o contador volta a 0 no turno seguinte do time e não é afetado pelo turno do outro time;
    - congelado não gasta ataque (R6), habilidade do campeão não gasta ataque (R2), revide e contra-ataque extra não gastam ataque (R7);
    - um guerreiro não ataca duas vezes no mesmo turno (R5);
    - a IA com limite 3 faz no máximo 3 ataques e encerra o turno;
    - com `attacks_per_turn = 6`, o turno funciona como hoje (6 ataques possíveis).
  - Pronto quando: o teste falha nos casos do limite e passa nos casos "como hoje".
- [x] **2. Constante, contador e regra**
  - Arquivos: `scripts/game_data.gd`, `scripts/game.gd`.
  - O que fazer: `const ATTACKS_PER_TURN := 6  # provisório: escolhido depois da medição`. Em `game.gd`: `var attacks_per_turn := GameData.ATTACKS_PER_TURN` e um contador por time, zerado em `_start_turn` e somado onde o ataque marca `att.acted = true`. `ready_units` volta vazio quando o contador chega ao limite. Revide, contra-ataque extra e habilidade não somam.
  - Pronto quando: `tests/regression_attack_limit.gd` passa e `git diff scripts/game_data.gd` mostra só a constante nova.
- [x] **3. Interface**
  - Arquivos: `scripts/game.gd` (faixa e balão), `scripts/battlefield.gd` (cinza e destaque), `scripts/menu.gd` (texto do "Como jogar").
  - O que fazer: o indicador, o bloqueio com aviso e o texto da seção "Interface". Acrescentar ao teste da tarefa 1 um caso de interface: com o limite atingido, um guerreiro que não atacou aparece como indisponível e o toque nele não seleciona alvo.
  - Pronto quando: o caso de interface passa e a tela abre no Godot 4.7 em 720×1280 sem erro.
- [x] **4. Simulador e analisador**
  - Arquivos: `tests/sim_balance.gd`, `tests/analyze_balance.gd`.
  - O que fazer: opção `--ataques N` no simulador (define `attacks_per_turn`, exige `--rotulo`, como `--sem-extras-estrelas`) e o campo `attacks_per_turn` no JSONL. No analisador, relatar também a vitória por campeão e as reações por duelo, se ainda não relatar. Não mudar `MAX_FRAMES` nesta tarefa.
  - Pronto quando: um lote de 2 duelos com `--ataques 3 --rotulo teste` grava o campo novo.
- [x] **5. Rodar a suíte de regressão** (comando em `docs/REGRESSAO.md`) e corrigir o que falhar.
  - Pronto quando: passam os 37 scripts do Godot, o novo (38) e a verificação B15.

### Fase B — Medição (sem mudar o jogo)

- [x] **6. Equivalência do limite 6 e lotes curtos**
  - O que fazer, cada comando uma vez:
    - `referencia 20 20261201 --ataques 6 --rotulo ataques6-equiv`: comparar com as 20 primeiras linhas de `estrela-250` (vencedor e rodadas iguais nos 20). Custo estimado: cerca de 45 s.
    - `referencia 20 20261201 --ataques 4 --rotulo ataques4-curto` e `--ataques 3 --rotulo ataques3-curto`: medir o tempo por duelo e os duelos sem vencedor. Custo estimado: 40 s a 1 min 30 s cada.
  - Se algum lote curto tiver duelo sem vencedor: anotar a rodada em que parou e se foi o corte de `MAX_FRAMES`. Se foi o corte, subir `MAX_FRAMES` para 1.200 só no simulador conta como uma tentativa de correção. Se o duelo realmente não termina (Forja devolvendo guerreiros sem fim), **parar** e voltar ao Planejador: o limite precisaria de uma regra de fim de duelo, fora deste plano.
  - Pronto quando: a equivalência deu 20/20 e o tempo por duelo de 4 e de 3 está no "Resultado".
- [x] **7. Medição pareada de 4 e de 3**
  - O que fazer: para cada limite, calcular `N = mínimo(250, piso(9 min ÷ tempo por duelo do lote curto))` e rodar **uma vez** `referencia N 20261201 --ataques <4 ou 3> --rotulo ataques<4 ou 3>-<N>`. A base do limite 6 são as N primeiras linhas de `estrela-250` (sem custo). Custo estimado: até 9 min por limite, cerca de **18 min no total em 2 execuções**.
  - Pronto quando: os dois arquivos existem, com o tempo real de cada execução anotado.
- [x] **8. Análise e parada**
  - O que fazer: parear por índice cada limite com a base 6 e relatar, para 6, 4 e 3:
    - vitória por escolha das cinco classes (teto de 60%), com IC 95% de Wilson e diferença pareada contra 6 para o Berserker;
    - vitória de quem joga primeiro (meta de 45% a 55%), com IC 95% e diferença pareada;
    - vitória por campeão (Ares, Fênix, Merlin);
    - rodadas médias, rodada da primeira exposição do campeão, reações por duelo e duelos sem vencedor;
    - número de duelos pareados.
  - Escrever no "Resultado" se cada limite cumpre o critério de escolha abaixo, mudar o status para "em revisão" e pedir a revisão. **Não mudar a constante.** O Planejador leva os números ao Wesley.
  - Pronto quando: o Revisor aprovou a análise e o Wesley escolheu o número (ou decidiu manter 6).

### Fase C — Adoção (só depois da escolha do Wesley; se escolher 6, a Fase C se resume à documentação)

- [x] **9. Registrar a manutenção do limite 6**
  - Arquivos: `docs/REGRESSAO.md`, `docs/ROADMAP.md` e `docs/specs/planilha-de-balanceamento.md`.
  - A decisão de manter 6 se resume à documentação. A seção 4 do GDD já descreve a regra vigente de uma ação por guerreiro.

## Critério de escolha do número

Um limite é **aceitável** se, nos duelos pareados:

- todas as classes ficam em até 60% de vitória por escolha;
- quem joga primeiro fica entre 45% e 55%;
- nenhum duelo termina sem vencedor;
- as rodadas médias ficam em até **9** (proposta; hoje 5,6 a 5,9);
- nenhum campeão passa de 60%.

Entre os limites aceitáveis, a recomendação é o que **mais baixa o Berserker** (diferença pareada com IC 95% abaixo de zero) com menor duração. Se nenhum for aceitável, manter 6 e retomar o plano do Berserker. Se um limite falhar só em quem joga primeiro, registrar que a compensação `SECOND_TEAM_*` precisaria ser revista junto, numa etapa à parte, sem medir isso neste plano.

## Testes de regressão

- Fase A: a suíte inteira depois das tarefas 2 e 3 (mudança de regra e de interface), com o teste novo protegendo o tipo de erro: qualquer caminho que deixe atacar além do limite (jogador, IA, prévia) ou que gaste ataque sem atacar.
- Fase C: a suíte inteira com o número escolhido. Atenção a `regression_b17.gd` (IA derrota o campeão por reação), `regression_b13.gd`, `regression_confrontation.gd`, `regression_counter.gd`, `regression_passives.gd`, `regression_first_team.gd` e `regression_star_pairs.gd`, que fazem confrontos em sequência no mesmo turno.
- Provar o teste novo: com o limite removido de `ready_units`, ele precisa falhar.

## Ordem em relação ao plano do Berserker

**Este plano roda antes e suspende o `2026-12-02-berserker-e-quem-joga-primeiro.md`.** O limite mexe nas mesmas métricas: medir o Berserker com 6 ataques e depois trocar a regra joga a medição fora. A Fase B daqui já mede o Berserker e quem joga primeiro com 6 (base `estrela-250`), 4 e 3.

- Se o Wesley escolher 4 ou 3: o plano do Berserker é reescrito para a regra nova, com a medição desta Fase B como ponto de partida.
- Se mantiver 6: o plano do Berserker volta como está e reaproveita os mesmos 250 duelos.

## O que confirmar com o Igor

- Se aceita mudar o GDD (cada guerreiro deixa de agir todo turno).
- R2: a habilidade do campeão fica fora do limite.
- R6: o congelado não gasta ataque.
- O teto de 9 rodadas médias como critério de duração.

## Custo estimado

| Etapa | Custo |
| --- | --- |
| Fase A (código, teste novo, interface e suíte) | Suíte de 38 scripts e B15 duas vezes, alguns minutos cada |
| Tarefa 6 (equivalência e lotes curtos) | Cerca de 3 a 4 min em 3 execuções curtas |
| Tarefa 7 (4 e 3 pareados) | Até 9 min por execução, cerca de 18 min no total |
| Fase C | Suíte uma vez |
| **Simulação total** | **Cerca de 22 min, nenhuma execução acima de 10 min** |

## Como testar no Godot

1. Fase A (limite 6): F5, jogar contra a IA e conferir o indicador "Ataques 0/6" na faixa do topo; o jogo deve se comportar como hoje.
2. Para ver o limite antes da adoção: mudar `ATTACKS_PER_TURN` para 3 só localmente, jogar um turno, atacar com 3 guerreiros e conferir que os outros ficam cinza, que o toque mostra o aviso e que a habilidade do campeão ainda funciona. Desfazer a mudança depois.
3. Fase C: o mesmo, já com o número escolhido, e conferir o texto do "Como jogar".

## Resultado (preenchido pelo Executor)

- Teste antes do código: saiu com código 1 nos casos da cota, do contador e da IA (ela fez seis ataques com a cota de três). O caso com seis ataques, o bloqueio de repetir um guerreiro e os dois revides passaram.
- Regra implementada com a constante em 6. A remoção temporária do bloqueio em `ready_units` fez o teste falhar também no encerramento do turno da IA. Com o bloqueio restaurado, passaram os 38 scripts do Godot e o B15.
- Interface conferida no Godot 4.7.2 com viewport de 720×1280 em modo headless. O indicador segue o exemplo do plano, `Ataques 0/6` no início, e mostra usados/limite. O teste cobre o cinza, o aviso, o bloqueio da prévia e o destaque do botão sem encerrar o turno.
- Estimativas e tempos reais:
  - Tarefa 4, verificação da CLI: 2 duelos com limite 3, estimativa de 5 a 10 s, uma execução com teto de 3 min.
  - Tarefa 4, realizado: 2 duelos em 4,730 s, ambos com vencedor e `attacks_per_turn: 3`. O analisador leu o lote e relatou taxas, exposição e reações.
  - Tarefa 6, estimativa antes dos lotes: 20 duelos com limite 6, cerca de 45 s. 20 com limite 4 e 20 com limite 3, cerca de 45 a 90 s cada. Cada processo tem teto de 3 min.
  - Tarefa 6, realizado: limite 6 em 41,051 s (20/20 vencedores e rodadas iguais à base `estrela-250`). Limite 4 em 50,983 s (2,54915 s/duelo). Limite 3 em 47,883 s (2,39415 s/duelo). Todos tiveram vencedor.
  - Tarefa 7, estimativa antes dos lotes: limite 4 com **211 duelos**, 8 min 57,871 s. Limite 3 com **225 duelos**, 8 min 58,684 s. Cada N é o piso de 540 s dividido pelo tempo por duelo do lote curto, limitado a 250. Uma execução por limite, em sequência, com corte de parede antes de 10 min e parada no primeiro duelo sem vencedor.
  - Tarefa 7, limite 4 realizado: **211 duelos em 7 min 40,897 s**, 0 sem vencedor. Arquivo `.godot/balance-referencia-20261201--ataques4-211.jsonl`.
  - Tarefa 7, limite 3 realizado: **225 duelos em 9 min 14,503 s**, 0 sem vencedor. Arquivo `.godot/balance-referencia-20261201--ataques3-225.jsonl`. Tempo total das seis execuções, incluindo o teste da CLI: **19 min 20,047 s**. Nenhuma execução passou de 10 min.
- Testes: 38 scripts do Godot e B15 passaram após a regra e novamente no fim da Fase A.

### Resultados pareados

Em cada comparação, o limite 6 usa os mesmos índices da variante nas primeiras linhas de `estrela-250`. As sementes, formações, campeões, primeiro time e configuração de balanceamento coincidem. A taxa por escolha contabiliza cada ocorrência da classe ou do campeão na formação. O IC 95% das proporções usa Wilson. O IC das diferenças usa bootstrap de 5.000 réplicas pareadas.

| Métrica | Limite 6 · 211 duelos | Limite 4 · 211 pares | Limite 6 · 225 duelos | Limite 3 · 225 pares |
| --- | ---: | ---: | ---: | ---: |
| Quem começa (IC 95%) | 41,71% (35,26%–48,45%) | 32,70% (26,73%–39,29%) | 41,78% (35,52%–48,31%) | 37,33% (31,28%–43,82%) |
| Δ quem começa vs. 6 (p.p.) | — | −9,00 (−17,54 a −0,47) | — | −4,44 (−13,33 a +3,56) |
| Guardião (IC 95%) | 47,04% (42,93%–51,19%) | 45,06% (40,98%–49,21%) | 46,78% (42,79%–50,81%) | 47,80% (43,79%–51,83%) |
| Assassino (IC 95%) | 48,18% (44,54%–51,84%) | 45,81% (42,19%–49,47%) | 48,04% (44,52%–51,58%) | 46,34% (42,84%–49,89%) |
| Berserker (IC 95%) | 57,17% (52,89%–61,34%) | 62,33% (58,10%–66,38%) | 57,58% (53,45%–61,60%) | 59,89% (55,78%–63,87%) |
| Δ Berserker vs. 6 (p.p.) | — | +5,16 (+0,38 a +10,10) | — | +2,32 (−2,67 a +7,37) |
| Mago (IC 95%) | 44,28% (39,86%–48,79%) | 42,58% (38,20%–47,09%) | 44,77% (40,50%–49,12%) | 42,41% (38,18%–46,75%) |
| Curandeiro (IC 95%) | 57,20% (51,17%–63,02%) | 60,61% (54,60%–66,31%) | 56,52% (50,62%–62,24%) | 58,70% (52,81%–64,35%) |
| Ares | 51,75% | 56,64% | 52,60% | 48,70% |
| Fênix | 58,45% | 46,48% | 57,33% | 51,33% |
| Merlin | 39,42% | 46,72% | 39,73% | 50,00% |
| Rodadas médias | 5,706 | 6,540 | 5,662 | 8,196 |
| Δ rodadas vs. 6 | — | +0,834 (+0,588 a +1,076) | — | +2,533 (+2,231 a +2,831) |
| Rodada média da primeira exposição de um campeão | 3,066 | 3,370 | 3,058 | 3,889 |
| Reações por duelo | 13,161 | 13,062 | 13,018 | 12,489 |
| Duelos sem vencedor | 0 | 0 | 0 | 0 |

A exposição usa a primeira rodada registrada entre os dois campeões de cada duelo. Todos os duelos das quatro colunas registraram exposição.

| Ativações ★ por duelo | Limite 6 · 211 | Limite 4 · 211 | Limite 6 · 225 | Limite 3 · 225 |
| --- | ---: | ---: | ---: | ---: |
| Magma | 0,242 | 0,275 | 0,240 | 0,213 |
| Incêndio | 0,242 | 0,199 | 0,236 | 0,227 |
| Vapor | 0,517 | 0,502 | 0,520 | 0,484 |
| Glaciação | 0,199 | 0,100 | 0,187 | 0,160 |
| Eletrocussão | 0,204 | 0,322 | 0,222 | 0,289 |
| Lama | 0,128 | 0,109 | 0,133 | 0,093 |

### Critério de escolha

- **Limite 6:** nos dois recortes pareados, falha apenas na meta de 45% a 55% para quem começa. Os dois ICs de Wilson incluem 45%.
- **Limite 4:** falha na meta de quem começa e no teto de 60% para Berserker e Curandeiro. O Berserker subiu 5,16 p.p. no pareamento. Campeões, duração e conclusão dos duelos cumprem o critério.
- **Limite 3:** falha apenas na meta de quem começa. A taxa de 37,33% tem IC de Wilson inteiro abaixo de 45%. Seria preciso avaliar a compensação `SECOND_TEAM_*` em uma etapa à parte. O IC da diferença pareada do Berserker inclui zero e a amostra não sustenta uma redução.
- **Recomendação pelo critério do plano:** manter 6 e levar os resultados ao Wesley antes de retomar o plano do Berserker.

O analisador reproduz as proporções, os ICs e todas as reações por nome a partir dos arquivos gravados. Com `$godot` apontando para o executável e a partir da raiz do projeto:

```powershell
foreach ($lote in @(@{ataques=4; n=211}, @{ataques=3; n=225})) {
    $ataques = $lote.ataques
    $n = $lote.n
    $base = ".godot/ataques6-base-$n.jsonl"
    $variacao = ".godot/balance-referencia-20261201--ataques$ataques-$n.jsonl"
    $linhas = Get-Content -Encoding utf8 .godot/balance-referencia-20261201--estrela-250.jsonl -TotalCount $n
    [IO.File]::WriteAllLines((Join-Path (Get-Location) $base), [string[]]$linhas)
    & $godot --headless --path . --quit-after 3000 --log-file ".godot/ataques$ataques-analise-godot.log" --script res://tests/analyze_balance.gd -- --conjunto 6 $base --conjunto $ataques $variacao --controle 6
}
```

- Dúvidas ou desvios do plano: a interface foi exercitada em viewport headless a 720×1280. A equivalência usa as primeiras 20 linhas históricas e mede vencedor e rodadas. `ATTACKS_PER_TURN` está em 6 e `MAX_FRAMES` está em 600.
- Tarefa 9 concluída em 02/12/2026. Registrei a cobertura do teste de limite no guia de regressão, a decisão de manter 6 na Fase 2 do roadmap e os resultados dos limites 4 e 3 na planilha de balanceamento. A seção 4 do GDD já cobre a regra vigente. A fase foi documental, sem rodar simulações ou repetir a suíte.

## Revisão (preenchida pelo Revisor)

- Rodada: 1
- Veredito: **aprovado para as Fases A e B (tarefas 1 a 8)**.
- Problemas encontrados: nenhum bloqueante no escopo revisado.
- O limite oficial segue em **6** e o GDD fica como estava nesta fase. A regra limita a iniciação de ataques de guerreiros pelo jogador e pela IA, preserva a ação única de cada guerreiro e mantém habilidade do campeão, baús, runas, peões e revides fora da cota. O contador é individual por time e zera no início do turno correspondente.
- Os registros mostram as falhas esperadas antes da implementação e ao retirar o bloqueio de `ready_units`. Conferi os **38 logs** após a regra e os **38** após a interface. Executei B15 com sucesso.
- Reproduzi a análise usando os JSONL gravados. Confirmei equivalência **20/20** para o limite 6, **211 pares** com limite 4 e **225 pares** com limite 3, todos com vencedor. Nenhuma simulação foi iniciada na revisão.
- O limite 4 deixou quem começa em **32,70%** e ultrapassou o teto de 60% para Berserker e Curandeiro. O limite 3 deixou quem começa em **37,33%**. Os recortes do limite 6 também ficaram abaixo do piso de 45%. Pelo critério aprovado, a recomendação é manter 6. A Fase C e a retomada do plano do Berserker aguardam a decisão do Wesley.
- As alterações preexistentes no roadmap, na planilha e no plano do Berserker ficam fora deste veredito.
