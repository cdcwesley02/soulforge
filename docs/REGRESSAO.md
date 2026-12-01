# Regressão de bugs

Para cada bug, registre sintomas, impacto, cenário mínimo, causa confirmada e correção em [bugs.md](bugs.md). Crie um teste que reproduza o erro antes da correção, confirme que ele falha pelo motivo esperado e execute novamente após corrigir. Guarde o teste em `tests/` e registre o resultado e o caminho no catálogo. Se a falha depender de toque físico ou renderização, guarde também o roteiro manual, o aparelho ou resolução e a evidência. Marque as coberturas pendentes explicitamente.

## Rodar os testes no Windows

Na raiz do projeto, com os recursos já importados pelo editor Godot 4.7.2:

```powershell
$godot = 'C:\Users\Igor Miguel\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
foreach ($test in Get-ChildItem -LiteralPath tests -Filter 'regression_*.gd' -File) {
    & $godot --headless --path . --log-file .godot/regression.log --script ("res://tests/" + $test.Name)
    if ($LASTEXITCODE -ne 0) { throw "Falhou: $($test.Name)" }
}
```

| Bug | Verificação | Cobertura |
| --- | --- | --- |
| B6 | [regression_b06.gd](../tests/regression_b06.gd) | Emite o sinal do tabuleiro e verifica prévia, cancelamento e confirmação. |
| B1–B5 e B7 | [Roteiros históricos](bugs.md#bugs-de-interface) | Roteiros manuais documentados. Automação pendente. |

No editor, aperte F5 e inicie um duelo. Selecione um guerreiro Azul, toque num peão Vermelho e depois no campeão Vermelho protegido. A prévia deve sumir e o guerreiro continuar selecionado. Volte ao peão e confirme que o primeiro toque só exibe a prévia e o segundo executa o ataque.
