<#
.SYNOPSIS
    Audits a generated SKU replacement image against its original base render:
    - Verifies exact pixel dimensions & aspect ratio match (flags if deviation > MaxRatioDiffPct)
    - Generates a 100% zoomed center/custom-region crop PNG for visual QA of fine product details
    - Optionally copies the output image to the final delivery path

.PARAMETER BaseRenderPath
    Path to the original base render image.

.PARAMETER OutputImagePath
    Path to the newly generated SKU replacement image.

.PARAMETER CropOutPath
    Path to write the 100% zoomed product crop PNG for visual inspection.

.PARAMETER CopyToPath
    Optional destination path to save the delivery image (e.g., inside the user's input folder).

.PARAMETER CropBox
    Optional normalized crop box "x,y,w,h" in range [0..1], e.g. "0.1,0.3,0.8,0.4".
    Defaults to "0.10,0.20,0.80,0.60" (covers central 80%x60% product hero region).

.PARAMETER MaxRatioDiffPct
    Maximum allowed aspect ratio percentage deviation from BaseRenderPath. Default: 2.0.
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$BaseRenderPath,

    [Parameter(Mandatory = $true)]
    [string]$OutputImagePath,

    [Parameter(Mandatory = $true)]
    [string]$CropOutPath,

    [string]$CopyToPath = '',

    [string]$CropBox = '0.10,0.20,0.80,0.60',

    [double]$MaxRatioDiffPct = 2.0
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

if (-not (Test-Path -LiteralPath $BaseRenderPath)) { throw "BaseRenderPath not found: $BaseRenderPath" }
if (-not (Test-Path -LiteralPath $OutputImagePath)) { throw "OutputImagePath not found: $OutputImagePath" }

$baseImg = [System.Drawing.Image]::FromFile($BaseRenderPath)
$outImg  = [System.Drawing.Image]::FromFile($OutputImagePath)

try {
    $bw = $baseImg.Width; $bh = $baseImg.Height
    $ow = $outImg.Width;  $oh = $outImg.Height
    $bRatio = $bw / [double]$bh
    $oRatio = $ow / [double]$oh
    $diffPct = [math]::Round(([math]::Abs($oRatio - $bRatio) / $bRatio) * 100.0, 2)
    $ratioPass = ($diffPct -le $MaxRatioDiffPct)

    $parts = $CropBox.Split(',') | ForEach-Object { [double]$_.Trim() }
    if ($parts.Count -ne 4) { throw "CropBox must be 'x,y,w,h' normalized floats." }

    $cx = [math]::Max(0, [int][math]::Floor($ow * $parts[0]))
    $cy = [math]::Max(0, [int][math]::Floor($oh * $parts[1]))
    $cw = [math]::Min($ow - $cx, [int][math]::Ceiling($ow * $parts[2]))
    $ch = [math]::Min($oh - $cy, [int][math]::Ceiling($oh * $parts[3]))

    $cropParent = Split-Path -Parent $CropOutPath
    if ($cropParent) { New-Item -ItemType Directory -Force -Path $cropParent | Out-Null }

    $cropBmp = New-Object System.Drawing.Bitmap($cw, $ch)
    try {
        $g = [System.Drawing.Graphics]::FromImage($cropBmp)
        try {
            $dstRect = New-Object System.Drawing.Rectangle(0, 0, $cw, $ch)
            $srcRect = New-Object System.Drawing.Rectangle($cx, $cy, $cw, $ch)
            $g.DrawImage($outImg, $dstRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)
        } finally {
            $g.Dispose()
        }
        $cropBmp.Save($CropOutPath, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $cropBmp.Dispose()
    }

    $copied = $false
    if ($CopyToPath) {
        $copyParent = Split-Path -Parent $CopyToPath
        if ($copyParent) { New-Item -ItemType Directory -Force -Path $copyParent | Out-Null }
        Copy-Item -LiteralPath $OutputImagePath -Destination $CopyToPath -Force
        $copied = $true
    }

    $outFi = Get-Item -LiteralPath $OutputImagePath
    $report = [ordered]@{
        status           = if ($ratioPass) { 'pass_metrics' } else { 'fail_ratio' }
        base_width       = $bw
        base_height      = $bh
        base_ratio       = [math]::Round($bRatio, 4)
        output_width     = $ow
        output_height    = $oh
        output_ratio     = [math]::Round($oRatio, 4)
        ratio_diff_pct   = $diffPct
        ratio_pass       = $ratioPass
        output_size_kb   = [math]::Round($outFi.Length / 1KB, 1)
        crop_path        = $CropOutPath
        copied_to        = if ($copied) { $CopyToPath } else { $null }
    }
    $report | ConvertTo-Json -Depth 4
} finally {
    $baseImg.Dispose()
    $outImg.Dispose()
}
