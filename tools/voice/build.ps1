# builds the voice folder: helper, model and the 106 speakers.  Needs three downloads: dl/engine (sherpa-onnx), dl/pocket (sherpa-onnx-pocket-tts-int8) and dl/people (vctk/*_enhanced.wav from kyutai/tts-voices).
$h=$PSScriptRoot; $r=(Resolve-Path "$h\..\..").Path; $f='C:\Windows\Microsoft.NET\Framework64\v4.0.30319'; $o="$h\out"; New-Item -ItemType Directory -Force $o | Out-Null
& "$f\csc.exe" /nologo /platform:x64 /target:winexe /optimize+ /out:"$o\AshenVoice.exe" "$h\AshenVoice.cs"
$e=(Get-ChildItem "$r\dl\engine" -Directory)[0].FullName; Copy-Item "$e\lib\onnxruntime.dll","$e\lib\sherpa-onnx-c-api.dll","$r\dl\pocket\*.onnx","$r\dl\pocket\*.json" $o -Force
if (-not (Test-Path "$o\people")) { & "$f\csc.exe" /nologo /platform:x64 /optimize+ /out:"$h\Cast.exe" "$h\Cast.cs"; & "$h\Cast.exe" "$r\dl\people" "$o\people"; Move-Item "$o\people\cast.txt" "$o\cast.txt" -Force }
Get-ChildItem $o | Select-Object Name,Length
