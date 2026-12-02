# Plano: Efeitos próprios dos pares ★ (opção A, gancho extra por par)

- **Data:** 2026-12-02
- **Status:** concluído
- **Pedido:** Dar a cada par ★ (Magma, Incêndio, Vapor, Glaciação, Eletrocussão e Lama) um efeito próprio, mantendo os dois efeitos inteiros que eles já aplicam e somando um gancho pequeno por par (opção A do design). Item aberto da Fase 2 do `docs/ROADMAP.md`, na parte dos efeitos ★. As novas transformações ficam fora desta feature.
- **Contexto:**
  - GDD seção 8 (barra de reações) e "Reações elementais (ideia do Igor)": as ideias da Eletrocussão, do Vapor e da Glaciação vêm de lá.
  - Cofre: `Projeto/Decisões e pendências.md` (Em aberto: "Efeitos próprios dos pares ★").
  - Código: `scripts/game.gd` (`classify_reaction`, `_explode`, `_element_effect`, `_apply_stack`, `predict_reaction`, `_new_preview_game`), `scripts/unit.gd` (`elemental_debuffs`, `debuff_power`, `_penalty`, `effective_atk`, `effective_defense`, `effective_spd`, `frozen`) e `scripts/game_data.gd` (`SPECIAL_PAIRS`, `BURN_DAMAGE`, `SHOCK_DAMAGE`, `SHOCK_SPLASH_DAMAGE`, `ELEMENTAL_STAT_PENALTY`, `WATER_PENALTY`, `REACTION_POWER`).
  - A prévia roda o mesmo código numa cópia do duelo (`_new_preview_game`) e a IA usa a prévia, então os efeitos novos devem aparecer nelas sem mudar a IA. Confirmar na tarefa 4.
  - Testes de referência: `tests/regression_reactions.gd`, `regression_b14.gd`, `regression_b16.gd`, `regression_b17.gd`.
  - Valores base (força 1,5 num ★, escala ×10 já embutida): Fogo 9 de dano ignorando DEF; Raio 6 no alvo e 3 nos vizinhos; Terra −3 DEF e Vento −3 SPD; Água −1,5 DEF e −1,5 SPD.

## Premissas assumidas (confirmar na aprovação)

O Igor escolheu a opção A e não respondeu às perguntas do design. Este rascunho usa as respostas abaixo; mudar qualquer uma muda o plano.

1. Os números dos ganchos são **provisórios** e ficam em `GameData` (`STAR_*`), fáceis de ajustar.
2. **Glaciação:** a imunidade a novo congelamento vale **só depois da Glaciação ★**. Prisão de Gelo, Choque Térmico e os outros congelamentos não mudam.
3. **Eletrocussão:** "vizinho com Água" é o vizinho que tem **Água na barra de stacks**.
4. **Medição:** 250 duelos pareados com a referência já gravada, cerca de 9 minutos (dentro do limite de 15). Ampliar para 500 (cerca de 18 minutos) só com aprovação do Igor.
5. No fechamento, o GDD deixa de dizer que os efeitos ★ "ficam para uma próxima etapa".

## Fora do escopo

- **Novas transformações** (além de Fogo derrete Gelo em Água): ficam para outra feature, porque mudam quais reações aparecem.
- Opções B (efeito único no lugar dos dois) e C (estados marcados).
- Mudar qualquer valor ou regra existente: força 1,5, barra de 3, reações não ★, Ruptura, explosões puras, atributos, economia. Só entram constantes novas.
- Pesos da IA: ela continua usando a prévia, sem ajuste próprio.
- Interface nova (ícones, telas). Só os avisos de texto que já existem (registro e balões).
- Cofre (o Planejador atualiza no fechamento).

## Efeitos (base, força 1,5; valores em pontos base, antes de `STAT_SCALE`)

| Par ★ | Hoje | Gancho novo |
| --- | --- | --- |
| Magma (Fogo+Terra) | 9 de dano ignorando DEF e −3 DEF | O −3 DEF dura **2 turnos do alvo** (hoje 1) |
| Incêndio (Fogo+Vento) | 9 de dano ignorando DEF e −3 SPD | **Metade do dano (4,5, ignorando DEF) nos vizinhos** do alvo |
| Vapor (Água+Fogo) | 9 de dano ignorando DEF, −1,5 DEF e −1,5 SPD | **−1,5 ATK**, até o fim do próximo turno do alvo |
| Glaciação (Água+Gelo) | Congela, −1,5 DEF e −1,5 SPD | Depois de congelado, o alvo fica **imune a novo congelamento por 2 rodadas** |
| Eletrocussão (Água+Raio) | 6 no alvo, 3 nos vizinhos, −1,5 DEF e −1,5 SPD | O **vizinho com Água na barra** leva o choque inteiro (6) em vez de 3 |
| Lama (Água+Terra) | −4,5 DEF e −1,5 SPD | O −SPD sobe de 1,5 para **3** |

## Tarefas

Escrever os testes antes do código e vê-los falhar pelo motivo certo (tarefa 1), como nos testes de funcionalidade anteriores.

- [x] **1. Testes dirigidos dos seis ★ (falhando)**
  - Arquivos: novo `tests/regression_star_pairs.gd` (`extends SceneTree`, entra na suíte `regression_*`).
  - O que fazer: montar a situação à mão (unidades com `Unit.make_warrior`, barra do alvo com 2+1) e chamar o caminho real do golpe. Um caso por par:
    - **Magma:** o −DEF continua ativo depois de um turno do alvo e some no segundo.
    - **Incêndio:** cada vizinho perde 4,5 ignorando DEF; um vizinho com pouca vida morre e a morte conta (recompensa e XP pelo mesmo caminho de `_on_death`).
    - **Vapor:** o alvo fica com −1,5 ATK e o dano do golpe seguinte dele cai de acordo; o −DEF e o −SPD da Água continuam.
    - **Glaciação:** congela; uma nova explosão de gelo dentro de 2 rodadas não congela de novo; depois das 2 rodadas congela.
    - **Eletrocussão:** vizinho com Água na barra leva 6, vizinho sem Água leva 3, e o alvo continua levando 6.
    - **Lama:** −SPD total de 3 e −DEF total de 4,5.
    - Reações **não ★** (por exemplo Plasma e Choque Térmico) e explosões puras seguem com os valores de antes.
    - Com `star_extras = false` (tarefa 2), todos os seis ★ voltam ao comportamento de hoje.
  - Pronto quando: o teste roda e falha nos casos dos ganchos, e passa nos casos "não ★" e "antes".
- [x] **2. Constantes e chave de controle**
  - Arquivos: `scripts/game_data.gd`, `scripts/game.gd`.
  - O que fazer: adicionar constantes novas `STAR_*` provisórias, só as do quadro acima (turnos do Magma, fração do Incêndio, −ATK do Vapor, rodadas de imunidade da Glaciação, choque cheio da Eletrocussão, −SPD extra da Lama). Adicionar em `game.gd` a variável `star_extras := true`, usada só para as medições e testes (a versão do jogo mantém `true`).
  - Pronto quando: nenhum valor existente em `game_data.gd` mudou (`git diff` mostra só linhas novas) e o jogo compila.
- [x] **3. Efeitos no código de combate**
  - Arquivos: `scripts/game.gd`, `scripts/unit.gd`.
  - O que fazer:
    - `classify_reaction` passa a devolver também a chave do par (`"fogo+terra"` etc.).
    - `_explode`, para pares ★ e com `star_extras`, aplica o gancho do par depois dos dois efeitos.
    - Vapor: nova chave de debuff `vapor` somada em `effective_atk`. Lama: nova chave `lama` somada em `effective_spd`. As duas entram no mesmo ciclo de expiração dos debuffs elementais e são limpas junto com os outros (inclusive na Forja). Não reutilizar as chaves `trevas` e `agua`, para não colidir com esses efeitos.
    - Magma: expiração do debuff de `terra` em `STAR_MAGMA_DEBUFF_TURNS` turnos do alvo, só nessa reação.
    - Glaciação: campo novo em `Unit` para a imunidade, verificado onde o congelamento é aplicado e limpo na Forja.
    - Incêndio e Eletrocussão usam `_reaction_damage`, para morte, recompensa e XP seguirem o caminho que já existe.
    - Balões e registro: um aviso curto por gancho, no estilo dos existentes.
  - Pronto quando: `tests/regression_star_pairs.gd` passa por inteiro.
- [x] **4. Prévia e IA**
  - Arquivos: `scripts/game.gd` e `tests/regression_star_pairs.gd` (um caso novo).
  - O que fazer: confirmar que a prévia de um golpe que explode cada ★ prevê o mesmo resultado da execução (dano, derrotas, congelamento, debuffs), como em `regression_b14.gd` e `regression_b16.gd`. Se a prévia divergir, corrigir `preview` ou `predict_reaction`. Conferir também que a IA continua escolhendo o golpe que derrota o campeão por reação (`regression_b17.gd`).
  - Pronto quando: há um caso de prévia igual à execução para pelo menos Incêndio, Eletrocussão e Glaciação, e B14, B16 e B17 passam.
- [x] **5. Equivalência com `star_extras = false`**
  - Arquivos: `tests/balance_duel.gd`, `tests/sim_balance.gd`.
  - O que fazer: aceitar `--sem-extras-estrelas` no simulador (define `star_extras = false`) e gravar no JSONL o campo `reaction_names` (contagem das reações por nome, já existente em `reaction_stats`). Rodar **20 duelos** da semente `20261201` com a opção e comparar com as 20 primeiras linhas de `.godot/balance-referencia-20261201--ref-esc1.jsonl`.
  - Pronto quando: vencedor e rodadas dos 20 duelos coincidem com a referência (os campos novos podem ser removidos da comparação).
- [x] **6. Medição pareada (250 duelos)**
  - O que fazer: rodar **uma vez** 250 duelos da semente `20261201` com os extras ligados (cerca de 9 minutos; anotar o tempo real). Analisar com `tests/analyze_balance.gd`, pareando por índice com as 250 primeiras linhas do arquivo de referência. Relatar: reações ★ por duelo e por nome; quantos duelos mudaram de vencedor; vitória de quem começa; Guardião, Berserker e Mago; rodadas médias; duelos sem vencedor.
  - Pronto quando: a tabela está no "Resultado", o número de duelos pareados está informado e não há duelo sem vencedor.
  - Critérios de alerta (não bloqueiam, mas pedem decisão do Igor): alguma classe se mover mais de 10 pontos percentuais; as rodadas médias mudarem mais de 0,5; algum ★ aparecer em mais de 1 duelo em 3 sem ser o esperado pela frequência de runas (sinal de efeito exagerado).
- [x] **7. Documentação**
  - Arquivos: `docs/GDD.md` (tabela dos ★ e as frases que adiam os efeitos, nas seções 8 e "Reações elementais"), `docs/REGRESSAO.md` (linha do novo teste), `docs/ROADMAP.md` (item da Fase 2: marcar a parte dos efeitos ★ e deixar as novas transformações pendentes).
  - Pronto quando: o GDD descreve os seis ganchos com os valores de `GameData` e o roadmap indica o que sobrou.
- [x] **8. Rodar a suíte de regressão** (comando em `docs/REGRESSAO.md`) e corrigir o que falhar.
  - Pronto quando: passam todos os scripts do Godot (os 36 de antes mais o novo) e a verificação B15.

## Como testar no Godot

1. F5, escolher o modo de dois jogadores e montar uma barra de 3 stacks no alvo (use runas elementais no saquinho) para disparar cada ★:
   - **Incêndio:** os vizinhos do alvo também perdem vida.
   - **Eletrocussão:** o vizinho com Água na barra leva mais que os outros.
   - **Vapor:** o ATK do alvo cai e o dano dele no revide diminui.
   - **Glaciação:** o alvo congela e não congela de novo nas 2 rodadas seguintes.
   - **Magma:** a DEF do alvo continua baixa por mais um turno dele.
   - **Lama:** a SPD do alvo cai mais, o que pode mudar quem golpeia primeiro.
2. A prévia do golpe deve mostrar a reação e o resultado igual ao que acontece depois de confirmar.

## Resultado (preenchido pelo Executor)

- Tarefa 1: antes das mudanças de combate, o teste saiu com código 1 e apontou somente os seis efeitos próprios ausentes. Os casos de compatibilidade e reações antigas não apontaram falhas.
- Equivalência: 20/20 duelos com os mesmos vencedores e rodadas, em 47,542 s. Foi usada a semente `20261201` com `--sem-extras-estrelas --rotulo estrela-ref-off`. O rótulo evita sobrescrever a referência. A instrumentação já presente em `reaction_stats` e a cópia da chave no jogo base dispensaram uma alteração em `balance_duel.gd`.
- Estimativa antes da medição: cerca de 9 min pelo plano e 9 min 54 s extrapolando a equivalência. Limite de 14 min 12 s para este lote, considerando os 47,542 s já consumidos pelo lote de equivalência.
- Testes: passaram os 37 scripts Godot e o B15, incluindo a prévia dos seis efeitos e B14, B16 e B17. A cena do duelo carregou no Godot 4.7.2. O diff de `game_data.gd` contém apenas as novas constantes e seu comentário.
- Medição: uma execução com extras ligados, `referencia 250 20261201 --rotulo estrela-250`, em **8 min 19,611 s**. Com a equivalência, foram **9 min 07,153 s** de simulação. Os 250 índices foram pareados com as primeiras 250 linhas de `ref-esc1`; classes, campeões, primeiro time e sementes coincidiram. O vencedor mudou em **43/250** duelos e **nenhum** terminou sem vencedor.

| Métrica | Referência | Efeitos ★ | Diferença (IC 95% pareado, quando disponível) |
| --- | ---: | ---: | ---: |
| Vitória de quem começa (IC 95% Wilson) | 47,20% (41,10%–53,38%) | 43,60% (37,60%–49,80%) | −3,60 p.p. (−8,80 a +1,60) |
| Guardião, por escolha | 45,04% | 46,26% | +1,22 p.p. (−1,49 a +3,96) |
| Berserker, por escolha | 57,72% | 57,56% | −0,16 p.p. (−3,52 a +3,26) |
| Mago, por escolha | 47,97% | 46,21% | −1,76 p.p. |
| Assassino, por escolha | 48,06% | 48,06% | 0,00 p.p. |
| Curandeiro, por escolha | 54,10% | 55,08% | +0,98 p.p. |
| Rodadas médias | 5,620 | 5,676 | +0,056 (−0,060 a +0,176) |

| Par ★ | Ativações | Ativações por duelo | Duelos com o par |
| --- | ---: | ---: | ---: |
| Magma | 72 | 0,288 | 39 (15,6%) |
| Incêndio | 55 | 0,220 | 31 (12,4%) |
| Vapor | 126 | 0,504 | 67 (26,8%) |
| Glaciação | 44 | 0,176 | 22 (8,8%) |
| Eletrocussão | 61 | 0,244 | 34 (13,6%) |
| Lama | 36 | 0,144 | 21 (8,4%) |
| Ao menos um par ★ | 394 | 1,576 | 149 (59,6%) |

- Nenhum dos limites de alerta do plano foi atingido. A diferença pareada para quem começa inclui zero. A amostra não resolve se a taxa ficou abaixo de 45%. O JSONL histórico não gravava `reaction_names`, então as frequências por nome descrevem o lote novo.
- Dúvidas ou desvios do plano: a imunidade da Glaciação cobre a rodada da aplicação e as duas seguintes, contadas pelo avanço de rodada. Os efeitos de Incêndio e Eletrocussão usam os vizinhos adjacentes da mesma linha, como o Raio já usava.
- Correções da rodada 1: a faixa mostra o dano adicional e a queda possível de vizinhos quando Incêndio ou Eletrocussão dispara no contra-ataque extra. Os dois casos dirigidos falharam na faixa antes da correção e passaram depois, com o resultado confirmado no golpe real. O aviso de Magma passou a usar `STAR_MAGMA_DEBUFF_TURNS`. A suíte voltou a passar em 37 scripts e B15. A medição gravada foi mantida.
- Correção da rodada 2: a prévia agora contabiliza o dano a vizinhos no revide normal antes de mostrar o dano adicional do contra-ataque extra. O caso dirigido falhou nas duas linhas antes da correção. Depois, registrou 30 PV da Tempestade e uma queda certa no revide. A Eletrocussão registrou só os 60 PV adicionais do vizinho com Água, sem repetir a queda. O combate real confirmou 90 PV somados no vizinho sobrevivente e a queda do outro. Passaram os 37 testes do Godot e B15. Nenhuma nova simulação foi executada.

## Revisão (preenchida pelo Revisor)

- Rodada: 1
- Veredito: **reprovado**.

### Problemas encontrados

1. **A prévia de um contra-ataque extra pode omitir a queda de um vizinho.** `band_lines()` lê `neighbor_damage` só do resultado normal (`scripts/game.gd:1836`). Ao mostrar o resultado do contra-ataque extra, `_critical_preview_text()` usa o dano no combatente e o nome da reação, mas deixa de fora `neighbor_damage` daquele resultado (`scripts/game.gd:1858`). Se o atacante começa com um stack de Vento, o defensor com runa de Fogo põe o segundo stack no revide e completa Incêndio no golpe extra. Um guerreiro ao lado do atacante com 40 PV cai com os 45 de dano da reação. A faixa anuncia Incêndio sem dizer que o aliado pode cair. Os casos dirigidos atuais zeram a chance de contra-ataque e não cobrem essa situação.
2. **O aviso de Magma fixa a duração em dois turnos.** A expiração usa `STAR_MAGMA_DEBUFF_TURNS`, mas o aviso em `scripts/game.gd:678` imprime `2`. Ajustar a constante provisória deixaria o balão e o registro com a duração antiga.

### O que o Executor precisa corrigir

1. Exibir na faixa o dano e as quedas de vizinhos quando dependem do contra-ataque extra. Acrescentar um teste dirigido que compare o resultado condicional com a faixa exibida, incluindo um vizinho que só cai se o golpe extra disparar a reação.
2. Usar a constante de duração no aviso de Magma. Rodar a suíte de regressão após a mudança de interface e reaproveitar a medição gravada.

### Verificações

- O registro anterior à implementação mostra falhas nos seis ganchos. Os 37 logs finais têm a confirmação de passagem e o B15 passou na revisão. O diff de `game_data.gd` só acrescenta as seis constantes provisórias.
- Os JSONL reproduziram a equivalência 20/20 e a análise dos 250 pares da execução de 8 min 19,611 s. O vencedor mudou em 43 duelos e todos terminaram com vencedor. A diferença para quem começa foi de −3,60 p.p. (IC 95% pareado de −8,80 a +1,60). Nenhum limite de alerta foi atingido. Nenhuma simulação nova foi iniciada.
- `tests/analyze_balance.gd.uid` já estava fora do Git antes da tarefa.

### Rodada 2

- Veredito: **reprovado**.
- **O dano do revide normal pode ser atribuído ao golpe extra.** `_preview_with_effects()` só preenche `neighbor_damage` quando o resultado inclui Incêndio ou Eletrocussão (`scripts/game.gd:418`). Ao montar a faixa, a subtração usa esse mapa do resultado normal (`scripts/game.gd:1877`). Se o revide normal causa Tempestade, o mapa fica ausente mesmo com dano nos vizinhos, e a faixa atribui a perda de PV acumulada ao golpe extra.
- Conferi a faixa no Godot com dois stacks de Raio no atacante e um defensor equipado com Raio e Água, nessa ordem. Tempestade causa 30 PV no revide normal. Eletrocussão causa mais 60 PV no golpe extra ao vizinho com Água. A linha do extra exibiu `−90` nesse vizinho e marcou como `pode cair` um vizinho de 25 PV que já cai no cenário sem golpe extra.
- O Executor precisa calcular a diferença de PV dos vizinhos entre os resultados com e sem golpe extra, mesmo quando o dano anterior vem de uma reação comum. Acrescentar um caso dirigido com dano anterior e conferir que a faixa mostra apenas a perda adicional e as novas quedas condicionais. Rodar a suíte e manter a medição gravada.
- O aviso de Magma agora usa `STAR_MAGMA_DEBUFF_TURNS`. Os logs dos casos dirigidos de Incêndio e Eletrocussão mostram as duas falhas na faixa antes da correção e a passagem depois. Conferi os 37 logs da suíte e executei B15. Nenhum duelo de balanceamento foi iniciado nesta revisão.

### Rodada 3

- Veredito: **aprovado**.
- A faixa agora calcula o dano adicional dos vizinhos a partir do resultado normal, incluindo as reações comuns nesse cálculo. Na conferência no Godot, Tempestade mostrou 30 PV de dano no vizinho sobrevivente e a queda do vizinho de 25 PV. A linha do extra mostrou só os 60 PV adicionais de Eletrocussão, e a queda apareceu uma vez, no revide normal.
- Os logs do teste dirigido mostram as falhas esperadas nas duas linhas antes da correção e a passagem depois. O teste confirma 90 PV de dano total e a queda na execução. Conferi os 37 logs de regressão e executei B15 com sucesso.
- A medição de 250 pares continua a mesma, sem alertas do plano. O IC pareado para quem começa inclui zero. Nenhum duelo de balanceamento foi iniciado nesta revisão. A revisão está pronta para o fechamento pelo Planejador.
