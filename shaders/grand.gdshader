shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "commun.gdshaderinc"
// le Grand d'en face : une nappe de brume se lève, l'ombre du veilleur s'y dresse dans son anneau de couleurs (spectre de Brocken)
uniform float grand = 0.0; uniform float vole = 1.0; uniform float leve = 0.0; uniform float roulis = 0.0; uniform vec3 brume : source_color = vec3(0.95, 0.82, 0.78); uniform vec3 nuit_ : source_color = vec3(0.30, 0.22, 0.42);
varying vec2 s;
float ell(vec2 q, vec2 c, vec2 r) { return (length((q - c) / r) - 1.0) * min(r.x, r.y); }
float silhouette(vec2 q) {
	float ax = abs(q.x), chap = max(max(ax - 0.46 * (0.98 - q.y) / 0.30, 0.68 + 0.04 * ax - q.y), q.y - 0.98), tete = max(ax - 0.12, abs(q.y - 0.56) - 0.18);
	float hautc = 0.46 - 0.05 * ax - 0.22 * ax * ax, bas = -0.20 - 0.10 * ax * ax + 0.13 * abs(sin(q.x * 5.6 + 1.57)), voile = max(max(q.y - hautc, bas - q.y), ax - 1.34 + 0.12 * q.y);      // en vol : la cape tendue, courbée, en festons
	float tronc = max(ax - 0.16, abs(q.y - 0.10) - 0.36), jambes_v = max(abs(ax - 0.10) - 0.065, abs(q.y + 0.42) - 0.30);
	float manteau = max(max(q.y - 0.52, -0.46 - 0.05 * sin(q.x * 34.0) - q.y), ax - mix(0.42, 0.17, smoothstep(-0.4, 0.5, q.y))), jambes = max(max(abs(ax - 0.12) - 0.075, q.y + 0.3), -1.0 - q.y);
	float hampe = max(abs(dot(q - vec2(0.30, 0.10), normalize(vec2(1.0, -0.42)))) - 0.028, abs(q.y - 0.12) - 1.12);
	float d = mix(min(min(manteau, jambes), min(min(chap, tete), hampe)), min(min(voile, min(tronc, jambes_v)), min(chap, tete)), vole);
	vec2 a = q - vec2(-0.14, 0.40), b = vec2(-0.42, 0.52); float bras = length(a - b * clamp(dot(a, b) / dot(b, b), 0.0, 1.0)) - 0.055, lampe = ell(q, vec2(-0.56, 0.80), vec2(0.09, 0.13));
	return mix(d, min(d, min(bras, lampe)), smoothstep(0.0, 1.0, leve));
}
void vertex() { s = VERTEX.xy; }
void fragment() {
	float tr = vn(s * 9.0 + vec2(TIME * 0.10, 3.0)), fi = vn(vec2(s.x * 5.0 - TIME * 0.16, s.y * 17.0)), an = length(s) + (tr - 0.5) * 0.05;                      // s : écart au soleil opposé, en radians environ
	float nappe = smoothstep(0.47, 0.12, an + (fi - 0.5) * 0.20) * (0.60 + 0.40 * smoothstep(0.30, 0.62, fi * 0.6 + tr * 0.4));
	float ro = roulis; vec2 q = mat2(vec2(cos(ro), -sin(ro)), vec2(sin(ro), cos(ro))) * s / 0.128 + (vec2(vn(s * 16.0 + TIME * 0.22), vn(s * 16.0 + 20.0 - TIME * 0.2)) - 0.5) * 0.10; float som = smoothstep(0.045, -0.045, silhouette(q));
	float ar = length(s - vec2(0.0, 0.03)) + (tr - 0.5) * 0.014, u = (ar - 0.195) / 0.075, u2 = (ar - 0.320) / 0.055;
	vec3 arc = mix(mix(L(vec3(0.56, 0.46, 0.96)), L(vec3(0.44, 0.88, 0.86)), smoothstep(0.10, 0.34, u)), mix(L(vec3(1.0, 0.92, 0.56)), L(vec3(1.0, 0.48, 0.36)), smoothstep(0.66, 0.84, u)), smoothstep(0.40, 0.60, u)), arc2 = mix(L(vec3(0.62, 0.64, 0.98)), L(vec3(1.0, 0.62, 0.48)), smoothstep(0.3, 0.7, u2));
	float f1 = smoothstep(0.0, 0.18, u) * smoothstep(1.0, 0.82, u), f2 = smoothstep(0.0, 0.3, u2) * smoothstep(1.0, 0.7, u2);
	float troue = smoothstep(0.28, 0.66, fi * 0.55 + tr * 0.45); f1 *= 0.25 + 0.75 * troue; f2 *= troue;                                    // la brume mange l'anneau par endroits
	vec3 c = mix(brume, vec3(1.0, 0.97, 0.90), 0.55 * smoothstep(0.20, 0.0, ar)); c = mix(c, arc, f1 * 0.62); c = mix(c, arc2, f2 * 0.36); c = mix(c, nuit_, som * (0.80 + 0.14 * tr));
	vec2 la = q - vec2(-0.56, 0.80); float lum = smoothstep(0.75, 1.0, leve); c += L(vec3(1.0, 0.70, 0.32)) * (smoothstep(0.75, 0.0, length(la)) * 0.7 + smoothstep(0.14, 0.09, length(la)) * 1.8) * lum;
	ALBEDO = c; ALPHA = clamp(nappe * 0.66 + f1 * 0.14 + som * (0.34 + 0.24 * troue), 0.0, 0.92) * grand * smoothstep(0.50, 0.40, length(s));
}
