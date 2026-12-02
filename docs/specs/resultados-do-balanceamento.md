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

## Escudo +2 e compensação do segundo time

A triagem usou 500 duelos por variante na semente `20261201`. Foram usados os controles refeitos nesta versão do jogo, pois a primeira semente já divergia dos arquivos históricos antes da parametrização do simulador. As taxas de Guardião e Berserker são vitórias por escolha da classe.

| Variante | Duelos | Quem começa (IC 95% Wilson) | Guardião | Berserker | Rodadas |
| --- | ---: | ---: | ---: | ---: | ---: |
| Escudo +1, bônus oficial | 500 | 46,20% (41,88%–50,58%) | 45,08% | 58,01% | 5,618 |
| Escudo +2, bônus oficial | 500 | 46,80% (42,47%–51,18%) | 49,81% | 53,77% | 5,898 |
| Escudo +2, economia menor | 500 | 49,80% (45,44%–54,17%) | 50,88% | 52,08% | 5,848 |
| Escudo +2, sem puxada | 500 | 50,20% (45,83%–54,56%) | 50,57% | 51,76% | 6,006 |
| Escudo +2, cura pela metade | 500 | 48,60% (44,25%–52,97%) | 50,57% | 51,84% | 5,920 |
| Escudo +2, sem cura | 500 | 50,40% (46,03%–54,76%) | 50,50% | 51,84% | 5,696 |
| Escudo +2, sem bônus | 500 | 63,40% (59,09%–67,51%) | 45,92% | 53,45% | 5,746 |

Na confirmação parcial, economia menor teve 500, 326 e 323 duelos nas sementes `20261201`, `20261202` e `20261203`. Sem puxada teve 500, 333 e 336. Cada comparação usa a mesma semente de lote e os mesmos índices nos dois conjuntos. Os controles completos incluem os duelos da triagem.

| Conjunto | Duelos | Quem começa (IC 95% Wilson) | Guardião | Berserker | Rodadas |
| --- | ---: | ---: | ---: | ---: | ---: |
| Escudo +1, controle completo | 1.500 | 44,13% (41,64%–46,66%) | 46,37% | 58,16% | 5,691 |
| Escudo +2, controle completo | 1.500 | 45,13% (42,63%–47,66%) | 49,46% | 54,30% | 5,956 |
| Escudo +2, controle pareado com economia menor | 1.149 | 45,26% (42,40%–48,15%) | 49,23% | 54,38% | 5,964 |
| Escudo +2, economia menor | 1.149 | 49,35% (46,46%–52,24%) | 49,85% | 52,79% | 5,969 |
| Escudo +2, controle pareado com sem puxada | 1.169 | 45,08% (42,25%–47,95%) | 49,45% | 54,25% | 5,962 |
| Escudo +2, sem puxada | 1.169 | 48,08% (45,22%–50,94%) | 50,19% | 52,83% | 6,009 |

Diferenças contra Escudo +2 com bônus oficial, com IC 95% por bootstrap de 5.000 réplicas pareadas e semente fixa. As três taxas estão em pontos percentuais.

| Variante | Pares (n) | Δ quem começa | Δ Guardião | Δ Berserker | Δ rodadas |
| --- | ---: | ---: | ---: | ---: | ---: |
| Economia menor | 1.149 | +4,09 (+1,04 a +7,22) | +0,62 (−1,01 a +2,23) | −1,59 (−3,44 a +0,28) | +0,004 (−0,084 a +0,091) |
| Sem puxada | 1.169 | +2,99 (−0,60 a +6,67) | +0,74 (−1,19 a +2,68) | −1,42 (−3,61 a +0,80) | +0,048 (−0,060 a +0,156) |

Contra Escudo +1 nos mesmos índices, a duração aumentou 0,279 rodada para economia menor (IC 95% de 0,177 a 0,384, n = 1.149) e 0,326 para sem puxada (0,222 a 0,430, n = 1.169). Ambas ficaram dentro da tolerância de 0,5 rodada.

**Recomendação.** Manter Escudo +1 e o bônus oficial enquanto a validação de adoção estiver pendente.
Priorizar Escudo +2 com 2 de ouro, 1 diamante, 1 puxada e 4 PV base de cura se o teste for retomado. A combinação cumpriu os quatro critérios na amostra parcial.
Sem puxada atingiu os critérios pontuais, com o limite inferior de Wilson a 0,22 p.p. do piso e o IC da diferença pareada cruzando zero.
A etapa de draft contra aleatório ficou **não medida, por custo** e segue pendente com o Planejador.

### Reproduzir a análise dos arquivos gravados

Use o Godot 4.7.2 na raiz do projeto, com `$godot` apontando para o executável. Os comandos a seguir leem apenas os arquivos gravados. O simulador exige `--rotulo` sempre que recebe `--segundo-time`, para reservar os nomes históricos às chamadas sem rótulo.

A triagem lê os sete lotes de 500 duelos.

```powershell
$triagem = @('--conjunto', 'ref-esc1', '.godot/balance-referencia-20261201--ref-esc1.jsonl')
foreach ($rotulo in 'oficial', 'economia-menor', 'sem-puxada', 'cura-metade', 'sem-cura', 'sem-bonus') {
    $triagem += @('--conjunto', "esc2-$rotulo", ".godot/balance-escudo-20261201--esc2-$rotulo.jsonl")
}
& $godot --headless --path . --quit-after 3000 --log-file .godot/esc2-analise-triagem.log --script res://tests/analyze_balance.gd -- @triagem
```

Os dois controles completos reúnem três lotes de 500 duelos cada.

```powershell
$sementes = 20261201, 20261202, 20261203
$referenciaCompleta = $sementes | ForEach-Object { ".godot/balance-referencia-$_--ref-esc1.jsonl" }
$oficialCompleto = $sementes | ForEach-Object { ".godot/balance-escudo-$_--esc2-oficial.jsonl" }
& $godot --headless --path . --quit-after 3000 --log-file .godot/esc2-analise-controles.log --script res://tests/analyze_balance.gd -- --conjunto ref-esc1 @referenciaCompleta --conjunto esc2-oficial @oficialCompleto
```

Os arquivos `.resume` contêm duelos gravados antes da pausa. O comando monta os conjuntos pareados a partir dos trechos completos. As contagens excluem linhas truncadas.

```powershell
$lotes = 'esc2-economia-menor', 'esc2-sem-puxada'
$sementes = 20261201, 20261202, 20261203
$prefixos = @{ 'esc2-economia-menor' = @(500, 320, 320); 'esc2-sem-puxada' = @(500, 330, 333) }
$trechos = @{ 'esc2-economia-menor' = @(0, 6, 3); 'esc2-sem-puxada' = @(0, 3, 3) }
foreach ($rotulo in $lotes) {
    $candidata = @()
    $oficial = @()
    $referencia = @()
    for ($i = 0; $i -lt $sementes.Count; $i++) {
        $semente = $sementes[$i]
        $arquivo = ".godot/balance-escudo-$semente--$rotulo.jsonl"
        $candidata += Get-Content -Encoding utf8 $arquivo -TotalCount $prefixos[$rotulo][$i]
        if ($trechos[$rotulo][$i] -gt 0) {
            $candidata += Get-Content -Encoding utf8 "$arquivo.resume" -TotalCount $trechos[$rotulo][$i]
        }
        $n = $prefixos[$rotulo][$i] + $trechos[$rotulo][$i]
        $oficial += Get-Content -Encoding utf8 ".godot/balance-escudo-$semente--esc2-oficial.jsonl" -TotalCount $n
        $referencia += Get-Content -Encoding utf8 ".godot/balance-referencia-$semente--ref-esc1.jsonl" -TotalCount $n
    }
    $dados = @{ candidata = $candidata; oficial = $oficial; referencia = $referencia }
    foreach ($nome in $dados.Keys) {
        $caminho = ".godot/pares-$rotulo-$nome.jsonl"
        [IO.File]::WriteAllLines((Join-Path (Get-Location) $caminho), [string[]]$dados[$nome])
    }
    foreach ($controle in 'oficial', 'referencia') {
        & $godot --headless --path . --quit-after 3000 --log-file ".godot/pares-$rotulo-$controle.log" --script res://tests/analyze_balance.gd -- --conjunto $controle ".godot/pares-$rotulo-$controle.jsonl" --conjunto $rotulo ".godot/pares-$rotulo-candidata.jsonl" --controle $controle
    }
}
```
