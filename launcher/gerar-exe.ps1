$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path -LiteralPath $compiler)) {
    $compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe'
}
if (-not (Test-Path -LiteralPath $compiler)) {
    throw 'Compilador do .NET Framework não encontrado. Instale o .NET Framework 4.8.'
}
$source = Join-Path $PSScriptRoot 'IniciarChecklist.cs'
$manifest = Join-Path $PSScriptRoot 'checklist.manifest'
$output = Join-Path $projectRoot 'Iniciar Checklist.exe'
& $compiler /nologo /target:winexe /optimize+ /reference:System.Windows.Forms.dll "/win32manifest:$manifest" "/out:$output" $source
if ($LASTEXITCODE -ne 0) { throw 'Falha ao compilar o executável.' }
Write-Host "Executável criado: $output"
$stopSource = Join-Path $PSScriptRoot 'EncerrarChecklist.cs'
$stopOutput = Join-Path $projectRoot 'Encerrar Checklist.exe'
& $compiler /nologo /target:winexe /optimize+ /reference:System.Windows.Forms.dll /reference:System.Management.dll "/win32manifest:$manifest" "/out:$stopOutput" $stopSource
if ($LASTEXITCODE -ne 0) { throw 'Falha ao compilar o executável de encerramento.' }
Write-Host "Executável criado: $stopOutput"
