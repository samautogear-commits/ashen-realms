shader_type spatial;
render_mode cull_disabled, shadows_disabled, alpha_to_coverage;
// Grass and flowers around the eye. Nothing is stored: every tuft finds its own place, kind and colour from the ground below it.
#include "res://shaders/lit.gdshaderinc"
uniform sampler2DArray tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D hmap : filter_nearest, repeat_disable; uniform sampler2D gmap : filter_nearest, repeat_disable; uniform vec2 dim = vec2(4352.0,4224.0); uniform float range = 96.0; uniform float cell = 0.64; uniform float tall = 1.0; uniform float inner = 0.0;
global uniform vec3 w_eye; global uniform float w_wind; global uniform vec3 w_season;
varying vec3 tint; varying flat float lay; varying vec3 wp; varying vec3 gn; varying float hh;
float hs(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float H(ivec2 q){ return texelFetch(hmap,clamp(q,ivec2(0),ivec2(dim)-1),0).r; }
void vertex(){
	vec2 b=MODEL_MATRIX[3].xz; vec2 p=b+floor((w_eye.xz-b)/range+0.5)*range; vec2 ce=floor(p/cell+0.5); p+=(vec2(hs(ce),hs(ce+5.0))-0.5)*cell*1.8;
	vec2 f=p/4.0+dim*0.5; ivec2 q=ivec2(floor(f)); vec2 r=fract(f); float a=H(q),bb=H(q+ivec2(1,0)),c=H(q+ivec2(0,1)),d=H(q+ivec2(1,1));
	float y=r.x+r.y<1.0?a+r.x*(bb-a)+r.y*(c-a):d+(1.0-r.x)*(c-d)+(1.0-r.y)*(bb-d);
	vec4 g=texelFetch(gmap,ivec2(floor(f+0.5)),0)*255.0; float dist=distance(p,w_eye.xz); float k=hs(ce+17.0); float clump=textureLod(noi,p*0.031,0.0).b*0.6+textureLod(noi,p*0.13,0.0).b*0.4;
	float s=(0.45+0.5*hs(ce+3.0)+0.55*smoothstep(0.35,0.75,clump))*tall*smoothstep(range*0.5,range*0.38,dist)*(inner>0.0?smoothstep(inner*0.75,inner,dist):1.0); vec2 sl2=vec2(bb-a,c-a)/4.0; float sl=length(sl2); if(g.a<1.0||k*255.0>g.a*1.15||sl>0.55||y<0.7||clump<0.22) s=0.0;
	float ly=floor(g.r+0.5); vec3 gc=textureLod(tex,vec3(0.5,0.5,ly),9.0).rgb; bool grn=ly==0.0||ly==1.0||ly==10.0||ly==13.0; tint=grn?gc*vec3(1.02,1.10,0.95):ly==4.0?vec3(0.50,0.52,0.50):(ly==5.0||ly==6.0||ly==7.0||ly==15.0)?vec3(0.16,0.12,0.09):vec3(0.17,0.19,0.07);
	tint*=0.72+0.56*hs(ce+29.0); tint=mix(tint,tint*vec3(1.35,1.10,0.62),smoothstep(0.55,0.95,hs(ce+37.0))*0.7); lay=hs(ce+41.0)>(ly==0.0||ly==13.0?0.965-0.10*smoothstep(0.55,0.75,textureLod(noi,p*0.011,0.0).r):1.1)?47.0:46.0; if(lay==47.0) tint=vec3(1.0);
	float an=hs(ce+11.0)*6.283; vec3 v=VERTEX*s; v.xz=mat2(vec2(cos(an),sin(an)),vec2(-sin(an),cos(an)))*v.xz; if(ly==1.0||ly==11.0) v.y*=0.7; hh=1.0-UV.y;
	// gusts run over the meadow like waves; whoever walks through bends it aside
	float gust=textureLod(noi,p*0.012-vec2(TIME*0.055,TIME*0.03)*(0.6+0.4*w_wind),0.0).r; float w=(0.10+0.42*smoothstep(0.35,0.8,gust))*w_wind+sin(TIME*3.4+p.x*1.3+p.y*0.9)*0.05*w_wind; vec2 away=p-w_eye.xz; float pd=length(away);
	vec2 bend=(vec2(1.0,0.55)*w*0.42+away/max(pd,0.1)*smoothstep(1.2,0.2,pd)*0.5)*hh*hh; v.xz+=bend*max(s,0.01); v.y-=dot(bend,bend)*0.5*s;
	wp=vec3(p.x+v.x,y+v.y,p.y+v.z); gn=normalize(vec3(-sl2.x,1.0,-sl2.y)); VERTEX=vec3(p.x-b.x+v.x,y+v.y-0.04-MODEL_MATRIX[3].y,p.y-b.y+v.z); NORMAL=vec3(0,1,0);
}
void fragment(){ vec4 t=texture(tex,vec3(UV,lay)); if(t.a<0.12) discard; ALPHA=t.a; ALPHA_SCISSOR_THRESHOLD=0.38; ALPHA_ANTIALIASING_EDGE=0.30; ALPHA_TEXTURE_COORDINATE=UV*512.0;
	vec3 c=t.rgb*tint; if(lay==46.0) c*=w_season; c*=mix(0.42,1.28,hh); c=mix(c,vec3(0.82,0.86,0.92),w_snow*(0.35+0.5*hh)); c*=1.0-0.25*w_wet;
	ALBEDO=c*0.82; ROUGHNESS=mix(0.62,0.35,w_wet); SPECULAR=0.22*hh; vec3 N=normalize((VIEW_MATRIX*vec4(gn,0.0)).xyz); NORMAL=N; AO=mix(0.45,1.0,hh); AO_LIGHT_AFFECT=0.5;
	mt=vec4(0.75*hh,0.0,0.0,0.0); sh=vec4(0.0,1.0,0.0,clouds(wp)); IRRADIANCE=vec4(hemi(gn),1.0); }
