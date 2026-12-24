// The music of Ashen Realms 0.3: soft piano and warm strings for wandering, drums, horns and choir for dragons. All synthesised here.
using System; using System.IO; using System.Collections.Generic; using System.Threading.Tasks;
public class Mus {
  const int SR=32000; static string dir;
  float[] L,R; int N; Random rnd; double beat;
  Mus(double sec,int seed,double bpm){N=(int)(sec*SR);L=new float[N];R=new float[N];rnd=new Random(seed);beat=60/bpm;}
  static double S(double p){return Math.Sin(p*2*Math.PI);} static double E(double t,double d){return Math.Exp(-t/d);} double W(){return rnd.NextDouble()*2-1;}
  static double Hz(double n){return 440*Math.Pow(2,(n-69)/12);}
  void Add(int i,double v,double pan){i%=N;if(i<0)i+=N;L[i]+=(float)(v*Math.Sqrt(1-pan));R[i]+=(float)(v*Math.Sqrt(pan));}
  // ---- instruments ----
  void Piano(double t,double n,double v,double pan){ // felt hammers: few overtones, long gentle ring
    double f=Hz(n);int s=(int)(t*SR);double ring=Math.Min(5.5,3.4*Math.Sqrt(220/f));int len=(int)(Math.Min(7,ring*2)*SR);
    double[] ph=new double[7],inc=new double[7],am=new double[7],de=new double[7];
    for(int k=0;k<7;k++){double m=k+1;inc[k]=f*m*Math.Sqrt(1+.00035*m*m)/SR;am[k]=v*Math.Pow(.42+.12*v,k)*(k==1?1.15:1);if(f*m>5200)am[k]=0;de[k]=Math.Exp(-1.0/(SR*ring/(1+.62*k)));ph[k]=k*.13;}
    double lp=0;for(int i=0;i<len;i++){double y=0;for(int k=0;k<7;k++){ph[k]+=inc[k];y+=S(ph[k])*am[k];am[k]*=de[k];}
      double q=(double)i/SR;if(q<.03){lp+=.08*(W()-lp);y+=lp*v*1.2*(1-q/.03);}
      double e=Math.Min(1,q/.006)*Math.Min(1,(len-i)/(SR*.4));Add(s+i,y*e,pan);}}
  void Pad(double t,double n,double dur,double v,double pan,double bright){ // slow strings, five players a little apart
    double f=Hz(n);int s=(int)(t*SR),len=(int)((dur+1.6)*SR);double[] p={.1,.37,.62,.81,.05},d={1,1.0035,.9968,1.0062,.9941};double a=0,b=0,k=1-Math.Exp(-6.283*Math.Min(4200,f*bright)/SR);
    for(int i=0;i<len;i++){double q=(double)i/SR,x=0;for(int j=0;j<5;j++){p[j]+=f*d[j]*(1+.0022*S((4.4+j*.23)*q+j*.3))/SR;x+=(p[j]%1)*2-1;}a+=k*(x*.2-a);b+=k*(a-b);
      double e=Math.Min(1,q/.9)*(q>dur?Math.Max(0,1-(q-dur)/1.6):1);e=e*e*(3-2*e);Add(s+i,b*v*e,pan);}}
  void Stac(double t,double n,double v,double pan){double f=Hz(n);int s=(int)(t*SR),len=(int)(.34*SR);double p=0,p2=.4,a=0,b=0;for(int i=0;i<len;i++){double q=(double)i/SR;p+=f/SR;p2+=f*1.005/SR;double x=(p%1)+(p2%1)-1;double k=1-Math.Exp(-6.283*(f*3+2600*E(q,.05))/SR);a+=k*(x-a);b+=k*(a-b);Add(s+i,b*v*Math.Min(1,q/.008)*E(q,.13)*Math.Min(1,(len-i)/500.0),pan);}}
  void Horn(double t,double n,double dur,double v,double pan){double f=Hz(n);int s=(int)(t*SR),len=(int)((dur+.35)*SR);double[] p={0,.3,.7};double a=0,b=0;for(int i=0;i<len;i++){double q=(double)i/SR;double e=Math.Min(1,q/.07)*(q>dur?Math.Max(0,1-(q-dur)/.35):1)*(.82+.18*Math.Min(1,q/.4));double sl=1-.012*E(q,.04),x=0;for(int j=0;j<3;j++){p[j]+=f*sl*(1+(j-1)*.0028+.0025*S(5.2*q)*Math.Min(1,q))/SR;x+=(p[j]%1)*2-1;}double k=1-Math.Exp(-6.283*Math.Min(5200,f*(1.2+4.6*e*v*2.2))/SR);a+=k*(x*.33-a);b+=k*(a-b);Add(s+i,b*v*e*1.5,pan);}}
  class F{double y1,y2,x1,x2;double b0,b2,a1,a2;public F(double f,double q){double w=6.28318*f/SR,al=Math.Sin(w)/(2*q),a0=1+al;b0=al/a0;b2=-al/a0;a1=-2*Math.Cos(w)/a0;a2=(1-al)/a0;}public double Go(double x){double y=b0*x+b2*x2-a1*y1-a2*y2;x2=x1;x1=x;y2=y1;y1=y;return y;}}
  void Choir(double t,double n,double dur,double v,double pan,int vow,double att){ // men and women on an open vowel
    double[][] fm={new[]{700,1150,2600.0},new[]{420,820,2500.0},new[]{330,750,2300.0}};double f=Hz(n);int s=(int)(t*SR),len=(int)((dur+.9)*SR);var fs=new F[3];for(int i=0;i<3;i++)fs[i]=new F(fm[vow][i],5+i*2);double[] p={0,.2,.5,.8},br={0,0,0,0};
    for(int i=0;i<len;i++){double q=(double)i/SR,x=0;for(int j=0;j<4;j++){if(i%800==0)br[j]=W()*.0035;p[j]+=f*(1+br[j]+(j-1.5)*.004+.006*S((4.6+j*.35)*q+j*.21))/SR;double u=p[j]%1;x+=u<.55?Math.Sin(u/.55*Math.PI):-.25;}
      x=x*.25+W()*.02;double y=fs[0].Go(x)*1.0+fs[1].Go(x)*.7+fs[2].Go(x)*.25;double e=Math.Min(1,q/att)*(q>dur?Math.Max(0,1-(q-dur)/.9):1);Add(s+i,y*v*e*2.2,pan);}}
  void Rec(double t,double n,double dur,double v,double pan){ // wooden recorder, kept low and breathy
    double f=Hz(n);int s=(int)(t*SR),len=(int)((dur+.12)*SR);double p=0;var bp=new F(f,3);for(int i=0;i<len;i++){double q=(double)i/SR;p+=f*(1-.01*E(q,.03)+.004*S(5*q)*Math.Min(1,q*1.5))/SR;double e=Math.Min(1,q/.05)*(q>dur?Math.Max(0,1-(q-dur)/.12):1);Add(s+i,(S(p)+.1*S(2*p)+.07*S(3*p)+bp.Go(W())*.35)*v*e,pan);}}
  void Harp(double t,double n,double v,double pan){double f=Hz(n);int s=(int)(t*SR),len=(int)(2.2*SR);for(int i=0;i<len;i++){double q=(double)i/SR;Add(s+i,(S(f*q)*E(q,.7)+.35*S(2*f*q)*E(q,.35)+.14*S(3*f*q)*E(q,.2))*v*Math.Min(1,q/.004)*Math.Min(1,(len-i)/2000.0),pan);}}
  void Taiko(double t,double v,double f,double d){int s=(int)(t*SR);double a=0,b=0;for(int i=0;i<SR*1.4;i++){double q=(double)i/SR;a+=.16*(W()-a);b+=.05*(W()-b);double x=S(f*q+f*.09*(1-E(q,.035)))*E(q,d)*1.2+S(f*1.6*q)*E(q,d*.4)*.35+a*E(q,.018)*1.6+b*E(q,.12)*1.1;Add(s+i,x*v,.5);}}
  void Tick(double t,double v,double pan){int s=(int)(t*SR);double a=0,h=0;for(int i=0;i<SR/6;i++){double q=(double)i/SR;double w=W();a+=.45*(w-a);h+=.1*(a-h);Add(s+i,((a-h)*E(q,.022)+S(210*q)*E(q,.03)*.6)*v,pan);}}
  void Cym(double t,double len,double v){int s=(int)(t*SR);double a=0,h=0;for(int i=0;i<(int)((len+2)*SR);i++){double q=(double)i/SR;double w=W();a+=.7*(w-a);h+=.25*(a-h);double e=q<len?Math.Pow(q/len,2.5):E(q-len,.7);Add(s+i,(a-h)*v*e,.5+.2*S(q*.7));}}
  void Low(double t,double n,double dur,double v){double f=Hz(n);int s=(int)(t*SR),len=(int)((dur+1.5)*SR);double p=0,b=0;for(int i=0;i<len;i++){double q=(double)i/SR;b+=.012*(W()-b);p+=f*(1+.002*S(.23*q))/SR;double e=Math.Min(1,q/1.4)*(q>dur?Math.Max(0,1-(q-dur)/1.5):1);Add(s+i,(S(p)+.4*S(2*p+.3*S(p*.5))+.2*S(3.01*p)+b*2.5)*v*e,.5);}}
  // ---- room, tone and level ----
  void Finish(string name,double wet,double size,double fb,double cut,double peak){
    int[] c={1557,1617,1491,1422,1277,1356,1188,1116},ap={225,556,441};var o=new[]{new float[N],new float[N]};
    Parallel.For(0,2,ch=>{var src=ch==0?L:R;var sum=new double[N*2];foreach(int c0 in c){int d=(int)(c0*size)+ch*37;var buf=new double[d];int p=0;double lp=0;for(int i=0;i<N*2;i++){double y=buf[p];lp=y*.6+lp*.4;buf[p]=src[i%N]+lp*fb;if(++p==d)p=0;sum[i]+=y;}}
      foreach(int a in ap){var buf=new double[a+ch*13];int p=0;for(int i=0;i<N*2;i++){double y=buf[p]-sum[i]*.5;buf[p]=sum[i]+y*.5;if(++p==buf.Length)p=0;sum[i]=y;}}for(int i=0;i<N;i++)o[ch][i]=(float)(sum[i+N]*.125);});
    double la=0,ra=0,k=1-Math.Exp(-6.283*cut/SR);for(int z=0;z<2;z++)for(int i=0;i<N;i++){double l=L[i]+o[0][i]*wet,r=R[i]+o[1][i]*wet;la+=k*(l-la);ra+=k*(r-ra);if(z==1){o[0][i]=(float)la;o[1][i]=(float)ra;}}
    double e2=0;for(int i=0;i<N;i++)e2+=o[0][i]*o[0][i]+o[1][i]*o[1][i];double g=peak/Math.Sqrt(e2/(2*N));
    using(var w=new BinaryWriter(File.Create(dir+"/mus_"+name+".wav"))){int len=N*4;w.Write(new[]{'R','I','F','F'});w.Write(36+len);w.Write("WAVEfmt ".ToCharArray());w.Write(16);w.Write((short)1);w.Write((short)2);w.Write(SR);w.Write(SR*4);w.Write((short)4);w.Write((short)16);w.Write("data".ToCharArray());w.Write(len);
      for(int i=0;i<N;i++){w.Write((short)(Math.Tanh(o[0][i]*g)*31000));w.Write((short)(Math.Tanh(o[1][i]*g)*31000));}}
    Console.WriteLine(name+" "+(N/SR)+" s");}
  // ---- notes written as D4:2 (note, length in beats), _ is a rest ----
  static List<double[]> P(string s){var o=new List<double[]>();foreach(var w in s.Split(new[]{' ','|'},StringSplitOptions.RemoveEmptyEntries)){var a=w.Split(':');double d=double.Parse(a[1],System.Globalization.CultureInfo.InvariantCulture);if(a[0]=="_"){o.Add(new[]{-1,d});continue;}int n="C D EF G A B".IndexOf(a[0][0]);int i=1;if(a[0][i]=='#'){n++;i++;}else if(a[0][i]=='b'){n--;i++;}o.Add(new double[]{n+12*(a[0][i]-'0'+1),d});}return o;}
  delegate void Nt(double t,double n,double d);
  double Play(double t,string s,double tr,Nt f){foreach(var n in P(s)){if(n[0]>=0)f(t,n[0]+tr,n[1]*beat);t+=n[1]*beat;}return t;}
  static int[] Ch(string c){int n="C D EF G A B".IndexOf(c[0]);int i=1;if(c.Length>1&&c[1]=='#'){n++;i++;}else if(c.Length>1&&c[1]=='b'){n--;i++;}string q=c.Substring(i);return q=="m"?new[]{n,n+3,n+7}:q=="M7"?new[]{n,n+4,n+7,n+11}:q=="m9"?new[]{n,n+3,n+7,n+10,n+14}:q=="9"?new[]{n,n+4,n+7,n+14}:q=="s"?new[]{n,n+5,n+7}:new[]{n,n+4,n+7};}
  const string A="D4:2 A4:2 | G4:1 F4:1 E4:1 F4:1 | D4:3 C4:1 | A3:4 | D4:2 A4:2 | C5:1 Bb4:1 A4:1 G4:1 | A4:4 | _:2 A3:1 C4:1";
  const string B="F4:2 C5:2 | Bb4:1.5 A4:.5 G4:1 A4:1 | F4:2 G4:2 | A4:3 C5:1 | D5:2 C5:1 A4:1 | Bb4:2 G4:2 | A4:2 E4:1 C#4:1 | D4:4";
  static string[] CA={"Dm","Bb","F","Am","Dm","Gm","As","A"}, CB={"F","Gm","Bb","A","Dm","Gm","A","Dm"};
  // ---- wandering: a quiet piano that leaves room, like a long walk ----
  static void Wander(string name,int seed,double bpm,int key,string[] ch,int bars,double dens,double pad){
    double bar=240/bpm,bt=bar/4;var m=new Mus(bar*bars,seed,bpm);int[] pent={0,2,4,7,9};var r=m.rnd;int at=9;int[] hook=new int[6];double[] ht={0,1,1.5,2.5,4,5};for(int i=0;i<6;i++){at+=r.Next(5)-2;at=Math.Max(6,Math.Min(13,at));hook[i]=at;}
    Func<int,int> pn=i=>key+pent[((i%5)+5)%5]+12*(int)Math.Floor(i/5.0)-12;
    for(int b=0;b<bars;b++){double t=b*bar;var c=Ch(ch[b%ch.Length]);int sec=(b/8)%4;int low=key-24+c[0];if(low<33)low+=12;
      m.Pad(t,low,bar,.12*pad,.45,3.2);m.Pad(t,key-12+c[2]%12,bar,.075*pad,.65,2.8);if(sec>0)m.Pad(t,key+c[1]%12,bar,.05*pad,.3,2.6);if(sec==2)m.Choir(t,key+c[2]%12,bar,.028*pad,.5,1,1.2);
      m.Piano(t+.01*r.NextDouble(),low,.24,.4);if(r.NextDouble()<.75)m.Piano(t+bt*2,low+7,.13,.45);if(r.NextDouble()<.5)m.Piano(t+bt*(r.Next(2)==0?1:3),low+12+(c[1]-c[0]),.11,.5);
      if(b%2==0&&b%8!=6){double sh=r.Next(3)==0?1:0;for(int i=0;i<6;i++)if(r.NextDouble()<dens+(i==0?.4:0)){int nt=pn(hook[(i+sec)%6]+(sec==3?2:0)+(r.Next(5)==0?1:0));m.Piano(t+(ht[i]+sh)*bt+r.NextDouble()*.02,nt,.13+r.NextDouble()*.08,.38+.24*r.NextDouble());}}
      else if(r.NextDouble()<.5){int nt=pn(hook[r.Next(6)]);m.Piano(t+bt*(2+r.Next(2)),nt,.11,.6);if(r.Next(2)==0)m.Piano(t+bt*(2+r.Next(2))+.02,nt+12,.045,.7);}}
    m.Finish(name,1.15,1.7,.86,4600,.105);}
  // ---- the great theme, slow for the title ----
  static void Title(){double bpm=72;var m=new Mus(240/bpm*32,5,bpm);double bar=4*m.beat;
    for(int s=0;s<4;s++){double t=s*8*bar;var C=s%2==0?CA:CB;string T=s%2==0?A:B;
      for(int b=0;b<8;b++){double q=t+b*bar;var c=Ch(C[b]);int lo=36+c[0];m.Pad(q,lo,bar,.17,.42,4);m.Pad(q,48+c[0],bar,.1,.3,4);m.Pad(q,48+c[1],bar,.08,.55,4);m.Pad(q,48+c[2],bar,.08,.7,4);
        if(s>0){m.Taiko(q,.38,46,.5);if(b%2==1)m.Taiko(q+3*m.beat,.22,58,.3);if(s==3){m.Taiko(q+2*m.beat,.3,52,.4);m.Taiko(q+3.5*m.beat,.2,60,.25);}}
        if(s>=2){m.Choir(q,60+c[0],bar,.1,.35,0,.5);m.Choir(q,60+c[2],bar,.08,.65,0,.5);m.Choir(q,48+c[0],bar,.09,.5,1,.5);}}
      if(s==0)m.Play(t,T,0,(x,n,d)=>{m.Piano(x,n+12,.26,.55);m.Piano(x,n,.18,.45);});else{m.Play(t,T,0,(x,n,d)=>m.Horn(x,n,d*.94,.17,.6));if(s==3)m.Play(t,T,12,(x,n,d)=>m.Pad(x,n,d,.09,.35,4));}
      if(s>0)m.Cym(t-1.5*m.beat,1.5*m.beat,.05);}
    m.Finish("menu",.9,1.7,.86,6500,.16);}
  // ---- towns: recorder and harp in an easy three ----
  static void Town(){double bpm=104;var m=new Mus(180/bpm*48,9,bpm);double bar=3*m.beat;string[] c1={"Gm","F","Gm","Dm","Bb","F","Gm","Gm"},c2={"Bb","F","Gm","Dm","Eb","Bb","Dm","Gm"};
    string t1="G4:2 A4:1 | Bb4:1.5 C5:.5 A4:1 | G4:2 F4:1 | D4:3 | F4:1.5 G4:.5 A4:1 | C5:2 A4:1 | Bb4:1 A4:1 F#4:1 | G4:3",t2="D5:2 C5:1 | C5:1 Bb4:1 A4:1 | Bb4:2 G4:1 | A4:3 | G4:1 A4:1 Bb4:1 | D5:2 Bb4:1 | A4:1 G4:1 F#4:1 | G4:3";
    for(int s=0;s<6;s++){double t=s*8*bar;bool two=s%3==2;var C=two?c2:c1;for(int b=0;b<8;b++){double q=t+b*bar;var c=Ch(C[b]);m.Pad(q,48+c[0]-(c[0]>5?12:0),bar,.09,.5,3);m.Harp(q,48+c[0]-(c[0]>5?12:0),.24,.4);if(s%2==1||two){m.Harp(q+m.beat,48+c[1],.1,.45);m.Harp(q+2*m.beat,48+c[2],.1,.55);}if(s>1){m.Taiko(q,.1,82,.14);m.Tick(q+2*m.beat,.035,.6);}}
      if(s!=3)m.Play(t,two?t2:t1,0,(x,n,d)=>m.Rec(x,n,d*.92,.13,.58));else m.Play(t,t1,0,(x,n,d)=>m.Piano(x,n,.2,.5));if(s==5||s==4)m.Play(t,s==5?t2:t1,-12,(x,n,d)=>m.Pad(x,n,d,.07,.3,4));}
    m.Finish("town",.7,1.3,.8,5200,.105);}
  // ---- below ground: breath, stone and far voices ----
  static void Deep(){double bpm=50;var m=new Mus(240/bpm*24,13,bpm);double bar=4*m.beat;var r=m.rnd;int[] lo={26,26,27,26,24,26,33,26};for(int b=0;b<24;b++){double q=b*bar;m.Low(q,lo[b%8],bar,.32);m.Pad(q,lo[b%8]+24,bar,.05,.35,2);if(b%4==2)m.Choir(q,50+(b%8==6?1:0),bar*1.6,.075,.3,2,2);if(b%4==3)m.Choir(q,57-(b%8==7?1:0),bar*1.3,.06,.7,1,2);if(b%4==0){m.Taiko(q,.4,34,.9);m.Taiko(q+.55,.2,34,.9);}if(b%8==5)m.Play(q,"D4:3 F4:1 E4:4",-12,(x,n,d)=>m.Horn(x,n,d,.05,.7));if(b%6==4)m.Piano(q+m.beat*2,38+r.Next(2),.2,.5);}
    m.Finish("dungeon",1.5,2.0,.89,3600,.11);}
  // ---- blades drawn ----
  static void War(string name,int seed,double bpm,int secs,bool dragon){var m=new Mus(240/bpm*8*secs,seed,bpm);double bt=m.beat,bar=4*bt;int[] os={0,0,12,0,0,10,7,3},os2={0,7,12,7,15,12,10,7};
    for(int s=0;s<secs;s++){double t=s*8*bar;int up=dragon&&s>=secs-2?2:0;int kind=dragon?new[]{0,1,2,3,4,1,2,3}[s%8]:new[]{0,1,0,2}[s%4];bool br=dragon&&kind==4;var C=kind==2||kind==3&&dragon?CB:CA;
      for(int b=0;b<8;b++){double q=t+b*bar;var c=Ch(C[b]);int rt=38+up+((c[0]-2+12)%12);if(rt>45)rt-=12;
        if(br){m.Low(q,rt-12,bar,.25);m.Choir(q,50+up+((c[0]+10)%12),bar,.13,.4,1,.8);m.Choir(q,57+up,bar,.09,.65,2,.8);if(b>3)for(int i=0;i<4*(b-3);i++)m.Taiko(q+bar*i/(4*(b-3)),.12+.05*(b-3),62,.16);if(b==6)m.Cym(q,2*bar,.11);continue;}
        for(int i=0;i<8;i++){int n=rt+(b%4==3?os2[i]:os[i]);m.Stac(q+i*bt/2,n,.34,.4);m.Stac(q+i*bt/2,n+12,.17,.6);if(dragon)m.Stac(q+i*bt/2+bt/4,rt+12,.1,.5);}
        double[] hits=dragon?new[]{0,.75,1.5,2,2.75,3.5}:new[]{0,1.5,2,3.5};foreach(var h in hits)m.Taiko(q+h*bt,h==0?.95:h==2?.8:.5,h==0?44:h==2?50:64,h==0?.42:.24);for(int i=1;i<8;i+=2)m.Tick(q+i*bt/2,.1,.35+.3*(i%4==1?1:0));
        if(b==7)for(int i=0;i<6;i++)m.Taiko(q+bt*(2.5+i*.25),.3+.08*i,72-i*3,.18);
        m.Pad(q,50+up+((c[0]+10)%12),bar,.1,.3,6);m.Pad(q,50+up+((c[2]+10)%12),bar,.09,.7,6);
        if(dragon){foreach(var h in new[]{0,1.5,3}){m.Choir(q+h*bt,62+up+((c[0]+10)%12),bt*.55,.2,.35,0,.04);m.Choir(q+h*bt,62+up+((c[2]+10)%12)-(c[2]%12>5?12:0),bt*.55,.16,.65,0,.04);m.Choir(q+h*bt,50+up+((c[0]+10)%12),bt*.55,.2,.5,1,.04);}m.Horn(q,rt,bt*1.4,.24,.4);m.Horn(q+bt*2,rt+(b%2==1?7:0),bt*1.4,.2,.42);}
        else if(s>1){m.Horn(q,rt+12,bt*.8,.13,.4);m.Horn(q+bt*1.5,rt+12,bt*.8,.12,.4);}}
      if(br){m.Play(t,"D4:4 F4:4 | E4:4 A4:4 | D5:8 | _:8",up,(x,n,d)=>m.Horn(x,n,d*.95,.2,.6));continue;}
      if(kind>0){string T=kind==2||kind==3?B:A;m.Play(t,T,up,(x,n,d)=>{m.Horn(x,n,d*.9,.27,.58);if(dragon||s>2)m.Horn(x,n-12,d*.9,.2,.45);if(kind==3)m.Pad(x,n+12,d,.14,.35,7);});}
      if(s>0)m.Cym(t-bar,bar,.09);}
    m.Finish(name,.5,1.25,.8,8500,dragon?.2:.17);}
  // ---- things heard outdoors ----
  static void Birds(){ // a few soft calls, never the same distance apart
    double sec=41;var m=new Mus(sec,3,60);var r=m.rnd;double t=1;while(t<sec-2){int kind=r.Next(4);double f0=1500+r.Next(900),pan=.15+.7*r.NextDouble(),v=.05+.13*r.NextDouble();int n=kind==0?2:kind==1?4+r.Next(3):kind==2?1:3;double q=t;for(int i=0;i<n;i++){double len=kind==2?.34:kind==1?.07:.13+.05*r.NextDouble(),a=f0*(1+(kind==1?.06*(i%2):-.09*i)),b=a*(kind==2?.72:kind==1?1.12:1.18-.3*r.NextDouble());double ph=0;int len2=(int)(len*SR);double nz=0;for(int k=0;k<len2;k++){double u=(double)k/len2;nz+=.3*(r.NextDouble()*2-1-nz);ph+=(a+(b-a)*u+nz*40)/SR;double e=Math.Pow(Math.Sin(Math.PI*Math.Pow(u,.6)),1.5);m.Add((int)(q*SR)+k,(S(ph)+.18*S(2*ph)+nz*.25)*e*v,pan);}q+=len+.05+.09*r.NextDouble();}t+=1.4+r.NextDouble()*3.6;}
    m.Out("birds",.8,3000);}
  static void Stream(){ // running water: a soft rush with bubbles in it
    double sec=23;var m=new Mus(sec,6,60);var r=m.rnd;double a=0,b=0,c=0,d=0;for(int i=0;i<m.N;i++){double q=(double)i/SR,w=m.W(),w2=m.W();a+=.11*(w-a);b+=.02*(a-b);c+=.13*(w2-c);d+=.02*(c-d);double g=.8+.2*S(q*3/sec)*S(q*7/sec);m.L[i]+=(float)((a-b)*.8*g);m.R[i]+=(float)((c-d)*.8*g);}
    for(int n=0;n<900;n++){double t=r.NextDouble()*sec,f=280+r.NextDouble()*r.NextDouble()*1100,v=.02+.07*r.NextDouble()*r.NextDouble(),pan=r.NextDouble();int len=(int)((.03+.05*r.NextDouble())*SR);double ph=0;for(int k=0;k<len;k++){double u=(double)k/len;ph+=f*(1+.55*u)/SR;m.Add((int)(t*SR)+k,S(ph)*Math.Sin(Math.PI*u)*v,pan);}}
    m.Out("stream",.25,4200);}
  static void Night(){ // crickets far off, and an owl now and then
    double sec=37;var m=new Mus(sec,4,60);var r=m.rnd;for(int c=0;c<5;c++){double f=2500+c*260,pan=.1+c*.2,t=c*.4;double v=.012+.006*(c%3);while(t<sec-1){int p=3+r.Next(2);for(int i=0;i<p;i++){int len=(int)(.028*SR);for(int k=0;k<len;k++){double u=(double)k/len;m.Add((int)((t+i*.05)*SR)+k,S(f*k/SR)*Math.Sin(Math.PI*u)*v,pan);}}t+=.55+r.NextDouble()*1.3;}}
    foreach(double t in new[]{7.0,22.5})for(int i=0;i<3;i++){double ph=0;double at=t+new[]{0,.75,1.05}[i];int len=(int)((i==2?.8:.35)*SR);for(int k=0;k<len;k++){double u=(double)k/len;ph+=(370-30*u)/SR;m.Add((int)(at*SR)+k,(S(ph)+.1*S(2*ph))*Math.Sin(Math.PI*Math.Pow(u,.5))*.1,.7);}}
    m.Out("night",.9,2800);}
  void Out(string name,double wet,double cut){string d=dir;Finish("tmp_"+name,wet,1.8,.84,cut,.035);File.Copy(d+"/mus_tmp_"+name+".wav",d+"/"+name+".wav",true);File.Delete(d+"/mus_tmp_"+name+".wav");}
  public static bool Few=false;
  public static void Run(string d){dir=d;if(Few){Stream();return;}var a=new List<Action>{Title,Town,Deep,Birds,Night,Stream,
    ()=>Wander("explore",8,58,65,new[]{"FM7","C","Dm","Bb9","FM7","Am","Bb9","C"},32,.62,1),()=>Wander("explore2",23,54,62,new[]{"Bm","G9","DM7","A","Em","G9","Bm","A"},32,.55,1.1),()=>Wander("night",31,46,60,new[]{"CM7","Am9","FM7","G"},24,.42,1.2),
    ()=>War("battle",19,138,4,false),()=>War("boss",27,150,8,true)};
    Parallel.ForEach(a,new ParallelOptions{MaxDegreeOfParallelism=4},x=>x());}
}
