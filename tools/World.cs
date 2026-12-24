// Offline world baker for Ashen Realms: terrain, erosion, rivers that join, places, roads, ground layers, trees, map.
// Every place of 0.4.0 (tools/old_world.json) keeps its number and name, so older saves still fit; the rest is new.
using System; using System.IO; using System.IO.Compression; using System.Text; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.Threading.Tasks; using System.Globalization;
public static class World {
  const int W=4352,H=4224; const float C=4f,K=2.25f; static float OX=W*C/2, OZ=H*C/2;
  static float[] h=new float[W*H]; static byte[] reg=new byte[W*H], look=new byte[W*H], road=new byte[W*H], river=new byte[W*H], occ=new byte[W*H];
  static Random R=new Random(77);
  // regions: 0 Frosthelm 1 Eldergrove 2 Blackmarsh 3 Ironvale 4 Ashen 5 Coast 6 Hollowdeep(underground) 7 Withered 8 Goldenreach 9 Stormfang
  static float[] CX={250*K,-2350*K,-1850*K,-250*K,2350*K,2500*K,0,2400*K,500*K,-2150*K}, CZ={-2550*K,150*K,2150*K,-250*K,-2250*K,2350*K,999999,-50*K,1900*K,-2100*K};
  static int[] LV={20,6,11,1,25,8,16,18,4,14}; const float VX=2500*K,VZ=-2350*K;
  static uint Hs(int x,int y,int s){uint n=(uint)(x*374761393+y*668265263+s*974634777);n=(n^(n>>13))*1274126177u;return n^(n>>16);}
  static float Hf(int x,int y,int s){return (Hs(x,y,s)&0xffffff)/16777215f;}
  static float N(float x,float y,int s){int xi=(int)Math.Floor(x),yi=(int)Math.Floor(y);float fx=x-xi,fy=y-yi;fx=fx*fx*fx*(fx*(fx*6-15)+10);fy=fy*fy*fy*(fy*(fy*6-15)+10);
    float a=Hf(xi,yi,s),b=Hf(xi+1,yi,s),c=Hf(xi,yi+1,s),d=Hf(xi+1,yi+1,s);return (a+(b-a)*fx+(c-a)*fy+(a-b-c+d)*fx*fy)*2-1;}
  static float F(float x,float y,int s,int o){float v=0,a=.5f;for(int i=0;i<o;i++){v+=a*N(x,y,s+i);float t=x*1.6f+y*1.2f;y=y*1.6f-x*1.2f;x=t;a*=.5f;}return v;}
  // ridges come from slopes, not from values on a grid, so ranges wander freely
  static float Gd(int xi,int yi,int s,float fx,float fy){double a=(Hs(xi,yi,s)&0xffff)*(6.2831853/65536);return (float)Math.Cos(a)*fx+(float)Math.Sin(a)*fy;}
  static float Pn(float x,float y,int s){int xi=(int)Math.Floor(x),yi=(int)Math.Floor(y);float fx=x-xi,fy=y-yi;float u=fx*fx*fx*(fx*(fx*6-15)+10),v=fy*fy*fy*(fy*(fy*6-15)+10);float a=Gd(xi,yi,s,fx,fy),b=Gd(xi+1,yi,s,fx-1,fy),c=Gd(xi,yi+1,s,fx,fy-1),d=Gd(xi+1,yi+1,s,fx-1,fy-1);return (a+(b-a)*u+(c-a)*v+(a-b-c+d)*u*v)*1.5f;}
  static float Rg(float x,float y,int s,int o){float wx=F(x*1.3f,y*1.3f,s+60,3)*.55f,wy=F(x*1.3f+9,y*1.3f+4,s+63,3)*.55f;x+=wx;y+=wy;float v=0,a=.5f,p=1;for(int i=0;i<o;i++){float n=1-Math.Min(1,Math.Abs(Pn(x,y,s+i))*1.25f);n*=n;v+=a*n*p;p=.25f+n*.85f;float t=x*1.6f+y*1.2f;y=y*1.6f-x*1.2f;x=t;a*=.5f;}return v;}
  static float SS(float a,float b,float x){x=Math.Max(0,Math.Min(1,(x-a)/(b-a)));return x*x*(3-2*x);}
  static float Hr(int r,float x,float z){switch(r){
    case 0:return 60+Rg(x/1500,z/1500,10,8)*760+Rg(x/420,z/420,12,4)*95*SS(-.3f,.3f,F(x/900,z/900,15,2))+F(x/200,z/200,11,3)*25;
    case 1:return 40+F(x/800,z/800,20,6)*105+Rg(x/500,z/500,21,3)*18;
    case 2:return 2.2f+F(x/160,z/160,30,4)*9+Math.Max(0,F(x/900,z/900,31,3))*30;
    case 3:return 24+F(x/900,z/900,40,6)*52+SS(.12f,.4f,F(x/1300,z/1300,46,2))*Rg(x/500,z/500,47,5)*150;
    case 4:{float v=70+Rg(x/1100,z/1100,50,7)*400;float d=(float)Math.Sqrt((x-VX)*(x-VX)+(z-VZ)*(z-VZ));float cone=620*(1-SS(60,1700,d));if(d<200)cone-=170*(1-SS(60,200,d));return Math.Max(v*SS(200,1200,d),0)+cone;}
    case 5:return 3+F(x/520,z/520,60,6)*70;
    case 7:return 28+F(x/700,z/700,70,6)*70-Rg(x/260,z/260,75,3)*16+SS(.1f,.4f,F(x/1100,z/1100,77,2))*Rg(x/420,z/420,78,5)*110;
    case 8:return 36+F(x/700,z/700,80,5)*85;
    case 9:{float v=60+Rg(x/1300,z/1300,90,7)*520;float q=34+F(x/800,z/800,95,2)*14;float t=(float)Math.Floor(v/q)*q;return v*.45f+(t+q*SS(.45f,1,(v-t)/q))*.55f+Rg(x/300,z/300,96,3)*22;}
    default:return 0;}}
  static int I(float x,float z){int i=(int)((x+OX)/C+.5f),j=(int)((z+OZ)/C+.5f);i=Math.Max(1,Math.Min(W-2,i));j=Math.Max(1,Math.Min(H-2,j));return j*W+i;}
  static float X(int k){return (k%W)*C-OX;} static float Z(int k){return (k/W)*C-OZ;}
  static float Slope(int k){float a=h[k+1]-h[k-1],b=h[k+W]-h[k-W];return (float)Math.Sqrt(a*a+b*b)/(2*C);}
  class P{public string n,t,s;public int r,lv;public float x,z,y,rad,a;}
  static List<P> places=new List<P>();
  static void Heights(){
    Parallel.For(0,H,j=>{float[] w=new float[10];for(int i=0;i<W;i++){float x=i*C-OX,z=j*C-OZ;
      float wx=x+F(x/2100,z/2100,1,6)*2300,wz=z+F(x/2100,z/2100,5,6)*2300;float best=1e9f;int bi=0;float sum=0;float[] dd=new float[10];
      for(int r=0;r<10;r++){if(r==6)continue;float dx=wx-CX[r],dz=wz-CZ[r];dd[r]=(float)Math.Sqrt(dx*dx+dz*dz);if(dd[r]<best){best=dd[r];bi=r;}}
      float v=0;for(int r=0;r<10;r++){if(r==6)continue;float t=(float)Math.Exp(-(dd[r]-best)/330f);if(t<.01f)continue;v+=t*Hr(r,x,z);sum+=t;}
      // what grows here: near a border the lands run into each other in patches, then in tufts
      float lb=1e9f;int li=bi;for(int r=0;r<10;r++){if(r==6||dd[r]-best>900)continue;float q=dd[r]+F(x/230,z/230,400+r*7,5)*620+(Hf(i,j,500+r)-.5f)*330;if(q<lb){lb=q;li=r;}}look[j*W+i]=(byte)li;
      v/=sum;float ex=Math.Abs(x/OX),ez=Math.Abs(z/OZ);float e=(1-(float)Math.Pow(ex*ex*ex*ex+ez*ez*ez*ez,.25))*3750*K+F(x/2300,z/2300,3,8)*2600-900;e=Math.Min(e,Math.Min(OX-Math.Abs(x),OZ-Math.Abs(z))-40);float m=SS(0,420,e);
      if(bi==5){float isl=SS(-.12f,.1f,F(x/560,z/560,64,4)+.08f+(1900-Math.Min(1900,(float)Math.Sqrt((x-1600*K)*(x-1600*K)+(z-1700*K)*(z-1700*K))))/3200);m*=isl;}
      h[j*W+i]=(v+14)*m-14-(1-m)*22;reg[j*W+i]=(byte)bi;}});}
  static void Erode(int drops){for(int n=0;n<drops;n++){float px=(float)R.NextDouble()*(W-4)+2,py=(float)R.NextDouble()*(H-4)+2,dx=0,dy=0,sp=1,wa=1,se=0;
      for(int s=0;s<46;s++){int x=(int)px,y=(int)py,k=y*W+x;float u=px-x,v=py-y;float a=h[k],b=h[k+1],c=h[k+W],d=h[k+W+1];float gx=(b-a)*(1-v)+(d-c)*v,gy=(c-a)*(1-u)+(d-b)*u;float ho=a*(1-u)*(1-v)+b*u*(1-v)+c*(1-u)*v+d*u*v;
        dx=dx*.12f-gx*.88f;dy=dy*.12f-gy*.88f;float l=(float)Math.Sqrt(dx*dx+dy*dy);if(l<1e-5f)break;dx/=l;dy/=l;float nx=px+dx,ny=py+dy;if(nx<2||ny<2||nx>=W-3||ny>=H-3)break;
        int x2=(int)nx,y2=(int)ny,k2=y2*W+x2;float u2=nx-x2,v2=ny-y2;float hn=h[k2]*(1-u2)*(1-v2)+h[k2+1]*u2*(1-v2)+h[k2+W]*(1-u2)*v2+h[k2+W+1]*u2*v2;float dh=hn-ho;
        if(hn<-3)break;float cap=Math.Max(-dh,.02f)*sp*wa*2.2f;
        if(se>cap||dh>0){float q=dh>0?Math.Min(dh,se):(se-cap)*.25f;se-=q;h[k]+=q*(1-u)*(1-v);h[k+1]+=q*u*(1-v);h[k+W]+=q*(1-u)*v;h[k+W+1]+=q*u*v;}
        else{float q=Math.Min((cap-se)*.22f,-dh);se+=q;for(int yy=-1;yy<=1;yy++)for(int xx=-1;xx<=1;xx++)h[k+yy*W+xx]-=q*(xx==0&&yy==0?.24f:xx==0||yy==0?.12f:.07f);}
        sp=(float)Math.Sqrt(Math.Max(0,sp*sp-dh*2));sp=Math.Min(sp,4);wa*=.975f;px=nx;py=ny;}}}
  class Heap{int[] a=new int[1<<16];float[] p=new float[1<<16];public int n;public void Push(int v,float q){if(n==a.Length){Array.Resize(ref a,n*2);Array.Resize(ref p,n*2);}int i=n++;while(i>0){int j=(i-1)/2;if(p[j]<=q)break;a[i]=a[j];p[i]=p[j];i=j;}a[i]=v;p[i]=q;}
    public int Pop(){int r=a[0];n--;int v=a[n];float q=p[n];int i=0;while(true){int c=i*2+1;if(c>=n)break;if(c+1<n&&p[c+1]<p[c])c++;if(p[c]>=q)break;a[i]=a[c];p[i]=p[c];i=c;}a[i]=v;p[i]=q;return r;}}
  static int[] D={1,-1,W,-W,W+1,W-1,-W+1,-W-1};
  static List<List<float[]>> rivers=new List<List<float[]>>();
  static void Rivers(){int[] par=new int[W*H];float[] f=new float[W*H];bool[] vis=new bool[W*H];Heap q=new Heap();
    for(int k=0;k<W*H;k++){int x=k%W,y=k/W;par[k]=-1;if(x==0||y==0||x==W-1||y==H-1){vis[k]=true;f[k]=h[k];q.Push(k,h[k]);}}
    while(q.n>0){int k=q.Pop();int x=k%W,y=k/W;if(x==0||y==0||x==W-1||y==H-1){for(int d=0;d<4;d++){int m=k+D[d];if(m<0||m>=W*H||Math.Abs(m%W-x)>1||vis[m])continue;vis[m]=true;par[m]=k;f[m]=Math.Max(h[m],f[k]);q.Push(m,f[m]);}continue;}
      for(int d=0;d<8;d++){int m=k+D[d];if(vis[m])continue;vis[m]=true;par[m]=k;f[m]=Math.Max(h[m],f[k]);q.Push(m,f[m]+(float)Hf(m%W,m/W,9)*.4f);}}
    // springs, the longest way to the sea first
    var src=new List<KeyValuePair<int,int>>();for(int t=0;t<60000&&src.Count<150;t++){float x=((float)R.NextDouble()*2-1)*(OX-600),z=((float)R.NextDouble()*2-1)*(OZ-600);int k=I(x,z);if(h[k]<18||reg[k]==4&&h[k]>260||h[k]>420)continue;bool ok=true;foreach(var o in src){float dx=X(o.Key)-x,dz=Z(o.Key)-z;if(dx*dx+dz*dz<800*800)ok=false;}if(!ok)continue;int n=0;for(int m=k;m>=0&&h[m]>-2f&&n<20000;m=par[m])n++;if(n>220)src.Add(new KeyValuePair<int,int>(k,n));}
    src.Sort((a,b)=>b.Value.CompareTo(a.Value));
    int[] own=new int[W*H],at=new int[W*H];for(int i=0;i<own.Length;i++)own[i]=-1;var raw=new List<List<int>>();var jo=new List<int>();var ja=new List<int>();
    foreach(var s in src){if(raw.Count>=95)break;var l=new List<int>();int k=s.Key;while(k>=0&&own[k]<0&&h[k]>-2f&&l.Count<20000){l.Add(k);k=par[k];}bool jn=k>=0&&own[k]>=0;if(l.Count<(jn?110:200))continue;
      // two streams may not run side by side for long
      int close=0;for(int i=0;i<l.Count;i+=4){bool c=false;for(int b=-9;b<=9&&!c;b+=3)for(int a=-9;a<=9;a+=3){int m=l[i]+b*W+a;if(m>0&&m<W*H&&own[m]>=0){c=true;break;}}if(c)close+=4;}if(close>60)continue;
      int id=raw.Count;for(int i=0;i<l.Count;i++){own[l[i]]=id;at[l[i]]=i;}raw.Add(l);jo.Add(jn?own[k]:-1);ja.Add(jn?at[k]:0);}
    var acc=new List<float[]>();foreach(var l in raw){var a=new float[l.Count];for(int i=0;i<a.Length;i++)a[i]=i+30;acc.Add(a);}
    for(int i=raw.Count-1;i>=0;i--)if(jo[i]>=0){float add=acc[i][acc[i].Length-1];var a=acc[jo[i]];for(int j=ja[i];j<a.Length;j++)a[j]+=add*SS(0,30,j-ja[i]+4);}
    int joins=0;for(int n=0;n<raw.Count;n++){var l=raw[n];var line=new List<float[]>();float wl=1e9f;float floor=-.15f;List<float[]> pa=null;int pi=0;if(jo[n]>=0){pa=rivers[jo[n]];pi=Math.Min(pa.Count-1,ja[n]/2);floor=pa[pi][1];joins++;}
      for(int i=0;i<l.Count;i+=2){float x=0,z=0;int c=0;for(int j=Math.Max(0,i-6);j<=Math.Min(l.Count-1,i+6);j++){x+=X(l[j]);z+=Z(l[j]);c++;}x/=c;z/=c;float mn=Math.Min(h[l[i]],h[I(x,z)]);wl=Math.Min(wl,Math.Max(mn-.9f,floor));
        float wd=(2.6f+Math.Min(11.5f,(float)Math.Sqrt(acc[n][i])*.17f))*(1+.28f*F(i*.07f,n*9.1f,340,2));line.Add(new[]{x,wl,z,wd});}
      if(pa!=null){var e=pa[pi];int m=line.Count;for(int j=0;j<8&&j<m;j++){var p=line[m-1-j];float t=1-j/8f;t=t*t*(3-2*t);p[0]+=(e[0]-p[0])*t;p[2]+=(e[2]-p[2])*t;p[1]+=(e[1]-p[1])*t;}for(int j=1;j<4&&pi+j<pa.Count;j++)line.Add(new[]{pa[pi+j][0],pa[pi+j][1]-.02f,pa[pi+j][2],Math.Min(line[m-1][3],pa[pi+j][3]*.8f)});}
      rivers.Add(line);}
    // first every bank, then every bed, so no stream walls off another
    foreach(var line in rivers)foreach(var p in line){int rr=(int)(p[3]/C)+7;int c=I(p[0],p[2]);int cx=c%W,cy=c/W;for(int yy=-rr;yy<=rr;yy++)for(int xx=-rr;xx<=rr;xx++){int a=cx+xx,b=cy+yy;if(a<1||b<1||a>=W-1||b>=H-1)continue;int m=b*W+a;float dx=X(m)-p[0],dz=Z(m)-p[2];float d=(float)Math.Sqrt(dx*dx+dz*dz);
        if(d<p[3]+1){river[m]=2;continue;}float sl=.42f+.35f*Hf(m%W/3,m/W/3,41);float t=p[1]+.35f+(d-p[3]-1)*sl;if(h[m]>t)h[m]=t;if(h[m]<p[1]+.3f&&d<p[3]+9&&h[m]>-1.5f)h[m]=p[1]+.35f;if(river[m]==0&&d<p[3]+4+10*Hf(m%W/2,m/W/2,43))river[m]=1;}}
    foreach(var line in rivers)foreach(var p in line){int rr=(int)(p[3]/C)+3;int c=I(p[0],p[2]);int cx=c%W,cy=c/W;for(int yy=-rr;yy<=rr;yy++)for(int xx=-rr;xx<=rr;xx++){int a=cx+xx,b=cy+yy;if(a<1||b<1||a>=W-1||b>=H-1)continue;int m=b*W+a;float dx=X(m)-p[0],dz=Z(m)-p[2];float d=(float)Math.Sqrt(dx*dx+dz*dz);if(d>p[3]+2.5f)continue;
        float u=d/(p[3]+1);float t=u>1?p[1]+.08f:p[1]-.35f-(1.3f+p[3]*.09f)*(1-SS(.25f,1,u));if(h[m]>t)h[m]=t;}}
    // the water follows its bed: never deeper than a man, never floating, always downhill, and level with the stream it meets
    for(int n=0;n<rivers.Count;n++){var line=rivers[n];float lo=jo[n]>=0?line[line.Count-1][1]:-.15f;float up=1e9f;for(int i=0;i<line.Count;i++){var p=line[i];float bed=h[I(p[0],p[2])];float y=Math.Min(p[1],bed+1.55f+p[3]*.09f);y=Math.Max(lo,Math.Min(up,y));p[1]=y;up=y;}}
    Console.WriteLine("rivers "+rivers.Count+" joined "+joins);}
  static string[] A1={"Thorn","Raven","Wolf","Ash","Grim","Stone","Oak","Winter","Storm","Hollow","Iron","Silver","Black","Elder","Mist","Fallow","Amber","Kings","Hart","Dusk","Bram","Cold","Red","Moss","Alder","Birch","Copper","Crow","Deer","East","Falcon","Fern","Gold","Green","Hazel","High","Lark","Long","Marsh","North","Otter","Pine","Rook","Rose","Salt","Swan","Wheat","White"},A2={"wick","ford","stead","hollow","mere","fall","watch","field","barrow","holt","crest","ham","bury","gate","moor","dale","brook","bridge","cross","den","glen","haven","hurst","ley","marsh","mill","ridge","shire","well","wood"};
  static string[] D1={"Whispering","Sunken","Forgotten","Shattered","Weeping","Crimson","Silent","Frozen","Burning","Hollow","Nameless","Broken","Gilded","Howling","Rotting","Starless","Bleeding","Ancient","Lost","Cursed","Drowned","Faded","Hungry","Iron","Laughing","Moonlit","Patient","Restless","Sleeping","Thorned","Veiled","Wandering"},D2={"King","Pilgrim","Serpent","Widow","Giant","Martyr","Raven","Oathbreaker","Smith","Moon","Warden","Beggar","Prophet","Hound","Crown","Abbot","Bride","Captain","Dreamer","Elk","Falcon","Hermit","Jester","Knight","Lantern","Miller","Orphan","Queen","Shepherd","Twins"};
  static HashSet<string> used=new HashSet<string>();
  static string Nm(string[] a,string[] b,string pre,string mid){for(int i=0;;i++){string s=pre+a[R.Next(a.Length)]+mid+b[R.Next(b.Length)]+(i>400?" II":"");if(used.Add(s))return s;}}
  static bool Free(float x,float z,float r,float gap){foreach(var p in places){float dx=p.x-x,dz=p.z-z,m=p.rad+r+gap;if(dx*dx+dz*dz<m*m)return false;}return true;}
  static P Add(string t,string n,string s,int r,float x,float z,float rad,bool flat){int k=I(x,z);float sum=0;int c=0;for(float a=0;a<6.28f;a+=.4f)for(float q=0;q<=rad;q+=Math.Max(4,rad/3)){sum+=h[I(x+(float)Math.Cos(a)*q,z+(float)Math.Sin(a)*q)];c++;}float y=Math.Max(sum/c,2.2f);
    if(flat){float bl=Math.Max(rad*.85f,rad>60?70:0)+6;int rr=(int)((rad+bl)/C)+2;int cx=k%W,cy=k/W;for(int yy=-rr;yy<=rr;yy++)for(int xx=-rr;xx<=rr;xx++){int a=cx+xx,b=cy+yy;if(a<1||b<1||a>=W-1||b>=H-1)continue;int m=b*W+a;float dx=X(m)-x,dz=Z(m)-z,d=(float)Math.Sqrt(dx*dx+dz*dz);float w=1-SS(rad+5,rad+5+bl,d);if(river[m]>0)w=0;h[m]=h[m]+(y-h[m])*w;if(d<rad+6)occ[m]=1;}}
    int lv=LV[r]+R.Next(0,4);var p=new P{n=n,t=t,s=s,r=r,lv=lv,x=x,z=z,y=y,rad=rad,a=(float)(R.NextDouble()*6.28)};places.Add(p);return p;}
  // the gates: a city has three (left, right, front), a town two (left, right), a castle one in front
  static P Gate(P p,P to){if(p.t=="ruin")return p;float[][] g=p.t=="city"?new[]{new[]{1f,0f},new[]{-1f,0f},new[]{0f,1f}}:p.t=="town"?new[]{new[]{1f,0f},new[]{-1f,0f}}:new[]{new[]{0f,1f}};P o=null;float b=1e18f;foreach(var d in g){float q=p.rad+9;float x=p.x+(d[0]*(float)Math.Cos(p.a)+d[1]*(float)Math.Sin(p.a))*q,z=p.z+(-d[0]*(float)Math.Sin(p.a)+d[1]*(float)Math.Cos(p.a))*q;float e=(x-to.x)*(x-to.x)+(z-to.z)*(z-to.z);if(e<b){b=e;o=new P{x=x,z=z};}}return o;}
  static bool Find(int r,float rad,float gap,float maxSl,float x0,float z0,float spread,out float ox,out float oz){ox=oz=0;for(int tr=0;tr<9000;tr++){float s=spread*(1+tr/1500f);float x=x0+((float)R.NextDouble()*2-1)*s,z=z0+((float)R.NextDouble()*2-1)*s;if(Math.Abs(x)>OX-400||Math.Abs(z)>OZ-400)continue;int k=I(x,z);if(r>=0&&reg[k]!=r)continue;if(!Free(x,z,rad,gap))continue;bool ok=true;float lo=1e9f,hi=-1e9f;for(float a=0;a<6.28f&&ok;a+=.35f)for(float q=0;q<=rad*1.2f;q+=Math.Max(5,rad/6)){int m=I(x+(float)Math.Cos(a)*q,z+(float)Math.Sin(a)*q);if(h[m]<1.2f&&q<rad||river[m]>0){ok=false;break;}lo=Math.Min(lo,h[m]);hi=Math.Max(hi,h[m]);}
        if(!ok||(hi-lo)/(2*rad)>maxSl*(1+tr/3000f))continue;ox=x;oz=z;return true;}return false;}
  static float Sz(string t,string s,float o){return t=="city"&&s!="under"?230:t=="town"?100:t=="castle"?74:t=="ruin"?60:o;}
  static float SlM(string t){return t=="city"||t=="town"?.24f:t=="castle"?.34f:t=="dungeon"||t=="shrine"||t=="nest"?.65f:.4f;}
  static void Old(string file){var inv=CultureInfo.InvariantCulture;var ms=System.Text.RegularExpressions.Regex.Matches(File.ReadAllText(file),"\\{\"id\":(\\d+),\"name\":\"([^\"]*)\",\"type\":\"([^\"]*)\",\"sub\":\"([^\"]*)\",\"region\":(\\d+),\"lv\":(\\d+),\"x\":([-\\d.]+),\"y\":[-\\d.]+,\"z\":([-\\d.]+),\"rad\":([\\d.]+)");
    float capx=0,capz=0,nx=0,nz=0;foreach(System.Text.RegularExpressions.Match m in ms)if(m.Groups[2].Value=="Aldermere"){capx=float.Parse(m.Groups[7].Value,inv);capz=float.Parse(m.Groups[8].Value,inv);}
    foreach(System.Text.RegularExpressions.Match m in ms)used.Add(m.Groups[2].Value);
    // the capital first (it is the anchor), but every place keeps its number
    var tmp=new P[ms.Count];for(int pass=0;pass<3;pass++)foreach(System.Text.RegularExpressions.Match m in ms){int id=int.Parse(m.Groups[1].Value);string n=m.Groups[2].Value,t=m.Groups[3].Value,s=m.Groups[4].Value;int r=int.Parse(m.Groups[5].Value);int ps=n=="Aldermere"?0:t=="city"||s=="prologue"||n=="Fallowmere"||s=="varkhul"?1:2;if(ps!=pass)continue;
      float x=float.Parse(m.Groups[7].Value,inv),z=float.Parse(m.Groups[8].Value,inv),o=float.Parse(m.Groups[9].Value,inv);float rad=Sz(t,s,o);
      if(pass==0){nx=capx*K;nz=capz*K;}float dx=x-capx,dz=z-capz,d=(float)Math.Sqrt(dx*dx+dz*dz);float f=1.18f+(K-1.18f)*SS(700,2600,d);float tx=(pass==0?capx*K:nx+dx*f),tz=(pass==0?capz*K:nz+dz*f);if(d>2600){tx=x*K;tz=z*K;}
      float ox,oz;P p;if(s=="varkhul"){ox=VX;oz=VZ;}else if(!Find(r==6?3:r,rad,t=="city"||t=="town"?60:26,SlM(t),tx,tz,pass==0?300:d<900?90:260,out ox,out oz)&&!Find(-1,rad,14,1.2f,tx,tz,400,out ox,out oz)){Console.WriteLine("NO ROOM "+n);ox=tx;oz=tz;}
      p=Add(t,n,s,r==6?3:r,ox,oz,rad,true);p.r=r;p.lv=int.Parse(m.Groups[6].Value);tmp[id]=p;if(pass==0){nx=ox;nz=oz;}}
    places.Clear();places.AddRange(tmp);}
  static void Places(string old){Old(old);int n0=places.Count;float x,z;
    string[] cn={"Isenvard","Skaldrheim","Winterhelm","Frostgard","Lorivael","Thessaril","Greenspire","Aelindor","Gloamwater","Reedhaven","Sallowmoor","Fenwarden","Kingsbridge","Hammerfell Cross","Rowanmark","Stagshead","Emberwatch","Karag Dur","Obsidian Gate","Sootmarket","Gullrock","Tidewatch","Coral Bay","Seven Sails","Greywall","Mournhold","Saint Orrin","Last Lantern","Sunmere","Barleycourt","Honeywell","Larkspire","Thunderkeep","Highcairn","Eaglemoot","Runestead"};
    int[] rg={0,1,2,3,4,5,7,8,9};for(int i=0;i<cn.Length;i++){int r=rg[i/4];if(Find(r,170,130,.24f,CX[r],CZ[r],2300,out x,out z)){used.Add(cn[i]);Add("city",cn[i],"",r,x,z,170,true);}else Console.WriteLine("NO CITY "+cn[i]);}
    var want=new Dictionary<string,int>{{"town",4},{"castle",4},{"dungeon",4},{"camp",4},{"giantcamp",4},{"nest",4},{"shrine",4}};float[] gap={90,70,40,40,60,60,45};int gi=0;
    foreach(var e in want){for(int r=0;r<10;r++){if(r==6)continue;int have=0;for(int i=0;i<n0;i++)if(places[i].t==e.Key&&(places[i].r==r))have++;for(int i=0;i<have*e.Value;i++){float rad=e.Key=="town"?85+R.Next(30):e.Key=="castle"?66+R.Next(16):e.Key=="dungeon"?13:e.Key=="camp"?18:e.Key=="giantcamp"?24:e.Key=="nest"?26:9;if(!Find(r,rad,gap[gi],SlM(e.Key),CX[r],CZ[r],2700,out x,out z))continue;string n,s="";
          switch(e.Key){case "town":n=Nm(A1,A2,"","");break;case "castle":{string[] pre={"Fort ","Castle ","Keep of "};int q=R.Next(3);n=q==2?Nm(D1,D2,"Keep of the "," "):Nm(A1,A2,pre[q],"");s=r==7?"undead":r==5?"pirate":R.Next(4)==0?"legion":"bandit";break;}
            case "dungeon":{string[] sub={"crypt","cave","mine","ruin","temple"},sn={"Crypt","Cavern","Mine","Ruins","Temple"};int q=R.Next(5);s=sub[q];if(r==4&&q==1)s="lava";if(r==0&&q==1)s="ice";n=Nm(D1,D2,sn[q]+" of the "," ");break;}
            case "camp":n=Nm(A1,A2,"","")+" Camp";s=r==9||r==1?"goblin":r==7?"necro":r==5?"pirate":"bandit";break;case "giantcamp":n=Nm(A1,D2,""," ")+"'s Fire";break;case "nest":n=Nm(A1,D2,""," ")+"'s Roost";break;default:n=Nm(D1,D2,"Shrine of the "," ");break;}
          Add(e.Key,n,s,r,x,z,rad,true);}}gi++;}}
  static List<float[]> bridges=new List<float[]>();
  static void Road(P a0,P b0){P a=Gate(a0,b0),b=Gate(b0,a0);int w=W/2,hh=H/2;Func<float,float,int> ix=(x,z)=>{int k=I(x,z);return (k/W/2)*w+(k%W)/2;};int s=ix(a.x,a.z),e=ix(b.x,b.z);int ex=e%w,ey=e/w,sx=s%w,sy=s/w;int mg=70+(Math.Abs(ex-sx)+Math.Abs(ey-sy))/3;int x0=Math.Max(2,Math.Min(ex,sx)-mg),x1=Math.Min(w-3,Math.Max(ex,sx)+mg),y0=Math.Max(2,Math.Min(ey,sy)-mg),y1=Math.Min(hh-3,Math.Max(ey,sy)+mg);int bw=x1-x0+1,bh=y1-y0+1;
    float[] g=new float[bw*bh];int[] par=new int[bw*bh];for(int i=0;i<g.Length;i++)g[i]=1e18f;Heap q=new Heap();int S0=(sy-y0)*bw+sx-x0,E0=(ey-y0)*bw+ex-x0;g[S0]=0;par[S0]=-1;q.Push(S0,0);int[] dx={1,-1,0,0,1,1,-1,-1},dy={0,0,1,-1,1,-1,1,-1};
    while(q.n>0){int k=q.Pop();if(k==E0)break;int x=k%bw,y=k/bw;int fk=(y+y0)*2*W+(x+x0)*2;for(int d=0;d<8;d++){int nx=x+dx[d],ny=y+dy[d];if(nx<0||ny<0||nx>=bw||ny>=bh)continue;int m=ny*bw+nx,fm=(ny+y0)*2*W+(nx+x0)*2;float len=d<4?1:1.414f;float sl=Math.Abs(h[fm]-h[fk])/(len*8);float c=len*(1+sl*14+sl*sl*160);if(h[fm]<.6f)c+=60;if(river[fm]==2)c+=16;if(occ[fm]==1)c+=25;if(road[fm]>0)c*=.35f;float ng=g[k]+c;if(ng<g[m]-1e-4f){g[m]=ng;par[m]=k;float ddx=nx+x0-ex,ddy=ny+y0-ey;q.Push(m,ng+(float)Math.Sqrt(ddx*ddx+ddy*ddy)*.35f);}}}
    if(g[E0]>1e17f)return;var pts=new List<float[]>();for(int k=E0;k>=0;k=par[k])pts.Add(new[]{X((k/bw+y0)*2*W+(k%bw+x0)*2),Z((k/bw+y0)*2*W+(k%bw+x0)*2)});for(int it=0;it<4;it++){var q2=new List<float[]>(pts);for(int i=1;i<pts.Count-1;i++)q2[i]=new[]{(pts[i-1][0]+pts[i][0]*2+pts[i+1][0])/4,(pts[i-1][1]+pts[i][1]*2+pts[i+1][1])/4};pts=q2;}
    float[] ys=new float[pts.Count];for(int i=0;i<ys.Length;i++)ys[i]=h[I(pts[i][0],pts[i][1])];for(int it=0;it<5;it++)for(int i=1;i<ys.Length-1;i++)ys[i]=(ys[i-1]+ys[i]*2+ys[i+1])/4;
    int bs=-1;for(int i=0;i<pts.Count-1;i++){int k0=I(pts[i][0],pts[i][1]);bool wet=river[k0]==2||h[k0]<.2f;if(wet&&bs<0)bs=Math.Max(0,i-1);if(!wet&&bs>=0){if(i-bs<22){var p=pts[bs];var r=pts[Math.Min(i+1,pts.Count-1)];bool dup=false;foreach(var o in bridges)if(Math.Abs((o[0]+o[2])/2-(p[0]+r[0])/2)+Math.Abs((o[1]+o[3])/2-(p[1]+r[1])/2)<20)dup=true;if(!dup)bridges.Add(new[]{p[0],p[1],r[0],r[1]});}bs=-1;}
      for(int st=0;st<3;st++){float t=st/3f;float x=pts[i][0]+(pts[i+1][0]-pts[i][0])*t,z=pts[i][1]+(pts[i+1][1]-pts[i][1])*t,yy=ys[i]+(ys[i+1]-ys[i])*t;int c=I(x,z);for(int b2=-2;b2<=2;b2++)for(int a2=-2;a2<=2;a2++){int m=c+b2*W+a2;if(m<0||m>=W*H)continue;float ddx=X(m)-x,ddz=Z(m)-z,dd=(float)Math.Sqrt(ddx*ddx+ddz*ddz);if(river[m]==2||h[m]<.4f)continue;if(dd<3.2f)road[m]=(byte)Math.Max((int)road[m],2);else if(dd<6&&road[m]==0)road[m]=1;if(dd<7&&occ[m]==0&&river[m]==0)h[m]+=(yy-h[m])*(dd<4?.6f:.25f);}}}
    }
  static void Roads(){var c=places.FindAll(p=>(p.t=="city"&&p.s!="under")||p.t=="town"||p.s=="prologue");int st=c.FindIndex(p=>p.n=="Aldermere");var inn=new List<P>{c[st]};var outt=new List<P>(c);outt.RemoveAt(st);while(outt.Count>0){float b=1e18f;P pa=null,pb=null;foreach(var a in inn)foreach(var o in outt){float d=(a.x-o.x)*(a.x-o.x)+(a.z-o.z)*(a.z-o.z);if(d<b){b=d;pa=a;pb=o;}}Road(pa,pb);inn.Add(pb);outt.Remove(pb);}
    var ct=c.FindAll(p=>p.t=="city");for(int i=0;i<ct.Count;i++){var o=new List<P>(ct);o.Remove(ct[i]);var me=ct[i];o.Sort((p,q)=>((p.x-me.x)*(p.x-me.x)+(p.z-me.z)*(p.z-me.z)).CompareTo((q.x-me.x)*(q.x-me.x)+(q.z-me.z)*(q.z-me.z)));Road(me,o[0]);if(i<9)Road(me,o[1]);}
    foreach(var k in places)if(k.t=="castle"){P best=null;float b=1e18f;foreach(var o in c){float d=(o.x-k.x)*(o.x-k.x)+(o.z-k.z)*(o.z-k.z);if(d<b){b=d;best=o;}}if(b<1100*1100)Road(k,best);}}
  static byte[] G=new byte[W*H*4];
  static void Ground(){int[] ga={4,1,8,0,6,5,0,11,10,13},gb={3,0,2,0,15,0,0,2,0,0},cl={3,3,3,3,15,3,3,15,3,3};
    Parallel.For(1,H-1,j=>{for(int i=1;i<W-1;i++){int k=j*W+i;float x=X(k),z=Z(k),y=h[k];int r=look[k];float n=F(x/60,z/60,200,3),n2=F(x/260,z/260,210,3);float nn=n+(Hf(i,j,215)-.5f)*.22f;int g=ga[r];
      // no snow is painted here any more: the seasons lay it down and take it away, only the high peaks keep theirs
      if(r==0){if(y<190+n2*120+(Hf(i,j,216)-.5f)*60)g=n2>.12f?13:0;else if(nn>.22f)g=3;}else if(nn>.2f)g=gb[r];
      if(r==5)g=y<4.5f+nn*4?5:0;if(r==9){if(y>330+n2*110+(Hf(i,j,217)-.5f)*50)g=4;else if(nn>.26f)g=3;}if((r==3||r==8)&&reg[k]==r){if(n2>.17f&&Slope(k)<.13f&&y>4&&occ[k]==0&&river[k]==0){float cell=Hf((int)Math.Floor(x/44),(int)Math.Floor(z/44),6);if(cell>.35f)g=cell>.7f?14:(r==8?10:0);}}
      if(r==4&&reg[k]==4&&y>40){float lv=Math.Abs(N(x/170,z/170,55));if(lv<.035f&&Slope(k)<.35f&&occ[k]==0&&road[k]==0)g=7;float d=(float)Math.Sqrt((x-VX)*(x-VX)+(z-VZ)*(z-VZ));if(d>62&&d<100)g=7;}
      if(y<1.6f&&r!=2)g=5;if(y<-2)g=r==2?8:5;if(river[k]==2)g=Hf(i/2,j/2,44)>.45f?3:8;if(river[k]==1&&g!=7){float q=Hf(i,j,45);if(q>.62f)g=r==4?6:2;else if(q>.5f)g=3;}if(road[k]==2&&occ[k]==0)g=9;if(road[k]==1&&occ[k]==0)g=2;
      int o=k*4;G[o]=(byte)g;G[o+1]=(byte)cl[r];G[o+2]=reg[k];
      int gd=(g==0||g==1||g==10||g==13)?255:(g==11||g==8)?110:0;if(occ[k]==1||river[k]==2||Slope(k)>.7f)gd=0;G[o+3]=(byte)gd;}});
    for(int k=0;k<W*H;k++)if(k%W==0||k%W==W-1||k/W==0||k/W==H-1){G[k*4]=5;G[k*4+1]=3;G[k*4+2]=reg[k];}}
  // kinds: 0 pine 1 snowpine 2 oak 3 elder 4 dead 5 willow 6 palm 7 burnt 8 birch 9 rock 10 bigrock 11 bush 12 ore 13 herb 14 mushroom 15 crystal 16 beech 17 maple 18 cypress 19 young pine 20 tall pine 21 apple 22 fern 23 fallen log 24 stump 25 cherry 26 reeds 27 poplar
  static float[][] MIX={new[]{1,.45f,19,.22f,20,.13f,0,.1f,24,.02f,23,.03f,11,.05f},new[]{3,.035f,2,.2f,16,.2f,0,.1f,20,.1f,17,.05f,8,.05f,22,.17f,11,.05f,23,.03f,24,.015f},new[]{5,.32f,4,.2f,26,.27f,22,.06f,23,.06f,11,.09f},new[]{2,.24f,16,.18f,8,.11f,17,.06f,21,.07f,27,.06f,19,.05f,11,.15f,22,.03f,23,.02f,24,.03f},new[]{7,.86f,23,.07f,24,.07f},new[]{6,.5f,18,.14f,2,.12f,26,.1f,11,.14f},null,new[]{4,.7f,24,.1f,23,.1f,17,.03f,11,.07f},new[]{8,.27f,17,.16f,27,.13f,18,.09f,21,.1f,2,.08f,25,.05f,11,.12f},new[]{0,.3f,20,.25f,19,.2f,1,.05f,23,.04f,24,.03f,11,.09f,22,.04f}};
  static int[] cnt=new int[28];
  static void Trees(string dir){const float ST=5.6f;int cw=W/32,ch=H/32;using(var bw=new BinaryWriter(new GZipStream(File.Create(dir+"/trees.bin"),CompressionLevel.Optimal))){var all=new List<byte[]>[cw*ch];for(int i=0;i<all.Length;i++)all[i]=new List<byte[]>();
    float[] den={.3f,.85f,.4f,.24f,.13f,.26f,0,.17f,.24f,.3f};
    for(int j=1;j<H*C/ST-1;j++)for(int i=1;i<W*C/ST-1;i++){float x=(i+(float)R.NextDouble())*ST-OX,z=(j+(float)R.NextDouble())*ST-OZ;int k=I(x,z);int r=look[k];float y=h[k];if(y<1.3f&&!(r==2&&y>-.5f))continue;if(river[k]==2||road[k]>0||occ[k]==1)continue;float s=Slope(k);int g=G[k*4];if(g==14||g==7)continue;
      float f=F(x/260,z/260,300,3);float d=den[r]*(r==1?.55f+.55f*SS(-.4f,.1f,f):SS(-.22f,.3f,f)*2.3f)*(1-SS(330,520,y));double q=R.NextDouble();int kind=-1;float sc=.72f+(float)(R.NextDouble()*R.NextDouble())*.95f;
      if(s<.8f&&q<d){double t=R.NextDouble();var m=MIX[r];for(int a=0;a<m.Length;a+=2){kind=(int)m[a];t-=m[a+1];if(t<0)break;}if(kind==6&&y>16)kind=2;if(kind==26&&river[k]!=1&&y>5)kind=11;}
      else if(river[k]==1&&q<d+.14&&r!=4&&r!=0)kind=R.NextDouble()<.7?26:5;
      else if(q>.991){kind=R.NextDouble()<.25?10:9;}else if(q>.9875)kind=13;else if(q>.9862&&(s>.3f||r==0||r==4||r==9))kind=12;else if(q>.982&&(r==1||r==2))kind=14;else if(q>.985&&(r==4||r==0))kind=15;
      if(kind<0)continue;cnt[kind]++;int cx=(int)((x+OX)/128),cz=(int)((z+OZ)/128);float lx=(x+OX)-cx*128,lz=(z+OZ)-cz*128;ushort ux=(ushort)(lx*511),uz=(ushort)(lz*511);all[cz*cw+cx].Add(new byte[]{(byte)ux,(byte)(ux>>8),(byte)uz,(byte)(uz>>8),(byte)kind,(byte)Math.Min(255,sc*100)});}
    int off=0;for(int i=0;i<all.Length;i++){bw.Write(off);bw.Write(all[i].Count);off+=all[i].Count;}foreach(var l in all)foreach(var b in l)bw.Write(b);trs=cw*ch*8+off*6;Console.WriteLine("props "+off);}}
  static int trs=0;
  static void Map(string dir){int[] pc={0x6d7f45,0x3f5a34,0x7b6547,0x77706a,0xdfe3e6,0xcbb888,0x57504e,0xd0622a,0x57573c,0xa8895e,0xa59a4c,0x6b5b4c,0xb8cdd6,0x74805a,0xa08a4c,0x3f3a3c};int w=W/2,hh=H/2;using(var b=new Bitmap(w,hh,PixelFormat.Format32bppArgb)){for(int y=0;y<hh;y++)for(int x=0;x<w;x++){int k=Math.Min(H-2,y*2+1)*W+Math.Min(W-2,x*2+1);k=Math.Max(k,W+1);int c=pc[G[k*4]];float r=c>>16,g=(c>>8)&255,bl=c&255;float l=1+(h[k-1]-h[k+1]+h[k-W]-h[k+W])*.045f;l=Math.Max(.5f,Math.Min(1.45f,l));if(h[k]<0||river[k]==2){float d=Math.Max(0,Math.Min(1,-h[k]/20));r=122-50*d;g=134-44*d;bl=128-30*d;l=1;}
        r=(r*l*.72f+205*.28f);g=(g*l*.72f+178*.28f);bl=(bl*l*.72f+130*.28f);bool coast=h[k]>=0&&(h[k-2]<0||h[k+2]<0||h[k-2*W<0?k:k-2*W]<0);if(coast){r=70;g=52;bl=36;}if(river[k]==2&&h[k]>=-2){r=70;g=104;bl=122;}if(road[k]==2){r=112;g=74;bl=44;}b.SetPixel(x,y,Color.FromArgb(255,(int)Math.Min(255,r),(int)Math.Min(255,g),(int)Math.Min(255,bl)));}b.Save(dir+"/map.dat",ImageFormat.Png);}}
  static string S(float v){return v.ToString("0.##",CultureInfo.InvariantCulture);}
  public static void Run(string dir,string old){var sw=System.Diagnostics.Stopwatch.StartNew();Heights();Console.WriteLine("heights "+sw.ElapsedMilliseconds);Erode(7200000);Console.WriteLine("erode "+sw.ElapsedMilliseconds);
    // calm the farmland a little and keep the marsh flat
    float[] c=(float[])h.Clone();for(int k=W+1;k<W*H-W-1;k++)h[k]=(c[k]*2+c[k-1]+c[k+1]+c[k-W]+c[k+W])/6;
    Rivers();Places(old);Console.WriteLine("places "+sw.ElapsedMilliseconds);Roads();Console.WriteLine("roads "+sw.ElapsedMilliseconds);foreach(var p in places)p.y=h[I(p.x,p.z)];Ground();Trees(dir);Map(dir);
    using(var bw=new BinaryWriter(new BufferedStream(new GZipStream(File.Create(dir+"/height.bin"),CompressionLevel.Optimal),1<<20))){foreach(float v in h)bw.Write((float)Math.Round(v*32)/32);}using(var gs=new GZipStream(File.Create(dir+"/ground.bin"),CompressionLevel.Optimal))gs.Write(G,0,G.Length);
    var sb=new StringBuilder("{\"w\":"+W+",\"h\":"+H+",\"trees\":"+trs+",\"places\":[");for(int i=0;i<places.Count;i++){var p=places[i];if(i>0)sb.Append(",\n");sb.Append("{\"id\":"+i+",\"name\":\""+p.n+"\",\"type\":\""+p.t+"\",\"sub\":\""+p.s+"\",\"region\":"+p.r+",\"lv\":"+p.lv+",\"x\":"+S(p.x)+",\"y\":"+S(p.y)+",\"z\":"+S(p.z)+",\"rad\":"+S(p.rad)+",\"a\":"+S(p.a)+"}");}
    sb.Append("],\n\"rivers\":[");for(int i=0;i<rivers.Count;i++){if(i>0)sb.Append(",\n");sb.Append("[");for(int j=0;j<rivers[i].Count;j++){var p=rivers[i][j];if(j>0)sb.Append(",");sb.Append(S(p[0])+","+S(p[1])+","+S(p[2])+","+S(p[3]));}sb.Append("]");}
    sb.Append("],\n\"bridges\":[");for(int i=0;i<bridges.Count;i++){var p=bridges[i];if(i>0)sb.Append(",");sb.Append("["+S(p[0])+","+S(p[1])+","+S(p[2])+","+S(p[3])+"]");}sb.Append("]}");File.WriteAllText(dir+"/world.json",sb.ToString());
    int land=0;float mx=0;foreach(float v in h){if(v>0)land++;mx=Math.Max(mx,v);}Console.WriteLine("land km2 "+S(land*C*C/1e6f)+" max "+S(mx)+" rivers "+rivers.Count+" bridges "+bridges.Count);
    var cs=new Dictionary<string,int>();foreach(var p in places){int v;cs.TryGetValue(p.t,out v);cs[p.t]=v+1;}foreach(var e in cs)Console.WriteLine(e.Key+" "+e.Value);Console.WriteLine("kinds "+string.Join(",",cnt)+" total ms "+sw.ElapsedMilliseconds);}
}
