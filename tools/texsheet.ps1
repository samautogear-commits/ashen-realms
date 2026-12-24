# shows every texture layer, enlarged, on one sheet: shots/tex.jpg
Add-Type -AssemblyName System.Drawing; $m=[Drawing.Image]::FromFile("$PSScriptRoot\..\game\baked\tex.dat"); $n=$m.Height/64; $c=10; $z=128; $r=[math]::Ceiling($n/$c)
$b=New-Object Drawing.Bitmap ($c*($z+4)),($r*($z+4)); $g=[Drawing.Graphics]::FromImage($b); $g.Clear([Drawing.Color]::Magenta); $g.InterpolationMode='NearestNeighbor'; $g.PixelOffsetMode='Half'
for($i=0;$i -lt $n;$i++){ $x=($i%$c)*($z+4); $y=[math]::Floor($i/$c)*($z+4); $g.DrawImage($m,(New-Object Drawing.Rectangle $x,$y,$z,$z),0,($i*64),64,64,[Drawing.GraphicsUnit]::Pixel); $g.DrawString("$i",(New-Object Drawing.Font 'Arial',12),[Drawing.Brushes]::Yellow,$x,$y) }
$b.Save("$PSScriptRoot\..\shots\tex.jpg",[Drawing.Imaging.ImageFormat]::Jpeg)
