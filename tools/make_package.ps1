<#
    Builds the friend package: dist\HK-Coop-<version>\ and dist\HK-Coop-<version>.zip
    Run after building the Modding API (api\OutputFinal) and HKMP (Release).
#>
param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'

$GameVersion = '1.5.68.11808'
$ApiOut = Join-Path $Root 'api\OutputFinal'
$HkmpOut = Join-Path $Root 'HKMP\HKMP\bin\Release\net472'
$PackageSrc = Join-Path $Root 'package'
$Dist = Join-Path $Root 'dist'

$versionLine = Select-String -LiteralPath (Join-Path $Root 'HKMP\HKMP\Version.cs') -Pattern 'String = "([^"]+)"'
$CoopVersion = $versionLine.Matches[0].Groups[1].Value
$Name = "HK-Coop-$CoopVersion"
$Stage = Join-Path $Dist $Name
$Zip = Join-Path $Dist "$Name.zip"

if (Test-Path -LiteralPath $Stage) { Remove-Item -LiteralPath $Stage -Recurse -Force }
foreach ($dir in 'files\Mods\HKMP', 'scripts', 'licenses', 'source') {
    New-Item -ItemType Directory -Force -Path (Join-Path $Stage $dir) | Out-Null
}

# Paths are relative to hollow_knight_Data\Managed
$files = [ordered]@{
    'Assembly-CSharp.dll'                = Join-Path $ApiOut 'Assembly-CSharp.dll'
    'MMHOOK_Assembly-CSharp.dll'         = Join-Path $ApiOut 'MMHOOK_Assembly-CSharp.dll'
    'MMHOOK_PlayMaker.dll'               = Join-Path $ApiOut 'MMHOOK_PlayMaker.dll'
    'Mono.Cecil.dll'                     = Join-Path $ApiOut 'Mono.Cecil.dll'
    'MonoMod.RuntimeDetour.dll'          = Join-Path $ApiOut 'MonoMod.RuntimeDetour.dll'
    'MonoMod.Utils.dll'                  = Join-Path $ApiOut 'MonoMod.Utils.dll'
    'Newtonsoft.Json.dll'                = Join-Path $ApiOut 'Newtonsoft.Json.dll'
    'mscorlib.dll'                       = Join-Path $ApiOut 'mscorlib.dll'
    'unityscenerepacker.dll'             = Join-Path $ApiOut 'unityscenerepacker.dll'
    'Mods\HKMP\HKMP.dll'                 = Join-Path $HkmpOut 'HKMP.dll'
    'Mods\HKMP\HKMP.pdb'                 = Join-Path $HkmpOut 'HKMP.pdb'
    'Mods\HKMP\BouncyCastle.Cryptography.dll' = Join-Path $HkmpOut 'BouncyCastle.Cryptography.dll'
}

# A DLL's CodeView debug record ("RSDS") holds the absolute .pdb path from the build machine (MonoMod writes one
# for Assembly-CSharp, which would reveal the local user folder). Only debuggers read it, so keep just the file name.
function Remove-DebugPaths([string]$Path) {
    $bytes = [IO.File]::ReadAllBytes($Path)
    $latin1 = [Text.Encoding]::GetEncoding(28591)
    $text = $latin1.GetString($bytes)
    $changed = $false
    $index = $text.IndexOf('RSDS', [StringComparison]::Ordinal)
    while ($index -ge 0 -and $index + 24 -lt $text.Length) {
        $start = $index + 24  # signature (4) + GUID (16) + age (4)
        $end = $text.IndexOf([char]0, $start)
        if ($end -lt 0) { break }
        $pdbPath = $text.Substring($start, $end - $start)
        # Only paths from this PC; third-party DLLs keep their own records (some are strong-name signed)
        if ($pdbPath.StartsWith($env:USERPROFILE, [StringComparison]::OrdinalIgnoreCase) -or
            $pdbPath.StartsWith($Root, [StringComparison]::OrdinalIgnoreCase)) {
            $nameBytes = [Text.Encoding]::UTF8.GetBytes([IO.Path]::GetFileName($pdbPath))
            for ($i = $start; $i -lt $end; $i++) { $bytes[$i] = 0 }
            [Array]::Copy($nameBytes, 0, $bytes, $start, $nameBytes.Length)
            $changed = $true
        }
        $index = $text.IndexOf('RSDS', $end, [StringComparison]::Ordinal)
    }
    if ($changed) { [IO.File]::WriteAllBytes($Path, $bytes) }
}

$entries = @()
foreach ($relative in $files.Keys) {
    $target = Join-Path (Join-Path $Stage 'files') $relative
    Copy-Item -LiteralPath $files[$relative] -Destination $target
    if ($target -like '*.dll') { Remove-DebugPaths $target }
    $entries += [ordered]@{
        path   = $relative
        sha256 = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLowerInvariant()
    }
}

# Short fingerprint over all file hashes, so players can compare installs in chat
$joined = ($entries | ForEach-Object { "$($_.path)=$($_.sha256)" }) -join "`n"
$sha = [Security.Cryptography.SHA256]::Create()
$fingerprintBytes = $sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($joined))
$Fingerprint = (($fingerprintBytes[0..3] | ForEach-Object { $_.ToString('X2') }) -join '')

$manifest = [ordered]@{
    coopVersion = $CoopVersion
    gameVersion = $GameVersion
    built       = (Get-Date -Format 'yyyy-MM-dd')
    fingerprint = $Fingerprint
    files       = $entries
}
$manifest | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $Stage 'manifest.json') -Encoding UTF8

# Scripts and guide
Copy-Item -LiteralPath (Join-Path $PackageSrc 'scripts\coop.ps1') -Destination (Join-Path $Stage 'scripts')
foreach ($bat in Get-ChildItem -LiteralPath $PackageSrc -Filter '*.bat') {
    Copy-Item -LiteralPath $bat.FullName -Destination $Stage
}
$readme = (Get-Content -LiteralPath (Join-Path $PackageSrc 'README.txt') -Raw).
    Replace('@COOPVERSION@', $CoopVersion).Replace('@GAMEVERSION@', $GameVersion)
$readme = $readme -replace "`r?`n", "`r`n"
[IO.File]::WriteAllText((Join-Path $Stage 'README.txt'), $readme, (New-Object Text.UTF8Encoding $false))

# Licenses
Copy-Item -LiteralPath (Join-Path $Root 'HKMP\LICENSE') -Destination (Join-Path $Stage 'licenses\HKMP-LICENSE.txt')
Copy-Item -LiteralPath (Join-Path $Root 'api\LICENSE') -Destination (Join-Path $Stage 'licenses\ModdingAPI-LICENSE.txt')

# Source changes (LGPL): diff against the upstream commits, including new files
function Write-RepoPatch([string]$Repo, [string]$Base, [string]$OutFile, [string[]]$Exclude) {
    # git writes the diffs itself (--output) so PowerShell never re-encodes them; parts are joined as bytes
    $ErrorActionPreference = 'Continue'
    $tmp = [IO.Path]::GetTempFileName()
    $parts = New-Object System.Collections.Generic.List[byte[]]
    try {
        & git -C $Repo diff "--output=$tmp" $Base -- . 2>$null
        $parts.Add([IO.File]::ReadAllBytes($tmp))
        foreach ($file in (& git -C $Repo ls-files --others --exclude-standard)) {
            if ($Exclude | Where-Object { $file -like $_ }) { continue }
            Push-Location -LiteralPath $Repo
            try { & git diff --no-index "--output=$tmp" -- /dev/null $file 2>$null } finally { Pop-Location }
            $parts.Add([IO.File]::ReadAllBytes($tmp))
        }
    } finally {
        Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue
    }
    $stream = [IO.File]::Create($OutFile)
    try { foreach ($part in $parts) { $stream.Write($part, 0, $part.Length) } } finally { $stream.Close() }
}
Write-RepoPatch (Join-Path $Root 'HKMP') 'b20abb3' (Join-Path $Stage 'source\hkmp-coop.patch') @('*LocalBuildProperties.props')
Write-RepoPatch (Join-Path $Root 'api') '1.5.78.11833-77' (Join-Path $Stage 'source\modding-api-coop.patch') @('Vanilla/*', '*LocalBuildProperties.props')
Copy-Item -LiteralPath (Join-Path $Root 'tools\make_coop_mapping.py') -Destination (Join-Path $Stage 'source')
# Keep the repository's patches folder in step with the package
$repoPatches = Join-Path $Root 'patches'
New-Item -ItemType Directory -Force -Path $repoPatches | Out-Null
Copy-Item -Path (Join-Path $Stage 'source\*.patch') -Destination $repoPatches -Force
@"
Source changes in this package
==============================
hkmp-coop.patch         Changes to HKMP, upstream commit b20abb3 (github.com/Extremelyd1/HKMP).
modding-api-coop.patch  Changes to the Modding API, tag 1.5.78.11833-77 (github.com/hk-modding/api).
make_coop_mapping.py    Generates the shared-progress save mapping (HKMP/Resource/save-data.json).

Apply with: git apply <patch> in a checkout of the matching upstream version.
"@ | Set-Content -LiteralPath (Join-Path $Stage 'source\README.txt') -Encoding UTF8

if (Test-Path -LiteralPath $Zip) { Remove-Item -LiteralPath $Zip -Force }
Compress-Archive -LiteralPath $Stage -DestinationPath $Zip

Write-Host "Package: $Stage"
Write-Host "Zip:     $Zip ($([math]::Round((Get-Item -LiteralPath $Zip).Length / 1MB, 1)) MB)"
Write-Host "Version: $CoopVersion, fingerprint $Fingerprint"
