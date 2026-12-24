shader_type spatial;
// Sea, lakes and rivers. Rivers carry their own current: UV.x = metres from the middle, UV.y = metres downstream, UV2 = (steepness, 0 middle .. 1 bank).
render_mode cull_disabled, shadows_disabled, ambient_light_disabled;
uniform sampler2D depth_t : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D screen_t : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D htex : filter_linear, repeat_disable;
uniform vec3 deep : source_color = vec3(0.03,0.12,0.16);
uniform vec3 shallow : source_color = vec3(0.12,0.34,0.34);
uniform vec3 sky_col : source_color = vec3(0.5,0.6,0.7); uniform vec3 top : source_color; uniform vec3 hor : source_color; uniform vec3 sun_c : source_color; uniform vec3 sun_d; uniform float cover; uniform vec4 rings[8];
uniform float flow = 0.0;
uniform float mirror = 1.0;
global uniform float w_wet; global uniform float w_wind; global uniform vec4 w_cloud; uniform sampler2D noi : filter_linear_mipmap, repeat_enable;
vec3 skyat(vec3 d){ d.y=max(d.y,0.03); vec3 c=mix(hor,top,1.0-exp(-d.y*4.2)); float s=max(dot(d,sun_d),0.0); c+=sun_c*(pow(s,6.0)*0.2+pow(s,60.0)*0.5)*(1.0-cover*0.8); vec2 q=d.xz/d.y*0.40+w_cloud.xy; float n=textureLod(noi,q,2.5).r; return mix(c,mix(hor,top,0.35)*0.75+sun_c*0.22,smoothstep(0.70-cover*0.40,0.95-cover*0.35,n)*0.7*smoothstep(0.03,0.2,d.y)); }
varying vec3 wp; varying float crest; varying float bed; varying float amp;
float hs(vec2 p){ uvec2 q=uvec2(ivec2(p))*uvec2(1597334673u,3812015801u); uint n=(q.x^q.y)*1597334673u; return float(n>>8u)/16777215.0; }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*f*(f*(f*6.0-15.0)+10.0); return mix(mix(hs(i),hs(i+vec2(1,0)),f.x),mix(hs(i+vec2(0,1)),hs(i+vec2(1,1)),f.x),f.y); }
const mat2 R1=mat2(vec2(0.8,0.6),vec2(-0.6,0.8)); const mat2 R2=mat2(vec2(0.28,0.96),vec2(-0.96,0.28));
float ripple(vec2 p, float t){ vec2 a=R1*p, b=R2*p, c=R1*b; return 0.9*vn(a*0.42+vec2(t*0.30,t*0.22))+0.55*vn(b*0.95-vec2(t*0.45,-t*0.31))+0.33*vn(p*2.1+vec2(-t*0.7,t*0.6))+0.2*vn(c*4.3+vec2(t*1.1,-t*0.9))+0.1*vn(a*9.1+vec2(-t*1.6,t*1.2)); }
float stream(vec2 p){ return 0.9*vn(p*vec2(0.9,0.35))+0.6*vn(p*vec2(2.1,0.8)+7.0)+0.33*vn(p*vec2(4.6,2.0)+3.0)+0.16*vn(p*vec2(9.0,5.0)); }
// two copies of the pattern slide downstream and take turns, so fast and slow water meet without tearing
float run(vec2 p, float sp){ float T=2.4; float a=fract(TIME/T), b=fract(TIME/T+0.5); float w=abs(a*2.0-1.0); return mix(stream(vec2(p.x,p.y-a*T*sp)),stream(vec2(p.x+13.7,p.y-b*T*sp+5.0)),w); }
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; crest=0.0; bed=0.0; amp=0.0;
	if(flow<0.5){
		bed=wp.y-textureLod(htex,(wp.xz+vec2(8704.0,8448.0))/vec2(17408.0,16896.0),0.0).r;
		float dist=length(wp.xz-CAMERA_POSITION_WORLD.xz);
		float a=clamp(bed/9.0,0.05,1.0)*(0.35+0.5*w_wind)*smoothstep(900.0,150.0,dist);
		float t=TIME; vec2 p=wp.xz;
		float y=0.34*sin(dot(p,vec2(0.11,0.06))+t*0.9)+0.22*sin(dot(p,vec2(-0.07,0.17))+t*1.25)+0.13*sin(dot(p,vec2(0.29,-0.21))+t*1.9)+0.07*sin(dot(p,vec2(-0.41,-0.35))+t*2.6);
		crest=y; amp=a; VERTEX.y+=y*a;
	} else {
		VERTEX.y+=(run(UV,1.0+UV2.x*9.0)-0.95)*(0.05+0.30*clamp(UV2.x*1.6,0.0,1.0))*(1.0-UV2.y*UV2.y);
	}
}
float dep(vec2 s, mat4 ip){ float z=textureLod(depth_t,s,0.0).r; vec4 u=ip*vec4(s*2.0-1.0,z,1.0); return z<=0.00001?-1e5:u.z/u.w; }
void fragment(){
	float dist=length(VERTEX); float far=1.0/(1.0+dist*0.010); vec3 N; float white=0.0; float steep=0.0;
	if(flow>0.5){
		steep=UV2.x; float sp=1.1+steep*9.0; float e=0.16; vec2 p=UV;
		float a=run(p,sp); float am=(0.42+1.1*clamp(steep*1.5,0.0,1.0))*far;
		vec2 g=vec2(run(p+vec2(e,0.0),sp)-a,run(p+vec2(0.0,e),sp)-a)/e;
		vec3 gn=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz); if(gn.y<0.0) gn=-gn;
		vec3 tx=normalize(dFdx(wp)*dFdy(UV.y)-dFdy(wp)*dFdx(UV.y)+1e-6); vec3 ty=normalize(cross(tx,gn));
		N=normalize(gn-(tx*g.x+ty*g.y)*am*0.5);
		float lines=run(p*vec2(2.6,0.55),sp*0.55);
		white=smoothstep(1.16,1.6,lines+steep*0.95+0.18*UV2.y*step(0.05,steep))*clamp(0.25+steep*2.6,0.0,1.0);
		white=max(white,smoothstep(0.75,1.25,steep)*(0.62+0.38*smoothstep(0.7,1.2,run(p*vec2(3.5,0.5),sp*0.6))));
	} else {
		float t=TIME; float e=0.04+dist*0.0012; vec2 p=wp.xz; float a=ripple(p,t); vec2 g=vec2(ripple(p+vec2(e,0.0),t)-a,ripple(p+vec2(0.0,e),t)-a)/e;
		float am=(0.16+0.20*w_wind)*far; vec2 sw=0.34*cos(dot(p,vec2(0.11,0.06))+t*0.9)*vec2(0.11,0.06)+0.22*cos(dot(p,vec2(-0.07,0.17))+t*1.25)*vec2(-0.07,0.17)+0.13*cos(dot(p,vec2(0.29,-0.21))+t*1.9)*vec2(0.29,-0.21)+0.07*cos(dot(p,vec2(-0.41,-0.35))+t*2.6)*vec2(-0.41,-0.35); vec3 gn=normalize(vec3(-sw.x*amp,1.0,-sw.y*amp));
		N=normalize(gn-vec3(g.x,0.0,g.y)*am);
		white=smoothstep(0.42,0.72,crest+a*0.16-0.12)*smoothstep(1.4,2.6,w_wind)*smoothstep(2.0,8.0,bed)*vn(p*2.0+t);
	}
	// rings around whatever wades, falls or splashes here
	if(dist<60.0) for(int i=0;i<8;i++){ if(rings[i].w<=0.0) continue; vec2 o=wp.xz-rings[i].xy; float r=length(o), ag=rings[i].z; float fr0=r-ag*1.7; float am=rings[i].w*exp(-ag*1.1)*smoothstep(0.9,0.0,abs(fr0))*smoothstep(0.0,0.25,r); N=normalize(N+vec3(o.x,0.0,o.y)/max(r,0.05)*sin(fr0*11.0)*am*0.55); white=max(white,am*0.35*smoothstep(0.6,1.0,sin(fr0*11.0))*vn(wp.xz*9.0)); }
	// rain rings
	if(w_wet>0.4&&dist<45.0){ vec2 c=floor(wp.xz*2.2); vec2 o=vec2(hs(c),hs(c+9.0)); float ag=fract(TIME*1.3+hs(c+3.0)); float r=length(fract(wp.xz*2.2)-0.25-o*0.5); N=normalize(N+vec3(0.35,0.0,0.35)*sin((r-ag*0.4)*60.0)*smoothstep(0.07,0.0,abs(r-ag*0.4))*(1.0-ag)); }
	vec3 V=normalize((VIEW_MATRIX*vec4(N,0.0)).xyz); bool above=CAMERA_POSITION_WORLD.y>wp.y||(flow>0.5&&dot(NORMAL*sign((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).y+0.0001),VIEW)>0.0); if(!above) V=-V;
	float fr=0.03+0.97*pow(1.0-clamp(dot(V,VIEW),0.12,1.0),5.0);
	float dd=max(0.0,VERTEX.z-dep(SCREEN_UV,INV_PROJECTION_MATRIX));
	vec2 su=SCREEN_UV+V.xy*0.045*clamp(dd*0.35,0.0,1.0)*far; float d2=VERTEX.z-dep(su,INV_PROJECTION_MATRIX); if(d2<0.05){ su=SCREEN_UV; d2=dd; }
	vec3 under=textureLod(screen_t,su,clamp(d2*0.18,0.0,2.0)).rgb;
	// light dancing on the bed
	vec3 bp=wp-normalize((INV_VIEW_MATRIX*vec4(VIEW,0.0)).xyz)*d2; float ca=min(textureLod(noi,bp.xz*0.115+TIME*0.021,0.0).a,textureLod(noi,bp.xz*0.142-TIME*0.018+0.4,0.0).a); ca=pow(clamp(ca*1.25,0.0,1.0),4.0); under*=1.0+ca*1.5*(1.0-cover*0.8)*exp(-d2*0.35)*far*step(0.15,sky_col.b);
	float op=1.0-exp(-d2*(flow>0.5?0.55:0.33)); vec3 body=mix(shallow,deep,1.0-exp(-d2*0.2));
	// what stands on the far bank, mirrored
	vec3 wr=reflect(-(INV_VIEW_MATRIX*vec4(VIEW,0.0)).xyz,normalize(mix(N,vec3(0.0,1.0,0.0),0.35))); vec3 skyc=skyat(wr); vec3 refl=skyc;
	if(mirror>0.5&&above){
		vec3 rd=reflect(-VIEW,normalize(mix(V,normalize((VIEW_MATRIX*vec4(0.0,1.0,0.0,0.0)).xyz),0.55))); vec3 q=VERTEX; float st=0.35+dist*0.03;
		for(int i=0;i<20;i++){ q+=rd*st; st*=1.24; vec4 c=PROJECTION_MATRIX*vec4(q,1.0); if(c.w<=0.0) break; vec2 s=c.xy/c.w*0.5+0.5; if(s.x<0.0||s.x>1.0||s.y<0.0||s.y>1.0) break; float z=dep(s,INV_PROJECTION_MATRIX); if(z>q.z&&z<q.z+st*2.2+1.0){ vec2 ed=smoothstep(vec2(0.0),vec2(0.12),s)*smoothstep(vec2(0.0),vec2(0.12),1.0-s); refl=mix(skyc,textureLod(screen_t,s,1.0).rgb*1.25,ed.x*ed.y*0.85); break; } }
	}
	// foam where water meets land
	float lap=0.5+0.5*sin(TIME*0.8+vn(wp.xz*0.15)*6.0); float edge=smoothstep(0.55+0.35*lap,0.0,dd)*smoothstep(0.35,0.75,vn(wp.xz*3.1+vec2(TIME*0.35,-TIME*0.2))+0.35*vn(wp.xz*8.0)); if(flow>0.5) edge*=0.35+steep;
	white=clamp(max(white,edge*0.8),0.0,1.0);
	ALBEDO=mix(body*0.35,vec3(0.86,0.92,0.94),white);
	EMISSION=(mix(under*mix(vec3(1.0),vec3(0.62,0.9,0.92),clamp(d2*0.4,0.0,1.0)),body*0.55,op)*(1.0-fr)+refl*fr*0.92)*(1.0-white*0.9)+white*sky_col*0.25;
	ROUGHNESS=mix(0.09+0.10*clamp(dist*0.004,0.0,1.0),0.8,white); SPECULAR=0.5; NORMAL=V;
}
