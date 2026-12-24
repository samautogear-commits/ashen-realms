# cuts the trailer and makes the MP4.  usage: cut.ps1 [-Only seconds]  (Only: just that one picture, shots/cut.jpg)
param([double]$Only=-1,[int]$Voice=97)
$ErrorActionPreference='Stop'; $root=(Resolve-Path "$PSScriptRoot\..").Path
Add-Type -TypeDefinition (Get-Content "$PSScriptRoot\Cut.cs" -Raw) -ReferencedAssemblies System.Drawing,System.Core
$plan='peaks 4.8','dawn 3.2','river 3.2','fire 3.2','eye 1.6','varkhul 3.2','over 3.2','city 3.2','ride 3.2','orc 3.2','magic 3.2','thromgar 3.2','snow 1.6','elf 1.6','gold 1.6','castle 1.6','crypt 3.2','webs 1.6','hollow 1.6','nythrax 3.2','title 6.4'
$words='19.4|2.8|880|96|A WHOLE WORLD TO EXPLORE','25.8|2.8|880|110|RIDE','29.0|2.8|880|110|FIGHT','32.2|2.8|880|110|CAST','38.5|6.1|880|110|TEN LANDS','51.4|2.8|900|96|FACE THE EMPEROR OF ASH','54.7|6.1|270|180|ASHEN REALMS','55.5|5.3|430|62|The Awakening of the Ashen Crown','56.6|4.2|945|52|Alone or with friends','57.0|3.8|1015|42|Out now for Windows'
$n="n$Voice"
$cues=@("voice|1.1|${n}_0.wav","voice|7.6|${n}_1.wav","voice|11.9|${n}_2.wav","voice|45.0|${n}_3.wav","voice|55.6|${n}_4.wav",
 'music|3.2|mus_boss|0.8|51.2|57.6|0.6|1.6',
 'fx|0|wind|0.5|1|11.2|1.5|1.0','fx|0.5|birds|0.35|1|7.5|1.5|1.0','fx|8|stream|0.55|1|3.2|0.15|0.15','fx|11.2|hearth|0.9|1|3.2|0.1|0.1','fx|14.45|growl|0.9|0.55|0|0|0','fx|16|roar|1.0|0.8|0|0|0','fx|16|boom|0.9|0.7|0|0|0',
 'fx|22.4|murmur|0.8|1|3.2|0.1|0.1','fx|44.8|cave|0.7|1|3.2|0.1|0.1','fx|48.05|hiss|0.9|0.7|0|0|0','fx|51.25|roar|0.9|0.65|0|0|0','fx|54.4|boom|1.0|0.6|0|0|0','fx|54.4|thunder|0.5|0.8|0|0|0')
[Cut]::Run($root,$plan,$words,$cues,$Only)
if($Only -ge 0){ return }
# Windows itself turns the AVI into an MP4
Add-Type -AssemblyName System.Runtime.WindowsRuntime
[void][Windows.Storage.StorageFile,Windows.Storage,ContentType=WindowsRuntime]; [void][Windows.Media.Transcoding.MediaTranscoder,Windows.Media,ContentType=WindowsRuntime]; [void][Windows.Media.MediaProperties.MediaEncodingProfile,Windows.Media,ContentType=WindowsRuntime]
$ext=[System.WindowsRuntimeSystemExtensions].GetMethods()
function Wait-Op($o,$t){ $m=$ext|?{$_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'}|select -First 1; $k=$m.MakeGenericMethod($t).Invoke($null,@($o)); [void]$k.Wait(-1); $k.Result }
$d="$root\shots\film"; $src=Wait-Op ([Windows.Storage.StorageFile]::GetFileFromPathAsync("$d\trailer.avi")) ([Windows.Storage.StorageFile])
$fo=Wait-Op ([Windows.Storage.StorageFolder]::GetFolderFromPathAsync($d)) ([Windows.Storage.StorageFolder])
$dst=Wait-Op ($fo.CreateFileAsync('trailer.mp4',[Windows.Storage.CreationCollisionOption]::ReplaceExisting)) ([Windows.Storage.StorageFile])
$p=[Windows.Media.MediaProperties.MediaEncodingProfile]::CreateMp4([Windows.Media.MediaProperties.VideoEncodingQuality]::HD1080p); $p.Video.Bitrate=22000000; $p.Video.FrameRate.Numerator=60; $p.Video.FrameRate.Denominator=1; $p.Audio.Bitrate=192000; $p.Audio.SampleRate=48000
$tr=New-Object Windows.Media.Transcoding.MediaTranscoder; $r=Wait-Op ($tr.PrepareFileTranscodeAsync($src,$dst,$p)) ([Windows.Media.Transcoding.PrepareTranscodeResult])
if(-not $r.CanTranscode){ throw "Windows cannot make the MP4: $($r.FailureReason)" }
$a=$r.TranscodeAsync(); $m=$ext|?{$_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncActionWithProgress`1'}|select -First 1
$k=$m.MakeGenericMethod([double]).Invoke($null,@($a)); [void]$k.Wait(-1); Get-Item "$d\trailer.mp4"|select Name,Length
