shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// le feu qu'on rassemble : des étincelles aspirées en spirale, des bras de feu qui tournent, un cœur cerné d'encre ; 15 dessins par seconde
uniform float charge = 0.0; uniform float serre = 0.0;                       // serre : tout se comprime juste avant le lancer
varying vec2 q;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz, v = normalize(CAMERA_POSITION_WORLD - o), r = normalize(cross(vec3(0.0, 1.0, 0.0), v)), u = cross(v, r); q = VERTEX.xy;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + v * 0.30 + r * VERTEX.x + u * VERTEX.y, 1.0);
}
void fragment() {
	float t = floor(TIME * 15.0) / 15.0, r = length(q), a = atan(q.y, q.x), taille = charge * mix(1.0, 0.55, serre), R = 0.17 * taille, f = -1.0;
	R = 0.21 * taille; float rr = r / max(0.001, R); f = R * (1.0 + 0.05 * sin(a * 3.0 + t * 13.0) + 0.04 * sin(a * 7.0 - t * 19.0)) - r;
	for (int k = 0; k < 7; k++) {                                                                              // des langues couchées qui naissent, s'étirent autour du globe et meurent, chacune à son rythme
		float i = float(k), s = t * (2.2 + 1.3 * h21(vec2(i, 1.0))) + i * 0.37, p = fract(s), an = h21(vec2(floor(s), i + 9.0)) * TAU - t * 5.0, ec = mod(a - an + PI, TAU) - PI, lo = 0.9 + 0.9 * h21(vec2(floor(s), i)), u = clamp(-ec / lo, 0.0, 1.0);
		float ha = 1.0 + (0.18 + 0.75 * u * sin(p * PI)) * (1.0 - 0.75 * serre), ep = 0.34 * (1.0 - u) * smoothstep(-0.25, 0.1, -ec) * sin(p * PI);
		f = max(f, R * (ep - abs(rr - ha)) * step(-ec, lo) * step(-0.25, -ec) - 0.001);
	}
	float e = -1.0;
	for (int k = 0; k < 14; k++) {
		float i = float(k), s = t * (1.5 + 0.8 * h21(vec2(i, 3.0))) + h21(vec2(i, 7.0)), p = fract(s), n = floor(s), an = h21(vec2(n, i)) * TAU + p * p * 2.2, d = mix(0.86, 0.12, p * p);
		vec2 c = vec2(cos(an), sin(an)), g = vec2(dot(q, c) - d, dot(q, vec2(-c.y, c.x))); g.y += g.x * g.x * 0.9;
		float l = 0.05 + 0.13 * p, m = clamp(g.x / l, 0.0, 1.0); e = max(e, step(0.0, g.x + 0.02) * (0.017 * (1.0 - m) * smoothstep(0.0, 0.25, p)) - abs(g.y) - max(0.0, g.x - l));
	}
	e *= step(0.05, charge); float k = f / max(0.001, taille);
	vec3 c = L(vec3(0.36, 0.07, 0.05)); c = mix(c, L(vec3(0.93, 0.27, 0.08)) * 1.5, smoothstep(0.012, 0.018, k)); c = mix(c, L(vec3(1.0, 0.58, 0.14)) * 1.8, smoothstep(0.045, 0.055, k));
	c = mix(c, L(vec3(1.0, 0.85, 0.42)) * 2.0, smoothstep(0.090, 0.100, k)); c = mix(c, L(vec3(1.0, 0.98, 0.86)) * 2.3, smoothstep(0.130, 0.140, k + 0.06 * serre));
	float af = smoothstep(0.0, 0.008, f) * step(0.02, charge), ae = smoothstep(0.0, 0.005, e); c = mix(L(vec3(1.0, 0.72, 0.28)) * 2.0, c, af);
	float halo = exp(-r * r * 9.0) * 0.32 * charge * (1.0 + serre); ALBEDO = mix(L(vec3(1.0, 0.55, 0.2)) * 1.6, c, max(af, ae)); ALPHA = max(max(af, ae), halo * smoothstep(0.9, 0.5, r));
}
