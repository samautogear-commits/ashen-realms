shader_type spatial;
render_mode cull_disabled, shadows_disabled, depth_draw_never, blend_premul_alpha, unshaded, fog_disabled;
// Smoke, dust, spray and flame: every puff boils in its own way, is lit from above and melts into whatever it touches. heat: how much of it burns.
uniform sampler2D noi : filter_linear_mipmap, repeat_enable; uniform sampler2D dep : hint_depth_texture, filter_nearest, repeat_disable; global uniform vec3 w_sky; global uniform vec3 w_gnd; uniform float self_lit = 0.0;
uniform vec4 col = vec4(1.0); uniform float heat = 0.0; uniform vec3 hotc = vec3(1.0,0.36,0.08); uniform float still = 0.0;
instance uniform float aged = -1.0;
varying flat float id; varying float age; varying vec3 up;
void vertex(){
	id=INSTANCE_CUSTOM.z*7.0+float(INSTANCE_ID)*0.371; age=aged>=0.0?aged:INSTANCE_CUSTOM.y; if(aged>=0.0) id=fract(dot(floor(MODEL_MATRIX[2].xyz*91.0),vec3(0.37,0.71,0.13)))*7.0; float an=INSTANCE_CUSTOM.x+id; mat4 m=mat4(normalize(INV_VIEW_MATRIX[0]),normalize(INV_VIEW_MATRIX[1]),normalize(INV_VIEW_MATRIX[2]),MODEL_MATRIX[3]); m=m*mat4(vec4(cos(an),sin(an),0,0),vec4(-sin(an),cos(an),0,0),vec4(0,0,1,0),vec4(0,0,0,1)); float s=length(MODEL_MATRIX[0].xyz)*(0.7+age*0.9); VERTEX*=s; MODELVIEW_MATRIX=VIEW_MATRIX*m; up=vec3(sin(an),cos(an),0.0);
}
void fragment(){ vec2 c=UV*2.0-1.0; float r=length(c); vec2 o=vec2(id*0.37,id*0.61); float n=texture(noi,UV*0.42+o+vec2(0.0,TIME*0.03)).r*0.6+texture(noi,UV*1.1+o*1.7-vec2(TIME*0.05,0.0)).b*0.4;
	float a=smoothstep(1.0,0.15,r+(n-0.5)*0.9+age*0.12); a*=a; float z=textureLod(dep,SCREEN_UV,0.0).r; vec4 q=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0,z,1.0); if(z>0.0) a*=smoothstep(0.0,0.6,VERTEX.z-q.z/q.w); a*=smoothstep(0.3,1.2,-VERTEX.z);
	if(still<0.5) a*=smoothstep(0.0,mix(0.14,0.03,heat),age)*smoothstep(1.0,0.55,age);
	vec3 am=w_sky*1.7+w_gnd*0.6; am=mix(vec3(dot(am,vec3(0.3,0.5,0.2))),am,0.3); vec3 li=mix(am,vec3(1.0),self_lit)*(0.78+0.34*dot(vec2(c.x,-c.y),up.xy)+0.35*(n-0.5)); vec3 s=COLOR.rgb*col.rgb*li; float al=clamp(a*COLOR.a*col.a,0.0,1.0);
	float f=clamp((1.05-age*1.35)*(0.35+a*0.8)+(n-0.5)*1.1,0.0,1.0)*heat; vec3 fire=hotc*(f*0.75+f*f*0.9)+(vec3(0.55,0.5,0.42)+hotc*0.5)*pow(f,6.0)*0.9;
	ALBEDO=s*(1.0-f)+fire; ALPHA=al*(1.0-f*0.30); PREMUL_ALPHA_FACTOR=al; }
