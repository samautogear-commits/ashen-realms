shader_type spatial;
render_mode cull_disabled;
// Stones, twigs and leaves that lie about, scattered around the eye the same way as the grass. want: 0 stones, 1 sticks, 2 ferns and weeds
#include "res://shaders/lit.gdshaderinc"
uniform sampler2DArray tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2DArray nrm : filter_linear_mipmap, repeat_enable;
uniform sampler2D hmap : filter_nearest, repeat_disable; uniform sampler2D gmap : filter_nearest, repeat_disable; uniform vec2 dim = vec2(4352.0,4224.0); uniform float range = 70.0; uniform float cell = 1.4; uniform float want = 0.0;
global uniform vec3 w_eye; global uniform vec3 w_season; global uniform float w_wind;
varying vec3 tint; varying flat float lay; varying vec3 wp; varying vec3 wn;
float hs(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float H(ivec2 q){ return texelFetch(hmap,clamp(q,ivec2(0),ivec2(dim)-1),0).r; }
void vertex(){
	vec2 b=MODEL_MATRIX[3].xz; vec2 p=b+floor((w_eye.xz-b)/range+0.5)*range; vec2 ce=floor(p/cell+0.5)+want*91.0; p+=(vec2(hs(ce),hs(ce+5.0))-0.5)*cell*1.6;
	vec2 f=p/4.0+dim*0.5; ivec2 q=ivec2(floor(f)); vec2 r=fract(f); float a=H(q),bb=H(q+ivec2(1,0)),c=H(q+ivec2(0,1)),d=H(q+ivec2(1,1));
	float y=r.x+r.y<1.0?a+r.x*(bb-a)+r.y*(c-a):d+(1.0-r.x)*(c-d)+(1.0-r.y)*(bb-d); vec4 g=texelFetch(gmap,ivec2(floor(f+0.5)),0)*255.0; float dist=distance(p,w_eye.xz); float ly=floor(g.r+0.5); vec2 sl=vec2(bb-a,c-a)/4.0;
	float n=textureLod(noi,p*0.023+want*0.31,0.0).b, k=hs(ce+17.0); bool grn=ly==0.0||ly==1.0||ly==13.0||ly==10.0; bool built=ly==9.0||ly==14.0||ly==7.0||ly==12.0;
	float want_n=want<0.5?(ly==2.0||ly==3.0||ly==6.0||ly==11.0||ly==15.0?0.75:grn?0.22:ly==4.0||ly==5.0?0.10:0.3):want<1.5?(ly==1.0?0.75:grn?0.12:0.05):(ly==1.0?0.8:ly==0.0||ly==8.0||ly==13.0?0.30:0.0);
	float s=k<want_n*smoothstep(0.25,0.65,n)*(built?0.0:1.0)&&g.a>0.5&&y>0.15&&length(sl)<(want<0.5?1.2:0.5)?1.0:0.0; s*=smoothstep(range*0.5,range*0.40,dist); float z=hs(ce+3.0); s*=want<0.5?0.30+pow(z,6.0)*2.6:0.6+0.8*z;
	float an=hs(ce+11.0)*6.283; mat2 R=mat2(vec2(cos(an),sin(an)),vec2(-sin(an),cos(an))); vec3 v=VERTEX*s; v.xz=R*v.xz; vec3 no=NORMAL; no.xz=R*no.xz; v.y+=dot(sl,v.xz);
	if(want>1.5) v.xz+=vec2(1.0,0.6)*sin(TIME*2.1+p.x+p.y*0.7)*0.03*w_wind*(1.0-UV.y);
	lay=floor(UV2.x+0.5); if(want<0.5) lay=ly==6.0||ly==15.0?15.0:ly==4.0?3.0:lay; tint=pow(COLOR.rgb,vec3(1.75))*(0.75+0.5*hs(ce+29.0)); if(want>1.5) tint*=w_season*0.55;
	wp=vec3(p.x+v.x,y+v.y,p.y+v.z); wn=normalize(no); NORMAL=wn; VERTEX=vec3(p.x-b.x+v.x,y+v.y-MODEL_MATRIX[3].y,p.y-b.y+v.z);
}
void fragment(){ vec4 t=texture(tex,vec3(UV,lay)); if(t.a<0.4) discard; vec4 nr=texture(nrm,vec3(UV,lay)); vec3 W=normalize(wn+vec3(nr.x*2.0-1.0,0.0,nr.y*2.0-1.0)*0.6); if(want>1.5) W=normalize(vec3(W.x*0.3,1.0,W.z*0.3)); vec3 c=t.rgb*tint;
	if(want<1.5){ float mo=smoothstep(0.55,0.75,texture(noi,wp.xz*0.35).b*0.75+W.y*0.22); c=mix(c,vec3(0.055,0.078,0.022),mo*0.7*step(lay,14.0)); }
	float s=w_snow*smoothstep(0.35,0.7,W.y); c=mix(c,vec3(0.60,0.64,0.70),s); c*=1.0-0.35*w_wet; ALBEDO=c; ROUGHNESS=mix(nr.b,nr.b*0.4,w_wet); SPECULAR=0.35; AO=mix(0.6,1.0,nr.a);
	mt=vec4(want>1.5?0.7:0.0,0.0,0.0,0.0); sh=vec4(0.0,1.0,0.0,clouds(wp)); IRRADIANCE=vec4(hemi(W),1.0); NORMAL=normalize((VIEW_MATRIX*vec4(W,0.0)).xyz); }
