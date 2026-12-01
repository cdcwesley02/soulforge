# Classes dos guerreiros e draft em serpente — plano de implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Guerreiros com 5 classes (atributos fixos + passiva) e uma tela de draft em serpente antes do duelo, em que quem escolhe primeiro joga em segundo.

**Architecture:** As regras do draft ficam numa classe pura (`DraftState`), testável sem interface. Uma cena nova (`draft.tscn`) desenha a tela e grava o resultado no autoload `GameConfig`. O `game.gd` lê do `GameConfig` as classes e quem joga primeiro (`first_team`), e as passivas entram nas funções de dano e defesa que a prévia, o golpe e a IA já compartilham.

**Tech Stack:** Godot 4.7.2, GDScript. Testes headless com `extends SceneTree`.

**Spec:** `docs/superpowers/specs/2026-12-01-classes-e-draft-design.md`

## Global Constraints

- Todo atributo, dano e cura de classe é valor base × `GameData.STAT_SCALE` (10).
- Tabela de classes (base): Guardião 24/4/4/3, Assassino 14/8/1/9, Berserker 20/9/1/5, Mago 14/5/1/5, Curandeiro 18/4/2/4 (Vida/ATK/DEF/SPD). Siglas: GUA, ASA, BER, MAG, CUR.
- Passivas: Escudo vizinho +1 DEF; Execução +2 ATK contra alvo com `hp * 2 <= max_hp`; Fúria +2 ATK com `hp * 2 <= max_hp`; Arcano 1 runa elemental inicial + 2 stacks por golpe; Prece cura 3 PV do aliado mais ferido no início do turno do time.
- Ordem do draft (A = quem ganhou o sorteio): A, B, B, A, A, B, B, A, A, B, B, A; depois campeão de B, campeão de A.
- No máximo `MAX_SAME_CLASS := 2` guerreiros da mesma classe por lado.
- Quem joga primeiro no duelo: `first_team = 1 - first_picker`. O bônus de segundo time vai para `1 - first_team`.
- Contra a IA, o jogador é sempre o Azul (time 0, embaixo).
- A prévia nunca mente: a prévia, o golpe e a IA usam as mesmas funções de dano e defesa.
- A carta de campeão mostra só PV, DEF e habilidade (B4).
- Todo texto que cita duas unidades mostra o time (B3). Rótulo do guerreiro: sigla + posição ("ASA4").
- Testes novos se chamam `tests/regression_*.gd` para entrar no comando de `docs/REGRESSAO.md`, imprimem "X passou." e saem com 0, ou "X falhou: …" e saem com 1.
- Textos do jogo e dos documentos em português.

Comandos usados nos passos (PowerShell, na raiz do projeto):

```powershell
$godot = 'C:\Users\Igor Miguel\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
$git = 'C:\Users\Igor Miguel\AppData\Local\GitHubDesktop\app-3.7.1\resources\app\git\cmd\git.exe'
```

Rodar um teste: `& $godot --headless --path . --quit-after 3000 --script res://tests/<arquivo>.gd`. Rodar a suíte: o laço de `docs/REGRESSAO.md`.

Commits terminam com a linha `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. **Dois Guardiões vizinhos do mesmo guerreiro** dão só +1 DEF, não +2. Teste na Tarefa 2.
2. **Fúria depois do primeiro golpe**: o Berserker que cai abaixo da metade no primeiro golpe já revida com Fúria, e a prévia mostra esse revide. Teste na Tarefa 2.
3. **Mago congelando**: com Gelo (limite 3), 2 stacks por golpe não podem congelar um alvo já congelado nem deixar stacks "presos". Teste na Tarefa 2.
4. **Prece sem feridos**: com todos de vida cheia, nada é curado e nenhum aviso de "+30" aparece. Teste na Tarefa 2.
5. **Tocar várias vezes rápido na carta durante a vez da IA** não pode fazer o jogador escolher pela IA nem pular a vez. Teste na Tarefa 5.

---

### Task 1: Classes nos dados e na montagem dos times

**Files:**
- Modify: `scripts/game_data.gd` (depois do bloco `# --- Guerreiros`)
- Modify: `scripts/unit.gd:37-48` (`make_warrior`), `scripts/unit.gd:81-87` (`short_label`)
- Modify: `scripts/game_config.gd`
- Modify: `scripts/game.gd:72-81` (`_setup_teams`)
- Modify: `tests/regression_b03.gd:23,38` (rótulos esperados)
- Test: `tests/regression_classes.gd` (novo)

**Interfaces:**
- Produces:
  - `GameData.CLASSES: Dictionary` → id → `{"name": String, "short": String, "hp": int, "atk": int, "def": int, "spd": int, "color": Color, "passive": String, "passive_desc": String}`, com ids `"guardiao"`, `"assassino"`, `"berserker"`, `"mago"`, `"curandeiro"`. Os atributos já vêm multiplicados por `STAT_SCALE`.
  - `GameData.MAX_SAME_CLASS := 2`.
  - Constantes das passivas: `GUARD_NEIGHBOR_DEF := 1 * STAT_SCALE`, `EXECUTE_ATK := 2 * STAT_SCALE`, `FURY_ATK := 2 * STAT_SCALE`, `MAGE_STACKS := 2`, `PRAYER_HEAL := 3 * STAT_SCALE`.
  - `GameData.CLASS_COUNTERS := {"berserker": ["assassino"], "assassino": ["mago", "curandeiro"], "guardiao": ["berserker"], "mago": ["guardiao"], "curandeiro": []}`.
  - `Unit.class_id: String`.
  - `Unit.make_warrior(p_team: int, p_slot: int, p_class: String) -> Unit`. `unit_name` = nome da classe. O Mago já sai com uma runa elemental aleatória equipada.
  - `Unit.short_label()` → para guerreiro, `"%s%d" % [sigla, slot + 1]` ("ASA4").
  - `GameConfig.warrior_classes: Array` → `[[6 ids], [6 ids]]`. O padrão, usado pelos testes que abrem o duelo direto, é `["guardiao", "assassino", "berserker", "mago", "curandeiro", "berserker"]` para os dois lados.
  - `GameConfig.first_team: int = 0`, usado na Tarefa 3.

- [ ] **Step 1: Escrever o teste `tests/regression_classes.gd`**

O teste segue o formato do B3: abre `game.tscn` com `ai_controls = [false, false]` e `seed(5)`. Verifica:
- Para cada time e posição `i`, `units_of(team, WARRIOR)[i].class_id == GameConfig.warrior_classes[team][i]`.
- O Assassino do Azul tem `max_hp == 140`, `atk == 80`, `defense == 10` e `spd == 90`. Conferir as 5 classes contra `GameData.CLASSES`.
- O Mago tem `runes.size() == 1`, e essa runa tem categoria `"elemental"`.
- As outras classes saem com `runes.is_empty()`.
- `short_label()` da posição 3 do Azul é `"MAG4"`, e `who()` dela é `"MAG4 Azul"`.

Ao final, imprime `"Classes passou."` ou `"Classes falhou: …"`.

- [ ] **Step 2: Rodar o teste e conferir que falha**

Run: `& $godot --headless --path . --quit-after 3000 --script res://tests/regression_classes.gd`
Expected: erro de compilação ou "Classes falhou" (`class_id` não existe).

- [ ] **Step 3: Implementar**

- Adicionar `CLASSES`, `MAX_SAME_CLASS`, as constantes das passivas e `CLASS_COUNTERS` em `game_data.gd`. Os textos de `passive_desc` seguem a coluna "Passiva" do spec e usam as constantes (como `RUNES` faz com `REGEN_HEAL`). Cores: Guardião `a0a7b4`, Assassino `c08cff`, Berserker `d23f5e`, Mago `7fd4ff` e Curandeiro `46c46e`.
- Remover `WARRIOR_HP`, `WARRIOR_ATK`, `WARRIOR_DEF` e `WARRIOR_SPD`. Antes, buscar no projeto se outro lugar usa essas constantes.
- Atualizar `make_warrior` e `short_label`. Para a runa do Mago, sortear entre os ids de `RUNES` com categoria `"elemental"`, usando `pick_random()`.
- Em `_setup_teams`, chamar `Unit.make_warrior(team, slot, GameConfig.warrior_classes[team][slot])`.
- No B3, trocar `"G4 Azul"`/`"G4 Vermelho"` por `blue.short_label() + " Azul"` e `red.short_label() + " Vermelho"`. As duas unidades têm o mesmo rótulo, e esse é justamente o caso que o teste protege.

- [ ] **Step 4: Rodar o teste novo e a suíte inteira**

Run: o teste do Step 2, depois o laço de `docs/REGRESSAO.md`.
Expected: "Classes passou.", e os 8 testes passam. Se o B2 ou o B7 falharem por causa de rótulos mais largos ("ASA4 · 2"), reduzir o texto do nível no `battlefield.gd:216` em vez de baixar o piso de fonte.

- [ ] **Step 5: Commit**

```powershell
& $git add scripts/game_data.gd scripts/unit.gd scripts/game_config.gd scripts/game.gd tests/regression_classes.gd tests/regression_b03.gd
& $git commit -m "Classes de guerreiro com atributos fixos" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 2: Passivas no combate

**Files:**
- Modify: `scripts/game.gd`, nas funções `calc_damage` (159), `_effective_attack` (170), `preview` (194), `_strike` (227), `_hit` (235), `_turn_start_effects` (419) e `_unit_status` (1268)
- Test: `tests/regression_passives.gd` (novo)

**Interfaces:**
- Consumes: `Unit.class_id` e as constantes de passiva da Tarefa 1.
- Produces:
  - `_effective_attack(u: Unit, target: Unit = null, u_hp: int = -1) -> int`. Soma a Fúria de Ares (como hoje), mais a Execução quando `u` é Assassino e o alvo está com metade da vida ou menos, mais a Fúria quando `u` é Berserker e `u_hp` (ou `u.hp`, se `u_hp` for -1) está com metade da vida ou menos.
  - `defense_of(u: Unit) -> int`. Devolve `u.effective_defense()`, mais `GUARD_NEIGHBOR_DEF` se houver pelo menos um Guardião aliado vivo em `slot ± 1` na linha dos guerreiros (o próprio Guardião não conta). Só vale para guerreiros.
  - `calc_damage(src: Unit, dst: Unit, counter: bool, src_hp: int = -1) -> int`, que usa `_effective_attack(src, dst, src_hp)` e `defense_of(dst)`.

- [ ] **Step 1: Escrever `tests/regression_passives.gd`**

Abre `game.tscn` com `ai_controls = [false, false]`. Antes de cada caso, limpa `units` e monta as unidades à mão com `Unit.make_warrior`, zerando as runas para isolar o caso (exceto no caso do Mago). Assim o teste não depende do sorteio. Casos (valores × 10):
- **Escudo vizinho:** Azul com GUA na posição 1 e BER nas posições 0 e 2. `defense_of(BER posição 0) == 20`. Pôr um segundo GUA na posição 3: `defense_of` do BER na posição 2, que tem Guardiões dos dois lados, continua `== 20`. Com os Guardiões mortos (removidos de `units`), volta a `== 10`. Um Guardião não ganha o bônus de si mesmo.
- **Execução:** ASA Azul contra MAG Vermelho com vida cheia: `calc_damage == 70`. Com o MAG em 70/140: `calc_damage == 90`.
- **Fúria e prévia honesta:** BER Azul com 110/200 é atacado por ASA Vermelho, que golpeia primeiro com 70 e o deixa em 40. `preview(asa, ber)["second_dmg"]` é 100 (ATK 9 + 2, menos DEF 1). Depois de `engage(asa, ber)`, o ASA perdeu exatamente esses 100.
- **Matchups do spec**, um contra um, sem runas, alternando quem ataca a cada confronto até alguém cair: o BER vence o ASA; o ASA derruba o MAG em no máximo 2 golpes próprios. Para o GUA contra o BER, conferir só o dano por golpe: o GUA recebe 50.
- **Mago:** MAG com runa `"fogo"` golpeia uma vez um GUA sem runas: o alvo perde `max(10, 50 - 40) + 60 = 70`, e o stack de fogo volta a 0. Com a runa `"gelo"`: um golpe deixa 2 stacks, o segundo congela, e um terceiro golpe no alvo congelado não muda nada (`frozen` continua `true`, sem erro).
- **Prece:** um CUR Azul e um BER Azul com 100/200. Depois de `_turn_start_effects(0)`, o BER está com 130. Com todos de vida cheia, nenhum popup novo com "+30" em `field`.

Ao final, imprime `"Passivas passou."` ou `"Passivas falhou: …"`.

- [ ] **Step 2: Rodar o teste e conferir que falha**

Run: `& $godot --headless --path . --quit-after 3000 --script res://tests/regression_passives.gd`
Expected: "Passivas falhou" (`defense_of` não existe).

- [ ] **Step 3: Implementar as passivas em `game.gd`**

- `calc_damage`, `_hit` e `_unit_status` passam a usar `defense_of` em vez de `effective_defense`. `_strike` passa o alvo para `_effective_attack`.
- Em `preview`, o golpe de quem bate em segundo usa `calc_damage(second, first, second == def, second.hp - first_dmg)`.
- Em `_hit`, se o atacante for Mago, cada runa elemental aplica `_apply_stack` `GameData.MAGE_STACKS` vezes. Parar se o alvo morrer ou se o jogo acabar.
- Em `_turn_start_effects`, depois do laço atual, cada Curandeiro vivo do time cura `PRAYER_HEAL` do aliado (guerreiro ou campeão) com mais vida faltando, com popup. Não faz nada se ninguém estiver ferido.
- Em `_unit_status`, para guerreiro, acrescentar o nome da classe ("Assassino · ATK …").

- [ ] **Step 4: Rodar o teste novo e a suíte**

Expected: "Passivas passou.", e todos os testes da suíte passam.

- [ ] **Step 5: Commit**

```powershell
& $git add scripts/game.gd tests/regression_passives.gd
& $git commit -m "Passivas das classes no combate e na prévia" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 3: Quem joga primeiro vem do GameConfig

**Files:**
- Modify: `scripts/game.gd:16-22` (estado inicial), `63-69` (`_ready`) e `368-379` (`_start_turn`)
- Test: `tests/regression_first_team.gd` (novo)

**Interfaces:**
- Consumes: `GameConfig.first_team` (Tarefa 1).
- Produces: `var first_team: int` em `game.gd`, lido em `_ready`. `func _init_economy() -> void`, que dá o bônus de segundo time a `1 - first_team`.

- [ ] **Step 1: Escrever `tests/regression_first_team.gd`**

Com `GameConfig.first_team = 1`, abre o duelo com `ai_controls = [false, false]`, espera 2 frames e verifica:
- `current_team == 1` e `round_num == 1`.
- `gold == [5, 2]`, `diamonds == [2, 0]`. As puxadas: o Vermelho ganhou 2 no início do turno; o Azul tem 1 (o bônus) e ainda não começou turno.
- Depois de `end_turn()` e de esperar a fase dos peões (`delay_scale = 0`), `current_team == 0` e `round_num == 1`. Os guerreiros Azuis que estavam feridos antes de passar o turno recuperaram até 40 PV. Para isso, ferir um guerreiro Azul antes do `end_turn`.
- Depois de mais um `end_turn()`, `round_num == 2`.

No fim, restaurar `GameConfig.first_team = 0`. Imprime `"Primeiro turno passou."`.

- [ ] **Step 2: Rodar e conferir que falha**

Expected: "Primeiro turno falhou" (`current_team == 0`).

- [ ] **Step 3: Implementar**

- Tirar o bônus das declarações de `gold`, `diamonds` e `draws` e passar para `_init_economy()`, chamada em `_ready` antes de `_start_turn`.
- `_ready` chama `_start_turn.call_deferred(first_team)`.
- Em `_start_turn`, a rodada avança com `team == first_team`, e a cura inicial vale para `team != first_team and round_num == 1`.
- A mensagem do registro usa `TEAM_NAMES[team]` em vez de "Vermelho" fixo.

- [ ] **Step 4: Rodar o teste novo e a suíte**

Expected: "Primeiro turno passou.", e a suíte inteira passa (com o padrão `first_team = 0`, o comportamento antigo se mantém).

- [ ] **Step 5: Commit**

```powershell
& $git add scripts/game.gd tests/regression_first_team.gd
& $git commit -m "Duelo começa pelo time definido no draft" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 4: Regras e IA do draft (`DraftState`)

**Files:**
- Create: `scripts/draft_state.gd`
- Test: `tests/regression_draft.gd` (novo)

**Interfaces:**
- Consumes: `GameData.CLASSES`, `MAX_SAME_CLASS`, `CLASS_COUNTERS` e `CHAMPIONS`.
- Produces (`class_name DraftState extends RefCounted`):
  - `const ORDER := [0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0]`, relativo a quem escolhe primeiro (0 = A). `const CHAMPION_ORDER := [1, 0]`.
  - `var first_picker: int`, `var classes: Array = [[], []]`, `var champions: Array[String] = ["", ""]`, `var step := 0`.
  - `func _init(p_first_picker: int)`.
  - `func phase() -> String` → `"warriors"`, `"champions"` ou `"done"`.
  - `func current_team() -> int` → time real (0 Azul, 1 Vermelho), ou -1 quando acabou.
  - `func picks_left_in_turn() -> int` → quantas escolhas seguidas o time da vez ainda tem (1 ou 2).
  - `func can_pick_class(id: String) -> bool`, `func pick_class(id: String) -> bool`, `func pick_champion(id: String) -> bool`. As escolhas fora da fase, fora da vez ou acima do limite devolvem `false` e não mudam nada.
  - `func battle_first_team() -> int` → `1 - first_picker`.
  - `func ai_class(team: int) -> String`. Pontua cada classe permitida: +2 por classe do adversário que ela vence (`CLASS_COUNTERS`); −1,5 por classe do adversário que a vence; +1,5 se for Guardião e o time ainda não tiver Guardião, e o mesmo para o Curandeiro; mais `randf()`. Devolve a de maior pontuação.
  - `func ai_champion() -> String` → aleatório entre `CHAMPIONS`.
  - `func apply_to(config: Node) -> void` → grava `warrior_classes`, `champions` e `first_team` no autoload.

- [ ] **Step 1: Escrever `tests/regression_draft.gd`**

Não precisa de cena; usa só `DraftState`. Casos:
- Com `first_picker = 1`, a sequência de `current_team()` nas 12 escolhas de guerreiro é `[1,0,0,1,1,0,0,1,1,0,0,1]`. Os campeões vêm como `[0, 1]`, e depois `phase() == "done"` e `current_team() == -1`.
- `picks_left_in_turn()` vale 1 na primeira escolha, 2 na segunda e 1 na terceira.
- Depois de 2 Assassinos de um time, `can_pick_class("assassino")` é `false` para esse time e `true` para o outro. Um terceiro `pick_class("assassino")` devolve `false`.
- `pick_champion` durante a fase dos guerreiros devolve `false`, e `pick_class` durante a fase dos campeões também.
- `battle_first_team() == 0` quando `first_picker == 1`.
- **IA:** com o adversário tendo 2 Assassinos e seed fixa, `ai_class` devolve `"berserker"` em pelo menos 18 de 20 rodadas (com seeds diferentes). Em 200 drafts completos da IA contra ela mesma, nenhum time passa do limite e todos terminam com 6 classes e um campeão.
- `apply_to(GameConfig)` grava os três campos. Restaurar os padrões no fim.

Imprime `"Draft passou."`.

- [ ] **Step 2: Rodar e conferir que falha**

Expected: erro, porque `DraftState` não existe.

- [ ] **Step 3: Implementar `scripts/draft_state.gd`**

- [ ] **Step 4: Rodar o teste novo e a suíte**

Expected: "Draft passou.", e a suíte inteira passa.

- [ ] **Step 5: Commit**

```powershell
& $git add scripts/draft_state.gd tests/regression_draft.gd
& $git commit -m "Regras e IA do draft em serpente" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 5: Tela do draft e ligação com o menu

**Files:**
- Create: `scripts/draft.gd`, `scenes/draft.tscn` (mesmo formato mínimo do `menu.tscn`)
- Modify: `scripts/menu.gd` (remover `_build_pick`, `_show_pick`, `_pick_champion`, `pick_box`, `pick_title` e `picking_team`; `_choose_mode` leva ao draft; regras atualizadas)
- Modify: `tests/regression_b04.gd:51-62` (verificar as cartas de campeão do draft)
- Test: `tests/regression_draft_screen.gd` (novo)

**Interfaces:**
- Consumes: `DraftState` (Tarefa 4), `GameConfig.vs_ai`.
- Produces, em `draft.gd` (`extends Control`):
  - `var state: DraftState`, criado em `_ready` com `randi() % 2`.
  - `var ai_delay := 0.5` (os testes usam 0).
  - `var card_box: Container`, com uma `Button` por opção da fase atual.
  - `var pending_id := ""` → carta tocada uma vez, aguardando o segundo toque.
  - `func card_pressed(id: String) -> void` → primeiro toque mostra o detalhe; segundo toque na mesma carta escolhe. Não faz nada se a vez for da IA ou se a IA estiver jogando.
  - `func sides_text(team: int) -> String` → linha com as siglas escolhidas e o campeão do time (para teste e para a tela).
  - Ao terminar, chama `state.apply_to(GameConfig)` e muda para `res://scenes/game.tscn`.

Layout: seguir o esboço do spec. No topo, o Vermelho (siglas nas 6 posições e o campeão); no meio, o título da vez (cor do time, "Vez do Azul — 2 escolhas" ou "Sua vez" contra a IA) e as cartas; embaixo, o detalhe da carta tocada e o Azul. Antes da primeira escolha, um aviso por 1,5 s: "Cara ou coroa: <time> escolhe primeiro e joga em segundo". Fontes de pelo menos 22 px na viewport de 720 × 1280, e cartas com pelo menos 96 px de altura, como os botões do menu.

Carta de classe: `"%s (%s)\nVida %d · ATK %d · DEF %d · SPD %d\n%s: %s"`. Carta de campeão: `"%s (%s)\nPV %d  DEF %d\n%s: %s"`, no mesmo formato que o B4 já confere. A carta de uma classe no limite fica `disabled`.

- [ ] **Step 1: Escrever `tests/regression_draft_screen.gd`**

Com `GameConfig.vs_ai = true`, instancia `draft.tscn`, define `ai_delay = 0` e força `state = DraftState.new(0)` antes de adicionar à árvore (expor `func start(p_state: DraftState)` se o `_ready` sortear). Verifica:
- Um único `card_pressed("guardiao")` não escolhe nada, e dois escolhem. O Azul passa a ter `["guardiao"]`.
- **Toques durante a vez da IA:** logo depois da escolha do Azul, 5 chamadas de `card_pressed("mago")` não mudam `state.classes[0]` nem `state.step`.
- Escolhendo sempre a primeira carta habilitada até o fim, `GameConfig.warrior_classes[0].size() == 6`, `GameConfig.champions[0] != ""` e `GameConfig.first_team == 1`. Interceptar a troca de cena: expor `var auto_start := true` e defini-lo `false` no teste.
- Um terceiro Guardião do Azul aparece com `disabled == true`.

Imprime `"Tela do draft passou."`.

- [ ] **Step 2: Rodar e conferir que falha**

- [ ] **Step 3: Implementar `draft.gd`, `draft.tscn` e as mudanças no `menu.gd`**

No texto das regras, trocar o parágrafo da formação e o dos campeões por: draft em serpente, limite de 2 por classe, uma linha por classe com a passiva (gerada de `GameData.CLASSES`), e "quem escolhe primeiro joga em segundo".

- [ ] **Step 4: Atualizar o B4**

A parte do menu passa a instanciar `draft.tscn` com `ai_delay = 0` e `auto_start = false`, levar o draft até a fase dos campeões e conferir as cartas como hoje (linha 2 começa com "PV" e não tem ATK nem SPD; uma por campeão).

- [ ] **Step 5: Rodar os testes novos e a suíte**

Expected: "Tela do draft passou." e "B4 passou.", e a suíte inteira passa.

- [ ] **Step 6: Abrir no editor e jogar um draft**

Rodar com F5: menu → "Jogar contra IA" → draft completo → duelo com as siglas no tabuleiro. Conferir também com 2 jogadores. Registrar qualquer problema visual antes do commit.

- [ ] **Step 7: Commit**

```powershell
& $git add scripts/draft.gd scenes/draft.tscn scripts/menu.gd tests/regression_b04.gd tests/regression_draft_screen.gd
& $git commit -m "Tela de draft entre o menu e o duelo" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 6: Simulação, ajuste e documentação

**Files:**
- Create: `tests/sim_draft.gd`. Não começa com `regression_` para ficar fora da suíte.
- Modify, se a simulação pedir: os números de `scripts/game_data.gd` listados no spec.
- Modify: `docs/GDD.md` (seções 3, Draft, Classes e 6), `docs/ROADMAP.md` (Fase 2), `docs/bugs.md` (resultado da simulação), `docs/REGRESSAO.md` (tabela com os testes novos)
- Modify (cofre, fora do repositório): `Histórico/Histórico.md`, `Projeto/Decisões e pendências.md`, `Qualidade/Regressões.md`

**Interfaces:**
- Consumes: `DraftState.ai_class` e `ai_champion`, e `game.tscn` com `ai_controls = [true, true]` e `delay_scale = 0`.

- [ ] **Step 1: Escrever `tests/sim_draft.gd`**

Recebe por argumento a quantidade de duelos (padrão 500). Cada duelo:
1. Faz um draft da IA contra ela mesma, com sorteio de quem começa.
2. Aplica no `GameConfig`, abre o duelo, espera até `winner >= 0` (limite de 300 rodadas; acima disso, conta como empate) e libera a cena.

Imprime:
- A taxa de vitória de quem joga primeiro.
- A taxa de vitória por escolha de cada classe, como define o spec.
- Os empates.
- No modo `--vs-random`, a taxa de vitória da IA de draft contra um time sorteado. O time sorteado respeita o limite e tem campeão aleatório, e cada lado joga primeiro em metade dos duelos.

- [ ] **Step 2: Rodar 500 duelos**

Run: `& $godot --headless --path . --script res://tests/sim_draft.gd -- 500`, em segundo plano. Depois, a mesma coisa com `--vs-random`.
Expected (metas do spec):
- Quem joga primeiro vence entre 45% e 55%.
- Nenhuma classe passa de 60% de vitória por escolha.
- A IA de draft vence mais de 50% contra o time sorteado.

- [ ] **Step 3: Ajustar e repetir**

Mexer só no que o spec permite: os números das classes, os valores das passivas, `MAX_SAME_CLASS` e o bônus de segundo time. Um ajuste por vez, rodando de novo. Depois de cada ajuste, rodar `regression_passives.gd`, porque os matchups precisam continuar valendo. Se uma meta não fechar, parar e registrar os números medidos.

- [ ] **Step 4: Rodar a suíte inteira**

Expected: todos os `regression_*.gd` passam.

- [ ] **Step 5: Atualizar os documentos**

- **GDD:** a tabela final das classes no lugar da "proposta", a seção 3 sem os atributos aleatórios, e o draft descrito como implementado, com o limite de 2 por classe.
- **ROADMAP:** marcar os dois itens do draft e "Dar identidade aos guerreiros".
- **bugs.md:** o resultado da simulação na seção do D6.
- **REGRESSAO.md:** uma linha por teste novo.
- **Cofre:** a entrega no Histórico, os números finais e qualquer meta que não fechou em Decisões e pendências, e os testes novos em Regressões.

- [ ] **Step 6: Commit**

```powershell
& $git add tests/sim_draft.gd scripts/game_data.gd docs/GDD.md docs/ROADMAP.md docs/bugs.md docs/REGRESSAO.md
& $git commit -m "Simulação do draft e valores finais das classes" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```
