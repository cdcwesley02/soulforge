# Spec: Atributos de combate (perfuração, crítico e contra-ataque)

- **Status:** Rascunho (ideia do Wesley, ainda sem decisões fechadas)
- **Autor:** Wesley, rascunho escrito com o Claude
- **Data:** 30/11/2026
- **Fase do roadmap:** Fase 2 — Personagens próprios (identidade dos guerreiros)

O protótipo implementado tem chance e dano crítico base por classe. A runa Impacto Crítico soma 15 pontos percentuais de chance e eleva o bônus de dano crítico a pelo menos +40%. A proposta original abaixo registra os valores em discussão na época. As regras atuais estão no [GDD](../GDD.md).

## 1. O que é e por que existe

Hoje o combate é só ATK − DEF e quem golpeia primeiro. Quatro atributos novos dariam
identidade aos guerreiros e mais escolhas ao jogador:

- **Perfuração:** ignora parte da DEF do alvo.
- **Chance de crítico:** probabilidade de o golpe ser mais forte.
- **Dano crítico:** quanto o golpe aumenta quando é crítico.
- **Chance de contra-ataque:** ligada ao revide do defensor (ver "Em aberto").

A ideia é que esses atributos pertençam às classes (Assassino, Berserker, Guardião...),
e não a todo guerreiro, para que cada classe seja diferente de jogar.

## 2. Regras (proposta, a confirmar)

Valores marcados como (provisório) entram em `game_data.gd`.

**Perfuração**
- O golpe ignora N pontos de DEF do alvo. Valor fixo, não percentual, porque a DEF é
  pequena (1 a 3). Exemplo inicial: Assassino com 1 (provisório).
- A DEF efetiva nunca fica abaixo de 0, e o dano mínimo continua sendo 1.
- Soma com a runa Penetração (metade da DEF)? A decidir. Ver "Em aberto".

**Crítico**
- Cada golpe tem uma chance de ser crítico (provisório: 20% no Assassino).
- Um crítico multiplica o dano final por (1 + dano crítico). Exemplo inicial: +50%.
- O resultado sempre arredonda para cima, para o crítico nunca valer o mesmo que o golpe normal.
- A chance máxima de crítico é 50% (provisório), para o resultado não virar loteria.
- Crítico vale em ataque e em revide.

**Contra-ataque**
- Implementado como contra-ataque extra: chance de o defensor golpear de novo depois da troca. Ver o GDD.

**Prévia do confronto**
- Mostra o dano normal e o dano em caso de crítico, com a chance. Exemplo:
  "−4 (crítico −6, 20%)".

## 3. Exemplos

Guerreiro Assassino (ATK 6, perfuração 1, crítico 20%, dano crítico +50%) ataca um
guerreiro inimigo com DEF 2:

1. DEF efetiva = 2 − 1 = 1.
2. Dano normal = 6 − 1 = 5.
3. Se for crítico: 5 × 1,5 = 7,5, arredondado para 8.
4. A prévia mostra "−5 (crítico −8, 20%)".

Mesmo golpe, mas contra DEF 1: a DEF efetiva é 0, o dano normal é 6 e o crítico é 9.

## 4. Como isso afeta o resto

- **GDD:** a seção 5 (Combate) e a seção 8 (runas de efeito) mudam. A prévia deixa de ser
  um número exato, o que contraria o que o `bugs.md` registra como verificado (a prévia
  bate com o resultado). Será preciso redefinir esse critério.
- **Runas:** a Penetração e o Contra-ataque já existem. Evitar duas coisas parecidas com
  nomes diferentes.
- **IA:** a pontuação de confrontos passa a usar o dano esperado (dano × chance).
- **Equilíbrio:** crítico dá aleatoriedade e pode piorar a vantagem de quem joga primeiro
  (D6). Medir antes e depois.
- **Dependência:** as classes dos guerreiros (proposta no GDD) vêm antes, porque
  são elas que recebem os atributos.

## 5. Como testar

- **Teste dirigido:** montar um Assassino contra DEF 2 e conferir DEF efetiva, dano normal,
  dano crítico e arredondamento. Repetir com DEF 0 e DEF 1.
- **Teste de chance:** 1.000 golpes com chance de 20%. A taxa de críticos deve ficar
  entre 17% e 23%.
- **Simulação IA contra IA:** 90 duelos antes e 90 depois. As taxas de vitória por campeão
  não devem se afastar mais de 5 pontos percentuais das atuais, e nenhum duelo pode travar.
- **No editor do Godot:** F5 → Jogar contra IA → tocar num inimigo e conferir se a prévia
  mostra o dano normal e o crítico.

## 6. Em aberto

- [ ] Os atributos vão para todos os guerreiros ou só para algumas classes? (Recomendação: só classes.)
- [x] O que significa "chance de contra-ataque"? **Decidido em 01/12/2026:** o revide continua garantido e,
  depois da troca, o defensor que sobreviveu tem chance de golpear de novo (contra-ataque extra).
  Valores por classe e a runa Contra-ataque (+15 p.p.) estão no [GDD](../GDD.md).
- [ ] Crítico aleatório ou por contador (todo 3º golpe é crítico)? O contador é
  previsível e combina com os stacks elementais.
- [ ] Perfuração substitui a runa Penetração, soma com ela ou a runa vira só um bônus?
- [ ] Como a prévia deve mostrar o crítico sem poluir a faixa (ver B5)?
- [ ] Campeões também terão esses atributos? Hoje eles não atacam nem revidam.

## 7. Arquivos que devem mudar

- `scripts/game_data.gd`: valores das classes e limites.
- `scripts/unit.gd`: novos atributos da unidade.
- `scripts/game.gd`: cálculo de dano, prévia, revide e pontuação da IA.
- `docs/GDD.md`: seções 5 e 8, e a de classes.
- `docs/ROADMAP.md` e `docs/bugs.md`.

## 8. Ao concluir

- [ ] Implementado
- [ ] Testado (simulação e editor)
- [ ] GDD atualizado
- [ ] ROADMAP e bugs.md marcados
