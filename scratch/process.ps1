Add-Type -AssemblyName System.Drawing

$src = "C:\Users\sufiy\.gemini\antigravity\brain\c5c0b6f8-6384-4e96-ae3b-35cdc4f4a52a\indian_shop_customer_interaction_1795428331026.jpg"
$rawDest = "outputs\MEE-2026-0011\raw\banner-landscape-v1.jpg"

New-Item -ItemType Directory -Force -Path "outputs\MEE-2026-0011\raw" | Out-Null
New-Item -ItemType Directory -Force -Path "outputs\MEE-2026-0011\final" | Out-Null
New-Item -ItemType Directory -Force -Path "outputs\MEE-2026-0011\reviews" | Out-Null

Copy-Item -Path $src -Destination $rawDest -Force

$img = [System.Drawing.Image]::FromFile((Resolve-Path $rawDest).Path)
$w = $img.Width
$h = $img.Height
$img.Dispose()

$file = Get-Item $rawDest
$hash = (Get-FileHash -Path $rawDest -Algorithm SHA256).Hash

Write-Host "Width: $w"
Write-Host "Height: $h"
Write-Host "Size: $($file.Length)"
Write-Host "Hash: $hash"
