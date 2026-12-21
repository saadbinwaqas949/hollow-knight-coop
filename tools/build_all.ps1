<#
    Rebuilds everything for the co-op package:
      1. Modding API for game 1.5.68.11808  -> api\OutputFinal
      2. HKMP co-op build                    -> HKMP\HKMP\bin\Release\net472
      3. Friend package                      -> dist\HK-Coop-<version>(.zip)
    Pass -Install to also copy the result into the game folder (the game must be closed).
#>
param(
    [switch]$Install,
    # Leave empty to let the installer find the game (or ask for the folder)
    [string]$GamePath = ''
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot

function Invoke-Checked([string]$What, [scriptblock]$Command) {
    Write-Host "== $What" -ForegroundColor Cyan
    & $Command
    if ($LASTEXITCODE -ne 0) { throw "$What failed (exit code $LASTEXITCODE)" }
}

Invoke-Checked 'Modding API' {
    dotnet build (Join-Path $Root 'api\Assembly-CSharp\Assembly-CSharp.csproj') -c Release -r win-x64 '-p:CopyDir=' -nologo -v:minimal
}

# HKMP compiles against the API output plus the vanilla game assemblies
Copy-Item -Path (Join-Path $Root 'api\OutputFinal\*.dll') -Destination (Join-Path $Root 'build\Managed') -Force

Invoke-Checked 'HKMP' {
    # No SourceLink: it would embed the local repository path and point at upstream sources
    dotnet build (Join-Path $Root 'HKMP\HKMP.sln') -c Release '-p:EnableSourceLink=false' --no-incremental -nologo -v:minimal
}

& (Join-Path $PSScriptRoot 'make_package.ps1') -Root $Root

if ($Install) {
    $installer = Get-ChildItem -LiteralPath (Join-Path $Root 'dist') -Directory |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $installer.FullName 'scripts\coop.ps1') -Action Install @(if ($GamePath) { '-GamePath', $GamePath })
}
