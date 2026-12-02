# Plano: Rever o Berserker e a vantagem de quem joga primeiro

- **Data:** 2026-12-02 (versão revisada depois do plano do limite de ataques)
- **Status:** concluído
- **Aprovação (2026-12-02, Wesley):**
  - Régua: `sim_balance.gd`. A divergência com o `sim_draft.gd` só é registrada no "Resultado".
  - Fase 1 aprovada como está.
  - Fase 2 **pré-aprovada para os dois candidatos, medidos separadamente**: C1 (ATK do Berserker 90 → 85) e C2 (bônus do segundo time: ouro 2, diamantes 1, puxada 1, cura 4). Rodar os dois logo depois da Fase 1, **mesmo que as métricas estejam dentro da meta**, sem parar entre as fases. A tarefa 4 continua escrevendo o veredito da Fase 1, mas não pede revisão nem para: a revisão é uma só, no fim da tarefa 6.
  - Nenhum candidato é adotado: a mudança em `game_data.gd` só acontece com nova decisão do Wesley.
- **Pedido:** Medir de novo, com as reações, os efeitos ★ e o limite de ataques em 6, a vitória por escolha do Berserker (teto de 60%) e a vitória de quem joga primeiro (meta de 45% a 55%). Só se alguma métrica sair da meta, medir no máximo 2 ajustes, sem adotar nenhum sem decisão do Wesley.
- **Contexto:**
  - Cofre: `Projeto/Decisões e pendências.md` ("Vigente": limite de ataques mantido em 6; "Em aberto": Berserker e quem joga primeiro; "Em observação": efeitos ★ e quem joga primeiro). Nota [[Limitar os ataques por turno concentra o dano nos guerreiros mais fortes]]: cortar ações não contém o Berserker, então a alavanca tem de ser nos números.
  - Planilha `docs/specs/planilha-de-balanceamento.md`: pelos atributos, o Berserker vence todas as classes no um contra um; Berserker entre 58% e 61% em todas as versões; alavancas não medidas: ATK do Berserker 9 → 8, DEF 1 → 0, vida 20 → 18 e ATK do Guardião 4 → 5.
  - Planos anteriores: `2026-12-02-efeitos-dos-pares-estrela.md` (250 duelos com ★) e `2026-12-02-limite-de-ataques-por-turno.md` (equivalência 20/20 do limite 6 com os duelos com ★; base 6 nos recortes de 211 e 225 duelos: quem começa 41,7%, Berserker 57,2% a 57,6%).
  - Simulador: `tests/sim_balance.gd` (variante `referencia`, `--rotulo`, `--segundo-time ouro=..,diamantes=..,puxada=..,cura=..`, `--ataques N`), `tests/balance_duel.gd` e `tests/analyze_balance.gd` (pareamento por índice, `--conjunto` e `--controle`, vitória por campeão e reações por duelo). O duelo `i` usa a semente `semente_inicial + i × 7919` e o draft depende do índice: o pareamento é por índice dentro da mesma semente inicial.
  - Constantes em `scripts/game_data.gd`: `CLASSES.berserker` (vida 200, ATK 90, DEF 10, SPD 50 na escala ×10), `FURY_ATK = 20`, `SECOND_TEAM_BONUS_GOLD = 3`, `SECOND_TEAM_BONUS_DIAMONDS = 2`, `SECOND_TEAM_BONUS_DRAW = 1`, `SECOND_TEAM_OPENING_HEAL = 40`.
  - Dados já gravados em `.godot/`:
    - `balance-referencia-20261201--estrela-250.jsonl`: 250 duelos da configuração oficial atual, semente 20261201, índices 0 a 249.
    - `balance-referencia-20261201--ref-esc1.jsonl` e `balance-referencia-20261202--ref-esc1.jsonl`: 500 duelos cada, configuração oficial antes dos ★. Servem de par para medir o efeito dos ★.
  - Tempo de referência: 250 duelos com 6 ataques levaram 8 min 19,6 s.

## O que mudou em relação à primeira versão

- O limite de ataques foi medido e descartado como alavanca; este plano parte do jogo com limite 6.
- A Fase 1 já usa o caminho barato (250 gravados + 250 novos), dentro do limite de 10 min do `AGENTS.md`, sem pedir exceção.
- O teto de tempo do processo caiu de 12 para 10 min, igual ao limite do `AGENTS.md`.
- A meta de quem joga primeiro segue a planilha: **45% a 55%** (antes só o piso de 45%).
- O candidato do Berserker segue a planilha (ATK) e o do segundo time reaproveita a compensação já testada com o Escudo +2.
- Entrou a divergência entre simuladores (abaixo), que precisa de uma decisão antes de adotar qualquer coisa.

## Divergência entre simuladores (decidir na aprovação)

A planilha registra, para o estado atual, **49,6% para quem começa em 500 duelos de `sim_draft.gd`**. O `sim_balance.gd`, usado nos planos do Maestri, deu **43,6% em 250 duelos** e **41,7%** nos recortes do plano do limite. Os dois ainda não foram comparados na mesma versão. A diferença muda o veredito: um fica dentro da meta e o outro fora.

- **Recomendação:** usar o `sim_balance.gd` como régua deste plano, porque ele pareia por índice, grava `reaction_names` e tem as opções de variante (`--segundo-time`, `--ataques`). Registrar a divergência no "Resultado" com os números das duas fontes e **não** adotar ajuste de quem joga primeiro só por esta medição: levar ao Wesley e ao Igor com as duas leituras.
- **Alternativa:** antes da Fase 1, uma tarefa extra para descobrir de onde vem a diferença (draft, sementes ou configuração dos dois simuladores), lendo os dois scripts sem rodar duelos. É barata (só leitura), mas atrasa a medição.

## Fora do escopo

- Mudar qualquer valor em `scripts/game_data.gd` ou regra de jogo. Na Fase 2, os candidatos são medidos pelo simulador, sem alterar o jogo; a adoção é uma tarefa ou um plano à parte, depois da decisão.
- Escudo vizinho +2 (segue em aberto, com plano próprio) e limite de ataques (decidido: 6).
- Valores `STAR_*`, reações, crítico, contra-ataque extra e economia fora de `SECOND_TEAM_*`.
- Pesos da IA, `CLASS_COUNTERS` do draft e draft contra aleatório (`--vs-random`).
- Cofre (o Planejador atualiza no fechamento).

## Regra de custo (vale para o Executor e o Revisor)

- Antes de cada simulação, escrever no "Resultado" o número de duelos e o tempo estimado. Nenhuma execução pode passar de **10 min**; se a estimativa passar, não rodar: parar e avisar o Planejador.
- Cada simulação roda **uma vez**, em segundo plano, com corte de parede em **10 min** no processo. Não repetir, não aumentar a amostra e não consultar a saída parcial.
- No máximo **2 tentativas de correção** por tarefa. Na terceira falha, parar e registrar no plano.
- Resultado ambíguo (por exemplo, o IC atravessa a meta) não justifica outra rodada: registrar e parar.

## Fase 1 — Medição (cerca de 8 min 30 s de simulação)

- [x] **1. Conferir os dados gravados e estimar o custo**
  - Arquivos: `.godot/balance-referencia-20261201--estrela-250.jsonl`, `tests/sim_balance.gd`.
  - O que fazer: confirmar que `estrela-250` tem 250 linhas, `rotulo` `estrela-250`, `second_team` igual ao bônus oficial (ouro 3, diamantes 2, puxada 1, cura 4), `fury_bonus` e `guard_bonus` nos valores oficiais e `reaction_names` presente. Confirmar com `git log` que, depois de `a83e355`, só o commit `6bad714` (limite em 6, com equivalência 20/20) mexeu em combate, IA, draft ou `game_data.gd`. Se houver outro, os 250 gravados não valem: voltar ao Planejador. Escrever a estimativa de tempo da tarefa 2.
  - Pronto quando: a conferência e a estimativa estão no "Resultado".
- [x] **2. Rodar 250 duelos com a semente 20261202 (uma vez)**
  - Comando: `& "<godot.exe>" --headless --path . --max-fps 1000 --script res://tests/sim_balance.gd -- referencia 250 20261202 --rotulo oficial-250`, em segundo plano, com o corte de 10 min. Gera `.godot/balance-referencia-20261202--oficial-250.jsonl`.
  - Pronto quando: o arquivo tem 250 linhas, o tempo real está anotado e o número de duelos sem vencedor está informado.
- [x] **3. Analisar os 500 duelos**
  - O que fazer: com `tests/analyze_balance.gd`, juntar `estrela-250` (semente 20261201) e `oficial-250` (semente 20261202) e relatar:
    - vitória por escolha das cinco classes, com IC 95% de Wilson;
    - vitória de quem joga primeiro, com IC 95% de Wilson;
    - vitória por campeão, rodadas médias, reações por duelo e duelos sem vencedor;
    - pareamento por índice com as primeiras 250 linhas de cada `ref-esc1`: diferença pareada (IC 95%) de quem joga primeiro, do Berserker e das rodadas, para medir o efeito dos ★ com 500 pares;
    - número de duelos pareados (esperado: 500, com classes, campeões e primeiro time iguais);
    - os números de `sim_draft.gd` da planilha ao lado, para registrar a divergência.
  - Se o analisador precisar de opção nova para juntar dois arquivos, a mudança fica restrita a ele, é registrada no "Resultado" e a suíte roda depois.
  - Pronto quando: a tabela está no "Resultado" e o veredito de cada métrica está escrito pela regra da tarefa 4.
- [x] **4. Veredito da Fase 1**
  - Regra (estimativa pontual dos 500 duelos):
    - **Berserker:** dentro se ≤ 60%; fora se > 60%.
    - **Quem joga primeiro:** dentro se estiver entre 45% e 55%; fora se estiver abaixo de 45% ou acima de 55%.
    - Se a estimativa estiver dentro mas o IC 95% atravessar o limite, marcar "dentro, em observação".
  - Escrever o veredito no "Resultado" e avançar para os dois candidatos pré-aprovados. A revisão ocorre no fim da tarefa 6.

## Fase 2 — Medição dos candidatos pré-aprovados

C1 e C2 são medidos separadamente no simulador, conforme a aprovação no topo. Cada candidato usa os mesmos 500 cenários da Fase 1 (sementes 20261201 e 20261202, 250 cada, uma execução por semente, cerca de 8 min 30 s cada, **cerca de 17 min por candidato**), pareados por índice com a Fase 1.

| Métrica fora | Candidato | Efeito esperado | Como medir |
| --- | --- | --- | --- |
| Berserker > 60% | **C1. ATK base do Berserker de 9 para 8,5** (90 → 85) | Cerca de −2 a −4 p.p. no Berserker. Tira 5 de dano de todo golpe dele, com ou sem Fúria, e mantém o papel de atacante. O passo para 8 (sugerido na planilha) fica de reserva se C1 não bastar, porque mexe mais nos confrontos (deixa de derrubar peão em 1 golpe). A Fúria +1 não entra: já foi medida e quase não mudou nada (60,8%). | Opção nova `--atk-berserker 85` em `sim_balance.gd`/`balance_duel.gd` (só ferramenta de teste), rótulo `c1-atk85` |
| Quem joga primeiro < 45% | **C2. Bônus do segundo time menor:** ouro 2, diamantes 1, puxada 1, cura 4 | Cerca de +3 a +4 p.p. para quem joga primeiro (com o Escudo +2, a mesma troca deu +4,09 p.p. em 1.149 pares). | `--segundo-time ouro=2,diamantes=1,puxada=1,cura=4`, que já existe, rótulo `c2-bonus-menor` |
| Quem joga primeiro > 55% | Nenhum candidato neste plano | Pouco provável pelas medições recentes. | Registrar e levar ao Planejador |

Alternativas registradas e não medidas aqui: DEF do Berserker 1 → 0, vida 20 → 18, ATK do Guardião 4 → 5 e Escudo +2 com a economia menor.

- [x] **5. Medir C1 e C2 separadamente**, com a mesma regra de custo e com as estimativas escritas antes de cada execução. Rodar a suíte antes de medir.
- [x] **6. Comparar com a Fase 1 e aplicar o critério de adoção.** Registrar no "Resultado", mudar o status para "em revisão" e parar. A adoção (mudar `game_data.gd`) só acontece com decisão do Wesley, numa tarefa ou plano à parte.

### Critério de adoção

Um candidato é **aceito** se cumprir todos os itens abaixo nos 500 pares:

- **C1 (Berserker):** Berserker entre 50% e 58% (2 p.p. de margem abaixo do teto) e diferença pareada com IC 95% abaixo de zero. Nenhuma outra classe se move mais de 5 p.p. e nenhuma passa de 60%. Quem joga primeiro não cai mais de 1 p.p. em relação à Fase 1.
- **C2 (quem joga primeiro):** quem joga primeiro entre 45% e 55% e diferença pareada com IC 95% acima de zero. Berserker continua ≤ 60%. O Guardião não cai mais de 2 p.p.
- **Para os dois:** rodadas médias mudam no máximo 0,5, nenhum campeão passa de 60% e nenhum duelo termina sem vencedor.

O candidato é **rejeitado** se falhar em qualquer item. Se ficar perto (por exemplo, quem joga primeiro entre 44,5% e 45%), registrar como ambíguo e levar ao Wesley, sem rodar outra amostra.

## Fase 3 — Combinação C1 + C2 (aprovada pelo Wesley em 2026-12-02, depois da revisão das tarefas 1 a 6)

O Wesley decidiu medir os dois candidatos juntos antes de adotar qualquer coisa, porque C1 e C2 sobem quem joga primeiro e, somados, podem passar de 55%. Depois dos números, ele escolhe entre C1 sozinho, C1 + C2 ou nenhum. Nada é adotado nesta fase.

- [x] **7. Medir C1 + C2 (uma execução por semente)**
  - Comandos, cada um uma vez, em sequência, com corte de parede de 10 min:
    - `referencia 250 20261201 --rotulo c1c2 --atk-berserker 85 --segundo-time ouro=2,diamantes=1,puxada=1,cura=4`
    - `referencia 250 20261202 --rotulo c1c2 --atk-berserker 85 --segundo-time ouro=2,diamantes=1,puxada=1,cura=4`
  - Antes de rodar: escrever a estimativa no "Resultado" (cerca de 8 min 30 s por lote, 17 min no total) e confirmar com um lote de 2 duelos (rótulo `c1c2-teste`) que as duas opções juntas aparecem no JSONL. Sem mudança no simulador; se for preciso mudar, rodar a suíte antes e registrar.
  - Pronto quando: os dois arquivos têm 250 linhas cada, com os tempos reais e o número de duelos sem vencedor.
- [x] **8. Comparar e parar**
  - O que fazer: parear por índice C1 + C2 com o oficial, com C1 sozinho e com C2 sozinho (500 pares cada). Relatar as mesmas métricas da tabela dos candidatos (classes, quem começa com IC de Wilson, campeões, rodadas, reações, sem vencedor) e as diferenças pareadas com IC 95%.
  - Não há veredito automático nesta fase. Marcar como **alerta** para o Wesley: quem começa fora de 45% a 55%; alguma classe acima de 60% ou abaixo de 42%; algum campeão acima de 60%; rodadas mudando mais de 0,5 contra o oficial; qualquer duelo sem vencedor.
  - Mudar o status para "em revisão" e pedir a revisão. A adoção só acontece com nova decisão do Wesley.
  - Pronto quando: a tabela e os alertas estão no "Resultado".

## Fase 4 — Adoção de C1 (decisão do Wesley em 2026-12-02)

O Wesley escolheu **C1 sozinho**: ATK base do Berserker de 9 para 8,5 (90 → 85 na escala ×10). A compensação do segundo time continua oficial (3 de ouro, 2 diamantes, 1 puxada e 4 de cura); C2 fica em observação.

- [x] **9. Adotar o ATK 85 do Berserker**
  - Arquivos: `scripts/game_data.gd` (só `CLASSES.berserker.atk`), `docs/GDD.md` (tabela das classes, se citar o ATK 9), `docs/specs/planilha-de-balanceamento.md` (seção 2 com ATK 8,5; seção 3 recalculada para o Berserker pela regra da seção 6; seção 4 com as linhas de C1, C2 e C1 + C2; seção 5 atualizada), `docs/ROADMAP.md` (item "Rever o Berserker…" marcado, com link para este plano).
  - O que fazer: mudar só o valor do ATK, sem tocar em Fúria, crítico, contra-ataque, vida, DEF, SPD ou `SECOND_TEAM_*`. Manter a opção `--atk-berserker` do simulador. Nos testes que fixam o ATK 90 ou um dano derivado dele, atualizar o valor esperado sem mudar o que o teste protege, e listar os testes alterados no "Resultado".
  - Pronto quando: `git diff scripts/game_data.gd` mostra só a linha do Berserker, a suíte passa (38 scripts do Godot e B15) e a planilha e o GDD mostram 8,5. Sem nova simulação.
- [x] **10. Rodar a suíte de regressão** e corrigir o que falhar.

## Testes de regressão

- **Fases 1 e 2 (sem mudança no jogo):** se o analisador ou o simulador mudar, rodar a suíte inteira (comando em `docs/REGRESSAO.md`): os 38 scripts do Godot e o B15.
- **Depois de uma adoção** (tarefa ou plano à parte): a suíte inteira, com atenção a `regression_classes.gd`, `regression_passives.gd`, `regression_confrontation.gd` e `regression_counter.gd` (C1), e a `regression_first_team.gd`, `regression_draft.gd`, `regression_b13.gd`, `regression_b25.gd` e `regression_reward_drops.gd` (C2). Atualizar valores esperados nesses testes só se eles fixarem o número antigo, e registrar no "Resultado". Atualizar também a planilha (seções 2, 3 e 4) e o "Como jogar", se o número aparecer lá.

## O que confirmar com o Igor

- As metas continuam valendo: teto de 60% para cada classe e 45% a 55% para quem joga primeiro.
- Qual simulador vale como régua (`sim_balance.gd`, recomendado, ou `sim_draft.gd`), dada a divergência de 43,6% contra 49,6%.
- Para o Berserker, se prefere mexer no ATK (C1) ou na vida ou DEF (alternativas da planilha).
- Se a adoção de C2 deve esperar a decisão do Escudo +2, já que as duas mexem na vantagem de quem começa.

## Custo estimado

| Etapa | Custo |
| --- | --- |
| Fase 1 | Uma execução de 250 duelos, cerca de 8 min 30 s |
| Fase 2, por candidato | Duas execuções de 250, cerca de 17 min (só com decisão do Wesley) |
| Fase 2, pior caso (C1 e C2) | Quatro execuções, cerca de 34 min, nenhuma acima de 10 min |
| Suíte | Só se o simulador ou o analisador mudar |

## Como testar no Godot

Aperte F5, escolha o Berserker no draft e confira na ficha do guerreiro em um novo duelo o ATK base de 85 (8,5 × 10).

## Resultado (preenchido pelo Executor)

- Base conferida: `estrela-250` tem 250 registros válidos, rótulo e sementes esperados, bônus oficial (3 de ouro, 2 diamantes, 1 puxada e 4 PV de cura), Fúria 20, Escudo 10 e `reaction_names` em cada linha. Os dois arquivos `ref-esc1` têm 500 registros válidos cada. Entre `a83e355` e HEAD, só `6bad714` mudou código do jogo ou das ferramentas de balanceamento. O limite 6 desse commit já foi validado em 20/20 duelos.
- Estimativas e tempos reais:
  - Fase 1, estimativa antes da execução: 250 duelos da semente `20261202`, cerca de 8 min 30 s (referência de 8 min 19,611 s). Uma execução, com corte antes de 10 min de parede.
  - Fase 1 realizada: 250 duelos novos em **8 min 06,678 s**, 0 sem vencedor. Arquivo `.godot/balance-referencia-20261202--oficial-250.jsonl`.
  - Fase 2, estimativas escritas antes de rodar: C1/20261201 e C1/20261202, 250 duelos cada, cerca de 8 min 30 s por semente. C2/20261201 e C2/20261202, 250 duelos cada, cerca de 8 min 30 s por semente. Uma execução por combinação, em sequência, com corte de parede antes de 10 min.
  - C1/20261201: **8 min 20,717 s**, 250 pares, 0 sem vencedor.
  - C1/20261202: **8 min 24,581 s**, 250 pares, 0 sem vencedor.
  - C2/20261201: **7 min 50,219 s**, 250 pares, 0 sem vencedor.
  - C2/20261202: **8 min 03,028 s**, 250 pares, 0 sem vencedor. Tempo de simulação total: **40 min 45,223 s** em cinco execuções únicas. A tarefa 5 somou **32 min 38,545 s** de simulação. O Planejador foi informado ao ultrapassar 30 min, e nenhuma execução passou de 10 min.
- Testes antes das medições: 38 scripts do Godot e B15 passaram. A verificação dirigida confirmou ATK 90 por padrão e 85 na variante nos dois lados, na cópia para a prévia, com Fúria e após a Forja. A CLI rejeitou `--atk-berserker` sem rótulo antes de criar saída. Alterações restritas a `sim_balance.gd` e `balance_duel.gd`, além do plano.
- Dúvidas ou desvios do plano: a régua da medição e dos critérios é `sim_balance.gd`, conforme a aprovação. A planilha traz 49,6% para quem começa com `sim_draft.gd`, 4,40 p.p. acima dos 45,20% desta Fase 1. As medições anteriores de `sim_balance.gd` deram 43,6% no lote original e cerca de 41,7% nos recortes. A origem da divergência está em aberto. O plano não previa uma comparação pareada entre os simuladores na mesma versão.

### Fase 1 · Configuração oficial

O conjunto oficial tem 500 duelos, 250 por semente. O pareamento pré-★ também tem 500 pares, usando as primeiras 250 linhas de cada `ref-esc1`. Classes, campeões, primeiro time e sementes de cenário coincidem por índice. As taxas por classe e campeão são vitórias por escolha.

| Métrica | Pré-★ · 500 pares | Oficial · 500 pares (IC 95% Wilson) | `sim_draft.gd` · 500, planilha |
| --- | ---: | ---: | ---: |
| Quem começa | 44,80% | 45,20% (40,89%–49,58%) | 49,6% |
| Guardião | 46,54% | 46,24% (43,58%–48,93%) | 44,8% |
| Assassino | 47,82% | 47,93% (45,56%–50,31%) | 48,0% |
| Berserker | 57,73% | 57,98% (55,20%–60,70%) | 58,5% |
| Mago | 46,08% | 46,08% (43,20%–48,99%) | 48,6% |
| Curandeiro | 55,28% | 55,12% (51,14%–59,03%) | 51,9% |
| Ares | 52,68% | 51,79% | 49,4% |
| Fênix | 52,98% | 52,68% | 53,3% |
| Merlin | 44,21% | 45,43% | 47,5% |
| Rodadas médias | 5,638 | 5,684 | — |
| Reações por duelo | — | 12,864 | — |
| Sem vencedor | 0 | 0 | — |

O conjunto pré-★ não registrava `reaction_names`. As diferenças abaixo são oficial menos pré-★, com IC 95% por bootstrap de 5.000 réplicas pareadas.

| Métrica | Diferença em 500 pares (IC 95%) |
| --- | ---: |
| Quem começa (p.p.) | +0,40 (−3,20 a +3,80) |
| Berserker (p.p.) | +0,24 (−2,00 a +2,42) |
| Rodadas | +0,046 (−0,034 a +0,124) |

**Veredito da Fase 1.** Berserker em 57,98% e quem começa em 45,20% ficam **dentro, em observação**. O IC do Berserker cruza o teto de 60%, e o de quem começa cruza o piso de 45%. Os dois candidatos seguem para medição pela pré-aprovação.

### Fase 2 · Variantes separadas

Cada candidato tem 500 pares com a configuração oficial, 250 por semente. As formações, campeões, sementes e primeiros times foram verificados por índice. Os JSONL também confirmam o limite de 6, Fúria 20 e Escudo 10 em todos os lotes. Em C1, o ATK base é 85 e a compensação é oficial. Em C2, o ATK base é 90 e a compensação é de 2 de ouro, 1 diamante, 1 puxada e 4 PV de cura.

| Métrica | Oficial | C1 · ATK 85 | C2 · Bônus menor |
| --- | ---: | ---: | ---: |
| Quem começa (IC 95% Wilson) | 45,20% (40,89%–49,58%) | 48,60% (44,25%–52,97%) | 49,80% (45,44%–54,17%) |
| Guardião | 46,24% | 51,35% | 44,96% |
| Assassino | 47,93% | 49,94% | 48,23% |
| Berserker (IC 95% Wilson) | 57,98% (55,20%–60,70%) | 50,53% (47,74%–53,31%) | 57,98% (55,20%–60,70%) |
| Mago | 46,08% | 45,73% | 50,13% |
| Curandeiro | 55,12% | 54,13% | 49,50% |
| Ares | 51,79% | 51,79% | 52,68% |
| Fênix | 52,68% | 49,70% | 50,00% |
| Merlin | 45,43% | 48,48% | 47,26% |
| Rodadas médias | 5,684 | 5,810 | 5,562 |
| Reações por duelo | 12,864 | 13,092 | 12,598 |
| Sem vencedor | 0 | 0 | 0 |

| Diferença contra oficial (IC 95% pareado) | C1 · 500 pares | C2 · 500 pares |
| --- | ---: | ---: |
| Quem começa (p.p.) | +3,40 (−2,40 a +9,00) | +4,60 (0,00 a +9,20) |
| Berserker (p.p.) | −7,45 (−10,86 a −4,14) | 0,00 (−2,81 a +2,87) |
| Guardião (p.p.) | +5,11 (+2,17 a +8,02) | −1,28 (−3,75 a +1,19) |
| Rodadas | +0,126 (−0,042 a +0,296) | −0,122 (−0,242 a +0,002) |

- **C1: reprovado pelo critério.** O Berserker entrou na faixa de 50% a 58% e o IC pareado ficou abaixo de zero. O Guardião subiu 5,11 p.p., acima do máximo de 5 p.p. por 0,11 p.p. O intervalo dessa diferença atravessa o limite. As demais classes, quem começa, campeões, duração e conclusão dos duelos cumpriram os critérios.
- **C2: ambíguo, sem aprovação pelo critério.** Quem começa ficou em 49,80% e o intervalo de Wilson ficou inteiro na faixa-alvo. A diferença pareada foi de +4,60 p.p., com limite inferior exatamente zero. O critério exige um IC inteiramente acima de zero. Berserker, Guardião, campeões, duração e conclusão dos duelos cumpriram os demais critérios.
- Ambos seguem para decisão do Wesley e do Igor junto da divergência entre simuladores. Nenhuma variante foi adotada. `git diff -- scripts/game_data.gd` ficou vazio. Nenhum lote foi repetido.

As tabelas podem ser reconstruídas com `tests/analyze_balance.gd` lendo os JSONL gravados. Para a primeira comparação, use `--conjunto pre-estrela` com as primeiras 250 linhas de cada `ref-esc1`, `--conjunto oficial` com `estrela-250` e `oficial-250`, e `--controle pre-estrela`. Para os candidatos, use os mesmos arquivos oficiais, `--conjunto c1-atk85` e `--conjunto c2-bonus-menor` com os arquivos das duas sementes de cada variante, e `--controle oficial`.

### Fase 3 · Combinação C1 + C2

Estimativas registradas antes das execuções:

| Lote | Semente | Duelos | Estimativa | Corte de parede |
| --- | ---: | ---: | ---: | ---: |
| `c1c2-teste` | 20261201 | 2 | 4 a 7 s | 10 min |
| `c1c2` | 20261201 | 250 | 8 min 30 s | 10 min |
| `c1c2` | 20261202 | 250 | 8 min 30 s | 10 min |

Os dois lotes de medição somam cerca de 17 min e rodam em sequência, uma vez por semente. A estimativa usa os lotes de 250 das fases anteriores.

- Teste `c1c2-teste`: 2 duelos em **4,843 s**, ambos com vencedor. As duas linhas registraram ATK base 85, ouro 2, diamantes 1, puxada 1, cura 4 e limite de seis ataques. O simulador e o analisador desta fase são os mesmos já revisados.
- Semente `20261201`: 250 duelos em **8 min 39,015 s**, 0 sem vencedor. Arquivo `.godot/balance-referencia-20261201--c1c2.jsonl`.
- Semente `20261202`: 250 duelos em **8 min 21,364 s**, 0 sem vencedor. Arquivo `.godot/balance-referencia-20261202--c1c2.jsonl`.
- Tempo total da Fase 3: **17 min 05,222 s**, incluindo o lote de teste. Cada semente de medição rodou uma vez e ficou abaixo de 10 min. O lote de teste ficou fora da análise.

Os 500 duelos combinados foram pareados por índice dentro de cada semente com o oficial, C1 e C2, com **500 pares em cada comparação**. Sementes de cenário, formações, campeões e primeiro time coincidiram. As taxas de classe e campeão são vitórias por escolha.

| Métrica | Oficial | C1 · ATK 85 | C2 · bônus menor | C1 + C2 |
| --- | ---: | ---: | ---: | ---: |
| Quem começa (IC 95% Wilson) | 45,20% (40,89%–49,58%) | 48,60% (44,25%–52,97%) | 49,80% (45,44%–54,17%) | **52,40% (48,02%–56,74%)** |
| Guardião | 46,24% | 51,35% | 44,96% | 52,03% |
| Assassino | 47,93% | 49,94% | 48,23% | 51,18% |
| Berserker (IC 95% Wilson) | 57,98% (55,20%–60,70%) | 50,53% (47,74%–53,31%) | 57,98% (55,20%–60,70%) | **48,66% (45,88%–51,45%)** |
| Mago | 46,08% | 45,73% | 50,13% | 46,78% |
| Curandeiro | 55,12% | 54,13% | 49,50% | 50,99% |
| Ares | 51,79% | 51,79% | 52,68% | 52,68% |
| Fênix | 52,68% | 49,70% | 50,00% | 50,30% |
| Merlin | 45,43% | 48,48% | 47,26% | 46,95% |
| Rodadas médias | 5,684 | 5,810 | 5,562 | 5,868 |
| Reações por duelo | 12,864 | 13,092 | 12,598 | 13,066 |
| Sem vencedor | 0 | 0 | 0 | 0 |

| Diferença pareada de C1 + C2 (IC 95%) | Contra oficial | Contra C1 | Contra C2 |
| --- | ---: | ---: | ---: |
| Quem começa (p.p.) | +7,20 (+1,40 a +13,00) | +3,80 (−1,00 a +8,40) | +2,60 (−3,20 a +8,60) |
| Berserker (p.p.) | −9,31 (−12,72 a −5,89) | −1,86 (−4,78 a +0,96) | −9,31 (−12,70 a −6,01) |
| Guardião (p.p.) | +5,79 (+2,67 a +8,76) | +0,68 (−1,58 a +2,88) | +7,07 (+3,98 a +10,14) |
| Rodadas | +0,184 (+0,016 a +0,346) | +0,058 (−0,076 a +0,192) | +0,306 (+0,130 a +0,468) |

Os intervalos das diferenças usam 5.000 réplicas de bootstrap pareado. Para reproduzir com `tests/analyze_balance.gd`, agrupe os dois JSONL de `c1c2` sob `--conjunto c1c2` e faça uma análise por controle, usando os dois arquivos das sementes de cada grupo. Os controles são `oficial` (`estrela-250` e `oficial-250`), `c1-atk85` e `c2-bonus-menor`.

**Alertas da tarefa 8.** Nenhum disparou pelas estimativas pontuais. Quem começa ficou em 52,40% (meta de 45% a 55%). As classes ficaram entre 46,78% e 52,03% (faixa de 42% a 60%) e o maior resultado por campeão foi 52,68% (teto de 60%). A duração aumentou 0,184 rodada contra a base oficial (limite de 0,5) e todos os duelos tiveram vencedor.

O IC de Wilson de quem começa chega a 56,74%, acima do teto de 55%. Contra C1 sozinho, os ICs das diferenças em quem começa e em Berserker incluem zero. A decisão de adoção segue com o Wesley. Nenhum valor do jogo foi alterado.

### Fase 4 · Adoção de C1

- O ATK base do Berserker passou de 90 para 85 na escala interna. O diff de `game_data.gd` altera apenas esse valor. A compensação oficial do segundo time e os demais atributos permanecem vigentes. A opção `--atk-berserker` continua disponível no simulador.
- Testes ajustados: `regression_classes.gd` confere o ATK 8,5 na escala do jogo. `regression_passives.gd` espera 95 no revide com Fúria e 45 no golpe base contra o Guardião. Os cenários e as demais asserções foram preservados.
- O GDD e a planilha registram o ATK 8,5. Foram recalculados o dano e o número de golpes base, incluindo seis contra o Guardião, sete com Escudo vizinho e dois contra o peão. A planilha reúne os lotes gravados de C1, C2 e C1 + C2 e registra a escolha de Wesley. O item da Fase 2 do roadmap foi marcado.
- Validação da Fase 4: 38 scripts do Godot e B15 passaram. Os cálculos da planilha e o diff foram conferidos. Nenhuma simulação foi executada nesta fase.

## Revisão (preenchida pelo Revisor)

- Rodada: 1
- Veredito: **aprovado para as tarefas 1 a 6**.
- Problemas encontrados: nenhum bloqueante. O diff em `scripts/` está vazio. A opção de ATK existe só no simulador, exige rótulo e mantém 90 como padrão. O plano registra a divergência com `sim_draft.gd` e usa `sim_balance.gd` como régua, conforme aprovado.
- Reproduzi a análise dos JSONL. Na Fase 1, os 500 pares deram **45,20%** para quem começa e **57,98%** para o Berserker. As duas estimativas estão dentro, em observação, porque os intervalos cruzam os limites correspondentes.
- Conferi 500 pares separados por candidato, com sementes, formações, campeões e primeiro time iguais aos da base por cenário. **C1** fica fora pelo ganho de **5,11 p.p.** do Guardião, acima do teto de 5 p.p. **C2** fica sem aprovação pelo critério estrito, já que o IC pareado da diferença para quem começa vai de **0,00 a +9,20 p.p.** A configuração oficial permanece em vigor.
- Os cinco registros de execução mostram lotes abaixo de dez minutos, todos com vencedor. Conferi os 38 logs de regressão da suíte anterior aos lotes e executei o B15 com sucesso. Nenhuma simulação foi iniciada na revisão.

### Fase 3 — Tarefas 7 e 8

- Veredito: **aprovado para as tarefas 7 e 8**. A decisão de adoção segue com Wesley.
- Os JSONL confirmam o ATK 85, o bônus reduzido do segundo time e o limite de seis ataques. Conferi o lote de teste de 2 duelos (**4,843 s**) e os lotes de 250 de cada semente (**8 min 39,015 s** e **8 min 21,364 s**). Todos os duelos tiveram vencedor. O lote de teste ficou fora da análise.
- Reproduzi as três comparações de 500 pares contra o oficial, C1 e C2. A combinação deu **52,40%** para quem começa e **48,66%** para Berserker. Nenhuma estimativa pontual acionou os alertas da tarefa 8. O IC de Wilson de quem começa (**48,02%–56,74%**) cruza o teto de 55%, e os ICs pareados contra C1 incluem zero para quem começa e para Berserker.
- `game_data.gd` e o analisador estão sem alterações. O diff nas ferramentas de simulação corresponde à opção de ATK revisada nas tarefas 1 a 6. Nenhuma simulação foi repetida na revisão.

### Fase 4 — Tarefas 9 e 10

- Veredito: **aprovado para as tarefas 9 e 10**. A adoção corresponde à escolha do Wesley por C1 sozinho.
- O único valor alterado em `game_data.gd` é o ATK base do Berserker, de 90 para 85 na escala interna. Os demais atributos, as passivas e `SECOND_TEAM_*` preservam os valores anteriores. As mudanças em `sim_balance.gd` e `balance_duel.gd` correspondem à opção de ATK já revisada nas fases anteriores.
- `regression_classes.gd` e `regression_passives.gd` atualizam as expectativas de ATK e dano, preservando os cenários e as verificações de Fúria. Conferi os 38 logs `c1-adocao-regression_*.log` e executei o B15 com sucesso.
- O GDD, as seções 2 a 5 da planilha e o roadmap registram a adoção. Recalculei e conferi a linha do Berserker nas tabelas de dano e golpes, incluindo o Escudo vizinho, os campeões e o peão. Nenhuma simulação foi iniciada na revisão. O plano segue para fechamento pelo Planejador.
