shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
// Light without a body: glows, rings, shock waves, circles of runes, the trail of a blade.
uniform vec4 tint : source_color = vec4(1.0); uniform int shape = 0; uniform float prog = 0.0; uniform float seed = 0.0; uniform sampler2D noi : filter_linear_mipmap, repeat_enable; uniform sampler2D dep : hint_depth_texture, filter_nearest, repeat_disable;
float seg(vec2 p, vec2 a, vec2 b){ vec2 q=p-a, r=b-a; return length(q-r*clamp(dot(q,r)/dot(r,r),0.0,1.0)); }
float hs(float n){ return fract(sin(n*127.1+seed*3.7)*43758.5453); }
float rune(vec2 p, float k){ float d=9.0; vec2 g[6]=vec2[](vec2(-0.5,-1.0),vec2(0.5,-1.0),vec2(-0.5,0.0),vec2(0.5,0.0),vec2(-0.5,1.0),vec2(0.5,1.0)); d=min(d,seg(p,vec2(-0.5+floor(hs(k)*2.0),-1.0),vec2(-0.5+floor(hs(k)*2.0),1.0))); for(int i=0;i<3;i++){ int a=int(hs(k+float(i)*3.1)*5.99), b=int(hs(k+float(i)*5.3+1.0)*5.99); if(a!=b) d=min(d,seg(p,g[a],g[b])); } return smoothstep(0.22,0.06,d); }
void fragment(){ vec2 c=UV*2.0-1.0; float r=length(c), an=atan(c.y,c.x); float a=0.0; vec3 col=tint.rgb;
	if(shape==0){ a=pow(max(1.0-r,0.0),2.0)*1.6; a*=0.8+0.4*texture(noi,UV*0.6+vec2(0.0,-TIME*0.2)).r; }
	else if(shape==1){ float n=texture(noi,vec2(an*0.6366,r*0.5-TIME*0.25)).b; float w=0.05+0.05*n; a=smoothstep(w,0.0,abs(r-0.90))*(0.7+0.8*n)+exp(-abs(r-0.90)*14.0)*0.35; a+=step(r,0.9)*pow(r,5.0)*0.35*(0.5+n);
		float k=floor((an+3.14159)/6.2831853*18.0); float ka=((an+3.14159)/6.2831853*18.0-k-0.5)*2.0; a+=rune(vec2(ka*1.25,(r-0.74)/0.075),k)*0.85*step(abs(ka),0.9); a+=smoothstep(0.012,0.0,abs(r-0.63))*0.7+smoothstep(0.010,0.0,abs(r-0.845))*0.5; float tr=1.0; for(int i=0;i<3;i++){ float q=float(i)*2.0944+TIME*0.25; vec2 m=vec2(cos(q),sin(q)); tr=min(tr,abs(dot(c,m)-0.315)+step(0.63,r)*9.0); } a+=smoothstep(0.012,0.0,tr)*0.5; a*=step(r,1.0); }
	else if(shape==2){ a=pow(UV.x,1.6)*smoothstep(0.0,0.35,UV.y)*smoothstep(1.0,0.75,UV.y); a*=0.55+0.7*texture(noi,vec2(UV.x*0.5-TIME*0.6,UV.y*0.7)).r; a+=pow(UV.x,3.0)*smoothstep(0.14,0.0,abs(UV.y-0.86))*0.9; }
	else if(shape==4){ float n=texture(noi,vec2(an*0.4775,r*0.35-prog*0.6)).r; float w=0.18*(1.0-prog)+0.03; a=smoothstep(w,0.0,abs(r-0.86+n*0.08))*(0.4+n)+exp(-abs(r-0.84)*9.0)*0.22; a*=step(r,1.0); }
	else a=1.0;
	float z=textureLod(dep,SCREEN_UV,0.0).r; vec4 q=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0,z,1.0); float gap=z<=0.0?9.0:VERTEX.z-q.z/q.w; if(shape!=1&&shape!=4) a*=smoothstep(0.0,0.35,gap);
	ALBEDO=mix(col,vec3(1.0),clamp(a-0.9,0.0,0.6))*1.6; ALPHA=clamp(a*tint.a*(1.0-prog),0.0,1.0); }
