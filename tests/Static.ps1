<#
.SYNOPSIS
Checks the files without starting Rainmeter. Returns one line per problem, nothing if everything is fine.

.DESCRIPTION
Encoding and line endings, sections and options that exist twice, missing includes and scripts, variables, styles and measures that
a skin or its includes do not have, variables nobody uses, numbered copies that differ, files no skin includes, metadata, private files in the repository, links in the documentation, syntax of the PowerShell scripts and icons.
#>
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Root)

$ErrorActionPreference = 'Stop'
$Root = (Resolve-Path -LiteralPath $Root).ProviderPath.TrimEnd('\')

# Only then Rainmeter treats these scripts as Unicode, see AGENTS.md
$unicodeScripts = 'NOTESdash/Notes.lua', 'WEATHERdash/Weather.lua', 'Settings/Settings.lua'
# Files that only exist on the PC of the user
$private = '^(NOTESdash/Notes\d*\.txt|UserSettings\.inc|CPUdash/Cores\.txt|@Resources/Fonts/SF-Pro.*)$'
# Variables that Rainmeter sets itself
$builtIn = 'CRLF', 'CURRENTCONFIG', 'CURRENTCONFIGHEIGHT', 'CURRENTCONFIGWIDTH', 'CURRENTCONFIGX', 'CURRENTCONFIGY', 'CURRENTFILE',
    'CURRENTPATH', 'CURRENTSECTION', 'CONFIGEDITOR', 'PROGRAMPATH', 'PROGRAMDRIVE', 'ROOTCONFIG', 'ROOTCONFIGPATH', 'SETTINGSPATH',
    'SKINSPATH', 'SCREENAREAHEIGHT', 'SCREENAREAWIDTH', 'SCREENAREAX', 'SCREENAREAY', 'WORKAREAHEIGHT', 'WORKAREAWIDTH', 'WORKAREAX', 'WORKAREAY'

# Numbered sections that differ from each other on purpose: file, name and option
$unequal = 'COOLINGdash/COOLINGdash.ini Area# Hidden', 'COOLINGdash/COOLINGdash.ini Area#RingBack Hidden', 'COOLINGdash/COOLINGdash.ini Area#Ring Hidden',
    'COOLINGdash/COOLINGdash.ini Area#Value Hidden', 'COOLINGdash/COOLINGdash.ini Area#Label Hidden', 'COOLINGdash/COOLINGdash.ini Area#Max Hidden',
    'NOTESdash/NOTESdash.ini measureNote# File', 'NOTESdash/NOTESdash.ini Note# Hidden'

$tracked = @(git -C $Root -c core.quotepath=off ls-files)
if ($LASTEXITCODE -ne 0 -or -not $tracked) { throw 'git ls-files failed.' }
# New files are checked before they are committed, too
$files = @($tracked) + @(git -C $Root -c core.quotepath=off ls-files --others --exclude-standard) |
    Where-Object { Test-Path -LiteralPath (Join-Path $Root $_) }

$tracked -match $private | ForEach-Object { "${_}: private file, must not be in the repository" }

# ---------------------------------------------------------------- Encoding

$utf8 = New-Object System.Text.UTF8Encoding $false, $true
$content = @{}
foreach ($file in $files) {
    if ($file -notmatch '\.(ini|inc|lua|ps1|md|yml|txt|svg)$') { continue }
    $bytes = [System.IO.File]::ReadAllBytes((Join-Path $Root $file))
    try { $text = $utf8.GetString($bytes) } catch { "${file}: is not UTF-8"; continue }
    $bom = $text.StartsWith([string][char]0xFEFF, [System.StringComparison]::Ordinal)
    $text = $text.TrimStart([char]0xFEFF)
    $content[$file] = $text
    if ($file -match '^(licenses|@Resources/FritzBox)/.*\.txt$') { continue }

    if ($bom -and $file -notin $unicodeScripts) { "${file}: has a BOM" }
    if (-not $bom -and $file -in $unicodeScripts) { "${file}: needs a BOM, otherwise umlauts get lost" }
    if ($text -match '(?<!\r)\n') { "${file}: has lines that end with LF instead of CRLF" }
    if ($file -like '*.lua' -and -not $bom) {
        $number = 0
        foreach ($line in $text -split '\r?\n') {
            $number++
            if ($line -match '[^\x00-\x7F]') { "${file}:${number}: only ASCII is allowed in this script, write for example \176" }
        }
    }
}

# ---------------------------------------------------------------- Skins

function Get-FullName([string]$Path) { [System.IO.Path]::GetFullPath($Path) }

# Files an include or a script can mean. A variable in the path stands for any name.
function Find-Target([string]$Value, [string]$File) {
    $folder = Split-Path -Parent (Join-Path $Root $File)
    $path = $Value.Trim('"', ' ') -replace '/', '\'
    $path = $path -replace '^#@#', "$Root\@Resources\" -replace '^#ROOTCONFIGPATH#', "$Root\" -replace '^#CURRENTPATH#', "$folder\"
    if (-not [System.IO.Path]::IsPathRooted($path)) { $path = Join-Path $folder $path }
    $path -replace '#[^#\\]+#', '*'
}

$defined = @{}
foreach ($name in $builtIn) { $defined[$name] = $true }

# Core1 to Core32 and other copies have to be the same except for their number. Most of them decide what is right, so three are needed.
function Test-Copies([string]$File, $Sections) {
    $groups = @{}
    foreach ($name in $Sections.Keys) {
        if ($name -notmatch '^(\D*)(\d+)(.*)$') { continue }
        $group, $number = "$($Matches[1])#$($Matches[3])", [int]$Matches[2]
        if (-not $groups[$group]) { $groups[$group] = @{} }
        $groups[$group][$number] = $Sections[$name]
    }
    foreach ($group in $groups.Keys) {
        $copies = $groups[$group]
        if ($copies.Count -lt 3) { continue }
        $highest = ($copies.Keys | Measure-Object -Maximum).Maximum
        foreach ($number in 1..$highest) { if (-not $copies.ContainsKey($number)) { "${File}: [$($group -replace '#', $number)] is missing" } }
        foreach ($key in $copies.Values | ForEach-Object { $_.Keys } | Sort-Object -Unique) {
            if ("$File $group $key" -in $unequal) { continue }
            # Value with <n> instead of the number -> how many copies have it. The places are different in every copy.
            $values, $count = @{}, @{}
            foreach ($number in $copies.Keys) {
                $value = if (-not $copies[$number].ContainsKey($key)) { '(not set)' } elseif ($key -in 'X', 'Y') { '(set)' } else { $copies[$number][$key] }
                $values[$number] = $value
                $count[($value -replace "(?<!\d)$number(?!\d)", '<n>')] += 1
            }
            $usual = $count.Keys | Sort-Object { $count[$_] } -Descending | Select-Object -First 1
            if ($count[$usual] * 2 -le $copies.Count) { continue }
            foreach ($number in $copies.Keys) {
                if ($values[$number] -cne $usual.Replace('<n>', $number) -and ($values[$number] -replace "(?<!\d)$number(?!\d)", '<n>') -cne $usual) {
                    "${File}: $key of [$($group -replace '#', $number)] is $($values[$number]), the other copies have $usual"
                }
            }
        }
    }
}

# File -> its sections, variables, includes and everything it refers to as @(name, place)
$skins = @{}

foreach ($file in $files) {
    if (-not $content.ContainsKey($file)) { continue }
    foreach ($match in [regex]::Matches($content[$file], '!SetVariable(?:Group)?[\s"'',]+([\w-]+)')) { $defined[$match.Groups[1].Value] = $true }
    if ($file -notmatch '^(?!tests/).*\.(ini|inc)$') { continue }

    $skin = @{ Sections = @{}; Variables = @{}; Includes = @(); Used = @(); References = @() }
    $skins[(Get-FullName (Join-Path $Root $file))] = $skin
    $section, $number, $options, $all = '', 0, @{}, @{}
    foreach ($line in $content[$file] -split '\r?\n') {
        $number++
        $line = $line.Trim()
        if (-not $line -or $line[0] -eq ';') { continue }
        $here = "${file}:${number}"
        foreach ($match in [regex]::Matches($line, '#([A-Za-z][\w-]*)#')) { $skin.Used += , @($match.Groups[1].Value, $here) }

        if ($line -match '^\[([^\[\]]+)\]$') {
            $section, $options = $Matches[1], @{}
            if ($skin.Sections[$section]) { "${here}: the section [$section] exists twice" }
            $skin.Sections[$section] = $true
            $all[$section] = $options
            continue
        }
        $key, $value = $line -split '=', 2
        if ($null -eq $value) { "${here}: neither a section nor an option"; continue }
        $key, $value = $key.Trim(), $value.Trim()
        if ($options.ContainsKey($key)) { "${here}: $key exists twice in [$section]" }
        $options[$key] = $value
        if ($section -eq 'Variables') { $skin.Variables[$key] = $true }

        if ($key -like '@include*' -or $key -eq 'ScriptFile') {
            if ($value -like '*UserSettings.inc') { continue }
            foreach ($target in Find-Target $value $file) {
                if (-not (Test-Path -Path $target)) { "${here}: $value does not exist" }
                elseif ($key -ne 'ScriptFile') { $skin.Includes += @(Resolve-Path -Path $target | ForEach-Object { Get-FullName $_.ProviderPath }) }
            }
        } elseif ($key -in 'MeterStyle', '@Inherit', 'Graph') {
            # The previews in the settings window have made-up values instead of measures
            if ($key -eq 'Graph' -and $file -like 'Settings/*') { continue }
            foreach ($name in $value -split '\|') { $skin.References += , @($name.Trim(), $here) }
        } elseif ($key -eq 'Colors') {
            # Meter, option, measure and three variables, see Colors.lua
            foreach ($entry in $value -split '\|') {
                $words = @($entry.Trim() -split '\s+')
                if ($words.Count -ne 6) { "${here}: $($entry.Trim()) needs six words"; continue }
                $skin.References += , @($words[0], $here), @($words[2], $here)
                foreach ($name in $words[3..5]) { $skin.Used += , @($name, $here) }
            }
        } elseif ($key -match '^(MeasureName\d*|Container)$') { $skin.References += , @($value, $here) }

        if ($key -eq 'AntiAlias' -and $value -eq '1' -and $options['Meter'] -in 'Bar', 'Image') { "${here}: no AntiAlias for $($options['Meter']) meters, it makes them blurry" }
        if ($key -eq 'TransformationMatrix' -and $value -match '\(([\d.]+) \* #FontShift' -and $options['FontSize'] -and $options['FontSize'] -ne $Matches[1]) {
            "${here}: the text is moved for size $($Matches[1]), but FontSize is $($options['FontSize'])"
        }
    }

    Test-Copies $file $all

    if ($file -like '*.ini') {
        foreach ($pattern in '(?m)^Name=\s*FrostDash\b', '(?m)^Version=', '(?m)^License=', '(?m)^Information=.*maze404') {
            if ($content[$file] -notmatch $pattern) { "${file}: [Metadata] is incomplete, nothing matches $pattern" }
        }
    }
}

# Every skin on its own together with its includes, so nothing is missing because only another skin has it
$included = @{}
$problems = foreach ($path in @($skins.Keys -like '*.ini')) {
    $parts, $next = @{}, @($path)
    while ($next) {
        $next = @(foreach ($part in $next) {
            if ($parts[$part] -or -not $skins[$part]) { continue }
            $parts[$part] = $skins[$part]
            $skins[$part].Includes
        })
    }
    $sections, $variables = @{}, @{}
    $label = $path.Substring($Root.Length + 1)
    foreach ($part in $parts.Keys) {
        $included[$part] = $true
        foreach ($name in $parts[$part].Sections.Keys) {
            # Rainmeter would mix them
            if ($sections[$name] -and $name -like 'style*') { "${label}: the style [$name] exists in two of its files" }
            $sections[$name] = $true
        }
        foreach ($name in $parts[$part].Variables.Keys) { $variables[$name] = $true }
    }
    foreach ($part in $parts.Values) {
        foreach ($entry in $part.Used) {
            if (-not $defined[$entry[0]] -and -not $variables[$entry[0]]) { "$($entry[1]): the variable #$($entry[0])# is not set in $label" }
        }
        foreach ($entry in $part.References) {
            if ($entry[0] -notmatch '[#\[]' -and -not $sections[$entry[0]]) { "$($entry[1]): there is no section [$($entry[0])] in $label" }
        }
    }
}
$problems | Sort-Object -Unique
foreach ($path in $skins.Keys) { if (-not $included[$path]) { "$($path.Substring($Root.Length + 1)): no skin includes this file" } }

# Variables.inc only has what a skin or a script uses
$used = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
foreach ($file in $files -match '^(?!tests/|scripts/).*\.(ini|inc|lua)$') {
    foreach ($line in $content[$file] -split '\r?\n') {
        if ($line -match '^\s*(;|--)') { continue }
        if ($file -eq 'Variables.inc') { $line = $line -replace '^[^=]*=', '' }
        foreach ($match in [regex]::Matches($line, '[\w-]+')) { [void]$used.Add($match.Value) }
    }
}
foreach ($name in $skins[(Get-FullName "$Root\Variables.inc")].Variables.Keys) {
    # The scripts put the names of the limits together, e.g. 'Coolant' .. 'TempRedStarts'
    $short = $name -creplace '^[A-Z]\w*?(?=Temp(Yellow|Red)Starts$)', ''
    if ($name -notlike '@*' -and -not $used.Contains($name) -and -not $used.Contains($short)) { "Variables.inc: nothing uses the variable $name" }
}

# ---------------------------------------------------------------- Documentation

# The anchor GitHub makes of a heading
function Get-Anchor([string]$Heading) {
    $text = $Heading -replace '!?\[([^\]]*)\]\([^)]*\)', '$1' -replace '[`*]', ''
    ($text.Trim().ToLowerInvariant() -replace '[^\p{L}\p{N}\s_-]', '') -replace '\s', '-'
}

foreach ($file in $files -like '*.md') {
    $text = [regex]::Replace($content[$file], '(?s)```.*?```', '')
    $targets = [regex]::Matches($text, '\]\(([^)\s]+)\)|(?:src|href)="([^"]+)"') | ForEach-Object { $_.Groups[1].Value + $_.Groups[2].Value }
    foreach ($target in $targets) {
        if ($target -match '^[a-z]+:') { continue }
        $path, $anchor = $target -split '#', 2
        $full = if ($path) { Get-FullName (Join-Path (Split-Path -Parent (Join-Path $Root $file)) ([uri]::UnescapeDataString($path))) } else { Join-Path $Root $file }
        if (-not (Test-Path -LiteralPath $full)) { "${file}: the link $target leads nowhere"; continue }
        if ($anchor -and $full -like '*.md') {
            $page = [regex]::Replace([System.IO.File]::ReadAllText($full), '(?s)```.*?```', '')
            $anchors = [regex]::Matches($page, '(?m)^#+ (.+?)\s*$') | ForEach-Object { Get-Anchor $_.Groups[1].Value }
            if ($anchor -notin $anchors) { "${file}: there is no heading for $target" }
        }
    }
}

# ---------------------------------------------------------------- Scripts and icons

foreach ($file in $files -like '*.ps1') {
    $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile((Join-Path $Root $file), [ref]$null, [ref]$errors)
    foreach ($problem in $errors) { "${file}:$($problem.Extent.StartLineNumber): $($problem.Message)" }
}
foreach ($file in $files -like '*.svg') {
    try { [void][xml]$content[$file] } catch { "${file}: is not valid XML" }
}
