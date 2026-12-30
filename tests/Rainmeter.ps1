<#
.SYNOPSIS
Runs a test skin in a Rainmeter instance of its own and returns the log and the files the test has written.

.DESCRIPTION
The instance has its own Rainmeter.ini and a copy of the skins in the temp folder. So the skins, notes and settings of the user
are not touched, and a Rainmeter that is already running keeps running. All skins are hidden. The test skin ends the instance
with !Quit, after the time limit it is stopped. Never send bangs with Rainmeter.exe here, they could reach the Rainmeter of the user.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Root,
    [Parameter(Mandatory)][string]$Rainmeter,
    # Folder with the test skin Test.ini
    [Parameter(Mandatory)][string]$Test,
    # Content of UserSettings.inc
    [string]$Settings = '',
    [int]$Timeout = 60
)

$ErrorActionPreference = 'Stop'
$Root = (Resolve-Path -LiteralPath $Root).ProviderPath.TrimEnd('\')
$temp = Join-Path ([System.IO.Path]::GetTempPath()) "FrostDash-$([guid]::NewGuid())"
$process = $null
try {
    $skins, $config = "$temp\Skins", "$temp\Config"
    foreach ($folder in "$skins\FrostDash", "$skins\Test\Work\CPUdash", "$config\Plugins") { [void](New-Item -ItemType Directory -Force -Path $folder) }

    # Only files that are or will be part of the repository, so no notes and settings of the user
    foreach ($file in @(git -C $Root -c core.quotepath=off ls-files --cached --others --exclude-standard)) {
        if ($file -match '^(\.github|docs|scripts|tests)/' -or -not (Test-Path -LiteralPath "$Root\$file")) { continue }
        $target = "$skins\FrostDash\$($file -replace '/', '\')"
        [void](New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target))
        Copy-Item -LiteralPath "$Root\$file" -Destination $target
    }
    Copy-Item -Path "$Test\*" -Destination "$skins\Test"
    $platform = if ([Environment]::Is64BitOperatingSystem) { '64-bit' } else { '32-bit' }
    Copy-Item -Path "$Root\@Resources\RedistrutablePlugin\$platform\*.dll" -Destination "$config\Plugins"

    function Get-Names([string]$Folder, [string]$Filter) {
        Get-ChildItem -LiteralPath $Folder -Recurse -Filter $Filter | ForEach-Object { $_.FullName.Substring($Folder.Length + 1) } | Sort-Object
    }
    $inis = @(Get-Names "$skins\FrostDash" '*.ini')
    [System.IO.File]::WriteAllText("$skins\Test\Scripts.txt", (@(Get-Names "$skins\FrostDash" '*.lua') -join "`n"))
    [System.IO.File]::WriteAllText("$skins\Test\Skins.txt", ($inis -join "`n"))
    [System.IO.File]::WriteAllText("$skins\Test\Tests.txt", (@(Get-Names "$skins\Test" '*.test.lua') -join "`n"))
    [System.IO.File]::WriteAllText("$skins\FrostDash\UserSettings.inc", "[Variables]`r`n$Settings`r`n")

    # Only the test skin is loaded, it loads the others. The details windows are transparent, so a test can open them.
    $options = @('[Rainmeter]', "SkinPath=$skins\", 'Logging=1', 'DisableVersionCheck=1', 'TrayIcon=0', '[Test]', 'Active=1', 'StartHidden=1')
    foreach ($folder in $inis | Split-Path -Parent | Sort-Object -Unique) {
        $options += "[FrostDash\$folder]", 'Active=0', 'StartHidden=1', 'WindowX=0', 'WindowY=0', 'SavePosition=0'
        if ($folder -like '*\Details') { $options += 'AlphaValue=0', 'ClickThrough=1' }
    }
    [System.IO.File]::WriteAllText("$config\Rainmeter.ini", ($options -join "`r`n") + "`r`n", [System.Text.Encoding]::Unicode)

    $process = Start-Process -FilePath $Rainmeter -ArgumentList "`"$config\Rainmeter.ini`"" -PassThru
    $finished = $process.WaitForExit($Timeout * 1000)
    if (-not $finished) { $process.Kill(); [void]$process.WaitForExit(5000) }

    function Read-Result([string]$Path) { if (Test-Path -LiteralPath $Path) { @([System.IO.File]::ReadAllLines($Path) -ne '') } }
    [pscustomobject]@{
        Finished = $finished
        Skins    = $inis
        Log      = @(Read-Result "$config\Rainmeter.log")
        Results  = @(Read-Result "$skins\Test\Results.txt")
    }
} finally {
    if ($process -and -not $process.HasExited) { $process.Kill(); [void]$process.WaitForExit(5000) }
    # A script that a skin has started can still use the folder for a moment
    for ($i = 0; $i -lt 10 -and (Test-Path -LiteralPath $temp); $i++) {
        try { Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction Stop } catch { Start-Sleep -Milliseconds 500 }
    }
}
