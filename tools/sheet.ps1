param([string]$out,[string]$names,[int]$cols=2,[int]$w=800)
Add-Type -AssemblyName System.Drawing; $n=$names.Split(','); $h=[int]($w*9/16); $rows=[math]::Ceiling($n.Count/$cols)
$b=New-Object Drawing.Bitmap ($w*$cols),($h*$rows); $g=[Drawing.Graphics]::FromImage($b); $g.InterpolationMode='HighQualityBicubic'; $i=0
foreach($x in $n){ $p="$PSScriptRoot\..\shots\$x.jpg"; if(Test-Path $p){ $m=[Drawing.Image]::FromFile($p); $g.DrawImage($m,($i%$cols)*$w,[math]::Floor($i/$cols)*$h,$w,$h); $m.Dispose(); $g.DrawString($x,(New-Object Drawing.Font 'Arial',11),[Drawing.Brushes]::Yellow,($i%$cols)*$w+4,[math]::Floor($i/$cols)*$h+2) }; $i++ }
$b.Save("$PSScriptRoot\..\shots\$out.jpg",[Drawing.Imaging.ImageFormat]::Jpeg)
