Add-Type -AssemblyName System.Drawing
$b=New-Object Drawing.Bitmap 256,256; $g=[Drawing.Graphics]::FromImage($b); $g.SmoothingMode='AntiAlias'
$g.Clear([Drawing.Color]::FromArgb(0,0,0,0)); $r=New-Object Drawing.Rectangle 8,8,240,240
$br=New-Object Drawing.Drawing2D.LinearGradientBrush $r,([Drawing.Color]::FromArgb(70,28,18)),([Drawing.Color]::FromArgb(18,12,14)),90
$g.FillEllipse($br,$r); $g.DrawEllipse((New-Object Drawing.Pen ([Drawing.Color]::FromArgb(205,160,80)),8),$r)
$p=[Drawing.PointF[]]@((New-Object Drawing.PointF 58,176),(New-Object Drawing.PointF 46,88),(New-Object Drawing.PointF 90,130),(New-Object Drawing.PointF 128,58),(New-Object Drawing.PointF 166,130),(New-Object Drawing.PointF 210,88),(New-Object Drawing.PointF 198,176))
$cb=New-Object Drawing.Drawing2D.LinearGradientBrush $r,([Drawing.Color]::FromArgb(255,190,90)),([Drawing.Color]::FromArgb(170,60,25)),90
$g.FillPolygon($cb,$p); $g.FillRectangle($cb,58,184,140,16)
$g.FillEllipse([Drawing.Brushes]::OrangeRed,116,132,24,30); $b.Save("$PSScriptRoot\..\game\icon.png"); $g.Dispose()
