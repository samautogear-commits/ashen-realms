shader_type spatial;
global uniform float w_ink;
uniform sampler2DArray tex : source_color, filter_nearest_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray nrm : filter_nearest_mipmap_anisotropic, repeat_enable;
uniform sampler2D hmap : filter_linear, repeat_disable; uniform sampler2D gmap : filter_nearest, repeat_disable;
uniform vec2 dim = vec2(4352.0,4224.0);
global uniform float w_wet; global uniform float w_snow; global uniform vec3 w_season; global uniform float w_night;
varying vec3 wp;
float hs(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(hs(i),hs(i+vec2(1,0)),f.x),mix(hs(i+vec2(0,1)),hs(i+vec2(1,1)),f.x),f.y); }
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX.x,0.0,VERTEX.z,1.0)).xyz; ivec2 q=clamp(ivec2(floor(wp.xz/4.0+dim*0.5+0.5)),ivec2(0),ivec2(dim)-1);
	wp.y=texelFetch(hmap,q,0).r+VERTEX.y; VERTEX.y=wp.y-MODEL_MATRIX[3].y; NORMAL=vec3(0,1,0);
}
void fragment(){
	vec2 uvh=(wp.xz/4.0+dim*0.5+0.5)/dim; vec2 e=1.0/dim;
	float hx=texture(hmap,uvh-vec2(e.x,0)).r-texture(hmap,uvh+vec2(e.x,0)).r, hz=texture(hmap,uvh-vec2(0,e.y)).r-texture(hmap,uvh+vec2(0,e.y)).r;
	vec3 N=normalize(vec3(hx,8.0,hz)); float dist=length(VERTEX);
	vec2 px=floor(wp.xz*25.6)/25.6; vec2 jit=vec2(vn(px*0.9)+vn(px*3.1+7.0)*0.5,vn(px*0.9+31.0)+vn(px*3.1+53.0)*0.5)*0.9-0.68+(vec2(hs(px),hs(px+9.0))-0.5)*0.35;
	ivec2 gq=clamp(ivec2(floor(wp.xz/4.0+dim*0.5+0.5+jit*1.15)),ivec2(0),ivec2(dim)-1); vec4 g=texelFetch(gmap,gq,0)*255.0;
	float slope=1.0-N.y; float cl=smoothstep(0.17,0.24,slope+(vn(px*0.35)-0.5)*0.1); bool cliff=cl>0.5; float layer=floor((cliff?g.g:g.r)+0.5);
	vec2 uv; vec3 T,B; if(cliff){ if(abs(N.x)>abs(N.z)){ uv=vec2(wp.z,-wp.y); T=vec3(0,0,1);} else { uv=vec2(wp.x,-wp.y); T=vec3(1,0,0);} B=vec3(0,-1,0); uv*=0.17; uv.y+=(vn(wp.xz*0.05)-0.5)*3.0; } else { uv=wp.xz*0.4; T=vec3(1,0,0); B=vec3(0,0,1); }
	vec3 c=texture(tex,vec3(uv,layer)).rgb; float far=smoothstep(12.0,70.0,dist); if(far>0.0) c=mix(c,texture(tex,vec3(uv*0.13,layer)).rgb*0.6+textureLod(tex,vec3(uv,layer),6.0).rgb*0.4,far*0.65);
	vec3 n=texture(nrm,vec3(uv,layer)).xyz*2.0-1.0; N=normalize(N+(T*n.x+B*n.y)*0.8*(1.0-far*0.8));
	c*=0.72+0.5*vn(wp.xz*0.013)+0.16*vn(wp.xz*0.11);
	if(cliff){ // beds of older and younger stone, weathered streaks, moss where it is not too steep
		float band=vn(vec2(wp.y*0.16+vn(wp.xz*0.02)*5.0,3.0)); c*=mix(vec3(0.74,0.72,0.74),vec3(1.16,1.10,1.0),band); c*=0.86+0.28*vn(vec2((abs(N.x)>abs(N.z)?wp.z:wp.x)*0.5,wp.y*0.05));
		if(g.g>2.5&&g.g<3.5&&g.r!=6.0&&g.r!=4.0&&g.r!=11.0) c=mix(c,vec3(0.10,0.15,0.055)*(0.7+0.8*vn(px*1.3)),smoothstep(0.52,0.72,vn(wp.xz*0.09)+vn(px*0.7)*0.25)*smoothstep(0.62,0.3,slope)*0.75); }
	bool green=layer==0.0||layer==1.0||layer==10.0||layer==13.0; if(green) c*=w_season;
	float lava=layer==7.0?1.0:0.0; float glow=lava*smoothstep(0.25,0.6,c.r)*(0.8+0.35*sin(TIME*0.7+vn(wp.xz*0.3)*9.0));
	c=mix(c,vec3(0.86,0.9,0.96),w_snow*(1.0-lava)*smoothstep(0.25,0.1,slope+vn(px*0.5)*0.1-0.05));
	if(wp.y<0.6) c*=mix(1.0,0.55,smoothstep(0.6,-0.2,wp.y));
	c*=1.0-0.3*w_wet;
	ALBEDO=c; EMISSION=c*vec3(1.0,0.55,0.35)*glow*1.7; ROUGHNESS=mix(layer==12.0?0.25:0.95,0.5,w_wet*0.8); SPECULAR=0.25; NORMAL=normalize((VIEW_MATRIX*vec4(N,0.0)).xyz);
}

void light(){ // smooth by daylight, or in three clear steps when the ink is on
	float nl0=clamp(dot(NORMAL,LIGHT),0.0,1.0); float st=smoothstep(0.02,0.07,nl0)*0.34+smoothstep(0.30,0.35,nl0)*0.30+smoothstep(0.66,0.71,nl0)*0.36; float a=ATTENUATION; float nl=mix(nl0,st,w_ink*1.0);
	DIFFUSE_LIGHT+=(vec3(nl))*a*LIGHT_COLOR/PI;
}
