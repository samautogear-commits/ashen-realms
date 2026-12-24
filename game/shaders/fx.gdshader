shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform vec4 tint : source_color = vec4(1.0); uniform int shape = 0; uniform float prog = 0.0; global uniform float w_night;
float hs(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
void fragment(){ vec2 u=floor(UV*32.0)/32.0+1.0/64.0; vec2 c=u*2.0-1.0; float r=length(c); float a=0.0;
	if(shape==0) a=smoothstep(1.0,0.0,r)*(0.7+0.3*hs(floor(u*32.0)+floor(TIME*12.0)));
	else if(shape==1) a=(smoothstep(0.12,0.0,abs(r-0.9))+0.18*step(r,0.9)*(0.6+0.4*sin(r*30.0-TIME*8.0)))*step(r,1.0);
	else if(shape==2) a=smoothstep(0.0,0.5,UV.x)*smoothstep(1.0,0.6,abs(UV.y*2.0-1.0));
	else a=1.0;
	ALBEDO=tint.rgb; ALPHA=clamp(a*tint.a*(1.0-prog),0.0,1.0); }
