# Génère apple-touch-icon.png (icône iPhone de WizardPrice) en style Game Boy Color :
# coque violette, écran de console, « WIZARD » et « PRICE » en lettres pixel dessinées case par case.
# Lancer : powershell -ExecutionPolicy Bypass -File icone.ps1
Add-Type -AssemblyName System.Drawing
$N = 1024
$bmp = New-Object System.Drawing.Bitmap $N, $N
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'None'  # pixels nets
function C($hex, $a = 255) { [System.Drawing.Color]::FromArgb($a, [Convert]::ToInt32($hex.Substring(0,2),16), [Convert]::ToInt32($hex.Substring(2,2),16), [Convert]::ToInt32($hex.Substring(4,2),16)) }
function B($hex, $a = 255) { New-Object System.Drawing.SolidBrush (C $hex $a) }
$ink = '1b1430'

# coque violette avec grain en points (iOS arrondit lui-même les coins)
$g.FillRectangle((B '4a2380'), 0, 0, $N, $N)
for ($y = 12; $y -lt $N; $y += 24) { for ($x = 12; $x -lt $N; $x += 24) { $g.FillRectangle((B 'ffffff' 22), $x, $y, 4, 4) } }

# écran de la console : cadre gris foncé, coin bas-droit arrondi, ombre en escalier
function Cadre($x, $y, $w, $h, $r) {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $p.AddLine($x, $y, $x + $w, $y); $p.AddLine($x + $w, $y, $x + $w, $y + $h - $r)
  $p.AddArc($x + $w - 2 * $r, $y + $h - 2 * $r, 2 * $r, 2 * $r, 0, 90)
  $p.AddLine($x + $w - $r, $y + $h, $x, $y + $h); $p.CloseFigure(); $p
}
$g.SmoothingMode = 'AntiAlias'
$g.FillPath((B $ink), (Cadre 108 168 840 680 90))          # ombre
$g.FillPath((B $ink), (Cadre 76 136 840 680 90))           # bord noir
$g.FillPath((B '2b2b40'), (Cadre 92 152 808 648 76))       # cadre gris
$g.SmoothingMode = 'None'
$g.FillRectangle((B 'e0245e'), 132, 190, 26, 26)           # LED rouge
$g.FillRectangle((B 'e0245e' 70), 124, 182, 42, 42)
$g.FillRectangle((B $ink), 136, 248, 728, 500)             # bord de l'écran
$g.FillRectangle((B 'f6f1da'), 146, 258, 708, 480)         # écran crème

# police pixel 5x7
$F = @{
  W = '10001','10001','10001','10101','10101','11011','10001'
  I = '11111','00100','00100','00100','00100','00100','11111'
  Z = '11111','00001','00010','00100','01000','10000','11111'
  A = '01110','10001','10001','11111','10001','10001','10001'
  R = '11110','10001','10001','11110','10100','10010','10001'
  D = '11110','10001','10001','10001','10001','10001','11110'
  P = '11110','10001','10001','11110','10000','10000','10000'
  C = '01111','10000','10000','10000','10000','10000','01111'
  E = '11111','10000','10000','11110','10000','10000','11111'
}
function Mot($mot, $s, $y, $couleurs, $ombre, $d) {
  $larg = ($mot.Length * 6 - 1) * $s; $x0 = [int](500 - $larg / 2)
  foreach ($passe in 'ombre', 'lettre') {
    for ($i = 0; $i -lt $mot.Length; $i++) {
      $glyphe = $F[[string]$mot[$i]]
      $brosse = if ($passe -eq 'ombre') { B $ombre } else { B $couleurs[$i % $couleurs.Count] }
      $dx = if ($passe -eq 'ombre') { $d } else { 0 }
      for ($r = 0; $r -lt 7; $r++) { for ($c = 0; $c -lt 5; $c++) {
        if ($glyphe[$r][$c] -eq '1') { $g.FillRectangle($brosse, $x0 + ($i * 6 + $c) * $s + $dx, $y + $r * $s + $dx, $s, $s) }
      } }
    }
  }
}
Mot 'WIZARD' 19 330 @('4a2380') 'c9b8ef' 6
Mot 'PRICE' 16 528 @('e0245e', 'b06cff', '5fd068', 'ffd23f', '3a86ff') $ink 5

$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
# iOS attend 180 px ; on réduit depuis 1024
$petit = New-Object System.Drawing.Bitmap 180, 180
$g2 = [System.Drawing.Graphics]::FromImage($petit); $g2.InterpolationMode = 'HighQualityBicubic'
$g2.DrawImage($bmp, 0, 0, 180, 180)
$petit.Save((Join-Path $dir 'apple-touch-icon.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Save((Join-Path $dir 'icone-1024.png'), [System.Drawing.Imaging.ImageFormat]::Png)
'ok'
