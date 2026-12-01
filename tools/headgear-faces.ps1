<#
.SYNOPSIS
    Finds the headgear that covers the mouth (#429): screenshots of a face for every headgear model, sorted by how much
    of the mouth and the cigarette the headgear hides, on one review page.

.DESCRIPTION
    Starts `hemtt launch <profiles> headgear`. The headgear.VR mission (.hemtt\missions\headgear.VR) starts its preview
    by itself, puts every headgear model on the player in turn and takes two close-ups of the face - with and without
    a cigarette - then the game quits by itself.
    While the game runs, this script moves the pictures out of the game's Screenshots folder (the game stops saving
    screenshots once that folder is over 250 MB), and afterwards writes, in tools\headgear\<run>\:
      index.html   the review page: one card per model, sorted, tick the ones that block, copy the class list
      results.csv  one row per headgear class with its model, scores and status
      log.txt      the mission's RPT lines, shots\ and thumbs\ the pictures

    Scores, measured in a square around the mouth (found from where the cigarette is in the baseline pictures):
      mouth change how much of the mouth area the headgear changes (0..1) - the status comes from this
      cig visible  how much of the cigarette still shows with the headgear on (1 = all of it, as without headgear).
                   Only a hint: the cigarette draws through most masks and visors, so it rarely drops.
    Status: covered (mouth change from -CoveredAbove: a mask, visor or full-face helmet over the mouth),
    check (mouth change from -CheckAbove: a mic, a chin strap, a shemag - or the headgear did not go on),
    free (nothing at the mouth). First run, vanilla: masks and visors 0.39-0.74, a crew helmet mic 0.33, chin straps
    0.15-0.26, caps and open helmets up to 0.09.

.EXAMPLE
    .\tools\headgear-faces.ps1
    .\tools\headgear-faces.ps1 all
    .\tools\headgear-faces.ps1 rhs -Quick
    .\tools\headgear-faces.ps1 -Analyze tools\headgear\2026-12-01_1530_default
    .\tools\headgear-faces.ps1 all -Resume tools\headgear\2026-12-01_2203_all

    The game stops saving screenshots after about 10 GB in one session (about 590 models in a 3440 px wide window).
    The run then ends with "screenshot failed"; -Resume runs the same modset again and shoots only the models still
    missing, into the same run folder.
#>
param(
    # hemtt launch profiles (the modset). Default: the default profile.
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]] $Profiles = @('default'),
    # Close the game after it has run this many minutes.
    [int] $TimeoutMinutes = 60,
    # Skip the build, launch the last built version (hemtt launch -Q).
    [switch] $Quick,
    # Don't open the review page in the browser at the end.
    [switch] $NoOpen,
    # Don't launch: sort the pictures of this run folder again.
    [string] $Analyze = '',
    # Shoot only the models this run folder is still missing (same profiles as its first session), into it.
    [string] $Resume = '',
    # Status thresholds on the mouth change, see the description
    [double] $CoveredAbove = 0.35,
    [double] $CheckAbove = 0.12
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$rptDir = Join-Path $env:LOCALAPPDATA 'Arma 3'
$tag = '[cigs][headgear] '

# ---------------------------------------------------------------------------------------------------------------------
# Pictures
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class HeadgearImg {
    public static Size SizeOf(string path) {
        using (var img = Image.FromFile(path)) { return img.Size; }
    }

    // a region of an image, scaled to w x h, as BGR bytes
    public static byte[] Region(string path, Rectangle src, int w, int h) {
        using (var img = Image.FromFile(path))
        using (var bmp = new Bitmap(w, h, PixelFormat.Format24bppRgb)) {
            using (var g = Graphics.FromImage(bmp)) {
                g.InterpolationMode = InterpolationMode.HighQualityBilinear;
                g.DrawImage(img, new Rectangle(0, 0, w, h), src, GraphicsUnit.Pixel);
            }
            var data = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format24bppRgb);
            var bytes = new byte[w * h * 3];
            for (int y = 0; y < h; y++) Marshal.Copy(IntPtr.Add(data.Scan0, y * data.Stride), bytes, y * w * 3, w * 3);
            bmp.UnlockBits(data);
            return bytes;
        }
    }

    static bool Differs(byte[] a, byte[] b, int i, int threshold) {
        return Math.Abs(a[i] - b[i]) + Math.Abs(a[i + 1] - b[i + 1]) + Math.Abs(a[i + 2] - b[i + 2]) > threshold;
    }

    // share of the pixels that differ (summed channel difference above the threshold)
    public static double Changed(byte[] a, byte[] b, int threshold) {
        int n = 0, count = a.Length / 3;
        for (int i = 0; i < a.Length; i += 3) if (Differs(a, b, i, threshold)) n++;
        return (double)n / count;
    }

    // bounding box {x0, y0, x1, y1} of the pixels that differ, in the w x h grid; null when none do
    public static int[] ChangedBox(byte[] a, byte[] b, int w, int h, int threshold) {
        int x0 = w, y0 = h, x1 = -1, y1 = -1;
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++)
                if (Differs(a, b, (y * w + x) * 3, threshold)) {
                    if (x < x0) x0 = x; if (x > x1) x1 = x;
                    if (y < y0) y0 = y; if (y > y1) y1 = y;
                }
        return x1 < 0 ? null : new int[] { x0, y0, x1, y1 };
    }

    // a part of the image (src) scaled to the width, as JPEG, with the measured square drawn on it
    public static void Thumb(string path, Rectangle src, int width, Rectangle mark, string outPath) {
        using (var img = Image.FromFile(path)) {
            int height = src.Height * width / src.Width;
            using (var bmp = new Bitmap(width, height, PixelFormat.Format24bppRgb)) {
                using (var g = Graphics.FromImage(bmp)) {
                    g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                    g.DrawImage(img, new Rectangle(0, 0, width, height), src, GraphicsUnit.Pixel);
                    float s = (float)width / src.Width;
                    using (var pen = new Pen(Color.FromArgb(160, 255, 200, 0), 1)) {
                        g.DrawRectangle(pen, (mark.X - src.X) * s, (mark.Y - src.Y) * s, mark.Width * s, mark.Height * s);
                    }
                }
                bmp.Save(outPath, ImageFormat.Jpeg);
            }
        }
    }
}
'@

function Invoke-Analysis([string] $run) {
    $logFile = Join-Path $run 'log.txt'
    $shots = Join-Path $run 'shots'
    if (-not (Test-Path $logFile)) { throw "No log.txt in $run" }
    $log = Get-Content $logFile

    $err = $log | Where-Object { $_ -like 'ERROR|*' }
    if ($err) { Write-Warning ("The mission logged errors:`n" + ($err -join "`n")) }
    $done = $log | Where-Object { $_ -like 'done|*' }
    if (-not $done) { Write-Warning 'The mission did not finish (no done line) - sorting what is there' }

    # classes and models from the mission's lines
    $classes = @(foreach ($l in $log | Where-Object { $_ -like 'class|*' }) {
        # class|<class>|<parent>|<model>|<addon>|<mod>|<displayName>
        $p = $l.Split('|', 7)
        [pscustomobject]@{ Class = $p[1]; Parent = $p[2]; Model = $p[3]; Addon = $p[4]; Mod = $p[5]; Name = $p[6] }
    })
    $noModel = @($log | Where-Object { $_ -like 'nomodel|*' } | ForEach-Object { $_.Split('|')[1] })
    $models = @(foreach ($l in $log | Where-Object { $_ -like 'model|*' }) {
        $p = $l.Split('|')
        [pscustomobject]@{ Shot = $p[1]; Model = $p[2]; Class = $p[3]; Worn = $p[4] -eq 'true' }
    })
    if (-not $models) { throw 'No model lines in log.txt - no headgear was shot' }

    # the mouth: where the cigarette is, from the two baseline pictures
    $baseCig = Join-Path $shots 'base_cig.png'
    $baseNoCig = Join-Path $shots 'base_nocig.png'
    $size = [HeadgearImg]::SizeOf($baseCig)
    $gw = 480; $gh = [int]($size.Height * $gw / $size.Width)
    $full = New-Object System.Drawing.Rectangle 0, 0, $size.Width, $size.Height
    $box = [HeadgearImg]::ChangedBox([HeadgearImg]::Region($baseCig, $full, $gw, $gh), [HeadgearImg]::Region($baseNoCig, $full, $gw, $gh), $gw, $gh, 60)
    if (-not $box) { throw 'The cigarette does not show in the baseline pictures (base_cig.png and base_nocig.png are the same)' }
    $s = $size.Width / $gw
    $cx = ($box[0] + $box[2] + 1) / 2 * $s; $cy = ($box[1] + $box[3] + 1) / 2 * $s
    $side = [Math]::Max([Math]::Max($box[2] - $box[0] + 1, $box[3] - $box[1] + 1) * $s * 1.6, $size.Height * 0.06)
    $mouth = New-Object System.Drawing.Rectangle ([int]($cx - $side / 2)), ([int]($cy - $side / 2)), ([int]$side), ([int]$side)
    Write-Host "Mouth square: $($mouth.X),$($mouth.Y) $($mouth.Width)px in $($size.Width)x$($size.Height)"

    # thumbnails: the full height, cut to 3:2 around the mouth (the game window may be much wider than the head)
    $tw = [Math]::Min($size.Width, [int]($size.Height * 1.5))
    $tx = [Math]::Max(0, [Math]::Min($size.Width - $tw, [int]($cx - $tw / 2)))
    $thumbSrc = New-Object System.Drawing.Rectangle $tx, 0, $tw, $size.Height

    $n = 48; $thr = 60
    $region = { param($file) [HeadgearImg]::Region((Join-Path $shots $file), $mouth, $n, $n) }
    $bCig = & $region 'base_cig.png'
    $baseVis = [HeadgearImg]::Changed($bCig, (& $region 'base_nocig.png'), $thr)

    $thumbs = Join-Path $run 'thumbs'
    New-Item -ItemType Directory -Force $thumbs | Out-Null
    [HeadgearImg]::Thumb($baseCig, $thumbSrc, 360, $mouth, (Join-Path $thumbs 'base.jpg'))

    $byModel = $classes | Group-Object Model -AsHashTable -AsString
    $cards = [System.Collections.Generic.List[object]]::new()
    $i = 0
    foreach ($m in $models) {
        $i++
        if ($i % 50 -eq 0) { Write-Host "  $i / $($models.Count)" }
        $cigFile = "$($m.Shot)_cig.png"; $noCigFile = "$($m.Shot)_nocig.png"
        if (-not (Test-Path (Join-Path $shots $cigFile)) -or -not (Test-Path (Join-Path $shots $noCigFile))) {
            Write-Warning "Pictures missing for $($m.Shot) ($($m.Class))"; continue
        }
        $hCig = & $region $cigFile
        $vis = [HeadgearImg]::Changed($hCig, (& $region $noCigFile), $thr) / $baseVis
        $cover = [HeadgearImg]::Changed($hCig, $bCig, $thr)
        $status = if ($cover -ge $CoveredAbove) { 'covered' } elseif ($cover -ge $CheckAbove -or -not $m.Worn) { 'check' } else { 'free' }
        [HeadgearImg]::Thumb((Join-Path $shots $cigFile), $thumbSrc, 360, $mouth, (Join-Path $thumbs "$($m.Shot).jpg"))

        $cls = @($byModel[$m.Model] | ForEach-Object { [ordered]@{ c = $_.Class; p = $_.Parent; a = $_.Addon; m = $_.Mod; n = $_.Name } })
        $cards.Add([ordered]@{
            shot = $m.Shot; model = $m.Model; status = $status; worn = $m.Worn
            vis = [Math]::Round($vis, 2); cover = [Math]::Round($cover, 2); classes = $cls
        })
    }

    # results.csv: one row per class
    # numbers with a decimal point, whatever the Windows language
    $inv = [Globalization.CultureInfo]::InvariantCulture
    $rows = foreach ($c in $cards) { foreach ($k in $c.classes) {
        [pscustomobject]@{ class = $k.c; parent = $k.p; addon = $k.a; mod = $k.m; name = $k.n; model = $c.model; shot = $c.shot; status = $c.status
                           mouthChange = $c.cover.ToString('0.00', $inv); cigVisible = $c.vis.ToString('0.00', $inv) }
    } }
    $rows | Export-Csv (Join-Path $run 'results.csv') -NoTypeInformation -Encoding UTF8

    # index.html: the data goes into the page as JSON
    # every headgear class with its parent and addon, also those without a model: the config needs the inheritance
    $tree = [ordered]@{}
    foreach ($c in $classes) { $tree[$c.Class] = @($c.Parent, $c.Addon, $c.Mod) }
    # nomodel|<class>|<parent>|<addon>|<mod>|<displayName>
    foreach ($l in $log | Where-Object { $_ -like 'nomodel|*' }) { $p = $l.Split('|'); $tree[$p[1]] = @($p[2], $p[3], $p[4]) }

    $data = [ordered]@{
        run = Split-Path $run -Leaf; profiles = (Get-Content (Join-Path $run 'profiles.txt') -ErrorAction SilentlyContinue) -join ' '
        coveredAbove = $CoveredAbove; checkAbove = $CheckAbove; noModel = $noModel; tree = $tree; cards = $cards
    }
    $json = ($data | ConvertTo-Json -Depth 6 -Compress).Replace('</', '<\/')
    $template = Get-Content (Join-Path $PSScriptRoot 'headgear\review.html') -Raw -Encoding UTF8
    [IO.File]::WriteAllText((Join-Path $run 'index.html'), $template.Replace('/*DATA*/null', $json), [Text.UTF8Encoding]::new($false))

    $counts = $cards | ForEach-Object { $_.status } | Group-Object | ForEach-Object { "$($_.Count) $($_.Name)" }
    Write-Host "`n$($cards.Count) models, $($classes.Count) classes: $($counts -join ', ')"
    $index = Join-Path $run 'index.html'
    Write-Host "Review page: $index"
    # in the default browser: a file preview (an editor's or the Claude app's) runs no scripts and shows no cards
    if (-not $NoOpen) { Start-Process $index }
}

if ($Analyze) { Invoke-Analysis (Resolve-Path $Analyze).Path; exit 0 }

# ---------------------------------------------------------------------------------------------------------------------
# Run the game

if (Get-Process arma3_x64 -ErrorAction SilentlyContinue) { throw 'Arma 3 is already running - close it first.' }

# the game saves to <profile>\Screenshots\cigs_headgear - the default profile or one under "Arma 3 - Other Profiles"
$docs = [Environment]::GetFolderPath('MyDocuments')
$shotDirs = @(Join-Path $docs 'Arma 3\Screenshots\cigs_headgear')
$others = Join-Path $docs 'Arma 3 - Other Profiles'
if (Test-Path $others) { $shotDirs += Get-ChildItem $others -Directory | ForEach-Object { Join-Path $_.FullName 'Screenshots\cigs_headgear' } }

foreach ($d in $shotDirs) {
    $old = @(Get-ChildItem $d -Filter *.png -ErrorAction SilentlyContinue)
    if ($old) { Write-Host "Removing $($old.Count) pictures of an earlier run from $d"; $old | Remove-Item }
    $screens = Split-Path $d -Parent
    if (Test-Path $screens) {
        $mb = [int]((Get-ChildItem $screens -Recurse -File | Measure-Object Length -Sum).Sum / 1MB)
        if ($mb -gt 150) { Write-Warning "$screens holds $mb MB - the game stops saving screenshots at 250 MB (maxScreenShotFolderSizeMB in the .Arma3Profile raises it)" }
    }
}

$skipFile = Join-Path $root '.hemtt\missions\headgear.VR\skip.txt'
$oldLog = @()
if ($Resume) {
    # the models in a row from the first one that have both pictures; the mission skips that many
    $run = (Resolve-Path $Resume).Path
    $shots = Join-Path $run 'shots'
    $oldLog = @(Get-Content (Join-Path $run 'log.txt'))
    $skip = 0
    foreach ($l in $oldLog | Where-Object { $_ -like 'model|*' }) {
        $name = $l.Split('|')[1]
        if (-not ((Test-Path (Join-Path $shots "${name}_cig.png")) -and (Test-Path (Join-Path $shots "${name}_nocig.png")))) { break }
        $skip++
    }
    Write-Host "Resuming $run after $skip models"
    Set-Content $skipFile $skip
} else {
    $run = Join-Path $PSScriptRoot ("headgear\{0}_{1}" -f (Get-Date -Format 'yyyy-MM-dd_HHmm'), ($Profiles -join '+'))
    $shots = Join-Path $run 'shots'
    New-Item -ItemType Directory -Force $shots | Out-Null
    Set-Content (Join-Path $run 'profiles.txt') ($Profiles -join ' ')
    Remove-Item $skipFile -ErrorAction SilentlyContinue
}

# move the finished pictures out of the Screenshots folder; a picture still being written is locked and waits.
# On a resume the baseline of the first session stays: the mouth square was measured on it.
function Move-Shots {
    foreach ($d in $shotDirs) {
        foreach ($f in Get-ChildItem $d -Filter *.png -ErrorAction SilentlyContinue) {
            $target = Join-Path $shots $f.Name
            try {
                if ($Resume -and $f.Name -like 'base_*' -and (Test-Path $target)) { Remove-Item $f.FullName -ErrorAction Stop }
                else { Move-Item $f.FullName $target -Force -ErrorAction Stop }
            } catch { }
        }
    }
}

$start = Get-Date
$launchArgs = @('launch') + $Profiles + @('headgear')
if ($Quick) { $launchArgs += '-Q' }
Write-Host "hemtt $($launchArgs -join ' ')"
Push-Location $root
$ErrorActionPreference = 'Continue'   # the game writes to stderr through hemtt, see autotest.ps1
try { & hemtt @launchArgs; if ($LASTEXITCODE -ne 0) { throw "hemtt launch failed ($LASTEXITCODE)" } }
finally { Pop-Location; $ErrorActionPreference = 'Stop' }

# wait for the game to start, then move pictures until it quits
$ranAlready = { Get-ChildItem $rptDir -Filter 'arma3_x64_*.rpt' | Where-Object LastWriteTime -gt $start | Select-Object -First 1 }
$arma = Get-Process arma3_x64 -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $arma -and -not (& $ranAlready)) {
    $startWait = Get-Date
    while (-not $arma -and (Get-Date) -lt $startWait.AddMinutes(3)) { Start-Sleep 2; $arma = Get-Process arma3_x64 -ErrorAction SilentlyContinue | Select-Object -First 1 }
    if (-not $arma) { throw 'Arma 3 did not start.' }
}
if ($arma) {
    Write-Host "Game running (pid $($arma.Id)), moving pictures until it quits (timeout $TimeoutMinutes min)"
    $deadline = (Get-Date).AddMinutes($TimeoutMinutes)
    while (-not $arma.WaitForExit(3000)) {
        Move-Shots
        if ((Get-Date) -gt $deadline) { Write-Warning 'Timeout - closing the game'; Stop-Process -Id $arma.Id -Force; break }
    }
}
Start-Sleep 1
Move-Shots

$rptFile = Get-ChildItem $rptDir -Filter 'arma3_x64_*.rpt' | Where-Object LastWriteTime -gt $start | Sort-Object LastWriteTime | Select-Object -Last 1
if (-not $rptFile) { throw "No RPT newer than $start in $rptDir" }
Write-Host "RPT: $($rptFile.FullName)"
$lines = @(Get-Content $rptFile.FullName | Where-Object { $_.Contains($tag) } | ForEach-Object { $_.Substring($_.IndexOf($tag) + $tag.Length) })
if ($Resume) {
    Remove-Item $skipFile -ErrorAction SilentlyContinue
    # the first session's lines up to the skipped models, then this session's models and its end
    $kept = $oldLog | Where-Object { $_ -notlike 'ERROR|*' -and $_ -notlike 'done|*' -and $_ -notlike 'model|*' }
    $keptModels = @($oldLog | Where-Object { $_ -like 'model|*' } | Select-Object -First $skip)
    $new = $lines | Where-Object { $_ -like 'model|*' -or $_ -like 'done|*' -or $_ -like 'ERROR|*' }
    $lines = @($kept) + $keptModels + @($new)
}
Set-Content (Join-Path $run 'log.txt') $lines -Encoding UTF8
if (($lines | Where-Object { $_ -like 'done|false' }) -and ($lines | Where-Object { $_ -like 'ERROR|screenshot failed|*' })) {
    Write-Warning "The game stopped saving screenshots (about 10 GB per session). Shoot the rest with:  .\tools\headgear-faces.ps1 $($Profiles -join ' ') -Resume `"$run`""
}

$pictures = @(Get-ChildItem $shots -Filter *.png).Count
Write-Host "$pictures pictures in $shots"
if ($pictures -eq 0) { throw 'No pictures - is the HDR quality below 16 (medium), or the profile set with -profiles? See the screenshot command on the BIKI.' }

Invoke-Analysis $run
