# Plano: Medir o Escudo vizinho +2 junto da compensação do segundo time

- **Data:** 2026-12-01
- **Status:** concluído
- **Pedido:** Medir se, com o Escudo vizinho +2 do Guardião, quem joga primeiro continua dentro da meta (piso de 45%) e se o bônus do segundo time (`SECOND_TEAM_*`) precisa de revisão. É o item aberto da Fase 2 do `docs/ROADMAP.md` ("Avaliar o Escudo +2 junto da compensação do segundo time"). Tarefa de medição: nenhuma regra nem valor do jogo muda.
- **Contexto:**
  - Cofre: `Projeto/Decisões e pendências.md` (Em aberto e Em observação), `Projeto/Balanceamento dos guerreiros.md`, notas [[O Escudo vizinho ajuda o Guardião e afeta a ordem de jogo]] e [[A vantagem do primeiro turno varia entre amostras]].
  - Projeto: `docs/specs/plano-de-balanceamento.md` e `docs/specs/resultados-do-balanceamento.md`.
  - Código: `tests/sim_balance.gd` (lotes, sementes, formações e campeões), `tests/balance_duel.gd` (instrumentação; já tem `fury_bonus` e `guard_bonus`), `scripts/game.gd` (`_init_economy()` aplica ouro, diamantes e puxada do segundo time; `_start_turn()` aplica a cura inicial) e `scripts/game_data.gd` (`SECOND_TEAM_BONUS_GOLD = 3`, `SECOND_TEAM_BONUS_DIAMONDS = 2`, `SECOND_TEAM_BONUS_DRAW = 1`, `SECOND_TEAM_OPENING_HEAL = 4 × STAT_SCALE`).
  - Números de partida (rodada de 01/12/2026, 1.500 duelos pareados por lado): quem começa venceu **44,87%** com Escudo +1 (referência) e **42,4%** (IC 95% Wilson 39,92%–44,92%) com Escudo +2. Guardião 44,45% → 49,51%; Berserker 60,11% → 55,55%. **A referência já está abaixo do piso de 45%**; por isso o relatório deve separar o efeito do Escudo +2 do efeito do bônus do segundo time.
  - Arquivos `.godot/balance-referencia-2026120{1,2,3}.jsonl` e `.godot/balance-escudo-2026120{1,2,3}.jsonl` já existem e servem para conferir que a análise reproduz os números acima.

## Ajuste de escopo (2026-12-01, a pedido do Igor)

Motivo: a triagem levou cerca de 2 horas (um lote de 500 duelos leva cerca de 18 min), passou do limite de custo e gastou muitos tokens do Executor. O controle refeito `esc2-oficial` deu 45,13% (1.500 duelos), então o Escudo +2 com o bônus oficial já está no piso.

- **Nenhuma simulação nova.** Não rodar os 682 duelos que faltam nem a etapa 3 (draft contra aleatório).
- **Etapa 2 com o que já existe:** usar os duelos concluídos de `esc2-economia-menor` e `esc2-sem-puxada` (semente `20261201` completa e o trecho já concluído das sementes `20261202` e `20261203`, cerca de 1.150 duelos por candidata). Comparar com `esc2-oficial` **pareando só os mesmos índices**; informar o número de duelos de cada comparação e dizer que a evidência é parcial.
- Os critérios de recomendação não mudam, mas o IC é mais largo. Se uma candidata ficar perto de um limite, dizer que a amostra não separa e não forçar a conclusão.
- **Etapa 3 não executada:** registrar "não medida, por custo" e deixar como pendência para o Planejador.
- O Executor não reescreve nem repete análises que já estão no "Resultado"; só acrescenta o que falta.

## Fora do escopo

- **Não alterar nenhum valor em `scripts/game_data.gd`.** As variantes valem só dentro do simulador.
- Não mudar regras, balanceamento, passivas, runas, campeões nem a IA. Não adotar Escudo +2, Fúria +1 nem outro bônus do segundo time: a tarefa só mede e recomenda.
- Não mudar formações, campeões nem sementes do plano anterior.
- Única mudança permitida em `scripts/game.gd`: extrair a cura inicial do segundo time para uma função com o mesmo comportamento (tarefa 1). Se houver qualquer diferença de comportamento, reverter e usar a alternativa descrita lá.
- Não mexer no cofre (o Planejador atualiza no fechamento).

## Variantes (todas com Escudo +2, aplicadas aos dois times)

O bônus é dado a quem joga em segundo, então a direção a testar é **reduzi-lo**. Unidades em pontos base (a cura é multiplicada por `STAT_SCALE`).

| Rótulo | Ouro | Diamantes | Puxadas | Cura inicial |
| --- | ---: | ---: | ---: | ---: |
| `ref-esc1` (Escudo +1, bônus oficial; reprodução da referência) | 3 | 2 | 1 | 4 |
| `esc2-oficial` (controle) | 3 | 2 | 1 | 4 |
| `esc2-economia-menor` | 2 | 1 | 1 | 4 |
| `esc2-sem-puxada` | 3 | 2 | 0 | 4 |
| `esc2-cura-metade` | 3 | 2 | 1 | 2 |
| `esc2-sem-cura` | 3 | 2 | 1 | 0 |
| `esc2-sem-bonus` (limite: mostra quanto o bônus pesa) | 0 | 0 | 0 | 0 |

## Regras de decisão (fixadas antes de ver os números)

- **Triagem (etapa 1):** uma semente (`20261201`), 500 duelos por variante. Amostra pequena (erro de cerca de ±4,4 p.p. no IC de 95%): serve só para escolher candidatas.
- **Passam para a etapa 2** as variantes com vitória de quem começa **≥ 45%** na triagem, no máximo 2, escolhendo as menos intrusivas na ordem: `economia-menor`, `sem-puxada`, `cura-metade`, `sem-cura`, `sem-bonus`. Se nenhuma chegar a 45%, registrar que o bônus do segundo time não explica a diferença e que o Escudo +2 sozinho deixa a ordem de jogo abaixo do piso.
- **Etapa 2 (ajustada, ver "Ajuste de escopo"):** duelos já concluídos das sementes `20261201`, `20261202` e `20261203` para as candidatas (cerca de 1.150 por variante, em vez de 1.500). Os controles `ref-esc1` e `esc2-oficial` reaproveitam os `.jsonl` existentes, desde que a tarefa 1 prove que o simulador continua idêntico; senão, rodar de novo.
- **Recomendar uma candidata** se, nos 1.500 duelos: quem começa fica entre **45% e 55%**; o Guardião mantém pelo menos **47%**; o Berserker fica em **no máximo 60%**; e a duração média fica a no máximo 0,5 rodada da referência. Relatar o IC 95% de Wilson de quem começa e as diferenças pareadas contra `esc2-oficial` (reamostragem de 5.000 réplicas, semente fixa).
- **Etapa 3:** cancelada pelo ajuste de escopo (era 500 duelos com `--vs-random`).
- Se mais de uma candidata passar, recomendar a menos intrusiva. Se nenhuma passar, recomendar manter o Escudo +1 e dizer o que ficou aberto.

## Tarefas

- [x] **1. Parametrizar o bônus do segundo time no simulador**
  - Arquivos: `tests/balance_duel.gd`, `tests/sim_balance.gd`, `scripts/game.gd` (só a extração abaixo).
  - O que fazer:
    - Em `balance_duel.gd`, adicionar variáveis para ouro, diamantes, puxadas e cura inicial do segundo time, com os valores de `GameData` como padrão, e sobrescrever `_init_economy()` para usá-las.
    - Em `game.gd`, extrair a cura inicial de `_start_turn()` para `func _second_team_opening_heal() -> int` (retorna `GameData.SECOND_TEAM_OPENING_HEAL`) e usar essa função no lugar da constante. Em `balance_duel.gd`, sobrescrever a função. Alternativa sem tocar em `game.gd`: sobrescrever `_start_turn()` no simulador. Usar só se a extração mudar o comportamento.
    - Em `sim_balance.gd`, aceitar `--segundo-time ouro=3,diamantes=2,puxada=1,cura=4` e `--rotulo <nome>`. O nome do arquivo ganha o rótulo só quando a opção é usada, para os arquivos antigos não serem sobrescritos. A cura é dada em pontos base (o código multiplica por `STAT_SCALE`).
    - A variante `escudo` (Escudo +2) continua como está; o rótulo e o bônus aplicado entram em cada linha do JSONL (`"second_team": {...}`).
    - Propagar as variáveis também em `_new_preview_game()`, como já é feito com `fury_bonus` e `guard_bonus`.
  - Pronto quando: sem a opção, `referencia 500 20261201` gera um arquivo **idêntico byte a byte** a `.godot/balance-referencia-20261201.jsonl` (exceto o campo novo; se o campo novo quebrar a comparação, comparar após remover esse campo), e `tests/regression_first_team.gd` passa.
- [x] **2. Criar o script de análise**
  - Arquivos: novo `tests/analyze_balance.gd` (`extends SceneTree`, fora da suíte `regression_*`).
  - O que fazer: ler um ou mais `.jsonl` e imprimir, por conjunto: duelos, vitória de quem começa (com IC 95% de Wilson), vitória por escolha de Guardião e Berserker, rodadas médias e, se receber um controle, a diferença pareada contra ele com IC (5.000 réplicas, semente fixa). Imprimir em formato de tabela Markdown.
  - Pronto quando: sobre os `.jsonl` existentes reproduz 44,87% e 42,4% de quem começa, Guardião 44,45% e 49,51%, Berserker 60,11% e 55,55%, e rodadas 5,917 e 6,191 (as diferenças pareadas coincidem com as de `resultados-do-balanceamento.md`).
- [x] **3. Etapa 1: triagem**
  - Rodar as 7 variantes da tabela, 500 duelos cada, semente `20261201`, com o comando de `resultados-do-balanceamento.md` mais as opções novas. Antes, medir o tempo de um lote e anotar no "Resultado".
  - Pronto quando: os 7 `.jsonl` existem, todos com 500 duelos e nenhum sem vencedor, e a tabela da triagem está no "Resultado".
- [x] **4. Etapa 2: confirmação (ajustada, sem simulação nova)**
  - Analisar, com `tests/analyze_balance.gd`, os duelos já concluídos das duas candidatas contra `esc2-oficial`, pareando por índice (ver "Ajuste de escopo"). Registrar no "Resultado" o número de duelos por comparação.
  - Pronto quando: cada candidata tem a análise por classe, por rodadas e por quem começa, feita contra `esc2-oficial`, sem nenhum processo de simulação aberto.
- [x] **5. Etapa 3: draft contra aleatório (não medida, por custo)**
  - Não executar. Registrar no "Resultado": "não medida, por custo".
  - Pronto quando: a lacuna está registrada no "Resultado" e na seção de resultados.
- [x] **6. Escrever o resultado**
  - Arquivos: `docs/specs/resultados-do-balanceamento.md` (nova seção "Escudo +2 e compensação do segundo time"), `docs/ROADMAP.md` (marcar o item da Fase 2).
  - O que fazer: tabela com todas as variantes (duelos, quem começa com IC, Guardião, Berserker, rodadas), os comandos para reproduzir e uma **recomendação curta** (3 a 5 linhas): manter, rever o bônus e como, ou nada a mudar. Não alterar as seções existentes do arquivo.
  - Pronto quando: a seção existe, os números batem com a saída do script de análise e o roadmap está marcado.
- [x] **7. Rodar a suíte de regressão** (comando em `docs/REGRESSAO.md`) e corrigir o que falhar. Conferir com `git diff -- scripts/game_data.gd` que o arquivo não mudou.
  - Pronto quando: passam os 36 scripts do Godot e a verificação B15, e `game_data.gd` está sem alterações.

## Como testar no Godot

Não há mudança visível no jogo. Para conferir:

1. Abrir o `project.godot` no Godot 4.7 e apertar F5; jogar um duelo contra a IA. O segundo time deve começar com 3 de ouro, 2 diamantes e uma puxada extra, e curar 40 PV de guerreiro no primeiro turno (iguais a antes).
2. Reproduzir uma variante pela linha de comando, por exemplo:

```powershell
& "<godot.exe>" --headless --path . --max-fps 1000 --script res://tests/sim_balance.gd -- escudo 500 20261201 --segundo-time ouro=3,diamantes=2,puxada=1,cura=0 --rotulo esc2-sem-cura
```

## Resultado (preenchido pelo Executor)

- Tarefas concluídas: 1 e 2 verificadas. Retirados apenas `rotulo` e `second_team`, os 500 duelos sem opções ficaram idênticos byte a byte aos de `2a70bc1` (cópia isolada anterior à implementação). A análise reproduziu as taxas, médias e diferenças pareadas pontuais históricas. `regression_first_team.gd` passou.
- Tempo de um lote de 500 duelos: **17 min 58,934 s** de tempo de parede para `referencia 500 20261201`, no Godot 4.7.2 headless com `--max-fps 1000`. Foram 500 duelos com vencedor.
- Triagem (etapa 1): 3.500 duelos na semente `20261201`, todos com vencedor.

| Conjunto | Duelos | Quem começa (IC 95% Wilson) | Guardião | Berserker | Rodadas |
| --- | ---: | ---: | ---: | ---: | ---: |
| ref-esc1 | 500 | 46,20% (41,88%–50,58%) | 45,08% | 58,01% | 5,618 |
| esc2-oficial | 500 | 46,80% (42,47%–51,18%) | 49,81% | 53,77% | 5,898 |
| esc2-economia-menor | 500 | 49,80% (45,44%–54,17%) | 50,88% | 52,08% | 5,848 |
| esc2-sem-puxada | 500 | 50,20% (45,83%–54,56%) | 50,57% | 51,76% | 6,006 |
| esc2-cura-metade | 500 | 48,60% (44,25%–52,97%) | 50,57% | 51,84% | 5,920 |
| esc2-sem-cura | 500 | 50,40% (46,03%–54,76%) | 50,50% | 51,84% | 5,696 |
| esc2-sem-bonus | 500 | 63,40% (59,09%–67,51%) | 45,92% | 53,45% | 5,746 |

- Candidatas e confirmação (etapa 2): as cinco reduções atingiram o piso de 45% na triagem. `esc2-economia-menor` (49,80%) e `esc2-sem-puxada` (50,20%) passaram para confirmação por serem as duas primeiras na ordem de prioridade do plano.
- Confirmação parcial com pareamento pela semente do lote e pelo índice do duelo. Foram conferidos a semente de cada duelo, as formações, os campeões e quem começou. Nenhuma simulação foi executada após a aprovação do ajuste.

| Candidata | Duelos por semente | Pares (n) | Quem começa (IC 95% Wilson) | Guardião | Berserker | Rodadas | Δ rodadas vs. Escudo +1 (IC 95%) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `esc2-economia-menor` | 500 + 326 + 323 | 1.149 | 49,35% (46,46%–52,24%) | 49,85% | 52,79% | 5,969 | +0,279 (+0,177 a +0,384) |
| `esc2-sem-puxada` | 500 + 333 + 336 | 1.169 | 48,08% (45,22%–50,94%) | 50,19% | 52,83% | 6,009 | +0,326 (+0,222 a +0,430) |

| Candidata vs. `esc2-oficial` | Pares (n) | Δ quem começa (p.p.) | Δ Guardião (p.p.) | Δ Berserker (p.p.) | Δ rodadas |
| --- | ---: | ---: | ---: | ---: | ---: |
| `esc2-economia-menor` | 1.149 | +4,09 (+1,04 a +7,22) | +0,62 (−1,01 a +2,23) | −1,59 (−3,44 a +0,28) | +0,004 (−0,084 a +0,091) |
| `esc2-sem-puxada` | 1.169 | +2,99 (−0,60 a +6,67) | +0,74 (−1,19 a +2,68) | −1,42 (−3,61 a +0,80) | +0,048 (−0,060 a +0,156) |

- As duas amostras parciais atendem aos quatro critérios pontuais da etapa 2. Economia menor tem prioridade no plano e seu intervalo pareado para quem começa fica acima de zero. Para sem puxada, o intervalo pareado inclui zero e o limite inferior de Wilson fica a 0,22 p.p. do piso. O efeito dessa redução segue incerto.
- Etapa 3, draft contra aleatório: **não medida, por custo**. Fica pendente com o Planejador. Manter Escudo +1 e a compensação oficial enquanto a validação de adoção estiver pendente. Economia menor tem prioridade se o teste for retomado.
- Relatório publicado no repositório, com as tabelas e os comandos de reprodução conferidos sobre os arquivos gravados. Avaliação marcada no roadmap. [Resultados do balanceamento](../specs/resultados-do-balanceamento.md#escudo-2-e-compensação-do-segundo-time).
- Testes: passaram os 36 scripts de regressão do Godot e a verificação B15. `git diff -- scripts/game_data.gd` ficou vazio.
- Correções da rodada 1: `--segundo-time` sem `--rotulo` agora é rejeitado antes de abrir a saída. A verificação retornou código 1, sem criar JSONL e com os hashes históricos preservados. O comando acrescentado ao relatório reproduziu os dois controles completos, com 1.500 duelos por conjunto, lendo os arquivos gravados.
- Dúvidas ou desvios do plano:
  - O arquivo histórico da primeira semente já divergia na versão anterior à implementação. Os controles foram refeitos nas três sementes conforme a alternativa da etapa 2.
  - O bootstrap reproduziu as diferenças pontuais históricas. As extremidades dos intervalos variam com o gerador de números aleatórios e, para rodadas, com o uso do bootstrap no lugar do intervalo anterior de desvios pareados.
  - Nos controles refeitos, `esc2-oficial` atingiu os quatro critérios pontuais da etapa 2. A vitória de quem começa foi de 45,13% (IC 95% de 42,63% a 47,66%). O plano reserva a seleção às variantes que reduzem a compensação. Fica em aberto se o controle oficial justificaria uma validação própria.

## Revisão (preenchida pelo Revisor)

- Rodada: 1
- Veredito: **reprovado**

### Problemas encontrados

1. **O simulador pode sobrescrever os dados históricos.** Em `tests/sim_balance.gd:34`, `--segundo-time` é aceito sem `--rotulo`. Nesse caso, `FileAccess.WRITE` abre o mesmo caminho da variante antiga. Por exemplo, `escudo 500 20261201 --segundo-time ouro=2,diamantes=1,puxada=1,cura=4` truncaria o arquivo existente `.godot/balance-escudo-20261201.jsonl`, usado na conferência histórica da tarefa 2.
2. **Falta o comando dos controles completos.** A seção de reprodução de `docs/specs/resultados-do-balanceamento.md` cobre a triagem e os subconjuntos pareados, mas as duas linhas de 1.500 duelos exigem reunir as três sementes completas de `ref-esc1` e `esc2-oficial`. Conferi essas linhas com uma chamada adicional ao analisador.

### O que o Executor precisa corrigir

1. Exigir `--rotulo` quando `--segundo-time` for informado, com erro antes de abrir a saída, e documentar a exigência. Preservar o caminho histórico das chamadas antigas sem as opções novas. Verificar a rejeição com argumentos inválidos, sem rodar duelos.
2. Incluir no relatório o comando para reproduzir as duas linhas dos controles completos a partir dos JSONL existentes.

### Verificações

- Os arquivos gravados reproduziram a triagem, as duas linhas dos controles completos e os resultados de **1.149** e **1.169** pares, incluindo os intervalos e as diferenças de duração. A análise parcial identifica economia menor como a candidata prioritária e registra o draft contra aleatório como não medido, por custo.
- Passaram os **36 testes de regressão** e o **B15**. A extração da cura inicial mantém a constante e a lógica original no jogo. `scripts/game_data.gd` e o GDD estão sem alterações.
- A revisão usou os duelos já gravados. Nenhuma simulação foi iniciada.

### Rodada 2

- Veredito: **aprovado**.
- A chamada com `--segundo-time` e sem `--rotulo`, limitada a um frame, foi rejeitada com o código 1 antes de abrir a saída. Nenhum JSONL foi criado e os hashes dos seis arquivos históricos ficaram iguais. As chamadas antigas continuam com os mesmos caminhos.
- O comando acrescentado ao relatório reproduziu os dois controles completos a partir dos arquivos gravados. Em 1.500 duelos por controle, quem começou venceu **44,13%** com Escudo +1 e **45,13%** com Escudo +2 e o bônus oficial.
- Os dois problemas da rodada 1 foram resolvidos. Os resultados parciais de 1.149 e 1.169 pares e as 36 regressões mais B15 foram conferidos na rodada 1. Nenhuma simulação foi iniciada nesta rodada. O draft contra aleatório segue não medido, por custo, conforme o escopo aprovado.
