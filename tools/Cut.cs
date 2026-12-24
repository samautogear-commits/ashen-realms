// Cuts the trailer: takes the filmed pictures, draws the words on them, mixes music, voice and sounds, and writes one AVI (moving JPEG + sound).
using System; using System.IO; using System.Collections.Generic; using System.Drawing; using System.Drawing.Drawing2D; using System.Drawing.Imaging; using System.Text; using System.Threading.Tasks;
public static class Cut {
  const int SR=48000,W=1920,H=1080,FPS=60; static string F,S; static float[] L,R; static double T;
  class Snd{public float[] a,b;public int sr;}
  static Dictionary<string,Snd> ca=new Dictionary<string,Snd>();
  static Snd Wav(string f){Snd s;if(ca.TryGetValue(f,out s))return s;var d=File.ReadAllBytes(f);int ch=BitConverter.ToInt16(d,22);s=new Snd{sr=BitConverter.ToInt32(d,24)};int bits=BitConverter.ToInt16(d,34),fmt=BitConverter.ToInt16(d,20);int o=12;while(Encoding.ASCII.GetString(d,o,4)!="data")o+=8+BitConverter.ToInt32(d,o+4);int len=Math.Min(BitConverter.ToInt32(d,o+4),d.Length-o-8);o+=8;int by=bits/8,n=len/by/ch;s.a=new float[n];s.b=new float[n];
    Func<int,float> g=p=>bits==32&&fmt==3?BitConverter.ToSingle(d,p):bits==16?BitConverter.ToInt16(d,p)/32768f:(d[p]-128)/128f;
    for(int i=0;i<n;i++){s.a[i]=g(o+i*by*ch);s.b[i]=ch>1?g(o+i*by*ch+by):s.a[i];}ca[f]=s;return s;}
  // put a sound at time t; from = where to start in it, dur = how long (0: to its end), fades at both ends
  static void Put(string f,double t,double g,double pitch=1,double from=0,double dur=0,double fi=0,double fo=0,bool loop=false,float[] duck=null){var s=Wav(f);double st=s.sr*pitch/SR;double len=dur>0?dur:(s.a.Length/(double)s.sr-from)/pitch;int n=(int)(len*SR),o=(int)(t*SR);double p=from*s.sr;
    for(int i=0;i<n&&o+i<L.Length;i++,p+=st){if(p>=s.a.Length-1){if(!loop)break;p-=s.a.Length-1;}if(o+i<0)continue;int k=(int)p;float q=(float)(p-k);double e=g;double x=i/(double)SR;if(fi>0&&x<fi)e*=x/fi;if(fo>0&&len-x<fo)e*=Math.Max(0,(len-x)/fo);if(duck!=null)e*=duck[o+i];L[o+i]+=(float)(e*(s.a[k]*(1-q)+s.a[k+1]*q));R[o+i]+=(float)(e*(s.b[k]*(1-q)+s.b[k+1]*q));}}
  class Shot{public string n;public double t,d;public string[] f;}
  class Txt{public double t,d;public string s;public float y,size;}
  static List<Shot> shots=new List<Shot>(); static List<Txt> txt=new List<Txt>();
  static double Sm(double x){x=Math.Max(0,Math.Min(1,x));return x*x*(3-2*x);}
  static void Word(Graphics g,Txt w,double t){double k=(t-w.t)/w.d;double a=Sm((t-w.t)/0.35)*Sm((w.t+w.d-t)/0.35);if(a<=0.01)return;float z=w.size*(float)(1+0.05*k);
    using(var path=new GraphicsPath())using(var ff=new FontFamily("Palatino Linotype"))using(var sf=new StringFormat{Alignment=StringAlignment.Center,LineAlignment=StringAlignment.Center}){
      path.AddString(w.s,ff,(int)FontStyle.Bold,z,new PointF(W/2f,w.y),sf);int A=(int)(255*a);
      using(var p1=new Pen(Color.FromArgb((int)(70*a),0,0,0),z*.30f){LineJoin=LineJoin.Round})g.DrawPath(p1,path);
      using(var p2=new Pen(Color.FromArgb(A,22,10,6),z*.13f){LineJoin=LineJoin.Round})g.DrawPath(p2,path);
      var b=path.GetBounds();using(var br=new LinearGradientBrush(new PointF(0,b.Top-2),new PointF(0,b.Bottom+2),Color.FromArgb(A,255,240,185),Color.FromArgb(A,236,158,48)))g.FillPath(br,path);}}
  static byte[] tv=Mk(); static byte[] Mk(){var t=new byte[256];for(int i=0;i<256;i++)t[i]=(byte)Math.Round(16+i*219/255.0);return t;}
  static void Tv(Bitmap b){var d=b.LockBits(new Rectangle(0,0,W,H),ImageLockMode.ReadWrite,PixelFormat.Format24bppRgb);int n=d.Stride*H;var p=new byte[n];System.Runtime.InteropServices.Marshal.Copy(d.Scan0,p,0,n);for(int i=0;i<n;i++)p[i]=tv[p[i]];System.Runtime.InteropServices.Marshal.Copy(p,0,d.Scan0,n);b.UnlockBits(d);}
  static byte[] Frame(int i,ImageCodecInfo jc,EncoderParameters ep){double t=i/(double)FPS;Shot s=shots[shots.Count-1];foreach(var x in shots)if(t>=x.t-1e-6&&t<x.t+x.d-1e-6){s=x;break;}
    int k=Math.Min(s.f.Length-1,Math.Max(0,(int)Math.Round((t-s.t)*FPS)));double dark=0;
    if(t<1.6)dark=1-Sm(t/1.6);if(t>T-1.3)dark=Math.Max(dark,Sm((t-(T-1.3))/1.1));
    double white=(t>=16&&t<16.14)?(1-(t-16)/.14)*.85:0;double shade=s.n=="title"?0.34*Sm((t-s.t)/.8):0;
        using(var m=new Bitmap(s.f[k]))using(var b=new Bitmap(W,H,PixelFormat.Format24bppRgb))using(var g=Graphics.FromImage(b)){g.DrawImage(m,new Rectangle(0,0,W,H));g.SmoothingMode=SmoothingMode.AntiAlias;
      if(shade>0)using(var br=new SolidBrush(Color.FromArgb((int)(255*shade),6,4,12)))g.FillRectangle(br,0,0,W,H);
      foreach(var w in txt)if(t>=w.t&&t<w.t+w.d)Word(g,w,t);
      if(white>0)using(var br=new SolidBrush(Color.FromArgb((int)(255*white),255,226,180)))g.FillRectangle(br,0,0,W,H);
      if(dark>0)using(var br=new SolidBrush(Color.FromArgb((int)(255*dark),0,0,0)))g.FillRectangle(br,0,0,W,H);
      Tv(b);using(var ms=new MemoryStream()){b.Save(ms,jc,ep);return ms.ToArray();}}}
  static void CC(BinaryWriter w,string s){w.Write(Encoding.ASCII.GetBytes(s));}
  public static void Run(string root,string[] plan,string[] words,string[] cues,double only){F=root+"\\shots\\film\\";S=root+"\\game\\snd\\";T=0;
    foreach(var l in plan){var p=l.Split(' ');var s=new Shot{n=p[0],t=T,d=double.Parse(p[1],System.Globalization.CultureInfo.InvariantCulture)};s.f=Directory.GetFiles(F+p[0],"*.jpg");Array.Sort(s.f);if(s.f.Length<s.d*FPS-1)Console.WriteLine("only "+s.f.Length+" pictures in "+s.n);T+=s.d;shots.Add(s);}
    foreach(var l in words){var p=l.Split('|');txt.Add(new Txt{t=D(p[0]),d=D(p[1]),y=(float)D(p[2]),size=(float)D(p[3]),s=p[4]});}
    int N=(int)Math.Round(T*FPS);L=new float[(int)(T*SR)+1];R=new float[L.Length];
    // the music steps back while the storyteller speaks
    var duck=new float[L.Length];for(int i=0;i<duck.Length;i++)duck[i]=1;foreach(var l in cues){var p=l.Split('|');if(p[0]!="voice")continue;var v=Wav(F+p[2]);double a=D(p[1]),z=a+v.a.Length/(double)v.sr;for(int i=0;i<duck.Length;i++){double t=i/(double)SR;double k=Sm((t-a+.3)/.3)*Sm((z+.4-t)/.4);duck[i]=Math.Min(duck[i],(float)(1-.5*k));}}
    foreach(var l in cues){var p=l.Split('|');if(p[0]=="voice"){double pk=0;foreach(var x in Wav(F+p[2]).a)pk=Math.Max(pk,Math.Abs(x));Put(F+p[2],D(p[1]),.85/Math.Max(.05,pk));}
      else if(p[0]=="music")Put(S+p[2]+".wav",D(p[1]),D(p[3]),1,D(p[4]),D(p[5]),D(p[6]),D(p[7]),true,duck);
      else Put(S+p[2]+".wav",D(p[1]),D(p[3]),D(p[4]),0,D(p[5]),D(p[6]),D(p[7]),D(p[5])>0,duck);}
    foreach(var s in shots){var f=F+s.n+"\\sound.txt";if(!File.Exists(f)||s.n=="dawn")continue;foreach(var l in File.ReadAllLines(f)){var p=l.Split('\t');double t=D(p[1]);if(t<0||t>s.d)continue;string w=S+p[0]+".wav";if(!File.Exists(w))w=S+p[0]+(int)(t*7)%3+".wav";if(!File.Exists(w)||p[0]=="bell"||p[0]=="quest"||p[0]=="level")continue;Put(w,s.t+t,Math.Min(1.1,D(p[2]))*.62,Math.Max(.4,D(p[3])),0,0,0,0,false,duck);}}
    var pcm=new byte[L.Length*4];for(int i=0;i<L.Length;i++){double e=i>L.Length-SR?(L.Length-i)/(double)SR:1;short a=(short)(Math.Tanh(L[i]*1.05)*31500*e),b=(short)(Math.Tanh(R[i]*1.05)*31500*e);pcm[i*4]=(byte)a;pcm[i*4+1]=(byte)(a>>8);pcm[i*4+2]=(byte)b;pcm[i*4+3]=(byte)(b>>8);}
    ImageCodecInfo jc=null;foreach(var c in ImageCodecInfo.GetImageEncoders())if(c.MimeType=="image/jpeg")jc=c;var ep=new EncoderParameters(1);ep.Param[0]=new EncoderParameter(System.Drawing.Imaging.Encoder.Quality,93L);
    if(only>=0){File.WriteAllBytes(root+"\\shots\\cut.jpg",Frame((int)(only*FPS),jc,ep));return;}
    using(var w=new BinaryWriter(File.Create(root+"\\shots\\film\\trailer.avi"))){
      CC(w,"RIFF");w.Write(0);CC(w,"AVI ");CC(w,"LIST");int hl=4+8+56+8+4+8+56+8+40+8+4+8+56+8+16;w.Write(hl);CC(w,"hdrl");CC(w,"avih");w.Write(56);w.Write(1000000/FPS);w.Write(60000000);w.Write(0);w.Write(0x10);w.Write(N);w.Write(0);w.Write(2);w.Write(2000000);w.Write(W);w.Write(H);w.Write(new byte[16]);
      CC(w,"LIST");w.Write(4+8+56+8+40);CC(w,"strl");CC(w,"strh");w.Write(56);CC(w,"vids");CC(w,"MJPG");w.Write(0);w.Write(0);w.Write(0);w.Write(1);w.Write(FPS);w.Write(0);w.Write(N);w.Write(2000000);w.Write(-1);w.Write(0);w.Write((short)0);w.Write((short)0);w.Write((short)W);w.Write((short)H);
      CC(w,"strf");w.Write(40);w.Write(40);w.Write(W);w.Write(H);w.Write((short)1);w.Write((short)24);CC(w,"MJPG");w.Write(W*H*3);w.Write(new byte[16]);
      CC(w,"LIST");w.Write(4+8+56+8+16);CC(w,"strl");CC(w,"strh");w.Write(56);CC(w,"auds");w.Write(0);w.Write(0);w.Write(0);w.Write(0);w.Write(4);w.Write(SR*4);w.Write(0);w.Write(pcm.Length/4);w.Write(SR);w.Write(-1);w.Write(4);w.Write(new byte[8]);CC(w,"strf");w.Write(16);w.Write((short)1);w.Write((short)2);w.Write(SR);w.Write(SR*4);w.Write((short)4);w.Write((short)16);
      long mv=w.BaseStream.Position;CC(w,"LIST");w.Write(0);CC(w,"movi");var ix=new List<int[]>();int per=SR/FPS*4;const int B=48;
      for(int i=0;i<N;i+=B){int n=Math.Min(B,N-i);var o=new byte[n][];int i0=i;Parallel.For(0,n,new ParallelOptions{MaxDegreeOfParallelism=5},j=>{o[j]=Frame(i0+j,jc,ep);});
        for(int j=0;j<n;j++){ix.Add(new[]{0,(int)(w.BaseStream.Position-mv-8),o[j].Length});CC(w,"00dc");w.Write(o[j].Length);w.Write(o[j]);if((o[j].Length&1)==1)w.Write((byte)0);
          int a=(i+j)*per;int c=Math.Min(per,pcm.Length-a);if(c>0){ix.Add(new[]{1,(int)(w.BaseStream.Position-mv-8),c});CC(w,"01wb");w.Write(c);w.Write(pcm,a,c);}}}
      long en=w.BaseStream.Position;CC(w,"idx1");w.Write(ix.Count*16);foreach(var x in ix){CC(w,x[0]==0?"00dc":"01wb");w.Write(0x10);w.Write(x[1]);w.Write(x[2]);}long z=w.BaseStream.Position;w.BaseStream.Position=4;w.Write((uint)(z-8));w.BaseStream.Position=mv+4;w.Write((uint)(en-mv-8));}
    Console.WriteLine("cut "+T+" s, "+N+" pictures");}
  static double D(string s){return double.Parse(s,System.Globalization.CultureInfo.InvariantCulture);}
}
