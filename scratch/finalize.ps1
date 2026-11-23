Add-Type -AssemblyName System.Drawing

$rawPath = "outputs\MEE-2026-0011\raw\banner-landscape-v1.jpg"
$finalDir = "outputs\MEE-2026-0011\final"

# Function to resize and crop with high quality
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

    # Calculate scale to cover target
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

    # Save as JPEG with high quality (95%)
    $encoder = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.FormatDescription -eq "JPEG" }
    $encoderParams = New-Object System.Drawing.Imaging.EncoderParameters(1)
    $encoderParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]95)

    $destBmp.Save($destPath, $encoder, $encoderParams)

    $graphics.Dispose()
    $destBmp.Dispose()
    $srcImg.Dispose()
}

$final1920 = Join-Path $finalDir "MEE-2026-0011_banner-landscape_1920x1080_v1_final.jpg"
Resize-ImageCenterCrop -sourcePath $rawPath -destPath $final1920 -targetWidth 1920 -targetHeight 1080

$final1200 = Join-Path $finalDir "MEE-2026-0011_cover-web_1200x630_v1.jpg"
Resize-ImageCenterCrop -sourcePath $rawPath -destPath $final1200 -targetWidth 1200 -targetHeight 630

$file1920 = Get-Item $final1920
$hash1920 = (Get-FileHash -Path $final1920 -Algorithm SHA256).Hash
$file1200 = Get-Item $final1200

Write-Host "1920x1080: Size=$($file1920.Length) Hash=$hash1920"
Write-Host "1200x630: Size=$($file1200.Length)"
