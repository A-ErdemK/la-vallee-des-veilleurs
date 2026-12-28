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
	// des filets qui se rompent en gouttes : plus le temps passe, plus ils se défont
	float a = 1.0 - pow(1.0 - age, 3.0), x = max(UV.x - 0.06, 0.001), y = UV.y - 0.5, m = 0.0, ton = 0.0;
	for (int k = 0; k < 13; k++) {
		float i = float(k), h = h21(vec2(i, graine)), g = h21(vec2(i + 3.0, graine + 1.0)), pente = (h - 0.5) * (h > 0.5 ? 1.1 : 0.8), te = a * (0.22 + 0.74 * g * g), qu = smoothstep(0.10, 1.0, age) * te * 0.95; if (x > te || x < qu) continue;
		float u = (x - qu) / max(te - qu, 0.01), yy = y - x * pente + 0.10 * x * x * (g - 0.3), ep = (0.0022 + 0.0075 * h21(vec2(i, graine + 5.0))) * (0.35 + 0.65 * u);
		float n = vn(vec2(x * 42.0 + i * 9.0, graine + i)), fil = smoothstep(ep, ep * 0.35, abs(yy)) * smoothstep(0.25 + 0.6 * age, 0.45 + 0.6 * age, n + 0.25);
		float nb = 9.0 + 9.0 * g, id = floor(x * nb), r = h21(vec2(id + i * 13.0, graine)), cx = (id + 0.5 + 0.3 * (r - 0.5)) / nb; vec2 q = vec2((x - cx) * 0.55, yy + (r - 0.5) * 0.035 * (0.4 + age)); float go = smoothstep(1.0, 0.7, length(q) / (0.0035 + 0.0085 * r)) * step(0.35, r);
		float z = max(fil, go * smoothstep(0.05, 0.3, age)); if (z > m) { m = z; ton = r; }
	}
	if (m < 0.03) discard;
	ALBEDO = mix(L(vec3(0.21, 0.030, 0.034)), L(vec3(0.42, 0.055, 0.045)), ton * smoothstep(0.8, 0.1, x)); ALPHA = m * smoothstep(1.0, 0.75, age);
}
