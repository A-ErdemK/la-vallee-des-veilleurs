shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
#include "braisier.gdshaderinc"
// la lame tirée du bois : un trait de feu qui fait toujours face à l'œil, un fil blanc, un dos qui brûle, couché par le geste
uniform float tire = 0.0; uniform float vif = 0.0; uniform float long = 1.45; uniform float froid = 0.0; varying float ax;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz, a = normalize(MODEL_MATRIX[1].xyz), f = normalize(MODEL_MATRIX[0].xyz); float x = UV.x; vec3 p = o + a * x * long * tire + f * (x * x * 0.10) * long * tire;
	vec3 s = normalize(cross(a, normalize(CAMERA_POSITION_WORLD - p))); if (dot(s, f) < 0.0) s = -s; ax = x;                          // le dos de la lame reste du même côté
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + s * (UV.y - 0.5) * 0.46 * (1.0 + 0.5 * vif), 1.0);
}
void fragment() {
	float t = TIME, y = (UV.y - 0.5) * 0.46, x = ax, pointe = 1.0 - pow(x, 7.0), w = 0.017 * pointe * mix(1.0, 0.7, x);
	float n1 = fbm(vec2(x * 2.4 - t * 3.4, y * 7.0 - t * 1.6)), n2 = fbm(vec2(x * 6.5 - t * 7.5 + n1 * 1.4, y * 15.0 - t * 4.5)), n3 = vn(vec2(x * 22.0 - t * 16.0, y * 44.0 - t * 7.0));
	float haut = (0.050 + 0.15 * n1) * pointe * smoothstep(0.0, 0.15, x) * (1.0 + 0.9 * vif), u = (y - w) / max(haut, 0.001);                      // u : 0 contre l'acier, 1 au bout des flammes
	float h = y > 0.0 ? 0.80 - u * 0.95 + (n2 - 0.5) * 0.95 * smoothstep(0.0, 0.5, u) + (n3 - 0.5) * 0.22 : 0.80 - max(-y - w, 0.0) / 0.022;
	h *= pointe * smoothstep(0.23, 0.17, abs(y)); float acier = smoothstep(w * 1.25, w * 0.45, abs(y));
	vec3 c = chaleur_feu(clamp(h, 0.0, 1.0)); if (froid > 0.5) c = c.bgr * vec3(0.55, 0.80, 0.85) + vec3(0.02, 0.05, 0.10) * h;
	c = mix(c, froid > 0.5 ? vec3(1.7, 2.1, 2.6) : vec3(2.7, 2.1, 1.25), acier);
	ALBEDO = c; ALPHA = max(smoothstep(0.04, 0.50, h) * 0.92, acier) * step(0.03, tire);
}
