# a check for somebody who cannot listen: pitch, length, and how many words Windows' own listener understands.  usage: hear.ps1 <folder> <pattern> "<text>"
param([string]$Dir,[string]$Pat,[string]$Text)
Add-Type -AssemblyName System.Speech
Add-Type -TypeDefinition @'
using System;using System.IO;using System.Collections.Generic;
public static class Hz{public static double Of(string f){var b=File.ReadAllBytes(f);int sr=BitConverter.ToInt32(b,24),n=(b.Length-44)/2;var x=new double[n];for(int i=0;i<n;i++)x[i]=BitConverter.ToInt16(b,44+i*2)/32768.0;
 var l=new List<double>();int w=sr/25;for(int s=0;s+w*2<n;s+=w){double e=0;for(int i=0;i<w;i++)e+=x[s+i]*x[s+i];if(e/w<.004)continue;double best=0;int bl=0;for(int lag=sr/380;lag<sr/65;lag++){double c=0,e2=0;for(int i=0;i<w;i++){c+=x[s+i]*x[s+i+lag];e2+=x[s+i+lag]*x[s+i+lag];}c/=Math.Sqrt(e*e2+1e-9);if(c>best*1.03){best=c;bl=lag;}}if(best>.6)l.Add((double)sr/bl);}
 l.Sort();return l.Count==0?0:l[l.Count/2];}}
'@
$want=($Text.ToLower() -replace "[^a-z' ]",' ') -split '\s+' | Where-Object { $_ }
foreach($f in Get-ChildItem $Dir -Filter $Pat | Sort-Object { [int](($_.BaseName -replace '\D','') + '0') }){
  $e=New-Object Speech.Recognition.SpeechRecognitionEngine ([Globalization.CultureInfo]'en-US'); $e.LoadGrammar((New-Object Speech.Recognition.DictationGrammar)); $e.SetInputToWaveFile($f.FullName)
  $got=@(); try { while($r=$e.Recognize()){ $got+=$r.Text } } catch {}; $e.Dispose()
  $g=(($got -join ' ').ToLower() -replace "[^a-z' ]",' ') -split '\s+'; $hit=@($want | Where-Object { $g -contains $_ }).Count
  "{0,-10} {1,4:0} Hz  {2:0.0} s  {3}/{4} words  {5}" -f $f.BaseName,[Hz]::Of($f.FullName),(($f.Length-44)/48000),$hit,$want.Count,($got -join ' ') }
