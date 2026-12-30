Add-Type -AssemblyName System.Drawing

$specPath = "C:\Users\chihaya\.gemini\antigravity\scratch\gm_miyazaki_way_home\textures_spec_v2.json"
$spec = [System.IO.File]::ReadAllText($specPath, [System.Text.Encoding]::UTF8) | ConvertFrom-Json

$rawDir = $spec.output_dir
$pngDir = $spec.png_dir
New-Item -ItemType Directory -Force -Path $rawDir | Out-Null
New-Item -ItemType Directory -Force -Path $pngDir | Out-Null

function Get-BestFont($names, $size, $style) {
    $installed = (New-Object System.Drawing.Text.InstalledFontCollection).Families | ForEach-Object { $_.Name }
    foreach ($n in $names) {
        if ($installed -contains $n) {
            return New-Object System.Drawing.Font($n, $size, $style, [System.Drawing.GraphicsUnit]::Pixel)
        }
    }
    return New-Object System.Drawing.Font([System.Drawing.FontFamily]::GenericSerif, $size, $style, [System.Drawing.GraphicsUnit]::Pixel)
}

function Draw-Centered($g, $text, $font, $brush, $rect) {
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString($text, $font, $brush, $rect, $sf)
    $sf.Dispose()
}

function Draw-ChiseledText($g, $text, $font, $mainColor, $shadowColor, $rect, $softOffset) {
    $bSh = New-Object System.Drawing.SolidBrush($shadowColor)
    $offsets = @(
        @(-$softOffset, $softOffset), @($softOffset, $softOffset),
        @(0, ($softOffset + 1)), @(0, -$softOffset)
    )
    foreach ($o in $offsets) {
        $r = New-Object System.Drawing.RectangleF(($rect.X + $o[0]), ($rect.Y + $o[1]), $rect.Width, $rect.Height)
        Draw-Centered $g $text $font $bSh $r
    }
    $bSh.Dispose()
    $bMain = New-Object System.Drawing.SolidBrush($mainColor)
    Draw-Centered $g $text $font $bMain $rect
    $bMain.Dispose()
}

function Draw-CoverCrop($g, $imgPath, $w, $h) {
    $img = [System.Drawing.Image]::FromFile($imgPath)
    $srcRatio = $img.Width / $img.Height
    $dstRatio = $w / $h
    if ($srcRatio -gt $dstRatio) {
        $cw = [int]($img.Height * $dstRatio)
        $ch = $img.Height
        $cx = [int](($img.Width - $cw) / 2)
        $cy = 0
    } else {
        $cw = $img.Width
        $ch = [int]($img.Width / $dstRatio)
        $cx = 0
        $cy = [int](($img.Height - $ch) / 2)
    }
    $g.DrawImage($img, (New-Object System.Drawing.Rectangle(0, 0, $w, $h)), $cx, $cy, $cw, $ch, [System.Drawing.GraphicsUnit]::Pixel)
    $img.Dispose()
}

$rng = New-Object System.Random(2026)

foreach ($tex in $spec.textures) {
    $w = [int]$tex.width
    $h = [int]$tex.height
    $bmp = New-Object System.Drawing.Bitmap($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

    $style = $tex.style
    $srcPath = $null
    if ($tex.PSObject.Properties.Name -contains "src") {
        $srcPath = $spec.($tex.src)
    }

    if ($style -eq "pure") {
        Draw-CoverCrop $g $srcPath $w $h
    }
    elseif ($style -eq "framed_art") {
        Draw-CoverCrop $g $srcPath $w $h
        $p1 = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 168, 130, 62), 14)
        $p2 = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 58, 40, 20), 4)
        $g.DrawRectangle($p1, 7, 7, ($w - 14), ($h - 14))
        $g.DrawRectangle($p2, 16, 16, ($w - 32), ($h - 32))
        $p1.Dispose(); $p2.Dispose()
    }
    elseif ($style -eq "plaque_text") {
        Draw-CoverCrop $g $srcPath $w $h
        $hasExtra = ($tex.PSObject.Properties.Name -contains "extra")
        $tLen = $tex.title.Length
        $fSizeT = if ($w -eq 1024) { 84 } elseif ($tLen -le 8) { 36 } elseif ($tLen -le 10) { 32 } else { 27 }
        $fSizeS = if ($w -eq 1024) { 24 } else { 19 }
        $fTitle = Get-BestFont @("SimSun", "KaiTi", "Microsoft YaHei") $fSizeT ([System.Drawing.FontStyle]::Bold)
        $fSub = Get-BestFont @("Microsoft YaHei", "SimSun") $fSizeS ([System.Drawing.FontStyle]::Regular)
        $tRect = if ($hasExtra) { New-Object System.Drawing.RectangleF(38, 34, ($w - 76), 72) } else { New-Object System.Drawing.RectangleF(64, 34, ($w - 128), 118) }
        Draw-ChiseledText $g $tex.title $fTitle ([System.Drawing.Color]::FromArgb(255, 245, 214, 138)) ([System.Drawing.Color]::FromArgb(215, 10, 6, 4)) $tRect 2
        $bSub = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(245, 224, 192, 128))
        $sY = if ($hasExtra) { 114 } else { 154 }
        Draw-Centered $g $tex.subtitle $fSub $bSub (New-Object System.Drawing.RectangleF(40, $sY, ($w - 80), 42))
        if ($hasExtra) {
            $fEx = Get-BestFont @("Microsoft YaHei", "SimSun") 15 ([System.Drawing.FontStyle]::Regular)
            $bEx = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(225, 200, 182, 152))
            Draw-Centered $g $tex.extra $fEx $bEx (New-Object System.Drawing.RectangleF(40, 162, ($w - 80), 38))
            $fEx.Dispose(); $bEx.Dispose()
        }
        $fTitle.Dispose(); $fSub.Dispose(); $bSub.Dispose()
    }
    elseif ($style -eq "stone_overlay") {
        Draw-CoverCrop $g $srcPath $w $h
        $dim = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(148, 12, 10, 10))
        $g.FillRectangle($dim, 16, 16, ($w - 32), ($h - 32)); $dim.Dispose()
        $p1 = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(220, 188, 72, 48), 4)
        $g.DrawRectangle($p1, 16, 16, ($w - 32), ($h - 32)); $p1.Dispose()
        $fTitle = Get-BestFont @("KaiTi", "SimSun", "Microsoft YaHei") 50 ([System.Drawing.FontStyle]::Bold)
        $fSub = Get-BestFont @("Microsoft YaHei", "SimSun") 26 ([System.Drawing.FontStyle]::Bold)
        $fEx = Get-BestFont @("Georgia", "Microsoft YaHei") 16 ([System.Drawing.FontStyle]::Bold)
        Draw-ChiseledText $g $tex.title $fTitle ([System.Drawing.Color]::FromArgb(255, 250, 206, 118)) ([System.Drawing.Color]::FromArgb(230, 18, 6, 4)) (New-Object System.Drawing.RectangleF(20, 32, ($w - 40), 86)) 3
        $bSub = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 244, 232, 218))
        $bEx = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(235, 224, 98, 72))
        Draw-Centered $g $tex.subtitle $fSub $bSub (New-Object System.Drawing.RectangleF(20, 122, ($w - 40), 54))
        Draw-Centered $g $tex.extra $fEx $bEx (New-Object System.Drawing.RectangleF(20, 182, ($w - 40), 34))
        $fTitle.Dispose(); $fSub.Dispose(); $fEx.Dispose(); $bSub.Dispose(); $bEx.Dispose()
    }
    elseif ($style -eq "stele_overlay") {
        Draw-CoverCrop $g $srcPath $w $h
        $fTitle = Get-BestFont @("KaiTi", "SimSun", "Microsoft YaHei") 56 ([System.Drawing.FontStyle]::Bold)
        $fSub = Get-BestFont @("SimSun", "Microsoft YaHei") 28 ([System.Drawing.FontStyle]::Bold)
        $fEx = Get-BestFont @("Microsoft YaHei", "SimSun") 16 ([System.Drawing.FontStyle]::Regular)
        Draw-ChiseledText $g $tex.title $fTitle ([System.Drawing.Color]::FromArgb(255, 214, 245, 186)) ([System.Drawing.Color]::FromArgb(215, 8, 22, 10)) (New-Object System.Drawing.RectangleF(56, 102, ($w - 112), 208)) 3
        $bSub = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(245, 222, 206, 152))
        $bEx = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(215, 158, 218, 146))
        Draw-Centered $g $tex.subtitle $fSub $bSub (New-Object System.Drawing.RectangleF(56, 306, ($w - 112), 56))
        Draw-Centered $g $tex.extra $fEx $bEx (New-Object System.Drawing.RectangleF(56, 366, ($w - 112), 40))
        $fTitle.Dispose(); $fSub.Dispose(); $fEx.Dispose(); $bSub.Dispose(); $bEx.Dispose()
    }
    elseif ($style -eq "gallery_caption") {
        Draw-CoverCrop $g $srcPath $w $h
        # Museum brass bottom placard only (keeps 86% of the gorgeous Fire Keeper painting untouched!)
        $bar = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(218, 18, 14, 10))
        $g.FillRectangle($bar, 16, ($h - 80), ($w - 32), 64); $bar.Dispose()
        $p1 = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(230, 198, 160, 86), 2)
        $g.DrawRectangle($p1, 16, ($h - 80), ($w - 32), 64); $p1.Dispose()
        $fTitle = Get-BestFont @("SimSun", "KaiTi", "Microsoft YaHei") 24 ([System.Drawing.FontStyle]::Bold)
        $fSub = Get-BestFont @("Microsoft YaHei", "SimSun") 15 ([System.Drawing.FontStyle]::Regular)
        $bT = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 246, 218, 148))
        $bS = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(235, 224, 214, 196))
        Draw-Centered $g $tex.title $fTitle $bT (New-Object System.Drawing.RectangleF(20, ($h - 76), ($w - 40), 30))
        Draw-Centered $g $tex.subtitle $fSub $bS (New-Object System.Drawing.RectangleF(20, ($h - 46), ($w - 40), 24))
        $fTitle.Dispose(); $fSub.Dispose(); $bT.Dispose(); $bS.Dispose()
    }
    elseif ($style -eq "blueprint_overlay") {
        Draw-CoverCrop $g $srcPath $w $h
        $bar = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(196, 24, 16, 10))
        $g.FillRectangle($bar, 24, 24, ($w - 48), 132); $bar.Dispose()
        $p1 = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(220, 212, 174, 102), 2)
        $g.DrawRectangle($p1, 24, 24, ($w - 48), 132); $p1.Dispose()
        $fTitle = Get-BestFont @("SimSun", "Microsoft YaHei") 28 ([System.Drawing.FontStyle]::Bold)
        $fLine = Get-BestFont @("Microsoft YaHei", "SimSun") 16 ([System.Drawing.FontStyle]::Regular)
        $bT = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 224, 134))
        $bL = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(245, 238, 226, 200))
        Draw-Centered $g $tex.title $fTitle $bT (New-Object System.Drawing.RectangleF(28, 32, ($w - 56), 44))
        Draw-Centered $g $tex.lines[0] $fLine $bL (New-Object System.Drawing.RectangleF(28, 82, ($w - 56), 30))
        Draw-Centered $g $tex.lines[1] $fLine $bL (New-Object System.Drawing.RectangleF(28, 112, ($w - 56), 30))
        $fTitle.Dispose(); $fLine.Dispose(); $bT.Dispose(); $bL.Dispose()
    }
    elseif ($style -eq "thumb_cover") {
        Draw-CoverCrop $g $srcPath $w $h
        # Soft dark bottom gradient so gold serif title pops cleanly over oil painting!
        $grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
            (New-Object System.Drawing.Point(0, 320)), (New-Object System.Drawing.Point(0, $h)),
            [System.Drawing.Color]::FromArgb(0, 12, 10, 10),
            [System.Drawing.Color]::FromArgb(232, 10, 8, 8)
        )
        $g.FillRectangle($grad, 0, 320, $w, ($h - 320)); $grad.Dispose()
        $p1 = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(235, 214, 174, 86), 6)
        $g.DrawRectangle($p1, 3, 3, ($w - 6), ($h - 6)); $p1.Dispose()
        $fTitle = Get-BestFont @("SimSun", "KaiTi", "Microsoft YaHei") 50 ([System.Drawing.FontStyle]::Bold)
        $fSub = Get-BestFont @("Georgia", "Microsoft YaHei") 18 ([System.Drawing.FontStyle]::Bold)
        Draw-ChiseledText $g $tex.title $fTitle ([System.Drawing.Color]::FromArgb(255, 255, 228, 152)) ([System.Drawing.Color]::FromArgb(245, 0, 0, 0)) (New-Object System.Drawing.RectangleF(12, 386, ($w - 24), 70)) 3
        $bSub = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(240, 234, 206, 138))
        Draw-Centered $g $tex.subtitle $fSub $bSub (New-Object System.Drawing.RectangleF(12, 454, ($w - 24), 34))
        $fTitle.Dispose(); $fSub.Dispose(); $bSub.Dispose()
    }
    elseif ($style -eq "soapstone") {
        $g.Clear([System.Drawing.Color]::FromArgb(0, 0, 0, 0))
        for ($r = 18; $r -ge 2; $r -= 4) {
            $a = [int](18 + (20 - $r) * 7)
            $p = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb($a, 255, 138, 28), $r)
            $g.DrawRectangle($p, 38, 56, ($w - 76), ($h - 112)); $p.Dispose()
        }
        $fillB = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(72, 255, 138, 28))
        $g.FillRectangle($fillB, 42, 60, ($w - 84), ($h - 120)); $fillB.Dispose()
        $pCore = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 255, 224, 118), 4)
        $g.DrawRectangle($pCore, 40, 58, ($w - 80), ($h - 116)); $pCore.Dispose()
        $pRune = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(245, 255, 236, 165), 3)
        for ($rx = 72; $rx -lt ($w - 72); $rx += 26) {
            $g.DrawLine($pRune, $rx, 86, ($rx + $rng.Next(-8, 10)), 114)
            $g.DrawLine($pRune, $rx, 146, ($rx + $rng.Next(-6, 10)), 172)
        }
        $pRune.Dispose()
        $fTitle = Get-BestFont @("SimSun", "Microsoft YaHei") 36 ([System.Drawing.FontStyle]::Bold)
        Draw-ChiseledText $g $tex.title $fTitle ([System.Drawing.Color]::FromArgb(255, 255, 245, 200)) ([System.Drawing.Color]::FromArgb(180, 210, 92, 12)) (New-Object System.Drawing.RectangleF(0, 0, $w, $h)) 2
        $fTitle.Dispose()
    }
    elseif ($style -eq "fog_gate") {
        $g.Clear([System.Drawing.Color]::FromArgb(0, 0, 0, 0))
        $baseB = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(128, 212, 222, 238))
        $g.FillRectangle($baseB, 0, 0, $w, $h); $baseB.Dispose()
        for ($i = 0; $i -lt 140; $i++) {
            $cx = $rng.Next(0, $w); $cy = $rng.Next(0, $h)
            $rx = $rng.Next(36, 140); $ry = $rng.Next(80, 220)
            $b = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb($rng.Next(18, 52), 240, 246, 255))
            $g.FillEllipse($b, ($cx - $rx), ($cy - $ry), ($rx * 2), ($ry * 2))
            if (($cy - $ry) -lt 0) { $g.FillEllipse($b, ($cx - $rx), ($cy + $h - $ry), ($rx * 2), ($ry * 2)) }
            if (($cy + $ry) -gt $h) { $g.FillEllipse($b, ($cx - $rx), ($cy - $h - $ry), ($rx * 2), ($ry * 2)) }
            $b.Dispose()
        }
        for ($i = 0; $i -lt 12; $i++) {
            $xx = $i * 44
            $p = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(35, 255, 255, 255), 8)
            $g.DrawBezier($p, $xx, 0, ($xx + 26), 170, ($xx - 26), 340, $xx, 512)
            $p.Dispose()
        }
    }

    $g.Dispose()
    $pngPath = Join-Path $pngDir ($tex.name + ".png")
    $bmp.Save($pngPath, [System.Drawing.Imaging.ImageFormat]::Png)

    $rectLock = New-Object System.Drawing.Rectangle(0, 0, $w, $h)
    $data = $bmp.LockBits($rectLock, [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $stride = [Math]::Abs($data.Stride)
    $bgra = New-Object byte[] ($stride * $h)
    [System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $bgra, 0, $bgra.Length)
    $bmp.UnlockBits($data)

    $rgba = New-Object byte[] ($w * $h * 4)
    for ($row = 0; $row -lt $h; $row++) {
        $srcOff = $row * $stride
        $dstOff = $row * $w * 4
        for ($col = 0; $col -lt $w; $col++) {
            $si = $srcOff + $col * 4
            $di = $dstOff + $col * 4
            $rgba[$di]     = $bgra[$si + 2]
            $rgba[$di + 1] = $bgra[$si + 1]
            $rgba[$di + 2] = $bgra[$si]
            $rgba[$di + 3] = $bgra[$si + 3]
        }
    }
    [System.IO.File]::WriteAllBytes((Join-Path $rawDir ($tex.name + ".rgba")), $rgba)
    $bmp.Dispose()
    Write-Output ("OK V2 texture: " + $tex.name + " (" + $w + "x" + $h + ")")
}
