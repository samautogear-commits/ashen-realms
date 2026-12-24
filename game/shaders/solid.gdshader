shader_type spatial;
global uniform float w_ink;
// Everything built from the pixel texture array: buildings, props, creatures, gear.
uniform sampler2DArray tex : source_color, filter_nearest_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray nrm : filter_nearest_mipmap_anisotropic, repeat_enable;
global uniform float w_night; global uniform float w_wet; global uniform float w_snow;
uniform float outdoor = 1.0; uniform float weather = 0.0;
instance uniform vec4 flash : source_color = vec4(0.0);
instance uniform float fade = 1.0;
varying vec3 wp; varying vec3 wn;
float hs2(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float vn2(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(hs2(i),hs2(i+vec2(1,0)),f.x),mix(hs2(i+vec2(0,1)),hs2(i+vec2(1,1)),f.x),f.y); }
float deep(float l){ // how far the stones and boards of a surface stand out, in metres
	return l==57.0||l==64.0||l==9.0?0.085:l==16.0||l==24.0||l==25.0||l==55.0?0.075:l==58.0||l==59.0||l==60.0||l==61.0||l==11.0?0.05:l==19.0||l==18.0||l==14.0?0.08:l==15.0||l==17.0?0.035:l==26.0||l==54.0?0.03:l==43.0?0.06:0.0; }
void vertex(){
	if(UV2.x>52.5&&UV2.x<53.5){ // a flame: one point that opens into a sheet facing the eye
		vec3 o=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; float sc=length(MODEL_MATRIX[1].xyz)*UV2.y; vec3 r=INV_VIEW_MATRIX[0].xyz; r=normalize(vec3(r.x,0.0,r.z)+1e-5);
		o+=r*(UV.x-0.5)*sc*1.5+vec3(0.0,(1.0-UV.y)*sc*2.1-sc*0.12,0.0); VERTEX=(inverse(MODEL_MATRIX)*vec4(o,1.0)).xyz; }
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(MODEL_NORMAL_MATRIX*NORMAL); }
void fragment(){
	if(fade<0.99){ int i=(int(FRAGCOORD.x)&3)+(int(FRAGCOORD.y)&3)*4; float b[16]=float[](0.,8.,2.,10.,12.,4.,14.,6.,3.,11.,1.,9.,15.,7.,13.,5.); if(fade*16.0<=b[i]) discard; }
	float l=floor(UV2.x+0.5);
	if(l==53.0){
		vec2 u=floor(vec2(UV.x,1.0-UV.y)*vec2(44.0,62.0))/vec2(44.0,62.0); float ph=COLOR.r*40.0; float T=TIME*1.7+ph; float y=u.y;
		float n1=vn2(vec2(u.x*3.0+ph,y*2.6-T*1.5)), n2=vn2(vec2(u.x*7.0-ph,y*5.5-T*2.6)), n3=vn2(vec2(u.x*15.0+ph,y*11.0-T*4.0));
		float x=(u.x-0.5)+(n1-0.5)*0.34*y+(n2-0.5)*0.16*y+sin(T*1.3+y*4.0)*0.035*y;
		float w=0.30*pow(clamp(y*7.0+0.25,0.0,1.0),0.5)*pow(clamp(1.0-y*1.12,0.0,1.0),0.75);
		float f=1.0-abs(x)/max(w,0.001); float heat=f*1.15-y*0.75-(n2*0.45+n3*0.3)*(0.35+y*1.2)+0.28;
		vec3 fc=vec3(0.0); bool on=heat>0.04&&w>0.002;
		if(on){ fc=mix(vec3(0.75,0.07,0.01),vec3(1.0,0.30,0.03),smoothstep(0.03,0.28,heat)); fc=mix(fc,vec3(1.0,0.66,0.13),smoothstep(0.22,0.55,heat)); fc=mix(fc,vec3(1.0,0.93,0.62),smoothstep(0.55,0.95,heat)); fc=mix(fc,vec3(0.25,0.3,0.9),smoothstep(0.07,0.0,y)*0.4); fc*=1.0+heat*1.5; }
		else for(int i=0;i<5;i++){ float h=hs2(vec2(float(i),ph)); float v=fract(TIME*(0.35+h*0.3)+h*7.0); vec2 q=vec2(0.5+(hs2(vec2(h,floor(TIME*(0.35+h*0.3)+h*7.0)))-0.5)*0.5+sin(v*9.0+h*20.0)*0.05,0.15+v*0.85); if(length((u-q)*vec2(1.0,1.4))<0.016){ on=true; fc=vec3(1.0,0.45,0.1)*(1.6-v*1.4); } }
		if(!on) discard; ALBEDO=vec3(0.0); EMISSION=fc*2.1; ROUGHNESS=1.0; SPECULAR=0.0;
	} else {
	if(COLOR.a<0.99&&COLOR.a<0.06+vn2(wp.xz*1.1)*0.62+vn2(wp.xz*4.7)*0.27) discard; // ragged edge of a trodden place
	vec3 p1=dFdx(VERTEX),p2=dFdy(VERTEX); vec2 u1=dFdx(UV),u2=dFdy(UV); vec2 q=UV; float D=deep(l), dz=-VERTEX.z, cav=1.0;
	if(D>0.0){
		float det=u1.x*u2.y-u2.x*u1.y; D*=1.0-smoothstep(14.0,30.0,dz);
		if(D>0.002&&abs(det)>1e-12){
			vec3 Tu=(p1*u2.y-p2*u1.y)/det, Tv=(p2*u1.x-p1*u2.x)/det, eye=normalize(-VERTEX); float up=max(abs(dot(eye,normalize(NORMAL))),0.28);
			vec2 go=vec2(dot(eye,Tu)/dot(Tu,Tu),dot(eye,Tv)/dot(Tv,Tv))/up*D; float k=0.0;
			for(int i=0;i<10;i++){ if(k>=1.0-textureLod(nrm,vec3(q,l),0.0).a) break; q-=go*0.1; k+=0.1; }
		}
		cav=mix(0.62,1.04,textureGrad(nrm,vec3(q,l),u1,u2).a);
	}
	vec4 t=textureGrad(tex,vec3(q,l),u1,u2); if(t.a<0.4) discard;
	vec3 c=t.rgb*pow(max(COLOR.rgb,vec3(0.0)),vec3(1.75))*cav;
	vec3 n=textureGrad(nrm,vec3(q,l),u1,u2).xyz*2.0-1.0;
	if(weather>0.0&&l!=21.0&&UV2.y==0.0){ // years of rain, sun and moss
		vec2 px=floor(wp.xz*20.0)/20.0; float py=floor(wp.y*20.0)/20.0; float along=abs(wn.x)>abs(wn.z)?px.y:px.x; float wall=1.0-smoothstep(0.35,0.75,abs(wn.y));
		float big=vn2(vec2(along*0.45+wn.x*7.0,py*0.5+wn.z*5.0)+px*0.11), fine=vn2(vec2(along*3.1,py*3.3)+px*0.7), sp=hs2(vec2(floor(along*20.0),floor(py*20.0))+floor(px*20.0)*0.31);
		float run=smoothstep(0.52,0.85,vn2(vec2(along*2.6,py*0.16+3.0))+(fine-0.5)*0.25)*wall;
		c*=mix(1.0,mix(0.74,1.13,big)*(1.0-0.34*run),weather);
		bool stone=l==16.0||l==55.0||l==3.0||l==9.0||l==57.0||l==58.0||l==64.0||l==11.0||(l>58.5&&l<61.5), wood=l==17.0||l==26.0||l==54.0||l==14.0||l==22.0||l==15.0, roof=l==18.0||l==19.0, plaster=l==20.0||l==52.0||l==53.0;
		float g=dot(c,vec3(0.3,0.55,0.15));
		if(wood) c=mix(c,vec3(g*1.06,g*1.02,g*0.96)*1.12,weather*smoothstep(0.42,0.8,big*0.7+fine*0.4)*0.6);
		if((stone||roof)&&outdoor>0.5){ float m=smoothstep(0.60,0.76,big*0.62+fine*0.3+(1.0-cav)*0.35+(roof?0.05:0.0)+wn.y*0.05+(sp-0.5)*0.16); c=mix(c,vec3(0.13,0.18,0.06)*(0.65+0.7*fine),m*weather*(roof?0.5:l>56.5&&l<62.0?0.3:l==24.0?0.12:0.55)); }
		if(plaster&&wall>0.5){ float hole=big*0.72+fine*0.3+(sp-0.5)*0.05; if(l!=20.0||hole>0.69) { if(hole>0.71){ vec3 br=textureGrad(tex,vec3(q*1.6,16.0),u1*1.6,u2*1.6).rgb; c=br*vec3(0.85,0.62,0.5)*(hole<0.725?0.45:0.95); n=textureGrad(nrm,vec3(q*1.6,16.0),u1*1.6,u2*1.6).xyz*2.0-1.0; } } c*=1.0-0.3*smoothstep(0.55,0.7,hole)*step(hole,0.71); }
		if(l==30.0||l==38.0) c=mix(c,vec3(0.30,0.12,0.045)*(0.6+0.8*fine),weather*smoothstep(0.45,0.75,big*0.6+fine*0.45)*0.7);
		c*=1.0-weather*0.16*step(0.93,sp);
	}
	vec3 T=normalize(p1*u2.y-p2*u1.y+1e-7); vec3 B=normalize(p2*u1.x-p1*u2.x+1e-7); float hand=u1.x*u2.y-u1.y*u2.x<0.0?-1.0:1.0;
	vec3 N=normalize(NORMAL+vec3(0.0,0.0,1e-5)); NORMAL=normalize(N+(T*n.x+B*n.y)*hand*0.55);
	bool metal=(l==30.0||l==31.0||l==38.0||l==41.0);
	METALLIC=metal?0.65:0.0; ROUGHNESS=metal?0.38:0.92; SPECULAR=0.3;
	if(outdoor>0.5){ ROUGHNESS=mix(ROUGHNESS,0.35,w_wet*0.7); c*=1.0-0.25*w_wet; c=mix(c,vec3(0.86,0.9,0.95),smoothstep(0.55,0.8,wn.y)*w_snow); }
	ALBEDO=mix(c,flash.rgb,flash.a);
	float e=UV2.y>=0.0?UV2.y:-UV2.y*w_night; EMISSION=c*e+flash.rgb*flash.a*0.5;
	BACKLIGHT=vec3(0.0); }
}

void light(){ // smooth by daylight, or in three clear steps when the ink is on
	float nl0=clamp(dot(NORMAL,LIGHT),0.0,1.0); float st=smoothstep(0.02,0.07,nl0)*0.34+smoothstep(0.30,0.35,nl0)*0.30+smoothstep(0.66,0.71,nl0)*0.36; float a=ATTENUATION; float nl=mix(nl0,st,w_ink*1.0);
	DIFFUSE_LIGHT+=(vec3(nl))*a*LIGHT_COLOR/PI;
	if(SPECULAR_AMOUNT>0.0){ float h=clamp(dot(NORMAL,normalize(LIGHT+VIEW)),0.0,1.0); float g=mix(6.0,90.0,1.0-ROUGHNESS); float s=pow(h,g)*(g+8.0)*0.02; s=mix(s,step(0.35,s)*0.9,w_ink); SPECULAR_LIGHT+=s*nl0*ATTENUATION*LIGHT_COLOR*mix(mix(0.12,0.012,w_ink),1.0,METALLIC); }
}
