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
  - `menu.gd`: menu e escolha de campeão.
  - `game_config.gd`: autoload `GameConfig`, com o modo de jogo e os campeões escolhidos.
- **Formação:** campeão na retaguarda, 6 guerreiros na linha do meio e peões na frente (até 8; começa com 4). Times: Azul (0, embaixo, joga primeiro) e Vermelho (1, em cima).
- **Turnos:** cada lado joga o seu turno inteiro, e cada guerreiro age uma vez por turno, escolhendo quem enfrenta.
- **Combate estilo Wesnoth:**
  - Quem tem mais SPD golpeia primeiro; no empate, golpeia quem ataca.
  - O defensor revida se sobreviver e não estiver congelado.
  - Dano = ATK − DEF, com mínimo de 1.
- **Campeão:**
  - Não ataca nem revida. Só usa a habilidade, que tem tempo de recarga. Por isso o ATK e o SPD dele hoje não têm efeito.
  - Só pode ser alvo quando restam 3 guerreiros inimigos ou menos (`CHAMPION_GUARD`).
  - Derrotar o campeão inimigo vence o duelo.
- **Forja:** um guerreiro derrotado volta depois de `WARRIOR_RESPAWN_TURNS` turnos do próprio time, e espera 1 turno a mais a cada nova morte. Volta com vida cheia e com as runas.
- **Peões:** atacam alvos aleatórios no fim do turno, e novos peões são invocados a cada rodada.
- **Recursos:** derrotar um peão dá ouro; derrotar um guerreiro dá diamantes.
- **Runas:**
  - 5 de efeito: Vampirismo, Regeneração, Contra-ataque, Proteção e Penetração.
  - 8 elementais com stacks no alvo: Fogo, Gelo, Raio, Veneno, Terra, Vento, Luz e Trevas.
  - Saquinho de Runas: cada puxada mostra 3 runas aleatórias; o jogador arrasta uma até um guerreiro e as outras são descartadas.
- **Evolução:** guerreiros ganham XP ao derrotar inimigos. Subir de nível só aumenta os slots de runa (de 1 a 4).
- **Baús:** o Baú de Ouro e o Baú de Diamante oferecem 3 power-ups de atributo, e o jogador arrasta 1 até uma unidade sua. O de Diamante tem raridades melhores.
- **Tela de duelo:** o tabuleiro ocupa a tela inteira. Por cima ficam uma faixa fina no topo e círculos (`round_button.gd`): baús no canto inferior esquerdo, saquinho e encerrar turno no canto inferior direito, habilidade do campeão na lateral direita. Runas e power-ups são cartas (`choice_card.gd`) arrastadas até as unidades; o `battlefield.gd` recebe o drop. Imagens opcionais dos círculos ficam em `assets/ui/` (`saquinho.png`, `bau.png`, `encerrar_turno.png`, `habilidade_<campeão>.png`).
- **IA:** pontua cada confronto possível e escolhe o melhor; também puxa runas e abre baús.
- **Balanceamento:** todos os atributos ficam em `game_data.gd`, para serem fáceis de ajustar. Valores marcados como "provisório" ainda estão em ajuste.
- **Campeões atuais (Ares, Fênix, Merlin) são provisórios** e serão substituídos por personagens próprios.

## Estrutura de pastas

- Raiz: `project.godot`, `AGENTS.md`, `CLAUDE.md`, `icon.svg` e as configurações do git e do editor.
- `scenes/`: cenas. `menu.tscn` é a cena principal; `game.tscn` é o duelo.
- `scripts/`: scripts GDScript.
- `assets/`: imagens, sons e fontes. Hoje tem o tabuleiro Arena da Floresta.
- `docs/`:
  - `GDD.md`: documento de design, a fonte das regras.
  - `ROADMAP.md`: fases e tarefas, com o que já foi feito.
  - `bugs.md`: bugs e problemas de equilíbrio encontrados nos testes.

## Como rodar e testar

- **No editor:** abrir o `project.godot` no Godot 4.7 e apertar F5. O jogo abre no menu; dá para jogar contra a IA ou entre dois jogadores.
- **Executável do Godot (neste PC):** `C:\Users\Igor Miguel\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`.
- **Testes de regressão:** ficam em `tests/regression_bXX.gd`, um por bug (B1 a B7 hoje). O comando para rodar todos e a tabela de cobertura estão em [docs/REGRESSAO.md](docs/REGRESSAO.md). Regras:
  - **Rode a suíte inteira depois de qualquer mudança de interface ou regra.** Uma reescrita da tela já reabriu bugs antigos.
  - Todo bug corrigido ganha um teste que protege o tipo de erro, não só o caso exato.
  - Prove o teste: recoloque o bug, veja o teste falhar e restaure o código.
  - Registre o bug em `docs/bugs.md` e no guia `Qualidade/Regressões.md` do cofre.
- **Outros scripts de teste** (simulações, testes de regra) também são `extends SceneTree`:

  ```powershell
  & "<godot.exe>" --headless --path . --max-fps 1000 --quit-after 3000 --script <caminho do script>
  ```

  - O script instancia `res://scenes/game.tscn`, define `GameConfig.champions` antes, e usa `ai_controls = [true, true]` para IA contra IA e `delay_scale = 0.0` para pular as esperas.
  - Para testar uma regra, montar a situação à mão (criar unidades com `Unit.make_warrior`) e chamar `engage()`, `preview()` e outras funções do `game.gd`.
- **Teste na janela:** o mesmo comando sem `--headless`. Para captura em resolução de celular, usar `--resolution 720x1280`.
- **Git:** não está no PATH. Usar o do GitHub Desktop: `C:\Users\Igor Miguel\AppData\Local\GitHubDesktop\app-3.7.1\resources\app\git\cmd\git.exe`. No PowerShell 5.1, passar mensagens de commit com `-F <arquivo>`, não com `-m` entre aspas.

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
- Não fazer commit nem push sem eu pedir.

## Cofre de contexto (segundo cérebro)

Cofre do Obsidian em `C:\Users\Igor Miguel\Documents\PROJECTS\Cofres de Contexto\Soulforge\soulforge`, fora do repositório. O índice é `Bem-vindo.md`.

- **Antes de começar uma tarefa:** ler `Bem-vindo.md` e `Projeto/Decisões e pendências.md`. Se a tarefa tocar em combate, interface ou testes, ler também o índice temático correspondente em `Índices/`.
- **Ao terminar uma tarefa:**
  - registrar a entrega com data em `Histórico/Histórico.md`;
  - registrar decisões novas ou perguntas abertas em `Projeto/Decisões e pendências.md`;
  - quando houver um aprendizado reutilizável, criar uma nota em `Notas permanentes/` usando `Modelos/Modelo de nota permanente.md` e ligá-la a um índice;
  - para bugs, manter `Qualidade/Regressões.md` junto com o `docs/bugs.md`.
- **Formato:** links internos do Obsidian (`[[Título da nota]]`); o título da nota é o identificador.
- **Fontes oficiais:** em caso de divergência, valem o código, o `docs/GDD.md` e os testes. O cofre registra contexto e aprendizado e não substitui essas fontes.

## Roadmap

Ordem sugerida: primeiro um núcleo divertido e testável, depois conteúdo próprio, depois polimento e publicação.

O roadmap completo, com o que já foi feito, fica em [docs/ROADMAP.md](docs/ROADMAP.md). Bugs e problemas de equilíbrio ficam em [docs/bugs.md](docs/bugs.md). Ao concluir uma tarefa, marcar nos dois arquivos.

Fases: 1 — Núcleo estável · 2 — Personagens próprios · 3 — Arte e sensação · 4 — Progressão fora da partida · 5 — Publicação.
