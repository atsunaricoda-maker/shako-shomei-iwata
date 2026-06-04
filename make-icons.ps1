# PWA icon (PNG) generator for the shako-shomei tool.
# Draws the same design as icon.svg using System.Drawing and writes PNGs.
# Run: Add-Type -AssemblyName System.Drawing; & .\make-icons.ps1
# (System.Drawing must be loaded by the caller BEFORE this file is parsed,
#  because [type] literals are resolved at parse time.)
$dir = "C:\Users\PC_User\Desktop\shako-shomei-iwata"

function New-RoundRect($x, $y, $w, $h, $r) {
  $p = [System.Drawing.Drawing2D.GraphicsPath]::new()
  $d = $r * 2
  $p.AddArc($x, $y, $d, $d, 180, 90)
  $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
  $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $p.CloseFigure()
  return $p
}

function Make-Icon($s, $path) {
  $bmp = [System.Drawing.Bitmap]::new($s, $s)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $k = $s / 512.0

  # background: navy gradient rounded square
  $rectF = [System.Drawing.RectangleF]::new(0, 0, $s, $s)
  $c1 = [System.Drawing.Color]::FromArgb(27, 79, 134)
  $c2 = [System.Drawing.Color]::FromArgb(14, 44, 74)
  $grad = [System.Drawing.Drawing2D.LinearGradientBrush]::new($rectF, $c1, $c2, 90.0)
  $bg = New-RoundRect 0 0 $s $s (115 * $k)
  $g.FillPath($grad, $bg)

  $white = [System.Drawing.Brushes]::White
  $navy = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(21, 64, 107))

  # document
  $doc = New-RoundRect (150 * $k) (78 * $k) (212 * $k) (246 * $k) (16 * $k)
  $g.FillPath($white, $doc)
  $rows = @(@(182, 119, 148), @(182, 159, 148), @(182, 199, 100))
  foreach ($ln in $rows) {
    $lp = New-RoundRect ($ln[0] * $k) ($ln[1] * $k) ($ln[2] * $k) (14 * $k) (7 * $k)
    $g.FillPath($navy, $lp)
  }

  # orange check mark
  $pen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(232, 130, 26), [single](22 * $k))
  $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
  $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
  $check = [System.Drawing.PointF[]]@(
    [System.Drawing.PointF]::new([single](194 * $k), [single](258 * $k)),
    [System.Drawing.PointF]::new([single](222 * $k), [single](286 * $k)),
    [System.Drawing.PointF]::new([single](276 * $k), [single](222 * $k))
  )
  $g.DrawLines($pen, $check)

  # car: cabin + body + wheels
  $cab = [System.Drawing.PointF[]]@(
    [System.Drawing.PointF]::new([single](174 * $k), [single](388 * $k)),
    [System.Drawing.PointF]::new([single](196 * $k), [single](356 * $k)),
    [System.Drawing.PointF]::new([single](316 * $k), [single](356 * $k)),
    [System.Drawing.PointF]::new([single](338 * $k), [single](388 * $k))
  )
  $g.FillPolygon($white, $cab)
  $body = New-RoundRect (120 * $k) (384 * $k) (272 * $k) (58 * $k) (24 * $k)
  $g.FillPath($white, $body)
  $wheels = @(@(188, 440), @(324, 440))
  foreach ($wl in $wheels) {
    $g.FillEllipse($navy, [single]($wl[0] * $k - 28 * $k), [single]($wl[1] * $k - 28 * $k), [single](56 * $k), [single](56 * $k))
    $g.FillEllipse($white, [single]($wl[0] * $k - 12 * $k), [single]($wl[1] * $k - 12 * $k), [single](24 * $k), [single](24 * $k))
  }

  $g.Dispose()
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  Write-Output ("saved: " + $path + " (" + $s + "px)")
}

Make-Icon 512 ($dir + "\icon-512.png")
Make-Icon 192 ($dir + "\icon-192.png")
Make-Icon 180 ($dir + "\apple-touch-icon.png")
Write-Output "done"
