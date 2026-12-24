// Pixel-art texture baker: 64x64 tileable layers, dithered palettes, plus normal maps made from brightness.
using System; using System.IO; using System.Drawing; using System.Drawing.Imaging;
public static class Tex {
  const int S=64; static int L; static float[,] lum=new float[S,S]; static int[,] col=new int[S,S]; static int[,] al=new int[S,S];
  static int[,] B4={{0,8,2,10},{12,4,14,6},{3,11,1,9},{15,7,13,5}};
  static float Hf(int x,int y,int s){uint n=(uint)(x*374761393+y*668265263+s*974634777);n=(n^(n>>13))*1274126177u;n^=n>>16;return (n&0xffffff)/16777215f;}
  static int M(int a,int m){return ((a%m)+m)%m;}
  static float N(float x,float y,int p,int s){float u=x*p/S,v=y*p/S;int xi=(int)Math.Floor(u),yi=(int)Math.Floor(v);float fx=u-xi,fy=v-yi;fx=fx*fx*(3-2*fx);fy=fy*fy*(3-2*fy);float a=Hf(M(xi,p),M(yi,p),s),b=Hf(M(xi+1,p),M(yi,p),s),c=Hf(M(xi,p),M(yi+1,p),s),d=Hf(M(xi+1,p),M(yi+1,p),s);return a+(b-a)*fx+(c-a)*fy+(a-b-c+d)*fx*fy;}
  static float F(float x,float y,int p,int s){return N(x,y,p,s)*.5f+N(x,y,p*2,s+1)*.3f+N(x,y,p*4,s+2)*.2f;}
  static float V(float x,float y,int p,int s,out float edge,out float id){float u=x*p/S,v=y*p/S;int xi=(int)Math.Floor(u),yi=(int)Math.Floor(v);float a=9,b=9;id=0;for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){int cx=M(xi+i,p),cy=M(yi+j,p);float dx=xi+i+Hf(cx,cy,s)-u,dy=yi+j+Hf(cx,cy,s+1)-v;float d=(float)Math.Sqrt(dx*dx+dy*dy);if(d<a){b=a;a=d;id=Hf(cx,cy,s+2);}else if(d<b)b=d;}edge=b-a;return a;}
  static int Ramp(int[] pal,float t,int x,int y){float q=Math.Max(0,Math.Min(.9999f,t))*(pal.Length-1);int i=(int)q;if(q-i>(B4[y&3,x&3]+.5f)/16)i++;return pal[i];}
  static void P(int x,int y,int[] pal,float t){col[x,y]=Ramp(pal,t,x,y);lum[x,y]=t;al[x,y]=255;}
  static int[] A(params int[] a){return a;}
  static void Brick(int x,int y,int bw,int bh,int[] pal,int mortar,float rough){int row=y/bh;int xx=M(x+(row&1)*bw/2,S);int c=xx/bw;int lx=xx%bw,ly=y%bh;if(lx==0||ly==0){col[x,y]=mortar;lum[x,y]=0;al[x,y]=255;return;}float t=.35f+Hf(c,row,7)*.35f+(F(x,y,8,3)-.5f)*rough;if(ly==1||lx==1)t+=.18f;if(ly==bh-1||lx==bw-1)t-=.18f;P(x,y,pal,t);lum[x,y]=.55f+t*.35f;}
  static void Px(int l,int x,int y){float e,id;float n=F(x,y,4,l*9),n8=F(x,y,8,l*9+4),w=Hf(x,y,l);
    switch(l){
    case 0:P(x,y,A(0x35491f,0x48602a,0x5b7533,0x71893d,0x8b9e4c),n*.6f+w*.45f);break;
    case 1:P(x,y,A(0x1f2b16,0x2f3f1e,0x45522a,0x5c5a30,0x7a6236),n*.65f+w*.35f);if(w>.95f)col[x,y]=0x8a4f26;break;
    case 2:P(x,y,A(0x4a3522,0x5d452d,0x735739,0x8a6c49),n*.8f+w*.25f);if(Hf(x/2,y/2,5)>.97f)col[x,y]=0x9a8f80;break;
    case 3:{float cr=V(x+n8*7,y*.62f+n*9,4,40,out e,out id);float st=F(x*.7f+n*8,y*2.2f,4,33);float t=.12f+id*.26f+st*.55f+(w-.5f)*.16f+(e<.05f?-.22f:e<.12f?.08f:0);P(x,y,A(0x3f3d3e,0x575453,0x6f6b67,0x88837b,0xa49d92),t);lum[x,y]=st*.8f+id*.3f-(e<.05f?.3f:0);break;}
    case 4:P(x,y,A(0xb9c9dc,0xd3deea,0xe8eef4,0xffffff),n*.8f+w*.25f);break;
    case 5:P(x,y,A(0xa58c5a,0xbfa66f,0xd4bd85,0xe6d39e),(float)(.5+.25*Math.Sin((y+n*22)*Math.PI*2/16))+w*.3f-.1f);break;
    case 6:P(x,y,A(0x262325,0x383436,0x4a4545,0x615a58),n*.75f+w*.3f);if(w>.985f)col[x,y]=0x9a4a2a;break;
    case 7:{V(x,y,4,50,out e,out id);if(e<.16f+n*.12f)P(x,y,A(0xd83c0c,0xff7a14,0xffc83c,0xfff2a0),1-e*4);else P(x,y,A(0x1c1416,0x2e2022,0x46302e),n8);break;}
    case 8:P(x,y,A(0x2f2a1d,0x413a27,0x544b32,0x6b6142),n*.8f+w*.2f);if(n>.63f)col[x,y]=0x4b5a35;break;
    case 9:{V(x,y,7,60,out e,out id);P(x,y,A(0x35322f,0x5a5550,0x757068,0x918b80,0xaaa498),e<.1f?0:.3f+id*.45f+w*.15f+e*.2f);break;}
    case 10:P(x,y,A(0x7a6526,0x9a8434,0xb79f45,0xd2bc62),n*.6f+w*.45f);break;
    case 11:P(x,y,A(0x3b2f29,0x51423a,0x67564a,0x7d6b5b),n*.8f+w*.25f);if(V(x,y,4,71,out e,out id)>=0&&e<.05f)col[x,y]=0x2a201c;break;
    case 12:P(x,y,A(0x7fa9c4,0x9cc4da,0xbadcea,0xe4f4fa),n*.9f);V(x,y,4,80,out e,out id);if(e<.04f)col[x,y]=0xeaf8ff;break;
    case 13:P(x,y,A(0x434d2c,0x5a6438,0x747847,0x8d7f56),n*.7f+w*.35f);if(w>.97f)col[x,y]=0x8c5c8c;break;
    case 14:P(x,y,A(0x4c3520,0x64482b,0x7e5e38,0x96743f),(float)(.5+.4*Math.Sin(y*Math.PI*2/8))+w*.2f-.1f);break;
    case 15:{V(x+n8*9,y+n*9,5,910,out e,out id);float e2,i2;V(x+n*7,y+n8*7,11,914,out e2,out i2);float t=.33f+id*.3f+n8*.34f+(w-.5f)*.14f-(e<.07f?.34f:e2<.05f?.14f:0);P(x,y,A(0x131216,0x211f23,0x312e33,0x423e42,0x554f50),t);lum[x,y]=.2f+n8*.5f+id*.25f-(e<.07f?.4f:e2<.05f?.12f:0);break;}
    case 16:Brick(x,y,16,8,A(0x4e4b48,0x68645f,0x827d75,0x9c968b,0xb4ad9f),0x34312f,.6f);break;
    case 17:{int r=y/8;float g=F(x*.35f,y*3,4,r+100);P(x,y,A(0x4a301b,0x634324,0x7d5830,0x97703f),y%8==0?0:.25f+g*.6f+Hf(r,0,3)*.2f);if(y%8==4&&M(x+r*19,32)<2)col[x,y]=0x2c241e;break;}
    case 18:{int r=y/16;int ly=y%16;float st=F(x*4,y*.6f,8,l);float ed=Hf(x,r,181)*4;float t=st*.75f+.14f+ly*.012f;if(ly<2+ed*.6f)t-=.34f;P(x,y,A(0x4c3a1a,0x6d5628,0x8f7538,0xad924b,0xc8ae66),t);lum[x,y]=ly<2+ed*.6f?.1f:.35f+st*.5f;break;}
    case 19:{int r=y/8;int xx=M(x+(r&1)*4,S);int lx=xx%8,ly=y%8;float t=.42f+(Hf(xx/8,r,8)-.5f)*.55f+ly*.035f+w*.08f;bool gap=lx==0||(ly>=6&&(lx==1||lx==7));if(ly==7)t+=.16f;if(ly==0)t=.02f;if(gap)t=0;P(x,y,A(0x331713,0x55271f,0x773a2d,0x99513f,0xb86c55),t);lum[x,y]=gap?0:ly==0?.05f:.3f+ly*.09f;break;}
    case 20:{bool tim=x<5||y<5||Math.Abs(x-y)<4;if(tim)P(x,y,A(0x2e1f14,0x46301e,0x5c4229),n8+.1f);else{P(x,y,A(0xa8997a,0xc2b390,0xd8caa6,0xe6dabb),n*.7f+w*.25f);lum[x,y]*=.4f;}break;}
    case 21:{int a=x%32,b=y%32;bool fr=a<3||b<3||a>29||b>29||Math.Abs(a-16)<1||Math.Abs(b-16)<1;if(fr)P(x,y,A(0x2e1f14,0x46301e),w);else P(x,y,A(0xb8863a,0xe0ab4c,0xf6cf74),.4f+n*.6f);break;}
    case 22:{int p=x%16;P(x,y,A(0x3a2413,0x55371d,0x6f4a28,0x855c34),p==0?0:.3f+F(x*3,y*.4f,4,l)*.6f);if(y%26<4)P(x,y,A(0x2a2a2e,0x4a4a50,0x6a6a70),.5f+w*.3f);if(x>48&&x<54&&y>30&&y<36)col[x,y]=0xc8a24a;break;}
    case 23:P(x,y,A(0xa8a5a8,0xc4c1c0,0xdbd8d2,0xefece4),.3f+n*.6f);if(Math.Abs(F(x,y,4,300)-.5f)<.02f)col[x,y]=0x9a94a0;if(x%32==0||y%32==0)col[x,y]=0x8b878a;break;
    case 24:Brick(x,y,16,8,A(0x3b3f38,0x50554a,0x676b5b,0x7f816d),0x262a24,.6f);if(n>.56f)P(x,y,A(0x2f4020,0x47592b,0x62753a),n8);break;
    case 25:Brick(x,y,16,16,A(0x17141d,0x25202e,0x383044,0x55496a),0x0c0a10,.8f);break;
    case 26:P(x,y,A(0x2c1f16,0x42301f,0x59432c,0x70573a),F(x*2,y*.35f,8,l)*1.1f-.05f);break;
    case 27:case 28:case 46:case 47:case 49:{Cut(l,x,y);break;}
    case 29:P(x,y,A(0x8a6c28,0xab8a38,0xcaa94e,0xe3c770),F(x,y*2,8,l)*.6f+w*.45f);break;
    case 30:P(x,y,A(0x6c6c70,0x929296,0xb4b4b8,0xd8d8dc,0xffffff),.35f+n*.4f+F(x*.3f,y*4,8,l)*.25f);if(w>.98f)lum[x,y]=.2f;break;
    case 31:P(x,y,A(0x8a5c1c,0xb98428,0xe0ac3c,0xffe08a),.3f+n*.5f+((x+y)%16<2?.25f:0));break;
    case 32:P(x,y,A(0x8c8c8c,0xb0b0b0,0xcccccc,0xe6e6e6),.4f+n*.35f+(((x^y)&1)==0?.12f:-.1f));break;
    case 33:P(x,y,A(0x6e6e6e,0x969696,0xb8b8b8,0xd4d4d4),n*.6f+w*.2f+.15f);if(y%32==0&&(x&3)<2)P(x,y,A(0xf0e8d8,0xf0e8d8),1);break;
    case 34:P(x,y,A(0x9a8c6c,0xbcae8a,0xd8cca8,0xefe6c8),.25f+n*.75f);if(w>.97f)col[x,y]=0x7a6c50;break;
    case 35:{int r=y/8;int xx=M(x+(r&1)*4,S);float dx=xx%8-3.5f,dy=y%8;float d=(float)Math.Sqrt(dx*dx+dy*dy*.6f);P(x,y,A(0x505050,0x808080,0xacacac,0xd8d8d8),d>5.4f?0:1-d/7);break;}
    case 36:P(x,y,A(0xc4c4c4,0xd6d6d6,0xe6e6e6,0xf2f2f2),.35f+n*.45f+w*.12f);lum[x,y]=.5f;break;
    case 37:P(x,y,A(0x707070,0x9a9a9a,0xc0c0c0,0xe4e4e4),F(x*3,y*.5f,8,l)*.9f+w*.15f);break;
    case 38:{float d=(float)Math.Sqrt((x%4-1.5f)*(x%4-1.5f)+(M(y+(x/4&1)*2,4)-1.5f)*(M(y+(x/4&1)*2,4)-1.5f));P(x,y,A(0x3c3c40,0x707076,0xa8a8b0,0xdcdce2),d<1?.1f:.75f);break;}
    case 39:P(x,y,A(0xc0a578,0xd2ba8c,0xe0cca0,0xecdcb6),.3f+n*.7f);lum[x,y]=.5f;break;
    case 40:{V(x,y,4,130,out e,out id);P(x,y,A(0x9a9aa8,0xc0c0d0,0xe4e4f4,0xffffff),id*.7f+(e<.07f?.5f:0)+n*.2f);break;}
    case 41:{P(x,y,A(0x5e4220,0x86622e,0xb08640,0xd8b064),.2f+n*.5f);float dx=x%32-16,dy=y%32-16;double an=Math.Atan2(dy,dx);double rr=Math.Sqrt(dx*dx+dy*dy);double tr=11+(Math.Sin(an*8)>0?2.5:0);if(rr<tr&&rr>4)P(x,y,A(0x7a5a2c,0xa88040,0xe0b868,0xffe0a0),.4f+n*.5f);else if(rr<tr+1.5)col[x,y]=0x2e2010;break;}
    case 42:P(x,y,A(0xc02a08,0xff6a10,0xffb030,0xfff0a0),n*.6f+n8*.5f);break;
    case 43:{int r=y%21;if(r<2)P(x,y,A(0x3a2413,0x55371d),w);else{int c=x/4;float hh=Hf(c,y/21,5);if(r<5+hh*5)P(x,y,A(0x120c08,0x1c130c),w);else{int[] cc={0x7a2a22,0x2a4a6a,0x3a5a2e,0x8a6a2a,0x5a2a5a,0x6a5a4a};int c0=cc[(int)(Hf(c,y/21,9)*5.99f)];P(x,y,A(0,0),.5f);col[x,y]=(x%4==0)?0x1a120c:(r==14?0xd0b060:c0);}}break;}
    case 44:{bool bd=(x<4||y<4);int d=Math.Abs(x%32-16)+Math.Abs(y%32-16);P(x,y,A(0x8a8a8a,0xb0b0b0,0xc8c8c8),.4f+w*.3f);if(bd||d<4||(d>11&&d<14))P(x,y,A(0xf0d080,0xffe8a0),w);lum[x,y]=.5f;break;}
    case 45:P(x,y,A(0x9c9c9c,0xbcbcbc,0xd8d8d8),.5f+.4f*(float)Math.Sin(x*Math.PI*2/16)+(w-.5f)*.2f);break;
    case 48:P(x,y,A(0x3a5ac0,0x4a9ae0,0x8ae0ff,0xe0ffff),n*.6f+(V(x,y,5,150,out e,out id)<.25f?.5f:0));break;
    case 50:P(x,y,A(0x5a0c0c,0x8a1414,0xb02020),n);break;
    case 51:P(x,y,A(0xffffff,0xffffff),1);break;
    case 52:{V(x,y,3,520,out e,out id);P(x,y,A(0xa29474,0xbfb08e,0xd3c5a2,0xe2d6b6,0xece2c6),.42f+n*.35f+n8*.2f+w*.1f-(e<.03f&&n8>.5f?.3f:0));lum[x,y]=.45f+n8*.3f;break;}
    case 54:{float fx=x+N(x,y,4,540)*9;float a=(float)Math.Abs(Math.Sin(fx*Math.PI*2/16+N(x,y*.5f,4,541)*3));float cr=N(x*2,y*.5f,8,542);P(x,y,A(0x231a13,0x3a2c20,0x55432f,0x6f5a41,0x8a7254),a*.7f+cr*.35f+w*.12f-.12f);lum[x,y]=a;break;}
    case 55:{int yy=y%32;int row=(y/32)*2+(yy<18?0:1);int top=yy<18?0:18;int bh=yy<18?18:14;int ly=yy-top;int[] cut=row==0?A(0,26,46):row==1?A(10,34,52):row==2?A(6,24,48):A(0,16,40);int lx=0,bw=0,bi=0;for(int i=0;i<3;i++){int s0=cut[i],s1=cut[(i+1)%3]+(i==2?64:0);int q=x<cut[0]?x+64:x;if(q>=s0&&q<s1){lx=q-s0;bw=s1-s0;bi=i;}}
      if(lx==0||ly==0){P(x,y,A(0x2c2a29,0x3a3735),w);lum[x,y]=0;break;}float t=.38f+Hf(bi,row,551)*.28f+(F(x,y,8,552)-.5f)*.75f+(w-.5f)*.12f;if(ly==1||lx==1)t+=.2f;if(ly==bh-1||lx==bw-1)t-=.2f;P(x,y,A(0x54504c,0x6f6a63,0x8a847a,0xa39c90,0xbdb5a7),t);lum[x,y]=.5f+t*.45f;break;}
    case 57:{int r=y/8;int xx=M(x+(r%2)*5+(int)(Hf(r,0,571)*3),S);int c=xx/8;int lx=xx%8,ly=y%8;float dx=Math.Abs(lx-4),dy=Math.Abs(ly-4);float t=.55f+(Hf(c,r,572)-.5f)*.5f-(dx+dy)*.045f+w*.12f;if(lx==0||ly==0||(dx>=3&&dy>=3)){P(x,y,A(0x2b2823,0x3b372f),w);lum[x,y]=.05f;}else{P(x,y,A(0x4b4843,0x656059,0x7f796f,0x989186,0xaea698),t);lum[x,y]=.9f-(dx+dy)*.09f;}break;}
    case 58:{int r=y/16;int xx=M(x+(r%2)*13+(r>1?6:0),S);int[] cu=A(0,20,38,64);int k=xx<20?0:xx<38?1:2;int lx=xx-cu[k],ly=y%16;float t=.5f+(Hf(k,r,581)-.5f)*.4f+(n8-.5f)*.4f+w*.1f;if(lx==0||ly==0){P(x,y,A(0x403c37,0x504b45),w);lum[x,y]=.1f;}else{if(lx==1||ly==1)t+=.12f;P(x,y,A(0x6f6a62,0x888278,0x9f988c,0xb5ad9f,0xc8c0b1),t);lum[x,y]=.75f+t*.15f;}break;}
    case 64:{float d=V(x,y,6,640,out e,out id);float t=.3f+id*.4f+(1-d)*.25f+(n8-.5f)*.3f;if(e<.12f){P(x,y,A(0x2d2a26,0x3d3933),w);lum[x,y]=0;}else{P(x,y,A(0x4d4943,0x68635a,0x837c70,0x9d9587,0xb3aa9b),t);lum[x,y]=.35f+Math.Min(.6f,e);}break;}
    }}
  static void Clear(){for(int x=0;x<S;x++)for(int y=0;y<S;y++){al[x,y]=0;}}
  static Random R=new Random(5);
  static void Cut(int l,int x,int y){}
  static void Dot(int x,int y,int c,float t){if(x<0||y<0||x>=S||y>=S)return;col[x,y]=c;al[x,y]=255;lum[x,y]=t;}
  static void CutAll(int l){Clear();int bg=l==27?0x4d6a2f:l==56?0x2a4226:l==62?0x4a6a2c:l==63?0x7a8248:l==28?0x243a22:l==47?0x4a6a30:l==49?0xd0d0d0:0x7a9040;for(int x=0;x<S;x++)for(int y=0;y<S;y++){col[x,y]=bg;lum[x,y]=.4f;}
    if(l==27){int[] p=A(0x24381a,0x345023,0x456a2c,0x5a8238,0x769c48,0x97b75e);p[1]=0x345023;for(int i=0;i<250;i++){float t=(float)i/250;double a=R.NextDouble()*6.283,lump=1+.16*Math.Sin(a*5+1)+.1*Math.Sin(a*9);double r=Math.Sqrt(R.NextDouble())*(25.5-t*3)*lump;double cx=32+Math.Cos(a)*r,cy=32+Math.Sin(a)*r;double an=a+(R.NextDouble()-.5)*2.2,le=3.2+R.NextDouble()*2.2;float sh=t*.62f+(float)(32-cy)/64*.55f+(float)R.NextDouble()*.12f;
        for(int j=-6;j<=6;j++)for(int k=-6;k<=6;k++){double u=(j*Math.Cos(an)+k*Math.Sin(an))/le,v=(-j*Math.Sin(an)+k*Math.Cos(an))/(le*.52);if(u*u+Math.Abs(v)>1||Math.Abs(v)>1-u*u*.8)continue;float q=sh+(Math.Abs(v)<.2?.1f:v>0?-.07f:.03f);Dot((int)(cx+j),(int)(cy+k),p[(int)Math.Max(0,Math.Min(5,q*5.6f))],.3f+q*.6f);}}}
    if(l==56){int[] p=A(0x16281a,0x223a24,0x31502f,0x47693d,0x638550);for(int y=0;y<64;y++)for(int k=-1;k<=1;k++)Dot(32+k,y,k<0?0x5a452f:0x3f2f20,.4f);for(int s0=0;s0<2;s0++)for(int b=0;b<15;b++){double by=62-b*4.1,ln=(b/15.0<.15?.72:1)*28*(1-b/16.5)+3;int sd=s0==0?-1:1;for(double q=0;q<ln;q+=.6){double x=32+sd*q,y=by-q*.42;for(int m=-3;m<=3;m++){double nl=(1-q/ln*.55);if(Math.Abs(m)>3*nl)continue;float t=.45f+(float)(-m)*.1f+(float)(q/ln)*.25f+(float)R.NextDouble()*.22f;Dot((int)(x+sd*Math.Abs(m)*.55),(int)(y+m),p[(int)Math.Max(0,Math.Min(4,t*4.9f))],t);}}}}
    if(l==62){int[] p=A(0x2c4a1e,0x44682a,0x608a3a,0x82a850);for(int f=0;f<7;f++){double an=-1.35+f*.45,ln=52-Math.Abs(f-3)*5;for(double q=2;q<ln;q+=1){double t=q/ln;double x=32+Math.Sin(an*(.55+t*.6))*q*.62,y=63-Math.Cos(an*(.4+t*.75))*q;double wd=7*(1-t)*Math.Min(1,t*5)+.6;int o=((int)q)%3;for(double m=-wd;m<=wd;m+=.8){if(o==2&&Math.Abs(m)>1)continue;Dot((int)(x+m),(int)(y+Math.Abs(m)*.35),p[(int)Math.Min(3,1+t*2+R.NextDouble()-(m>0?.6:0))],.5f);}}}}
    if(l==63){int[] p=A(0x4c5a2a,0x6a7838,0x8e964c,0xb0b066);for(int i=0;i<20;i++){double bx=5+R.NextDouble()*54,ln=34+R.NextDouble()*28,k=(R.NextDouble()-.5)*16;for(int y=0;y<ln;y++){double q=y/ln;int xx=(int)(bx+k*q*q);Dot(xx,63-y,p[(int)Math.Min(3,q*3+R.NextDouble())],.5f);if(q<.5)Dot(xx+1,63-y,p[0],.4f);}if(i%2==0)for(int y=0;y<9;y++)for(int m=-1;m<=1;m++)Dot((int)(bx+k)+m,63-(int)ln-y+4,0x5a3a20+(m<0?0x141008:0),.6f);}}
    if(l==28){int[] p=A(0x16281a,0x213a24,0x2f4e2e,0x44683c);for(int x=0;x<S;x+=1)for(int b=0;b<4;b++){int y0=b*16;int len=9+(int)(Hf(x,b,3)*12);for(int y=0;y<len;y++){float t=1-(float)y/len;Dot(x,(y0+y),p[(int)Math.Max(0,Math.Min(3,t*2.4f+Hf(x,y,4)*1.4f))],t);}}}
    if(l==46){int[] p=A(0x4a4a4a,0x787878,0xa8a8a8,0xe0e0e0);for(int i=0;i<26;i++){double bx=4+R.NextDouble()*56,ln=26+R.NextDouble()*34,k=(R.NextDouble()-.5)*20;for(int y=0;y<ln;y++){double q=y/ln;int xx=(int)(bx+k*q*q);int c=p[(int)Math.Min(3,q*3+R.NextDouble())];Dot(xx,63-y,c,.5f);if(q<.65)Dot(xx+1,63-y,c,.5f);}}}
    if(l==47){for(int i=0;i<9;i++){int bx=6+i*6;int ln=22+R.Next(30);for(int y=0;y<ln;y++)Dot(bx+(int)(Math.Sin(y*.1+i)*2),63-y,0x4a6a30,.4f);int[] fc={0xe8e0f0,0xd86a8a,0xf0d050,0x8a7ae0};int c=fc[R.Next(4)];for(int j=-2;j<=2;j++)for(int k=-2;k<=2;k++)if(j*j+k*k<6)Dot(bx+j+(int)(Math.Sin(ln*.1+i)*2),63-ln+k,j==0&&k==0?0xf8f0a0:c,.7f);}}
    if(l==49){for(int i=0;i<8;i++){double a=i*Math.PI/4+.2;for(int r=0;r<44;r++)Dot(32+(int)(Math.Cos(a)*r),32+(int)(Math.Sin(a)*r),0xd8d8d8,.5f);}for(int q=6;q<32;q+=6)for(int i=0;i<200;i++){double a=i*Math.PI/100;double rr=q*(1-.12*Math.Abs(Math.Sin((a-.2)*4)));Dot(32+(int)(Math.Cos(a)*rr),32+(int)(Math.Sin(a)*rr),0xc0c0c0,.5f);}}
  }
  public static void Run(string dir){int n=65;using(var a=new Bitmap(S,S*n,PixelFormat.Format32bppArgb))using(var b=new Bitmap(S,S*n,PixelFormat.Format32bppArgb))using(var sheet=new Bitmap(13*66,5*66)){
    for(int l=0;l<n;l++){if(l==56||l==62||l==63||l==27||l==28||l==46||l==47||l==49)CutAll(l);else for(int y=0;y<S;y++)for(int x=0;x<S;x++)Px(l,x,y);
      for(int y=0;y<S;y++)for(int x=0;x<S;x++){a.SetPixel(x,l*S+y,Color.FromArgb(al[x,y],(col[x,y]>>16)&255,(col[x,y]>>8)&255,col[x,y]&255));float dx=(lum[M(x-1,S),y]-lum[M(x+1,S),y])*1.5f,dy=(lum[x,M(y-1,S)]-lum[x,M(y+1,S)])*1.5f;float q=1/(float)Math.Sqrt(dx*dx+dy*dy+1);b.SetPixel(x,l*S+y,Color.FromArgb(255,(int)(127+127*dx*q),(int)(127+127*dy*q),(int)(255*q)));
        sheet.SetPixel((l%13)*66+x,(l/13)*66+y,a.GetPixel(x,l*S+y));}}
    a.Save(dir+"/tex.dat");b.Save(dir+"/nrm.dat");sheet.Save(dir+"/../../tools/sheet.png");}Console.WriteLine("textures ok");}
}
