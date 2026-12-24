// The people of Ashen Realms speak through this small helper, which runs the free Pocket TTS voice model on this computer. Every voice starts from a recording that a real speaker gave away for this use (people/NN.wav). Nothing is sent anywhere.
// One job per line on standard input:  file <tab> person <tab> speed <tab> pitch <tab> text      The sound file appears when it is finished. "!" before the file: before all others. "-" alone: forget what is waiting. A file ending in .ima is made four times smaller, for the lines that come with the game.
using System;using System.IO;using System.Text;using System.Threading;using System.Collections.Generic;using System.Diagnostics;using System.Runtime.InteropServices;
static class P{
  [StructLayout(LayoutKind.Sequential)]struct Vits{public IntPtr model,lexicon,tokens,data_dir;public float a,b,c;public IntPtr dict;}
  [StructLayout(LayoutKind.Sequential)]struct Matcha{public IntPtr am,voc,lexicon,tokens,data_dir;public float a,b;public IntPtr dict;}
  [StructLayout(LayoutKind.Sequential)]struct Kokoro{public IntPtr model,voices,tokens,data_dir;public float length;public IntPtr dict,lexicon,lang;}
  [StructLayout(LayoutKind.Sequential)]struct Kitten{public IntPtr model,voices,tokens,data_dir;public float length;public IntPtr lexicon;}
  [StructLayout(LayoutKind.Sequential)]struct Zip{public IntPtr a,b,c,d,e,f;public float g,h,i,j;}
  [StructLayout(LayoutKind.Sequential)]struct Pocket{public IntPtr a,b,c,d,e,f,g;public int cap;}
  [StructLayout(LayoutKind.Sequential)]struct Super{public IntPtr a,b,c,d,e,f,g;}
  [StructLayout(LayoutKind.Sequential)]struct Model{public Vits vits;public int threads,debug;public IntPtr provider;public Matcha matcha;public Kokoro kokoro;public Kitten kitten;public Zip zip;public Pocket pocket;public Super super;}
  [StructLayout(LayoutKind.Sequential)]struct Config{public Model model;public IntPtr fsts;public int max;public IntPtr fars;public float silence;}
  [StructLayout(LayoutKind.Sequential)]struct Audio{public IntPtr samples;public int n,rate;}
  const string L="sherpa-onnx-c-api.dll";
  [DllImport(L,CallingConvention=CallingConvention.Cdecl)]static extern IntPtr SherpaOnnxCreateOfflineTts(ref Config c);
  [StructLayout(LayoutKind.Sequential)]struct Gen{public float silence,speed;public int sid;public IntPtr audio;public int len,rate;public IntPtr text;public int steps;public IntPtr extra,codes;public int ncodes;public IntPtr x0,x1,x2,x3;}
  [DllImport(L,CallingConvention=CallingConvention.Cdecl)]static extern IntPtr SherpaOnnxOfflineTtsGenerateWithConfig(IntPtr t,byte[] text,ref Gen g,IntPtr cb,IntPtr arg);
  [DllImport(L,CallingConvention=CallingConvention.Cdecl)]static extern void SherpaOnnxDestroyOfflineTtsGeneratedAudio(IntPtr a);
  static float[][] Who;
  static float[] Wav(string f){var b=File.ReadAllBytes(f);var x=new float[(b.Length-44)/2];for(int i=0;i<x.Length;i++)x[i]=BitConverter.ToInt16(b,44+i*2)/32768f;return x;}
  static IntPtr S(string s){var b=Encoding.UTF8.GetBytes(s+"\0");var p=Marshal.AllocHGlobal(b.Length);Marshal.Copy(b,0,p,b.Length);return p;}
  static LinkedList<string> Q=new LinkedList<string>();static bool end=false;
  static int Main(string[] a){
    string d=AppDomain.CurrentDomain.BaseDirectory;int pid=0,th=Math.Max(1,Math.Min(4,Environment.ProcessorCount/2));if(a.Length>0)int.TryParse(a[0],out pid);if(a.Length>1)int.TryParse(a[1],out th);
    if(pid>0)new Thread(()=>{try{Process.GetProcessById(pid).WaitForExit();}catch{}Environment.Exit(0);}){IsBackground=true}.Start();
    try{Process.GetCurrentProcess().PriorityClass=ProcessPriorityClass.BelowNormal;}catch{}
    var c=new Config();IntPtr z=S("");c.model.pocket.a=S(d+"lm_flow.int8.onnx");c.model.pocket.b=S(d+"lm_main.int8.onnx");c.model.pocket.c=S(d+"encoder.onnx");c.model.pocket.d=S(d+"decoder.int8.onnx");c.model.pocket.e=S(d+"text_conditioner.onnx");c.model.pocket.f=S(d+"vocab.json");c.model.pocket.g=S(d+"token_scores.json");c.model.pocket.cap=60;c.model.threads=th;c.model.provider=S("cpu");c.max=1;c.silence=1f;
    var pf=Directory.GetFiles(d+"people","*.wav");Array.Sort(pf);Who=new float[pf.Length][];int steps=2;if(a.Length>2)int.TryParse(a[2],out steps);new Thread(Read){IsBackground=true}.Start();
    IntPtr t=SherpaOnnxCreateOfflineTts(ref c);if(t==IntPtr.Zero)return 2;int ns=pf.Length;Console.Error.WriteLine("ready, "+ns+" people");
    for(;;){string l=null;lock(Q){while(Q.Count==0){if(end)return 0;Monitor.Wait(Q);}l=Q.First.Value;Q.RemoveFirst();}
      var j=l.Split('\t');if(j.Length<5)continue;if(File.Exists(j[0]))continue;
      try{int sid=int.Parse(j[1])%ns;if(Who[sid]==null)Who[sid]=Wav(pf[sid]);var gh=GCHandle.Alloc(Who[sid],GCHandleType.Pinned);var g=new Gen();g.silence=1f;g.speed=1;g.audio=gh.AddrOfPinnedObject();g.len=Who[sid].Length;g.rate=24000;g.steps=steps;g.extra=S("{\"max_reference_audio_len\":10.0,\"seed\":"+(7+sid)+",\"temperature\":0.7}");
        var sw=Stopwatch.StartNew();IntPtr r;try{r=SherpaOnnxOfflineTtsGenerateWithConfig(t,Encoding.UTF8.GetBytes(Fix(j[4])+"\0"),ref g,IntPtr.Zero,IntPtr.Zero);}finally{gh.Free();Marshal.FreeHGlobal(g.extra);}if(r==IntPtr.Zero)throw new Exception("no sound");
        var o=(Audio)Marshal.PtrToStructure(r,typeof(Audio));var x=new float[o.n];Marshal.Copy(o.samples,x,0,o.n);int sr=o.rate;SherpaOnnxDestroyOfflineTtsGeneratedAudio(r);if(Environment.GetEnvironmentVariable("ASHEN_TIME")!=null)Console.Error.WriteLine("{0} {1} ms for {2:0.0} s",Path.GetFileName(j[0]),sw.ElapsedMilliseconds,o.n/(double)o.rate);Save(j[0],Bend(x,N(j[3])),sr);}
      catch(Exception e){Console.Error.WriteLine(e.Message);try{File.WriteAllBytes(j[0]+".no",new byte[0]);}catch{}}}}
  static void Read(){var inp=new StreamReader(Console.OpenStandardInput(),new UTF8Encoding(false));string l;while((l=inp.ReadLine())!=null)lock(Q){if(l=="-")Q.Clear();else if(l.StartsWith("!"))Q.AddFirst(l.Substring(1));else Q.AddLast(l);Monitor.Pulse(Q);}lock(Q){end=true;Monitor.Pulse(Q);}}
  static float N(string s){return float.Parse(s,System.Globalization.CultureInfo.InvariantCulture);}
  static float[] Bend(float[] x,double p){if(Math.Abs(p-1)<.004||x.Length<8)return x;var o=new float[(int)((x.Length-3)/p)];for(int i=0;i<o.Length;i++){double u=i*p;int k=(int)u;double f=u-k;float a=x[Math.Max(0,k-1)],b=x[k],c=x[k+1],e=x[k+2];o[i]=(float)(b+.5*f*(c-a+f*(2*a-5*b+4*c-e+f*(3*(b-c)+e-a))));}return o;}
  static HashSet<string> W=new HashSet<string>();
  static void Words(string d){foreach(var f in new[]{"names.txt","lexicon-gb-en.txt"})if(File.Exists(d+f))foreach(var l in File.ReadLines(d+f)){int i=l.IndexOf(' ');if(i>0)W.Add(l.Substring(0,i));}}
  static string[] ones="zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen".Split(' '),tens="x x twenty thirty forty fifty sixty seventy eighty ninety".Split(' ');
  static string Num(long n){if(n<20)return ones[n];if(n<100)return tens[n/10]+(n%10>0?" "+ones[n%10]:"");if(n<1000)return ones[n/100]+" hundred"+(n%100>0?" and "+Num(n%100):"");if(n<1000000)return Num(n/1000)+" thousand"+(n%1000>0?" "+Num(n%1000):"");return "a great many";}
  static Dictionary<string,string> Say=new Dictionary<string,string>();  // names that would come out wrong, written the way they sound
  static string One(string w){  // a word the dictionary does not have would be skipped in silence: spell it with words it does have
    string l=w.ToLowerInvariant();if(W.Contains(l))return l;
    if(l.EndsWith("'s")){string b=l.Substring(0,l.Length-2);if(W.Contains(b+"s"))return b+"s";return One(b);}
    if(l.EndsWith("s'"))return One(l.Substring(0,l.Length-1));l=l.Trim((char)39);if(l==""||W.Contains(l))return l;
    for(int i=l.Length-3;i>=3;i--)if(W.Contains(l.Substring(0,i))&&W.Contains(l.Substring(i)))return l.Substring(0,i)+" "+l.Substring(i);
    for(int i=l.Length-1;i>=2;i--)if(W.Contains(l.Substring(0,i)))return l.Substring(0,i)+" "+One(l.Substring(i));
    return l.Length>1?One(l.Substring(1)):"";}
  static string Fix(string t){t=t.Replace((char)0x2019,(char)39).Replace((char)0x2018,(char)39).Replace("\u2014",", ").Replace("\u2013",", ").Replace("-"," ").Replace("*","");
    var o=new StringBuilder();int i=0;while(i<t.Length){char c=t[i];if(char.IsDigit(c)){long n=0;while(i<t.Length&&(char.IsDigit(t[i])||(t[i]==','&&i+1<t.Length&&char.IsDigit(t[i+1])))){if(t[i]!=','&&n<100000000)n=n*10+(t[i]-'0');i++;}o.Append(Num(n));}
      else if(char.IsLetter(c)||c==39){int s=i;while(i<t.Length&&(char.IsLetter(t[i])||t[i]==39))i++;string w=t.Substring(s,i-s);o.Append(Say.ContainsKey(w)?Say[w]:w);}else{o.Append(c);i++;}}return o.ToString();}
  static readonly int[] St={7,8,9,10,11,12,13,14,16,17,19,21,23,25,28,31,34,37,41,45,50,55,60,66,73,80,88,97,107,118,130,143,157,173,190,209,230,253,279,307,337,371,408,449,494,544,598,658,724,796,876,963,1060,1166,1282,1411,1552,1707,1878,2066,2272,2499,2749,3024,3327,3660,4026,4428,4871,5358,5894,6484,7132,7845,8630,9493,10442,11487,12635,13899,15289,16818,18500,20350,22385,24623,27086,29794,32767};static readonly int[] Ix={-1,-1,-1,-1,2,4,6,8};
  static byte[] Ima(short[] s){var o=new byte[4+(s.Length+1)/2];int p=0,x=0;for(int i=0;i<s.Length;i++){int st=St[x],d=s[i]-p,c=0;if(d<0){c=8;d=-d;}int q=st>>3;if(d>=st){c|=4;d-=st;q+=st;}if(d>=st>>1){c|=2;d-=st>>1;q+=st>>1;}if(d>=st>>2){c|=1;q+=st>>2;}p=Math.Max(-32768,Math.Min(32767,(c&8)!=0?p-q:p+q));x=Math.Max(0,Math.Min(88,x+Ix[c&7]));o[4+i/2]|=(byte)((i&1)==0?c:c<<4);}return o;}
  static void Save(string file,float[] x,int sr){
    int a=0,z=x.Length;while(a<z&&Math.Abs(x[a])<.006)a++;while(z>a&&Math.Abs(x[z-1])<.006)z--;a=Math.Max(0,a-sr/40);z=Math.Min(x.Length,z+sr/16);if(z-a<sr/20)throw new Exception("silent");
    double e=0;int n=0;for(int i=a;i<z;i++)if(Math.Abs(x[i])>.01){e+=x[i]*x[i];n++;}double g=.15/Math.Sqrt(e/Math.Max(1,n)+1e-9);
    int m=z-a;var pcm=new short[m];for(int i=a;i<z;i++){double v=x[i]*g,f=Math.Min(1,Math.Min((i-a)/(sr*.008),(z-1-i)/(sr*.03)));if(Math.Abs(v)>.8)v=Math.Sign(v)*(.8+.19*Math.Tanh((Math.Abs(v)-.8)/.19));pcm[i-a]=(short)(v*f*32000);}
    if(file.EndsWith(".ima")){var w=new List<byte>(Ima(pcm));int k=sr/25,c=0;for(int i=0;i+k<=m;i+=k){double q=0;for(int j=0;j<k;j+=8)q+=Math.Abs((int)pcm[i+j])/32768.0;w.Add((byte)(255*Math.Max(0,Math.Min(1,q/(k/8.0)*5.5-.06))));c++;}w.AddRange(BitConverter.GetBytes(c));File.WriteAllBytes(file+".part",w.ToArray());}else using(var w=new BinaryWriter(File.Create(file+".part"))){w.Write("RIFF".ToCharArray());w.Write(36+m*2);w.Write("WAVEfmt ".ToCharArray());w.Write(16);w.Write((short)1);w.Write((short)1);w.Write(sr);w.Write(sr*2);w.Write((short)2);w.Write((short)16);w.Write("data".ToCharArray());w.Write(m*2);
      foreach(var s in pcm)w.Write(s);}
    if(File.Exists(file))File.Delete(file);File.Move(file+".part",file);}
}
