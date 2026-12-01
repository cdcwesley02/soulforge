# Plano de melhoria do balanceamento

Proposta de 01/12/2026. Os números de referência são os 300 duelos com reações descritos em [bugs.md](../bugs.md). Os atributos abaixo usam a escala base do GDD.

## Hipóteses por personagem

| Personagem | Papel e evidência | Experimento ou medida |
| --- | --- | --- |
| Berserker | ATK 9, 20 PV e Fúria com metade da vida. Chegou a 58,1% por escolha. | Testar Fúria +1 no lugar de +2. Contar golpes extras que a Fúria converte em abate. Preservar o abate inicial de peão e a vantagem sobre o Assassino. |
| Guardião | 24 PV, DEF 4 e SPD 3. A proteção beneficia os vizinhos. Ficou em 44,3%. | Testar Escudo vizinho +2 DEF. Comparar centro e ponta, dano evitado e ações extras dos aliados protegidos. Medir quando o campeão fica exposto. |
| Assassino | SPD 9, 14 PV e Execução contra alvos com metade da vida. Ficou em 48,4%. | Medir abates antes do revide e quantos exigiram o bônus de Execução, sobretudo contra Mago e Curandeiro. |
| Mago | 14 PV, runa inicial aleatória e dois stacks por golpe. Ficou em 49,7%. | Separar por elemento inicial. Medir turnos até a primeira reação e mortes antes de ativá-la. |
| Curandeiro | 18 PV e Prece de 3 PV. Ficou em 50,6%. | Medir cura efetiva por turno, turnos sem aliado ferido e sobrevivência do alvo até sua próxima ação. |

## Campeões e economia

Ares dá ATK aos guerreiros, Fênix cura aliados e Merlin causa dano em área ignorando DEF. As taxas por escolha foram 58,1%, 43,9% e 46,0%, respectivamente. Distribuir os três campeões entre as condições e comparar especialmente Berserker com e sem Ares e Guardião com e sem Fênix. Contar runas e baús recebidos por classe, pois a IA prioriza ATK + SPD para investir recursos.

## Execução e decisão

1. **Referência.** Preparar 500 duelos com drafts legais, sementes individuais, posições e campeões registrados. Alternar o primeiro time. Salvar uma linha por duelo com vencedor, duração, composição, recursos e métricas das passivas.
2. **Fúria.** Repetir os 500 cenários com Fúria +1 para os dois lados. Comparar a mudança por duelo e composição. Aceitar se o excesso de vitórias do Berserker diminuir, o confronto de referência com o Assassino for preservado e as metas gerais forem atendidas.
3. **Escudo vizinho.** Voltar à referência e repetir os mesmos 500 cenários com +2 DEF nos vizinhos. Aceitar se o Guardião ganhar valor em formação, os vizinhos sobreviverem para agir mais vezes e a duração dos duelos continuar compatível com a referência. Conferir que dois Guardiões adjacentes ao mesmo alvo continuam sem somar o bônus.
4. **Confirmação.** Se ambas as variantes passarem, testar a combinação. Repetir a candidata final com sementes novas e comparar por duelo, incluindo um intervalo de confiança para as diferenças. Se a direção do efeito oscilar, ampliar a amostra antes de adotar. Usar as metas do projeto de até 60% de vitória por escolha para cada classe, 45–55% de vitórias do primeiro time e vantagem do draft da IA contra escolhas aleatórias.
5. **Validação jogável.** Rodar a suíte de regressão após cada alteração de regra. No Godot, usar F5 e o modo de dois jogadores para comparar um aliado ao lado e fora do alcance do Guardião e o Berserker acima e abaixo da metade da vida. Em aparelho, observar se o jogador consegue antecipar o efeito na prévia. Registrar o resultado no GDD, no roadmap, no catálogo e no cofre quando um ajuste for adotado.

## Execução

A rodada de 01/12/2026 está documentada nos [resultados do balanceamento](resultados-do-balanceamento.md).
