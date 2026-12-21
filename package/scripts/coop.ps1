<#
    Hollow Knight Co-op (HKMP co-op build): install, uninstall or check.
    Normally started through Install.bat, Uninstall.bat or "Check Version.bat".

    powershell -NoProfile -ExecutionPolicy Bypass -File coop.ps1 -Action Install|Uninstall|Check
        [-GamePath "X:\Games\Hollow Knight"] [-Force]
#>
param(
    [ValidateSet('Install', 'Uninstall', 'Check')]
    [string]$Action = 'Check',
    [string]$GamePath,
    [switch]$Force,
    # Skip the "game is running" check (for testing on a copy of the game while it runs)
    [switch]$IgnoreRunningGame
)

$ErrorActionPreference = 'Stop'

$PackageRoot = Split-Path -Parent $PSScriptRoot
$FilesRoot = Join-Path $PackageRoot 'files'
$Manifest = Get-Content -LiteralPath (Join-Path $PackageRoot 'manifest.json') -Raw | ConvertFrom-Json
$ExpectedGameVersion = $Manifest.gameVersion
$BackupFolderName = 'Managed.coop-backup'

function Write-Step([string]$Text) { Write-Host "-> $Text" -ForegroundColor Cyan }
function Write-Good([string]$Text) { Write-Host "   $Text" -ForegroundColor Green }
function Write-Note([string]$Text) { Write-Host "   $Text" -ForegroundColor Yellow }
function Stop-WithError([string]$Text) {
    Write-Host ''
    Write-Host "ERROR: $Text" -ForegroundColor Red
    exit 1
}

function Test-GameFolder([string]$Path) {
    if (-not $Path) { return $false }
    try {
        return (Test-Path -LiteralPath (Join-Path $Path 'hollow_knight.exe')) -and
               (Test-Path -LiteralPath (Join-Path $Path 'hollow_knight_Data\Managed\Assembly-CSharp.dll'))
    } catch {
        return $false
    }
}

function Find-GameFolder {
    if ($GamePath) {
        if (Test-GameFolder $GamePath) { return (Resolve-Path -LiteralPath $GamePath).Path }
        Stop-WithError "No Hollow Knight found at '$GamePath' (hollow_knight.exe should be in that folder)."
    }

    # The package may have been extracted into the game folder itself
    $candidates = @((Split-Path -Parent $PackageRoot), $PackageRoot)
    foreach ($drive in (Get-PSDrive -PSProvider FileSystem -ErrorAction SilentlyContinue)) {
        $root = $drive.Root
        if (-not $root) { continue }
        $candidates += @(
            (Join-Path $root 'Games\Hollow Knight'),
            (Join-Path $root 'Hollow Knight'),
            (Join-Path $root 'GOG Games\Hollow Knight'),
            (Join-Path $root 'Program Files\Hollow Knight'),
            (Join-Path $root 'Program Files (x86)\Hollow Knight'),
            (Join-Path $root 'Program Files (x86)\GOG Galaxy\Games\Hollow Knight')
        )
    }
    foreach ($candidate in $candidates) {
        if (Test-GameFolder $candidate) { return (Resolve-Path -LiteralPath $candidate).Path }
    }

    Write-Host 'Could not find Hollow Knight automatically. Pick the folder that contains hollow_knight.exe.'
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = 'Select your Hollow Knight folder (the one with hollow_knight.exe in it)'
    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK -and (Test-GameFolder $dialog.SelectedPath)) {
        return $dialog.SelectedPath
    }
    Stop-WithError "No Hollow Knight folder selected. You can also pass it directly, for example:`n  Install.bat -GamePath `"D:\Games\Hollow Knight`""
}

function Get-GameVersions([string]$Managed) {
    # The game version is stored as a UTF-16 string inside Assembly-CSharp.dll (also after the mod loader is added)
    $bytes = [IO.File]::ReadAllBytes((Join-Path $Managed 'Assembly-CSharp.dll'))
    $found = @{}
    foreach ($offset in 0, 1) {
        $text = [Text.Encoding]::Unicode.GetString($bytes, $offset, $bytes.Length - $offset)
        foreach ($match in [regex]::Matches($text, '1\.[0-9]\.[0-9]{1,3}\.[0-9]{4,5}')) {
            $found[$match.Value] = $true
        }
    }
    return @($found.Keys | Sort-Object)
}

function Test-HasModLoader([string]$Managed) {
    $bytes = [IO.File]::ReadAllBytes((Join-Path $Managed 'Assembly-CSharp.dll'))
    return [Text.Encoding]::ASCII.GetString($bytes).Contains('ModHooks')
}

function Assert-GameClosed([string]$Game) {
    if ($IgnoreRunningGame) { return }
    foreach ($process in @(Get-Process -Name 'hollow_knight' -ErrorAction SilentlyContinue)) {
        $exe = $null
        try { $exe = $process.Path } catch { }
        # A game started from another folder doesn't matter; if the path can't be read, assume it is this one
        if (-not $exe -or $exe.StartsWith($Game, [StringComparison]::OrdinalIgnoreCase)) {
            Stop-WithError 'Hollow Knight is running. Close the game, then run this again.'
        }
    }
}

function Assert-CanWrite([string]$Managed) {
    # A game installed under Program Files needs an elevated installer
    $probe = Join-Path $Managed '.coop-write-test'
    try {
        [IO.File]::WriteAllText($probe, 'ok')
        Remove-Item -LiteralPath $probe -Force
    } catch {
        Stop-WithError "Windows doesn't allow changing files in $Managed.`nRight-click the .bat file and choose 'Run as administrator'."
    }
}

function Get-Sha256([string]$Path) {
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

# Returns the package files that are missing or different in the game folder
function Get-MismatchedFiles([string]$Managed) {
    $bad = @()
    foreach ($file in $Manifest.files) {
        $installed = Join-Path $Managed $file.path
        if (-not (Test-Path -LiteralPath $installed) -or (Get-Sha256 $installed) -ne $file.sha256) {
            $bad += $file.path
        }
    }
    return , $bad
}

function Install-Coop([string]$Game) {
    $managed = Join-Path $Game 'hollow_knight_Data\Managed'
    $backup = Join-Path $Game "hollow_knight_Data\$BackupFolderName"
    Assert-GameClosed $Game
    Assert-CanWrite $managed

    Write-Step 'Checking game version'
    $versions = Get-GameVersions $managed
    if ($versions -notcontains $ExpectedGameVersion) {
        $message = "This package is made for Hollow Knight $ExpectedGameVersion, but this game reports: $($versions -join ', ')."
        if (-not $Force) {
            Stop-WithError "$message`nAll players need that exact version. (Add -Force to install anyway; it will most likely not work.)"
        }
        Write-Note $message
    } else {
        Write-Good "Game version $ExpectedGameVersion"
    }

    if (Test-Path -LiteralPath $backup) {
        Write-Step 'Backup of the original files already exists, keeping it'
        Write-Good $backup
    } else {
        Write-Step 'Backing up the original game files'
        if (Test-HasModLoader $managed) {
            Write-Note 'This game already had a mod loader installed; that state is what gets backed up.'
        }
        Copy-Item -LiteralPath $managed -Destination $backup -Recurse
        Write-Good $backup
    }

    Write-Step "Installing co-op mod $($Manifest.coopVersion)"
    foreach ($file in $Manifest.files) {
        $source = Join-Path $FilesRoot $file.path
        $target = Join-Path $managed $file.path
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
        Copy-Item -LiteralPath $source -Destination $target -Force
    }

    $bad = Get-MismatchedFiles $managed
    if ($bad.Count -gt 0) {
        Stop-WithError "These files did not install correctly: $($bad -join ', ')"
    }
    Write-Good 'All files in place and verified.'

    Write-Host ''
    Write-Host 'Done! Start Hollow Knight as usual. On the main menu you will now see "Start Multiplayer".' -ForegroundColor Green
    Write-Host "Your co-op fingerprint: $($Manifest.fingerprint)  (every player should see the same one)"
}

function Uninstall-Coop([string]$Game) {
    $managed = Join-Path $Game 'hollow_knight_Data\Managed'
    $backup = Join-Path $Game "hollow_knight_Data\$BackupFolderName"
    Assert-GameClosed $Game
    Assert-CanWrite $managed

    if (-not (Test-Path -LiteralPath $backup)) {
        Stop-WithError "No backup found at $backup. Without it, reinstall the game to get the original files back."
    }

    Write-Step 'Restoring the original game files'
    foreach ($file in $Manifest.files) {
        $installed = Join-Path $managed $file.path
        $original = Join-Path $backup $file.path
        if (Test-Path -LiteralPath $original) {
            Copy-Item -LiteralPath $original -Destination $installed -Force
        } elseif (Test-Path -LiteralPath $installed) {
            Remove-Item -LiteralPath $installed -Force
        }
    }

    foreach ($dir in @((Join-Path $managed 'Mods\HKMP'), (Join-Path $managed 'Mods'))) {
        if ((Test-Path -LiteralPath $dir) -and -not (Get-ChildItem -LiteralPath $dir -Force)) {
            Remove-Item -LiteralPath $dir -Force
        }
    }

    Write-Good 'The game is back to normal. Your save files were not touched.'
    Write-Good "The backup is still at $backup (delete it if you like)."
}

function Show-Check([string]$Game) {
    $managed = Join-Path $Game 'hollow_knight_Data\Managed'
    Write-Host "Game folder:  $Game"

    $versions = Get-GameVersions $managed
    if ($versions -contains $ExpectedGameVersion) {
        Write-Good "Game version: $ExpectedGameVersion (correct)"
    } else {
        Write-Note "Game version: $($versions -join ', ') (this package needs $ExpectedGameVersion)"
    }

    $bad = Get-MismatchedFiles $managed
    if ($bad.Count -eq 0) {
        Write-Good "Co-op mod:    $($Manifest.coopVersion), installed and matching this package"
        Write-Host "Fingerprint:  $($Manifest.fingerprint)  (every player should see the same one)"
    } elseif ($bad.Count -eq @($Manifest.files).Count) {
        Write-Note 'Co-op mod:    not installed (run Install.bat)'
    } else {
        Write-Note "Co-op mod:    a different or broken install. Files that differ: $($bad -join ', ')"
        Write-Note '              Run Install.bat from the package everyone is using.'
    }
}

$game = Find-GameFolder
switch ($Action) {
    'Install' { Install-Coop $game }
    'Uninstall' { Uninstall-Coop $game }
    'Check' { Show-Check $game }
}
