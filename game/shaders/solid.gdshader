shader_type spatial;
global uniform float w_ink;
// Everything built from the pixel texture array: buildings, props, creatures, gear.
uniform sampler2DArray tex : source_color, filter_nearest_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray nrm : filter_nearest_mipmap_anisotropic, repeat_enable;
global uniform float w_night; global uniform float w_wet; global uniform float w_snow;
uniform float outdoor = 1.0;
instance uniform vec4 flash : source_color = vec4(0.0);
instance uniform float fade = 1.0;
varying vec3 wp; varying vec3 wn;
float hs2(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float vn2(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(hs2(i),hs2(i+vec2(1,0)),f.x),mix(hs2(i+vec2(0,1)),hs2(i+vec2(1,1)),f.x),f.y); }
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
	vec4 t=texture(tex,vec3(UV,l)); if(t.a<0.4) discard;
	vec3 c=t.rgb*pow(max(COLOR.rgb,vec3(0.0)),vec3(1.75));
	vec3 n=texture(nrm,vec3(UV,l)).xyz*2.0-1.0;
	vec3 p1=dFdx(VERTEX),p2=dFdy(VERTEX); vec2 u1=dFdx(UV),u2=dFdy(UV);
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
	if(SPECULAR_AMOUNT>0.0){ float h=clamp(dot(NORMAL,normalize(LIGHT+VIEW)),0.0,1.0); float g=mix(6.0,90.0,1.0-ROUGHNESS); float s=pow(h,g)*(g+8.0)*0.02; s=mix(s,step(0.35,s)*0.9,w_ink); SPECULAR_LIGHT+=s*nl0*ATTENUATION*LIGHT_COLOR*mix(0.12,1.0,METALLIC); }
}
