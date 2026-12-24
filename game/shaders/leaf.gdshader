shader_type spatial;
render_mode cull_disabled;
global uniform float w_ink;
// Trees and bushes. near_lod: +R keeps instances closer than R, -R keeps those farther than R.
uniform sampler2DArray tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform float near_lod = 300.0;
global uniform vec3 w_season; global uniform float w_snow; global uniform float w_wind; global uniform vec3 w_eye;
global uniform float w_bare; varying flat float drops;
varying float leafy; varying float up; varying vec3 tint;
void vertex(){
	vec3 o=MODEL_MATRIX[3].xyz; float d=distance(o.xz,w_eye.xz);
	if((near_lod>0.0&&d>near_lod)||(near_lod<0.0&&d< -near_lod)) VERTEX=vec3(0.0);
	leafy=(UV2.x>26.5&&UV2.x<28.5)||(UV2.x>45.5&&UV2.x<49.5)||UV2.x>55.5?1.0:0.0;
	drops=(UV2.x>26.5&&UV2.x<27.5)||(near_lod<0.0&&UV2.x<0.5)?1.0:0.0;
	vec3 wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	float s=sin(TIME*1.3+wp.x*0.13+wp.z*0.17)*0.6+sin(TIME*3.1+wp.x*0.9+wp.y*0.7)*0.25*leafy;
	if(near_lod>0.0) VERTEX.xz+=vec2(s,s*0.6)*0.012*VERTEX.y*w_wind*(0.4+leafy);
	up=normalize(MODEL_NORMAL_MATRIX*NORMAL).y;
	float h=fract(sin(dot(o.xz,vec2(12.9,78.2)))*43758.5); tint=vec3(0.86+0.28*h,0.9+0.2*fract(h*7.0),0.86+0.2*fract(h*13.0));
}
void fragment(){
	vec4 t=texture(tex,vec3(UV,floor(UV2.x+0.5))); if(t.a<0.35) discard;
	if(drops>0.5&&w_bare>0.01){ vec2 q=floor(UV*(near_lod>0.0?21.0:5.0)); if(fract(sin(dot(q,vec2(91.7,47.3))+tint.x*37.0)*4375.5)<w_bare*0.86) discard; }
	vec3 c=t.rgb*pow(max(COLOR.rgb,vec3(0.0)),vec3(2.2))*tint; if(drops>0.5) c*=w_season; else if(leafy>0.5) c*=mix(vec3(1.0),w_season,0.3);
	c=mix(c,vec3(0.86,0.9,0.95),clamp(up*0.6+0.35,0.0,1.0)*w_snow*(0.5+0.5*leafy));
	ALBEDO=c; ROUGHNESS=1.0; SPECULAR=0.1; EMISSION=c*max(UV2.y,0.0);
	if(leafy>0.5){ if(!FRONT_FACING) NORMAL=-NORMAL; BACKLIGHT=c*0.55; }
}

void light(){ // smooth by daylight, or in three clear steps when the ink is on
	float nl0=clamp(dot(NORMAL,LIGHT),0.0,1.0); float st=smoothstep(0.02,0.07,nl0)*0.34+smoothstep(0.30,0.35,nl0)*0.30+smoothstep(0.66,0.71,nl0)*0.36; float a=ATTENUATION; float nl=mix(nl0,st,w_ink*1.0);
	DIFFUSE_LIGHT+=(vec3(nl)+vec3(clamp(-dot(NORMAL,LIGHT),0.0,1.0))*0.55)*a*LIGHT_COLOR/PI;
}
