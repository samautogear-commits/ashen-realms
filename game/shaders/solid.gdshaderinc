// Everything that is built, worn or alive: walls, tools, armour, skin, hair and cloth.
uniform sampler2DArray tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float outdoor = 1.0; uniform float weather = 0.0;
global uniform float w_wind;
instance uniform vec4 flash : source_color = vec4(0.0);
instance uniform float fade = 1.0;
varying vec3 rp; varying flat float zone; // where on the standing body, and which piece of clothing
varying vec3 wp; varying vec3 wn; varying vec3 hair; varying flat float lay;
float hs2(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float vn2(vec2 p){ return textureLod(noi,p/16.0,0.0).b; }
float vn3(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(hs2(i),hs2(i+vec2(1,0)),f.x),mix(hs2(i+vec2(0,1)),hs2(i+vec2(1,1)),f.x),f.y); }
float deep(float l){ // how far the stones and boards of a surface stand out, in metres
	return l==57.0||l==64.0||l==9.0?0.085:l==16.0||l==24.0||l==25.0||l==55.0?0.075:l==58.0||l==59.0||l==60.0||l==61.0||l==11.0?0.045:l==19.0||l==18.0||l==14.0?0.08:l==15.0||l==3.0?0.06:l==17.0?0.03:l==26.0||l==54.0?0.035:l==43.0?0.06:l==20.0||l==21.0||l==22.0?0.03:0.0; }
float line(float d,float w){ return smoothstep(w,w*0.35,abs(d)); }
float stitch(float d,float along,float off){ return line(abs(d)-off,0.0016)*smoothstep(0.30,0.42,abs(fract(along/0.011)-0.5)*2.0*0.5+0.12); }
vec3 scales(vec2 p,float s){ // height, edge, which one
	p/=s; float best=-9.0, id=0.0, e=0.0; float row=floor(p.y); for(int j=-1;j<=1;j++){ float r=row+float(j); float x=p.x+mod(r,2.0)*0.5; float cx=floor(x); vec2 f=vec2(x-cx-0.5,p.y-r); float d=length(vec2(f.x*1.12,f.y-0.62)); if(d<0.66&&f.y<1.25){ float h=(1.0-d*0.7)+(f.y*-0.55)-0.0*r; if(h>best){ best=h; id=hs2(vec2(cx,r)); e=smoothstep(0.66,0.50,d); } } }
	return vec3(clamp(best,0.0,1.0),e,id); }
// the tailor, the cobbler and the smith: everything that makes a flat colour into clothes. hh is height for the light, x says how much is metal
void tailor(float l,float z,vec3 p,vec3 rn,inout vec3 c,vec3 tint,inout float ro,inout float me,out float hh){
	hh=0.0; float ax=abs(p.x), front=step(p.z,0.0); float n1=vn3(p.xy*38.0+p.z*31.0), n2=vn3(p.zy*9.0+p.x*7.0), n3=vn3(vec2(p.x*140.0+p.z*90.0,p.y*140.0));
	bool cloth=l==32.0||l==44.0||l==45.0, lea=l==33.0, metal=l==30.0||l==31.0||l==38.0||l==41.0;
	vec3 lt=mix(c*1.55+0.02,vec3(0.46,0.36,0.22),0.35), dk=c*0.42; float seam=0.0, st=0.0;
	if(z==5.0){
		if(l==35.0){ // scales: big plates on throat and belly, small ones elsewhere, dark bands on the back
			vec3 w=pow(abs(rn),vec3(4.0)); w/=w.x+w.y+w.z; bool head=p.y>1.53; float s=head?0.0105:0.019; vec3 a=scales(p.zy,s),b=scales(p.xy,s),d=scales(p.xz,s); vec3 q=w.x>w.z&&w.x>w.y?a:w.z>w.y?b:d;
			float belly=smoothstep(0.35,0.85,-rn.z)*(head?smoothstep(1.622,1.600,p.y):smoothstep(0.115,0.07,ax)); if(belly>0.5&&!head){ float r=p.y/0.030; q=vec3(1.0-fract(-r)*0.6,smoothstep(0.0,0.10,fract(r))*smoothstep(1.0,0.94,fract(r)),hs2(vec2(floor(r),3.0))); }
			vec3 base=tint*0.62; float band=smoothstep(0.45,0.70,vn3(vec2(p.y*15.0+n2*1.5,p.x*3.0+p.z*2.0)))*smoothstep(-0.3,0.4,rn.z+0.25); c=mix(base,base*vec3(0.30,0.36,0.42),band*0.8); c=mix(c,mix(base,vec3(0.62,0.52,0.32),0.62),belly*0.85);
			c*=(0.62+0.62*q.z)*mix(0.32,1.0,q.y)*(0.7+0.45*q.x); hh=q.x*q.y*0.0016; ro=mix(0.62,0.36,q.y); }
		else if(l==37.0){ // short fur, lighter in front, with stripes
			float a=atan(p.x,-p.z)*0.06; float f=vn3(vec2((p.x+p.z)*420.0+n2*3.0,p.y*46.0)), f2=vn3(vec2((p.x-p.z)*210.0,p.y*30.0+f)); float belly=smoothstep(0.30,0.90,-rn.z)*smoothstep(0.12,0.05,ax)*(p.y>1.53?smoothstep(1.645,1.615,p.y):1.0);
			float str=smoothstep(0.56,0.70,vn3(vec2(p.y*21.0+n2*2.0,ax*7.0+a)))*(1.0-belly); vec3 base=tint*0.52; c=mix(base,base*0.28,str*0.85); c=mix(c,mix(base,vec3(0.72,0.62,0.47),0.7),belly); c*=0.52+0.62*f+0.36*f2; hh=(f*0.6+f2*0.4)*0.0011; ro=0.85; }
		else if(l==36.0){ // skin is never one colour
			float v=vn3(p.xy*24.0+p.z*17.0), jo=exp(-pow((p.y-1.17)/0.035,2.0))+exp(-pow((p.y-0.855)/0.018,2.0))+exp(-pow((p.y-0.50)/0.04,2.0)); if(p.y>1.5) jo=0.0;
			c*=mix(vec3(0.90,0.84,0.82),vec3(1.06,1.03,1.0),v); c=mix(c,c*vec3(1.06,0.78,0.72),clamp(jo,0.0,1.0)*0.55); c*=1.0-0.10*smoothstep(0.62,0.8,n1); c*=0.95+0.09*n3; hh=n3*0.00016+n1*0.0002; }
		return; }
	if(z==8.0) return;
	if(z==7.0){ // a cape: a woven border on the outside, a plain lining inside, wear along the hem
		float du=min(p.x,1.0-p.x)*0.50, dv=(1.0-p.y)*1.26, e=min(du,dv), al=du<dv?p.y*1.26:p.x*0.55; hh=n3*0.0003;
		if(p.z<0.0){ c=mix(c*0.40,vec3(0.09,0.075,0.06),0.35)*(0.8+0.4*n1); st=stitch(e-0.018,al,0.0); c=mix(c,lt*0.5,clamp(st,0.0,1.0)*0.7); return; }
		c*=0.70+0.42*vn3(vec2(p.x*34.0,p.y*9.0))+0.10*n3;
		if(e>0.014&&e<0.052){ float w=(e-0.033)/0.019; vec2 k=vec2(fract(al/0.036)-0.5,w*0.5); float dm=abs(k.x)+abs(k.y); vec3 gold=vec3(0.50,0.34,0.11); c=mix(c*0.38,gold,smoothstep(0.34,0.28,dm)*smoothstep(0.10,0.15,dm)); c=mix(c,gold,smoothstep(0.84,0.90,abs(w))); hh+=0.0010*smoothstep(0.34,0.28,dm); }
		c=mix(c,vec3(0.10,0.075,0.05)*(0.7+0.6*n1),smoothstep(0.30,0.0,dv+n1*0.12)*0.55); ro=0.92; return; }
	float dirt=smoothstep(0.55,0.0,p.y+n2*0.18)*(z==1.0||z==4.0?0.0:1.0);
	if(z==1.0||z==6.0){
		float side=ax>0.10&&p.y<1.42&&ax<0.19?p.z-0.004:9.0; float arm=ax>0.175?p.z-0.03:9.0;
		if(cloth){
			float fold=vn3(vec2(atan(p.x,-p.z)*5.0+p.y*3.0,p.y*7.0))*0.6+vn3(vec2(p.x*17.0+p.y*11.0,p.y*23.0+p.z*9.0))*0.4; float el=exp(-pow((p.y-1.18)/0.07,2.0))*step(0.17,ax); hh+=fold*0.0065+el*0.0035*sin(p.y*230.0+p.z*60.0+n2*5.0); c*=0.66+0.56*fold;
			if(z==1.0){ float yoke=smoothstep(1.392,1.396,p.y+ax*0.12); c=mix(c,c*0.62,yoke*step(ax,0.19)); seam=max(max(line(side,0.004),line(p.y+ax*0.12-1.394,0.003)*step(ax,0.19)),line(arm,0.003)); st=max(stitch(p.y+ax*0.12-1.394,p.x,0.0045)*step(ax,0.19),stitch(side,p.y,0.006));
				float pl=front*step(ax,0.075)*step(1.04,p.y)*step(p.y,1.46); c=mix(c,c*1.28,pl*smoothstep(0.021,0.019,ax)); seam=max(seam,line(ax-0.020,0.0025)*pl); st=max(st,stitch(ax-0.0155,p.y,0.0)*pl);
				vec2 b=vec2(p.x,(fract(p.y/0.052)-0.5)*0.052); float r=length(b); if(pl>0.5&&r<0.0085){ c=mix(vec3(0.42,0.27,0.10),vec3(0.75,0.55,0.24),smoothstep(0.0085,0.004,r))*(r<0.0022?0.25:1.0); me=0.75; ro=0.4; hh+=0.003*smoothstep(0.0085,0.006,r); seam=0.0; st=0.0; }
				float cuff=step(0.18,ax)*step(p.y,1.005); if(cuff>0.5){ float dm=abs(fract(p.y/0.022)-0.5)+abs(fract((p.z)/0.022)-0.5); c=mix(c*0.55,lt,smoothstep(0.30,0.24,dm)*0.8); } }
			else { hh+=0.004*sin(atan(p.x,-p.z)*22.0); c*=0.86+0.14*sin(atan(p.x,-p.z)*22.0); }
		} else if(lea){ // stitched panels
			c*=0.62+0.55*n2+0.18*n1; float v1=ax<0.17&&p.y>1.0?ax-0.072:9.0, h1=ax<0.17?p.y-1.245-ax*0.25:9.0, h2=ax<0.17?p.y-1.385+ax*0.2:9.0; float pn=step(ax,0.072)*step(1.245+ax*0.25,p.y); c=mix(c,c*1.45,pn); seam=max(max(line(v1,0.0035),line(h1,0.0035)),max(line(h2,0.003),line(side,0.004))); st=max(max(stitch(v1,p.y,0.007),stitch(h1,p.x,0.007)),stitch(h2,p.x,0.006)); hh+=0.0012*n1; ro=mix(0.42,0.75,n2);
			if(z==6.0){ float k=fract(atan(p.x,-p.z)*3.2); seam=max(seam,line(k-0.5,0.05)); }
		}
	} else if(z==2.0){
		float cx=ax-0.098; float outs=cx>0.02?p.z-0.002:9.0, ins=cx<-0.02&&p.y<0.85?p.z-0.002:9.0;
		if(cloth||lea){ float fold=vn3(vec2(cx*24.0+p.y*6.0,p.y*17.0+p.z*8.0))*0.6+vn3(vec2(p.z*40.0,p.y*30.0))*0.4; float kn=exp(-pow((p.y-0.50)/0.07,2.0))+exp(-pow((p.y-0.90)/0.05,2.0)); hh+=fold*0.0055+kn*0.0028*sin(p.y*210.0+cx*70.0+n2*5.0); c*=0.64+0.60*fold;
			seam=max(max(line(outs,0.0035),line(ins,0.003)),line(p.x,0.003)*step(0.80,p.y)); st=max(stitch(outs,p.y,0.006),stitch(p.x,p.y,0.006)*step(0.80,p.y));
			vec2 k=vec2(cx,p.y-0.545); float pd=max(abs(k.x)-0.036,abs(k.y)-0.062); if(p.z<-0.01){ if(pd<0.0){ c=mix(c*0.55,vec3(0.17,0.10,0.055)*(0.7+0.6*n1),0.6); hh+=0.0022; } seam=max(seam,line(pd,0.0025)); st=max(st,stitch(pd+0.007,p.x+p.y,0.0)); }
			float pk=p.y-0.875+cx*0.9; if(p.z<-0.03&&cx>0.0&&p.y>0.80){ seam=max(seam,line(pk,0.003)); st=max(st,stitch(pk+0.007,p.x,0.0)); }
			c*=1.0-0.18*smoothstep(0.55,0.75,n1)*smoothstep(0.7,0.4,p.y); }
	} else if(z==3.0||z==4.0){
		vec3 s=vec3(ax-0.106,p.y,p.z); 
		if(z==3.0&&(lea||cloth)){
			c*=(0.60+0.50*n2+0.25*n1); float toe=smoothstep(-0.098,-0.104,s.z+s.x*s.x*6.0), heel=smoothstep(0.036,0.042,s.z)*step(s.y,0.085), cuffb=lea?smoothstep(0.418,0.424,s.y):smoothstep(0.245,0.250,s.y);
			c=mix(c,c*0.42,max(toe,heel)*step(s.y,0.10)); seam=max(line(s.z+s.x*s.x*6.0+0.100,0.003)*step(s.y,0.10),line(s.z-0.038,0.003)*step(s.y,0.085)); st=max(stitch(s.z+s.x*s.x*6.0+0.100,s.x+s.y,0.0055)*step(s.y,0.10),stitch(s.z-0.038,s.y,0.006)*step(s.y,0.085));
			float top=cuffb<0.5&&s.y>0.055?1.0:0.0; float fr=s.y>0.10?step(s.z,-0.004):step(-0.092,s.z)*step(s.z,-0.004); float t=s.y>0.10?s.y:(0.10+(-0.02-s.z)*-0.6); float along=s.y-s.z*0.75;
			if(top*fr>0.5&&abs(s.x)<0.030){ c=mix(c,c*0.55,smoothstep(0.017,0.015,abs(s.x))); seam=max(seam,line(abs(s.x)-0.0165,0.0025)); st=max(st,stitch(abs(s.x)-0.026,along,0.0));
				float u=fract(along/0.030); float x1=(u-0.5)*0.040; float lc=min(abs(s.x-x1),abs(s.x+x1))*0.75; if(abs(s.x)<0.021&&lc<0.0030){ float shd=sqrt(1.0-lc*lc/0.000009); c=vec3(0.50,0.42,0.29)*(0.45+0.6*shd)*(0.8+0.3*sin(along*2400.0)); hh+=0.0032*shd; ro=0.9; seam=0.0; st=0.0; }
				float ey=length(vec2(abs(s.x)-0.0215,(u-0.5<0.0?u:u-1.0)*0.030)); if(ey<0.0038){ c=ey<0.0018?vec3(0.02):vec3(0.70,0.52,0.25); me=ey<0.0018?0.0:0.9; ro=0.35; hh+=0.0018; seam=0.0; } }
			float bs=s.y-0.128+s.z*0.18; if(lea&&abs(bs)<0.0115){ c=vec3(0.14,0.075,0.035)*(0.7+0.6*n1); hh+=0.0030; st=max(stitch(abs(bs)-0.0085,s.z+s.x,0.0),0.0); seam=0.0; vec2 bk=vec2(s.z+0.012,bs); if(s.x>0.0){ float bd=max(abs(bk.x),abs(bk.y)*0.95); if(bd<0.0125&&bd>0.0075||(abs(bk.y)<0.0015&&bk.x<0.010&&bk.x>-0.010)){ c=vec3(0.78,0.58,0.28); me=0.92; ro=0.3; hh+=0.002; st=0.0; } } }
			if(cuffb>0.5){ c=mix(c*1.5,vec3(0.34,0.24,0.14),0.45); st=max(st,stitch(s.y-(lea?0.430:0.257),atan(s.x,s.z)*0.07,0.0)); }
			if(s.y<0.0195){ c=vec3(0.050,0.034,0.024)*(0.7+0.7*n1)*(0.75+0.25*step(0.5,fract(s.y/0.006))); ro=0.9; seam=0.0; st=0.0; } else if(s.y<0.0265){ c=vec3(0.42,0.30,0.17)*(0.55+0.75*step(0.45,fract((s.z+s.x)/0.0075))); hh+=0.002; ro=0.8; seam=0.0; st=0.0; } // the sole, and the welt it is sewn to
			hh+=0.0016*n1+0.004*exp(-pow((s.y-0.20)/0.06,2.0))*vn3(vec2(s.z*30.0,s.y*70.0)); }
		if(z==4.0&&(lea||cloth)){ c*=0.62+0.5*n2+0.2*n1; float w=p.y-0.955; if(abs(w)<0.010){ c=vec3(0.13,0.07,0.035)*(0.7+0.6*n1); hh+=0.002; } st=max(stitch(p.y-1.005,p.z,0.0),stitch(p.y-0.862,p.z,0.0)); seam=max(line(p.y-1.012,0.003),line(p.y-0.868,0.0022)); hh+=0.0012*n1; }
	}
	if(metal&&z<7.5){ // hammered plates with an engraved rim, rivets and scratches
		float ed=min(abs(fract(p.y/0.115)-0.5)*0.115,1.0); float sc=smoothstep(0.80,0.88,vn3(vec2(p.x*60.0+p.y*170.0,p.y*30.0-p.x*90.0))); hh+=0.0009*n2; c=mix(c,vec3(dot(c,vec3(0.33)))*vec3(1.0,0.96,0.90),0.80)*(0.36+0.07*n2); c=mix(c,c*1.3+0.03,sc*0.35); ro=mix(0.34,0.24,sc*0.5); seam=line(abs(ed)-0.004,0.0022)*0.9; vec2 rv=vec2((fract((p.x+p.z)/0.040)-0.5)*0.040,ed-0.013); float r=length(rv); if(r<0.0042){ c*=1.35; hh+=0.0022*smoothstep(0.0042,0.001,r); } float grime=smoothstep(0.5,0.85,vn3(p.zy*17.0+p.x*13.0)); c*=1.0-0.22*grime; ro=mix(ro,0.46,grime*0.5); }
	c=mix(c,dk*0.55,seam*0.85); hh-=seam*0.0020; c=mix(c,lt,clamp(st,0.0,1.0)*0.85); hh+=clamp(st,0.0,1.0)*0.0009;
	c=mix(c,vec3(0.105,0.078,0.050)*(0.7+0.6*n1),dirt*(0.30+0.55*n1)*0.75); ro=mix(ro,0.95,dirt*0.5*(1.0-me)); }
#ifdef DRAPE
uniform vec3 pts[54]; uniform vec3 dye=vec3(0.5); uniform int kind=0; uniform float surface=45.0; // the knots of a hanging cape or tail
vec4 cr(float t){ float a=t*t,b=a*t; return vec4(-0.5*b+a-0.5*t,1.5*b-2.5*a+1.0,-1.5*b+2.0*a+0.5*t,0.5*b-0.5*a); }
vec3 at2(float u,float v){ float x=clamp(u,0.0,1.0)*5.0,y=clamp(v,0.0,1.0)*8.0; int i=min(int(x),4),j=min(int(y),7); vec4 a=cr(x-float(i)),b=cr(y-float(j)); vec3 s=vec3(0.0); for(int m=0;m<4;m++){ int r=clamp(j+m-1,0,8)*6; s+=b[m]*(a.x*pts[r+max(i-1,0)]+a.y*pts[r+i]+a.z*pts[r+i+1]+a.w*pts[r+min(i+2,5)]); } return s; }
uniform vec2 ys=vec2(1.0,0.7); uniform vec3 trim=vec3(0.4);
vec3 at3(float u,float v){ float x=fract(u)*10.0,y=clamp(v,0.0,1.0)*4.0; int i=int(x)%10,j=min(int(y),3); vec4 a=cr(fract(x)),b=cr(y-float(j)); vec3 s=vec3(0.0); for(int m=0;m<4;m++){ int r=clamp(j+m-1,0,4)*10; s+=b[m]*(a.x*pts[r+(i+9)%10]+a.y*pts[r+i]+a.z*pts[r+(i+1)%10]+a.w*pts[r+(i+2)%10]); } return s; }
uniform mat4 skull=mat4(1.0);
vec3 at4(float u,float v){ float x=clamp(u,0.0,1.0)*5.0,y=clamp(v,0.0,1.0)*5.0; int i=min(int(x),4),j=min(int(y),4); vec4 a=cr(x-float(i)),b=cr(y-float(j)); vec3 s=vec3(0.0); for(int m=0;m<4;m++){ int r=clamp(j+m-1,0,5)*6; s+=b[m]*(a.x*pts[r+max(i-1,0)]+a.y*pts[r+i]+a.z*pts[r+i+1]+a.w*pts[r+min(i+2,5)]); } return s; }
vec3 at1(float v){ float y=clamp(v,0.0,1.0)*9.0; int j=min(int(y),8); vec4 b=cr(y-float(j)); return b.x*pts[max(j-1,0)]+b.y*pts[j]+b.z*pts[j+1]+b.w*pts[min(j+2,9)]; }
#endif
void vertex(){
#ifdef DRAPE
	vec2 k=CUSTOM0.xy; if(kind!=4){ COLOR=vec4(dye,1.0); UV2.x=surface; }
	if(kind==4){ VERTEX=(skull*vec4(VERTEX,1.0)).xyz+at4(k.x,k.y); NORMAL=normalize(mat3(skull)*NORMAL); }
	else if(kind==0){ vec3 P=at2(k.x,k.y),du=at2(k.x+0.02,k.y)-at2(k.x-0.02,k.y),dv=at2(k.x,k.y+0.015)-at2(k.x,k.y-0.015); float ul=max(length(du),1e-5); vec3 n2=normalize(cross(dv,du)+vec3(0.0,0.0,1e-6)); float w=0.013*smoothstep(0.02,0.7,k.y), ph=k.x*30.0+sin(k.y*4.0)*0.8; float ed=smoothstep(0.0,0.03,k.x)*smoothstep(1.0,0.97,k.x)*smoothstep(1.0,0.98,k.y);
		VERTEX=P+n2*(w*(1.0+cos(ph))+CUSTOM0.z*0.0035*ed); NORMAL=normalize(n2+du/ul*(w*30.0*0.04/ul)*sin(ph)*1.0)*CUSTOM0.z; }
	else if(kind==3){ vec3 P=at3(k.x,k.y),du=at3(k.x+0.01,k.y)-at3(k.x-0.01,k.y),dv=at3(k.x,k.y+0.02)-at3(k.x,k.y-0.02); float ul=max(length(du),1e-5); vec3 n2=normalize(cross(dv,du)+vec3(0.0,0.0,1e-6)); float ln=ys.x-ys.y; float w=0.010*smoothstep(0.0,0.5,k.y)*(0.7+ln), ph=k.x*TAU*13.0+sin(k.y*3.0+k.x*19.0)*0.7;
		VERTEX=P+n2*(w*(0.4+cos(ph))+CUSTOM0.z*0.0025*smoothstep(1.0,0.97,k.y)); NORMAL=normalize(n2+du/ul*(w*TAU*13.0*0.02/ul)*sin(ph))*CUSTOM0.z; COLOR.rgb=(k.y*ln>ln-0.028?trim:dye)*(CUSTOM0.z<0.0?0.45:1.0); }
	else { float v=k.y; vec3 P=at1(v),T=normalize(at1(v+0.02)-at1(v-0.02)+vec3(0.0,-1e-5,0.0)); vec3 b=normalize(cross(T,vec3(1.0,0.0,0.0))+vec3(0.0,0.0,1e-4)),s=cross(b,T); float a=k.x*TAU; float r=kind==1?mix(0.056,0.004,pow(v,0.8)):mix(0.040,0.012,v)+0.026*exp(-pow((v-0.72)/0.2,2.0)); r*=sqrt(clamp((1.0-v)*14.0,0.0,1.0)); vec3 d=s*cos(a)+b*sin(a); VERTEX=P+d*r; NORMAL=d; }
#endif
	rp=CUSTOM0.xyz;
#ifdef DRAPE
	if(kind==3) rp=vec3(sin(CUSTOM0.x*TAU)*0.17,mix(ys.x,ys.y,CUSTOM0.y),cos(CUSTOM0.x*TAU)*0.17);
	else if(kind>0&&kind<4) rp=vec3(cos(CUSTOM0.x*TAU)*0.05,0.95-CUSTOM0.y*0.95,sin(CUSTOM0.x*TAU)*0.05+0.25);
#endif
	zone=CUSTOM0.w>10.5?floor(CUSTOM0.w-9.5):0.0;
	lay=floor(UV2.x+0.5);
	if(lay==53.0){ // a flame: one point that opens into a sheet facing the eye
		vec3 o=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; float sc=length(MODEL_MATRIX[1].xyz)*UV2.y; vec3 r=INV_VIEW_MATRIX[0].xyz; r=normalize(vec3(r.x,0.0,r.z)+1e-5);
		o+=r*(UV.x-0.5)*sc*1.5+vec3(0.0,(1.0-UV.y)*sc*2.1-sc*0.12,0.0); VERTEX=(inverse(MODEL_MATRIX)*vec4(o,1.0)).xyz; }
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	if((lay==32.0||lay==44.0||lay==45.0||lay==37.0)&&distance(wp,CAMERA_POSITION_WORLD)<45.0){ // cloth and hair are never quite still
		float k=(outdoor>0.5?0.4+w_wind:0.3)*(lay==37.0?0.0022:weather>0.5?0.022:0.0035); vec3 o2=wn*k*(sin(TIME*3.1+wp.x*7.0+wp.y*11.0+wp.z*5.0)*0.6+sin(TIME*5.7+wp.y*19.0-wp.x*9.0)*0.4); VERTEX+=(inverse(MODEL_MATRIX)*vec4(o2,0.0)).xyz; wp+=o2; }
	hair=MODEL_NORMAL_MATRIX*(vec3(0.0,1.0,0.0)-NORMAL*NORMAL.y);
}
void fragment(){
	if(fade<0.99){ int i=(int(FRAGCOORD.x)&3)+(int(FRAGCOORD.y)&3)*4; float b[16]=float[](0.,8.,2.,10.,12.,4.,14.,6.,3.,11.,1.,9.,15.,7.,13.,5.); if(fade*16.0<=b[i]) discard; }
	float l=lay;
	if(l==53.0){ // fire: tongues that rise, split and let go, with sparks above
		vec2 u=vec2(UV.x,1.0-UV.y); float ph=COLOR.r*40.0; float T=TIME*1.7+ph; float y=u.y;
		float n1=vn3(vec2(u.x*3.0+ph,y*2.6-T*1.5)), n2=vn3(vec2(u.x*7.0-ph,y*5.5-T*2.6)), n3=vn3(vec2(u.x*15.0+ph,y*11.0-T*4.0)), n4=vn3(vec2(u.x*31.0+ph,y*19.0-T*6.0));
		float x=(u.x-0.5)+(n1-0.5)*0.34*y+(n2-0.5)*0.17*y+(n3-0.5)*0.05*y+sin(T*1.3+y*4.0)*0.035*y;
		float w=0.30*pow(clamp(y*7.0+0.25,0.0,1.0),0.5)*pow(clamp(1.0-y*1.12,0.0,1.0),0.75);
		float f=1.0-abs(x)/max(w,0.001); float heat=f*1.15-y*0.75-(n2*0.42+n3*0.28+n4*0.14)*(0.35+y*1.2)+0.28;
		vec3 fc=vec3(0.0); bool on=heat>0.05&&w>0.002;
		if(on){ fc=mix(vec3(0.55,0.05,0.01),vec3(1.0,0.27,0.03),smoothstep(0.04,0.28,heat)); fc=mix(fc,vec3(1.0,0.60,0.13),smoothstep(0.22,0.55,heat)); fc=mix(fc,vec3(1.0,0.92,0.62),smoothstep(0.55,0.95,heat)); fc=mix(fc,vec3(0.22,0.3,0.9),smoothstep(0.08,0.0,y)*0.5); fc*=0.75+heat*2.1; }
		else for(int i=0;i<5;i++){ float h=hs2(vec2(float(i),ph)); float v=fract(TIME*(0.35+h*0.3)+h*7.0); vec2 q=vec2(0.5+(hs2(vec2(h,floor(TIME*(0.35+h*0.3)+h*7.0)))-0.5)*0.5+sin(v*9.0+h*20.0)*0.05,0.15+v*0.85); if(length((u-q)*vec2(1.0,1.4))<0.009){ on=true; fc=vec3(1.0,0.45,0.1)*(3.2-v*2.8); } }
		if(!on) discard; ALBEDO=vec3(0.0); EMISSION=fc*2.4; ROUGHNESS=1.0; SPECULAR=0.0; IRRADIANCE=vec4(0.0,0.0,0.0,1.0); mt=vec4(0.0); sh=vec4(0,1,0,1);
	} else {
	if(COLOR.a<0.99&&COLOR.a<0.06+vn2(wp.xz*1.1)*0.62+vn2(wp.xz*4.7)*0.27) discard; // ragged edge of a trodden place
	bool face=l>64.5; if(face) l=36.0;
	vec3 p1=dFdx(VERTEX),p2=dFdy(VERTEX); vec2 u1=dFdx(UV),u2=dFdy(UV); vec2 q=UV; float D=deep(l), dz=-VERTEX.z, cav=1.0, self=1.0;
	if(D>0.0&&w_det>0.5){
		float det=u1.x*u2.y-u2.x*u1.y; D*=1.0-smoothstep(16.0,32.0,dz);
		if(D>0.002&&abs(det)>1e-12){
			vec3 Tu=(p1*u2.y-p2*u1.y)/det, Tv=(p2*u1.x-p1*u2.x)/det, eye=normalize(-VERTEX), gn=normalize(NORMAL); float up=max(abs(dot(eye,gn)),0.28);
			float lod=clamp(0.5*log2(max(dot(u1,u1),dot(u2,u2))*262144.0),0.0,6.0);
			vec2 go=vec2(dot(eye,Tu)/dot(Tu,Tu),dot(eye,Tv)/dot(Tv,Tv))/up*D; float k=0.0, h=1.0, ph=1.0; int N=w_det>1.5?16:9; float st=1.0/float(N);
			for(int i=0;i<N;i++){ h=1.0-textureLod(nrm,vec3(q,l),lod).a; if(k>=h) break; ph=h; q-=go*st; k+=st; }
			if(k>0.0){ float o=clamp((k-h)/max((k-h)+(ph-k+st),0.001),0.0,1.0); q+=go*st*o; }
			if(dz<16.0&&outdoor>0.5){ // one stone throws its shadow on the next
				vec3 s=normalize((VIEW_MATRIX*vec4(w_sun,0.0)).xyz); float su=dot(s,gn)*(dot(eye,gn)<0.0?-1.0:1.0); if(su>0.06){ vec2 gs=vec2(dot(s,Tu)/dot(Tu,Tu),dot(s,Tv)/dot(Tv,Tv))/max(su,0.25)*D; float h0=textureLod(nrm,vec3(q,l),lod).a, o=0.0; for(int i=1;i<=5;i++){ float t=float(i)*0.13; o=max(o,(textureLod(nrm,vec3(q+gs*t,l),lod).a-h0-t)*(1.0-t)); } self=1.0-clamp(o*5.0,0.0,1.0)*(1.0-smoothstep(9.0,16.0,dz))*0.85; } }
		}
	}
	vec4 t=textureGrad(tex,vec3(q,l),u1,u2); if(t.a<0.4) discard;
	vec4 nr=textureGrad(nrm,vec3(q,l),u1,u2); if(D>0.0) cav=mix(0.55,1.0,smoothstep(0.0,0.5,nr.a));
	vec3 c=(face?mix(vec3(1.0),t.rgb*1.45,0.35):t.rgb)*pow(max(COLOR.rgb,vec3(0.0)),vec3(1.75));
	if(l>57.5&&l<61.5) c*=0.78; vec2 n=nr.xy*2.0-1.0; float ro=nr.b, sp=0.35, me=0.0; mt=vec4(0.0); float bump=1.0;
	bool stone=l==16.0||l==55.0||l==3.0||l==9.0||l==57.0||l==58.0||l==64.0||l==11.0||(l>58.5&&l<61.5), wood=l==17.0||l==26.0||l==54.0||l==14.0||l==22.0||l==15.0, roof=l==18.0||l==19.0, plaster=l==20.0||l==52.0;
	if(weather>0.0&&l!=21.0&&UV2.y==0.0){ // years of rain, sun and moss
		float along=abs(wn.x)>abs(wn.z)?wp.z:wp.x; float wall=1.0-smoothstep(0.35,0.75,abs(wn.y));
		float big=vn2(vec2(along*0.45+wn.x*7.0,wp.y*0.5+wn.z*5.0)+wp.xz*0.11)*0.8+vn2(vec2(along*1.3,wp.y*1.4+7.0)+wp.xz*0.3)*0.2, fine=vn2(vec2(along*3.1,wp.y*3.3)+wp.xz*0.7);
		float run=smoothstep(0.50,0.85,vn2(vec2(along*2.6,wp.y*0.13+3.0))+(fine-0.5)*0.25)*wall;
		c*=mix(1.0,mix(0.72,1.13,big)*(1.0-0.36*run),weather);
		float g=dot(c,vec3(0.3,0.55,0.15));
		if(wood) c=mix(c,vec3(g*1.06,g*1.02,g*0.96)*1.12,weather*smoothstep(0.42,0.8,big*0.7+fine*0.4)*0.6);
		if((stone||roof)&&outdoor>0.5){ float m=smoothstep(0.60,0.76,big*0.62+fine*0.26+(1.0-cav)*0.40+(roof?0.05:0.0)+wn.y*0.05+(nr.a-0.5)*-0.10); m*=weather*(roof?0.55:l>56.5&&l<62.0?0.3:l==24.0?0.15:0.5); c=mix(c,mix(vec3(0.052,0.072,0.020),vec3(0.135,0.165,0.055),fine),m); ro=mix(ro,0.95,m); }
		if(plaster&&wall>0.5){ float hole=big*0.72+fine*0.3+(nr.a-0.5)*0.05; if(l!=20.0||hole>0.69){ if(hole>0.71){ vec4 b2=textureGrad(nrm,vec3(q*1.6,16.0),u1*1.6,u2*1.6); vec3 br=textureGrad(tex,vec3(q*1.6,16.0),u1*1.6,u2*1.6).rgb; float ed=smoothstep(0.74,0.71,hole); c=br*vec3(0.85,0.62,0.5)*mix(0.95,0.45,ed); n=b2.xy*2.0-1.0; ro=b2.b; } } c*=1.0-0.3*smoothstep(0.55,0.7,hole)*step(hole,0.71); }
		if(l==30.0||l==38.0){ float ru=weather*smoothstep(0.45,0.75,big*0.6+fine*0.45)*0.75; c=mix(c,vec3(0.20,0.075,0.028)*(0.6+0.8*fine),ru); ro=mix(ro,0.9,ru); me=-ru; }
	}
	if(dz<9.0&&!face&&l!=51.0&&UV2.y==0.0){ vec4 g=textureGrad(noi,q*3.7,u1*3.7,u2*3.7); float k=(1.0-smoothstep(4.0,9.0,dz)); c*=1.0+(g.b-0.5)*0.34*k*(l==36.0?0.3:1.0); n+=vec2(g.b-textureGrad(noi,q*3.7+vec2(0.006,0.0),u1*3.7,u2*3.7).b,g.b-textureGrad(noi,q*3.7+vec2(0.0,0.006),u1*3.7,u2*3.7).b)*1.6*k*(l==36.0?0.3:1.0)*(1.0-0.75*w_wet*outdoor); } // the grain that only shows from close by
	float tm=0.0, hh=0.0, foot=length(fwidth(rp)), near=1.0-smoothstep(0.022,0.040,foot); bool worn=zone>0.5&&l!=51.0&&near>0.0;
	if(worn){ vec3 c0=c; float r0=ro; vec3 rn=normalize(cross(dFdx(rp),dFdy(rp))+1e-12); vec3 vn_=normalize(cross(p1,p2)+1e-12); if(vn_.z<0.0) rn=-rn; rn=-rn*0.0+rn; tailor(l,zone,rp,rn,c,face?c:pow(max(COLOR.rgb,vec3(0.0)),vec3(1.75)),ro,tm,hh); c=mix(c0,c,near); ro=mix(r0,ro,near); tm*=near; if(zone==5.0&&(l==35.0||l==37.0)) n*=0.15; }
#ifdef ORRUN
	if(l==37.0){ c=mix(vec3(0.05,0.07,0.02),vec3(0.13,0.16,0.06),vn3(rp.xy*60.0+rp.z*40.0)); ro=1.0; }
	if(zone==5.0||l==2.0||l==33.0){ // the Walking Mountain: old rock, moss where the rain runs, snow on his shoulders
		vec3 ww=pow(abs(wn),vec3(3.0)); ww/=ww.x+ww.y+ww.z; vec3 k3=(texture(tex,vec3(rp.zy*3.4,3.0)).rgb*ww.x+texture(tex,vec3(rp.xz*3.4,3.0)).rgb*ww.y+texture(tex,vec3(rp.xy*3.4,3.0)).rgb*ww.z);
		vec3 k4=(texture(tex,vec3(rp.zy*11.0,3.0)).rgb*ww.x+texture(tex,vec3(rp.xz*11.0,3.0)).rgb*ww.y+texture(tex,vec3(rp.xy*11.0,3.0)).rgb*ww.z);
		float f1=vn3(rp.xy*9.0+rp.z*7.0), f2=vn3(rp.xy*31.0-rp.z*23.0), f3=vn3(vec2(rp.x*60.0+rp.z*40.0,rp.y*6.0)); float ck=smoothstep(0.10,0.02,abs(vn3(rp.xy*13.0+rp.z*19.0+f2*0.8)-0.5));
		c=(k3*0.65+k4*0.55)*mix(vec3(0.62,0.58,0.53),vec3(0.95,0.92,0.86),f1)*(0.75+0.4*f3); c*=1.0-0.62*ck;
		if(l==33.0) c*=vec3(0.52,0.42,0.33);
		float ms=smoothstep(0.42,0.62,wn.y*0.45+f1*0.45+f2*0.22); c=mix(c,mix(vec3(0.045,0.065,0.018),vec3(0.12,0.15,0.045),f2),ms*0.85);
		c=mix(c,vec3(0.80,0.84,0.90),smoothstep(0.62,0.80,wn.y*0.8+f2*0.3)*smoothstep(1.28,1.40,rp.y));
		ro=0.95; l=2.0; }
#endif
	// what it is made of
	if(l==30.0||l==31.0||l==38.0||l==41.0){ me=clamp(0.92+me,0.0,1.0); sp=0.5; c=mix(c,c*1.25,me); }
	else if(l==36.0){ mt.y=1.0; sp=0.42; ro=clamp(ro*0.92,0.40,0.62); bump=0.7; }
	else if(l==37.0){ mt.w=zone==5.0?0.22:0.85; sp=0.3; bump=0.8; }
	else if(l==32.0||l==44.0||l==45.0){ mt.z=zone>6.5&&zone<7.5?0.12:1.0; sp=0.2; ro=0.95; bump=0.8; }
	else if(l==33.0||l==35.0){ sp=0.45; }
	else if(l==21.0||l==40.0||l==12.0){ sp=0.7; }
	else if(l==23.0||l==34.0){ sp=0.5; }
	else if(l>45.5&&l<47.5||l==27.0||l==28.0||l==56.0||l==62.0||l==63.0||l==18.0||l==29.0){ mt.x=l==18.0||l==29.0?0.0:0.6; sp=0.2; }
	vec3 T=normalize(p1*u2.y-p2*u1.y+1e-7); vec3 B=normalize(p2*u1.x-p1*u2.x+1e-7); float hand=u1.x*u2.y-u1.y*u2.x<0.0?-1.0:1.0;
	vec3 N=normalize(NORMAL+vec3(0.0,0.0,1e-5)); N=normalize(N+(T*n.x+B*n.y)*hand*bump); vec3 W=normalize((INV_VIEW_MATRIX*vec4(N,0.0)).xyz);
	if(worn){ me=max(me,tm); float fd=(1.0-smoothstep(0.007,0.020,foot))*clamp(length(p1)/max(length(dFdx(rp)),1e-6),0.3,12.0); float hx=dFdx(hh),hy=dFdy(hh); vec3 r1=cross(p2,N),r2=cross(N,p1); float dt=dot(p1,r1); vec3 gr=sign(dt)*(hx*r1+hy*r2); float gl=length(gr)/max(abs(dt),1e-9); gr*=min(1.0,0.9/max(gl,1e-4)); N=normalize(max(abs(dt),1e-9)*N-gr*fd*clamp(1.0,0.0,1.0)); W=normalize((INV_VIEW_MATRIX*vec4(N,0.0)).xyz); }
	float dry=1.0;
	if(outdoor>0.5){ float w=w_wet*(0.55+0.45*clamp(wn.y+0.4,0.0,1.0)); c*=1.0-0.38*w*(1.0-me); ro=mix(ro,ro*0.32,w); sp=mix(sp,0.5,w);
		if(w_wet>0.05&&wn.y>0.9){ float pd=w_wet*smoothstep(0.50,0.62,vn2(wp.xz*0.55)*0.65+vn2(wp.xz*2.0)*0.2+(1.0-nr.a)*0.28); ro=mix(ro,0.05,pd); c*=1.0-0.45*pd; N=normalize(mix(N,normalize(NORMAL),pd)); W=normalize(mix(W,wn,pd)); }
		if(w_snow>0.004){ float s=smoothstep(0.0,0.16,W.y*0.5+wn.y*0.5-0.78+(weather>0.5?0.30*smoothstep(0.2,0.45,wn.y):0.0)+w_snow*0.36+(vn2(wp.xz*1.7)-0.5)*0.22-(nr.a-0.5)*0.12)*smoothstep(0.0,0.3,w_snow); vec4 sn=texture(tex,vec3(wp.xz*0.4,4.0)); c=mix(c,sn.rgb*0.60,s); ro=mix(ro,0.7,s); me*=1.0-s; mt*=1.0-s; } }
	NORMAL=N; float e=UV2.y>=0.0?UV2.y:-UV2.y*w_night;
#ifdef ORRUN
	FOG=vec4(mix(haze,haze*0.6+w_low*0.8,clamp(dot(w_low,vec3(1.0)),0.0,1.0)*0.6),1.0-exp(-max(-VERTEX.z,0.0)*thick)*mix(0.12,1.0,smoothstep(-5.0,120.0,wp.y-floor_y+vn2(wp.xz*0.02)*40.0)));
#endif
#ifdef ORRUN
	ro=max(ro,0.86); sp=0.25;
#endif
	ALBEDO=mix(c,flash.rgb,flash.a*0.55); METALLIC=me; ROUGHNESS=clamp(ro,0.05,1.0); SPECULAR=sp; AO=cav; AO_LIGHT_AFFECT=0.45;
	vec3 V=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.0)).xyz); vec3 am=hemi(W); IRRADIANCE=vec4(am+(w_sky*0.7+w_low)*pow(1.0-clamp(dot(N,VIEW),0.0,1.0),3.5)*(W.y*0.35+0.65)*(mt.y+mt.z*0.6+mt.w*0.8)*0.9,1.0);
	if(outdoor<0.5||me>0.0) RADIANCE=vec4(hemi(reflect(-V,W))*mix(1.2,0.9,ro)*(outdoor<0.5?1.6:1.15),outdoor<0.5?1.0:0.35);
	EMISSION=c*e*(e>0.0?1.15:1.0)+flash.rgb*flash.a*0.14;
	sh.w=self*(outdoor>0.5?clouds(wp):1.0); sh.xyz=(VIEW_MATRIX*vec4(hair,0.0)).xyz+1e-5; }
}
