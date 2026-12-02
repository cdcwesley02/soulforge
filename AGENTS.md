# AGENTS.md — Soul Forge

Instruções para assistentes de IA e agentes de código que trabalham neste projeto. Ler este arquivo inteiro antes de alterar qualquer coisa.

## Visão geral do projeto

Soul Forge é um jogo mobile de estratégia tática por turnos, com elementos de RPG. Dois times se enfrentam numa arena, cada um com um campeão, 6 guerreiros e peões. A evolução acontece só durante o duelo, com runas e power-ups de atributo.

A fonte do design é o [docs/GDD.md](docs/GDD.md). Quando o código e o GDD divergirem, perguntar qual dos dois vale antes de mudar.

## Tecnologia

- Motor: Godot 4.7
- Linguagem: GDScript (não usar sintaxe do Godot 3)
- Plataforma alvo: celular (Android/iOS), em retrato (720×1280), com controles por toque

## Regras do jogo e sistemas atuais

- **Arquivos principais:**
  - `game.gd`: fluxo de turnos, combate, saquinho, baús, IA e interface.
  - `round_button.gd` e `choice_card.gd`: círculos da tela e cartas arrastáveis.
  - `unit.gd`: classe Unit.
  - `game_data.gd`: constantes de design e atributos de todas as unidades.
  - `battlefield.gd`: desenho do tabuleiro e toques nas unidades.
  - `menu.gd`: menu, modo de jogo e regras na interface.
  - `draft.gd` e `draft_state.gd`: tela e estado do draft (cara ou coroa, classes em serpente e campeões).
  - `game_config.gd`: autoload `GameConfig`, com o modo de jogo e os campeões escolhidos.
- **Formação:** campeão na retaguarda, 6 guerreiros na linha do meio e peões na frente (até 8; começa com 4). Times: Azul (0, embaixo) e Vermelho (1, em cima).
- **Draft e classes:** 5 classes com passiva (Guardião, Assassino, Berserker, Mago e Curandeiro), escolhidas em serpente com no máximo 2 da mesma classe por lado; os campeões são escolhidos no fim. Quem escolhe primeiro joga em segundo e recebe recursos extras e cura inicial (`SECOND_TEAM_*`).
- **Turnos:** cada lado joga o seu turno inteiro, e cada guerreiro age uma vez por turno, escolhendo quem enfrenta.
- **Combate estilo Wesnoth:**
  - Quem tem mais SPD golpeia primeiro; no empate, golpeia quem ataca.
  - O defensor revida se sobreviver e não estiver congelado.
  - Dano = ATK − DEF, com mínimo de `MIN_DAMAGE` (os atributos usam a escala ×10, `STAT_SCALE`).
  - Cada classe tem chance e bônus de crítico, e chance de contra-ataque extra depois da troca.
- **Campeão:**
  - Não ataca nem revida. Só usa a habilidade, que tem tempo de recarga. Por isso o ATK e o SPD dele hoje não têm efeito.
  - Só pode ser alvo quando restam 3 guerreiros inimigos ou menos (`CHAMPION_GUARD`).
  - Derrotar o campeão inimigo vence o duelo.
- **Forja:** um guerreiro derrotado volta depois de `WARRIOR_RESPAWN_TURNS` turnos do próprio time, e espera 1 turno a mais a cada nova morte. Volta com vida cheia e com as runas.
- **Peões:** atacam alvos aleatórios no fim do turno, e novos peões são invocados a cada rodada.
- **Recursos:** derrotar um peão dá ouro; derrotar um guerreiro dá diamantes.
- **Runas:**
  - De efeito: Vampirismo, Regeneração, Contra-ataque, Proteção, Penetração e Impacto Crítico.
  - Elementais com stacks no alvo: Fogo, Gelo, Raio, Veneno, Terra, Vento, Luz, Trevas e Água.
  - Reações: a barra tem 3 stacks. 3 iguais explodem o elemento, 2+1 dá uma reação com nome e 3 diferentes dão Ruptura. Fogo derrete Gelo em Água.
  - Saquinho de Runas: cada puxada mostra 3 runas aleatórias; o jogador arrasta uma até um guerreiro e as outras são descartadas.
- **Evolução:** guerreiros ganham XP ao derrotar inimigos. Subir de nível só aumenta os slots de runa (de 1 a 4).
- **Baús:** o Baú de Ouro e o Baú de Diamante oferecem 3 power-ups de atributo, e o jogador arrasta 1 até uma unidade sua. O de Diamante tem raridades melhores.
- **Tela de duelo:** o tabuleiro ocupa a tela inteira. Por cima ficam uma faixa fina no topo e círculos (`round_button.gd`): baús no canto inferior esquerdo, saquinho e encerrar turno no canto inferior direito, habilidade do campeão na lateral direita. Runas e power-ups são cartas (`choice_card.gd`) arrastadas até as unidades; o `battlefield.gd` recebe o drop. Imagens opcionais dos círculos ficam em `assets/ui/` (`saquinho.png`, `bau.png`, `encerrar_turno.png`, `habilidade_<campeão>.png`).
- **IA:** pontua cada confronto possível e escolhe o melhor; também puxa runas e abre baús.
- **Balanceamento:** todos os atributos ficam em `game_data.gd`, para serem fáceis de ajustar. Valores marcados como "provisório" ainda estão em ajuste. O estado atual das decisões e das métricas fica em `Projeto/Decisões e pendências.md` no cofre.
- **Campeões atuais (Ares, Fênix, Merlin) são provisórios** e serão substituídos por personagens próprios.

## Estrutura de pastas

- Raiz: `project.godot`, `AGENTS.md`, `CLAUDE.md`, `icon.svg` e as configurações do git e do editor.
- `scenes/`: cenas. `menu.tscn` é a cena principal; `draft.tscn` é o draft; `game.tscn` é o duelo.
- `scripts/`: scripts GDScript.
- `assets/`: imagens, sons e fontes. Hoje tem o tabuleiro Arena da Floresta.
- `docs/`:
  - `GDD.md`: documento de design, a fonte das regras.
  - `ROADMAP.md`: fases e tarefas, com o que já foi feito.
  - `bugs.md`: bugs e problemas de equilíbrio encontrados nos testes.
  - `REGRESSAO.md`: comando da suíte de testes e tabela de cobertura.
  - `specs/`: especificações e resultados (escala de atributos, atributos de combate, plano e resultados do balanceamento).
- `tests/`: testes de regressão e de funcionalidade, simulações e o caçador de bugs.

## Como rodar e testar

- **No editor:** abrir o `project.godot` no Godot 4.7 e apertar F5. O jogo abre no menu; dá para jogar contra a IA ou entre dois jogadores.
- **Executável do Godot (neste PC):** `C:\Users\Igor Miguel\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`.
- **Testes de regressão:** ficam em `tests/regression_*.gd`. Há um por bug (B1 a B27; o B8 está no teste do B1 e o B15 é `regression_b15.ps1`, que confere o índice do Git) e testes de funcionalidade (classes, passivas, draft, reações, crítico, contra-ataque, animações). Na execução de 01/12/2026 passaram os 36 scripts do Godot e a verificação B15. O comando para rodar todos e a tabela de cobertura estão em [docs/REGRESSAO.md](docs/REGRESSAO.md). Regras:
  - **Rode a suíte inteira depois de qualquer mudança de interface ou regra.** Uma reescrita da tela já reabriu bugs antigos.
  - Todo bug corrigido ganha um teste que protege o tipo de erro, não só o caso exato.
  - Prove o teste: recoloque o bug, veja o teste falhar e restaure o código.
  - Registre o bug em `docs/bugs.md` e no guia `Qualidade/Regressões.md` do cofre.
- **Outros scripts de teste** ficam fora da suíte: simulações (`sim_balance.gd`, `sim_critical.gd`, `sim_draft.gd`, este leva cerca de 11 minutos), duelos de comparação (`balance_duel.gd`, `crit_duel.gd`) e o caçador de bugs IA contra IA (`hunt_bugs.gd`). Também são `extends SceneTree`:

  ```powershell
  & "<godot.exe>" --headless --path . --max-fps 1000 --quit-after 3000 --script <caminho do script>
  ```

  - O script instancia `res://scenes/game.tscn`, define `GameConfig.champions` antes, e usa `ai_controls = [true, true]` para IA contra IA e `delay_scale = 0.0` para pular as esperas.
  - Para testar uma regra, montar a situação à mão (criar unidades com `Unit.make_warrior`) e chamar `engage()`, `preview()` e outras funções do `game.gd`.
- **Teste na janela:** o mesmo comando sem `--headless`. Para captura em resolução de celular, usar `--resolution 720x1280`.
- **Git:** o Git for Windows está instalado e no PATH, então use `git` direto. O Git do GitHub Desktop (`C:\Users\Igor Miguel\AppData\Local\GitHubDesktop\app-3.7.1\resources\app\git\cmd\git.exe`) continua funcionando e é o que o `docs/REGRESSAO.md` usa no B15. No PowerShell 5.1, passar mensagens de commit com `-F <arquivo>`, não com `-m` entre aspas.

## Padrões de código

- Seguir o guia de estilo oficial do GDScript.
- Usar tipagem estática sempre que possível.
- Arquivos e funções em snake\_case; classes em PascalCase.
- Preferir sinais (signals) para comunicação entre nós.
- Funções pequenas e com nomes claros.

## Como trabalhar comigo

- Responder em português.
- Explicar as mudanças de forma simples antes de alterar muitos arquivos.
- Não mudar o balanceamento dos personagens sem avisar.
- Ao criar algo novo, dizer como testar no editor do Godot.
- Commit e push: só no fechamento do fluxo do Maestri (seção abaixo) ou quando eu pedir.

## Fluxo Planejador, Executor e Revisor (Maestri)

O trabalho é dividido entre três agentes no Maestri, que se comunicam pela skill do Maestri:

1. **Planejador (Claude Code):** conversa com o Wesley ou o Igor, lê o cofre e o código e escreve o plano em `docs/planos/AAAA-MM-DD-nome.md`, seguindo `docs/planos/_modelo.md`. Não implementa código. Mostra um resumo e espera o humano aprovar. Com o plano aprovado, muda o status para "aprovado" e pede ao **Executor** que o execute.
2. **Executor (Codex):** executa as tarefas do plano em ordem, marca cada uma como `[x]`, roda a suíte de regressão e preenche a seção "Resultado". Não muda o escopo: se algo estiver errado ou ambíguo, registra a dúvida no "Resultado". Ao terminar, pede ao **Revisor** que revise o plano.
3. **Revisor (Codex):** não edita código. Compara o diff com o plano e o `AGENTS.md`, procura bugs, regras do GDD quebradas, testes faltando e mudanças fora do escopo. Registra a revisão no fim do plano, numa seção "Revisão", com o veredito **aprovado** ou **reprovado** e a lista de problemas.
   - Reprovado: pede ao Executor que corrija. No máximo 2 rodadas de correção; depois disso, avisa o Planejador, que leva o caso ao humano.
   - Aprovado: avisa o Planejador.
4. **Fechamento (Planejador):** com o plano aprovado pelo Revisor e a suíte passando:
   - atualiza o cofre (Histórico e Decisões);
   - muda o status do plano para "concluído";
   - faz o commit na branch atual com uma mensagem que cite o plano (no PowerShell 5.1, usar `git commit -F <arquivo>`);
   - roda `git pull --rebase` e depois `git push`. Nunca usar `--force`. Se houver conflito ou falha, parar e avisar o humano;
   - informa ao humano o que foi feito e como testar no Godot.

Painel: quando a nota **`painel-do-soul-forge`** (título "Painel do Soul Forge"; use esse nome do canvas na skill do Maestri) estiver conectada ao agente no Maestri, atualizar as linhas dela (plano atual, etapa, com quem está, última atualização e bloqueios) ao receber e ao passar o trabalho adiante, pela skill do Maestri. Manter o painel curto: substituir as linhas, sem acumular histórico. O registro detalhado fica no plano e no cofre.

Limites de custo (valem para o Executor e o Revisor):
- Antes de rodar uma simulação longa, estimar a duração e o número de duelos. Se passar de 10 minutos no total, parar e avisar o Planejador, que leva ao humano. Como referência, 500 duelos levam cerca de 18 minutos e 250 cerca de 9.
- Rodar cada simulação **uma vez**, com o tamanho de amostra do plano. Não repetir nem aumentar a amostra por conta própria; se o resultado for ambíguo, registrar isso no "Resultado" e parar.
- Rodar comandos longos com limite de tempo (por exemplo `--quit-after`) e nunca em laço aberto.
- Durante uma simulação, rodar o comando uma vez em segundo plano e esperar o fim sem consultar a tela ou a saída parcial; ler só o resultado final.
- Cada tarefa tem no máximo 2 tentativas de correção. Na terceira falha, parar e registrar o problema no plano.
- Ler só os arquivos necessários e não reler os que já leu. Ao passar de 30 minutos numa única tarefa sem terminar, registrar o ponto em que está no painel e avisar o Planejador.

Regras gerais:
- Só um agente edita código por vez na mesma pasta. Para trabalho em paralelo, usar um floor do Maestri (branch própria), com o plano commitado antes de criar o floor.
- Plano sem status "aprovado" não deve ser executado.
- Fora desse fluxo, não fazer commit nem push sem pedido.

## Cofre de contexto (segundo cérebro)

Cofre do Obsidian em `C:\Users\Igor Miguel\Documents\PROJECTS\Cofres de Contexto\Soulforge\soulforge`, fora do repositório. O índice é `Bem-vindo.md`.

- **Antes de começar uma tarefa:** ler `Bem-vindo.md` e `Projeto/Decisões e pendências.md`. Se a tarefa tocar em combate, interface ou testes, ler também o índice temático correspondente em `Índices/`.
- **Ler só o necessário:** não ler o cofre inteiro. Partir do `Bem-vindo.md` e dos índices e abrir apenas as notas ligadas à tarefa. Para siglas e termos (GUA, B14, D6, stack, par ★), consultar `Projeto/Glossário.md`.
- **Ao terminar uma tarefa:**
  - registrar a entrega com data em `Histórico/Histórico.md`;
  - atualizar `Projeto/Decisões e pendências.md`, que guarda o estado atual em três seções (Vigente, Em aberto, Em observação): **substituir** o item do sistema afetado pelo valor ou decisão mais recente, em vez de acrescentar um parágrafo no fim; a mudança com data vai para o `Histórico`;
  - quando houver um aprendizado reutilizável, criar uma nota em `Notas permanentes/` usando `Modelos/Modelo de nota permanente.md` e ligá-la à subseção certa de um índice em `Índices/` (não no fim da lista);
  - para bugs, manter `Qualidade/Regressões.md` junto com o `docs/bugs.md`.
- **Formato:** links internos do Obsidian (`[[Título da nota]]`); o título da nota é o identificador. Um link `[[Nome]]` aponta para o arquivo `Nome.md` em qualquer pasta do cofre; para abri-lo, procure o arquivo por esse nome.
- **Fontes oficiais:** em caso de divergência, valem o código, o `docs/GDD.md` e os testes. O cofre registra contexto e aprendizado e não substitui essas fontes.

## Roadmap

Ordem sugerida: primeiro um núcleo divertido e testável, depois conteúdo próprio, depois polimento e publicação.

O roadmap completo, com o que já foi feito, fica em [docs/ROADMAP.md](docs/ROADMAP.md). Bugs e problemas de equilíbrio ficam em [docs/bugs.md](docs/bugs.md). Ao concluir uma tarefa, marcar nos dois arquivos.

Fases: 1 — Núcleo estável · 2 — Personagens próprios · 3 — Arte e sensação · 4 — Progressão fora da partida · 5 — Publicação.
