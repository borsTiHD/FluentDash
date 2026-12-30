<#
.SYNOPSIS
Builds the installable package FrostDash_<version>.rmskin.

.DESCRIPTION
Packs all files that are tracked by git, so private files (notes, UserSettings.inc, Cores.txt) never get into the package.
A .rmskin file is a zip with RMSKIN.ini, Skins\ and Plugins\, followed by a footer of 16 bytes.

.EXAMPLE
.\scripts\build.ps1 1.2.3
#>
[CmdletBinding()]
param(
    # SemVer without "v", e.g. 1.2.3 or 1.3.0-beta.1
    [Parameter(Mandatory, Position = 0)]
    [ValidatePattern('^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(-[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?$')]
    [string]$Version,

    [string]$OutDir
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression

$name = 'FrostDash'
$root = Split-Path -Parent $PSScriptRoot
if (-not $OutDir) { $OutDir = Join-Path $root 'dist' }
$OutDir = (New-Item -ItemType Directory -Force -Path $OutDir).FullName
$target = Join-Path $OutDir "${name}_$Version.rmskin"

# Only for development, not needed by the skins
$exclude = '^(\.github/|\.gitignore$|\.gitattributes$|AGENTS\.md$|docs/|scripts/|tests/)'
# These DLLs go to Plugins\, the installer of Rainmeter copies them to the right place
$plugin = '^@Resources/RedistrutablePlugin/(32|64)-bit/([^/]+\.dll)$'

# MergeSkins: an update must not remove the notes and UserSettings.inc of the user. Without it the installer moves the whole
# folder to @Backup, and the next update deletes this backup.
$options = @"
[rmskin]
Name=$name
Author=borsTiHD
Version=$Version
LoadType=Skin
Load=$name\Settings\Settings.ini
MergeSkins=1
MinimumRainmeter=5.0.0.0
"@ -replace '\r?\n', "`r`n"

$files = @(git -C $root -c core.quotepath=off ls-files)
if ($LASTEXITCODE -ne 0 -or -not $files) { throw 'git ls-files failed, the package is built from the tracked files.' }

$utf8 = New-Object System.Text.UTF8Encoding $false
$plugins = @()

$stream = [System.IO.File]::Open($target, 'Create', 'ReadWrite')
try {
    $zip = New-Object System.IO.Compression.ZipArchive $stream, ([System.IO.Compression.ZipArchiveMode]::Create), $true
    try {
        function Add-Entry([string]$Path, [byte[]]$Bytes) {
            $entry = $zip.CreateEntry($Path, [System.IO.Compression.CompressionLevel]::Optimal).Open()
            try { $entry.Write($Bytes, 0, $Bytes.Length) } finally { $entry.Dispose() }
        }

        Add-Entry 'RMSKIN.ini' $utf8.GetBytes($options)

        foreach ($file in $files) {
            if ($file -match $exclude) { continue }
            $bytes = [System.IO.File]::ReadAllBytes((Join-Path $root $file))

            if ($file -match $plugin) {
                $plugins += "$($Matches[1])bit/$($Matches[2])"
                Add-Entry "Plugins/$($plugins[-1])" $bytes
                continue
            }

            # The version in [Metadata] of the skins is only set in the package
            if ($file -like '*.ini') {
                $text = $utf8.GetString($bytes)
                $stamped = [regex]::Replace($text, '(?m)^Version=[^\r\n]*', "Version= $Version")
                if ($text -notmatch '(?m)^Version=') { throw "$file has no Version in [Metadata]." }
                $bytes = $utf8.GetBytes($stamped)
            }
            Add-Entry "Skins/$name/$file" $bytes
        }
    } finally { $zip.Dispose() }

    foreach ($needed in '32bit/FrostedGlass.dll', '64bit/FrostedGlass.dll') {
        if ($plugins -notcontains $needed) { throw "The plugin $needed is missing." }
    }

    # Footer: size of the zip (int64), flags (byte), "RMSKIN" with a zero at the end
    $size = $stream.Seek(0, 'End')
    $footer = [System.BitConverter]::GetBytes([long]$size) + [byte]0 + [System.Text.Encoding]::ASCII.GetBytes("RMSKIN`0")
    $stream.Write($footer, 0, $footer.Length)
} catch {
    $stream.Dispose()
    Remove-Item -LiteralPath $target -Force
    throw
} finally { $stream.Dispose() }

Write-Host "Built $target ($([math]::Round((Get-Item -LiteralPath $target).Length / 1MB, 1)) MB)"
