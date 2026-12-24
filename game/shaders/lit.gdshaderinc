// The light that everything shares: sun and lamps on real materials, light from the sky, light thrown back by the ground, shadows of the clouds.
global uniform float w_ink; global uniform float w_wet; global uniform float w_snow; global uniform float w_night; global uniform float w_det;
global uniform vec3 w_sky; global uniform vec3 w_gnd; global uniform vec3 w_low; global uniform vec3 w_sun; global uniform vec4 w_cloud;
uniform sampler2D noi : filter_linear_mipmap, repeat_enable;
varying vec4 mt; // x light through leaves, y skin, z cloth, w hair
varying vec4 sh; // xyz along the hair, w how much sun gets past clouds and past the relief
vec3 hemi(vec3 n){ vec3 c=mix(w_gnd,w_sky,smoothstep(-0.1,1.05,n.y*0.5+0.5)); float s=clamp(dot(n,w_sun)*0.5+0.5,0.0,1.0); return c+w_low*s*s*s; }
float clouds(vec3 p){ vec2 q=(p.xz+w_sun.xz/max(w_sun.y,0.2)*max(700.0-p.y,0.0))*0.00017+w_cloud.xy; float n=textureLod(noi,q,1.0).r*0.75+textureLod(noi,q*2.7+0.3,1.0).r*0.25; return 1.0-w_cloud.w*smoothstep(0.70-w_cloud.z*0.40,0.86-w_cloud.z*0.36,n); }
void light(){
	vec3 N=NORMAL; float nl0=dot(N,LIGHT), nl=clamp(nl0,0.0,1.0), nv=max(dot(N,VIEW),0.03); float at=ATTENUATION; if(LIGHT_IS_DIRECTIONAL) at*=sh.w;
	float st=smoothstep(0.02,0.07,nl)*0.34+smoothstep(0.30,0.35,nl)*0.30+smoothstep(0.66,0.71,nl)*0.36;
	vec3 wr=vec3(0.46,0.17,0.09)*mt.y+vec3(0.22)*mt.z; vec3 d=clamp((vec3(nl0)+wr)/(1.0+wr),0.0,1.0); d=mix(d,vec3(st),w_ink);
	vec3 back=vec3(clamp(-nl0,0.0,1.0)*0.42+pow(clamp(dot(-LIGHT,VIEW),0.0,1.0),6.0)*0.7)*mt.x;
	DIFFUSE_LIGHT+=(d+back)*at*LIGHT_COLOR/PI;
	vec3 Hh=normalize(LIGHT+VIEW); float nh=clamp(dot(N,Hh),0.0,1.0), vh=clamp(dot(VIEW,Hh),0.0,1.0); float a=max(ROUGHNESS*ROUGHNESS,0.012), a2=a*a; float q=nh*nh*(a2-1.0)+1.0; float D=a2/(PI*q*q);
	float k=a*0.5; float G=0.25/((nl*(1.0-k)+k)*(nv*(1.0-k)+k)); vec3 f0=mix(vec3(0.16*SPECULAR_AMOUNT*SPECULAR_AMOUNT),ALBEDO,METALLIC); vec3 F=f0+(max(vec3(1.0-ROUGHNESS)*0.6,f0)-f0)*pow(1.0-vh,5.0);
	vec3 s=min(D*G*F,vec3(12.0))*nl;
	if(mt.w>0.01){ float th=dot(normalize(sh.xyz),Hh); float p=sqrt(max(1.0-th*th,0.0)); s=mix(s,(ALBEDO*0.55*pow(p,30.0)+vec3(0.035)*pow(p,140.0))*smoothstep(-0.25,0.5,nl0),mt.w); }
	s+=ALBEDO*mt.z*pow(1.0-nv,3.0)*nl*0.22;
	s=mix(s,step(vec3(0.35),s)*0.5*f0/max(f0,vec3(0.04)),w_ink);
	SPECULAR_LIGHT+=s*at*LIGHT_COLOR;
}
