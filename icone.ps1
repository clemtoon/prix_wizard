# Génère apple-touch-icon.png (icône iPhone de WizardPrice), même dessin que le logo SVG de index.html.
# Lancer : powershell -ExecutionPolicy Bypass -File icone.ps1
Add-Type -AssemblyName System.Drawing
$N = 1024
$bmp = New-Object System.Drawing.Bitmap $N, $N
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'; $g.InterpolationMode = 'HighQualityBicubic'
function C($hex, $a = 255) { [System.Drawing.Color]::FromArgb($a, [Convert]::ToInt32($hex.Substring(0,2),16), [Convert]::ToInt32($hex.Substring(2,2),16), [Convert]::ToInt32($hex.Substring(4,2),16)) }
function P($x, $y) { New-Object System.Drawing.PointF ([single]$x), ([single]$y) }

# fond : forêt sombre, halo plus clair au centre (iOS arrondit lui-même les coins)
$rect = New-Object System.Drawing.Rectangle 0, 0, $N, $N
$g.FillRectangle((New-Object System.Drawing.Drawing2D.LinearGradientBrush $rect, (C '1d5a48'), (C '06120f'), 90), $rect)
$halo = New-Object System.Drawing.Drawing2D.GraphicsPath
$halo.AddEllipse(-200, 80, $N + 400, 860)
$hb = New-Object System.Drawing.Drawing2D.PathGradientBrush $halo
$hb.CenterColor = C '6fd3b0' 90; $hb.SurroundColors = @((C '06120f' 0))
$g.FillPath($hb, $halo)
# quelques lucioles
$rnd = New-Object System.Random 7
foreach ($i in 1..26) { $r = $rnd.Next(5, 14); $g.FillEllipse((New-Object System.Drawing.SolidBrush (C 'bff7a8' $rnd.Next(60, 170))), $rnd.Next(30, $N - 30), $rnd.Next(30, $N - 30), $r, $r) }

# bannière : coordonnées du logo (viewBox 360x200) agrandies et centrées
$s = 2.65; $ox = ($N - 360 * $s) / 2; $oy = ($N - 200 * $s) / 2 + 10
function Q($x, $y) { P ($ox + $x * $s) ($oy + $y * $s) }
$ban = New-Object System.Drawing.Drawing2D.GraphicsPath
$ban.AddBezier((Q 14 70), (Q 90 18), (Q 230 8), (Q 346 34))
$ban.AddLine((Q 346 34), (Q 334 166))
$ban.AddBezier((Q 334 166), (Q 232 146), (Q 110 156), (Q 26 194))
$ban.CloseFigure()
$ombre = $ban.Clone(); $m = New-Object System.Drawing.Drawing2D.Matrix; $m.Translate(0, 22); $ombre.Transform($m)
$g.FillPath((New-Object System.Drawing.SolidBrush (C '000000' 120)), $ombre)
$g.FillPath((New-Object System.Drawing.SolidBrush (C '0b0b10')), $ban)
$or = New-Object System.Drawing.Drawing2D.LinearGradientBrush $rect, (C 'ffe27a'), (C 'c98a00'), 45
$pen = New-Object System.Drawing.Pen $or, 20; $pen.LineJoin = 'Round'
$g.DrawPath($pen, $ban)

# texte incliné comme le logo
$g.TranslateTransform($ox + 180 * $s, $oy + 100 * $s); $g.RotateTransform(-6)
$fmt = New-Object System.Drawing.StringFormat; $fmt.Alignment = 'Center'; $fmt.LineAlignment = 'Center'
$lettres = New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.Rectangle 0, -120, 10, 200), (C 'c4c0ff'), (C '7a74d1'), 90
$g.DrawString('Wizard', (New-Object System.Drawing.Font 'Georgia', 178, ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)), $lettres, (P 0 -22), $fmt)
$g.DrawString('P R I C E', (New-Object System.Drawing.Font 'Georgia', 64, ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)), (New-Object System.Drawing.SolidBrush (C 'ffcb05')), (P 14 108), $fmt)
$g.ResetTransform()

# étincelle sur le W
$cx = $ox + 96 * $s; $cy = $oy + 62 * $s
$glow = New-Object System.Drawing.Drawing2D.GraphicsPath; $glow.AddEllipse($cx - 110, $cy - 110, 220, 220)
$gb = New-Object System.Drawing.Drawing2D.PathGradientBrush $glow; $gb.CenterColor = C 'ffffff' 230; $gb.SurroundColors = @((C 'ffffff' 0))
$g.FillPath($gb, $glow)
function Etoile($r, $w, $angle) {
  $pts = @(); foreach ($k in 0..7) { $a = ($k * 45 + $angle) * [Math]::PI / 180; $rr = if ($k % 2) { $w } else { $r }; $pts += P ($cx + $rr * [Math]::Sin($a)) ($cy - $rr * [Math]::Cos($a)) }
  $g.FillPolygon((New-Object System.Drawing.SolidBrush (C 'ffffff')), [System.Drawing.PointF[]]$pts)
}
Etoile 125 16 0; Etoile 55 9 45

$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
# iOS attend 180 px ; on réduit depuis 1024 pour un rendu net
$petit = New-Object System.Drawing.Bitmap 180, 180
$g2 = [System.Drawing.Graphics]::FromImage($petit); $g2.InterpolationMode = 'HighQualityBicubic'; $g2.SmoothingMode = 'AntiAlias'
$g2.DrawImage($bmp, 0, 0, 180, 180)
$petit.Save((Join-Path $dir 'apple-touch-icon.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Save((Join-Path $dir 'icone-1024.png'), [System.Drawing.Imaging.ImageFormat]::Png)
'ok'
