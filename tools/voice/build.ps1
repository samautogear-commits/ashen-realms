# builds the voice folder: helper, the cast of 99 and the dictionary.  Needs the two downloads in dl/ (see README).
$h=$PSScriptRoot; $r=(Resolve-Path "$h\..\..").Path; $f='C:\Windows\Microsoft.NET\Framework64\v4.0.30319'; $o="$h\out"; New-Item -ItemType Directory -Force $o | Out-Null
& "$f\csc.exe" /nologo /platform:x64 /target:winexe /optimize+ /out:"$o\AshenVoice.exe" "$h\AshenVoice.cs"
& "$f\csc.exe" /nologo /platform:x64 /optimize+ /out:"$h\Blend.exe" "$h\Blend.cs"
$e=(Get-ChildItem "$r\dl\engine" -Directory)[0].FullName; Copy-Item "$e\lib\onnxruntime.dll","$e\lib\sherpa-onnx-c-api.dll" $o -Force
if (-not (Test-Path "$o\model.onnx") -or $args -contains 'cast') { & "$h\Blend.exe" "$r\dl\kokoro\kokoro-multi-lang-v1_0" $o }
Copy-Item "$h\names.txt" $o -Force
Get-ChildItem $o | Select-Object Name,Length
