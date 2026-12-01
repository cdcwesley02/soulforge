# GDD — Soul Forge

Soul Forge é um jogo mobile de duelo tático por turnos, feito em Godot 4.7 por Wesley e seu irmão. Dois times se enfrentam em uma arena; vence quem derrotar o campeão adversário.

## 1. Visão geral

- **Gênero**: estratégia tática por turnos.
- **Plataforma**: celular (Android primeiro), controles por toque.
- **Modos**: jogador contra IA, e PvP online, cada jogador no seu próprio celular.
- **Partida**: um duelo curto; todos os bônus (runas, power-ups, níveis) valem só durante aquele duelo.
- **Escala dos atributos**: os números deste documento são valores base. No jogo, vida, ATK, DEF, SPD, dano, cura e bônus valem o valor base × `STAT_SCALE` (hoje 10, em `game_data.gd`). Exemplo: guerreiro com Vida 16–22 tem 160–220 em jogo.

## 2. Tema e mundo

Tema em definição: fantasia e mitologia. Uma opção em estudo é usar o folclore brasileiro com estilo de fantasia sombria e épica.

- Pergunta em aberto: só folclore brasileiro, ou misturar com outras mitologias?
- Os campeões atuais (Ares, Fênix, Merlin) são provisórios.

## 3. Formacão e unidades

Cada time tem três linhas no campo.

| Unidade | Posição | Quantidade | Atributos |
| --- | --- | --- | --- |
| Campeão | Retaguarda | 1 | Fixos por campeão + habilidade especial |
| Guerreiro | Linha do meio | 6 | Aleatórios: Vida 16–22, ATK 5–7, DEF 1–3, SPD 4–7 |
| Peão | Frente | começa com 4, máximo 8 | Vida 8, ATK 5, DEF 1, SPD 0 |

- **Guarda do campeão**: o campeão só pode ser atacado quando restam 3 guerreiros inimigos ou menos.

## Draft (escolha de personagens)

Antes de cada duelo, os dois lados escolhem seus personagens um de cada vez, reagindo às escolhas do adversário.

- **Quem começa**: decidido no cara ou coroa.
- **Ordem em serpente**: A escolhe 1, B escolhe 2, A escolhe 2, e assim por diante, para compensar a vantagem de escolher primeiro.
- **Campeão por último**: depois dos guerreiros, cada lado escolhe seu campeão como escolha final.
- **Compensação**: quem escolheu primeiro no draft joga em segundo na batalha.

## 4. Fluxo do turno

1. Início do turno: recarga da habilidade do campeão, escudo de Proteção, Regeneração e dano de Veneno.
2. O time ganha 2 puxadas de runa (máximo 3 guardadas). A partir da rodada 3, invoca 2 peões a cada 2 rodadas.
3. O jogador escolhe, na ordem que quiser, cada guerreiro e o campeão para agir uma vez.
4. Ao encerrar o turno, os peões atacam sozinhos alvos aleatórios, sem revide.
5. O outro time joga.

## 5. Combate

Inspirado em Battle for Wesnoth.

- **Prévia**: tocar num inimigo mostra quem golpeia primeiro e o dano de cada lado; tocar de novo confirma.
- **Ordem**: quem tem mais SPD golpeia primeiro; empate favorece o atacante.
- **Revide**: se sobreviver e não estiver congelado, o outro golpeia de volta.
- **Dano**: ATK − DEF, mínimo 1.
- **Vitória**: derrotar o campeão inimigo.

## 6. Economia e recompensas

| Ação | Recompensa |
| --- | --- |
| Derrotar um peão | +2 ouro, +1 XP |
| Derrotar um guerreiro | +1 diamante, +3 XP |

O primeiro time começa com 2 de ouro e 0 diamantes. Quem joga em segundo começa com 5 de ouro, 2 diamantes e uma puxada de runa adicional.
No primeiro turno do segundo time, seus guerreiros vivos recuperam até 4 PV.

## 7. Evolução dos guerreiros

Guerreiros sobem de nível com XP (níveis 1 a 4 com 0, 2, 5 e 9 de XP). Subir de nível só aumenta os slots de runa: 1, 2, 3 e 4.

## 8. Runas

Runas são tiradas do Saquinho de Runas: 2 puxadas por turno próprio, até 3 puxadas guardadas. Cada puxada mostra 3 runas aleatórias e diferentes; o jogador arrasta uma até um guerreiro e as outras são descartadas. Se fechar o painel sem escolher, as 3 opções ficam guardadas até ele equipar uma (não sorteia de novo). Só guerreiros equipam runas, sem repetir a mesma.

### Runas de efeito

| Runa | Efeito |
| --- | --- |
| Vampirismo | Cura metade do dano causado |
| Regeneração | Recupera 2 de vida no início de cada rodada |
| Contra-ataque | Ao revidar, causa +50% de dano |
| Proteção | Bloqueia o primeiro golpe recebido em cada rodada |
| Penetração | Ignora metade da DEF do alvo |

### Runas elementais

Cada golpe aplica 1 stack do elemento. Ao chegar no limite, o efeito ativa e o acúmulo reinicia.

| Elemento | Stacks | Efeito |
| --- | --- | --- |
| Fogo | 2 | Queimadura: 6 de dano, ignora DEF |
| Gelo | 3 | Congelamento: perde a próxima ação |
| Raio | 2 | Choque: 4 de dano no alvo e 2 nos vizinhos |
| Veneno | 2 | Envenenado: −2 de vida por rodada, por 3 rodadas |
| Terra | 2 | Quebra-armadura: −2 DEF |
| Vento | 2 | Desequilíbrio: −2 SPD |
| Luz | 2 | Bênção: cura 6 do aliado mais ferido |
| Trevas | 2 | Maldição: −2 ATK |

Terra, Vento e Trevas duram até o fim do próximo turno do alvo. Uma nova ativação do mesmo elemento renova a duração sem acumular a penalidade. Elementos diferentes podem ficar ativos ao mesmo tempo. Renascer na Forja remove essas penalidades e preserva os bônus de atributo.

## 9. Campeões (provisórios)

Serão substituídos pelos campeões originais do Soul Forge. A habilidade começa com 2 rodadas de recarga.

| Campeão | Vida | ATK | DEF | SPD | Habilidade | Recarga |
| --- | --- | --- | --- | --- | --- | --- |
| Ares | 40 | 7 | 3 | 5 | Fúria da Guerra: guerreiros aliados ganham +2 ATK até o fim do turno | 4 |
| Fênix | 36 | 5 | 2 | 7 | Chamas da Renovação: cura 6 de todos os aliados | 4 |
| Merlin | 32 | 6 | 2 | 6 | Tempestade Arcana: 4 de dano (ignora DEF) em todos os peões e guerreiros inimigos | 5 |

## 10. Baús de power-up

Cada time pode abrir 1 baú por turno próprio. Ao abrir um baú, aparecem 3 opções de bônus de atributo. O jogador escolhe 1 para uma unidade.

| Baú | Custo | Raridades possíveis |
| --- | --- | --- |
| Baú de Ouro | 3 ouro | Comum 100% |
| Baú de Diamante | 2 diamantes | Incomum 70%, Raro 25%, Épico 4%, Lendário 1% |

Bônus por raridade: Comum +1, Incomum +2, Raro +3, Épico +4, Lendário +6. Em Vida, o bônus vale 4 vezes mais.

## 11. Inteligência artificial

- Antes de atacar, a IA puxa as runas disponíveis, equipa nos guerreiros mais fortes e tenta abrir um baú, com preferência pelo de Diamante. O valor de um bônus de SPD aumenta quando ele muda a ordem de ataque contra guerreiros vivos.
- A cada ação, ela pontua todos os confrontos possíveis: dano causado menos dano sofrido, com bônus por derrotar unidades e grande bônus por derrotar o campeão.
- Usa a habilidade do campeão quando vale a pena (por exemplo, Fênix só quando o time perdeu 12 de vida ou mais).

## Ressurreição na Forja

Guerreiros derrotados voltam à batalha depois de algumas rodadas, renascidos na forja.

- O tempo de espera cresce a cada morte do mesmo guerreiro: 2 rodadas, depois 3, depois 4, e assim por diante.
- Isso evita partidas infinitas, já que o campeão só fica exposto com 3 guerreiros ou menos.

## Efeitos dos campeões (ideias)

Cada campeão terá uma aura passiva, sempre ativa, e uma habilidade ativa com recarga.

- **Arena em chamas**: todo peão perde 1 de vida no início de cada rodada.
- **Névoa densa**: o primeiro ataque de cada rodada sempre erra.
- **Tambores de guerra**: guerreiros aliados ganham +1 SPD.
- **Colheita de almas**: quando um guerreiro inimigo cai, o campeão recupera vida.

## Classes dos guerreiros (proposta)

Cada guerreiro terá uma classe, em vez de atributos totalmente aleatórios. As classes formam um pedra-papel-tesoura.

| Classe | Vida | ATK | DEF | SPD | Papel |
| --- | --- | --- | --- | --- | --- |
| Guardião | Alta | Baixo | Alta | Baixa | Aguenta golpes e protege o time |
| Assassino | Baixa | Alto | Baixa | Muito alta | Golpeia primeiro e elimina alvos frágeis |
| Berserker | Média | Muito alto | Baixa | Média | Troca golpes e vence no dano |
| Mago | Baixa | Médio | Baixa | Média | Acumula stacks elementais mais rápido |
| Curandeiro | Média | Baixo | Média | Média | Cura o aliado mais ferido |

- Guardião segura o Berserker; Assassino caça o Mago e o Curandeiro; Berserker derruba o Assassino na troca de golpes.
- Valores exatos de cada classe: a definir na planilha de balanceamento.

## Reações elementais (ideia do Igor)

Inspirado em Genshin Impact: elementos diferentes no mesmo alvo combinam e geram reações.

- **Novo elemento: Água**: efeito ao chegar em 5 stacks a definir.
- **Raio + Água**: o raio que acerta um alvo pula para os vizinhos que têm stacks de água.
- **Água + Gelo**: congelamento imediato.
- **Fogo + Vento**: o fogo se espalha para os vizinhos.
- **Fogo + Água**: vapor, o ATK do alvo diminui.
- **Terra + Água**: lama, o alvo perde SPD.

### Regras contra abuso

- A reação consume os stacks envolvidos; é preciso acumular de novo.
- Depois de congelado, o personagem fica imune a congelamento por 2 rodadas.

## 12. Pontos em aberto

- [ ] Tema final e campeões originais (decidir com o irmão).
- [ ] Vários valores estão marcados como provisórios em `game_data.gd`.
