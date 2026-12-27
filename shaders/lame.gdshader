shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
#include "crosse.gdshaderinc"
// la lame tirée du bois : un trait de feu qui fait toujours face à l'œil, un fil blanc, un dos qui brûle en langues ; quinze dessins par seconde
uniform float tire = 0.0; uniform float vif = 0.0; uniform float long = 1.45; uniform float froid = 0.0; varying float ax;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz, a = normalize(MODEL_MATRIX[1].xyz), f = normalize(MODEL_MATRIX[0].xyz); float x = UV.x; vec3 p = o + a * x * long * tire + f * (x * x * 0.10) * long * tire;
	vec3 s = normalize(cross(a, normalize(CAMERA_POSITION_WORLD - p))); if (dot(s, f) < 0.0) s = -s; ax = x;                          // le dos de la lame reste du même côté
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + s * (UV.y - 0.5) * 0.46 * (1.0 + 0.5 * vif), 1.0);
}
void fragment() {
	float t = floor(TIME * CADENCE) / CADENCE, y = (UV.y - 0.5) * 0.46, x = ax; float pointe = 1.0 - pow(x, 7.0), w = 0.030 * pointe * mix(1.0, 0.75, x);
	float dos = 0.0; for (int i = 0; i < 3; i++) { float fi = float(i), q = (x + 1.5 * max(0.0, y)) * (2.6 + 1.5 * fi) - t * (4.0 + 1.3 * fi) + fi * 3.1, c = floor(q), f = fract(q), h = h21(vec2(c, fi + 2.0)); dos = max(dos, (0.02 + 0.15 * h * h) * pow(1.0 - f, 0.8) * smoothstep(0.0, 0.55, f) * 1.7 * (1.0 - 0.18 * fi) + 0.012 * sin(q * 9.0) * h); }     // de longues langues couchées par le geste, jamais deux pareilles
	dos = (dos + 0.018) * pointe * smoothstep(0.0, 0.12, x) * (1.0 + 1.1 * vif);
	float d = y < 0.0 ? (w + y) / 0.030 : (w + dos - y) / (0.030 + dos);
	float blanc = smoothstep(0.45, 0.80, d) * smoothstep(w * 1.3, w * 0.5, y), feu = smoothstep(-0.1, 0.3, d), clair = smoothstep(0.25, 0.6, d);
	vec3 c = mix(teinte_feu(d, 0.0, 0.30, 0.62, 0.90, 1.3), L(vec3(1.0, 0.95, 0.80)) * 2.5, blanc);
	if (froid > 0.5) { c = L(vec3(0.05, 0.06, 0.11)); c = mix(c, L(vec3(0.20, 0.30, 0.62)) * 1.3, feu); c = mix(c, L(vec3(0.48, 0.68, 1.0)) * 1.7, clair); c = mix(c, L(vec3(0.94, 0.98, 1.0)) * 2.8, blanc); }
	ALBEDO = c; ALPHA = smoothstep(-0.20, 0.35, d) * step(0.03, tire);
}
