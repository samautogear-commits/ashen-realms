shader_type canvas_item;
// one leaf of the notebook being turned. "was" is the picture from before; the screen underneath already shows the new pages.
uniform sampler2D scr : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D was : filter_linear, repeat_disable;
uniform vec2 page = vec2(0.4, 0.45); uniform float aspect = 1.78; uniform float k = 0.0; uniform bool back = false;
vec2 bare(vec2 p) { vec2 n = (p - 0.5) / page; if (abs(n.x) > 0.925 && n.y > 0.32 && n.y < 0.60) p.y -= page.y * 0.28; return p; } // the thumbs hold the book, they do not turn with the page
vec3 old(vec2 p) { return textureLod(was, p, 0.0).rgb; }
vec3 now(vec2 p) { return textureLod(scr, p, 0.0).rgb; }
void fragment() {
	vec2 q = SCREEN_UV - 0.5; vec2 n = q / page; float s = back ? 1.0 - k : k; float th = s * PI; float S = sin(th);
	bool in_book = abs(n.x) < 1.0 && abs(n.y) < 1.0; bool right = n.x > 0.0;
	vec3 c = now(SCREEN_UV);
	if (in_book && k < 1.0) { if (back ? right : !right) c = old(SCREEN_UV); }
	vec2 a = vec2(0.0); float best = -1.0; float u_ = 0.0; float ang = 0.0; float tip = 0.0; const int M = 40; // the leaf as a bent line, seen from its lower edge: x to the side, z towards you
	float px = 0.0;
	for (int i = 0; i < M; i++) {
		float u = (float(i) + 0.5) / float(M); float t = clamp(th + (back ? 1.0 : -1.0) * S * 1.15 * (u - 0.25), 0.0, PI);
		vec2 b = a + vec2(cos(t), sin(t)) / float(M); float z = 1.0 / (1.0 - 0.30 * b.y); float x = b.x * z;
		if ((n.x - px) * (n.x - x) <= 0.0 && b.y >= best) { float f = clamp((n.x - px) / (abs(x - px) < 1e-5 ? 1e-5 : x - px), 0.0, 1.0); float zz = 1.0 / (1.0 - 0.30 * mix(a.y, b.y, f)); if (abs(n.y / zz) < 1.0) { best = b.y; u_ = (float(i) + f) / float(M); ang = t; tip = zz; } }
		a = b; px = x; }
	if (best < 0.0 && in_book) c *= 1.0 - 0.42 * S * exp(-abs(n.x - px * 0.5) * 1.2); // its shadow
	if (best >= 0.0 && k > 0.0 && k < 1.0) {
		bool front = cos(ang) > 0.0; vec2 p = vec2((front ? 1.0 : -1.0) * u_, n.y / tip) * page + 0.5;
		p = bare(p); vec3 f = front != back ? old(p) : now(p); // turning on: old in front, new behind; turning back: the other way round
		float l = 0.62 + 0.38 * abs(cos(ang)) + (front ? 0.10 : -0.06) * sin(ang); c = f * l; c *= 1.0 - 0.25 * smoothstep(0.985, 1.0, u_); }
	COLOR = vec4(c, 1.0);
}
