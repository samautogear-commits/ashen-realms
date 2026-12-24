# bakes the world and makes a small picture of it: shots/map.jpg
cd "$(dirname "$0")/.."; powershell -NoProfile -ExecutionPolicy Bypass -File tools/bake.ps1 World 2>&1 | head -40
powershell -NoProfile -Command "Add-Type -AssemblyName System.Drawing; \$m=[Drawing.Image]::FromFile((Resolve-Path 'game/baked/map.dat').Path); \$b=New-Object Drawing.Bitmap 1200,1165; \$g=[Drawing.Graphics]::FromImage(\$b); \$g.DrawImage(\$m,0,0,1200,1165); \$b.Save((Join-Path (Get-Location) 'shots/map.jpg'),[Drawing.Imaging.ImageFormat]::Jpeg); \$m.Dispose()"
