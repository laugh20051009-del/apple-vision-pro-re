Add-Type -AssemblyName System.Drawing

$assetDir = Join-Path (Get-Location) "assets"
if (-not (Test-Path $assetDir)) {
  New-Item -ItemType Directory -Path $assetDir | Out-Null
}

function New-Bitmap($name, $width, $height, [scriptblock]$paint) {
  $bitmap = New-Object System.Drawing.Bitmap $width, $height
  $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
  $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  & $paint $graphics $width $height
  $path = Join-Path $assetDir $name
  $bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $graphics.Dispose()
  $bitmap.Dispose()
  Write-Output $path
}

function New-LinearBrush($w, $h, $c1, $c2) {
  return New-Object System.Drawing.Drawing2D.LinearGradientBrush `
    ([System.Drawing.PointF]::new(0, 0)),
    ([System.Drawing.PointF]::new($w, $h)),
    ([System.Drawing.ColorTranslator]::FromHtml($c1)),
    ([System.Drawing.ColorTranslator]::FromHtml($c2))
}

function Fill-EllipseGlow($g, $x, $y, $w, $h, $color, $alpha) {
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $path.AddEllipse($x, $y, $w, $h)
  $brush = New-Object System.Drawing.Drawing2D.PathGradientBrush $path
  $brush.CenterColor = [System.Drawing.Color]::FromArgb($alpha, [System.Drawing.ColorTranslator]::FromHtml($color))
  $brush.SurroundColors = @([System.Drawing.Color]::FromArgb(0, [System.Drawing.ColorTranslator]::FromHtml($color)))
  $g.FillPath($brush, $path)
  $brush.Dispose()
  $path.Dispose()
}

New-Bitmap "generated-spatial-backdrop.png" 1800 1200 {
  param($g, $w, $h)
  $bg = New-LinearBrush $w $h "#ffffff" "#eaf0fb"
  $g.FillRectangle($bg, 0, 0, $w, $h)
  $bg.Dispose()
  Fill-EllipseGlow $g -160 80 900 520 "#7fb4ff" 90
  Fill-EllipseGlow $g 720 120 900 620 "#b8a5ff" 82
  Fill-EllipseGlow $g 760 600 820 420 "#8ee8f4" 62
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(38, 80, 110, 170)), 2
  for ($i = 0; $i -lt 12; $i++) {
    $rect = New-Object System.Drawing.RectangleF (120 + $i * 110), (130 + [Math]::Sin($i) * 90), 620, 230
    $g.DrawArc($pen, $rect, 192, 130)
  }
  $pen.Dispose()
}

New-Bitmap "generated-tryon-placeholder.png" 1400 900 {
  param($g, $w, $h)
  $bg = New-LinearBrush $w $h "#f8fafc" "#dfe8f4"
  $g.FillRectangle($bg, 0, 0, $w, $h)
  $bg.Dispose()
  Fill-EllipseGlow $g 220 120 920 520 "#ffffff" 150
  Fill-EllipseGlow $g 310 210 760 400 "#76d5ff" 48
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(80, 95, 115, 145)), 3
  $g.DrawEllipse($pen, 520, 250, 360, 430)
  $g.DrawLine($pen, 390, 500, 1010, 500)
  $pen.Dispose()
}

New-Bitmap "generated-align-space.png" 1600 1000 {
  param($g, $w, $h)
  $bg = New-LinearBrush $w $h "#f7f9ff" "#e4ebf7"
  $g.FillRectangle($bg, 0, 0, $w, $h)
  $bg.Dispose()
  Fill-EllipseGlow $g 360 140 820 680 "#ffffff" 160
  Fill-EllipseGlow $g 480 260 640 420 "#8ec7ff" 70
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(32, 40, 85, 145)), 2
  for ($i = 0; $i -lt 16; $i++) {
    $x = 140 + $i * 90
    $g.DrawLine($pen, $x, 0, $w / 2, $h)
  }
  $pen.Dispose()
}

New-Bitmap "generated-room-depth.png" 1600 1000 {
  param($g, $w, $h)
  $bg = New-LinearBrush $w $h "#ffffff" "#e7edf6"
  $g.FillRectangle($bg, 0, 0, $w, $h)
  $bg.Dispose()
  Fill-EllipseGlow $g 90 100 540 420 "#dce9ff" 125
  Fill-EllipseGlow $g 880 160 560 420 "#f7dcec" 82
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(42, 80, 95, 125)), 2
  $g.DrawLine($pen, 0, 640, $w, 640)
  for ($i = -8; $i -le 8; $i++) {
    $g.DrawLine($pen, $w / 2, 640, $w / 2 + $i * 150, $h)
  }
  for ($y = 690; $y -lt $h; $y += 52) {
    $g.DrawLine($pen, 0, $y, $w, $y)
  }
  $pen.Dispose()
}
