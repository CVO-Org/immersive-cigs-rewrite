<#
.SYNOPSIS
    Runs the autotest mission unattended and reports the result from the RPT.

.DESCRIPTION
    Starts `hemtt launch <profiles> autotest`. The autotest mission (.hemtt\missions\autotest.VR) starts its preview by
    itself, runs every suite, and the game quits by itself afterwards - no input needed.
    This script waits for the game to quit (or closes it after -TimeoutMinutes), then reads this run's RPT:
      - the test lines ("[ T1.02    ] ...", "[ AUTOTEST ] ..."; without -Full only the lines of tests that did not pass),
      - script errors ("Error in expression"),
      - warning popups ("Warning Message: ..."), e.g. a "No entry" for a missing config class: the popup holds the game
        until someone clicks it, so the tests after it run against a game that stands still,
      - "Updating base class" lines from this mod's addons (a class declared with a wrong parent).
    Exit code 0 when the DONE line reports 0 failed tests and nothing above was found, else 1.

    -Suite runs only the named suites (the classes in the mission's description.ext >> CfgFunctions >> autotest_suite):
    the script writes them to the mission's suites.txt, which init.sqf reads, and deletes the file after the run.
    Test ids stay the same as in a full run. The verdict of such a run says PARTIAL and names the suites - run all
    suites (no -Suite) before a PR.

    Several profiles load together in one game (hemtt launch merges them, left to right). The mission profile goes
    last, so its mission wins.

    One game at a time - on a PC shared with other sessions, worktrees or a local LLM, the script
      - refuses to start while Arma runs or a local Ollama model is loaded (it holds the VRAM the game needs, and the
        run crawls into its timeout). -WaitMinutes waits for both to clear instead, with a random delay and a second
        check, so several waiting runs don't start in the same second. -NoGpuCheck skips the Ollama check;
      - with -Quick, builds anyway when the file-patching junction (<Arma 3>\<mainprefix>\<prefix>) points at another
        checkout: hemtt launch -Q doesn't reset it, and the game would run that checkout's scripts;
      - reads the RPT of the game it waited on (matched by its start time), and warns when another game wrote an RPT
        during the run - its result may then belong to the other game.

.EXAMPLE
    .\tools\autotest.ps1
    .\tools\autotest.ps1 default -Full
    .\tools\autotest.ps1 default -Suite queue,settings
    .\tools\autotest.ps1 rhs -Mission autotest_altis
    .\tools\autotest.ps1 -Quick -Grep '[mymod][debug]'
    .\tools\autotest.ps1 -Rpt last
    .\tools\autotest.ps1 default -Suite queue -WaitMinutes 120
#>
param(
    # hemtt launch profiles (the modset). Default: the default profile.
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]] $Profiles = @('default'),
    # The launch profile that switches to the autotest mission, chained last.
    [string] $Mission = 'autotest',
    # Run only these suites (comma-separated), e.g. -Suite queue,settings. Default: all of them.
    [string[]] $Suite = @(),
    # Close the game after it has run this many minutes (the build before it doesn't count).
    [int] $TimeoutMinutes = 15,
    # Print every test line, not only the lines of tests that did not pass.
    [switch] $Full,
    # Extra RPT prefixes to print in full (e.g. '[mymod][debug]').
    [string[]] $Grep = @(),
    # Skip the build, launch the last built version (hemtt launch -Q).
    [switch] $Quick,
    # Don't launch: read this RPT file again ('last' = the newest RPT).
    [string] $Rpt = '',
    # Wait up to this many minutes for a running Arma or a loaded Ollama model to go away. 0: refuse to start.
    [int] $WaitMinutes = 0,
    # Don't check for a loaded Ollama model (when the GPU has room for both).
    [switch] $NoGpuCheck
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$rptDir = Join-Path $env:LOCALAPPDATA 'Arma 3'
$projectToml = Join-Path $root '.hemtt\project.toml'
$prefix = (Select-String -Path $projectToml -Pattern '^prefix\s*=\s*"([^"]+)"').Matches[0].Groups[1].Value
$mainprefixMatch = Select-String -Path $projectToml -Pattern '^mainprefix\s*=\s*"([^"]+)"'
$mainprefix = if ($mainprefixMatch) { $mainprefixMatch.Matches[0].Groups[1].Value } else { '' }

# Why the game can't start now: a game already runs, or a local model holds the GPU. '' when free.
function Get-BusyReason {
    $game = Get-Process arma3_x64 -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($game) { return "Arma 3 is running (pid $($game.Id)) - your own game: close it; another run: wait for it" }
    if (-not $NoGpuCheck -and (Get-Command ollama -ErrorAction SilentlyContinue)) {
        # 'ollama ps': a header line, then one line per loaded model. A stopped Ollama server writes to stderr only.
        $ErrorActionPreference = 'Continue'
        $out = try { @(& ollama ps 2>$null) } catch { @() }
        $models = @($out | Select-Object -Skip 1 | Where-Object { "$_".Trim() } | ForEach-Object { ("$_".Trim() -split '\s+')[0] })
        if ($models) { return "a local Ollama model is loaded ($($models -join ', ')) and holds the GPU" }
    }
    ''
}

if ($Rpt) {
    $rptFile = if ($Rpt -eq 'last') { Get-ChildItem $rptDir -Filter 'arma3_x64_*.rpt' | Sort-Object LastWriteTime | Select-Object -Last 1 } else { Get-Item $Rpt }
} else {
    $busy = Get-BusyReason
    if ($busy) {
        if ($WaitMinutes -le 0) { throw "Not starting: $busy. Pass -WaitMinutes <n> to wait for it." }
        $deadline = (Get-Date).AddMinutes($WaitMinutes)
        Write-Host "Waiting up to $WaitMinutes min: $busy"
        while ($true) {
            if (-not $busy) {
                # free: wait a random moment and check again - other runs waiting for the same moment would start too
                Start-Sleep -Seconds (Get-Random -Minimum 5 -Maximum 45)
                $busy = Get-BusyReason
                if (-not $busy) { break }
            }
            if ((Get-Date) -gt $deadline) { throw "Gave up after $WaitMinutes min: $busy" }
            Start-Sleep -Seconds 30
            $busy = Get-BusyReason
        }
        Write-Host 'Free - starting'
    }

    # -Quick keeps the file-patching junction as it is. If another checkout (a worktree) launched last, the game would
    # load this checkout's PBOs but that checkout's scripts: build instead, which points the junction here.
    if ($Quick -and $mainprefix) {
        $armaDir = (Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\bohemia interactive\arma 3' -ErrorAction SilentlyContinue).main
        if ($armaDir) {
            $link = Get-Item (Join-Path $armaDir "$mainprefix\$prefix") -ErrorAction SilentlyContinue
            $target = if ($link -and $link.Target) { "$(@($link.Target)[0])".TrimEnd('\') } else { '' }
            $want = (Join-Path $root '.hemttout\dev').TrimEnd('\')
            if ($target -ne $want) {
                $was = if ($target) { $target } else { 'nothing' }
                Write-Warning "The file-patching junction $mainprefix\$prefix points at $was, not this checkout - building instead of -Quick"
                $Quick = $false
            }
        }
    }

    # The mission folder: the 'mission = "..."' of the -Mission profile in launch.toml
    $missionName = 'autotest.VR'
    $inProfile = $false
    foreach ($l in Get-Content (Join-Path $root '.hemtt\launch.toml')) {
        if ($l -match '^\s*\[([^\]]+)\]') { $inProfile = $Matches[1].Trim() -eq $Mission }
        elseif ($inProfile -and $l -match '^\s*mission\s*=\s*"([^"]+)"') { $missionName = $Matches[1] }
    }
    $missionDir = Join-Path $root ".hemtt\missions\$missionName"
    $suiteFile = Join-Path $missionDir 'suites.txt'

    # -Suite: check the names against the suites in description.ext (the classes inside 'class autotest_suite')
    $Suite = @($Suite | ForEach-Object { $_ -split '[,\s]+' } | Where-Object { $_ })
    if ($Suite) {
        $ext = (Get-Content (Join-Path $missionDir 'description.ext')) -replace '//.*$', '' -join "`n"
        $at = $ext.IndexOf('class autotest_suite')
        if ($at -lt 0) { throw "No 'class autotest_suite' in $missionDir\description.ext" }
        # every 'class name {};' after it - the suite functions; the classes that hold them (class suites { file = ...) have a body
        $known = @([regex]::Matches($ext.Substring($at), 'class\s+(\w+)\s*\{\s*\}\s*;') | ForEach-Object { $_.Groups[1].Value })
        $Suite = @(foreach ($s in $Suite) {
            $match = $known | Where-Object { $_ -eq $s } | Select-Object -First 1
            if (-not $match) { throw "No suite '$s' - the suites are: $($known -join ', ')" }
            $match
        })
    }
    # always written or deleted, so a run without -Suite never stays filtered by an old file. No BOM: loadFile would read it.
    if ($Suite) { [System.IO.File]::WriteAllText($suiteFile, ($Suite -join ',')); Write-Host "Only the suites: $($Suite -join ', ')" }
    elseif (Test-Path $suiteFile) { Remove-Item $suiteFile }

    try {
        $start = Get-Date
        $launchArgs = @('launch') + $Profiles + @($Mission)
        if ($Quick) { $launchArgs += '-Q' }
        Write-Host "hemtt $($launchArgs -join ' ')"
        Push-Location $root
        # 'Continue' here: the game writes to stderr through hemtt, and when this script's output is redirected (*> file),
        # Windows PowerShell turns each stderr line into an error record that 'Stop' would make fatal
        $ErrorActionPreference = 'Continue'
        try { & hemtt @launchArgs; if ($LASTEXITCODE -ne 0) { throw "hemtt launch failed ($LASTEXITCODE)" } }
        finally { Pop-Location; $ErrorActionPreference = 'Stop' }

        # Wait for the game to start, then to quit. The timeout counts from the game's start.
        # hemtt launch may return before the game is up, or only after it has quit: then a new RPT says it did run.
        $ranAlready = { Get-ChildItem $rptDir -Filter 'arma3_x64_*.rpt' | Where-Object LastWriteTime -gt $start | Select-Object -First 1 }
        $findGame = {
            $games = @(Get-Process arma3_x64 -ErrorAction SilentlyContinue)
            if ($games.Count -gt 1) { Write-Warning "$($games.Count) Arma games are running - another session started one; the result may be mixed up" }
            $games | Sort-Object StartTime | Select-Object -Last 1
        }
        $arma = & $findGame
        $armaStart = $null
        if (-not $arma -and (& $ranAlready)) {
            Write-Host 'The game has already quit'
        } else {
            $startWait = Get-Date
            while (-not $arma -and (Get-Date) -lt $startWait.AddMinutes(3)) { Start-Sleep 2; $arma = & $findGame }
            if (-not $arma) { throw 'Arma 3 did not start.' }
            $armaStart = $arma.StartTime
            Write-Host "Game running (pid $($arma.Id)), waiting for it to quit (timeout $TimeoutMinutes min)"
            if (-not $arma.WaitForExit($TimeoutMinutes * 60 * 1000)) { Write-Warning 'Timeout - closing the game'; Stop-Process -Id $arma.Id -Force }
        }
    } finally {
        # also after Ctrl+C or a failed launch: the next run, or a manual 'hemtt launch ... autotest', runs every suite
        if (Test-Path $suiteFile) { Remove-Item $suiteFile }
    }

    # The RPT of this run: the game creates it the moment it starts, so match it to the start time of the game we
    # waited on. Without that (the game had quit before we saw it), the newest one.
    $newRpts = @(Get-ChildItem $rptDir -Filter 'arma3_x64_*.rpt' | Where-Object LastWriteTime -gt $start)
    $rptFile = $null
    if ($armaStart) {
        $rptFile = $newRpts | Where-Object { [Math]::Abs(($_.CreationTime - $armaStart).TotalSeconds) -lt 15 } | Sort-Object CreationTime | Select-Object -First 1
    }
    if (-not $rptFile) { $rptFile = $newRpts | Sort-Object LastWriteTime | Select-Object -Last 1 }
    if (-not $rptFile) { throw "No RPT newer than $start in $rptDir" }
    if ($newRpts.Count -gt 1) {
        Write-Warning "$($newRpts.Count) RPTs were written during this run - another game ran at the same time. Reading $($rptFile.Name); run again alone if the result looks wrong."
    }
}

$lines = Get-Content $rptFile.FullName
Write-Host "RPT: $($rptFile.FullName)`n"

$problems = 0

# Walk the RPT in order: the test lines ("[ T1.02    ] ...", "[ AUTOTEST ] ..."; the RPT's timestamp cut off), the
# script errors - SQF logs most errors and carries on, so a test with an error may still report PASSED - and the
# warning popups. Each error and warning is put on the test that was running when it was logged.
$headPattern = '\[ (T\d+\.\d+|AUTOTEST) *\] '
$test = [System.Collections.Generic.List[string]]::new()
$errors = [System.Collections.Generic.List[string]]::new()
$errorIds = @{}
# one popup writes several lines ("No entry ...", "Error: creating weapon ..."): each text once, with where and how often
$warnings = [ordered]@{}
$warnIds = @{}
$current = $null
for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = $lines[$i]
    if ($line -match $headPattern) {
        $text = $line.Substring($line.IndexOf($Matches[0]))
        $test.Add($text)
        if ($text -match '^\[ (T\d+\.\d+) *\] \[ BEGIN') { $current = $Matches[1] }
        elseif ($text -match '^\[ (T\d+\.\d+) *\] \[ END') { $current = $null }
    } elseif ($line -match 'Error in expression') {
        $where = if ($current) { $current } else { 'outside a test' }
        if ($current) {
            $errorIds[$current] = $true
            $test.Add(('[ {0,-8} ]     ERROR script error, see "Script errors" below' -f $current))
        }
        $errors.Add("in ${where}:`n" + ($lines[$i..([Math]::Min($i + 6, $lines.Count - 1))] -join "`n") + "`n")
    } elseif ($line -match 'Warning Message: (.*)$') {
        $where = if ($current) { $current } else { 'outside a test' }
        if ($current) {
            $errorIds[$current] = $true
            if (-not $warnIds.ContainsKey($current)) {
                $warnIds[$current] = $true
                $test.Add(('[ {0,-8} ]     ERROR warning popup, see "Warning messages" below' -f $current))
            }
        }
        $key = "in ${where}: $($Matches[1])"
        $warnings[$key] = 1 + [int]$warnings[$key]
    }
}
$problems += $errors.Count + $warnings.Count

# Passed: the END line says PASSED and no script error or warning popup was logged during the test
$endPassed = @($test | ForEach-Object { if ($_ -match '^\[ (T\d+\.\d+) *\] \[ END *\] Result: PASSED') { $Matches[1] } })
$passedIds = @($endPassed | Where-Object { -not $errorIds.ContainsKey($_) })
$erroredPassed = $endPassed.Count - $passedIds.Count

# Without -Full: the AUTOTEST lines, and every line of a test that did not pass (or never reached its END line)
$shown = if ($Full) { $test } else {
    $test | Where-Object { $_ -notmatch '^\[ (T\d+\.\d+) *\] ' -or $passedIds -notcontains $Matches[1] }
}
$shown

foreach ($p in $Grep) {
    Write-Host "`n$p"
    $lines | Where-Object { $_.Contains($p) } | ForEach-Object { $_.Substring($_.IndexOf($p) + $p.Length).TrimStart() }
}

# Wrong parents: the engine rebases a class declared with another parent than it had.
# Only lines whose rebasing config ("by '<path>'") is in this mod's addons, e.g. by 'z\mymod\addons\main\config.bin/...'
# - the bare prefix would also match other text in the line (prefix "ron" is in "wrong", which every such line has).
$ownAddon = "by '(?:[^']*\\)?$([regex]::Escape($prefix))\\addons\\"
$rebased = @($lines | Where-Object { $_ -match 'Updating base class' -and $_ -match $ownAddon })
if ($rebased) { $problems += $rebased.Count; Write-Host "`nUpdating base class (wrong parent in a $prefix addon):"; $rebased }

# Script errors, with the lines after them
if ($errors.Count) { Write-Host "`nScript errors:"; $errors }

# Warning popups, each text once
if ($warnings.Count) {
    Write-Host "`nWarning messages (popups that hold the game until clicked):"
    foreach ($w in $warnings.Keys) { if ($warnings[$w] -gt 1) { "$w  (x$($warnings[$w]))" } else { $w } }
}

# a partial run (-Suite) ends its DONE line with " - partial: <suites>", and its INIT line says "PARTIAL run: ... (<suites>)"
$donePattern = '\[ DONE *\] (\d+) / (\d+) successful - failed: (\d+) - skipped: (\d+)(?: - partial: (.*))?$'
$done = $test | Where-Object { $_ -match $donePattern } | Select-Object -Last 1
$initPattern = '\[ INIT *\] PARTIAL run: .*?\(([^)]*)\)'
$init = $test | Where-Object { $_ -match $initPattern } | Select-Object -Last 1
$partial = if ($init -and $init -match $initPattern) { $Matches[1] } else { '' }

Write-Host ''
$kind = if ($partial) { " (PARTIAL: only $partial)" } else { '' }
if (-not $done) { Write-Host "Verdict: FAILED$kind - the tests did not finish (no DONE line)" -ForegroundColor Red; exit 1 }
$null = $done -match $donePattern
if ($Matches[5]) { $kind = " (PARTIAL: only $($Matches[5]))" }
# a test that reported PASSED but logged a script error counts as failed
$successful = [int]$Matches[1] - $erroredPassed
$failedTests = [int]$Matches[3] + $erroredPassed
$summary = "$successful / $($Matches[2]) successful, $failedTests failed, $($Matches[4]) skipped, $problems RPT problems"
if ($failedTests -gt 0 -or [int]$Matches[2] -eq 0 -or $problems -gt 0) {
    Write-Host "Verdict: FAILED$kind - $summary" -ForegroundColor Red; exit 1
}
# a partial PASSED in yellow: the other suites did not run - run them all before a PR
if ($kind) { Write-Host "Verdict: PASSED$kind - $summary - run all suites before a PR" -ForegroundColor Yellow }
else { Write-Host "Verdict: PASSED - $summary" -ForegroundColor Green }
exit 0
