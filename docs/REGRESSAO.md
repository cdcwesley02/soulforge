# Regressão de bugs

Para cada bug, registre sintomas, impacto, cenário mínimo, causa confirmada e correção em [bugs.md](bugs.md). Crie um teste que reproduza o erro antes da correção, confirme que ele falha pelo motivo esperado e execute novamente após corrigir. Guarde o teste em `tests/` e registre o resultado e o caminho no catálogo. Se a falha depender de toque físico ou renderização, guarde também o roteiro manual, o aparelho ou resolução e a evidência. Marque as coberturas pendentes explicitamente.

## Rodar os testes no Windows

Na raiz do projeto, com os recursos já importados pelo editor Godot 4.7.2:

```powershell
$godot = 'C:\Users\Igor Miguel\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
$gitExe = 'C:\Users\Igor Miguel\AppData\Local\GitHubDesktop\app-3.7.1\resources\app\git\cmd\git.exe'
& .\tests\regression_b15.ps1 -Git $gitExe
foreach ($test in Get-ChildItem -LiteralPath tests -Filter 'regression_*.gd' -File) {
    $saida = & $godot --headless --path . --quit-after 3000 --log-file .godot/regression.log --script ("res://tests/" + $test.Name) 2>&1
    $saida
    if ($LASTEXITCODE -ne 0 -or !($saida -match 'pass(ou|aram)\.$') -or ($saida -match 'SCRIPT ERROR')) {
        throw "Falhou ou não concluiu: $($test.Name)"
    }
}
```

`--quit-after 3000` encerra o Godot se um teste travar, por exemplo quando um script do jogo não compila. Nesse caso o Godot pode sair com código 0: um teste só passou se também imprimiu "… passou.".

Depois de criar um script com `class_name` novo (como `DraftState`), rode uma vez `& $godot --headless --path . --import --quit-after 2000` para o Godot registrar a classe. Sem isso, os testes não a encontram.

Cada teste protege o **tipo** de erro, não só o caso exato. Os testes de bug foram validados com o bug recolocado no código: com o bug de volta, o teste falha. Os testes de funcionalidade foram escritos antes do código e vistos falhando. Na execução de 01/12/2026 passaram os 36 scripts do Godot e a verificação B15 no Git.

| Bug | Teste | O que protege |
| --- | --- | --- |
| B1 | [regression_b01.gd](../tests/regression_b01.gd) | Em 4 formatos de tela (9:16, 19,5:9, 20:9 e mais largo), nenhum círculo (habilidade, saquinho, baús, encerrar) cobre a prévia, o painel de escolhas ou qualquer posição de unidade, e tudo cabe na tela. |
| B2 | [regression_b02.gd](../tests/regression_b02.gd) | Rótulos e vida das unidades nunca ficam abaixo de 14 px (`MIN_UNIT_FONT`), em escalas de 0,2 a 1,2. |
| B3 | [regression_b03.gd](../tests/regression_b03.gd) | `who()`, a prévia e o registro do confronto mostram o time ("MAG4 Azul" contra "MAG4 Vermelho"). |
| B4 | [regression_b04.gd](../tests/regression_b04.gd) | ATK e SPD não são aceitos no campeão por `powerup_useful`, pelo arrasto (`can_drop_on`/`drop_on`) nem por `choose_powerup`, e as cartas de campeão do draft mostram só PV e DEF. |
| B5 | [regression_b05.gd](../tests/regression_b05.gd) | Prévia e aviso rápido têm pelo menos 14 px reais na janela de 405 × 720. |
| B6 | [regression_b06.gd](../tests/regression_b06.gd) | Emite o sinal do tabuleiro e verifica prévia, cancelamento e confirmação. |
| B7 | [regression_b07.gd](../tests/regression_b07.gd) | O texto de vida é sempre inteiro ("160/220" ou "160") e cabe na unidade nas escalas reais de tela cheia, inclusive com vida 9870/9990 e com as marcas de gelo e veneno. |
| B8 | [regression_b01.gd](../tests/regression_b01.gd) | Verifica a geometria da prévia logo após abrir, pegando o painel superdimensionado que caracterizava o B8. |
| B9 | [regression_b09.gd](../tests/regression_b09.gd) | Rótulos de guerreiros vizinhos, no nível máximo e com a sigla mais larga, não se encostam em nenhuma posição. |
| B10 | [regression_b10.gd](../tests/regression_b10.gd) | O duelo acaba no meio do turno da IA: `busy` desliga e o topo diz "fim do duelo", não "IA jogando...". |
| B11 | [regression_b11.gd](../tests/regression_b11.gd) | `who()` une unidade e time com espaço não separável, então a quebra de linha da prévia não os separa. |
| B12 | [regression_b12.gd](../tests/regression_b12.gd) | Quatro avisos seguidos na mesma unidade ficam pelo menos 26 px (da arte) um do outro, e os de outra unidade não se deslocam. |
| B13 | [regression_b13.gd](../tests/regression_b13.gd) | A Prece mostra a cura real ("+10" quando faltam 10 PV). |
| B14 | [regression_b14.gd](../tests/regression_b14.gd) | A prévia prevê reações, dano, derrotas e revides nos cenários dirigidos e preserva o estado real do duelo. |
| B15 | [regression_b15.ps1](../tests/regression_b15.ps1) | Recursos obrigatórios constam no índice do Git e existem em disco. |
| B16 | [regression_b16.gd](../tests/regression_b16.gd) | Compara os três golpes com a execução, incluindo Gelo, Proteção, Vampirismo, Inferno e a preservação da vida dos vizinhos. |
| B17 | [regression_b17.gd](../tests/regression_b17.gd) | A IA escolhe o golpe que derrota o campeão por reação elemental. |
| B18 | [regression_b18.gd](../tests/regression_b18.gd) | Baús e saquinho bloqueiam a confirmação oculta e permitem um novo confronto ao fechar. |
| B19 | [regression_b19.gd](../tests/regression_b19.gd) | O autor do veneno ativo recebe XP, inclusive na Forja. Renovação, morte e renascimento preservam o crédito correto. |
| B20 | [regression_b20.gd](../tests/regression_b20.gd) | O contador compara o golpe crítico com um golpe normal que pode disparar a mesma reação. |
| B21 | [regression_b21.gd](../tests/regression_b21.gd) | Os PV cabem nos anéis, com altura de fonte de pelo menos 14 px reais em três janelas de retrato. |
| B22 | [regression_b22.gd](../tests/regression_b22.gd) | O botão real da tela de resultado abre um novo draft. |
| B23 | [regression_b23.gd](../tests/regression_b23.gd) | Os avisos de Fênix, Regeneração e Vampirismo mostram a cura efetiva e somem quando a cura é zero. |
| B24 | [regression_b24.gd](../tests/regression_b24.gd) | O bônus de revide multiplica o dano após DEF e piso, com diferentes valores de armadura. |
| B25 | [regression_b25.gd](../tests/regression_b25.gd) | O Vampirismo cura pelos PV retirados, inclusive em um crítico letal. |
| B26 | [regression_b26.gd](../tests/regression_b26.gd) | Peões recebem os quatro atributos do baú, inclusive arrastando a carta pelo viewport. |
| B27 | [regression_b27.gd](../tests/regression_b27.gd) | A prévia longa fica na faixa livre e permite rolar até o fim do texto. |

| Funcionalidade | Teste | O que protege |
| --- | --- | --- |
| Classes | [regression_classes.gd](../tests/regression_classes.gd) | Cada guerreiro nasce com a classe do `GameConfig`, com os atributos da tabela; o Mago começa com uma runa elemental; rótulo "MAG4". |
| Passivas | [regression_passives.gd](../tests/regression_passives.gd) | Escudo vizinho (não soma com dois Guardiões, some sem Guardião), Execução, Fúria já no revide e na prévia, Arcano com fogo e gelo na barra de 3 (2 stacks por golpe, a sobra começa a barra nova), Prece (não cura quem está cheio) e os confrontos do pedra-papel-tesoura. |
| Primeiro turno | [regression_first_team.gd](../tests/regression_first_team.gd) | Com `first_team = 1`, o Vermelho começa, a rodada avança no turno dele e o Azul recebe ouro, diamantes, puxada e cura inicial. |
| Limite de ataques | [regression_attack_limit.gd](../tests/regression_attack_limit.gd) | Cota por time e reinício no próprio turno, bloqueio de ataques para jogador e IA, bloqueio da prévia do jogador e uma ação por guerreiro. Cobre habilidade, revides e congelamento fora da cota, o indicador, o aviso, o destaque de fim de turno e a configuração de seis ataques. |
| Draft | [regression_draft.gd](../tests/regression_draft.gd) | Ordem em serpente, campeões por último, limite de 2 por classe, escolhas fora da vez recusadas, IA respondendo ao adversário e 200 drafts completos da IA dentro das regras. |
| Reações | [regression_reactions.gd](../tests/regression_reactions.gd) | Barra de 3: Fogo derrete Gelo em Água, 3 iguais (Eclipse), par 2+1 com forças proporcionais (Pântano), par ★ (Glaciação congela), derreter e explodir no mesmo golpe (Vapor), Ruptura, sobra do Mago começa barra nova, Julgamento cura, prévia avisa a reação e a Água sai do saquinho. |
| Pares ★ | [regression_star_pairs.gd](../tests/regression_star_pairs.gd) | Seis efeitos próprios pelo golpe real, duração, imunidade, dano nos vizinhos, recompensa e XP. Compara prévia e execução, incluindo dano e quedas de vizinhos no revide normal e no contra-ataque extra. Cobre a configuração de referência e reações antigas. |
| Contra-ataque extra | [regression_counter.gd](../tests/regression_counter.gd) | Valores por classe e com a runa, golpe extra com 100% e nenhum com 0%, sem extra para defensor congelado, caído ou peão, frequência de 15% em 2.000 confrontos, prévia com probabilidades somando 100% e a linha "Contra-ataque extra", e IA evitando defensores com mais chance. |
| Tela do draft | [regression_draft_screen.gd](../tests/regression_draft_screen.gd) | Dois toques para escolher, toques na vez da IA e durante o cara ou coroa ignorados, a IA nunca escolhe pelo jogador mesmo com duas vezes da IA disparadas juntas, carta de classe no limite desabilitada e resultado gravado no `GameConfig`. |
| Confronto animado | [regression_confrontation.gd](../tests/regression_confrontation.gd) | Confirmação em dois toques, movimento ao centro, ordem e avanço dos golpes, bloqueio de entrada, revide cancelado por Gelo, vitória após animação e continuidade da IA. |
| Queda de recompensas | [regression_reward_drops.gd](../tests/regression_reward_drops.gd) | Moeda e diamante aparecem uma vez no ponto da derrota, caem, quicam e somem. O saldo recebe a recompensa no abate. |
| Ataques animados dos peões | [regression_pawn_attacks.gd](../tests/regression_pawn_attacks.gd) | Os peões golpeiam após avançar até o alvo e retornam antes de passar o turno ou exibir a vitória. Cobre peão, guerreiro e campeão como alvo. |
| Impacto Crítico | [regression_critical.gd](../tests/regression_critical.gd) | Chance e dano base, bônus da runa, dano após DEF, proteção, prévia sem sorteio, revide, abate e interação com reações. |

A caça de bugs também fica fora da suíte: `& $godot --headless --path . --script res://tests/hunt_bugs.gd -- 60` roda duelos IA contra IA com uma versão instrumentada do duelo ([probe_game.gd](../tests/probe_game.gd)). A cada quadro, ela confere as regras do sistema, a prévia contra o dano real e o layout do tabuleiro, e imprime cada tipo de problema uma vez, com a contagem.

A comparação pareada do crítico também fica fora da suíte: `& $godot --headless --path . --max-fps 1000 --script res://tests/sim_critical.gd -- 500 20261210 critico` joga cada cenário com e sem crítico (troque `critico` por `contra` para comparar com e sem contra-ataque extra) e grava o resumo em `.godot/critico-<semente>.json`.

A simulação de equilíbrio não faz parte da suíte, porque leva cerca de 11 minutos para 500 duelos: `& $godot --headless --path . --script res://tests/sim_draft.gd -- 500` (acrescente `--vs-random` para medir a IA de draft contra um time sorteado).

Os testes não cobrem o toque físico nem a aparência no aparelho. Depois de mudanças de interface, confira no celular os tamanhos e o arrasto das cartas.

No editor, aperte F5 e inicie um duelo. Selecione um guerreiro Azul, toque num peão Vermelho e depois no campeão Vermelho protegido. A prévia deve sumir e o guerreiro continuar selecionado. Volte ao peão e confirme que o primeiro toque só exibe a prévia e o segundo executa o ataque.

## Cobertura da prévia elemental

O teste dirigido de B14 compara a prévia elemental com o confronto real. O comparador geral de `probe_game.gd` verifica a vida final dos dois participantes contra os resultados de probabilidade positiva da prévia. Inclui reações, cura, crítico e o golpe extra. O caçador encerra com código de falha se encontrar uma divergência.
