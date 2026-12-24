shader_type spatial;
render_mode cull_disabled, shadows_disabled, depth_draw_never, blend_mix, unshaded;
// Smoke, dust and spray: every puff boils in its own way, is lit from above and melts into whatever it touches.
uniform sampler2D noi : filter_linear_mipmap, repeat_enable; uniform sampler2D dep : hint_depth_texture, filter_nearest, repeat_disable; global uniform vec3 w_sky; global uniform vec3 w_gnd; global uniform vec3 w_sun; uniform float self_lit = 0.0;
varying flat float id; varying float age; varying vec3 up;
void vertex(){
	id=INSTANCE_CUSTOM.z*7.0+float(INSTANCE_ID)*0.371; age=INSTANCE_CUSTOM.y; float an=INSTANCE_CUSTOM.x+id; mat4 m=mat4(normalize(INV_VIEW_MATRIX[0]),normalize(INV_VIEW_MATRIX[1]),normalize(INV_VIEW_MATRIX[2]),MODEL_MATRIX[3]); m=m*mat4(vec4(cos(an),sin(an),0,0),vec4(-sin(an),cos(an),0,0),vec4(0,0,1,0),vec4(0,0,0,1)); float s=length(MODEL_MATRIX[0].xyz)*(0.7+age*0.9); VERTEX*=s; MODELVIEW_MATRIX=VIEW_MATRIX*m; up=vec3(sin(an),cos(an),0.0);
}
void fragment(){ vec2 c=UV*2.0-1.0; float r=length(c); vec2 o=vec2(id*0.37,id*0.61); float n=texture(noi,UV*0.42+o+vec2(0.0,TIME*0.03)).r*0.6+texture(noi,UV*1.1+o*1.7-vec2(TIME*0.05,0.0)).b*0.4; float a=smoothstep(1.0,0.15,r+(n-0.5)*0.9); a*=a; float z=textureLod(dep,SCREEN_UV,0.0).r; vec4 q=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0,z,1.0); if(z>0.0) a*=smoothstep(0.0,0.6,VERTEX.z-q.z/q.w); a*=smoothstep(0.3,1.2,-VERTEX.z);
	vec3 li=mix(w_sky*1.25+w_gnd*0.4,vec3(1.0),self_lit)*(0.78+0.34*dot(vec2(c.x,-c.y),up.xy)+0.35*(n-0.5)); ALBEDO=COLOR.rgb*li; ALPHA=clamp(a*COLOR.a,0.0,1.0); }
