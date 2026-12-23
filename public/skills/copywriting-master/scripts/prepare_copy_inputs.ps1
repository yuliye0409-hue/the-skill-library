<#
.SYNOPSIS
    Scans a single image file, flat folder, or multi-subfolder batch for copy localization.
    Reads exact pixel dimensions, chooses the closest Google Flow (nano3) aspect ratio,
    and prepares upload-safe RGB JPEG reference files with automatic exact-aspect padding
    when the source aspect deviates beyond PadThresholdPct.

.PARAMETER InputPath
    Absolute path to a single image file or directory containing images / subfolders.

.PARAMETER WorkDir
    Absolute path to a scratch directory for upload-ready JPEGs and manifest JSON.

.PARAMETER PadThresholdPct
    If aspect ratio deviation from closest Google Flow ratio exceeds this percent,
    symmetrically pad the upload image to the exact Flow ratio so nano3 neither crops
    nor stretches the poster. Default: 2.5.

.PARAMETER JpegQuality
    JPEG encoding quality (1-100). Default: 95.
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$InputPath,

    [Parameter(Mandatory = $true)]
    [string]$WorkDir,

    [double]$PadThresholdPct = 2.5,

    [int]$JpegQuality = 95
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

if (-not (Test-Path -LiteralPath $InputPath)) {
    throw "InputPath does not exist: $InputPath"
}

New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null

# Standard Google Flow supported aspect ratios for nano3
$flowAspects = @(
    @{ label = '1:1';  w = 1;  h = 1;  val = 1.0 },
    @{ label = '3:4';  w = 3;  h = 4;  val = 3.0 / 4.0 },
    @{ label = '4:3';  w = 4;  h = 3;  val = 4.0 / 3.0 },
    @{ label = '9:16'; w = 9;  h = 16; val = 9.0 / 16.0 },
    @{ label = '16:9'; w = 16; h = 9;  val = 16.0 / 9.0 },
    @{ label = '2:3';  w = 2;  h = 3;  val = 2.0 / 3.0 },
    @{ label = '3:2';  w = 3;  h = 2;  val = 3.0 / 2.0 },
    @{ label = '4:5';  w = 4;  h = 5;  val = 4.0 / 5.0 },
    @{ label = '5:4';  w = 5;  h = 4;  val = 5.0 / 4.0 },
    @{ label = '21:9'; w = 21; h = 9;  val = 21.0 / 9.0 },
    @{ label = '1:4';  w = 1;  h = 4;  val = 0.25 },
    @{ label = '4:1';  w = 4;  h = 1;  val = 4.0 }
)

function Get-ClosestFlowAspect([double]$ratio) {
    $best = $null
    $bestDiff = [double]::MaxValue
    foreach ($a in $flowAspects) {
        $diff = [math]::Abs($ratio - $a.val) / $a.val
        if ($diff -lt $bestDiff) {
            $bestDiff = $diff
            $best = $a
        }
    }
    return @{
        aspect     = $best.label
        aspect_val = $best.val
        diff_pct   = [math]::Round($bestDiff * 100.0, 2)
    }
}

function Get-EdgeFillColor([System.Drawing.Bitmap]$bmp) {
    $w = $bmp.Width
    $h = $bmp.Height
    $mx = [math]::Min(2, $w - 1)
    $my = [math]::Min(2, $h - 1)
    $samples = @(
        $bmp.GetPixel($mx, $my),
        $bmp.GetPixel($w - 1 - $mx, $my),
        $bmp.GetPixel($mx, $h - 1 - $my),
        $bmp.GetPixel($w - 1 - $mx, $h - 1 - $my)
    )
    $r = [int](($samples | Sort-Object R)[1].R)
    $g = [int](($samples | Sort-Object G)[1].G)
    $b = [int](($samples | Sort-Object B)[1].B)
    return [System.Drawing.Color]::FromArgb(255, $r, $g, $b)
}

function Prepare-SingleImage([string]$srcPath, [string]$dstPath, [string]$relFolder, [int]$quality, [double]$padThreshold) {
    $jpgCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() |
        Where-Object { $_.MimeType -eq 'image/jpeg' } |
        Select-Object -First 1
    $encParams = New-Object System.Drawing.Imaging.EncoderParameters(1)
    $encParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter(
        [System.Drawing.Imaging.Encoder]::Quality, [long]$quality
    )

    $src = [System.Drawing.Image]::FromFile($srcPath)
    try {
        $w = $src.Width
        $h = $src.Height
        $ratio = $w / [double]$h
        $matched = Get-ClosestFlowAspect $ratio
        $needsPad = ($matched.diff_pct -gt $padThreshold)

        # Render source to 24bpp RGB bitmap first (handles RGBA cleanly)
        $srcRgb = New-Object System.Drawing.Bitmap($w, $h, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
        try {
            $g0 = [System.Drawing.Graphics]::FromImage($srcRgb)
            try {
                $g0.Clear([System.Drawing.Color]::White)
                $g0.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $g0.DrawImage($src, 0, 0, $w, $h)
            } finally {
                $g0.Dispose()
            }

            $canvasW = $w
            $canvasH = $h
            $offsetX = 0
            $offsetY = 0
            $padMode = 'direct_fit'
            $padColorHex = $null

            if ($needsPad) {
                $targetVal = $matched.aspect_val
                if ($ratio -lt $targetVal) {
                    # Source is taller than target ratio -> pillarbox (pad left/right)
                    $canvasW = [int][math]::Round($h * $targetVal)
                    $canvasH = $h
                    $offsetX = [int][math]::Floor(($canvasW - $w) / 2.0)
                    $offsetY = 0
                    $padMode = 'pad_horizontal'
                } else {
                    # Source is wider than target ratio -> letterbox (pad top/bottom)
                    $canvasW = $w
                    $canvasH = [int][math]::Round($w / $targetVal)
                    $offsetX = 0
                    $offsetY = [int][math]::Floor(($canvasH - $h) / 2.0)
                    $padMode = 'pad_vertical'
                }
            }

            # Cap longest edge of upload JPEG at 2400px to keep file well under upload limits
            $scaleDown = 1.0
            $maxEdge = [math]::Max($canvasW, $canvasH)
            if ($maxEdge -gt 2400) {
                $scaleDown = 2400.0 / $maxEdge
            }
            $outW = [int][math]::Round($canvasW * $scaleDown)
            $outH = [int][math]::Round($canvasH * $scaleDown)
            $drawX = [int][math]::Round($offsetX * $scaleDown)
            $drawY = [int][math]::Round($offsetY * $scaleDown)
            $drawW = [int][math]::Round($w * $scaleDown)
            $drawH = [int][math]::Round($h * $scaleDown)

            $outBmp = New-Object System.Drawing.Bitmap($outW, $outH, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
            try {
                $g = [System.Drawing.Graphics]::FromImage($outBmp)
                try {
                    if ($needsPad) {
                        $bg = Get-EdgeFillColor $srcRgb
                        $padColorHex = ('#{0:X2}{1:X2}{2:X2}' -f $bg.R, $bg.G, $bg.B)
                        $g.Clear($bg)
                    } else {
                        $g.Clear([System.Drawing.Color]::White)
                    }
                    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                    $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
                    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
                    $g.DrawImage($srcRgb, $drawX, $drawY, $drawW, $drawH)
                } finally {
                    $g.Dispose()
                }
                $outBmp.Save($dstPath, $jpgCodec, $encParams)
            } finally {
                $outBmp.Dispose()
            }

            $roiX = [math]::Round($offsetX / [double]$canvasW, 6)
            $roiY = [math]::Round($offsetY / [double]$canvasH, 6)
            $roiW = [math]::Round($w / [double]$canvasW, 6)
            $roiH = [math]::Round($h / [double]$canvasH, 6)

            $fi = Get-Item -LiteralPath $dstPath
            return [ordered]@{
                source_path     = $srcPath
                upload_path     = $dstPath
                rel_folder      = $relFolder
                file_name       = [System.IO.Path]::GetFileName($srcPath)
                orig_width      = $w
                orig_height     = $h
                orig_ratio      = [math]::Round($ratio, 4)
                matched_aspect  = $matched.aspect
                aspect_diff_pct = $matched.diff_pct
                prep_mode       = $padMode
                pad_color_hex   = $padColorHex
                roi_norm        = ('{0},{1},{2},{3}' -f $roiX, $roiY, $roiW, $roiH)
                upload_width    = $outW
                upload_height   = $outH
                upload_mb       = [math]::Round($fi.Length / 1MB, 2)
            }
        } finally {
            $srcRgb.Dispose()
        }
    } finally {
        $src.Dispose()
    }
}

$imgExts = @('.png', '.jpg', '.jpeg', '.webp', '.bmp')
$ignoreFolders = @('localized_output', 'localized_output_v2', 'output', 'results', '_localized')
$items = @()
$idx = 0

$inputItem = Get-Item -LiteralPath $InputPath
if (-not $inputItem.PSIsContainer) {
    $idx++
    $dst = Join-Path $WorkDir ('img_{0:D3}.jpg' -f $idx)
    $meta = Prepare-SingleImage -srcPath $inputItem.FullName -dstPath $dst -relFolder '' -quality $JpegQuality -padThreshold $PadThresholdPct
    $meta['index'] = $idx
    $items += $meta
} else {
    $rootFull = $inputItem.FullName.TrimEnd('\', '/')
    $allFiles = Get-ChildItem -LiteralPath $rootFull -Recurse -File |
        Where-Object {
            $extOk = $imgExts -contains $_.Extension.ToLowerInvariant()
            if (-not $extOk) { return $false }
            if ($_.BaseName -match '_localized$|_replaced$|_out$') { return $false }
            $rel = $_.DirectoryName.Substring($rootFull.Length).TrimStart('\', '/')
            foreach ($seg in ($rel -split '[\\/]')) {
                if ($ignoreFolders -contains $seg.ToLowerInvariant()) { return $false }
            }
            return $true
        } |
        Sort-Object FullName

    foreach ($f in $allFiles) {
        $idx++
        $relDir = $f.DirectoryName.Substring($rootFull.Length).TrimStart('\', '/')
        $dst = Join-Path $WorkDir ('img_{0:D3}.jpg' -f $idx)
        $meta = Prepare-SingleImage -srcPath $f.FullName -dstPath $dst -relFolder $relDir -quality $JpegQuality -padThreshold $PadThresholdPct
        $meta['index'] = $idx
        $items += $meta
    }
}

$manifest = [ordered]@{
    status            = 'ok'
    input_path        = $InputPath
    work_dir          = $WorkDir
    pad_threshold_pct = $PadThresholdPct
    total_images      = $items.Count
    images            = $items
}

$manifestPath = Join-Path $WorkDir 'manifest.json'
$manifest | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $manifestPath -Encoding UTF8
$manifest | ConvertTo-Json -Depth 6
