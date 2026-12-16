<#
.SYNOPSIS
    Scans a target directory (single folder or multi-subfolder batch) for SKU template swap inputs,
    reads image dimensions & closest Google Flow aspect ratio, and creates upload-safe RGB JPEG copies
    (white-composited for RGBA PNGs, < 5 MB) in a scratch directory.

.PARAMETER InputDir
    Absolute path to the folder containing the base render(s) and replacement product image(s).

.PARAMETER WorkDir
    Absolute path to a scratch directory where upload-ready RGB JPEGs will be written.

.PARAMETER JpegQuality
    JPEG encoding quality (1-100). Default: 95.
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$InputDir,

    [Parameter(Mandatory = $true)]
    [string]$WorkDir,

    [int]$JpegQuality = 95
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

if (-not (Test-Path -LiteralPath $InputDir)) {
    throw "InputDir does not exist: $InputDir"
}

New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null

$flowAspects = @(
    @{ label = '1:1';  val = 1.0 },
    @{ label = '3:4';  val = 3.0 / 4.0 },
    @{ label = '4:3';  val = 4.0 / 3.0 },
    @{ label = '9:16'; val = 9.0 / 16.0 },
    @{ label = '16:9'; val = 16.0 / 9.0 },
    @{ label = '2:3';  val = 2.0 / 3.0 },
    @{ label = '3:2';  val = 3.0 / 2.0 },
    @{ label = '4:5';  val = 4.0 / 5.0 },
    @{ label = '5:4';  val = 5.0 / 4.0 },
    @{ label = '21:9'; val = 21.0 / 9.0 },
    @{ label = '4:1';  val = 4.0 },
    @{ label = '1:4';  val = 0.25 },
    @{ label = '8:1';  val = 8.0 },
    @{ label = '1:8';  val = 0.125 }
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
        aspect      = $best.label
        aspect_val  = [math]::Round($best.val, 4)
        diff_pct    = [math]::Round($bestDiff * 100.0, 2)
    }
}

function Convert-ToUploadRgbJpg([string]$srcPath, [string]$dstPath, [int]$quality) {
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
        $fmt = $src.PixelFormat.ToString()
        $bmp = New-Object System.Drawing.Bitmap($w, $h, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
        try {
            $g = [System.Drawing.Graphics]::FromImage($bmp)
            try {
                $g.Clear([System.Drawing.Color]::White)
                $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $g.DrawImage($src, 0, 0, $w, $h)
            } finally {
                $g.Dispose()
            }
            $bmp.Save($dstPath, $jpgCodec, $encParams)
        } finally {
            $bmp.Dispose()
        }

        $outFile = Get-Item -LiteralPath $dstPath
        $ratio = [math]::Round($w / [double]$h, 4)
        $matched = Get-ClosestFlowAspect $ratio
        return [ordered]@{
            source_path    = $srcPath
            upload_path    = $dstPath
            file_name      = [System.IO.Path]::GetFileName($srcPath)
            width          = $w
            height         = $h
            ratio          = $ratio
            matched_aspect = $matched.aspect
            aspect_diff_pct = $matched.diff_pct
            pixel_format   = $fmt
            upload_mb      = [math]::Round($outFile.Length / 1MB, 2)
        }
    } finally {
        $src.Dispose()
    }
}

$imgExts = @('.png', '.jpg', '.jpeg', '.webp', '.bmp')

function Classify-FileRole([string]$baseName) {
    if ($baseName -match '套版结果|output|result|_swap|_out') { return 'output_ignore' }
    if ($baseName -match '原渲染|渲染图|底图|场景|模板|套版底|base|render|scene|template|hero') { return 'base' }
    if ($baseName -match '替换|产品|商品|白底|sku|product|variant|color|item') { return 'product' }
    return 'unknown'
}

# Discover folders containing images (either InputDir itself, or its subdirectories)
$candidateDirs = @()
$rootImgs = Get-ChildItem -LiteralPath $InputDir -File | Where-Object { $imgExts -contains $_.Extension.ToLowerInvariant() }
if ($rootImgs.Count -gt 0) {
    $candidateDirs += (Get-Item -LiteralPath $InputDir)
}
$subDirs = Get-ChildItem -LiteralPath $InputDir -Directory | Sort-Object Name
foreach ($sd in $subDirs) {
    $imgs = Get-ChildItem -LiteralPath $sd.FullName -File | Where-Object { $imgExts -contains $_.Extension.ToLowerInvariant() }
    if ($imgs.Count -gt 0) {
        $candidateDirs += $sd
    }
}

$groups = @()
$groupIdx = 0

foreach ($dir in $candidateDirs) {
    $groupIdx++
    $imgs = Get-ChildItem -LiteralPath $dir.FullName -File |
        Where-Object { $imgExts -contains $_.Extension.ToLowerInvariant() } |
        Sort-Object Name

    $bases = @()
    $products = @()
    $unknowns = @()

    $imgIdx = 0
    foreach ($f in $imgs) {
        $role = Classify-FileRole $f.BaseName
        if ($role -eq 'output_ignore') { continue }

        $imgIdx++
        $safeOut = Join-Path $WorkDir ("g{0}_{1}_{2}.jpg" -f $groupIdx, $role, $imgIdx)
        $meta = Convert-ToUploadRgbJpg -srcPath $f.FullName -dstPath $safeOut -quality $JpegQuality
        $meta['detected_role'] = $role

        if ($role -eq 'base') { $bases += $meta }
        elseif ($role -eq 'product') { $products += $meta }
        else { $unknowns += $meta }
    }

    $groups += [ordered]@{
        group_index = $groupIdx
        folder_name = $dir.Name
        folder_path = $dir.FullName
        bases       = $bases
        products    = $products
        unknowns    = $unknowns
    }
}

$result = [ordered]@{
    status    = 'ok'
    input_dir = $InputDir
    work_dir  = $WorkDir
    groups    = $groups
}

$result | ConvertTo-Json -Depth 6
