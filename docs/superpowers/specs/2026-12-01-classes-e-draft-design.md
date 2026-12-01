# Classes dos guerreiros e draft em serpente — design

Data: 01/12/2026. Status: aprovado em 01/12/2026, com as passivas nas 5 classes.

## Intenção

Hoje cada guerreiro nasce com atributos sorteados, e o menu só escolhe o campeão. O objetivo é dar identidade aos guerreiros com classes e fazer os dois lados montarem o time antes do duelo, num draft em serpente, como descreve o GDD. É no draft que as classes ganham sentido: cada lado vê o que o outro pegou e responde.

Cobre dois itens da Fase 2 do `docs/ROADMAP.md`: "Implementar o draft do GDD" e "Fazer quem escolheu primeiro no draft jogar em segundo". Também avança "Dar identidade aos guerreiros".

## Objetivos

- Cinco classes de guerreiro com atributos fixos e uma passiva simples cada.
- Uma tela de draft entre o menu e o duelo: cara ou coroa, guerreiros em serpente e campeões no fim.
- Quem escolhe primeiro no draft joga em segundo no duelo, com a compensação atual (ouro, diamantes, puxada extra e cura inicial) indo para quem joga em segundo, seja Azul ou Vermelho.
- Funciona contra a IA e com 2 jogadores no mesmo celular.

## Fora do escopo

- Escolher em qual posição cada guerreiro fica. A escolha ocupa a próxima posição livre, da esquerda para a direita.
- Habilidades ativas de classe (com toque ou recarga). Todas as passivas são automáticas.
- Sprites ou arte por classe. A identificação é por sigla e cor do texto.
- PvP online.
- Mudar campeões, runas, baús ou peões.

## O que seria um fracasso mesmo funcionando

- Uma classe que domina: o draft vira "pegue 2 Berserkers sempre".
- Passivas que o jogador não consegue prever. A prévia do confronto precisa mostrar o dano já com as passivas.
- O draft demorar mais que o próprio duelo. A meta é menos de 1 minuto contra a IA.

## Classes

Valores base. No jogo, multiplicados por `STAT_SCALE` (10), como todos os atributos.

| Classe | Sigla | Vida | ATK | DEF | SPD | Passiva |
| --- | --- | --- | --- | --- | --- | --- |
| Guardião | GUA | 24 | 4 | 4 | 3 | **Escudo vizinho**: guerreiros aliados nas posições ao lado ganham +1 DEF. Dois Guardiões não somam no mesmo vizinho. |
| Assassino | ASA | 14 | 8 | 1 | 9 | **Execução**: +2 ATK contra alvos com metade da vida ou menos. |
| Berserker | BER | 20 | 9 | 1 | 5 | **Fúria**: +2 ATK enquanto estiver com metade da vida ou menos. |
| Mago | MAG | 14 | 5 | 1 | 5 | **Arcano**: começa com 1 runa elemental aleatória equipada (ocupa o slot inicial) e cada golpe aplica 2 stacks em vez de 1. |
| Curandeiro | CUR | 18 | 4 | 2 | 4 | **Prece**: no início de cada turno do seu time, cura 3 PV do aliado mais ferido (guerreiro ou campeão). |

Para comparar: o guerreiro sorteado de hoje tem em média Vida 19, ATK 6, DEF 2 e SPD 5,5.

Pedra-papel-tesoura, conferido na conta de ATK − DEF:

- **Berserker vence o Assassino na troca**: o Assassino golpeia primeiro (7 de dano), o Berserker responde com 8. No segundo confronto, o Berserker já está com metade da vida e chega a 10 por golpe, derrubando o Assassino.
- **Assassino caça Mago e Curandeiro**: com SPD 9, golpeia primeiro. O primeiro golpe deixa o Mago com 7 de 14 (metade), e o segundo, já com Execução, o derruba. O Curandeiro cai em 3 golpes.
- **Guardião segura o Berserker**: recebe 5 por golpe com 24 de vida, e protege os vizinhos. Contra peões, só sofre o dano mínimo.
- **Mago pune o Guardião**: as reações elementais ignoram DEF.
- **Curandeiro** é suporte: luta mal, mas mantém o time de pé ao longo do duelo.

Os números são o ponto de partida. A simulação IA contra IA (abaixo) decide os ajustes, e só os números mudam, não as regras. Os confrontos acima são a intenção de cada classe e a base da pontuação da IA no draft. Um teste de duelo um contra um, sem runas, confere os três primeiros. Se um ajuste quebrar um deles, ajuste outro número em vez de aceitar a quebra.

### Regras das passivas

- Todas entram no cálculo usado pela prévia, pelo golpe e pela IA, para que a prévia nunca minta.
- "Metade da vida ou menos" usa a vida atual contra a vida máxima no momento do golpe.
- Escudo vizinho vale para os guerreiros vivos nas posições `slot ± 1` do mesmo time. Se o Guardião cair, o bônus some.
- Arcano: o Mago pode ganhar outras runas por nível. Toda runa elemental dele aplica 2 stacks. Renascer na Forja mantém as runas.
- Prece é aplicada junto com os outros efeitos de início de turno (Regeneração, veneno). Com vários Curandeiros, cada um cura separadamente, e cada cura vai para o aliado mais ferido naquele momento.

## Draft

### Ordem

1. **Cara ou coroa**: sorteio aleatório, mostrado na tela ("Vermelho escolhe primeiro e joga em segundo"). Contra a IA, o lado do jogador continua sendo o Azul, embaixo. O sorteio decide só quem escolhe primeiro.
2. **Guerreiros em serpente**, A sendo quem ganhou o sorteio: A, B B, A A, B B, A A, B B, A. São 12 escolhas, 6 por lado.
3. **Campeões no fim**: B escolhe, depois A.

### Regras

- As 5 classes estão sempre disponíveis para os dois lados. Um lado pode ter no máximo **2 guerreiros da mesma classe**.
- Os campeões continuam podendo se repetir entre os lados, como hoje.
- Cada guerreiro escolhido ocupa a próxima posição livre do seu lado, da esquerda para a direita.
- Não dá para desfazer uma escolha.

### Tela

Retrato, 720 × 1280, no mesmo estilo do menu.

```
┌────────────────────────────┐
│ Vermelho  [GUA][ASA][ ]... │  ← 6 posições + campeão do Vermelho
│            Campeão: ?      │
│                            │
│   Vez do Azul — 2 escolhas │
│ ┌──────┐┌──────┐┌──────┐   │
│ │Guard.││Assas.││Bers. │   │  ← cartas das classes (ou dos campeões
│ └──────┘└──────┘└──────┘   │     na fase final). A carta de uma
│ ┌──────┐┌──────┐           │     classe já no limite fica apagada.
│ │Mago  ││Cura. │           │
│ └──────┘└──────┘           │
│  [ detalhe da carta tocada ]│  ← atributos e passiva
│                            │
│ Azul     [BER][ ][ ]...    │  ← 6 posições + campeão do Azul
│            Campeão: ?      │
└────────────────────────────┘
```

- Tocar numa carta mostra o detalhe. Tocar de novo na mesma carta confirma, como na prévia do duelo.
- A carta do campeão mostra só PV, DEF e habilidade (regra do B4).
- Contra a IA, as escolhas dela aparecem uma por vez, com uma pausa curta.
- Com 2 jogadores, o título mostra a vez e a cor do lado, como o menu faz hoje.

### IA no draft

Para cada classe disponível, pontua o quanto ela responde às classes que o adversário já tem, segundo o pedra-papel-tesoura acima, e soma um bônus para não ficar sem Guardião nem Curandeiro. Escolhe a melhor, com um pouco de aleatoriedade para não repetir sempre o mesmo time. No campeão, escolhe aleatoriamente, como hoje.

## Duelo

- O jogo deixa de assumir que o Azul começa. `GameConfig.first_team` diz quem joga primeiro no duelo, e esse lado é quem perdeu o sorteio.
- A rodada avança no início do turno de quem joga primeiro.
- O bônus de quem joga em segundo (+3 ouro, +2 diamantes, +1 puxada e cura de até 4 PV no primeiro turno) vai para `1 - first_team`.
- No tabuleiro, o guerreiro mostra a sigla da classe em vez de "G1". No registro, o texto continua citando o time ("ASA Azul enfrenta GUA Vermelho"). Quando houver duas unidades da mesma classe no mesmo lado, o texto precisa distingui-las (por exemplo, "ASA2 Azul").

## Abordagens consideradas

1. **Cena nova de draft entre o menu e o duelo (escolhida).** `scenes/draft.tscn` com `scripts/draft.gd` para a tela e `scripts/draft_state.gd` com as regras (ordem, limite por classe, IA). O resultado vai para o `GameConfig`. As regras ficam testáveis sem interface, e o `game.gd`, que já tem cerca de 1.200 linhas, não cresce com a tela.
2. **Draft dentro do `menu.gd`.** Menos arquivos, mas mistura duas telas grandes num script só e dificulta testar as regras isoladamente.
3. **Draft em cima do tabuleiro do duelo.** Ficaria bonito, com as posições se preenchendo na arena, mas enche ainda mais o `game.gd` e mistura dois estados de jogo diferentes.

A forma de implementar ficou a critério de quem constrói. Escolhida a 1.

## Onde mexer

| Arquivo | Mudança |
| --- | --- |
| `scripts/game_data.gd` | `CLASSES` com os atributos, a sigla, a cor e o texto da passiva. `MAX_SAME_CLASS := 2`. |
| `scripts/unit.gd` | `make_warrior(team, slot, class_id)`, campo `class_id`, rótulo pela sigla. |
| `scripts/draft_state.gd` (novo) | Ordem da serpente, de quem é a vez, limite por classe, resultado e IA do draft. |
| `scripts/draft.gd`, `scenes/draft.tscn` (novos) | Tela do draft. |
| `scripts/game_config.gd` | `warrior_classes` (6 classes por lado) e `first_team`. |
| `scripts/menu.gd` | O modo de jogo leva ao draft, e a escolha de campeão sai do menu. Atualizar o texto das regras. |
| `scripts/game.gd` | Montagem pelos dados do draft, `first_team`, passivas no cálculo de dano e defesa e no início do turno, e IA ciente das passivas. |
| `docs/GDD.md`, `docs/ROADMAP.md` | Tabela final das classes, regras do draft e itens marcados. |

## Como verificar

- **Testes automáticos novos**, no formato dos `tests/regression_*.gd`, que saem com 0 ou 1:
  - Ordem da serpente, limite de 2 por classe e campeões por último.
  - Cada passiva, na prévia e no golpe.
  - `first_team` = 1: o Vermelho joga primeiro e o Azul recebe o bônus.
- **Testes existentes**: os 7 continuam passando. O B3 e o B4 passam a valer para a sigla da classe e para a tela do draft.
- **Simulação**: pelo menos 500 duelos IA contra IA, com draft da IA dos dois lados. Metas:
  - Quem joga primeiro vence entre 45% e 55%.
  - Nenhuma classe tem taxa de vitória por escolha acima de 60%. A taxa é a soma, em todos os duelos, de quantas vezes a classe estava no time vencedor, dividida por quantas vezes foi escolhida.
  - Contra um time sorteado, o time da IA de draft vence mais da metade. O time sorteado respeita o limite de 2 por classe e recebe um campeão aleatório. Cada lado joga primeiro em metade dos duelos.

  Pode ajustar: os números da tabela de classes, os valores das passivas (+1 DEF, +2 ATK, 3 PV), `MAX_SAME_CLASS` e o bônus de quem joga em segundo (ouro, diamantes, puxada e cura inicial), como pede o item do D6 no roadmap. Registrar os valores finais no GDD e no `docs/bugs.md`. Se alguma meta não fechar depois de ajustar, entregar mesmo assim, com os números medidos e a meta que falhou registrados em Decisões e pendências. Isso não bloqueia a entrega.
- **Manual no celular**: o draft completo contra a IA em menos de 1 minuto, com as cartas e siglas legíveis.

## Decisões minhas para conferir

- Manter as 5 classes do GDD, em vez de criar uma sexta.
- Os números e as passivas da tabela.
- Limite de 2 por classe.
- A posição vem da ordem de escolha, sem arrumar a formação depois.
- O sorteio é automático: ninguém escolhe "cara" ou "coroa".
- Os campeões continuam podendo se repetir entre os lados.
- Se o equilíbrio não fechar, a entrega sai mesmo assim, com os números medidos registrados.
