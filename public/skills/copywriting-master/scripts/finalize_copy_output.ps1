<#
.SYNOPSIS
    Finalizes a nano3 localized-copy output image to match the EXACT pixel dimensions
    of the original image (unpadding if prepared with pad_horizontal/pad_vertical, or
    center-fitting if direct_fit), saves it cleanly in the original file format, and
    generates a zoomed text-inspection crop PNG for visual QA.

.PARAMETER OriginalPath
    Path to the original source image (exact target W x H).

.PARAMETER GeneratedPath
    Path to the image produced by gflow_generate_image (or gflow_upscale_image).

.PARAMETER FinalOutPath
    Path to write the exact-dimension finalized delivery image.

.PARAMETER RoiNorm
    Normalized ROI "x,y,w,h" from prepare_copy_inputs.ps1 (default "0,0,1,1").

.PARAMETER CropOutPath
    Optional path to write a zoomed inspection crop PNG (e.g. top headline/text area).

.PARAMETER CropBox
    Normalized crop box "x,y,w,h" inside the finalized image. Default "0,0,1,0.45".
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$OriginalPath,

    [Parameter(Mandatory = $true)]
    [string]$GeneratedPath,

    [Parameter(Mandatory = $true)]
    [string]$FinalOutPath,

    [string]$RoiNorm = '0,0,1,1',

    [string]$CropOutPath = '',

    [string]$CropBox = '0,0,1,0.45',

    [int]$JpegQuality = 95
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

if (-not (Test-Path -LiteralPath $OriginalPath)) { throw "OriginalPath not found: $OriginalPath" }
if (-not (Test-Path -LiteralPath $GeneratedPath)) { throw "GeneratedPath not found: $GeneratedPath" }

$origImg = [System.Drawing.Image]::FromFile($OriginalPath)
$genImg  = [System.Drawing.Image]::FromFile($GeneratedPath)

try {
    $ow = $origImg.Width
    $oh = $origImg.Height
    $gw = $genImg.Width
    $gh = $genImg.Height

    $roiParts = $RoiNorm.Split(',') | ForEach-Object { [double]$_.Trim() }
    if ($roiParts.Count -ne 4) { throw "RoiNorm must be 'x,y,w,h'" }

    # Extract ROI from generated image
    $rx = [double]$gw * $roiParts[0]
    $ry = [double]$gh * $roiParts[1]
    $rw = [double]$gw * $roiParts[2]
    $rh = [double]$gh * $roiParts[3]

    # Maintain exact aspect ratio when resampling ROI -> (ow, oh) by minimal center-fit inside ROI
    $origRatio = $ow / [double]$oh
    $roiRatio  = $rw / [double]$rh
    $srcX = $rx; $srcY = $ry; $srcW = $rw; $srcH = $rh

    if ([math]::Abs($roiRatio - $origRatio) / $origRatio -gt 0.001) {
        if ($roiRatio -gt $origRatio) {
            # ROI slightly wider -> trim minimal left/right equally
            $newW = $rh * $origRatio
            $srcX = $rx + ($rw - $newW) / 2.0
            $srcW = $newW
        } else {
            # ROI slightly taller -> trim minimal top/bottom equally
            $newH = $rw / $origRatio
            $srcY = $ry + ($rh - $newH) / 2.0
            $srcH = $newH
        }
    }

    $outParent = Split-Path -Parent $FinalOutPath
    if ($outParent) { New-Item -ItemType Directory -Force -Path $outParent | Out-Null }

    $finalBmp = New-Object System.Drawing.Bitmap($ow, $oh, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
    try {
        $g = [System.Drawing.Graphics]::FromImage($finalBmp)
        try {
            $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
            $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
            $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

            $dstRect = New-Object System.Drawing.RectangleF(0, 0, [float]$ow, [float]$oh)
            $srcRect = New-Object System.Drawing.RectangleF([float]$srcX, [float]$srcY, [float]$srcW, [float]$srcH)
            $g.DrawImage($genImg, $dstRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)
        } finally {
            $g.Dispose()
        }

        $ext = [System.IO.Path]::GetExtension($FinalOutPath).ToLowerInvariant()
        if ($ext -eq '.jpg' -or $ext -eq '.jpeg') {
            $jpgCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() |
                Where-Object { $_.MimeType -eq 'image/jpeg' } | Select-Object -First 1
            $encParams = New-Object System.Drawing.Imaging.EncoderParameters(1)
            $encParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter(
                [System.Drawing.Imaging.Encoder]::Quality, [long]$JpegQuality
            )
            $finalBmp.Save($FinalOutPath, $jpgCodec, $encParams)
        } else {
            $finalBmp.Save($FinalOutPath, [System.Drawing.Imaging.ImageFormat]::Png)
        }

        # Optional zoomed inspection crop
        $cropSaved = $null
        if ($CropOutPath) {
            $cParts = $CropBox.Split(',') | ForEach-Object { [double]$_.Trim() }
            if ($cParts.Count -eq 4) {
                $cx = [math]::Max(0, [int][math]::Floor($ow * $cParts[0]))
                $cy = [math]::Max(0, [int][math]::Floor($oh * $cParts[1]))
                $cw = [math]::Min($ow - $cx, [int][math]::Ceiling($ow * $cParts[2]))
                $ch = [math]::Min($oh - $cy, [int][math]::Ceiling($oh * $cParts[3]))

                $cParent = Split-Path -Parent $CropOutPath
                if ($cParent) { New-Item -ItemType Directory -Force -Path $cParent | Out-Null }

                $cropBmp = New-Object System.Drawing.Bitmap($cw, $ch, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
                try {
                    $gc = [System.Drawing.Graphics]::FromImage($cropBmp)
                    try {
                        $gc.DrawImage(
                            $finalBmp,
                            (New-Object System.Drawing.Rectangle(0, 0, $cw, $ch)),
                            (New-Object System.Drawing.Rectangle($cx, $cy, $cw, $ch)),
                            [System.Drawing.GraphicsUnit]::Pixel
                        )
                    } finally {
                        $gc.Dispose()
                    }
                    $cropBmp.Save($CropOutPath, [System.Drawing.Imaging.ImageFormat]::Png)
                    $cropSaved = $CropOutPath
                } finally {
                    $cropBmp.Dispose()
                }
            }
        }

        $outFi = Get-Item -LiteralPath $FinalOutPath
        $scaleRatio = [math]::Round($ow / [double]$srcW, 2)
        $report = [ordered]@{
            status            = 'exact_match'
            orig_width        = $ow
            orig_height       = $oh
            gen_width         = $gw
            gen_height        = $gh
            final_width       = $finalBmp.Width
            final_height      = $finalBmp.Height
            exact_size_pass   = ($finalBmp.Width -eq $ow -and $finalBmp.Height -eq $oh)
            upscale_factor    = $scaleRatio
            roi_norm          = $RoiNorm
            final_size_kb     = [math]::Round($outFi.Length / 1KB, 1)
            final_path        = $FinalOutPath
            crop_path         = $cropSaved
        }
        $report | ConvertTo-Json -Depth 4
    } finally {
        $finalBmp.Dispose()
    }
} finally {
    $origImg.Dispose()
    $genImg.Dispose()
}
