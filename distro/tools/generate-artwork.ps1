$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = Join-Path $PSScriptRoot '../config/includes.chroot/usr/share/mopsos'
$sourcePath = Join-Path $root 'source-logo.jpeg'
$source = [System.Drawing.Bitmap]::new($sourcePath)
try {
    if ($source.Width -ne 1024 -or $source.Height -ne 1024) {
        throw 'Expected a 1024 × 1024 source image.'
    }
    $full = [System.Drawing.Bitmap]::new(475, 645, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    for ($y = 0; $y -lt 645; $y++) {
        for ($x = 0; $x -lt 475; $x++) {
            $p = $source.GetPixel(($x + 275), ($y + 195))
            $light = (0.299 * $p.R + 0.587 * $p.G + 0.114 * $p.B)
            $alpha = [int][Math]::Max(0, [Math]::Min(255, (($light - 35) * 255 / 195)))
            $full.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($alpha, 255, 255, 255))
        }
    }
    function Save-ScaledLogo {
        param([System.Drawing.Image]$Image, [string]$Path, [int]$Width, [int]$Height)
        $bitmap = [System.Drawing.Bitmap]::new($Width, $Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
        try {
            $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $graphics.DrawImage($Image, 0, 0, $Width, $Height)
            $bitmap.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
        } finally { $graphics.Dispose(); $bitmap.Dispose() }
    }
    $full.Save((Join-Path $root 'splash.png'), [System.Drawing.Imaging.ImageFormat]::Png)
    $icon = $full.Clone([System.Drawing.Rectangle]::new(15, 5, 445, 445), [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    try { Save-ScaledLogo $icon (Join-Path $root 'logo.png') 256 256 } finally { $icon.Dispose() }

    function Save-MopsWallpaper {
        param([string]$Name, [int]$CenterX, [int]$CenterY, [int]$LogoHeight)
        $canvas = [System.Drawing.Bitmap]::new(1920, 1080)
        $g = [System.Drawing.Graphics]::FromImage($canvas)
        $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
        try {
            $g.Clear([System.Drawing.Color]::FromArgb(9, 13, 21))
            $path.AddEllipse(($CenterX - 750), ($CenterY - 600), 1500, 1200)
            $brush = [System.Drawing.Drawing2D.PathGradientBrush]::new($path)
            try {
                $brush.CenterPoint = [System.Drawing.PointF]::new($CenterX, $CenterY)
                $brush.CenterColor = [System.Drawing.Color]::FromArgb(32, 45, 66)
                $brush.SurroundColors = @([System.Drawing.Color]::FromArgb(9, 13, 21))
                $g.FillPath($brush, $path)
            } finally { $brush.Dispose() }
            $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $logoWidth = [int]($LogoHeight * $full.Width / $full.Height)
            $g.DrawImage($full, ($CenterX - [int]($logoWidth / 2)), ($CenterY - [int]($LogoHeight / 2)), $logoWidth, $LogoHeight)
            $canvas.Save((Join-Path $root $Name), [System.Drawing.Imaging.ImageFormat]::Png)
        } finally { $path.Dispose(); $g.Dispose(); $canvas.Dispose() }
    }
    Save-MopsWallpaper 'wallpaper.png' 960 520 530
    Save-MopsWallpaper 'grub-background.png' 1470 520 480
} finally {
    if ($null -ne $full) { $full.Dispose() }
    $source.Dispose()
}
