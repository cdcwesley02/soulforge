param([string]$Git = 'git')
$ErrorActionPreference = 'Stop'
$requiredAssets = Get-ChildItem scripts -Filter '*.gd' | Select-String 'preload\("res://(assets/[^"]+)"\)' -AllMatches |
    ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
foreach ($asset in $requiredAssets) {
    & $Git ls-files --error-unmatch -- $asset | Out-Null
    if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $asset)) { throw "Recurso obrigatório fora da cópia do Git: $asset" }
}
Write-Output 'B15 passou.'
