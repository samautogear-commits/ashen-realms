shader_type spatial;
// Everything that is built, worn or alive: walls, tools, armour, skin, hair and cloth.
#include "res://shaders/lit.gdshaderinc"
uniform sampler2DArray tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float outdoor = 1.0; uniform float weather = 0.0;
global uniform float w_wind;
instance uniform vec4 flash : source_color = vec4(0.0);
instance uniform float fade = 1.0;
varying vec3 wp; varying vec3 wn; varying vec3 hair; varying flat float lay;
float hs2(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float vn2(vec2 p){ return textureLod(noi,p/16.0,0.0).b; }
float vn3(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(hs2(i),hs2(i+vec2(1,0)),f.x),mix(hs2(i+vec2(0,1)),hs2(i+vec2(1,1)),f.x),f.y); }
float deep(float l){ // how far the stones and boards of a surface stand out, in metres
	return l==57.0||l==64.0||l==9.0?0.085:l==16.0||l==24.0||l==25.0||l==55.0?0.075:l==58.0||l==59.0||l==60.0||l==61.0||l==11.0?0.045:l==19.0||l==18.0||l==14.0?0.08:l==15.0||l==3.0?0.06:l==17.0?0.03:l==26.0||l==54.0?0.035:l==43.0?0.06:l==20.0||l==21.0||l==22.0?0.03:0.0; }
void vertex(){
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
	// what it is made of
	if(l==30.0||l==31.0||l==38.0||l==41.0){ me=clamp(0.92+me,0.0,1.0); sp=0.5; c=mix(c,c*1.25,me); }
	else if(l==36.0){ mt.y=1.0; sp=0.42; ro=clamp(ro*0.92,0.40,0.62); bump=0.7; }
	else if(l==37.0){ mt.w=0.85; sp=0.3; bump=0.8; }
	else if(l==32.0||l==44.0||l==45.0){ mt.z=1.0; sp=0.2; ro=0.95; bump=0.8; }
	else if(l==33.0||l==35.0){ sp=0.45; }
	else if(l==21.0||l==40.0||l==12.0){ sp=0.7; }
	else if(l==23.0||l==34.0){ sp=0.5; }
	else if(l>45.5&&l<47.5||l==27.0||l==28.0||l==56.0||l==62.0||l==63.0||l==18.0||l==29.0){ mt.x=l==18.0||l==29.0?0.0:0.6; sp=0.2; }
	vec3 T=normalize(p1*u2.y-p2*u1.y+1e-7); vec3 B=normalize(p2*u1.x-p1*u2.x+1e-7); float hand=u1.x*u2.y-u1.y*u2.x<0.0?-1.0:1.0;
	vec3 N=normalize(NORMAL+vec3(0.0,0.0,1e-5)); N=normalize(N+(T*n.x+B*n.y)*hand*bump); vec3 W=normalize((INV_VIEW_MATRIX*vec4(N,0.0)).xyz);
	float dry=1.0;
	if(outdoor>0.5){ float w=w_wet*(0.55+0.45*clamp(wn.y+0.4,0.0,1.0)); c*=1.0-0.38*w*(1.0-me); ro=mix(ro,ro*0.32,w); sp=mix(sp,0.5,w);
		if(w_wet>0.05&&wn.y>0.9){ float pd=w_wet*smoothstep(0.50,0.62,vn2(wp.xz*0.55)*0.65+vn2(wp.xz*2.0)*0.2+(1.0-nr.a)*0.28); ro=mix(ro,0.05,pd); c*=1.0-0.45*pd; N=normalize(mix(N,normalize(NORMAL),pd)); W=normalize(mix(W,wn,pd)); }
		if(w_snow>0.004){ float s=smoothstep(0.0,0.16,W.y*0.5+wn.y*0.5-0.78+(weather>0.5?0.30*smoothstep(0.2,0.45,wn.y):0.0)+w_snow*0.36+(vn2(wp.xz*1.7)-0.5)*0.22-(nr.a-0.5)*0.12)*smoothstep(0.0,0.3,w_snow); vec4 sn=texture(tex,vec3(wp.xz*0.4,4.0)); c=mix(c,sn.rgb*0.60,s); ro=mix(ro,0.7,s); me*=1.0-s; mt*=1.0-s; } }
	NORMAL=N; float e=UV2.y>=0.0?UV2.y:-UV2.y*w_night;
	ALBEDO=mix(c,flash.rgb,flash.a*0.55); METALLIC=me; ROUGHNESS=clamp(ro,0.05,1.0); SPECULAR=sp; AO=cav; AO_LIGHT_AFFECT=0.45;
	vec3 V=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.0)).xyz); vec3 am=hemi(W); IRRADIANCE=vec4(am+(w_sky*0.7+w_low)*pow(1.0-clamp(dot(N,VIEW),0.0,1.0),3.5)*(W.y*0.35+0.65)*(mt.y+mt.z*0.6+mt.w*0.8)*0.9,1.0);
	if(outdoor<0.5||me>0.0) RADIANCE=vec4(hemi(reflect(-V,W))*mix(1.2,0.9,ro)*(outdoor<0.5?1.6:1.15),outdoor<0.5?1.0:0.35);
	EMISSION=c*e*(e>0.0?1.15:1.0)+flash.rgb*flash.a*0.14;
	sh.w=self*(outdoor>0.5?clouds(wp):1.0); sh.xyz=(VIEW_MATRIX*vec4(hair,0.0)).xyz+1e-5; }
}
