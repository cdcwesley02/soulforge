# Spec: Escala dos atributos (STAT_SCALE)

- **Status:** Implementada no código, falta validar (simulação e editor)
- **Autor:** Wesley, com o Claude
- **Data:** 30/11/2026
- **Fase do roadmap:** Fase 1 — Núcleo estável (prepara o crítico e a perfuração)

## 1. O que é e por que existe

Os atributos eram números muito pequenos (ATK 5–7, DEF 1–3). Percentuais não funcionam
neles: 25% de perfuração sobre DEF 2 dá 0,5, e o menor ajuste de equilíbrio é de 15% a 20%.
Esta mudança multiplica todos os valores de combate por um fator único, `STAT_SCALE`,
sem alterar o equilíbrio. Hoje o fator é 10.

## 2. Regras

- `GameData.STAT_SCALE` (hoje 10) multiplica vida, ATK, DEF, SPD, dano mínimo, danos e
  curas fixos e os bônus dos baús.
- Os números do GDD continuam sendo os valores **base**. O valor em jogo é base × `STAT_SCALE`.
- Os sorteios dos guerreiros continuam sorteando o valor base e multiplicam depois
  (`unit.gd`). A distribuição, inclusive a chance de empate de SPD, não muda.
- O multiplicador de vida dos baús (`CHEST_HP_MULT`, ×4) não muda: ele já é uma proporção.
- Contagens não escalam: custo dos baús, ouro, diamantes, XP, slots, puxadas, rodadas,
  limites de stacks e quantidade de peões.
- A pontuação da IA acompanha a escala (bônus de abate, penalidades e ruído).

## 3. Tabela de valores (base → em jogo com STAT_SCALE = 10)

| Item | Base | Em jogo |
| --- | --- | --- |
| Guerreiro: Vida / ATK / DEF / SPD | 16–22 / 5–7 / 1–3 / 4–7 | 160–220 / 50–70 / 10–30 / 40–70 |
| Peão: Vida / ATK / DEF | 8 / 5 / 1 | 80 / 50 / 10 |
| Ares: Vida / DEF | 40 / 3 | 400 / 30 |
| Fênix: Vida / DEF | 36 / 2 | 360 / 20 |
| Merlin: Vida / DEF | 32 / 2 | 320 / 20 |
| Dano mínimo | 1 | 10 |
| Queimadura / Choque (alvo e vizinhos) | 6 / 4 e 2 | 60 / 40 e 20 |
| Veneno por rodada / Regeneração | 2 / 2 | 20 / 20 |
| Bênção (Luz) / Cura da Fênix | 6 / 6 | 60 / 60 |
| Dano da Merlin / Fúria do Ares (ATK) | 4 / 2 | 40 / 20 |
| Penalidade Terra, Vento e Trevas | 2 | 20 |
| Cura de abertura do 2º time | 4 | 40 |
| Raridades de power-up (Comum a Lendário) | 1, 2, 3, 4, 6 | 10, 20, 30, 40, 60 |
| Vida num power-up (valor × 4) | 4 a 24 | 40 a 240 |

## 4. Como isso afeta o resto

- **Resultado quase igual, não idêntico.** As contas com divisão inteira deixam de perder
  fração: Vampirismo (metade do dano), Penetração (metade da DEF) e Contra-ataque (×1,5).
  Essas três runas ficam um pouco mais fortes do que antes. Era o objetivo da escala,
  mas desloca um pouco as taxas de vitória.
- **Tela:** a vida aparece como "160/220" e a do campeão como "400/400". Pode não caber nos
  círculos do tabuleiro (ver B2 e B5 no `bugs.md`).
- **Números do `bugs.md`:** as taxas medidas antes (Ares 67%, Azul 57% etc.) valem para a
  versão sem escala. Medir de novo e usar como nova referência.
- **Próximos passos que dependem disto:** a spec `atributos-de-combate.md` (crítico,
  perfuração percentual e contra-ataque).

## 5. Como testar

- **Simulação IA contra IA:** 90 duelos antes e 90 depois (a pasta anterior no git serve como
  "antes"). As taxas de vitória por campeão e do time Azul não devem se afastar mais de
  5 pontos percentuais, e a duração mediana deve continuar perto de 8 rodadas. Nenhum
  duelo pode travar nem dar erro de GDScript.
- **Teste dirigido:** montar um guerreiro de ATK 60 contra DEF 30 e conferir dano 30;
  contra DEF 70, dano 10 (o mínimo). Conferir também Queimadura 60 e Veneno 20 por rodada.
- **Escala diferente:** trocar `STAT_SCALE` para 5 e para 1. Com 1, o jogo deve voltar
  aos valores originais e dar o mesmo resultado de antes.
- **No editor do Godot:** F5 → Jogar contra IA → conferir:
  - o texto de vida nas unidades e no campeão cabe no círculo;
  - a escolha de campeão mostra PV 400/360/320 e DEF 30/20/20;
  - a prévia do confronto e o registro mostram os danos na nova escala;
  - a tela "Como jogar" mostra "mínimo 10".

## 6. Em aberto

- [ ] O fator 10 é o melhor para a leitura no celular? Se "160/220" não couber, testar 5.
- [ ] Depois de validar, atualizar as taxas de referência no `bugs.md`.
- [ ] Os sorteios continuam em passos de 10 (160, 170...). Se quiserem mais variedade,
  sortear em passos menores, mas isso muda o equilíbrio e deve ter spec própria.

## 7. Arquivos que mudaram

- `scripts/game_data.gd`: `STAT_SCALE`, `MIN_DAMAGE`, constantes de efeitos fixos e valores
  de campeões, peões, raridades e textos.
- `scripts/unit.gd`: sorteio dos guerreiros multiplicado pela escala.
- `scripts/game.gd`: dano mínimo, efeitos fixos e pontuações da IA.
- `scripts/menu.gd`: texto do dano mínimo na tela de regras.
- `docs/GDD.md`: nota sobre a escala na visão geral.

## 8. Ao concluir

- [x] Implementado
- [ ] Testado (simulação e editor)
- [x] GDD atualizado (nota sobre a escala)
- [ ] ROADMAP e bugs.md marcados
