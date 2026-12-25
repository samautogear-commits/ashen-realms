shader_type spatial;
// one sheet of old paper: torn and singed edges, stains, folds, faint lines and an inked border. It unfolds while open goes from 0 to 1.
render_mode cull_disabled, specular_disabled;
uniform vec2 half_size = vec2(4.0, 3.0);
uniform float open = 1.0;
uniform float seed = 0.0;
uniform float age = 0.0;
uniform float ink = 1.0;
uniform float gutter = 0.0; // the side where the book is sewn: 1 left, -1 right
uniform float sketch = 0.0; // pencil drawings on the page
varying vec2 p;
float h1(vec2 v) { vec3 a = fract(vec3(v.xyx) * 0.1031); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float n2(vec2 v) { vec2 i = floor(v); vec2 f = fract(v); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + 1.0), f.x), f.y); }
float fbm(vec2 v) { float s = 0.0; float a = 0.5; for (int i = 0; i < 4; i++) { s += a * n2(v); v = v * 2.07 + 7.3; a *= 0.5; } return s; }
float ridge(float x, float k) { return fbm(vec2(x * 0.55 + k * 17.3, k)) * 1.9 + abs(fract(x * 0.31 + k * 0.37) - 0.5) * 1.5 + n2(vec2(x * 5.0, k)) * 0.10; }
float stroke(float d, float w) { return smoothstep(w, w * 0.3, abs(d)); }
float pencil(vec2 q, float sd) { // mountains, one behind the other, with shaded flanks, pines, a sun and a few birds
	float a = 0.0; float gr = 0.55 + 0.6 * n2(q * 46.0); float top = -9.0; float y0 = -half_size.y + 0.42;
	for (int i = 0; i < 4; i++) { // from the front to the back
		float k = float(i) + sd; float f = float(i); float x = q.x * (1.15 - f * 0.12);
		float h = y0 + 0.05 + f * 0.62 + ridge(x, k) * (0.42 + f * 0.36); float s = ridge(x + 0.05, k) - ridge(x - 0.05, k);
		if (h > top) {
			if (q.y > top) {
				a = max(a, stroke(q.y - h + (n2(q * 9.0) - 0.5) * 0.02, 0.026 - f * 0.003) * (1.0 - f * 0.17));
				if (q.y < h) { float dp = h - q.y; // the flank away from the sun is hatched
					float ha = abs(fract((q.x * 0.8 + q.y * 1.5 + n2(q * 1.7) * 0.10) * 7.5) - 0.5) / 7.5; float sh = smoothstep(0.02, -0.10, s) * smoothstep(1.5 - f * 0.1, 0.1, dp);
					a = max(a, stroke(ha, 0.022) * sh * (0.62 - f * 0.09));
					float rib = abs(q.x + (h - q.y) * 0.45 * sign(fbm(vec2(q.x * 0.9, k)) - 0.45) - (floor(q.x / 0.7) + 0.5) * 0.7 + (n2(vec2(q.y * 4.0, k)) - 0.5) * 0.25); a = max(a, stroke(rib, 0.012) * smoothstep(1.1, 0.2, dp) * 0.42); }
			}
			top = max(top, h);
		}
	}
	for (int j = 0; j < 3; j++) { // pines along the foot of the page
		float w = 0.34 - float(j) * 0.05; float cx = floor(q.x / w + float(j) * 0.37); float r = h1(vec2(cx, float(j) + sd)); if (r < 0.42) continue;
		float hx = (cx + 0.5 - float(j) * 0.37 + (r - 0.7) * 0.5) * w; float ht = 0.38 + r * 0.42; vec2 u = vec2(q.x - hx, q.y - y0 - 0.04 - float(j) * 0.13); if (u.y < 0.0 || u.y > ht) continue;
		float v = u.y / ht; float wd = (1.0 - v) * 0.13 * (0.62 + 0.38 * fract(v * 6.0)); a = max(a, step(abs(u.x), wd) * (0.45 + 0.5 * n2(vec2(u.x * 60.0, u.y * 24.0))) * 0.85); }
	vec2 c = q - vec2(half_size.x * (0.30 + 0.28 * h1(vec2(sd, 2.0))) * (h1(vec2(sd, 5.0)) > 0.5 ? 1.0 : -1.0), -half_size.y + 4.35); float l = length(c);
	if (q.y > top) { a = max(a, stroke(l - 0.42 + (n2(q * 8.0) - 0.5) * 0.02, 0.018) * 0.7); float an = atan(c.y, c.x); a = max(a, step(0.52, l) * step(l, 0.72 + 0.12 * sin(an * 9.0)) * stroke((fract(an / 6.2832 * 18.0) - 0.5) * l * 0.35, 0.013) * 0.6);
		for (int j = 0; j < 5; j++) { vec2 b = q - vec2((h1(vec2(float(j), sd)) - 0.5) * half_size.x * 1.3, -half_size.y + 3.7 + h1(vec2(sd, float(j) + 9.0)) * 1.2); b.x = abs(b.x); a = max(a, stroke(b.y - 0.10 * sin(b.x * 16.0) * step(b.x, 0.19), 0.014) * step(b.x, 0.19) * 0.8); } }
	return a * gr * smoothstep(0.30, 0.42, half_size.x - abs(q.x)) * smoothstep(y0 - 0.12, y0, q.y);
}
void vertex() {
	p = VERTEX.xy;
	vec2 e = half_size - abs(p);
	float c = smoothstep(0.55, 0.0, e.x) * smoothstep(0.55, 0.0, e.y);
	VERTEX.z += c * 0.16 + (sin(p.x * 1.7 + seed) + sin(p.y * 2.1 + seed * 2.0)) * 0.006;
	float a = (1.0 - open) * 2.9;
	if (p.y > 0.0) { VERTEX.yz = vec2(cos(a) * p.y - sin(a) * VERTEX.z, sin(a) * p.y + cos(a) * VERTEX.z); NORMAL = vec3(0.0, -sin(a), cos(a)); }
	if (gutter != 0.0) { // the page rises out of the fold and lies down again
		float r = half_size.x + p.x * gutter; float a2 = exp(-r * 2.6);
		VERTEX.z += -a2 * 0.10 + 0.10 * r * exp(-r * 1.1); NORMAL = normalize(vec3(-gutter * (a2 * 0.26 + 0.10 * (1.0 - 1.1 * r) * exp(-r * 1.1)) * 2.2, 0.0, 1.0));
	}
}
void fragment() {
	vec2 q = p + seed * 13.7;
	vec2 e = half_size - abs(p);
	float d = min(e.x, e.y);
	if (gutter != 0.0 && p.x * gutter < 0.0) d = e.y; // no torn edge in the fold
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
	if (sketch > 0.0 && d > 0.3) c = mix(c, vec3(0.17, 0.155, 0.15), clamp(pencil(p, floor(seed * 7.0)), 0.0, 1.0) * sketch * 0.62);
	c *= mix(0.30, 1.0, smoothstep(0.0, 0.07 + big * 0.05, torn)) * mix(0.80, 1.0, smoothstep(0.0, 0.5, torn));
	c *= 1.0 - age * 0.35;
	if (gutter != 0.0) { float r = half_size.x + p.x * gutter; c *= 1.0 - 0.72 * exp(-r * 5.5) - 0.20 * exp(-r * 1.3); }
	ALBEDO = c * c * 1.05;
	ROUGHNESS = 0.95;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	BACKLIGHT = vec3(0.10, 0.07, 0.04);
}
