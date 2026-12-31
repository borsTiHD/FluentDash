<#
.SYNOPSIS
Runs the tests. The exit code is the number of failed groups, so 0 means that everything is fine.

.DESCRIPTION
Static   Files, includes, variables, links and encoding, without Rainmeter
Lua      Results of the scripts, in the Lua of Rainmeter
Load     Loads all skins twice with different styles, every error in the log of Rainmeter counts
Package  Builds the package

Lua and Load start a second, hidden Rainmeter with a copy of the skins. The one of the user keeps running.

.EXAMPLE
.\scripts\test.ps1

.EXAMPLE
.\scripts\test.ps1 Static, Lua
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet('Static', 'Lua', 'Load', 'Package')]
    [string[]]$Only = @('Static', 'Lua', 'Load', 'Package'),

    [string]$Rainmeter = (Join-Path $env:ProgramFiles 'Rainmeter\Rainmeter.exe')
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$tests = Join-Path $root 'tests'
$failed = 0

$groups = [ordered]@{
    Static  = {
        & (Join-Path $tests 'Static.ps1') -Root $root
    }
    Lua     = {
        $run = & (Join-Path $tests 'Rainmeter.ps1') -Root $root -Rainmeter $Rainmeter -Test (Join-Path $tests 'lua') -Timeout 30
        if (-not $run.Finished -or $run.Results -notcontains 'DONE') { 'The tests did not finish'; $run.Log -match '^ERRO' }
        $run.Results -like 'FAIL *' -replace '^FAIL '
        Write-Host "  $(@($run.Results -like 'ok *').Count) tests passed"
    }
    Load    = {
        $runs = [ordered]@{
            'Default styles' = @()
            'Other styles'   = 'BackgroundStyle=Gradient', 'BackgroundCorners=Square', 'BackgroundBorder=Left | Right', 'BackgroundLineColor=0,150,136',
                'GraphStyle=Bars', 'Font=Inter', 'FontShift=0', 'FontShiftCenter=0'
        }
        foreach ($name in $runs.Keys) {
            $settings = @('SkinUpdate=1000') + $runs[$name] + 'DetailsBackgroundStyle=None'
            $run = & (Join-Path $tests 'Rainmeter.ps1') -Root $root -Rainmeter $Rainmeter -Test (Join-Path $tests 'load') -Settings ($settings -join "`r`n")
            if (-not $run.Finished -or $run.Results -notcontains 'DONE') { "${name}: Rainmeter did not finish the test" }
            # When Rainmeter ends, skins cannot reach each other any more
            $closing = $false
            $log = @(foreach ($line in $run.Log) {
                if ($line -like '*TEST DONE*') { break }
                # A details window fades out before it tells its skin that it is closed, so one value can still be sent to it
                if ($line -like '*DETAILS CLOS*') { $closing = $line -like '*DETAILS CLOSING*' }
                if (-not ($closing -and $line -like '*\Details" is not active*')) { $line }
            })
            foreach ($skin in $run.Skins) {
                if (-not ($log -like "*FrostDash\${skin}: Refreshing skin*")) { "${name}: $skin was not loaded" }
            }
            $log -match '^(ERRO|WARN)' -replace ' \([\d:.]+\)' | Group-Object | ForEach-Object { "${name}: $($_.Name) ($($_.Count)x)" }
            Write-Host "  ${name}: $(@($run.Skins).Count) skins, $(@($run.Results -notlike 'DONE') -join ', ')"
        }
    }
    Package = {
        $temp = Join-Path ([System.IO.Path]::GetTempPath()) "FrostDash-$([guid]::NewGuid())"
        try { & (Join-Path $PSScriptRoot 'build.ps1') 0.0.0 -OutDir $temp 6> $null } catch { "The package cannot be built: $_" }
        finally { if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force } }
    }
}

if ($Only -contains 'Lua' -or $Only -contains 'Load') {
    if (-not (Test-Path -LiteralPath $Rainmeter)) { throw "Rainmeter was not found: $Rainmeter. Use -Rainmeter <path> or run only Static, Package." }
    if ((Get-Item -LiteralPath $Rainmeter).VersionInfo.FileMajorPart -lt 5) { throw 'The tests need Rainmeter 5.' }
}

foreach ($name in $groups.Keys) {
    if ($Only -notcontains $name) { continue }
    Write-Host $name -ForegroundColor Cyan
    try { $problems = @(& $groups[$name]) } catch { $problems = @("$_") }
    foreach ($problem in $problems) {
        Write-Host "  $problem" -ForegroundColor Red
        if ($env:GITHUB_ACTIONS) { Write-Host "::error title=$name::$problem" }
    }
    if ($problems) { $failed++ } else { Write-Host '  OK' -ForegroundColor Green }
}
exit $failed
