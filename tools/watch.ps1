# looks at the finished trailer: pictures out of the MP4 on one sheet (shots/watch.jpg), its length, its sound
param([double[]]$At=@(0.8,2.5,5.5,9,12.5,15.2,16.05,18,20.5,24,27.3,30.3,32.6,34.8,37.5,39.2,42,46.8,48.8,50.5,52.8,55.2,57.8,60.2))
$ErrorActionPreference='Stop'; $root=(Resolve-Path "$PSScriptRoot\..").Path; Add-Type -AssemblyName System.Runtime.WindowsRuntime,System.Drawing
[void][Windows.Storage.StorageFile,Windows.Storage,ContentType=WindowsRuntime];[void][Windows.Media.Editing.MediaClip,Windows.Media,ContentType=WindowsRuntime];[void][Windows.Media.Editing.MediaComposition,Windows.Media,ContentType=WindowsRuntime];[void][Windows.Graphics.Imaging.ImageStream,Windows.Graphics,ContentType=WindowsRuntime]
$ext=[System.WindowsRuntimeSystemExtensions].GetMethods()
function Wait-Op($o,$t){ $m=$ext|?{$_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'}|select -First 1; $k=$m.MakeGenericMethod($t).Invoke($null,@($o)); [void]$k.Wait(-1); $k.Result }
$f=Wait-Op ([Windows.Storage.StorageFile]::GetFileFromPathAsync("$root\shots\film\trailer.mp4")) ([Windows.Storage.StorageFile])
$c=Wait-Op ([Windows.Media.Editing.MediaClip]::CreateFromFileAsync($f)) ([Windows.Media.Editing.MediaClip]); $k=New-Object Windows.Media.Editing.MediaComposition; [void][System.Collections.Generic.ICollection[Windows.Media.Editing.MediaClip]].GetMethod("Add").Invoke($k.Clips,@($c))
$v=$c.GetVideoEncodingProperties(); "length $($c.OriginalDuration.TotalSeconds) s, $($v.Width)x$($v.Height), $($v.FrameRate.Numerator)/$($v.FrameRate.Denominator) pictures a second, sound tracks $($c.EmbeddedAudioTracks.Count)"
$cols=4;$w=480;$h=270;$b=New-Object Drawing.Bitmap ($w*$cols),($h*[math]::Ceiling($At.Count/$cols));$g=[Drawing.Graphics]::FromImage($b);$i=0
foreach($t in $At){ $s=Wait-Op ($k.GetThumbnailAsync([TimeSpan]::FromSeconds($t),960,540,[Windows.Media.Editing.VideoFramePrecision]::NearestFrame)) ([Windows.Graphics.Imaging.ImageStream]); $n=[System.IO.WindowsRuntimeStreamExtensions]::AsStreamForRead($s); $m=[Drawing.Image]::FromStream($n); $g.DrawImage($m,($i%$cols)*$w,[math]::Floor($i/$cols)*$h,$w,$h); $g.DrawString("$t s",(New-Object Drawing.Font 'Arial',12),[Drawing.Brushes]::Yellow,($i%$cols)*$w+4,[math]::Floor($i/$cols)*$h+3); $m.Dispose(); $i++ }
$b.Save("$root\shots\watch.jpg",[Drawing.Imaging.ImageFormat]::Jpeg)
Add-Type -TypeDefinition @'
using System;using System.IO;using System.Text;
public static class Lv{public static string Go(string f){using(var r=new BinaryReader(File.OpenRead(f))){var sb=new StringBuilder("sound level each second: ");r.BaseStream.Position=12;long mv=0;while(r.BaseStream.Position<4000){string id=Encoding.ASCII.GetString(r.ReadBytes(4));uint z=r.ReadUInt32();if(id=="LIST"){string t=Encoding.ASCII.GetString(r.ReadBytes(4));if(t=="movi"){mv=r.BaseStream.Position;break;}r.BaseStream.Position+=z-4;}else r.BaseStream.Position+=z;}
double e=0;int n=0,c=0,pk=0;for(int i=0;i<3648*2;i++){string id=Encoding.ASCII.GetString(r.ReadBytes(4));int z=r.ReadInt32();if(id=="01wb"){var b=r.ReadBytes(z);for(int k=0;k+1<z;k+=2){int v=BitConverter.ToInt16(b,k);e+=(double)v*v;n++;pk=Math.Max(pk,Math.Abs(v));}if(++c%60==0){sb.Append((Math.Sqrt(e/n)/327.68).ToString("0")+" ");e=0;n=0;}}else r.BaseStream.Position+=z+(z&1);}return sb+" loudest "+(pk/327.68).ToString("0")+"%";}}}
'@
[Lv]::Go("$root\shots\film\trailer.avi")
