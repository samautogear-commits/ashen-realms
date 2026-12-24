shader_type sky;
render_mode use_half_res_pass;
// The whole sky: blue that pales toward the horizon, a sun and a moon, stars, and clouds with a top, a belly and a lit edge.
uniform sampler2D noi : filter_linear_mipmap, repeat_enable;
uniform vec3 top : source_color; uniform vec3 hor : source_color; uniform vec3 sun_c : source_color; uniform vec3 sun_d; uniform float night; uniform float cover; uniform float drift; uniform float bolt; uniform float ember; uniform float sunk; uniform vec3 murk : source_color; uniform vec2 strike; uniform float steps = 22.0; uniform vec4 cloud;
float hs(vec2 p){ ivec2 q=ivec2(floor(p+0.5)); uint n=uint(q.x)*1597334677u^uint(q.y)*3812015801u; n=(n^(n>>15u))*2246822519u; n^=n>>13u; return float(n&0xffffffu)/16777215.0; }
vec3 base(vec3 d){
	float y=max(d.y,0.0); float low=smoothstep(0.34,0.02,abs(sun_d.y)); float az=dot(normalize(d.xz+1e-4),normalize(sun_d.xz+1e-4))*0.5+0.5;
	vec3 hz=mix(hor,mix(top*1.35,hor,0.22+0.78*az*az),low); vec3 c=mix(hz,top,1.0-exp(-y*4.2)); c=mix(c,top*0.72,smoothstep(0.35,1.0,y)*0.55);
	float s=max(dot(d,sun_d),0.0), clr=1.0-cover*0.8; c+=sun_c*(pow(s,5.0)*0.16+pow(s,40.0)*0.28+pow(s,400.0)*0.7)*clr; c+=vec3(0.95,0.36,0.13)*low*az*az*az*exp(-y*7.0)*0.34*clr*(1.0-night); c+=vec3(0.20,0.12,0.17)*low*(1.0-az)*exp(-abs(y-0.16)*9.0)*0.30*clr*(1.0-night);
	return c; }
float puff(vec3 p, float h, float lod){ // how thick the cloud is here; h: 0 at its belly, 1 at its top
	vec2 q=p.xz*0.00017+cloud.xy; float b=textureLod(noi,q,lod).r*0.75+textureLod(noi,q*2.7+0.3,lod).r*0.25; float th=0.70-cover*0.40; float pr=smoothstep(0.0,0.12,h)*smoothstep(1.0,0.25,h); float d=(b-th)*4.2*(0.55+0.45*pr)-(1.0-pr)*0.55;
	if(d>0.0&&lod<1.5) d-=(1.0-textureLod(noi,p.xz*0.0021+vec2(p.y*0.0017,p.y*0.0011)+cloud.xy*1.6,0.0).g)*0.62*(1.0-clamp(d,0.0,1.0)*0.6)+(textureLod(noi,p.xz*0.0083+p.y*0.006,0.0).b-0.4)*0.22; return clamp(d,0.0,1.0); }
vec4 sheet(vec3 d, float jit){
	const float lo=700.0, hi=1300.0; float t0=lo/d.y, t1=hi/d.y; t1=min(t1,t0+4200.0); float st=(t1-t0)/steps; float t=t0+st*(0.35+0.3*jit); float T=1.0; vec3 L=vec3(0.0); vec3 ld=sun_d.y>-0.05?sun_d:-sun_d; ld=normalize(vec3(ld.x,max(ld.y,0.10),ld.z));
	float m=dot(d,ld); float hg=mix(0.75,0.22+1.35*pow(max(m,0.0),7.0)+3.2*pow(max(m,0.0),60.0),0.75); vec3 day=mix(vec3(1.0),sun_c,0.75)*(1.0-night*0.95)*1.5+vec3(0.10,0.13,0.20)*night; vec3 am=mix(hor,top,0.45)*0.62+vec3(0.012,0.016,0.028)+vec3(0.55,0.15,0.04)*ember*0.5;
	for(int i=0;i<int(steps);i++){ vec3 p=d*t; float h=(p.y-lo)/(hi-lo); float n=puff(p,h,0.0);
		if(n>0.01){ float a=n*st*0.0085; float sd=puff(p+ld*130.0,h+ld.y*130.0/(hi-lo),2.0)*0.9+puff(p+ld*280.0,h+ld.y*280.0/(hi-lo),2.0)*1.3; float li=exp(-sd*1.7)*(1.0-exp(-n*5.0)*0.45); vec3 c=day*li*hg*(1.0-cover*0.62)+am*(0.55+0.6*h)*(1.0-cover*0.22)+vec3(0.8,0.85,1.1)*bolt*(0.3+n); float k=exp(-a); L+=T*(1.0-k)*c; T*=k; if(T<0.03) break; }
		t+=st; }
	return vec4(L,1.0-T); }
void sky(){
	vec3 d=EYEDIR;
	if(AT_CUBEMAP_PASS){ vec3 c=base(d); float k=smoothstep(0.02,0.3,d.y)*cover*0.8; c=mix(c,mix(hor,top,0.4)*0.75+sun_c*0.12*(1.0-night),k); if(d.y<0.0) c=mix(c,hor*vec3(0.30,0.28,0.22),smoothstep(0.0,-0.15,d.y)); COLOR=c+vec3(0.35,0.4,0.6)*bolt*0.4; }
	else if(AT_HALF_RES_PASS){ vec4 r=vec4(0.0); if(d.y>0.02){ float j=fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(0.06711056,0.00583715)))); r=sheet(d,j); r*=smoothstep(0.02,0.13,d.y); } COLOR=r.rgb; ALPHA=r.a; }
	else {
		vec3 c=base(d); float s=max(dot(d,sun_d),0.0); vec4 cl=HALF_RES_COLOR; float cc=clamp(cl.a,0.0,1.0);
		if(d.y>-0.02){
			if(night>0.03){ // stars, and the pale river of the farthest ones
				vec2 a=vec2(atan(d.x,d.z)*150.0*max(sqrt(1.0-d.y*d.y),0.12),asin(clamp(d.y,-1.0,1.0))*150.0); vec2 q=floor(a); float st=hs(q); vec2 o=fract(a)-0.2-0.6*vec2(hs(q+7.0),hs(q+13.0)); float tw=0.75+0.25*sin(TIME*(1.5+3.0*hs(q+5.0))+st*90.0); float w=smoothstep(0.965,1.0,st); c+=mix(vec3(0.75,0.85,1.0),vec3(1.0,0.86,0.68),hs(q+3.0))*w*w*2.6*smoothstep(0.16,0.0,length(o))*tw*night*smoothstep(0.0,0.2,d.y);
				vec3 mw=normalize(vec3(0.5,0.35,0.8)); float ba=dot(d,mw); float band=exp(-ba*ba*26.0); vec2 mq=d.xz/(d.y+0.7); c+=vec3(0.16,0.17,0.26)*band*(0.25+textureLod(noi,mq*0.32,0.0).r*textureLod(noi,mq*0.9,0.0).r*1.9)*night*0.42*smoothstep(0.02,0.3,d.y); }
			c+=sun_c*smoothstep(0.99955,0.99975,s)*14.0*(1.0-cover*0.9)*(1.0-night);
			vec3 md=-sun_d; float m=dot(d,md); if(night>0.02){ c+=vec3(0.30,0.38,0.58)*(pow(max(m,0.0),22.0)*0.12+pow(max(m,0.0),500.0)*0.35)*night; if(m>0.9988){ vec3 r=normalize(cross(md,vec3(0,0,1))); vec3 u=cross(r,md); vec2 mp=vec2(dot(d,r),dot(d,u))/0.047; float rr=length(mp); if(rr<1.0){ float sea=smoothstep(0.42,0.60,textureLod(noi,mp*0.16+0.2,0.0).r), pit=textureLod(noi,mp*0.42+0.1,0.0).g; float ball=sqrt(1.0-rr*rr); c=mix(c,vec3(1.05,1.05,0.98)*(0.95-0.42*sea+0.35*(pit-0.5))*(0.55+0.45*ball)*1.5,night*smoothstep(1.0,0.96,rr)); } } }
			if(bolt>0.03){ vec2 a=vec2(atan(d.x,d.z),d.y); float dx=a.x-strike.x; dx-=6.2831853*floor(dx/6.2831853+0.5); float y=a.y; if(abs(dx)<0.4&&y<0.42){ float o=0.0, w=0.0; for(int k=0;k<3;k++){ float f=float(k); float path=(textureLod(noi,vec2(y*0.55+strike.y+f*0.31,strike.y+f*0.17),0.0).b-0.5)*0.16*(1.0+f*0.8)+(textureLod(noi,vec2(y*2.3+strike.y,0.4+f*0.2),0.0).b-0.5)*0.03+(k==0?0.0:(0.42-y)*(k==1?0.35:-0.28)); float e=abs(dx-path); float cut=k==0?1.0:smoothstep(0.10,0.16,y)*0.55; w+=smoothstep(0.0030,0.0,e)*cut; o+=exp(-e*42.0)*cut*0.22; } c+=vec3(0.72,0.80,1.0)*(w*9.0+o)*bolt*bolt; } } }
		COLOR=c*(1.0-cc)+cl.rgb+vec3(0.35,0.4,0.6)*bolt*0.22; COLOR=mix(COLOR,murk,sunk); }
}
