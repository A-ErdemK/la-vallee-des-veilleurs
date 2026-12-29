shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_premul_alpha;
#include "commun.gdshaderinc"
#include "braise_teinte.gdshaderinc"
// le sol fendu sous un coup de géant : des fentes de travers, claires au fond, un souffle de poussière qui s'écarte, puis la suie
uniform vec3 teinte : source_color; uniform float chaude = 0.0; uniform float age = 0.0; uniform float duree = 3.2; uniform float graine = 0.0; uniform float rayon = 3.5;
float ha(float x) { return fract(sin(x * 91.7 + graine * 17.0) * 4375.85); }
void fragment() {
	vec2 p = (UV - 0.5) * 2.0 * rayon; float r = length(p), pousse = smoothstep(0.0, 0.10, age), d = 9.0;
	for (int i = 0; i < 9; i++) {
		float k = float(i), an = (k + 0.75 * ha(k)) * TAU / 9.0, lo = rayon * (0.38 + 0.52 * ha(k + 20.0)) * pousse; vec2 e = vec2(cos(an), sin(an)); float s = dot(p, e); if (s < 0.0 || s > lo) continue;
		float t = p.x * e.y - p.y * e.x, z = 0.34 * (vn(vec2(s * 1.5 + k * 7.0, graine)) - 0.5) * smoothstep(0.0, 0.7, s) + 0.12 * (vn(vec2(s * 5.0 + k * 3.0, graine + 4.0)) - 0.5), la = 0.085 * (1.0 - s / max(lo, 0.01));
		d = min(d, abs(t - z) - la); float s2 = s - lo * 0.40; if (s2 > 0.0) d = min(d, abs(t - z - s2 * (ha(k + 5.0) > 0.5 ? 0.62 : -0.62)) - la * 0.62 * step(s2, lo * 0.34) + 9.0 * step(lo * 0.34, s2)); }
	float n = fbm(p * 1.3 + graine), g = fbm(p * 4.0 - graine), fin = smoothstep(duree, duree * 0.60, age), chaud = exp(-age * 1.9) * (0.7 + 0.6 * g);
	float fente = smoothstep(0.03, -0.03, d), braise = smoothstep(0.20, 0.0, d) * 0.55, centre = smoothstep(0.75, 0.0, r + (n - 0.5) * 0.9), suie = smoothstep(rayon * 0.62, rayon * 0.12, r + (n - 0.5) * 1.9) * 0.55;
	float h = clamp((fente + braise + 0.7 * centre) * chaud, 0.0, 1.0), al = smoothstep(0.12, 0.55, h);
	float fr = age * 11.0 * exp(-age * 1.6), onde = smoothstep(0.75, 0.0, abs(r - fr - (n - 0.5) * 0.9)) * exp(-age * 5.0) * smoothstep(rayon, rayon * 0.72, r) * smoothstep(0.30, 0.65, g + 0.12);
	vec3 c = chaleur_de(h, teinte, chaude) * al + (teinte * 0.45 + vec3(0.22)) * onde * 0.7; float no = max(suie, fente * 0.9) * smoothstep(0.0, 0.05, age);
	ALBEDO = c * fin; ALPHA = clamp(max(no, max(al * 0.75, onde * 0.35)) * fin, 0.0, 0.95);
}
