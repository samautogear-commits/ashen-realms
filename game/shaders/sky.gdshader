shader_type sky;
uniform vec3 top : source_color; uniform vec3 hor : source_color; uniform vec3 sun_c : source_color; uniform vec3 sun_d; uniform float night; uniform float cover; uniform float drift; uniform float bolt; uniform float ember; uniform float sunk; uniform vec3 murk : source_color;
float hs(vec2 p){ ivec2 q=ivec2(floor(p+0.5)); uint n=uint(q.x)*1597334677u^uint(q.y)*3812015801u; n=(n^(n>>15u))*2246822519u; n^=n>>13u; return float(n&0xffffffu)/16777215.0; }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(hs(i),hs(i+vec2(1,0)),f.x),mix(hs(i+vec2(0,1)),hs(i+vec2(1,1)),f.x),f.y); }
float fb(vec2 p){ return vn(p)*0.5+vn(p*2.03+3.1)*0.25+vn(p*4.1+7.7)*0.15+vn(p*8.3)*0.1; }
void sky(){
	vec3 d=EYEDIR; float y=max(d.y,0.0); float low=smoothstep(0.34,0.02,abs(sun_d.y)); float az=dot(normalize(d.xz+1e-4),normalize(sun_d.xz+1e-4))*0.5+0.5; vec3 hz=mix(hor,mix(top*1.35,hor,0.22+0.78*az*az),low); vec3 c=mix(hz,top,pow(y,0.38)); float s=max(dot(d,sun_d),0.0);
	c+=sun_c*(pow(s,6.0)*0.22+pow(s,60.0)*0.35)*(1.0-cover*0.8);
	if(!AT_CUBEMAP_PASS&&d.y>-0.02){
		vec3 a=abs(d); vec2 q=floor(vec2(atan(d.x,d.z)*180.0,d.y*190.0)); float st=hs(q); if(night>0.05&&st>0.9965) c+=vec3(0.8,0.85,1.0)*night*(0.4+0.6*hs(q+3.0))*(1.0-cover)*smoothstep(0.0,0.2,d.y);
		if(s>0.9994) c+=sun_c*5.0*(1.0-cover*0.9);
		vec3 md=-sun_d; float m=dot(d,md); if(m>0.9985&&night>0.02){ vec3 r=normalize(cross(md,vec3(0,0,1))); vec3 u=cross(r,md); vec2 mp=floor(vec2(dot(d,r),dot(d,u))*700.0); c+=vec3(0.75,0.8,0.95)*(0.6+0.5*vn(mp*0.22))*night*(1.0-cover*0.85); } else c+=vec3(0.10,0.13,0.2)*pow(max(m,0.0),40.0)*night;
	}
	if(d.y>0.015){ vec2 p=d.xz/(d.y+0.12)*1.6; float n=fb(p+vec2(drift,drift*0.3)); float cl=smoothstep(0.62-cover*0.42,0.80-cover*0.35,n); float li=clamp((n-fb(p+vec2(drift,drift*0.3)+sun_d.xz*0.25))*2.5+0.6,0.0,1.2);
		vec3 cc=mix(mix(hor,top,0.35)*0.62,mix(vec3(1.0),sun_c,0.5)*(1.0-night*0.93)+vec3(0.02,0.025,0.04),li*(1.0-cover*0.55)); cc+=vec3(0.5,0.16,0.04)*ember*(1.0-li)*0.7; cc+=vec3(0.7,0.75,1.0)*bolt*n; c=mix(c,cc,cl*smoothstep(0.015,0.16,d.y)*0.92); }
	COLOR=c+vec3(0.35,0.4,0.6)*bolt*0.4;
	if(!AT_CUBEMAP_PASS) COLOR=mix(COLOR,murk,sunk);
}
