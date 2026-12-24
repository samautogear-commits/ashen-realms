shader_type spatial;
render_mode cull_disabled, shadows_disabled;
global uniform float w_ink;
uniform sampler2DArray tex : source_color, filter_nearest_mipmap, repeat_disable;
uniform sampler2D hmap : filter_nearest, repeat_disable; uniform sampler2D gmap : filter_nearest, repeat_disable; uniform vec2 dim = vec2(4352.0,4224.0); uniform float range = 96.0;
global uniform vec3 w_eye; global uniform float w_wind; global uniform vec3 w_season; global uniform float w_snow;
varying vec3 tint; varying float lay;
float hs(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float H(ivec2 q){ return texelFetch(hmap,clamp(q,ivec2(0),ivec2(dim)-1),0).r; }
void vertex(){
	vec2 b=MODEL_MATRIX[3].xz; vec2 p=b+floor((w_eye.xz-b)/range+0.5)*range; vec2 cell=floor(p*2.0); p+=vec2(hs(cell),hs(cell+5.0))*0.9-0.45;
	vec2 f=p/4.0+dim*0.5; ivec2 q=ivec2(floor(f)); vec2 r=fract(f); float a=H(q),bb=H(q+ivec2(1,0)),c=H(q+ivec2(0,1)),d=H(q+ivec2(1,1));
	float y=r.x+r.y<1.0?a+r.x*(bb-a)+r.y*(c-a):d+(1.0-r.x)*(c-d)+(1.0-r.y)*(bb-d);
	vec4 g=texelFetch(gmap,ivec2(floor(f+0.5)),0)*255.0; float dist=distance(p,w_eye.xz); float k=hs(cell+17.0);
	float s=(0.55+0.6*hs(cell+3.0))*smoothstep(range*0.5,range*0.36,dist); float sl=length(vec2(bb-a,c-a))/4.0; if(g.a<1.0||k*255.0>g.a||sl>0.55||y<0.7) s=0.0;
	float ly=floor(g.r+0.5); tint=ly==0.0?vec3(0.60,0.74,0.32):ly==1.0?vec3(0.34,0.47,0.22):ly==10.0?vec3(0.92,0.80,0.36):ly==13.0?vec3(0.62,0.64,0.36):ly==11.0?vec3(0.52,0.42,0.32):ly==4.0?vec3(0.80,0.84,0.86):(ly==5.0||ly==6.0||ly==7.0||ly==15.0)?vec3(0.36,0.29,0.24):vec3(0.42,0.46,0.25);
	tint*=0.8+0.4*hs(cell+29.0); lay=hs(cell+41.0)>(ly==0.0||ly==13.0?0.955:1.1)?47.0:46.0; if(lay==47.0) tint=vec3(1.0);
	float an=hs(cell+11.0)*6.283; vec3 v=VERTEX*s; v.xz=mat2(vec2(cos(an),sin(an)),vec2(-sin(an),cos(an)))*v.xz; if(ly==1.0||ly==11.0) v.y*=0.7;
	float w=(sin(TIME*1.8+p.x*0.35+p.y*0.22)+0.5*sin(TIME*4.0+p.x*1.3))*0.09*w_wind; vec2 away=p-w_eye.xz; float pd=length(away); v.xz+=(vec2(w,w*0.6)+away/max(pd,0.1)*smoothstep(1.1,0.2,pd)*0.5)*UV.y*0.0+(vec2(w,w*0.6)+away/max(pd,0.1)*smoothstep(1.2,0.2,pd)*0.45)*(1.0-UV.y);
	VERTEX=vec3(p.x-b.x+v.x,y+v.y-0.04-MODEL_MATRIX[3].y,p.y-b.y+v.z); NORMAL=vec3(0,1,0);
}
void fragment(){ vec4 t=texture(tex,vec3(UV,lay)); if(t.a<0.35) discard; vec3 c=t.rgb*tint*tint; if(lay==46.0) c*=w_season*1.25; c*=mix(0.55,1.1,1.0-UV.y); ALBEDO=mix(c,vec3(0.85,0.9,0.95),w_snow*0.6); ROUGHNESS=1.0; SPECULAR=0.0; BACKLIGHT=c*0.4; NORMAL=normalize((VIEW_MATRIX*vec4(0,1,0,0)).xyz); }

void light(){ // smooth by daylight, or in three clear steps when the ink is on
	float nl0=clamp(dot(NORMAL,LIGHT),0.0,1.0); float st=smoothstep(0.02,0.07,nl0)*0.34+smoothstep(0.30,0.35,nl0)*0.30+smoothstep(0.66,0.71,nl0)*0.36; float a=ATTENUATION; float nl=mix(nl0,st,w_ink*0.0);
	DIFFUSE_LIGHT+=(vec3(nl)+vec3(clamp(-dot(NORMAL,LIGHT),0.0,1.0))*0.55)*a*LIGHT_COLOR/PI;
}
