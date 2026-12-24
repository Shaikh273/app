$ErrorActionPreference = "Stop"
$assetsPath = Join-Path $PSScriptRoot "..\assets"
$outputPath = Join-Path $PSScriptRoot "..\my-portrait.js"
$extensions = @(".png", ".jpg", ".jpeg", ".webp", ".gif")
$images = @(Get-ChildItem -LiteralPath $assetsPath -File | Where-Object { $extensions -contains $_.Extension.ToLowerInvariant() } | Sort-Object Name)
if ($images.Count -eq 0) {
  throw "No supported image files were found in $assetsPath"
}
$entries = foreach ($file in $images) {
  $mime = switch ($file.Extension.ToLowerInvariant()) {
    ".png" { "image/png" }
    ".jpg" { "image/jpeg" }
    ".jpeg" { "image/jpeg" }
    ".webp" { "image/webp" }
    ".gif" { "image/gif" }
  }
  $encoded = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($file.FullName))
  '  "data:' + $mime + ';base64,' + $encoded + '"'
}
$body = "// Generated from image files in assets by tools/build-asset-gallery.ps1.`n" + "window.PORTRAIT_SOURCES = [`n" + ($entries -join ",`n") + "`n];`n"
[System.IO.File]::WriteAllText($outputPath, $body, [System.Text.UTF8Encoding]::new($false))
Write-Host "Embedded $($images.Count) image(s) from assets into my-portrait.js."