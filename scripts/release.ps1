<#
.SYNOPSIS
Starts a release: checks the repository, sets the tag v<version> and pushes it. GitHub builds the package and publishes the release.

.EXAMPLE
.\scripts\release.ps1 patch

.EXAMPLE
.\scripts\release.ps1 1.3.0-beta.1

.EXAMPLE
.\scripts\release.ps1 minor -DryRun
#>
[CmdletBinding()]
param(
    # major, minor, patch or a version such as 1.2.3 or 1.3.0-beta.1
    [Parameter(Mandatory, Position = 0)]
    [string]$Version,

    # Only run the checks, do not set a tag
    [switch]$DryRun,

    # Do not ask before the tag is pushed
    [switch]$Yes
)

$ErrorActionPreference = 'Stop'
$branch = 'main'
$semver = '^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(-[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?$'
$root = Split-Path -Parent $PSScriptRoot

function Stop-Release([string]$Message) {
    Write-Host "Release stopped: $Message" -ForegroundColor Red
    exit 1
}

# Runs git in the repository and stops the release with the message if it fails
function Invoke-Git([string[]]$Arguments, [string]$Message) {
    $output = & git -C $root @Arguments
    if ($LASTEXITCODE -ne 0) { Stop-Release $Message }
    $output
}

# -- State of the repository --

$current = Invoke-Git @('rev-parse', '--abbrev-ref', 'HEAD') 'This is not a git repository.'
if ($current -ne $branch) { Stop-Release "The branch is '$current', releases are made from '$branch'." }

$changes = Invoke-Git @('status', '--porcelain') 'git status failed.'
if ($changes) {
    $changes | ForEach-Object { Write-Host "  $_" }
    Stop-Release 'There are changes that are not committed.'
}

Invoke-Git @('fetch', '--quiet', '--tags', 'origin', $branch) 'origin could not be fetched.'
$ahead, $behind = (Invoke-Git @('rev-list', '--left-right', '--count', "HEAD...origin/$branch") 'The comparison with origin failed.') -split '\s+'
if ([int]$behind) { Stop-Release "'$branch' is $behind commit(s) behind origin, run git pull first." }
if ([int]$ahead) { Stop-Release "'$branch' has $ahead commit(s) that are not pushed." }

# -- Version --

# Pre-releases do not count: after 1.2.0 and 1.3.0-beta.1 a minor release is 1.3.0
$latest = Invoke-Git @('tag', '--list', 'v*') 'The tags could not be read.' |
    Where-Object { $_ -match '^v\d+\.\d+\.\d+$' } |
    ForEach-Object { [version]$_.Substring(1) } |
    Sort-Object | Select-Object -Last 1
$base = if ($latest) { $latest } else { [version]'0.0.0' }

$next = switch ($Version) {
    'major' { "$($base.Major + 1).0.0" }
    'minor' { "$($base.Major).$($base.Minor + 1).0" }
    'patch' { "$($base.Major).$($base.Minor).$($base.Build + 1)" }
    default { $Version -replace '^v', '' }
}
if ($next -notmatch $semver) { Stop-Release "'$Version' is not major, minor, patch or a version such as 1.2.3 or 1.3.0-beta.1." }
if ([version]($next -replace '-.*') -le $base) { Stop-Release "$next is not higher than the last release $base." }

# -- Tag --

$tag = "v$next"
if (Invoke-Git @('tag', '--list', $tag) 'The tags could not be read.') { Stop-Release "The tag $tag already exists." }
if (Invoke-Git @('ls-remote', '--tags', 'origin', "refs/tags/$tag") 'origin could not be reached.') {
    Stop-Release "The tag $tag already exists on origin."
}
Invoke-Git @('push', '--dry-run', '--quiet', 'origin', "HEAD:refs/tags/$tag") "The tag $tag cannot be pushed to origin."

# -- Package: the same build as on GitHub, so that errors show up before the tag exists --

$temp = Join-Path ([System.IO.Path]::GetTempPath()) "FrostDash-$([guid]::NewGuid())"
try { & (Join-Path $PSScriptRoot 'build.ps1') $next -OutDir $temp 6> $null }
catch { Stop-Release "The package cannot be built: $_" }
finally { if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force } }

# -- Release --

$last = if ($latest) { "v$latest" } else { 'none' }
$commit = Invoke-Git @('log', '-1', '--format=%h %s') 'The commit could not be read.'
Write-Host ''
Write-Host "Last release: $last"
Write-Host "New release:  $tag" -ForegroundColor Green
Write-Host "Commit:       $commit"
Write-Host ''

if ($DryRun) { Write-Host 'Dry run: all checks passed, no tag was set.'; exit 0 }
if (-not $Yes -and (Read-Host "Set and push the tag $tag? [y/N]") -notmatch '^(y|yes|j|ja)$') { Stop-Release 'Cancelled, no tag was set.' }

Invoke-Git @('tag', '--annotate', $tag, '--message', "FrostDash $next") "The tag $tag could not be set."
& git -C $root push --quiet origin "refs/tags/$tag"
if ($LASTEXITCODE -ne 0) {
    & git -C $root tag --delete $tag | Out-Null
    Stop-Release "The tag $tag could not be pushed, it was removed again."
}

$url = (Invoke-Git @('remote', 'get-url', 'origin') 'The address of origin could not be read.') -replace '\.git$', ''
Write-Host "Pushed $tag. GitHub now builds the release:" -ForegroundColor Green
Write-Host "  $url/actions"
Write-Host "  $url/releases/tag/$tag"
