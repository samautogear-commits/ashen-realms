shader_type spatial;
// Everything built from the pixel texture array: buildings, props, creatures, gear.
uniform sampler2DArray tex : source_color, filter_nearest_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray nrm : filter_nearest_mipmap_anisotropic, repeat_enable;
global uniform float w_night; global uniform float w_wet; global uniform float w_snow;
uniform float outdoor = 1.0;
instance uniform vec4 flash : source_color = vec4(0.0);
instance uniform float fade = 1.0;
varying vec3 wp; varying vec3 wn;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(MODEL_NORMAL_MATRIX*NORMAL); }
void fragment(){
	if(fade<0.99){ int i=(int(FRAGCOORD.x)&3)+(int(FRAGCOORD.y)&3)*4; float b[16]=float[](0.,8.,2.,10.,12.,4.,14.,6.,3.,11.,1.,9.,15.,7.,13.,5.); if(fade*16.0<=b[i]) discard; }
	float l=floor(UV2.x+0.5); vec4 t=texture(tex,vec3(UV,l)); if(t.a<0.4) discard;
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
	BACKLIGHT=vec3(0.0);
}
