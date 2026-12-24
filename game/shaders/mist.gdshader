shader_type fog;
// Air you can see: thin haze everywhere, thick mist that gathers in low ground, among trees and over water, and shafts of light between the clouds.
uniform sampler2D noi : filter_linear_mipmap, repeat_enable; uniform sampler2D hmap : filter_linear, repeat_disable; uniform sampler2D lowmap : filter_linear, repeat_disable;
uniform float haze = 0.004; uniform float mist = 0.03; uniform float inside = 0.0; uniform vec3 tint : source_color = vec3(1.0); uniform vec4 cloud; uniform vec3 sun; uniform float beam = 0.0;
void fog(){
	vec3 p=WORLD_POSITION; vec2 t=vec2(TIME*0.006,TIME*0.0035); float n=textureLod(noi,p.xz*0.0085+t+p.y*0.004,0.0).r*0.65+textureLod(noi,p.xz*0.031-t*1.7+p.y*0.013,0.0).r*0.35;
	float d=haze*(0.55+0.9*n);
	if(inside<0.5){ vec2 u=p.xz/vec2(17408.0,16896.0)+0.5; float h=max(textureLod(hmap,u,0.0).r,0.0); float up=p.y-h; float dip=clamp((textureLod(lowmap,u,0.0).r-h)*0.11+0.30,0.10,1.0); d+=mist*dip*exp(-max(up,0.0)*0.34/(0.5+dip))*smoothstep(0.28,0.72,n)*step(-3.0,up);
		vec2 q=(p.xz+sun.xz/max(sun.y,0.2)*max(700.0-p.y,0.0))*0.00017+cloud.xy; float c=textureLod(noi,q,1.0).r*0.75+textureLod(noi,q*2.7+0.3,1.0).r*0.25; float s=1.0-cloud.w*smoothstep(0.70-cloud.z*0.40,0.86-cloud.z*0.36,c); ALBEDO=tint*mix(1.0,0.35+0.9*s,beam); }
	else ALBEDO=tint;
	DENSITY=d;
}
