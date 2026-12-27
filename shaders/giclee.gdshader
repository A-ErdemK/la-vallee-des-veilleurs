shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
#include "crosse.gdshaderinc"
// ce que le coup arrache : des filets sombres et lourds, jetés dans le sens de la lame, encore rouges de braise à la source. UV.x : de la plaie vers le bout
uniform float age = 0.0; uniform float graine = 0.0; uniform vec3 sens = vec3(1.0, 0.0, 0.0);
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; vec4 v = VIEW_MATRIX * vec4(o, 1.0); vec2 d = (VIEW_MATRIX * vec4(sens, 0.0)).xy; float l = length(d); d = l > 0.05 ? d / l : vec2(0.0, 1.0);
	float e = length(MODEL_MATRIX[0].xyz); v.xyz -= normalize(v.xyz) * 0.35; v.xy += (d * (UV.x - 0.06) * mix(0.62, 1.0, l) + vec2(-d.y, d.x) * (UV.y - 0.5) * 0.95) * e; v.y -= age * age * 0.55 * e * UV.x; POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	float a = 1.0 - pow(1.0 - age, 3.0), x = max(UV.x - 0.06, 0.001), y = UV.y - 0.5, m = 0.0; 
	for (int k = 0; k < 9; k++) {
		float i = float(k), h = h21(vec2(i, graine)), g = h21(vec2(i + 3.0, graine + 1.0)), pente = (h - 0.5) * 1.15, tetef = a * (0.30 + 0.66 * g), qu = smoothstep(0.12, 1.0, age) * tetef * 0.92; if (x > tetef || x < qu) continue;
		float u = (x - qu) / max(tetef - qu, 0.01), n = vn(vec2(x * 30.0 + i * 9.0, graine + i)), ep = (0.007 + 0.022 * g) * pow(u, 0.55) * (0.45 + 1.3 * n) * smoothstep(1.0, 0.93, u) * (1.0 - 0.45 * age), t = smoothstep(ep, ep * 0.45, abs(y - x * pente - 0.05 * (n - 0.5) * x));
		m = max(m, t * smoothstep(age * 0.85 - 0.15, age * 0.85 + 0.02, n + 0.18)); }
	float chaud = smoothstep(0.42, 0.0, x) * smoothstep(0.65, 0.0, age); if (m < 0.02) discard;
	ALBEDO = mix(L(vec3(0.115, 0.045, 0.045)), L(vec3(0.80, 0.27, 0.10)) * 1.3, chaud * 0.8); ALPHA = m * 0.94 * smoothstep(1.0, 0.8, age);
}
