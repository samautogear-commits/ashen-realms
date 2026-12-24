shader_type spatial;
// Ink: black lines where one thing ends in front of another and where a surface turns a corner, like a drawn comic.
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D dep : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D nr : hint_normal_roughness_texture, filter_nearest, repeat_disable;
uniform float width = 1.0;
void vertex(){ POSITION=vec4(VERTEX.xy,1.0,1.0); }
float D(vec2 u, mat4 ip){ float z=textureLod(dep,u,0.0).r; if(z<=0.000001) return 9000.0; vec4 v=ip*vec4(u*2.0-1.0,z,1.0); return -v.z/v.w; }
void fragment(){
	vec2 u=SCREEN_UV; float d=D(u,INV_PROJECTION_MATRIX); vec4 n0=texture(nr,u); vec3 n=normalize(n0.xyz*2.0-1.0);
	float near=1.0-smoothstep(4.0,90.0,d); vec2 p=width*mix(0.9,2.1,near*near)*vec2(VIEWPORT_SIZE.y/900.0)/VIEWPORT_SIZE;
	float de=0.0, ne=0.0, wild=step(0.985,n0.a); float close=d;
	vec2 o[4]=vec2[](vec2(1.0,0.0),vec2(0.0,1.0),vec2(0.707,0.707),vec2(0.707,-0.707));
	for(int i=0;i<4;i++){
		float a=D(u+o[i]*p,INV_PROJECTION_MATRIX), b=D(u-o[i]*p,INV_PROJECTION_MATRIX); close=min(close,min(a,b));
		de=max(de,max(2.0*d-a-b,0.0)/min(d,min(a,b)));  // only on the side that lies behind: small things keep their own colours
		vec4 x=texture(nr,u+o[i]*p), y=texture(nr,u-o[i]*p); wild=max(wild,max(step(0.985,x.a),step(0.985,y.a)));
		ne=max(ne,1.0-dot(normalize(x.xyz*2.0-1.0),normalize(y.xyz*2.0-1.0)));
	}
	float t=mix(0.045,0.35,wild); float e=smoothstep(t,t*2.2,de)*(1.0-smoothstep(250.0,900.0,close)*0.75);
	e=max(e,smoothstep(0.62,0.95,ne)*(1.0-wild)*(1.0-smoothstep(18.0,70.0,d))*0.85);
	ALBEDO=vec3(0.012,0.009,0.014); ALPHA=e*mix(0.94,0.45,wild);
}
