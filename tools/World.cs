// Offline world baker for Ashen Realms: terrain, erosion, rivers, places, roads, ground layers, trees, map.
using System; using System.IO; using System.Text; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.Threading.Tasks; using System.Globalization;
public static class World {
  const int W=1920,H=1856; const float C=4f; static float OX=W*C/2, OZ=H*C/2;
  static float[] h=new float[W*H]; static byte[] reg=new byte[W*H], road=new byte[W*H], river=new byte[W*H], occ=new byte[W*H];
  static Random R=new Random(77);
  // regions: 0 Frosthelm 1 Eldergrove 2 Blackmarsh 3 Ironvale 4 Ashen 5 Coast 6 Hollowdeep(underground) 7 Withered 8 Goldenreach 9 Stormfang
  static string[] RN={"Frosthelm","Eldergrove","Blackmarsh Hollow","Ironvale","Ashen Peaks","The Shattered Coast","Hollowdeep","The Withered Lands","Goldenreach","Stormfang Highlands"};
  static float[] CX={250,-2350,-1850,-250,2350,2500,0,2400,500,-2150}, CZ={-2550,150,2150,-250,-2250,2350,99999,-50,1900,-2100};
  static int[] LV={20,6,11,1,25,8,16,18,4,14};
  static uint Hs(int x,int y,int s){uint n=(uint)(x*374761393+y*668265263+s*974634777);n=(n^(n>>13))*1274126177u;return n^(n>>16);}
  static float Hf(int x,int y,int s){return (Hs(x,y,s)&0xffffff)/16777215f;}
  static float N(float x,float y,int s){int xi=(int)Math.Floor(x),yi=(int)Math.Floor(y);float fx=x-xi,fy=y-yi;fx=fx*fx*fx*(fx*(fx*6-15)+10);fy=fy*fy*fy*(fy*(fy*6-15)+10);
    float a=Hf(xi,yi,s),b=Hf(xi+1,yi,s),c=Hf(xi,yi+1,s),d=Hf(xi+1,yi+1,s);return (a+(b-a)*fx+(c-a)*fy+(a-b-c+d)*fx*fy)*2-1;}
  static float F(float x,float y,int s,int o){float v=0,a=.5f;for(int i=0;i<o;i++){v+=a*N(x,y,s+i);float t=x*1.6f+y*1.2f;y=y*1.6f-x*1.2f;x=t;a*=.5f;}return v;}
  static float Rg(float x,float y,int s,int o){float v=0,a=.5f,p=1;for(int i=0;i<o;i++){float n=1-Math.Abs(N(x,y,s+i));n*=n;v+=a*n*p;p=n;float t=x*1.6f+y*1.2f;y=y*1.6f-x*1.2f;x=t;a*=.5f;}return v;}
  static float SS(float a,float b,float x){x=Math.Max(0,Math.Min(1,(x-a)/(b-a)));return x*x*(3-2*x);}
  static float Hr(int r,float x,float z){switch(r){
    case 0:return 90+Rg(x/900,z/900,10,6)*430+F(x/200,z/200,11,3)*25;
    case 1:return 38+F(x/600,z/600,20,5)*75;
    case 2:return 2.2f+F(x/160,z/160,30,4)*9;
    case 3:return 20+F(x/700,z/700,40,5)*34;
    case 4:{float v=70+Rg(x/700,z/700,50,6)*260;float d=(float)Math.Sqrt((x-2500)*(x-2500)+(z+2350)*(z+2350));float cone=430*(1-SS(60,1000,d));if(d<170)cone-=130*(1-SS(60,170,d));return Math.Max(v*SS(150,700,d),0)+cone;}
    case 5:return 3+F(x/420,z/420,60,5)*62;
    case 7:return 26+F(x/500,z/500,70,5)*46-Rg(x/260,z/260,75,3)*14;
    case 8:return 34+F(x/520,z/520,80,4)*70;
    case 9:{float v=60+Rg(x/800,z/800,90,5)*300;float t=(float)Math.Floor(v/38)*38;return t+38*SS(.55f,1,(v-t)/38)*1f;}
    default:return 0;}}
  static int I(float x,float z){int i=(int)((x+OX)/C+.5f),j=(int)((z+OZ)/C+.5f);i=Math.Max(1,Math.Min(W-2,i));j=Math.Max(1,Math.Min(H-2,j));return j*W+i;}
  static float X(int k){return (k%W)*C-OX;} static float Z(int k){return (k/W)*C-OZ;}
  static float Slope(int k){float a=h[k+1]-h[k-1],b=h[k+W]-h[k-W];return (float)Math.Sqrt(a*a+b*b)/(2*C);}
  class P{public string n,t,s;public int r,lv;public float x,z,y,rad;}
  static List<P> places=new List<P>();
  static void Heights(){
    Parallel.For(0,H,j=>{float[] w=new float[10];for(int i=0;i<W;i++){float x=i*C-OX,z=j*C-OZ;
      float wx=x+F(x/700,z/700,1,4)*560,wz=z+F(x/700,z/700,5,4)*560;float best=1e9f;int bi=0;float sum=0;float[] dd=new float[10];
      for(int r=0;r<10;r++){if(r==6)continue;float dx=wx-CX[r],dz=wz-CZ[r];dd[r]=(float)Math.Sqrt(dx*dx+dz*dz);if(dd[r]<best){best=dd[r];bi=r;}}
      float v=0;for(int r=0;r<10;r++){if(r==6)continue;float t=(float)Math.Exp(-(dd[r]-best)/110f);if(t<.01f)continue;v+=t*Hr(r,x,z);sum+=t;}
      v/=sum;float ex=Math.Abs(x/OX),ez=Math.Abs(z/OZ);float e=(1-(float)Math.Pow(ex*ex*ex*ex+ez*ez*ez*ez,.25))*3750+F(x/900,z/900,3,6)*620-120;e=Math.Min(e,Math.Min(OX-Math.Abs(x),OZ-Math.Abs(z))-40);float m=SS(0,260,e);
      if(bi==5){float isl=SS(-.12f,.1f,F(x/330,z/330,64,3)+.08f+(900-Math.Min(900,(float)Math.Sqrt((x-1600)*(x-1600)+(z-1700)*(z-1700))))/1500);m*=isl;}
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
    float[][] src={new[]{-300f,-2250f},new[]{700f,-2000f},new[]{-1900f,-1700f},new[]{-2500f,-600f},new[]{1700f,-1700f},new[]{100f,900f},new[]{1500f,300f},new[]{-1200f,500f},new[]{900f,1500f},new[]{-900f,-1500f},new[]{-2800f,900f}};
    foreach(var s in src){int k=I(s[0],s[1]);var raw=new List<int>();float w=h[k];while(k>=0&&h[k]>-2f&&raw.Count<4000){if(river[k]>0&&raw.Count>8){raw.Add(k);break;}raw.Add(k);k=par[k];}
      if(raw.Count<120)continue;var line=new List<float[]>();float wl=1e9f;for(int i=0;i<raw.Count;i+=2){float x=0,z=0;int c=0;float mn=1e9f;for(int j=Math.Max(0,i-5);j<=Math.Min(raw.Count-1,i+5);j++){x+=X(raw[j]);z+=Z(raw[j]);c++;}x/=c;z/=c;mn=Math.Min(h[raw[i]],h[I(x,z)]);wl=Math.Min(wl,Math.Max(mn-.9f,-.15f));float wd=3.5f+Math.Min(9,raw.Count*0f+i*.022f);line.Add(new[]{x,wl,z,wd});}
      foreach(var p in line){int rr=(int)(p[3]/C)+6;int c=I(p[0],p[2]);int cx=c%W,cy=c/W;for(int yy=-rr;yy<=rr;yy++)for(int xx=-rr;xx<=rr;xx++){int a=cx+xx,b=cy+yy;if(a<1||b<1||a>=W-1||b>=H-1)continue;int m=b*W+a;float dx=X(m)-p[0],dz=Z(m)-p[2];float d=(float)Math.Sqrt(dx*dx+dz*dz);float t;
          if(d<p[3]+1){t=p[1]-1.7f*(1-SS(p[3]*.3f,p[3]+1,d))-.35f;if(h[m]>t)h[m]=t;river[m]=2;}else{t=p[1]+.5f+(d-p[3]-1)*.75f;if(h[m]>t)h[m]=t;if(river[m]!=2&&h[m]<p[1]+.35f&&d<p[3]+9&&h[m]>-1.5f)h[m]=p[1]+.4f;if(river[m]==0&&d<p[3]+12)river[m]=1;}}}
      rivers.Add(line);}}
  static string[] A1={"Thorn","Raven","Wolf","Ash","Grim","Stone","Oak","Winter","Storm","Hollow","Iron","Silver","Black","Elder","Mist","Fallow","Amber","Kings","Hart","Dusk","Bram","Cold","Red","Moss"},A2={"wick","ford","stead","hollow","mere","fall","watch","field","barrow","holt","crest","ham","bury","gate","moor","dale"};
  static string[] D1={"Whispering","Sunken","Forgotten","Shattered","Weeping","Crimson","Silent","Frozen","Burning","Hollow","Nameless","Broken","Gilded","Howling","Rotting","Starless","Bleeding","Ancient","Lost","Cursed"},D2={"King","Pilgrim","Serpent","Widow","Giant","Martyr","Raven","Oathbreaker","Smith","Moon","Warden","Beggar","Prophet","Hound","Crown"};
  static HashSet<string> used=new HashSet<string>();
  static string Nm(string[] a,string[] b,string pre,string mid){for(int i=0;;i++){string s=pre+a[R.Next(a.Length)]+mid+b[R.Next(b.Length)]+(i>400?" II":"");if(used.Add(s))return s;}}
  static bool Free(float x,float z,float r,float gap){foreach(var p in places){float dx=p.x-x,dz=p.z-z,m=p.rad+r+gap;if(dx*dx+dz*dz<m*m)return false;}return true;}
  static P Add(string t,string n,string s,int r,float x,float z,float rad,bool flat){int k=I(x,z);float sum=0;int c=0;for(float a=0;a<6.28f;a+=.4f)for(float q=0;q<=rad;q+=Math.Max(4,rad/3)){sum+=h[I(x+(float)Math.Cos(a)*q,z+(float)Math.Sin(a)*q)];c++;}float y=Math.Max(sum/c,2.2f);
    if(flat){int rr=(int)(rad*1.9f/C)+2;int cx=k%W,cy=k/W;for(int yy=-rr;yy<=rr;yy++)for(int xx=-rr;xx<=rr;xx++){int a=cx+xx,b=cy+yy;if(a<1||b<1||a>=W-1||b>=H-1)continue;int m=b*W+a;float dx=X(m)-x,dz=Z(m)-z,d=(float)Math.Sqrt(dx*dx+dz*dz);float w=1-SS(rad,rad*1.85f+6,d);h[m]=h[m]+(y-h[m])*w;if(d<rad+6)occ[m]=1;}}
    int lv=LV[r]+R.Next(0,4);var p=new P{n=n,t=t,s=s,r=r,lv=lv,x=x,z=z,y=y,rad=rad};places.Add(p);return p;}
  static bool Find(int r,float rad,float gap,float maxSl,float x0,float z0,float spread,out float ox,out float oz){ox=oz=0;for(int tr=0;tr<9000;tr++){float s=spread*(1+tr/3000f);float x=x0+((float)R.NextDouble()*2-1)*s,z=z0+((float)R.NextDouble()*2-1)*s;if(Math.Abs(x)>OX-250||Math.Abs(z)>OZ-250)continue;int k=I(x,z);if(r>=0&&reg[k]!=r)continue;if(!Free(x,z,rad,gap))continue;bool ok=true;float lo=1e9f,hi=-1e9f;for(float a=0;a<6.28f&&ok;a+=.52f)for(float q=0;q<=rad*1.25f;q+=Math.Max(5,rad/4)){int m=I(x+(float)Math.Cos(a)*q,z+(float)Math.Sin(a)*q);if(h[m]<1.2f&&q<rad||river[m]>0){ok=false;break;}lo=Math.Min(lo,h[m]);hi=Math.Max(hi,h[m]);}
        if(!ok||(hi-lo)/(2*rad)>maxSl*(1+tr/4000f))continue;ox=x;oz=z;return true;}return false;}
  static void Places(){float x,z;
    string[] cn={"Hvitgard","Sylthariel","Mirefen","Aldermere","Cinderhold","Port Saltspire","Deepholm","Vigil's End","Goldenreach Keep","Stormhall"};
    for(int r=0;r<10;r++){int rr=r==6?3:r;float cx=r==6?-700:CX[r],cz=r==6?-1150:CZ[r];float rad=r==6?26:112;if(!Find(rr,rad,120,.22f,cx,cz,700,out x,out z)){Console.WriteLine("NO CITY "+cn[r]);continue;}used.Add(cn[r]);var p=Add("city",cn[r],r==6?"under":"",rr,x,z,rad,true);if(r==6){p.r=6;p.lv=16;}}
    // prologue village close to the capital
    var cap=places[3];Find(3,46,40,.2f,cap.x+560,cap.z+240,160,out x,out z);Add("ruin","Harrow's Rest","prologue",3,x,z,46,true).lv=1;
    Find(3,55,60,.2f,cap.x+330,cap.z+520,200,out x,out z);Add("town","Fallowmere","",3,x,z,55,true).lv=1;
    int[] tw={4,4,4,6,3,5,0,4,6,3};for(int r=0;r<10;r++)for(int i=0;i<tw[r];i++)if(Find(r,55,130,.25f,CX[r],CZ[r],1100,out x,out z))Add("town",Nm(A1,A2,"",""),"",r,x,z,55,true);
    // story boss arenas
    float vx=2500,vz=-2350;places.Add(new P{n="Maw of Varkhul",t="arena",s="varkhul",r=4,lv=26,x=vx,z=vz,y=h[I(vx,vz)],rad=48});
    {var p=places[places.Count-1];places.RemoveAt(places.Count-1);Add("arena",p.n,p.s,4,vx,vz,48,true).lv=26;}
    object[][] ar={new object[]{"The Breaker's Table","thromgar",9,8},new object[]{"Throne of the Hollow King","hollowking",7,18},new object[]{"Webmother's Glade","webs",1,6},new object[]{"The Drowned Stair","drowned",5,11},new object[]{"Bloodbound Sanctum","azareth",2,14},new object[]{"Colossus Forge","colossus",8,16},new object[]{"The Ashen Crown","nythrax",0,30}};
    foreach(var a in ar){int r=(int)a[2];if(Find(r,46,60,.35f,CX[r],CZ[r],900,out x,out z))Add("arena",(string)a[0],(string)a[1],r,x,z,46,true).lv=(int)a[3];else Console.WriteLine("NO ARENA "+a[0]);}
    int[] w={6,5,4,7,5,4,0,6,7,6};for(int r=0;r<10;r++)for(int i=0;i<w[r];i++)if(Find(r,44,70,.4f,CX[r],CZ[r],1250,out x,out z)){string[] pre={"Fort ","Castle ","Keep of "};int q=R.Next(3);Add("castle",q==2?Nm(D1,D2,"Keep of the "," "):Nm(A1,A2,pre[q],""),r==7?"undead":r==5?"pirate":R.Next(4)==0?"legion":"bandit",r,x,z,44,true);}
    int[] g={17,17,16,20,16,16,0,17,17,16};string[] sub={"crypt","cave","mine","ruin","temple"};string[] sn={"Crypt","Cavern","Mine","Ruins","Temple"};
    for(int r=0;r<10;r++)for(int i=0;i<g[r];i++)if(Find(r,13,45,.6f,CX[r],CZ[r],1350,out x,out z)){int q=R.Next(5);string s=sub[q];if(r==4&&q==1)s="lava";if(r==0&&q==1)s="ice";Add("dungeon",Nm(D1,D2,sn[q]+" of the "," "),s,r,x,z,13,true);}
    int[] cm={4,4,4,6,3,6,0,4,6,3};for(int r=0;r<10;r++)for(int i=0;i<cm[r];i++)if(Find(r,18,40,.4f,CX[r],CZ[r],1300,out x,out z))Add("camp",Nm(A1,A2,"","")+" Camp",r==9||r==1?"goblin":r==7?"necro":r==5?"pirate":"bandit",r,x,z,18,true);
    int[] gc={9,9,9,9,0,0,9,3,9,8};for(int i=0;i<gc.Length;i++)if(Find(gc[i],24,60,.45f,CX[gc[i]],CZ[gc[i]],1100,out x,out z))Add("giantcamp",Nm(A1,D2,""," ")+"'s Fire","",gc[i],x,z,24,true);
    int[] dn={4,4,0,0,9,7,8,5};for(int i=0;i<dn.Length;i++)if(Find(dn[i],26,60,.7f,CX[dn[i]],CZ[dn[i]],1100,out x,out z))Add("nest",Nm(A1,D2,""," ")+"'s Roost","",dn[i],x,z,26,true);
    for(int r=0;r<10;r++)for(int i=0;i<3;i++)if(r!=6&&Find(r,9,40,.6f,CX[r],CZ[r],1200,out x,out z))Add("shrine","Shrine of the "+D1[R.Next(D1.Length)]+" "+D2[R.Next(D2.Length)],"",r,x,z,9,true);}
  static List<List<int>> roads=new List<List<int>>();static List<float[]> bridges=new List<float[]>();
  static void Road(P a,P b){int w=W/2,hh=H/2;Func<float,float,int> ix=(x,z)=>{int k=I(x,z);return (k/W/2)*w+(k%W)/2;};int s=ix(a.x,a.z),e=ix(b.x,b.z);float[] g=new float[w*hh];int[] par=new int[w*hh];for(int i=0;i<g.Length;i++)g[i]=1e18f;Heap q=new Heap();g[s]=0;par[s]=-1;q.Push(s,0);int ex=e%w,ey=e/w;int[] dx={1,-1,0,0,1,1,-1,-1},dy={0,0,1,-1,1,-1,1,-1};
    while(q.n>0){int k=q.Pop();if(k==e)break;int x=k%w,y=k/w;int fk=y*2*W+x*2;for(int d=0;d<8;d++){int nx=x+dx[d],ny=y+dy[d];if(nx<2||ny<2||nx>=w-2||ny>=hh-2)continue;int m=ny*w+nx,fm=ny*2*W+nx*2;float len=d<4?1:1.414f;float sl=Math.Abs(h[fm]-h[fk])/(len*8);float c=len*(1+sl*14+sl*sl*160);if(h[fm]<.6f)c+=60;if(river[fm]==2)c+=14;if(road[fm]>0)c*=.35f;float ng=g[k]+c;if(ng<g[m]-1e-4f){g[m]=ng;par[m]=k;float ddx=nx-ex,ddy=ny-ey;q.Push(m,ng+(float)Math.Sqrt(ddx*ddx+ddy*ddy)*.35f);}}}
    if(g[e]>1e17f)return;var pts=new List<float[]>();for(int k=e;k>=0;k=par[k])pts.Add(new[]{X(k/w*2*W+k%w*2),Z(k/w*2*W+k%w*2)});for(int it=0;it<4;it++){var q2=new List<float[]>(pts);for(int i=1;i<pts.Count-1;i++)q2[i]=new[]{(pts[i-1][0]+pts[i][0]*2+pts[i+1][0])/4,(pts[i-1][1]+pts[i][1]*2+pts[i+1][1])/4};pts=q2;}
    float[] ys=new float[pts.Count];for(int i=0;i<ys.Length;i++)ys[i]=h[I(pts[i][0],pts[i][1])];for(int it=0;it<5;it++)for(int i=1;i<ys.Length-1;i++)ys[i]=(ys[i-1]+ys[i]*2+ys[i+1])/4;
    int bs=-1;for(int i=0;i<pts.Count-1;i++){int k0=I(pts[i][0],pts[i][1]);bool wet=river[k0]==2||h[k0]<.2f;if(wet&&bs<0)bs=Math.Max(0,i-1);if(!wet&&bs>=0){if(i-bs<14){var p=pts[bs];var r=pts[Math.Min(i+1,pts.Count-1)];bool dup=false;foreach(var o in bridges)if(Math.Abs((o[0]+o[2])/2-(p[0]+r[0])/2)+Math.Abs((o[1]+o[3])/2-(p[1]+r[1])/2)<26)dup=true;if(!dup)bridges.Add(new[]{p[0],p[1],r[0],r[1]});}bs=-1;}
      for(int st=0;st<3;st++){float t=st/3f;float x=pts[i][0]+(pts[i+1][0]-pts[i][0])*t,z=pts[i][1]+(pts[i+1][1]-pts[i][1])*t,yy=ys[i]+(ys[i+1]-ys[i])*t;int c=I(x,z);for(int b2=-2;b2<=2;b2++)for(int a2=-2;a2<=2;a2++){int m=c+b2*W+a2;if(m<0||m>=W*H)continue;float ddx=X(m)-x,ddz=Z(m)-z,dd=(float)Math.Sqrt(ddx*ddx+ddz*ddz);if(river[m]==2||h[m]<.4f)continue;if(dd<3.2f)road[m]=(byte)Math.Max((int)road[m],2);else if(dd<6&&road[m]==0)road[m]=1;if(dd<7&&occ[m]==0)h[m]+=(yy-h[m])*(dd<4?.6f:.25f);}}}
    }
  static void Roads(){var c=places.FindAll(p=>p.t=="city"||p.t=="town"||p.s=="prologue");var inn=new List<P>{c[3]};var outt=new List<P>(c);outt.Remove(c[3]);while(outt.Count>0){float b=1e18f;P pa=null,pb=null;foreach(var a in inn)foreach(var o in outt){float d=(a.x-o.x)*(a.x-o.x)+(a.z-o.z)*(a.z-o.z);if(d<b){b=d;pa=a;pb=o;}}Road(pa,pb);inn.Add(pb);outt.Remove(pb);}
    var ct=places.FindAll(p=>p.t=="city");for(int i=0;i<ct.Count;i++){P best=null;float b=1e18f;foreach(var o in ct){if(o==ct[i])continue;float d=(o.x-ct[i].x)*(o.x-ct[i].x)+(o.z-ct[i].z)*(o.z-ct[i].z);if(d<b){b=d;best=o;}}Road(ct[i],best);}
    foreach(var k in places)if(k.t=="castle"){P best=null;float b=1e18f;foreach(var o in c){float d=(o.x-k.x)*(o.x-k.x)+(o.z-k.z)*(o.z-k.z);if(d<b){b=d;best=o;}}if(b<900*900)Road(k,best);}}
  static byte[] G=new byte[W*H*4];static int[] tree=new int[W*H];
  static void Ground(){int[] ga={4,1,8,0,6,5,0,11,10,13},gb={3,0,2,0,15,0,0,2,0,0},cl={3,3,3,3,15,3,3,15,3,3};
    Parallel.For(1,H-1,j=>{for(int i=1;i<W-1;i++){int k=j*W+i;float x=X(k),z=Z(k),y=h[k];int r=reg[k];float n=F(x/60,z/60,200,3),n2=F(x/260,z/260,210,3);int g=ga[r];
      if(r==0){if(y<70+n2*40)g=0;else if(n>.22f)g=3;}else if(n>.2f)g=gb[r];
      if(r==5)g=y<4.5f+n*4?5:0;if(r==9&&y>230+n2*60)g=4;if(r==3||r==8){if(n2>.13f&&Slope(k)<.13f&&y>4&&occ[k]==0&&river[k]==0){float cell=Hf((int)Math.Floor(x/44),(int)Math.Floor(z/44),6);if(cell>.35f)g=cell>.7f?14:(r==8?10:0);}}
      if(r==4&&y>40){float lv=Math.Abs(N(x/170,z/170,55));if(lv<.035f&&Slope(k)<.35f&&occ[k]==0&&road[k]==0)g=7;float d=(float)Math.Sqrt((x-2500)*(x-2500)+(z+2350)*(z+2350));if(d>62&&d<100)g=7;}
      if(y<1.6f&&r!=2)g=r==0?12:5;if(y<-2)g=r==2?8:5;if(river[k]==2)g=r==0?3:8;if(river[k]==1&&n>-.1f&&r!=0)g=r==4?6:2;if(road[k]==2)g=9;if(road[k]==1)g=2;
      int o=k*4;G[o]=(byte)g;G[o+1]=(byte)cl[r];G[o+2]=(byte)r;
      // grass density
      int gd=(g==0||g==1||g==10||g==13)?255:(g==11||g==8)?110:0;if(occ[k]==1||river[k]==2||Slope(k)>.7f)gd=0;G[o+3]=(byte)gd;}});
    for(int k=0;k<W*H;k++)if(k%W==0||k%W==W-1||k/W==0||k/W==H-1){G[k*4]=5;G[k*4+1]=3;G[k*4+2]=reg[k];}}
  // kinds: 0 pine 1 snowpine 2 oak 3 elder 4 dead 5 willow 6 palm 7 burnt 8 birch 9 rock 10 bigrock 11 bush 12 ore 13 herb 14 mushroom 15 crystal
  static int[] cnt=new int[16];
  static void Trees(string dir){int cw=W/32,ch=H/32;using(var bw=new BinaryWriter(File.Create(dir+"/trees.bin"))){var all=new List<byte[]>[cw*ch];for(int i=0;i<all.Length;i++)all[i]=new List<byte[]>();
    float[] den={.35f,1.15f,.42f,.2f,.13f,.22f,0,.16f,.2f,.16f};
    for(int j=1;j<H*C/7-1;j++)for(int i=1;i<W*C/7-1;i++){float x=(i+(float)R.NextDouble())*7-OX,z=(j+(float)R.NextDouble())*7-OZ;int k=I(x,z);int r=reg[k];float y=h[k];if(y<1.3f&&!(r==2&&y>-.5f))continue;if(river[k]==2||road[k]>0||occ[k]==1)continue;float s=Slope(k);int g=G[k*4];if(g==14||g==7)continue;
      float f=F(x/240,z/240,300,3);float d=den[r]*(r==1?1:SS(-.25f,.35f,f)*2.2f);double q=R.NextDouble();int kind=-1;float sc=.8f+(float)R.NextDouble()*.6f;
      if(s<.75f&&q<d){double t=R.NextDouble();switch(r){case 0:kind=y>330?-1:t<.8?1:0;break;case 1:kind=t<.05?3:t<.5?2:t<.8?0:11;break;case 2:kind=t<.45?5:t<.8?4:11;break;case 3:kind=t<.7?2:t<.85?8:11;break;case 4:kind=7;break;case 5:kind=y<14?(t<.8?6:11):2;break;case 7:kind=4;break;case 8:kind=t<.75?8:t<.9?2:11;break;case 9:kind=t<.8?0:11;break;}}
      else if(q>.985){kind=R.NextDouble()<.25?10:9;}else if(q>.979)kind=13;else if(q>.977&&(s>.3f||r==0||r==4||r==9))kind=12;else if(q>.970&&(r==1||r==2))kind=14;else if(q>.976&&(r==4||r==0))kind=15;
      if(kind<0)continue;cnt[kind]++;int cx=(int)((x+OX)/128),cz=(int)((z+OZ)/128);float lx=(x+OX)-cx*128,lz=(z+OZ)-cz*128;ushort ux=(ushort)(lx*511),uz=(ushort)(lz*511);all[cz*cw+cx].Add(new byte[]{(byte)ux,(byte)(ux>>8),(byte)uz,(byte)(uz>>8),(byte)kind,(byte)(sc*100)});}
    int off=0;for(int i=0;i<all.Length;i++){bw.Write(off);bw.Write(all[i].Count);off+=all[i].Count;}foreach(var l in all)foreach(var b in l)bw.Write(b);Console.WriteLine("props "+off);}}
  static void Map(string dir){int[] pc={0x6d7f45,0x3f5a34,0x7b6547,0x77706a,0xdfe3e6,0xcbb888,0x57504e,0xd0622a,0x57573c,0xa8895e,0xa59a4c,0x6b5b4c,0xb8cdd6,0x74805a,0xa08a4c,0x3f3a3c};int w=W/2,hh=H/2;using(var b=new Bitmap(w,hh,PixelFormat.Format32bppArgb)){for(int y=0;y<hh;y++)for(int x=0;x<w;x++){int k=Math.Min(H-2,y*2+1)*W+Math.Min(W-2,x*2+1);k=Math.Max(k,W+1);int c=pc[G[k*4]];float r=c>>16,g=(c>>8)&255,bl=c&255;float l=1+(h[k-1]-h[k+1]+h[k-W]-h[k+W])*.045f;l=Math.Max(.5f,Math.Min(1.45f,l));if(h[k]<0||river[k]==2){float d=Math.Max(0,Math.Min(1,-h[k]/20));r=122-50*d;g=134-44*d;bl=128-30*d;l=1;}
        r=(r*l*.72f+205*.28f);g=(g*l*.72f+178*.28f);bl=(bl*l*.72f+130*.28f);bool coast=h[k]>=0&&(h[k-2]<0||h[k+2]<0||h[k-2*W<0?k:k-2*W]<0);if(coast){r=70;g=52;bl=36;}if(road[k]==2){r=112;g=74;bl=44;}b.SetPixel(x,y,Color.FromArgb(255,(int)Math.Min(255,r),(int)Math.Min(255,g),(int)Math.Min(255,bl)));}b.Save(dir+"/map.dat",ImageFormat.Png);}}
  static string S(float v){return v.ToString("0.##",CultureInfo.InvariantCulture);}
  public static void Run(string dir){var sw=System.Diagnostics.Stopwatch.StartNew();Heights();Console.WriteLine("heights "+sw.ElapsedMilliseconds);Erode(1300000);Console.WriteLine("erode "+sw.ElapsedMilliseconds);
    // calm the farmland a little and keep the marsh flat
    float[] c=(float[])h.Clone();for(int k=W+1;k<W*H-W-1;k++)h[k]=(c[k]*2+c[k-1]+c[k+1]+c[k-W]+c[k+W])/6;
    Rivers();Places();Console.WriteLine("places "+sw.ElapsedMilliseconds);Roads();Console.WriteLine("roads "+sw.ElapsedMilliseconds);foreach(var p in places)p.y=h[I(p.x,p.z)];Ground();Trees(dir);Map(dir);
    using(var bw=new BinaryWriter(File.Create(dir+"/height.bin"))){foreach(float v in h)bw.Write(v);}File.WriteAllBytes(dir+"/ground.bin",G);
    var sb=new StringBuilder("{\"w\":"+W+",\"h\":"+H+",\"places\":[");for(int i=0;i<places.Count;i++){var p=places[i];if(i>0)sb.Append(",\n");sb.Append("{\"id\":"+i+",\"name\":\""+p.n+"\",\"type\":\""+p.t+"\",\"sub\":\""+p.s+"\",\"region\":"+p.r+",\"lv\":"+p.lv+",\"x\":"+S(p.x)+",\"y\":"+S(p.y)+",\"z\":"+S(p.z)+",\"rad\":"+S(p.rad)+"}");}
    sb.Append("],\n\"rivers\":[");for(int i=0;i<rivers.Count;i++){if(i>0)sb.Append(",\n");sb.Append("[");for(int j=0;j<rivers[i].Count;j++){var p=rivers[i][j];if(j>0)sb.Append(",");sb.Append(S(p[0])+","+S(p[1])+","+S(p[2])+","+S(p[3]));}sb.Append("]");}
    sb.Append("],\n\"bridges\":[");for(int i=0;i<bridges.Count;i++){var p=bridges[i];if(i>0)sb.Append(",");sb.Append("["+S(p[0])+","+S(p[1])+","+S(p[2])+","+S(p[3])+"]");}sb.Append("]}");File.WriteAllText(dir+"/world.json",sb.ToString());
    int land=0;float mx=0;foreach(float v in h){if(v>0)land++;mx=Math.Max(mx,v);}Console.WriteLine("land km2 "+S(land*C*C/1e6f)+" max "+S(mx)+" rivers "+rivers.Count+" bridges "+bridges.Count);
    var cs=new Dictionary<string,int>();foreach(var p in places){int v;cs.TryGetValue(p.t,out v);cs[p.t]=v+1;}foreach(var e in cs)Console.WriteLine(e.Key+" "+e.Value);Console.WriteLine("kinds "+string.Join(",",cnt)+" total ms "+sw.ElapsedMilliseconds);}
}
