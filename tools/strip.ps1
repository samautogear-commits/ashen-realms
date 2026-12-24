# a few pictures of each filmed scene on one sheet: shots/strip.jpg.  usage: strip.ps1 "dawn,river" 4
param([string]$S,[int]$c=4); Add-Type -AssemblyName System.Drawing; $n=$S.Split(','); $w=480;$h=270
$b=New-Object Drawing.Bitmap ($w*$c),($h*$n.Count); $g=[Drawing.Graphics]::FromImage($b); $y=0
foreach($s in $n){ $f=@(Get-ChildItem "$PSScriptRoot\..\shots\film\$s\*.jpg" -ErrorAction SilentlyContinue | Sort-Object Name); for($i=0;$i -lt $c -and $f.Count;$i++){ $m=[Drawing.Image]::FromFile($f[[int][math]::Round($i*($f.Count-1)/[math]::Max(1,$c-1))].FullName); $g.DrawImage($m,$i*$w,$y,$w,$h); $m.Dispose() }; $g.DrawString($s,(New-Object Drawing.Font 'Arial',12),[Drawing.Brushes]::Yellow,4,$y+3); $y+=$h }
$b.Save("$PSScriptRoot\..\shots\strip.jpg",[Drawing.Imaging.ImageFormat]::Jpeg)
