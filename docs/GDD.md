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
| Guerreiro | Linha do meio | 6 | Fixos pela classe escolhida no draft (ver [Classes dos guerreiros](#classes-dos-guerreiros)) |
| Peão | Frente | começa com 4, máximo 8 | Vida 8, ATK 5, DEF 1, SPD 0 |

- **Guarda do campeão**: o campeão só pode ser atacado quando restam 3 guerreiros inimigos ou menos.

## Draft (escolha de personagens)

Antes de cada duelo, os dois lados escolhem seus personagens um de cada vez, reagindo às escolhas do adversário. O botão “Jogar novamente” inicia um novo draft no mesmo modo de jogo.

- **Quem começa**: decidido no cara ou coroa.
- **Ordem em serpente**: A escolhe 1, B escolhe 2, A escolhe 2, e assim por diante, para compensar a vantagem de escolher primeiro.
- **Campeão por último**: depois dos guerreiros, cada lado escolhe seu campeão como escolha final.
- **Compensação**: quem escolheu primeiro no draft joga em segundo na batalha, e recebe o bônus de quem joga em segundo (seção 6).

Implementado em 01/12/2026 (`scripts/draft_state.gd` e `scenes/draft.tscn`):

- As 5 classes ficam disponíveis para os dois lados. Cada lado pode ter no máximo **2 guerreiros da mesma classe** (`MAX_SAME_CLASS`).
- Ordem completa: A, B B, A A, B B, A A, B B, A nos guerreiros; depois o campeão de B e o de A. Os campeões podem se repetir entre os lados.
- Cada guerreiro escolhido ocupa a próxima posição livre do seu lado, da esquerda para a direita.
- Na tela, tocar numa carta mostra o detalhe e tocar de novo escolhe. Contra a IA, o jogador é sempre o Azul.
- A IA do draft responde ao que o adversário pegou, segundo o pedra-papel-tesoura das classes, e evita ficar sem Guardião ou Curandeiro.

## 4. Fluxo do turno

1. Início do turno: recarga da habilidade do campeão, escudo de Proteção, Regeneração e dano de Veneno.
2. O time ganha 2 puxadas de runa (máximo 3 guardadas). A partir da rodada 3, invoca 2 peões a cada 2 rodadas.
3. O jogador escolhe, na ordem que quiser, cada guerreiro e o campeão para agir uma vez.
4. Ao encerrar o turno, os peões atacam sozinhos alvos aleatórios, sem revide. Cada peão vai até a frente do alvo para golpear e retorna ao seu slot.
5. O outro time joga.

## 5. Combate

Inspirado em Battle for Wesnoth.

- **Prévia**: tocar num inimigo mostra quem golpeia primeiro e o dano de cada lado; tocar de novo confirma.
- **Animação do confronto**: depois da confirmação, as duas unidades vão ao centro. Cada unidade avança na hora do seu golpe, e quem sobrevive volta à formação. O duelo aguarda o fim da sequência antes de aceitar uma nova ação ou abrir o resultado.
- **Ordem**: quem tem mais SPD golpeia primeiro; empate favorece o atacante.
- **Revide**: se sobreviver e não estiver congelado, o outro golpeia de volta.
- **Contra-ataque extra**: depois da troca de golpes, se os dois sobreviveram e o defensor pode revidar, ele tem uma chance de golpear de novo. A chance é da classe (tabela das classes), e a runa Contra-ataque soma +15 pontos percentuais. O golpe extra conta como revide, então o bônus de +50% da runa Contra-ataque e o crítico também valem nele. Peões e campeões não fazem contra-ataque extra. A prévia mostra a chance e o dano do golpe extra, e a IA considera essa chance ao escolher quem atacar.
- **Dano**: ATK − DEF, mínimo 1.
- **Vitória**: derrotar o campeão inimigo.

## 6. Economia e recompensas

| Ação | Recompensa |
| --- | --- |
| Derrotar um peão | +2 ouro, +1 XP |
| Derrotar um guerreiro | +1 diamante, +3 XP |

Em um abate por Veneno, o guerreiro que aplicou o veneno ativo recebe o XP, inclusive se estiver na Forja. Uma nova aplicação de força igual ou maior assume o crédito. Uma aplicação mais fraca renova a duração e preserva o autor do veneno mais forte.

A derrota de um peão mostra uma moeda caindo na arena. A derrota de um guerreiro mostra um diamante. A animação indica o valor creditado no saldo no momento da derrota.

O primeiro time começa com 2 de ouro e 0 diamantes. Quem joga em segundo começa com 5 de ouro, 2 diamantes e uma puxada de runa adicional.
No primeiro turno do segundo time, seus guerreiros vivos recuperam até 4 PV.

## 7. Evolução dos guerreiros

Guerreiros sobem de nível com XP (níveis 1 a 4 com 0, 2, 5 e 9 de XP). Subir de nível só aumenta os slots de runa: 1, 2, 3 e 4.

## 8. Runas

Runas são tiradas do Saquinho de Runas: 2 puxadas por turno próprio, até 3 puxadas guardadas. Cada puxada mostra 3 runas aleatórias e diferentes; o jogador arrasta uma até um guerreiro e as outras são descartadas. Se fechar o painel sem escolher, as 3 opções ficam guardadas até ele equipar uma (não sorteia de novo). Só guerreiros equipam runas, sem repetir a mesma.

### Runas de efeito

| Runa | Efeito |
| --- | --- |
| Vampirismo | Cura metade dos PV efetivamente retirados pelo golpe direto, arredondada para baixo |
| Regeneração | Recupera 2 de vida no início de cada rodada |
| Contra-ataque | Ao revidar, multiplica o dano por 1,5 após a DEF e o piso de dano, antes do crítico. Soma +15 pontos percentuais à chance de contra-ataque extra |
| Proteção | Bloqueia o primeiro golpe recebido em cada rodada |
| Penetração | Ignora metade da DEF do alvo |
| Impacto Crítico | Soma 15 pontos percentuais à chance crítica do guerreiro e eleva o bônus de dano crítico a pelo menos +40% |

O crítico é sorteado no golpe que acerta. A prévia mostra o dano crítico possível e avisa quando ele muda o revide. O bônus vale para o dano do golpe direto. Reações, habilidades, veneno e ataques de peões seguem os próprios cálculos.

### Runas elementais e barra de reações

Elementos: Fogo, Gelo, Raio, Veneno, Terra, Vento, Luz, Trevas e Água. Cada golpe de um guerreiro com runa elemental põe 1 stack do elemento na **barra de 3 espaços** acima do alvo (o Mago põe 2). Quando a barra enche, ela **explode**, esvazia, e o stack que sobrar começa uma barra nova.

- **3 iguais → explosão do elemento**: o efeito base do elemento × 1,5.
- **2 + 1 → reação com nome**: cada elemento aplica a sua parte do efeito (2/3 e 1/3 de 1,5). Nos pares ★, os dois efeitos entram inteiros (× 1,5) e a reação aplica um efeito próprio.
- **3 diferentes → Ruptura Elemental**: 2 de dano por elemento diferente (6), ignorando DEF.
- **Transformação**: Fogo chegando numa barra que tem Gelo transforma o Gelo em Água, antes de contar a barra.
- A prévia do confronto avisa quando o golpe vai explodir a barra ("reação: Vapor") e mostra dano e quedas de vizinhos atingidos por Incêndio ou Eletrocussão.

| Elemento | Efeito base (força 1,0) | Explosão (3 iguais) |
| --- | --- | --- |
| Fogo | 6 de dano, ignora DEF | Inferno |
| Gelo | Congela: perde a próxima ação (só com força ≥ 0,5) | Prisão de Gelo |
| Raio | 4 de dano no alvo e 2 nos vizinhos | Tempestade |
| Veneno | 2 de vida por rodada, por 3 rodadas | Praga |
| Terra | −2 DEF | Terremoto |
| Vento | −2 SPD | Ciclone |
| Luz | Cura 6 do aliado mais ferido de quem atacou | Julgamento |
| Trevas | −2 ATK | Eclipse |
| Água | −1 DEF e −1 SPD | Maremoto |

Reações de par (2 + 1, a ordem não importa). ★ indica os pares com efeito próprio.

| | Gelo | Raio | Veneno | Terra | Vento | Luz | Trevas | Água |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **Fogo** | Choque Térmico | Plasma | Fumaça Tóxica | ★ Magma | ★ Incêndio | Chama Sagrada | Fogo Negro | ★ Vapor |
| **Gelo** | | Estilhaço | Geada Venenosa | Permafrost | Nevasca | Prisma | Inverno Eterno | ★ Glaciação |
| **Raio** | | | Neurotoxina | Magnetismo | Tempestade Seca | Relâmpago Divino | Raio Sombrio | ★ Eletrocussão |
| **Veneno** | | | | Pântano | Nuvem Tóxica | Purificação | Peste | Contaminação |
| **Terra** | | | | | Tempestade de Areia | Fortaleza | Abismo | ★ Lama |
| **Vento** | | | | | | Aurora | Vendaval Sombrio | Furacão |
| **Luz** | | | | | | | Crepúsculo | Bênção das Águas |
| **Trevas** | | | | | | | | Maré Negra |

| Par ★ | Efeitos a 1,5× | Efeito próprio provisório |
| --- | --- | --- |
| Magma (Fogo + Terra) | 9 de dano ignorando DEF e −3 DEF | O −3 DEF expira no fim do segundo turno seguinte do alvo (`STAR_MAGMA_DEBUFF_TURNS`). |
| Incêndio (Fogo + Vento) | 9 de dano ignorando DEF e −3 SPD | Os vizinhos do alvo na mesma linha recebem metade do dano de Fogo, 4,5 ignorando DEF (`STAR_INCENDIO_SPLASH_FRACTION`). |
| Vapor (Água + Fogo) | 9 de dano ignorando DEF, −1,5 DEF e −1,5 SPD | −1,5 ATK até o fim do próximo turno do alvo (`STAR_VAPOR_ATK_PENALTY`). Soma com Trevas. |
| Glaciação (Água + Gelo) | Congela, −1,5 DEF e −1,5 SPD | Depois que Glaciação congela, o alvo fica imune a novo congelamento na rodada da aplicação e nas duas rodadas seguintes (`STAR_GLACIACAO_IMMUNE_ROUNDS`). |
| Eletrocussão (Água + Raio) | 6 de dano no alvo, 3 nos vizinhos, −1,5 DEF e −1,5 SPD | Vizinhos na mesma linha com Água na barra recebem 6 em vez de 3 (`STAR_ELETROCUSSAO_SHOCK_FRACTION`). |
| Lama (Água + Terra) | −4,5 DEF e −1,5 SPD | Mais −1,5 SPD, totalizando −3 SPD até o fim do próximo turno do alvo (`STAR_LAMA_EXTRA_SPD_PENALTY`). |

Terra, Vento, Trevas e Água duram até o fim do próximo turno do alvo, com a duração de Terra ampliada no Magma. Uma nova explosão renova a duração e usa a penalidade nova. Renascer na Forja remove os estados elementais e preserva os bônus de atributo. Os valores da tabela estão em pontos base e as constantes ficam em `GameData`.

Decidido em 01/12/2026 depois de comparar, em 300 duelos cada, o sistema antigo (limite por elemento), a barra de 3 e a de 4. Com 3, 63% das reações são combinações com nome. Com 4, a Ruptura dominava (44%).

## 9. Campeões (provisórios)

Serão substituídos pelos campeões originais do Soul Forge. A habilidade começa com 2 rodadas de recarga.

| Campeão | Vida | ATK | DEF | SPD | Habilidade | Recarga |
| --- | --- | --- | --- | --- | --- | --- |
| Ares | 40 | 7 | 3 | 5 | Fúria da Guerra: guerreiros aliados ganham +2 ATK até o fim do turno | 4 |
| Fênix | 36 | 5 | 2 | 7 | Chamas da Renovação: cura 6 de todos os aliados | 4 |
| Merlin | 32 | 6 | 2 | 6 | Tempestade Arcana: 4 de dano (ignora DEF) em todos os peões e guerreiros inimigos | 5 |

## 10. Baús de power-up

Cada time pode abrir 1 baú por turno próprio. Ao abrir um baú, aparecem 3 opções de bônus de atributo. O jogador escolhe 1 para um peão, guerreiro ou campeão aliado. O campeão aceita Vida e DEF.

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

## Classes dos guerreiros

Cada guerreiro tem uma classe, escolhida no draft, com atributos fixos e uma passiva automática. Vida, ATK, DEF e SPD usam a escala `STAT_SCALE` no jogo. Os percentuais de crítico e de contra-ataque extra são atributos base independentes dessa escala. Os valores ficam em `GameData.CLASSES`.

| Classe | Sigla | Vida | ATK | DEF | SPD | Chance crítica | Bônus crítico | Contra-ataque extra | Passiva |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Guardião | GUA | 24 | 4 | 4 | 3 | 5% | +30% | 15% | **Escudo vizinho**: guerreiros aliados nas posições ao lado ganham +1 DEF. Dois Guardiões não somam. |
| Assassino | ASA | 14 | 8 | 1 | 9 | 10% | +40% | 5% | **Execução**: +2 ATK contra alvos com metade da vida ou menos. |
| Berserker | BER | 20 | 8,5 | 1 | 5 | 5% | +40% | 10% | **Fúria**: +2 ATK enquanto estiver com metade da vida ou menos. |
| Mago | MAG | 14 | 5 | 1 | 5 | 5% | +35% | 5% | **Arcano**: começa com 1 runa elemental aleatória (no slot inicial) e cada golpe aplica 2 stacks. |
| Curandeiro | CUR | 18 | 4 | 2 | 4 | 5% | +30% | 10% | **Prece**: no início de cada turno do seu time, cura 3 PV do aliado mais ferido (guerreiro ou campeão). |

- Pedra-papel-tesoura: Berserker vence o Assassino na troca de golpes; Assassino caça o Mago e o Curandeiro; Guardião segura o Berserker; Mago fura o Guardião com reações que ignoram DEF.
- A prévia do confronto já mostra o dano com as passivas.
- Simulação de 01/12/2026, 500 duelos IA contra IA com draft: quem joga primeiro venceu 51,8%. Vitória por escolha: Guardião 43,7%, Assassino 48,4%, Berserker 58,6%, Mago 51,4%, Curandeiro 48,1%. Contra um time sorteado, a IA de draft venceu 55,6%.

## Reações elementais (ideia do Igor)

Implementadas como a barra de 3 stacks da seção 8. A Água entrou como runa. Eletrocussão causa choque maior nos vizinhos com Água na barra, Vapor reduz ATK e Glaciação dá imunidade temporária a novo congelamento. A tabela da seção 8 descreve os seis pares ★.

## 12. Pontos em aberto

- [ ] Tema final e campeões originais (decidir com o irmão).
- [ ] Vários valores estão marcados como provisórios em `game_data.gd`.
