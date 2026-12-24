# put the desktop icon of a version on the desktop; older ones stay.  usage: desktop.ps1 0.3.0
param([string]$Version)
$dist = (Resolve-Path (Join-Path $PSScriptRoot '..\dist')).Path; $exe = "$dist\AshenRealms-$Version\AshenRealms.exe"
if (-not (Test-Path $exe)) { throw "$exe is not there" }
& "$PSScriptRoot\emblem.ps1" $Version
$l = Join-Path ([Environment]::GetFolderPath('Desktop')) "Ashen Realms $Version.lnk"
$s = (New-Object -ComObject WScript.Shell).CreateShortcut($l); $s.TargetPath = $exe; $s.WorkingDirectory = Split-Path $exe
$s.IconLocation = "$dist\AshenRealms-$Version.ico"; $s.Description = "Ashen Realms $Version"; $s.Save()
& "$env:SystemRoot\System32\ie4uinit.exe" -show
"on the desktop: $l"
