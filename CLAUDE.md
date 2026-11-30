# CLAUDE.md

## Visão geral do projeto

Jogo mobile de batalha por turnos ambientado em um coliseu. O jogador enfrenta minions e um campeão que tem efeitos especiais e poderes que alteram a batalha.

## Tecnologia

- Motor: Godot 4.7
- Linguagem: GDScript (não usar sintaxe do Godot 3)
- Plataforma alvo: celular (Android/iOS), com controles por toque

## Regras do jogo

- Batalhas por turnos.
- 6 personagens jogáveis.
- 8 minions.
- 1 campeão com efeitos especiais e poderes que afetam a batalha.
- O balanceamento dos personagens é importante: manter os atributos (vida, ataque, defesa, velocidade) em arquivos de dados fáceis de ajustar.

## Sistemas atuais (código)

- **Arquivos principais**: `game.gd` (fluxo de turnos, combate, loja, IA, interface), `unit.gd` (classe Unit), `game_data.gd` (constantes de design), `battlefield.gd` (desenho do campo), `menu.gd`, `game_config.gd`.
- **Formação**: campeão na retaguarda, 6 guerreiros na linha do meio, peões na frente (até 8, começa com 4). Times: Azul (0, embaixo) e Vermelho (1, em cima).
- **Combate estilo Wesnoth**: quem tem mais SPD golpeia primeiro; o defensor revida se sobreviver e não estiver congelado. Dano = ATK − DEF (mínimo 1).
- **Guarda do campeão**: o campeão só pode ser alvo quando restam 3 guerreiros inimigos ou menos (`CHAMPION_GUARD`).
- **Peões**: atacam alvos aleatórios no fim do turno; novos peões são invocados a cada rodada.
- **Runas**: 5 de efeito (Vampirismo, Regeneração, Contra-ataque, Proteção, Penetração) e 8 elementais com stacks (Fogo, Gelo, Raio, Veneno, Terra, Vento, Luz, Trevas). Puxadas do Saquinho de Runas, 1 por rodada.
- **Evolução**: guerreiros ganham XP ao derrotar inimigos; subir de nível só aumenta os slots de runa (1 a 4).
- **Baús**: Baú de Ouro e Baú de Diamante oferecem 3 power-ups de atributo; o jogador escolhe 1.
- **IA**: pontua cada confronto possível e escolhe o melhor; também puxa runas e abre baús.
- **Campeões atuais (Ares, Fênix, Merlin) são provisórios** e serão substituídos por personagens próprios.
- Valores marcados como "provisório" em `game_data.gd` ainda estão em ajuste.

## Estrutura de pastas

- `scenes/` — cenas (.tscn)
- `scripts/` — scripts GDScript
- `data/` — atributos de personagens, minions e campeão (Resources .tres)
- `assets/` — imagens, sons e fontes

## Padrões de código

- Seguir o guia de estilo oficial do GDScript.
- Usar tipagem estática sempre que possível.
- Arquivos e funções em snake\_case; classes em PascalCase.
- Preferir sinais (signals) para comunicação entre nós.
- Funções pequenas e com nomes claros.

## Como trabalhar comigo

- Explique as mudanças de forma simples antes de alterar muitos arquivos.
- Não mudar o balanceamento dos personagens sem avisar.
- Ao criar algo novo, dizer como testar no editor do Godot.

## Roadmap

Ordem sugerida: primeiro um núcleo divertido e testável, depois conteúdo próprio, depois polimento e publicação.

O roadmap completo, com o que já foi feito, fica em `ROADMAP.md`. Bugs e problemas de equilíbrio ficam em `bugs.md`. Ao concluir uma tarefa, marcar nos dois arquivos.

Fases: 1 — Núcleo estável · 2 — Personagens próprios · 3 — Arte e sensação · 4 — Progressão fora da partida · 5 — Publicação.
