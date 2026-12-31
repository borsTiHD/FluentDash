<#
.SYNOPSIS
Shows which options of the skins have changed compared to a commit, no matter in which file they are. Nothing if all are the same.

.DESCRIPTION
For changes that should not be visible, e.g. moving options into a style or an include. All skins are read like Rainmeter does it:
with their includes, @Inherit, the styles of the meters and the values of the variables. Names of styles, comments and the place of
an option in the files do not count. The order of the measures and of the meters does, it decides what is updated and drawn first.

Only the .ini and .inc files are compared, not the scripts. UserSettings.inc is left out. The exit code is the number of skins
that differ.

.EXAMPLE
.\scripts\compare.ps1

Compares the working copy with the branch main.

.EXAMPLE
.\scripts\compare.ps1 HEAD GPUdash

Compares it with the last commit, only skins with GPUdash in their path.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)][string]$Ref = 'main',
    [Parameter(Position = 1)][string]$Skin = ''
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

# Replaces #Name# with its value, also in the value itself. Unknown ones stay, Rainmeter or a script sets them.
function Expand-Text([string]$Text, $Variables) {
    for ($i = 0; $i -lt 8 -and $Text.Contains('#'); $i++) {
        $before = $Text
        foreach ($match in [regex]::Matches($before, '#([^#\s\[\]]+)#')) {
            $name = $match.Groups[1].Value
            if ($Variables.Contains($name)) { $Text = $Text.Replace($match.Value, $Variables[$name]) }
        }
        if ($Text -eq $before) { break }
    }
    $Text
}

# Adds a file and its includes to $State: Sections (name -> options), Order (names) and Variables. The last value of an option wins.
# New sections of an include come right after the section with the @Include.
function Read-File([string]$Base, [string]$File, $State) {
    $lines = [System.IO.File]::ReadAllLines($File)
    foreach ($line in $lines) {
        if ($line -match '^\s*\[([^\[\]]+)\]\s*$' -and -not $State.Sections.Contains($Matches[1])) {
            $State.Sections[$Matches[1]] = [ordered]@{}
            $State.Order.Insert($State.Position, $Matches[1])
            $State.Position++
        }
    }
    $section = $null
    foreach ($line in $lines) {
        $line = $line.Trim()
        if (-not $line -or $line[0] -eq ';') { continue }
        if ($line -match '^\[([^\[\]]+)\]$') { $section = $Matches[1]; continue }
        $key, $value = $line -split '=', 2
        if ($null -eq $value -or -not $section) { continue }
        $key, $value = $key.Trim(), $value.Trim()
        if ($key -like '@include*') {
            if ($value -like '*UserSettings.inc') { continue }
            $path = (Expand-Text $value $State.Variables) -replace '/', '\'
            $path = $path -replace '^#@#', "$Base\@Resources\" -replace '^#ROOTCONFIGPATH#', "$Base\" -replace '^#CURRENTPATH#', "$($State.Folder)\"
            if (-not [System.IO.Path]::IsPathRooted($path)) { $path = Join-Path (Split-Path -Parent $File) $path }
            if (-not (Test-Path -LiteralPath $path)) { throw "$File includes $value, which does not exist." }
            $State.Position = $State.Order.IndexOf($section) + 1
            Read-File $Base ([System.IO.Path]::GetFullPath($path)) $State
        } elseif ($section -eq 'Variables') { $State.Variables[$key] = Expand-Text $value $State.Variables } # at once, like Rainmeter
        else { $State.Sections[$section][$key] = $value }
    }
}

# Options of a section with everything it gets from other sections. A meter with @Inherit ignores its MeterStyle.
function Get-Options([string]$Name, $State) {
    $own = $State.Sections[$Name]
    $result = @{}
    $from = if ($own.Contains('@Inherit')) { $own['@Inherit'] } else { $own['MeterStyle'] }
    foreach ($other in "$from" -split '\|') {
        $other = $other.Trim()
        if (-not $other -or -not $State.Sections.Contains($other)) { continue }
        $options = if ($own.Contains('@Inherit')) { Get-Options $other $State } else { $State.Sections[$other] }
        foreach ($key in $options.Keys) { $result[$key] = $options[$key] }
    }
    foreach ($key in $own.Keys) { $result[$key] = $own[$key] }
    $result.Remove('@Inherit')
    $result.Remove('MeterStyle')
    $result
}

# Name -> options of all meters and measures and of [Rainmeter], and the names of the meters and measures in their order
function Read-Skin([string]$Base, [string]$File) {
    $compare = [System.StringComparer]::OrdinalIgnoreCase
    $state = @{
        Sections  = New-Object System.Collections.Specialized.OrderedDictionary $compare
        Variables = New-Object System.Collections.Specialized.OrderedDictionary $compare
        Order     = New-Object System.Collections.ArrayList
        Position  = 0
        Folder    = Split-Path -Parent "$Base\$File"
    }
    Read-File $Base "$Base\$File" $state
    $result = @{ Options = @{}; Meter = @(); Measure = @() }
    foreach ($name in $state.Order) {
        $own = $state.Sections[$name]
        $kind = if ($own.Contains('Meter')) { 'Meter' } elseif ($own.Contains('Measure')) { 'Measure' } elseif ($name -ne 'Rainmeter') { continue }
        if ($kind) { $result[$kind] += $name }
        $options = Get-Options $name $state
        foreach ($key in @($options.Keys)) { $options[$key] = Expand-Text $options[$key] $state.Variables }
        $result.Options[$name] = $options
    }
    $result
}

function Get-Skins([string]$Base) {
    Get-ChildItem -LiteralPath $Base -Recurse -Filter '*.ini' | ForEach-Object { $_.FullName.Substring($Base.Length + 1) } |
        Where-Object { $_ -notmatch '^(tests|dist|plans)\\' -and $_ -like "*$Skin*" } | Sort-Object
}

function Compare-Skin($Old, $New) {
    foreach ($name in $Old.Options.Keys | Sort-Object) { if (-not $New.Options.ContainsKey($name)) { "- [$name]" } }
    foreach ($name in $New.Options.Keys | Sort-Object) {
        $before, $after = $Old.Options[$name], $New.Options[$name]
        if (-not $before) { "+ [$name]"; continue }
        foreach ($key in @($before.Keys) + @($after.Keys) | Sort-Object -Unique) {
            if ($before[$key] -cne $after[$key]) {
                $from, $to = foreach ($value in $before, $after) { if ($value.ContainsKey($key)) { "'$($value[$key])'" } else { 'not set' } }
                "  [$name] ${key}: $from -> $to"
            }
        }
    }
    foreach ($kind in 'Measure', 'Meter') {
        $before = @($Old[$kind] | Where-Object { $New[$kind] -contains $_ })
        $after = @($New[$kind] | Where-Object { $Old[$kind] -contains $_ })
        for ($i = 0; $i -lt $before.Count; $i++) {
            if ($before[$i] -ne $after[$i]) { "  Order of the $($kind.ToLower())s: [$($after[$i])] instead of [$($before[$i])]"; break }
        }
    }
}

$temp = Join-Path ([System.IO.Path]::GetTempPath()) "FrostDash-$([guid]::NewGuid())"
$different = 0
try {
    [void](New-Item -ItemType Directory -Path $temp)
    git -C $root archive --format=zip -o "$temp\old.zip" $Ref
    if ($LASTEXITCODE -ne 0) { throw "git does not know $Ref." }
    Expand-Archive -LiteralPath "$temp\old.zip" -DestinationPath "$temp\old"

    $before, $after = @(Get-Skins "$temp\old"), @(Get-Skins $root)
    if (-not $before -and -not $after) { throw "There is no skin with $Skin in its path." }
    foreach ($file in $before + $after | Sort-Object -Unique) {
        $changes = @(
            if ($after -notcontains $file) { '- the skin was removed' }
            elseif ($before -notcontains $file) { '+ the skin is new' }
            else { Compare-Skin (Read-Skin "$temp\old" $file) (Read-Skin $root $file) }
        )
        if (-not $changes) { continue }
        $different++
        Write-Host "$file ($($changes.Count))" -ForegroundColor Cyan
        $changes
    }
    Write-Host "$different of $(@($before + $after | Sort-Object -Unique).Count) skins differ from $Ref"
} finally { if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force } }
exit $different
