# The official Windows Nginx build has no image_filter module,
# so we pre-rotate the PNG 180 degrees using .NET (System.Drawing)
# and Nginx just serves the resulting file.
# Re-run this script every time you change sample.png.

Add-Type -AssemblyName System.Drawing

$src = "C:\nginx\html\images\sample.png"
$dst = "C:\nginx\html\images\sample_rotated.png"

if (-not (Test-Path $src)) {
    Write-Warning "File $src not found - put a PNG image there and run this script again"
    return
}

$img = [System.Drawing.Image]::FromFile($src)
$img.RotateFlip([System.Drawing.RotateFlipType]::Rotate180FlipNone)
$img.Save($dst, [System.Drawing.Imaging.ImageFormat]::Png)
$img.Dispose()

Write-Host "Done: $dst (rotated 180 degrees)"
