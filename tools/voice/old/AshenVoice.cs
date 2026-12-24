// The people of Ashen Realms speak through this small helper. It uses the voices that come with Windows and reshapes each into many different people.
// One job per line on standard input:  file <tab> f|m <tab> number <tab> semitones <tab> throat <tab> pace <tab> text      The sound file appears when it is finished.
using System;using System.IO;using System.Text;using System.Linq;using System.Threading;using System.Collections.Generic;using System.Diagnostics;
using Windows.Media.SpeechSynthesis;using Windows.Storage.Streams;
static class P{
  static double D(string s){return double.Parse(s,System.Globalization.CultureInfo.InvariantCulture);}
  static string F(double d){return d.ToString("0.##",System.Globalization.CultureInfo.InvariantCulture);}
  static T Wait<T>(Windows.Foundation.IAsyncOperation<T> o){while(o.Status==Windows.Foundation.AsyncStatus.Started)Thread.Sleep(2);return o.GetResults();}
  static int Main(string[] a){
    if(a.Length>0){int pid;if(int.TryParse(a[0],out pid))new Thread(()=>{try{Process.GetProcessById(pid).WaitForExit();}catch{}Environment.Exit(0);}){IsBackground=true}.Start();}
    var all=SpeechSynthesizer.AllVoices.Where(v=>v.Language.StartsWith("en")).ToList();if(all.Count==0)all=SpeechSynthesizer.AllVoices.ToList();if(all.Count==0)return 2;
    if(all.Any(v=>v.Language=="en-GB"&&v.Gender==VoiceGender.Male)&&all.Any(v=>v.Language=="en-GB"&&v.Gender==VoiceGender.Female))all=all.Where(v=>v.Language=="en-GB"||v.Language=="en-IE"||v.Language=="en-AU").ToList();
    var syn=new SpeechSynthesizer();var inp=new StreamReader(Console.OpenStandardInput(),new UTF8Encoding(false));string l;
    while((l=inp.ReadLine())!=null){var j=l.Split('\t');if(j.Length<7)continue;try{
      var g=all.Where(v=>v.Gender==(j[1]=="f"?VoiceGender.Female:VoiceGender.Male)).ToList();if(g.Count==0)g=all;syn.Voice=g[int.Parse(j[2])%g.Count];
      double st=D(j[3]),th=D(j[4]),pace=D(j[5]);string t=System.Security.SecurityElement.Escape(j[6]).Replace("...","<break time=\"320ms\"/>");
      // pitch and pace are set so that they come out right after the throat has been stretched
      string x="<speak version=\"1.0\" xmlns=\"http://www.w3.org/2001/10/synthesis\" xml:lang=\""+syn.Voice.Language+"\"><prosody pitch=\""+(st-12*Math.Log(th,2)>=0?"+":"")+F((Math.Pow(2,(st-12*Math.Log(th,2))/12)-1)*100)+"%\" rate=\""+F(pace/th*100)+"%\">"+t+"</prosody></speak>";
      var s=Wait(syn.SynthesizeSsmlToStreamAsync(x));var rd=new DataReader(s.GetInputStreamAt(0));Wait2(rd,(uint)s.Size);var b=new byte[s.Size];rd.ReadBytes(b);Shape(b,th,j[0]);
    }catch(Exception e){Console.Error.WriteLine(e.Message);try{File.WriteAllBytes(j[0]+".no",new byte[0]);}catch{}}}
    return 0;}
  static void Wait2(DataReader r,uint n){var o=r.LoadAsync(n);while(o.Status==Windows.Foundation.AsyncStatus.Started)Thread.Sleep(1);o.GetResults();}
  static void Shape(byte[] b,double th,string file){
    int p=12,sr=16000,dn=0,ds=0;while(p+8<=b.Length){string id=Encoding.ASCII.GetString(b,p,4);int n=BitConverter.ToInt32(b,p+4);if(id=="fmt ")sr=BitConverter.ToInt32(b,p+12);if(id=="data"){ds=p+8;dn=Math.Min(n,b.Length-ds)/2;break;}p+=8+n+(n&1);}
    var x=new double[dn];for(int i=0;i<dn;i++)x[i]=BitConverter.ToInt16(b,ds+i*2)/32768.0;
    int a=0,z=dn;while(a<z&&Math.Abs(x[a])<.008)a++;while(z>a&&Math.Abs(x[z-1])<.008)z--;a=Math.Max(0,a-sr/50);z=Math.Min(dn,z+sr/12);
    // stretch the throat: a longer one is a deeper, larger person
    int m=(int)((z-a)/th);var y=new double[Math.Max(1,m)];for(int i=0;i<m;i++){double q=a+i*th;int k=(int)q;double f=q-k;double p0=x[Math.Max(0,k-1)],p1=x[Math.Min(dn-1,k)],p2=x[Math.Min(dn-1,k+1)],p3=x[Math.Min(dn-1,k+2)];y[i]=p1+.5*f*(p2-p0+f*(2*p0-5*p1+4*p2-p3+f*(3*(p1-p2)+p3-p0)));}
    // warmth in the chest, less hiss, and the small room everybody stands in
    double lo=0,hi=0,e=0,c1=1-Math.Exp(-6.283*240/sr),c2=1-Math.Exp(-6.283*5200.0/sr);int d1=(int)(sr*.011),d2=(int)(sr*.019),d3=(int)(sr*.031);var o=new double[y.Length+d3];
    for(int i=0;i<o.Length;i++){double v=i<y.Length?y[i]:0;lo+=c1*(v-lo);hi+=c2*(v+lo*.45-hi);o[i]=hi+(i>=d1?.13*o[i-d1]:0)+(i>=d2?.09*o[i-d2]:0)+(i>=d3?.06*o[i-d3]:0);e+=o[i]*o[i];}
    double g=.16/Math.Sqrt(e/o.Length+1e-9);using(var w=new BinaryWriter(File.Create(file+".part"))){w.Write("RIFF".ToCharArray());w.Write(36+o.Length*2);w.Write("WAVEfmt ".ToCharArray());w.Write(16);w.Write((short)1);w.Write((short)1);w.Write(sr);w.Write(sr*2);w.Write((short)2);w.Write((short)16);w.Write("data".ToCharArray());w.Write(o.Length*2);foreach(var v in o)w.Write((short)(Math.Tanh(v*g)*32000));}
    if(File.Exists(file))File.Delete(file);File.Move(file+".part",file);}
}
