shader_type spatial;
// one sheet of old paper: torn and singed edges, stains, folds, faint lines and an inked border. It unfolds while open goes from 0 to 1.
render_mode cull_disabled, specular_disabled;
uniform vec2 half_size = vec2(4.0, 3.0);
uniform float open = 1.0;
uniform float seed = 0.0;
uniform float age = 0.0;
uniform float ink = 1.0;
uniform float turn = 0.0; // a leaf being turned over, 0 lies flat, 1 is gone
varying vec2 p;
float h1(vec2 v) { vec3 a = fract(vec3(v.xyx) * 0.1031); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float n2(vec2 v) { vec2 i = floor(v); vec2 f = fract(v); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + 1.0), f.x), f.y); }
float fbm(vec2 v) { float s = 0.0; float a = 0.5; for (int i = 0; i < 4; i++) { s += a * n2(v); v = v * 2.07 + 7.3; a *= 0.5; } return s; }
void vertex() {
	p = VERTEX.xy;
	vec2 e = half_size - abs(p);
	float c = smoothstep(0.55, 0.0, e.x) * smoothstep(0.55, 0.0, e.y);
	VERTEX.z += c * 0.16 + (sin(p.x * 1.7 + seed) + sin(p.y * 2.1 + seed * 2.0)) * 0.006;
	float a = (1.0 - open) * 2.9;
	if (p.y > 0.0) { VERTEX.yz = vec2(cos(a) * p.y - sin(a) * VERTEX.z, sin(a) * p.y + cos(a) * VERTEX.z); NORMAL = vec3(0.0, -sin(a), cos(a)); }
	if (turn > 0.0) {
		float u = (p.x + half_size.x) / (2.0 * half_size.x);
		float b = clamp(turn * 1.5 - (1.0 - u) * 0.5, 0.0, 1.0) * 2.9;
		float r = p.x + half_size.x;
		VERTEX.x = -half_size.x + cos(b) * r; VERTEX.z += sin(b) * r * 0.55;
		NORMAL = normalize(vec3(-sin(b), 0.0, cos(b)));
	}
}
void fragment() {
	vec2 q = p + seed * 13.7;
	vec2 e = half_size - abs(p);
	float d = min(e.x, e.y);
	float torn = d - 0.02 - fbm(q * 2.6) * 0.10 - n2(q * 19.0) * 0.025;
	if (torn < 0.0) discard;
	float big = fbm(q * 0.8); float fine = fbm(q * 7.0); float fib = n2(q * vec2(9.0, 90.0));
	vec3 c = mix(vec3(0.66, 0.53, 0.35), vec3(0.79, 0.69, 0.51), smoothstep(0.20, 0.62, big));
	c *= 0.90 + fine * 0.16 + (fib - 0.5) * 0.05;
	float ring = abs(length(p - vec2(half_size.x * 0.52, -half_size.y * 0.42)) - 0.62);
	c *= 1.0 - 0.13 * smoothstep(0.05, 0.0, ring) * smoothstep(0.25, 0.6, fbm(q * 2.0 + 3.0));
	c *= 1.0 - 0.10 * smoothstep(0.62, 0.72, fbm(q * 1.4 + 20.0));
	float rule = abs(fract(p.y / 0.32) - 0.5) * 0.32;
	c *= 1.0 - 0.07 * ink * smoothstep(0.010, 0.002, rule) * step(0.4, d);
	for (int i = -1; i <= 1; i++) { float f = p.x - float(i) * half_size.x * 0.5 + (n2(q * 3.0) - 0.5) * 0.02;
		c *= 1.0 - 0.10 * smoothstep(0.03, 0.0, abs(f)) + 0.07 * smoothstep(0.03, 0.0, abs(f - 0.03)); }
	float fy = p.y + (n2(q * 3.0) - 0.5) * 0.02;
	c *= 1.0 - 0.12 * smoothstep(0.03, 0.0, abs(fy)) + 0.08 * smoothstep(0.03, 0.0, abs(fy - 0.03));
	float wob = (n2(q * 5.0) - 0.5) * 0.012;
	float l1 = smoothstep(0.013, 0.006, abs(d - 0.235 + wob)); float l2 = smoothstep(0.008, 0.003, abs(d - 0.275 + wob));
	vec2 k = e - 0.255; float cr = length(k); // a knot in every corner
	float kn = smoothstep(0.011, 0.005, abs(cr - 0.085)) + smoothstep(0.011, 0.005, abs(length(k - 0.075) - 0.06)) + smoothstep(0.03, 0.022, cr);
	float w = clamp(max(max(l1, l2), kn), 0.0, 1.0) * ink * (0.55 + 0.45 * n2(q * 11.0));
	c = mix(c, vec3(0.20, 0.10, 0.045), w * 0.8);
	c *= mix(0.30, 1.0, smoothstep(0.0, 0.07 + big * 0.05, torn)) * mix(0.80, 1.0, smoothstep(0.0, 0.5, torn));
	c *= 1.0 - age * 0.35;
	ALBEDO = c * c * 1.05;
	ROUGHNESS = 0.95;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	BACKLIGHT = vec3(0.10, 0.07, 0.04);
}
