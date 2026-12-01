# Execução do plano de balanceamento

Em 01/12/2026, no Godot 4.7.2, foram concluídos **4.000 duelos instrumentados**, todos com vencedor. A referência usou Fúria +2 ATK e Escudo vizinho +1 DEF. As variantes foram aplicadas aos dois times em cada duelo, com composições, posições, campeões e sementes pareados. O primeiro time alternou e os nove pares ordenados de campeões apareceram em cada lote. A semente de combate foi reiniciada por duelo, após o draft. A cena padrão reproduziu o vencedor e o número de rodadas dos primeiros 12 cenários da referência.

## Resultados e decisão

| Lote | Duelos | Guardião | Berserker | Vitória de quem começa | Rodadas médias |
| --- | ---: | ---: | ---: | ---: | ---: |
| Referência, primeira semente | 500 | 43,63% | 60,74% | 45,2% | 5,784 |
| Fúria +1, primeira semente | 500 | 43,63% | 60,82% | 44,6% | 5,944 |
| Referência, três sementes | 1.500 | 44,45% | 60,11% | 44,87% | 5,917 |
| Escudo +2, três sementes | 1.500 | 49,51% | 55,55% | 42,4% | 6,191 |

A taxa de cada classe mede vitória por escolha. As linhas da referência se sobrepõem. O lote adicional com Escudo +2 e uma equipe de draft aleatório teve 500 duelos. A IA de draft venceu 272 deles (54,4%).

- **Fúria +1 ficou fora da configuração oficial.** Os abates em que o bônus fez diferença caíram de 316 para 111, mas a vitória por escolha do Berserker variou +0,08 ponto percentual (IC 95% de −1,70 a +1,90). Foram 60,82%, acima da meta de até 60%. O teste dirigido anterior confirmou que a variante ainda vence o Assassino no confronto de referência.
- **Escudo +2 é uma candidata para revisão conjunta com a compensação de quem joga em segundo.** A diferença do Guardião foi +5,06 pontos percentuais (IC 95% de +3,52 a +6,66), e a do Berserker foi −4,56 pontos (IC 95% de −6,35 a −2,83). Apesar do ganho, quem começou venceu 44,4%, 42,8% e 40,0% nos três lotes. O agregado de 42,4% (IC 95% de Wilson de 39,92% a 44,92%) ficou abaixo da faixa de 45% a 55%. A taxa da própria referência ficou próxima do piso, em 44,87%. Revisar em ensaio pareado a interação com a compensação do segundo time antes de adotar a candidata.
- **Combinação.** O plano previa testá-la após a aprovação das duas variantes isoladas. Nesta rodada, cada uma falhou em um critério de adoção.
- A mediana de duração permaneceu em seis rodadas. O Escudo +2 acrescentou em média 0,275 rodada (IC 95% de +0,167 a +0,383). A primeira exposição do campeão, quando ocorreu, manteve a mediana de três rodadas.

Os intervalos das diferenças por classe foram estimados reamostrando duelos pareados, com 5.000 réplicas. O intervalo da diferença na duração usa os desvios pareados.

## Comportamento dos personagens

- **Guardião.** O escudo evitou 382 golpes que seriam letais pelo dano direto na referência e 670 na variante. Entre os alvos protegidos, foram observadas 59 ações seguintes na referência e 110 na variante. Guardiões do centro responderam por 49 → 96 ações seguintes e os da ponta por 10 → 14. Esses valores contam eventos por posição, com frequências diferentes de posicionamento.
- **Berserker e Ares.** O Berserker com Ares passou de 63,06% para 56,14% com Escudo +2. Sem Ares, passou de 58,64% para 55,26%. A redução da Fúria, avaliada isoladamente, variou de 66,98% para 67,45% com Ares no primeiro lote.
- **Guardião e Fênix.** O Guardião com Fênix passou de 43,44% para 49,28% com Escudo +2. Sem Fênix, passou de 44,95% para 49,63%.
- **Assassino.** Na referência agrupada, 9.689 primeiros golpes do atacante foram letais por dano direto. A Execução viabilizou 1.665 golpes letais, contando ataques e revides.
- **Mago.** Na referência, 2.828 de 3.362 Magos ativaram uma reação. A mediana por runa inicial foi de três turnos próprios. A proporção que chegou a ativar variou de 79,6% com Raio a 86,6% com Gelo. Com Escudo +2, a taxa de vitória por escolha caiu de 47,03% para 44,11%, o que merece acompanhamento.
- **Curandeiro.** Na referência, a Prece curou em média 2,48 PV base por oportunidade. Em 16,1% delas, a equipe começou a Prece sem PV faltando entre alvos válidos. Foram observadas 4.859 ações seguintes após cura.

## Reprodução e validação jogável

O simulador [sim_balance.gd](../../tests/sim_balance.gd) produz um JSONL por lote em `.godot`, com uma linha por duelo. A instrumentação está em [balance_duel.gd](../../tests/balance_duel.gd). Rode com Godot 4.7.2 importado, na raiz do projeto.

```powershell
foreach ($simSeed in 20261201, 20261202, 20261203) {
    & $godot --headless --path . --max-fps 1000 --script res://tests/sim_balance.gd -- referencia 500 $simSeed
    & $godot --headless --path . --max-fps 1000 --script res://tests/sim_balance.gd -- escudo 500 $simSeed
}
& $godot --headless --path . --max-fps 1000 --script res://tests/sim_balance.gd -- furia 500 20261201
& $godot --headless --path . --max-fps 1000 --script res://tests/sim_balance.gd -- escudo 500 20261202 --vs-random
```

Os 19 testes de regressão passaram. Seis cenários na cena de jogo, acionados pelos sinais do tabuleiro em modo de dois jogadores e viewport de 405 × 720, confirmaram a prévia e o dano real com e sem Guardião, com dois escudos e com o Berserker nos dois lados do limiar de vida. A conferência física em Android ficou pendente por indisponibilidade do Maestri CLI e do ADB nesta sessão.

No editor, aperte F5, escolha o modo de dois jogadores e compare na prévia um alvo ao lado de um Guardião com outro de mesma DEF fora do alcance. Repita com o Berserker acima da metade da vida e com metade da vida. A passiva deve aparecer no dano previsto ao cruzar o limiar.
