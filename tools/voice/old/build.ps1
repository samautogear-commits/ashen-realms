$h=$PSScriptRoot; $m='C:\Windows\System32\WinMetadata'; $f='C:\Windows\Microsoft.NET\Framework64\v4.0.30319'
& "$f\csc.exe" /nologo /target:winexe /optimize+ /out:"$h\AshenVoice.exe" /r:"$m\Windows.Media.winmd" /r:"$m\Windows.Foundation.winmd" /r:"$m\Windows.Storage.winmd" /r:"$f\System.Runtime.dll" /r:"$f\System.Runtime.InteropServices.WindowsRuntime.dll" /r:System.Core.dll "$h\AshenVoice.cs"
