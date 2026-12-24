shader_type spatial;
// The land. Four kinds of ground meet at every corner; the higher stones and tufts of one push through the other. Cliffs are painted from three sides.
#include "res://shaders/lit.gdshaderinc"
uniform sampler2DArray tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D hmap : filter_linear, repeat_disable; uniform sampler2D gmap : filter_nearest, repeat_disable;
uniform vec2 dim = vec2(4352.0,4224.0);
global uniform vec3 w_season;
varying vec3 wp;
float vn(vec2 p){ return textureLod(noi,p/16.0,0.0).b; } // soft bumps about one unit wide
float fb(vec2 p, float l){ return textureLod(noi,p,l).r; }
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX.x,0.0,VERTEX.z,1.0)).xyz; ivec2 q=clamp(ivec2(floor(wp.xz/4.0+dim*0.5+0.5)),ivec2(0),ivec2(dim)-1);
	wp.y=texelFetch(hmap,q,0).r+VERTEX.y; VERTEX.y=wp.y-MODEL_MATRIX[3].y; NORMAL=vec3(0,1,0);
}
vec3 season(vec3 c, float l){ return (l==0.0||l==1.0||l==10.0||l==13.0)?c*w_season:c; }
void fragment(){
	vec2 uvh=(wp.xz/4.0+dim*0.5+0.5)/dim; vec2 e=1.0/dim; float dist=length(VERTEX);
	float hx=texture(hmap,uvh-vec2(e.x,0)).r-texture(hmap,uvh+vec2(e.x,0)).r, hz=texture(hmap,uvh-vec2(0,e.y)).r-texture(hmap,uvh+vec2(0,e.y)).r;
	vec3 G=normalize(vec3(hx,8.0,hz)); float slope=1.0-G.y; float far=smoothstep(14.0,90.0,dist);
	vec2 p=wp.xz; float wob=texture(noi,p*0.045).b; float cl=smoothstep(0.13,0.25,slope+(wob-0.5)*0.11);
	vec2 dx=dFdx(p), dy=dFdy(p); vec3 eye=(INV_VIEW_MATRIX*vec4(VIEW,0.0)).xyz;
	// which grounds meet here
	vec2 jit=(vec2(texture(noi,p*0.11).b,texture(noi,p*0.11+0.5).b)-0.5)*0.95+(vec2(texture(noi,p*0.42+0.2).b,texture(noi,p*0.42+0.7).b)-0.5)*0.35;
	vec2 gp=p/4.0+dim*0.5+jit; ivec2 g0=ivec2(floor(gp)); vec2 f=fract(gp); f=smoothstep(vec2(0.12),vec2(0.88),f); vec4 w4=vec4((1.0-f.x)*(1.0-f.y),f.x*(1.0-f.y),(1.0-f.x)*f.y,f.x*f.y);
	vec4 A=texelFetch(gmap,clamp(g0,ivec2(0),ivec2(dim)-1),0)*255.0, B0=texelFetch(gmap,clamp(g0+ivec2(1,0),ivec2(0),ivec2(dim)-1),0)*255.0, C0=texelFetch(gmap,clamp(g0+ivec2(0,1),ivec2(0),ivec2(dim)-1),0)*255.0, D0=texelFetch(gmap,clamp(g0+ivec2(1,1),ivec2(0),ivec2(dim)-1),0)*255.0;
	vec4 La=floor(vec4(A.r,B0.r,C0.r,D0.r)+0.5); float rock=floor((w4.x>=max(w4.y,max(w4.z,w4.w))?A.g:w4.y>=max(w4.z,w4.w)?B0.g:w4.z>w4.w?C0.g:D0.g)+0.5);
	if(La.y==La.x){ w4.x+=w4.y; w4.y=0.0; } if(La.z==La.x){ w4.x+=w4.z; w4.z=0.0; } else if(La.z==La.y&&w4.y>0.0){ w4.y+=w4.z; w4.z=0.0; }
	if(La.w==La.x){ w4.x+=w4.w; w4.w=0.0; } else if(La.w==La.y&&w4.y>0.0){ w4.y+=w4.w; w4.w=0.0; } else if(La.w==La.z&&w4.z>0.0){ w4.z+=w4.w; w4.w=0.0; }
	float main_l=La.x, mw=w4.x; if(w4.y>mw){ mw=w4.y; main_l=La.y; } if(w4.z>mw){ mw=w4.z; main_l=La.z; } if(w4.w>mw){ mw=w4.w; main_l=La.w; }
	vec2 uv=p*0.4; vec2 ux=dx*0.4, uy=dy*0.4;
	if(w_det>0.5&&dist<22.0&&cl<0.9&&eye.y>0.08){ // the eye looks past the near stones to the ones behind
		vec2 go=eye.xz/max(eye.y,0.3)*0.075*0.4*(1.0-smoothstep(12.0,22.0,dist)); float k=0.0, ph=1.0, h=1.0; vec2 q=uv;
		for(int i=0;i<8;i++){ h=1.0-textureLod(nrm,vec3(q,main_l),1.0).a; if(k>=h) break; ph=h; q-=go*0.125; k+=0.125; }
		float o=clamp((k-h)/max((k-h)+(ph-k+0.125),0.001),0.0,1.0); uv=mix(q,q+go*0.125,o); }
	vec3 c=vec3(0.0), n=vec3(0.0); float ro=0.0, hh=0.0, sum=0.0, lava=0.0, ice=0.0;
	float top=0.0; vec3 cc[4]; vec4 nn[4]; vec4 bw=vec4(0.0); mat2 rot=mat2(vec2(0.819,0.574),vec2(-0.574,0.819)); float mixn=smoothstep(0.42,0.62,fb(p*0.021,0.0));
	if(cl<0.995) for(int i=0;i<4;i++){ float wi=w4[i]; if(wi<0.02) continue; float l=La[i];
		vec3 a=textureGrad(tex,vec3(uv,l),ux,uy).rgb; vec4 nr=textureGrad(nrm,vec3(uv,l),ux,uy);
		if(far<0.98){ // the same ground again, turned and larger, so that no pattern repeats
			vec2 v=rot*uv*0.71+0.37; vec2 vx=rot*ux*0.71, vy=rot*uy*0.71; float m=l==14.0?0.0:mixn*0.9*(1.0-far); if(m>0.03){ vec4 n2=textureGrad(nrm,vec3(v,l),vx,vy); n2.xy=(n2.xy*2.0-1.0)*rot*0.5+0.5; a=mix(a,textureGrad(tex,vec3(v,l),vx,vy).rgb,m); nr=mix(nr,n2,m); } }
		if(far>0.02) a=mix(a,textureGrad(tex,vec3(uv*0.11,l),ux*0.11,uy*0.11).rgb*0.45+textureLod(tex,vec3(uv,l),7.0).rgb*0.55,far*0.72);
		cc[i]=season(a,l); nn[i]=nr; bw[i]=wi+nr.a*0.42*smoothstep(0.0,0.3,wi); top=max(top,bw[i]); }
	if(cl<0.995) for(int i=0;i<4;i++){ if(w4[i]<0.02) continue; float b=max(bw[i]-top+0.16,0.0); sum+=b; c+=cc[i]*b; n.xy+=(nn[i].xy*2.0-1.0)*b; ro+=nn[i].b*b; hh+=nn[i].a*b; if(La[i]==7.0) lava+=b; if(La[i]==12.0) ice+=b; }
	if(sum>0.0){ c/=sum; n/=sum; ro/=sum; hh/=sum; lava/=sum; ice/=sum; }
	vec3 N=normalize(G+vec3(n.x,0.0,n.y)*0.95*(1.0-far*0.75));
	// large soft hills and hollows of the colour, dry and lush places
	float big=fb(p*0.0009,0.0), mid=fb(p*0.0071+0.3,0.0); c*=0.70+0.42*big+0.26*mid; c=mix(c,c*vec3(1.13,1.03,0.80),smoothstep(0.45,0.7,mid)*0.6);
	if(cl>0.005){
		vec3 tw=pow(abs(G),vec3(3.0))+1e-4; tw.y*=0.5; tw/=tw.x+tw.y+tw.z; float s=0.19; vec3 q=wp*s; q.y+=(fb(p*0.004,0.0)-0.5)*1.6; vec3 qx=dFdx(wp)*s, qy=dFdy(wp)*s; float l=rock;
		vec3 a=textureGrad(tex,vec3(q.zy*vec2(1.0,-1.0),l),qx.zy,qy.zy).rgb*tw.x+textureGrad(tex,vec3(q.xy*vec2(1.0,-1.0),l),qx.xy,qy.xy).rgb*tw.z; if(tw.y>0.02) a+=textureGrad(tex,vec3(q.xz,l),qx.xz,qy.xz).rgb*tw.y; else a/=1.0-tw.y;
		vec4 n1=textureGrad(nrm,vec3(q.zy*vec2(1.0,-1.0),l),qx.zy,qy.zy), n3=textureGrad(nrm,vec3(q.xy*vec2(1.0,-1.0),l),qx.xy,qy.xy); vec2 a1=n1.xy*2.0-1.0, a3=n3.xy*2.0-1.0;
		if(far>0.02) a=mix(a,textureGrad(tex,vec3((tw.x>tw.z?q.zy:q.xy)*0.17,l),qx.xy*0.17,qy.xy*0.17).rgb,far*0.55);
		vec3 rn=vec3(a3.x*tw.z,-a1.y*tw.x-a3.y*tw.z,a1.x*tw.x);
		// great cracks and ledges that can be seen from the next valley
		float s1=0.011, s2=0.043; vec2 along=vec2(abs(G.x)>abs(G.z)?wp.z:wp.x,wp.y*1.15); float r0=texture(noi,along*s1).a, r1=texture(noi,along*s1+vec2(0.012,0.0)).a, r2=texture(noi,along*s1+vec2(0.0,0.012)).a; float t0=texture(noi,along*s2+0.4).a, t1=texture(noi,along*s2+vec2(0.412,0.4)).a, t2=texture(noi,along*s2+vec2(0.4,0.412)).a;
		vec2 gr=vec2(r1-r0,r2-r0)*4.2+vec2(t1-t0,t2-t0)*2.6; vec3 al=abs(G.x)>abs(G.z)?vec3(0,0,1):vec3(1,0,0); rn-=al*gr.x+vec3(0,1,0)*gr.y;
		vec3 Nc=normalize(G+rn*mix(1.1,0.8,far));
		float band=fb(vec2(wp.y*0.013+fb(p*0.0016,0.0)*0.5,0.37),0.0); a*=mix(vec3(0.70,0.68,0.71),vec3(1.24,1.16,1.03),smoothstep(0.25,0.75,band)); a*=0.72+0.42*smoothstep(0.1,0.8,r0*0.6+t0*0.4); a*=0.82+0.36*texture(noi,vec2(along.x*0.03,wp.y*0.0035)).b;
		if(rock==3.0&&main_l!=6.0&&main_l!=4.0&&main_l!=11.0){ float mo=smoothstep(0.50,0.68,texture(noi,p*0.013+wp.y*0.01).r+(n1.a-0.5)*0.12)*smoothstep(0.6,0.28,1.0-Nc.y); a=mix(a,vec3(0.062,0.085,0.026)*(0.6+1.0*texture(noi,p*0.4).b)*w_season,mo*0.8); }
		float ha=n1.a*tw.x+n3.a*tw.z; float m=clamp(cl*1.0+(ha-hh)*0.55*(1.0-abs(cl*2.0-1.0)),0.0,1.0); m=smoothstep(0.32,0.68,m); c=mix(c,a,m); N=normalize(mix(N,Nc,m)); ro=mix(ro,n1.b,m); hh=mix(hh,ha,m); lava*=1.0-m; ice*=1.0-m; }
	float glow=lava*smoothstep(0.25,0.6,c.r)*(0.8+0.35*sin(TIME*0.7+vn(p*0.3)*9.0));
	// snow lies where it can lie: on what looks up, first between the stones, last on the steep
	float snow=0.0; if(w_snow>0.004){ float lay=N.y-0.80+(fb(p*0.05,0.0)-0.5)*0.35-(hh-0.5)*0.10+w_snow*0.52-0.30; snow=smoothstep(0.0,0.14,lay)*smoothstep(0.0,0.25,w_snow)*(1.0-lava); vec4 sn=texture(nrm,vec3(uv,4.0)); c=mix(c,texture(tex,vec3(uv,4.0)).rgb*0.70,snow); N=normalize(mix(N,normalize(G+vec3(sn.x*2.0-1.0,0.0,sn.y*2.0-1.0)*0.5),snow)); ro=mix(ro,sn.b,snow); }
	// rain: dark and shining, with puddles in the hollows; the beach stays wet where the waves were
	float shore=smoothstep(0.9,0.1,wp.y)*(1.0-cl); float wt=max(w_wet*(1.0-snow),shore*0.8); float pud=w_wet*(1.0-snow)*smoothstep(0.985,0.998,G.y)*smoothstep(0.50,0.60,fb(p*0.024+0.1,0.0)*0.8+fb(p*0.11,0.0)*0.2+(0.5-hh)*0.16)*(1.0-smoothstep(60.0,140.0,dist));
	c*=1.0-0.42*wt; ro=mix(ro,ro*0.45,wt); if(pud>0.0){ c=mix(c,c*0.45,pud); float ri=0.0; if(dist<25.0){ vec2 cq=floor(p*2.6); vec4 rn=texelFetch(noi,ivec2(cq)&ivec2(255),0); float ag=fract(TIME*1.5+rn.g*7.0+rn.a*3.0); float r=length(fract(p*2.6)-0.3-rn.rb*0.4); ri=sin((r-ag*0.4)*55.0)*smoothstep(0.08,0.0,abs(r-ag*0.4))*(1.0-ag); } N=normalize(mix(N,vec3(ri*0.25,1.0,ri*0.2),pud)); ro=mix(ro,0.05,pud); }
	if(wp.y<0.4) c*=mix(1.0,0.5,smoothstep(0.4,-0.6,wp.y));
	float ao=mix(0.55+0.45*smoothstep(0.0,0.45,hh),1.0,max(far,snow)); 
	ALBEDO=c; EMISSION=c*vec3(1.0,0.55,0.35)*glow*2.2; ROUGHNESS=clamp(mix(ro,0.14,ice),0.04,1.0); SPECULAR=mix(0.35,0.5,max(max(wt,ice),pud)); AO=ao; AO_LIGHT_AFFECT=0.35;
	mt=vec4(0.0); sh=vec4(0.0,1.0,0.0,clouds(wp)); IRRADIANCE=vec4(hemi(N),1.0);
	NORMAL=normalize((VIEW_MATRIX*vec4(N,0.0)).xyz);
}
