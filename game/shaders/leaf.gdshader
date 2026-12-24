shader_type spatial;
render_mode cull_disabled, alpha_to_coverage;
// Trees, bushes and rocks. near_lod: +R keeps instances closer than R, -R keeps those farther than R.
#include "res://shaders/lit.gdshaderinc"
uniform sampler2DArray tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray nrm : filter_linear_mipmap, repeat_enable;
uniform float near_lod = 300.0;
global uniform vec3 w_season; global uniform float w_wind; global uniform vec3 w_eye; global uniform float w_bare;
varying flat float drops; varying flat float lay; varying float leafy; varying vec3 wn; varying vec3 tint; varying vec3 wp; varying float hgt;
void vertex(){
	vec3 o=MODEL_MATRIX[3].xyz; float d=distance(o.xz,w_eye.xz);
	if((near_lod>0.0&&d>near_lod)||(near_lod<0.0&&d< -near_lod)) VERTEX=vec3(0.0);
	lay=floor(UV2.x+0.5); leafy=(UV2.x>26.5&&UV2.x<28.5)||(UV2.x>45.5&&UV2.x<49.5)||UV2.x>55.5&&UV2.x<63.5?1.0:0.0;
	drops=(UV2.x>26.5&&UV2.x<27.5)||(near_lod<0.0&&UV2.x<0.5)?1.0:0.0;
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; hgt=VERTEX.y;
	if(near_lod>0.0&&d<170.0){ // the trunk leans with the gust, the boughs swing, every spray of leaves trembles
		float gust=0.5+0.5*sin(TIME*0.7+wp.x*0.021+wp.z*0.027)*sin(TIME*0.31+wp.z*0.013); float s=sin(TIME*1.1+o.x*0.3+o.z*0.2)*0.55+gust*1.1; float r=length(VERTEX.xz);
		vec3 m=vec3(s,0.0,s*0.6)*0.0095*VERTEX.y*w_wind; float b=sin(TIME*1.9+o.x+atan(VERTEX.z,VERTEX.x)*2.0+VERTEX.y*0.6); m+=vec3(b*0.3,b,b*0.3)*0.020*r*w_wind*(0.4+gust);
		vec2 c=UV-0.5; float f=sin(TIME*5.3+wp.x*3.1+wp.y*2.3+c.x*4.0)*0.6+sin(TIME*8.7+wp.z*4.1+c.y*5.0)*0.4; m+=NORMAL*f*0.030*leafy*w_wind*(0.35+gust)*smoothstep(170.0,60.0,d); VERTEX+=m*(1.0-smoothstep(130.0,170.0,d)); }
	wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	float h=fract(sin(dot(o.xz,vec2(12.9,78.2)))*43758.5); tint=vec3(0.84+0.30*h,0.9+0.2*fract(h*7.0),0.84+0.2*fract(h*13.0));
}
void fragment(){
	vec4 t=texture(tex,vec3(UV,lay)); float dist=length(VERTEX); ALPHA=leafy>0.5?t.a:1.0;
	if(leafy>0.5){ if(t.a<0.12) discard; ALPHA_SCISSOR_THRESHOLD=0.40; ALPHA_ANTIALIASING_EDGE=0.30; ALPHA_TEXTURE_COORDINATE=UV*512.0; } else { ALPHA_SCISSOR_THRESHOLD=0.1; ALPHA_ANTIALIASING_EDGE=0.0; ALPHA_TEXTURE_COORDINATE=vec2(0.0); }
	if(drops>0.5&&w_bare>0.01){ vec2 q=floor(UV*(near_lod>0.0?21.0:5.0)); if(fract(sin(dot(q,vec2(91.7,47.3))+tint.x*37.0)*4375.5)<w_bare*0.86) discard; }
	vec4 nr=texture(nrm,vec3(UV,lay)); vec3 c=t.rgb*pow(max(COLOR.rgb,vec3(0.0)),vec3(2.2))*tint*(leafy>0.5?0.45:0.9); if(leafy>0.5){ c*=1.0/(1.0+max(c.g-0.16,0.0)*2.2); if(lay==28.0||lay==56.0) c*=vec3(1.45,1.02,0.55); if(near_lod<0.0) c*=1.35; } if(drops>0.5) c*=w_season; else if(leafy>0.5) c*=mix(vec3(1.0),w_season,0.3);
	vec3 p1=dFdx(VERTEX),p2=dFdy(VERTEX); vec2 u1=dFdx(UV),u2=dFdy(UV); vec3 T=normalize(p1*u2.y-p2*u1.y+1e-7), B=normalize(p2*u1.x-p1*u2.x+1e-7); float hand=u1.x*u2.y-u1.y*u2.x<0.0?-1.0:1.0;
	vec3 N=normalize((VIEW_MATRIX*vec4(wn,0.0)).xyz); if(leafy<0.5&&!FRONT_FACING) N=-N; vec2 n=nr.xy*2.0-1.0; N=normalize(N+(T*n.x+B*n.y)*hand*(leafy>0.5?0.75:1.0)*(1.0-smoothstep(60.0,160.0,dist))); vec3 W=normalize((INV_VIEW_MATRIX*vec4(N,0.0)).xyz);
	if(near_lod>0.0&&leafy<0.5&&lay!=50.0){ float mo=smoothstep(0.52,0.72,texture(noi,wp.xz*0.21+wp.y*0.09).b*0.8+W.y*0.18+smoothstep(2.6,0.0,hgt)*0.16+W.z*0.07); c=mix(c,vec3(0.055,0.078,0.022)*(0.6+nr.a),mo*0.72); }
	float s=smoothstep(0.35,0.75,W.y*0.55+0.25+w_snow*0.35+(nr.a-0.5)*0.2)*w_snow*(leafy>0.5?0.85:0.95); c=mix(c,vec3(0.62,0.66,0.72),s);
	float ro=mix(leafy>0.5?0.72:nr.b,0.7,s); c*=1.0-0.28*w_wet; ro=mix(ro,ro*0.45,w_wet);
	ALBEDO=c; ROUGHNESS=ro; SPECULAR=leafy>0.5?0.16:0.3; EMISSION=c*max(UV2.y,0.0); AO=leafy>0.5?mix(0.62,1.0,clamp(COLOR.g*0.9,0.0,1.0)):mix(0.5,1.0,nr.a); AO_LIGHT_AFFECT=0.4;
	mt=vec4(leafy*(1.0-s*0.6),0.0,0.0,0.0); sh=vec4(0.0,1.0,0.0,clouds(wp)); IRRADIANCE=vec4(hemi(W)*(leafy>0.5?1.06:1.0),1.0); NORMAL=N;
}
