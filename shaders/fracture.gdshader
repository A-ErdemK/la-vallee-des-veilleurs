shader_type spatial;
render_mode unshaded, blend_mix, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "commun.gdshaderinc"
#include "projete.gdshaderinc"
// la terre ouverte par le battant : une grande entaille dans le sens du coup, des fentes autour, et un vrai creux (on suit le regard jusqu'à la paroi). Elle rougeoie, refroidit, puis se referme
uniform float age = 0.0; uniform float duree = 7.0; uniform float graine = 0.0; uniform float rayon = 1.45; uniform vec3 clair = vec3(1.0); uniform float chaud = 1.0;
float fente(vec2 p, float o) {                                             // o : ouverture de 0 à 1 ; négatif : dans le vide
	float d = length(p) - 0.52 * o * (0.85 + 0.3 * sin(atan(p.x, p.y) * 5.0 + graine)), l = length(p);
	for (int i = 0; i < 7; i++) {
		float k = float(i), h = h21(vec2(k + 1.0, graine)), a = i == 0 ? 0.0 : (i == 1 ? 3.1416 : (k - 1.0) * 1.257 + 0.55 + (h - 0.5) * 0.7), L_ = (i == 0 ? 2.35 : (i == 1 ? 2.9 : 1.25 + 0.9 * h)) * rayon * 0.9 * smoothstep(0.0, 0.5, o);
		vec2 e = vec2(sin(a), cos(a)); float s = dot(p, e); if (s < 0.0) continue;
		float t = p.x * e.y - p.y * e.x, z = (0.13 * sin(s * 4.1 + h * 9.0) + 0.06 * sin(s * 11.0 + h * 23.0) + 0.05 * (abs(fract(s * 1.9 + h) - 0.5) * 4.0 - 1.0)) * smoothstep(0.0, 0.6, s);
		float la = (i < 2 ? 0.27 : 0.15) * o * (1.0 - s / max(L_, 0.01)); d = min(d, max(abs(t - z) - la, s - L_));
		float s2 = s - L_ * 0.45, t2 = abs(t - z - s2 * (h > 0.5 ? 0.75 : -0.75)) - 0.07 * o * (1.0 - s2 / max(L_ * 0.38, 0.01)); if (s2 > 0.0) d = min(d, max(t2, s2 - L_ * 0.38)); }      // chaque fente se dédouble une fois
	return d; }
void fragment() {
	vec3 w = vu_(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX), q = transpose(mat3(MODEL_MATRIX)) * (w - MODEL_MATRIX[3].xyz), r = transpose(mat3(MODEL_MATRIX)) * normalize(w - CAMERA_POSITION_WORLD);
	if (q.y > 0.85 || q.y < -0.8 || corps_(w, 0.48)) discard;
	vec2 p = q.xz; if (q.y > 0.05) { if (length(p) > rayon * 1.25) discard; p += r.xz * (q.y / max(-r.y, 0.12)); }      // un brin d'herbe couché : on voit le sol derrière lui
	float o = smoothstep(0.0, 0.09, age) * smoothstep(duree, duree * 0.72, age), n = vnv(p * 9.0 + graine), g = vnv(p * 26.0), l = length(p); if (l > rayon * 2.5) discard;
	float d = fente(p, o) + (n - 0.5) * 0.10 * o;
	float eb = rayon * 1.15, sol_ = smoothstep(eb, eb * 0.55, l + (n - 0.5) * 1.1) * 0.86, bord = smoothstep(0.24, 0.0, d) * smoothstep(rayon * 2.4, rayon, l), a = max(sol_, bord * 0.9) * smoothstep(0.0, 0.05, age) * smoothstep(0.0, 0.25, smoothstep(duree, duree * 0.70, age) - n * 0.35 + 0.1);
	vec3 terre = mix(L(vec3(0.13, 0.085, 0.11)), L(vec3(0.31, 0.215, 0.20)), smoothstep(0.25, 0.75, n * 0.55 + g * 0.45)); terre = mix(terre, L(vec3(0.54, 0.41, 0.34)), smoothstep(0.060, 0.015, d) * smoothstep(-0.02, 0.015, d) * smoothstep(0.35, 0.60, g));      // la lèvre, terre fraîche
	terre *= mix(0.55, 1.0, smoothstep(0.0, 0.30, d)) * clair; vec3 c = terre, li = vec3(0.0);
	float refroidi = chaud * exp(-age * 1.35) * (0.7 + 0.3 * n);
	if (d < 0.0) {                                                         // dans le vide : on descend le long du regard
		vec2 pas = r.xz / max(-r.y, 0.25); float h = 0.0, dd = d; const float PR = 0.85;
		for (int i = 0; i < 8; i++) { h += PR / 8.0; dd = fente(p + pas * h, o) + (n - 0.5) * 0.10 * o; if (h > PR * smoothstep(0.0, 0.16, -dd)) break; }
		float f = h / PR, strate = vnv(vec2(l * 3.0, f * 26.0)); c = mix(L(vec3(0.24, 0.145, 0.14)), L(vec3(0.025, 0.015, 0.045)), smoothstep(0.0, 0.42, f)) * (0.7 + 0.6 * strate) * clair; a = max(a, smoothstep(0.0, -0.02, d) * step(0.02, o));
		li = mix(L(vec3(0.75, 0.10, 0.04)), L(vec3(1.0, 0.62, 0.20)) * 1.6, smoothstep(0.5, 1.0, f) * refroidi) * smoothstep(0.62, 1.0, f) * refroidi * 1.5;
	}
	li += L(vec3(1.0, 0.34, 0.08)) * smoothstep(0.030, 0.0, abs(d - 0.012)) * refroidi * 0.8 * smoothstep(0.45, 0.62, g);      // le bord incandescent
	ALBEDO = c + li; ALPHA = clamp(a, 0.0, 1.0);
}
