# Plano: Rever o Berserker e a vantagem de quem joga primeiro

- **Data:** 2026-12-02
- **Status:** rascunho (retomado em 2026-12-02: o limite de ataques foi medido e mantido em 6; aguarda aprovação do Wesley)
- **Pedido:** Medir de novo, com as reações e os efeitos ★ no jogo, a vitória por escolha do Berserker (teto de 60%) e a vitória de quem joga primeiro (piso de 45%). Só se alguma métrica sair do limite, propor no máximo 2 ajustes, sem adotar nenhum sem decisão do Wesley.
- **Contexto:**
  - Cofre: `Projeto/Decisões e pendências.md`, seções "Em aberto" (Berserker e quem joga primeiro, Escudo +2) e "Em observação". Últimas medições oficiais, ambas anteriores aos ★: Berserker com 58,1% em 300 duelos; quem joga primeiro com 44,13% em 1.500 duelos pareados (Escudo +1, bônus oficial). Com os ★: quem começa teve 43,6% em 250 duelos pareados contra 47,2% sem eles (−3,6 p.p., IC 95% de −8,8 a +1,6).
  - Simulador: `tests/sim_balance.gd` (variante `referencia`, `--rotulo`, `--segundo-time ouro=..,diamantes=..,puxada=..,cura=..`), `tests/balance_duel.gd` e a análise `tests/analyze_balance.gd`. O duelo `i` usa a semente `semente_inicial + i × 7919`, e o draft depende do índice, então o pareamento é por índice dentro da mesma semente inicial.
  - Constantes: `scripts/game_data.gd` (`CLASSES.berserker.atk = 9 × STAT_SCALE`, `FURY_ATK = 2 × STAT_SCALE`, `SECOND_TEAM_BONUS_GOLD = 3`, `SECOND_TEAM_BONUS_DIAMONDS = 2`, `SECOND_TEAM_BONUS_DRAW = 1`, `SECOND_TEAM_OPENING_HEAL = 4 × STAT_SCALE`).
  - Dados já gravados em `.godot/`:
    - `balance-referencia-20261201--estrela-250.jsonl`: 250 duelos da configuração oficial atual (com os ★), semente 20261201, índices 0 a 249.
    - `balance-referencia-20261201--ref-esc1.jsonl` e `balance-referencia-20261202--ref-esc1.jsonl`: 500 duelos cada, configuração oficial antes dos ★. Servem de par para medir o efeito dos ★.
  - Tempo de referência: 250 duelos levaram 8 min 19,6 s no plano dos ★. Logo, 500 duelos numa execução levam cerca de **16 min 40 s**.

## Decisões pedidas na aprovação

1. **Como chegar aos 500 duelos da Fase 1** (uma execução de 500 passa do limite de 15 min deste pedido e do de 10 min do `AGENTS.md`):
   - **Opção B (recomendada):** reaproveitar os 250 duelos já gravados (`estrela-250`, semente 20261201) e rodar **uma vez** mais 250 duelos com a semente 20261202. Total de 500 duelos com os ★, todos pareados com um `ref-esc1`. Custo: cerca de **8 min 30 s**, dentro dos dois limites.
   - **Opção A:** rodar uma vez 500 duelos novos com a semente 20261201. Custo: cerca de **17 min**. Só com autorização explícita para passar do limite.
   - O plano abaixo segue a opção B. Se o Wesley escolher a A, a tarefa 2 roda `referencia 500 20261201 --rotulo oficial-500` e a análise usa só esse arquivo.
2. **Fase 2:** o Wesley escolhe os candidatos depois de ver a Fase 1. Esta aprovação não autoriza nenhuma simulação da Fase 2.

## Fora do escopo

- Mudar qualquer valor em `scripts/game_data.gd` ou regra de jogo. Na Fase 2 os candidatos são medidos pelo simulador, sem alterar o jogo; a adoção é um plano ou uma tarefa à parte, depois da decisão.
- Escudo vizinho +2 (segue em aberto, com plano próprio).
- Valores `STAR_*`, reações, crítico, contra-ataque extra, economia fora de `SECOND_TEAM_*`.
- Pesos da IA e draft contra aleatório (`--vs-random`).
- Cofre (o Planejador atualiza no fechamento).

## Regra de custo (vale para o Executor e o Revisor)

- Antes de cada simulação, escrever no "Resultado" o número de duelos e o tempo estimado. Se a estimativa passar de **15 min**, não rodar: parar e avisar o Planejador.
- Cada simulação roda **uma vez**, em segundo plano, com limite de tempo no processo: **12 min** para um lote de 250 (encerrar o processo se passar). Não repetir, não aumentar a amostra e não consultar a saída parcial.
- Se uma execução falhar ou passar do limite, registrar e tentar de novo **no máximo 2 vezes** no total de correções da tarefa. Na terceira falha, parar e registrar no plano.
- Resultado ambíguo (por exemplo, o IC atravessa o limite) não justifica outra rodada: registrar e parar.

## Fase 1 — Medição

- [ ] **1. Conferir os dados gravados e estimar o custo**
  - Arquivos: `.godot/balance-referencia-20261201--estrela-250.jsonl`, `tests/sim_balance.gd`.
  - O que fazer: confirmar que `estrela-250` tem 250 linhas, `rotulo` `estrela-250`, `second_team` igual ao bônus oficial (ouro 3, diamantes 2, puxada 1, cura 4), `fury_bonus` 0, `guard_bonus` 0 e `reaction_names` presente. Confirmar com `git log` que nenhum arquivo de combate, IA, draft ou `game_data.gd` mudou depois do commit `a83e355` (se mudou, os 250 gravados não valem e é preciso voltar ao Planejador). Escrever a estimativa de tempo da tarefa 2.
  - Pronto quando: a conferência e a estimativa estão no "Resultado".
- [ ] **2. Rodar 250 duelos com a semente 20261202 (uma vez)**
  - Comando: `& "<godot.exe>" --headless --path . --max-fps 1000 --script res://tests/sim_balance.gd -- referencia 250 20261202 --rotulo estrela-250` (gera `.godot/balance-referencia-20261202--estrela-250.jsonl`), em segundo plano, com o limite de 12 min.
  - Pronto quando: o arquivo tem 250 linhas, o tempo real está anotado e o número de duelos sem vencedor está informado.
- [ ] **3. Analisar os 500 duelos**
  - Arquivos: `tests/analyze_balance.gd` (só uso; se precisar de opção nova para juntar dois arquivos, a mudança fica restrita ao analisador e é registrada no "Resultado").
  - O que fazer: juntar os dois lotes (`estrela-250` das sementes 20261201 e 20261202) e relatar:
    - vitória por escolha das cinco classes, com IC 95% de Wilson para o Berserker;
    - vitória de quem joga primeiro, com IC 95% de Wilson;
    - rodadas médias e duelos sem vencedor;
    - pareamento por índice e semente com as primeiras 250 linhas de cada `ref-esc1`: diferença pareada (IC 95%) de quem joga primeiro, do Berserker e das rodadas, para medir o efeito dos ★ com 500 pares;
    - número de duelos pareados (esperado: 500, com classes, campeões e primeiro time iguais).
  - Pronto quando: a tabela está no "Resultado" e o veredito de cada métrica está escrito pela regra abaixo.
- [ ] **4. Veredito da Fase 1 e parada**
  - Regra (estimativa pontual dos 500 duelos):
    - **Berserker:** dentro se ≤ 60%. Fora se > 60%.
    - **Quem joga primeiro:** dentro se ≥ 45%. Fora se < 45%.
    - Se a estimativa estiver dentro mas o IC 95% atravessar o limite, marcar "dentro, em observação". Isso não abre a Fase 2.
  - O que fazer: escrever o veredito no "Resultado", atualizar o status para "em revisão" e pedir a revisão. **Não iniciar a Fase 2.** O Planejador leva o resultado ao Wesley.
  - Pronto quando: o Revisor aprovou a Fase 1 e o Planejador apresentou o resultado ao Wesley.

## Fase 2 — Ajuste (só se alguma métrica estiver fora, e só depois da decisão do Wesley)

No máximo 2 candidatos, um por métrica fora do limite. Se só uma métrica estiver fora, mede-se só o candidato dela. Cada candidato é medido no simulador, sem alterar o jogo, com os mesmos 500 duelos da Fase 1 (sementes 20261201 e 20261202, 250 cada, uma execução por semente, cerca de 8 min 30 s cada, **cerca de 17 min por candidato**), pareado por índice com a Fase 1.

| Métrica fora | Candidato | Efeito esperado | Como medir |
| --- | --- | --- | --- |
| Berserker > 60% | **C1. ATK base do Berserker de 9 para 8,5** (90 → 85 na escala ×10) | Cerca de −2 a −4 p.p. no Berserker. Corta o dano em todo golpe, inclusive com a Fúria. A Fúria +1 não entra, porque já foi rejeitada. | Opção nova `--atk-berserker 85` no `sim_balance.gd`/`balance_duel.gd` (só ferramenta de teste), rótulo `c1-atk85` |
| Quem joga primeiro < 45% | **C2. Bônus do segundo time menor:** ouro 2, diamantes 1, puxada 1, cura 4 | Cerca de +3 a +4 p.p. para quem joga primeiro (com o Escudo +2, a mesma troca deu +4,09 p.p. em 1.149 pares). | `--segundo-time ouro=2,diamantes=1,puxada=1,cura=4`, que já existe, rótulo `c2-bonus-menor` |

- [ ] **5. (se aprovado) Medir o candidato C1 e/ou C2**, com a mesma regra de custo e com as estimativas de tempo escritas antes de cada execução.
- [ ] **6. (se aprovado) Comparar com a Fase 1 e aplicar o critério de adoção.** Registrar no "Resultado" e parar. A adoção (mudar `game_data.gd`) só acontece com a decisão do Wesley, numa tarefa ou plano à parte.

### Critério de adoção

Um candidato é **aceito** se cumprir todos os itens abaixo, nos 500 pares:

- **C1 (Berserker):** Berserker entre 50% e 58% (margem de 2 p.p. abaixo do teto) e diferença pareada com IC 95% abaixo de zero. Nenhuma outra classe se move mais de 5 p.p. Quem joga primeiro não cai mais de 1 p.p. em relação à Fase 1.
- **C2 (quem joga primeiro):** quem joga primeiro entre 45% e 52% e diferença pareada com IC 95% acima de zero. Berserker continua ≤ 60%. O Guardião não cai mais de 2 p.p.
- **Para os dois:** rodadas médias mudam no máximo 0,5 e nenhum duelo termina sem vencedor.

O candidato é **rejeitado** se falhar em qualquer item. Se ficar perto (por exemplo, quem joga primeiro em 44,5% a 45%), registrar como ambíguo e levar ao Wesley, sem rodar outra amostra.

## Testes de regressão

- **Fase 1 e Fase 2 (sem mudança no jogo):** se o analisador ou o simulador mudar, rodar a suíte inteira (comando em `docs/REGRESSAO.md`): os 37 scripts do Godot e o B15.
- **Depois de uma adoção** (tarefa ou plano à parte): a suíte inteira, com atenção a `regression_classes.gd`, `regression_passives.gd`, `regression_confrontation.gd` e `regression_counter.gd` (C1), e a `regression_first_team.gd`, `regression_draft.gd`, `regression_b13.gd`, `regression_b25.gd` e `regression_reward_drops.gd` (C2). Atualizar os valores esperados nesses testes só se eles fixarem o número antigo, e registrar no "Resultado".

## O que confirmar com o Igor

- Os limites continuam valendo: teto de 60% para o Berserker e piso de 45% para quem joga primeiro.
- Se a queda de quem começa com os ★ se confirmar, o ajuste vai para a compensação `SECOND_TEAM_*` (C2) ou para os valores `STAR_*` (fora deste plano).
- Para o Berserker, se preferir mexer no ATK base (C1) ou na Fúria (por exemplo, a Fúria só abaixo de 1/3 da vida, que não foi medida).
- Se a adoção de C2 deve esperar a decisão do Escudo +2, já que as duas mexem na vantagem de quem começa.

## Como testar no Godot

Esta etapa só mede, sem mudar o jogo. Se um candidato for adotado depois: F5, jogar contra a IA e conferir na ficha do Berserker o novo ATK (C1) ou, jogando em segundo, os recursos e a cura do primeiro turno (C2).

## Resultado (preenchido pelo Executor)

- Tarefas concluídas:
- Estimativas e tempos reais:
- Testes: <quantos passaram>
- Dúvidas ou desvios do plano:

## Revisão (preenchida pelo Revisor)

- Rodada: 1
- Veredito: aprovado | reprovado
- Problemas encontrados:
- O que o Executor precisa corrigir:
