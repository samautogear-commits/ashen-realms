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
    case 3:{float d=V(x,y,5,40,out e,out id);P(x,y,A(0x3d3c40,0x56555a,0x6d6b6e,0x86837f,0xa09b92),.25f+id*.35f+n8*.45f-(e<.09f?.4f:0));break;}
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
    case 15:{int c=x/8;float off=Hf(c,0,91)*30;int yy=M(y+(int)off,S)%21;P(x,y,A(0x18171b,0x29272d,0x3c3940,0x524e55),(x%8==0||yy==0)?0:.3f+Hf(c,M(y+(int)off,S)/21,92)*.4f+w*.2f);break;}
    case 16:Brick(x,y,16,8,A(0x4e4b48,0x68645f,0x827d75,0x9c968b,0xb4ad9f),0x34312f,.6f);break;
    case 17:{int r=y/8;float g=F(x*.35f,y*3,4,r+100);P(x,y,A(0x4a301b,0x634324,0x7d5830,0x97703f),y%8==0?0:.25f+g*.6f+Hf(r,0,3)*.2f);if(y%8==4&&M(x+r*19,32)<2)col[x,y]=0x2c241e;break;}
    case 18:P(x,y,A(0x5e4a22,0x7d6630,0x9c8340,0xb99e55),F(x*3,y*.5f,8,l)*.7f+((y%16)<2?-.3f:.12f)+w*.2f);break;
    case 19:{int r=y/8;int xx=M(x+(r&1)*4,S);int lx=xx%8;float t=.3f+Hf(xx/8,r,8)*.4f+(y%8)/8f*.3f;if(lx==0||y%8==0)t=0;P(x,y,A(0x3e1d18,0x65302a,0x8a4536,0xa85d47),t);break;}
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
    }}
  static void Clear(){for(int x=0;x<S;x++)for(int y=0;y<S;y++){al[x,y]=0;}}
  static Random R=new Random(5);
  static void Cut(int l,int x,int y){}
  static void Dot(int x,int y,int c,float t){if(x<0||y<0||x>=S||y>=S)return;col[x,y]=c;al[x,y]=255;lum[x,y]=t;}
  static void CutAll(int l){Clear();int bg=l==27?0x47602c:l==28?0x243a22:l==47?0x4a6a30:l==49?0xd0d0d0:0x7a9040;for(int x=0;x<S;x++)for(int y=0;y<S;y++){col[x,y]=bg;lum[x,y]=.4f;}
    if(l==27){int[] p=A(0x2e4420,0x3f5a28,0x567434,0x749448,0x92ac5c);for(int i=0;i<330;i++){double a=R.NextDouble()*6.28,r=Math.Sqrt(R.NextDouble())*29;int cx=32+(int)(Math.Cos(a)*r),cy=32+(int)(Math.Sin(a)*r);float t=(float)i/330;int c=p[(int)(t*4.99f)];for(int j=-2;j<=2;j++)for(int k=-2;k<=2;k++)if(Math.Abs(j)+Math.Abs(k)<3)Dot(cx+j,cy+k,k<0?p[Math.Min(4,(int)(t*4.99f)+1)]:c,t);}}
    if(l==28){int[] p=A(0x16281a,0x213a24,0x2f4e2e,0x44683c);for(int x=0;x<S;x+=1)for(int b=0;b<4;b++){int y0=b*16;int len=9+(int)(Hf(x,b,3)*12);for(int y=0;y<len;y++){float t=1-(float)y/len;Dot(x,(y0+y),p[(int)Math.Max(0,Math.Min(3,t*2.4f+Hf(x,y,4)*1.4f))],t);}}}
    if(l==46){int[] p=A(0x4a4a4a,0x787878,0xa8a8a8,0xe0e0e0);for(int i=0;i<26;i++){double bx=4+R.NextDouble()*56,ln=26+R.NextDouble()*34,k=(R.NextDouble()-.5)*20;for(int y=0;y<ln;y++){double q=y/ln;int xx=(int)(bx+k*q*q);int c=p[(int)Math.Min(3,q*3+R.NextDouble())];Dot(xx,63-y,c,.5f);if(q<.65)Dot(xx+1,63-y,c,.5f);}}}
    if(l==47){for(int i=0;i<9;i++){int bx=6+i*6;int ln=22+R.Next(30);for(int y=0;y<ln;y++)Dot(bx+(int)(Math.Sin(y*.1+i)*2),63-y,0x4a6a30,.4f);int[] fc={0xe8e0f0,0xd86a8a,0xf0d050,0x8a7ae0};int c=fc[R.Next(4)];for(int j=-2;j<=2;j++)for(int k=-2;k<=2;k++)if(j*j+k*k<6)Dot(bx+j+(int)(Math.Sin(ln*.1+i)*2),63-ln+k,j==0&&k==0?0xf8f0a0:c,.7f);}}
    if(l==49){for(int i=0;i<8;i++){double a=i*Math.PI/4+.2;for(int r=0;r<44;r++)Dot(32+(int)(Math.Cos(a)*r),32+(int)(Math.Sin(a)*r),0xd8d8d8,.5f);}for(int q=6;q<32;q+=6)for(int i=0;i<200;i++){double a=i*Math.PI/100;double rr=q*(1-.12*Math.Abs(Math.Sin((a-.2)*4)));Dot(32+(int)(Math.Cos(a)*rr),32+(int)(Math.Sin(a)*rr),0xc0c0c0,.5f);}}
  }
  public static void Run(string dir){int n=52;using(var a=new Bitmap(S,S*n,PixelFormat.Format32bppArgb))using(var b=new Bitmap(S,S*n,PixelFormat.Format32bppArgb))using(var sheet=new Bitmap(13*66,4*66)){
    for(int l=0;l<n;l++){if(l==27||l==28||l==46||l==47||l==49)CutAll(l);else for(int y=0;y<S;y++)for(int x=0;x<S;x++)Px(l,x,y);
      for(int y=0;y<S;y++)for(int x=0;x<S;x++){a.SetPixel(x,l*S+y,Color.FromArgb(al[x,y],(col[x,y]>>16)&255,(col[x,y]>>8)&255,col[x,y]&255));float dx=(lum[M(x-1,S),y]-lum[M(x+1,S),y])*1.5f,dy=(lum[x,M(y-1,S)]-lum[x,M(y+1,S)])*1.5f;float q=1/(float)Math.Sqrt(dx*dx+dy*dy+1);b.SetPixel(x,l*S+y,Color.FromArgb(255,(int)(127+127*dx*q),(int)(127+127*dy*q),(int)(255*q)));
        sheet.SetPixel((l%13)*66+x,(l/13)*66+y,a.GetPixel(x,l*S+y));}}
    a.Save(dir+"/tex.dat");b.Save(dir+"/nrm.dat");sheet.Save(dir+"/../../tools/sheet.png");}Console.WriteLine("textures ok");}
}
