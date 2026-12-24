# the desktop icon of one version: a burning crown on a sword, with the version on a ribbon.  usage: emblem.ps1 0.3.0
param([string]$Version)
Add-Type -AssemblyName System.Drawing
$dist = Join-Path $PSScriptRoot '..\dist'; $S = 1024
$b = New-Object Drawing.Bitmap $S, $S; $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAlias'
function C($a, $r, $gg, $bb) { [Drawing.Color]::FromArgb($a, $r, $gg, $bb) }
function Get-Points($l) { ,[Drawing.PointF[]]@(for ($i = 0; $i -lt $l.Count; $i += 2) { New-Object Drawing.PointF $l[$i], $l[$i + 1] }) }
function Get-Fade($y0, $y1, $c0, $c1) { New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.PointF 0, $y0), (New-Object Drawing.PointF 0, $y1), $c0, $c1 }
function Add-Glow($x, $y, $rx, $ry, $c) { $p = New-Object Drawing.Drawing2D.GraphicsPath; $p.AddEllipse($x - $rx, $y - $ry, 2 * $rx, 2 * $ry); $q = New-Object Drawing.Drawing2D.PathGradientBrush $p; $q.CenterColor = $c; $q.SurroundColors = @((C 0 $c.R $c.G $c.B)); $g.FillPath($q, $p) }
function Add-Shape($l, $br, $pen) { $p = Get-Points $l; $g.FillPolygon($br, $p); if ($pen) { $g.DrawPolygon($pen, $p) } }
function Add-Flame($x, $y, $w, $h, $lean, $c0, $c1) {
  $p = New-Object Drawing.Drawing2D.GraphicsPath
  $p.AddBezier($x, $y, $x - $w, $y - $h * 0.1, $x - $w * 0.75, $y - $h * 0.5, $x + $lean, $y - $h)
  $p.AddBezier($x + $lean, $y - $h, $x + $w * 0.15 + $lean * 0.5, $y - $h * 0.62, $x + $w * 1.05, $y - $h * 0.42, $x, $y)
  $g.FillPath((Get-Fade ($y - $h - 2) ($y + 2) $c0 $c1), $p); if ($comic) { $g.DrawPath((New-Object Drawing.Pen (C 255 24 12 10), 14), $p) } }
# rim and field
$g.FillEllipse((Get-Fade 20 1004 (C 255 255 226 150) (C 255 96 54 16)), 20, 20, 984, 984)
$g.FillEllipse((Get-Fade 50 974 (C 255 92 52 18) (C 255 236 178 84)), 50, 50, 924, 924)
$g.FillEllipse((Get-Fade 78 946 (C 255 30 18 30) (C 255 74 16 8)), 78, 78, 868, 868)
$clip = New-Object Drawing.Drawing2D.GraphicsPath; $clip.AddEllipse(78, 78, 868, 868); $g.SetClip($clip)
$comic = [version]$Version -ge [version]'0.6.0'  # since 0.6 the game is drawn like a comic
if ($comic) {
  $g.FillEllipse((Get-Fade 78 946 (C 255 24 116 200) (C 255 120 220 255)), 78, 78, 868, 868)
  $ray = New-Object Drawing.SolidBrush (C 255 255 214 70)
  for ($i = 0; $i -lt 16; $i++) { $q = $i * [math]::PI / 8; Add-Shape @(512,540,(512+700*[math]::Cos($q)),(540+700*[math]::Sin($q)),(512+700*[math]::Cos($q+.2)),(540+700*[math]::Sin($q+.2))) $ray $null }
} else { Add-Glow 512 560 470 430 (C 235 255 104 16) }
# fire behind the crown
foreach ($f in @(@(300,700,95,410,-50),@(724,700,95,410,50),@(410,700,110,520,-26),@(614,700,110,520,26),@(512,700,130,600,0))) { Add-Flame $f[0] $f[1] $f[2] $f[3] $f[4] (C 255 226 46 8) (C 255 255 150 30) }
foreach ($f in @(@(340,700,60,290,-24),@(684,700,60,290,24),@(430,700,70,380,-14),@(594,700,70,380,14))) { Add-Flame $f[0] $f[1] $f[2] $f[3] $f[4] (C 255 255 150 24) (C 255 255 232 130) }
# sword, point down
$ink = New-Object Drawing.Pen (C 255 24 12 10), $(if ($comic) { 24 } else { 12 }); $ink.LineJoin = 'Round'
Add-Shape @(466,330,512,330,512,930,466,860) (Get-Fade 330 930 (C 255 244 248 255) (C 255 150 164 186)) $null
Add-Shape @(512,330,558,330,558,860,512,930) (Get-Fade 330 930 (C 255 150 162 184) (C 255 78 88 110)) $null
$g.DrawPolygon($ink, (Get-Points @(466,330,558,330,558,860,512,930,466,860)))
Add-Shape @(488,160,536,160,536,300,488,300) (Get-Fade 160 300 (C 255 120 62 30) (C 255 60 28 14)) $ink
$gold = Get-Fade 280 350 (C 255 255 226 130) (C 255 160 96 26)
Add-Shape @(350,276,674,276,700,318,650,344,374,344,324,318) $gold $ink
$g.FillEllipse((Get-Fade 100 180 (C 255 255 226 130) (C 255 160 96 26)), 470, 96, 84, 84); $g.DrawEllipse($ink, 470, 96, 84, 84)
# crown
$cr = Get-Fade 400 730 (C 255 255 232 138) (C 255 184 104 22)
Add-Shape @(236,440,370,560,430,400,512,540,594,400,654,560,788,440,742,716,282,716) $cr $ink
Add-Shape @(286,652,738,652,744,724,280,724) (Get-Fade 652 724 (C 255 255 214 104) (C 255 140 74 14)) $ink
foreach ($p in @(@(236,436),@(430,396),@(594,396),@(788,436))) { $g.FillEllipse((Get-Fade ($p[1]-28) ($p[1]+28) (C 255 255 246 190) (C 255 206 130 34)), $p[0]-27, $p[1]-27, 54, 54); $g.DrawEllipse($ink, $p[0]-27, $p[1]-27, 54, 54) }
Add-Glow 512 616 100 100 (C 200 255 60 10)
Add-Shape @(512,556,556,612,512,672,468,612) (Get-Fade 556 672 (C 255 255 170 110) (C 255 196 14 8)) $ink
foreach ($x in 352, 672) { Add-Shape @($x,596,($x+22),624,$x,652,($x-22),624) (Get-Fade 596 652 (C 255 255 150 90) (C 255 176 16 10)) $null }
$g.ResetClip()
# ribbon with the version
$rib = Get-Fade 770 930 (C 255 170 26 18) (C 255 92 8 8); $edge = New-Object Drawing.Pen (C 255 246 196 96), 12; $edge.LineJoin = 'Round'
if ($comic) { $rib = Get-Fade 770 930 (C 255 40 120 214) (C 255 14 48 120); $edge.Color = (C 255 20 10 10); $edge.Width = 24; $rimink = New-Object Drawing.Pen (C 255 20 10 10), 22; $g.DrawEllipse($rimink, 24, 24, 976, 976); $g.DrawEllipse($rimink, 78, 78, 868, 868) }
Add-Shape @(150,790,874,790,914,860,874,930,150,930,110,860) $rib $edge
$short = $Version -replace '^(\d+\.\d+)\.0$', '$1'
$fmt = New-Object Drawing.StringFormat; $fmt.Alignment = 'Center'; $fmt.LineAlignment = 'Center'
$font = New-Object Drawing.Font 'Cambria', 150, ([Drawing.FontStyle]::Bold), ([Drawing.GraphicsUnit]::Pixel)
$g.DrawString($short, $font, (New-Object Drawing.SolidBrush (C 255 40 4 4)), (New-Object Drawing.RectangleF 118, 796, 800, 140), $fmt)
$g.DrawString($short, $font, (New-Object Drawing.SolidBrush (C 255 255 238 190)), (New-Object Drawing.RectangleF 112, 790, 800, 140), $fmt)
$g.Dispose()
function Get-Png($n) { $o = New-Object Drawing.Bitmap $n, $n; $h = [Drawing.Graphics]::FromImage($o); $h.InterpolationMode = 'HighQualityBicubic'; $h.PixelOffsetMode = 'HighQuality'; $h.DrawImage($b, 0, 0, $n, $n); $h.Dispose(); $m = New-Object IO.MemoryStream; $o.Save($m, [Drawing.Imaging.ImageFormat]::Png); $o.Dispose(); ,$m.ToArray() }
$sizes = 256, 128, 64, 48, 32, 24, 16; $im = @($sizes | ForEach-Object { ,(Get-Png $_) })
$ico = Join-Path $dist "AshenRealms-$Version.ico"; $w = New-Object IO.BinaryWriter ([IO.File]::Create($ico)); $w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$sizes.Count); $off = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) { $w.Write([byte]($sizes[$i] % 256)); $w.Write([byte]($sizes[$i] % 256)); $w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]32); $w.Write([uint32]$im[$i].Length); $w.Write([uint32]$off); $off += $im[$i].Length }
foreach ($x in $im) { $w.Write([byte[]]$x) }; $w.Close()
# a sheet to look at: big, and as small as it gets on the desktop
$v = New-Object Drawing.Bitmap 760, 540; $h = [Drawing.Graphics]::FromImage($v); $h.Clear((C 255 40 70 110)); $h.InterpolationMode = 'HighQualityBicubic'; $h.DrawImage($b, 10, 14, 512, 512); $y = 20
foreach ($n in 128, 64, 48, 32) { $t = New-Object Drawing.Bitmap (New-Object IO.MemoryStream (,(Get-Png $n))); $h.DrawImage($t, 570, $y, $n, $n); $y += $n + 20 }
$h.Dispose(); $v.Save((Join-Path $PSScriptRoot "..\shots\emblem.png")); "made $ico"
