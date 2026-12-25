shader_type spatial;
#define ORRUN
#include "res://shaders/lit.gdshaderinc"
uniform vec3 haze=vec3(0.5); uniform float thick=0.00016; uniform float floor_y=0.0;
#include "res://shaders/solid.gdshaderinc"
