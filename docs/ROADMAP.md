# ROADMAP.md — Soul Forge

Roadmap do Soul Forge, jogo mobile de batalha por turnos em Godot 4.7. Cada fase termina antes da próxima começar; marque as tarefas conforme forem concluídas.

## Fase 1 — Núcleo estável

Objetivo: uma partida completa contra a IA, sem bugs e equilibrada.

Os códigos B e D se referem aos itens do [bugs.md](bugs.md).

- [x] Implementar a Ressurreição na Forja dos guerreiros, com espera crescente a cada derrota.
- [x] Simular partidas IA contra IA e anotar os bugs (180 duelos, ver [bugs.md](bugs.md)).
- [x] Corrigir os bugs de interface B1 a B4.
- [x] Corrigir a legibilidade da prévia e limpar o alvo anterior ao tocar num campeão protegido (B5 e B6).
- [x] Mostrar slots de runa livres e ocupados abaixo da vida dos guerreiros.
- [x] Jogar uma partida completa contra a IA no celular. Nenhum bug foi observado no teste relatado.
- [x] Limitar a Fúria da Guerra de Ares ao próprio turno (D3).
- [x] Validar a duração de Terra, Vento e Trevas até o fim do próximo turno do alvo.
- [x] Limitar a abertura de baús por turno e revisar o custo e as chances do Baú de Diamante (D2).
- [x] Rever o ataque dos peões e reduzir a frequência das invocações (D5).
- [x] Reduzir a faixa aleatória de SPD dos guerreiros e considerar seu efeito na ordem dos golpes ao escolher bônus (D7).
- [x] Reduzir os limiares das runas elementais e fazer a IA aproveitar acúmulos (D1).
- [x] Aumentar a oferta de runas para dar mais uso aos slots liberados por nível (D4).
- [x] Compensar quem joga em segundo com recursos extras e cura no primeiro turno (D6).

- [x] Iniciar a suíte de regressão com B6 e documentar o fluxo para cada bug em [REGRESSAO.md](REGRESSAO.md).

**Auditoria de 01/12/2026.** O núcleo tem Forja, economia, turnos, IA, limites de baús e peões, progressão por slots e compensação do segundo time. O draft substituiu a ordem fixa do Azul, as classes substituíram o sorteio de SPD e a barra compartilhada substituiu os limiares por elemento. Na auditoria anterior à correção do B14, passaram 18 de 18 testes. O teste histórico no celular permanece válido para a versão testada. Draft, barra de reações e arrasto da versão atual ainda pedem reteste em aparelho.

- [x] Corrigir a prévia do confronto com reações elementais (B14) e comprovar a regressão. A suíte passou em 19 de 19 testes.
- [x] Revisar código, cenas, configuração e testes na versão `16766f3`. A [revisão geral](bugs.md#revisão-geral-do-código-em-01122026) registra os casos B15–B26 e as divergências que exigem decisão.
- [x] Restaurar a arena em cópia limpa, alinhar prévia e IA ao combate e concluir os ajustes de XP, baús, cura, novo draft, telemetria e leitura no celular (B15–B27). Ver [correções e validação](bugs.md#correções-b15b27).

## Fase 2 — Personagens próprios

Objetivo: substituir os campeões provisórios por personagens originais.

- [ ] Definir o tema e o estilo dos personagens do Soul Forge.
- [ ] Criar os campeões originais, cada um com atributos e uma habilidade.
- [x] Dar identidade aos guerreiros: 5 classes (Guardião, Assassino, Berserker, Mago e Curandeiro) com atributos fixos e uma passiva.
- [x] Implementar o draft do GDD: cara ou coroa para decidir quem escolhe primeiro, guerreiros em ordem de serpente (A 1, B 2, A 2…) e campeão como última escolha de cada lado.
- [x] Fazer quem escolheu primeiro no draft jogar em segundo na batalha, substituindo o “Azul sempre começa”, e rever a compensação do D6 com essa regra (quem joga primeiro venceu 51,8% em 500 duelos).
- [x] Montar uma planilha de balanceamento com vida, ATK, DEF e SPD de cada unidade: [planilha](specs/planilha-de-balanceamento.md), com confrontos pelos números, histórico das simulações e alavancas.
- [x] Reações elementais com barra de 3 stacks: explosão do elemento, reações com nome por par, Ruptura na mistura, Fogo derretendo Gelo em Água e runa de Água.
- [x] Prototipar chance e dano crítico por classe com a runa Impacto Crítico e prévia dos resultados possíveis.
- [x] Chance de contra-ataque extra por classe: o defensor que sobrevive à troca pode golpear de novo. A runa Contra-ataque soma +15 p.p. A prévia e a IA consideram a chance.
- [x] Dar efeito próprio às reações ★ (Eletrocussão, Glaciação, Vapor, Lama, Magma, Incêndio). [Plano e resultados](planos/2026-12-02-efeitos-dos-pares-estrela.md).
- [ ] Criar mais transformações elementais.
- [ ] Fazer a IA valorizar a runa Impacto Crítico (hoje sorteia a runa sem valorizá-la; avaliar preferir o guerreiro com mais ATK).
- [ ] Decidir a Perfuração (segue em discussão).
- [x] Rever o Berserker e a vantagem de quem joga primeiro depois dos efeitos ★. Wesley adotou ATK base 8,5 para o Berserker e manteve a compensação do segundo time. [Plano e resultados](planos/2026-12-02-berserker-e-quem-joga-primeiro.md).
- [ ] Escudo vizinho +2: decidir com o Igor e validar o draft contra aleatório.
- [ ] Dar aura passiva a cada campeão, junto da criação dos campeões originais (ideias no [GDD](GDD.md#efeitos-dos-campeões-ideias)).
- [ ] Reteste em aparelho: draft, barra de reações, arrasto, efeitos ★ e animação do confronto.

- [x] Executar a rodada experimental de Fúria e Escudo vizinho. Foram 4.000 duelos, conforme o [plano](specs/plano-de-balanceamento.md). Os [resultados](specs/resultados-do-balanceamento.md) registram os critérios de adoção.
- [x] Avaliar o Escudo +2 junto da compensação do segundo time. [Resultados da confirmação parcial](specs/resultados-do-balanceamento.md#escudo-2-e-compensação-do-segundo-time).
- [x] Medir as variantes de 4 e 3 ataques de guerreiros por turno. Wesley decidiu manter o limite em 6 após a [comparação pareada](planos/2026-12-02-limite-de-ataques-por-turno.md#resultados-pareados).

## Fase 3 — Arte e sensação

Objetivo: o jogo ficar bonito e gostoso de jogar.

- [x] Usar o tabuleiro Arena da Floresta.
- [x] Separar o fundo da Arena da Floresta dos anéis de unidades e usar as versões Azul e Vermelho.
- [ ] Criar outras arenas.
- [ ] Criar sprites das unidades.
- [x] Animar os confrontos: unidades vão ao centro, quem golpeia avança e sobreviventes retornam ao slot.
- [x] Suavizar a barra de stacks e ajustar o tamanho dos campeões e dos guerreiros e espaçar as duas formações.
- [x] Animar a queda da moeda quando um peão é derrotado e do diamante quando um guerreiro é derrotado.
- [x] Animar a aproximação e o retorno dos peões durante os ataques automáticos.
- [ ] Ampliar os efeitos visuais das runas.
- [ ] Tela de configurações: volume, música e opção de reduzir efeitos.
- [ ] Revisar legibilidade e tamanho de toque em telas pequenas.
- [ ] Sons e música.

## Fase 4 — Progressão fora da partida

Objetivo: dar motivo para o jogador voltar.

- [x] Escolha de campeão antes do duelo (já existe no menu, com os campeões provisórios).
- [ ] Coleção de runas ou desbloqueios entre partidas.
- [ ] Salvar o progresso do jogador.
- [ ] Níveis de dificuldade da IA.
- [ ] PvP online (previsto no GDD; hoje só há IA e dois jogadores no mesmo aparelho). Provavelmente vira uma fase própria.

## Fase 5 — Publicação

Objetivo: colocar o jogo nas mãos de outras pessoas.

- [ ] Exportar para Android e testar em vários aparelhos.
- [ ] Criar um tutorial curto para novos jogadores.
- [ ] Publicar uma versão de teste para amigos.
- [ ] Medir desempenho no Android (FPS e memória em aparelhos mais fracos).
- [ ] Definir ícone, nome e página da loja.
- [ ] Política de privacidade, se houver telemetria ou anúncios.
- [ ] Teste fechado com amigos e um jeito simples de coletar feedback.
