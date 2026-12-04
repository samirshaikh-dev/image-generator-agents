Add-Type -AssemblyName System.Drawing

$src = "C:\Users\sufiy\.gemini\antigravity\brain\c5c0b6f8-6384-4e96-ae3b-35cdc4f4a52a\meelte_indian_street_banner_v3_1796211322139.jpg"
$rawDir = "outputs\MEE-2026-0014\raw"
$finalDir = "outputs\MEE-2026-0014\final"
$reviewDir = "outputs\MEE-2026-0014\reviews"

New-Item -ItemType Directory -Force -Path $rawDir | Out-Null
New-Item -ItemType Directory -Force -Path $finalDir | Out-Null
New-Item -ItemType Directory -Force -Path $reviewDir | Out-Null

$rawDest = Join-Path $rawDir "banner-landscape-v1.jpg"
Copy-Item -Path $src -Destination $rawDest -Force

$rawImg = [System.Drawing.Image]::FromFile((Resolve-Path $rawDest).Path)
$rawW = $rawImg.Width
$rawH = $rawImg.Height
$rawImg.Dispose()

$rawSize = (Get-Item $rawDest).Length
$rawHash = (Get-FileHash -Path $rawDest -Algorithm SHA256).Hash

Write-Host "Raw v1: Width=$rawW Height=$rawH Size=$rawSize Hash=$rawHash"

function Resize-ImageCenterCrop {
    param(
        [string]$sourcePath,
        [string]$destPath,
        [int]$targetWidth,
        [int]$targetHeight
    )

    $srcImg = [System.Drawing.Image]::FromFile((Resolve-Path $sourcePath).Path)
    $srcW = $srcImg.Width
    $srcH = $srcImg.Height

    $scaleW = [double]$targetWidth / $srcW
    $scaleH = [double]$targetHeight / $srcH
    $scale = [Math]::Max($scaleW, $scaleH)

    $newW = [int][Math]::Round($srcW * $scale)
    $newH = [int][Math]::Round($srcH * $scale)

    $cropX = [int][Math]::Round(($newW - $targetWidth) / 2)
    $cropY = [int][Math]::Round(($newH - $targetHeight) / 2)

    $destBmp = New-Object System.Drawing.Bitmap($targetWidth, $targetHeight)
    $graphics = [System.Drawing.Graphics]::FromImage($destBmp)
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality

    $destRect = New-Object System.Drawing.Rectangle(0, 0, $targetWidth, $targetHeight)
    $srcRect = New-Object System.Drawing.Rectangle([int]($cropX / $scale), [int]($cropY / $scale), [int]($targetWidth / $scale), [int]($targetHeight / $scale))

    $graphics.DrawImage($srcImg, $destRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)

    $encoder = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.FormatDescription -eq "JPEG" }
    $encoderParams = New-Object System.Drawing.Imaging.EncoderParameters(1)
    $encoderParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]95)

    $destBmp.Save($destPath, $encoder, $encoderParams)

    $graphics.Dispose()
    $destBmp.Dispose()
    $srcImg.Dispose()
}

$final1920 = Join-Path $finalDir "MEE-2026-0014_banner-landscape_1920x1080_v1_final.jpg"
Resize-ImageCenterCrop -sourcePath $rawDest -destPath $final1920 -targetWidth 1920 -targetHeight 1080

$final1200 = Join-Path $finalDir "MEE-2026-0014_cover-web_1200x630_v1.jpg"
Resize-ImageCenterCrop -sourcePath $rawDest -destPath $final1200 -targetWidth 1200 -targetHeight 630

$file1920 = Get-Item $final1920
$hash1920 = (Get-FileHash -Path $final1920 -Algorithm SHA256).Hash
$file1200 = Get-Item $final1200

Write-Host "Final 1920x1080: Size=$($file1920.Length) Hash=$hash1920"
Write-Host "Final 1200x630: Size=$($file1200.Length)"
