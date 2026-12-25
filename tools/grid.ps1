# lays pictures side by side.  usage: grid.ps1 out.jpg columns width a.jpg b.jpg ...
$out=$args[0];$c=[int]$args[1];$w=[int]$args[2];$f=$args[3..($args.Count-1)];Add-Type -AssemblyName System.Drawing;$h=[int]($w*9/16);$r=[math]::Ceiling($f.Count/$c)
$b=New-Object Drawing.Bitmap ($c*$w),($r*$h);$g=[Drawing.Graphics]::FromImage($b);$g.InterpolationMode='HighQualityBicubic';$i=0
foreach($p in $f){if(-not(Test-Path $p)){"missing $p";$i++;continue};$m=[Drawing.Image]::FromFile((Resolve-Path $p).Path);$g.DrawImage($m,($i%$c)*$w,[math]::Floor($i/$c)*$h,$w,$h);$m.Dispose();$i++}
$b.Save((Join-Path (Get-Location) $out),[Drawing.Imaging.ImageFormat]::Jpeg)
