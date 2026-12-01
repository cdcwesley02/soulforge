# Regressão de bugs

Para cada bug, registre sintomas, impacto, cenário mínimo, causa confirmada e correção em [bugs.md](bugs.md). Crie um teste que reproduza o erro antes da correção, confirme que ele falha pelo motivo esperado e execute novamente após corrigir. Guarde o teste em `tests/` e registre o resultado e o caminho no catálogo. Se a falha depender de toque físico ou renderização, guarde também o roteiro manual, o aparelho ou resolução e a evidência. Marque as coberturas pendentes explicitamente.

## Rodar os testes no Windows

Na raiz do projeto, com os recursos já importados pelo editor Godot 4.7.2:

```powershell
$godot = 'C:\Users\Igor Miguel\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
foreach ($test in Get-ChildItem -LiteralPath tests -Filter 'regression_*.gd' -File) {
    & $godot --headless --path . --quit-after 3000 --log-file .godot/regression.log --script ("res://tests/" + $test.Name)
    if ($LASTEXITCODE -ne 0) { throw "Falhou: $($test.Name)" }
}
```

`--quit-after 3000` encerra o Godot se um teste travar, por exemplo quando um script do jogo não compila.

Cada teste protege o **tipo** de erro, não só o caso exato. Todos foram validados com o bug recolocado no código: com o bug de volta, o teste falha. Última execução: 30/11/2026, 7 de 7 passaram.

| Bug | Teste | O que protege |
| --- | --- | --- |
| B1 | [regression_b01.gd](../tests/regression_b01.gd) | Em 4 formatos de tela (9:16, 19,5:9, 20:9 e mais largo), nenhum círculo (habilidade, saquinho, baús, encerrar) cobre a prévia, o painel de escolhas ou qualquer posição de unidade, e tudo cabe na tela. |
| B2 | [regression_b02.gd](../tests/regression_b02.gd) | Rótulos e vida das unidades nunca ficam abaixo de 14 px (`MIN_UNIT_FONT`), em escalas de 0,2 a 1,2. |
| B3 | [regression_b03.gd](../tests/regression_b03.gd) | `who()`, a prévia e o registro do confronto mostram o time ("G4 Azul" contra "G4 Vermelho"). |
| B4 | [regression_b04.gd](../tests/regression_b04.gd) | ATK e SPD não são aceitos no campeão por `powerup_useful`, pelo arrasto (`can_drop_on`/`drop_on`) nem por `choose_powerup`, e a escolha de campeão mostra só PV e DEF. |
| B5 | [regression_b05.gd](../tests/regression_b05.gd) | Prévia e aviso rápido têm pelo menos 14 px reais na janela de 405 × 720. |
| B6 | [regression_b06.gd](../tests/regression_b06.gd) | Emite o sinal do tabuleiro e verifica prévia, cancelamento e confirmação. |
| B7 | [regression_b07.gd](../tests/regression_b07.gd) | O texto de vida é sempre inteiro ("160/220" ou "160") e cabe na unidade nas escalas reais de tela cheia, inclusive com vida 9870/9990 e com as marcas de gelo e veneno. |

Os testes não cobrem o toque físico nem a aparência no aparelho. Depois de mudanças de interface, confira no celular os tamanhos e o arrasto das cartas.

No editor, aperte F5 e inicie um duelo. Selecione um guerreiro Azul, toque num peão Vermelho e depois no campeão Vermelho protegido. A prévia deve sumir e o guerreiro continuar selecionado. Volte ao peão e confirme que o primeiro toque só exibe a prévia e o segundo executa o ataque.
