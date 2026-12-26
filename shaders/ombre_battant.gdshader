shader_type spatial;
render_mode unshaded, blend_mix, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "commun.gdshaderinc"
#include "projete.gdshaderinc"
// l'ombre du battant : elle grandit et se resserre pendant qu'il tombe. Le trait froid du bord est exactement la zone touchée (x : à droite, z : dans le sens du coup)
uniform float chute = 0.0; uniform float verrou = 0.0; uniform float fin = 0.0; uniform float rayon = 1.45; uniform float tige = 4.0; uniform float graine = 0.0;
float forme(vec2 p, float k) {                                             // la masse, bombée vers l'avant, et la tige qui revient vers elle ; négatif : dedans
	float m = length(p) - rayon * k, z = clamp(-p.y / tige, 0.0, 1.0), t = max(abs(p.x) - mix(0.50, 0.34, z) * mix(0.55, 1.0, k), max(p.y, -p.y - tige * smoothstep(0.15, 0.9, k))); return min(m, t); }
void fragment() {
	vec3 w = vu_(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX), q = transpose(mat3(MODEL_MATRIX)) * (w - MODEL_MATRIX[3].xyz);
	if (abs(q.y) > 1.3 || max(abs(q.x), abs(q.z)) > tige + 1.0 || length(w.xz - elle.xz) < elle.w && w.y > elle.y + 0.10) discard;
	vec2 p = q.xz; float k = mix(0.34, 1.0, smoothstep(0.0, 0.80, chute)), flou = mix(0.62, 0.07, smoothstep(0.0, 0.70, chute));
	float poil = vnv(vec2(p.x * 22.0 + graine, p.y * 2.6)), gros = vnv(p * 4.5 + graine), d = forme(p, k) + (poil - 0.5) * 0.20 + (gros - 0.5) * 0.16;
	float encre = smoothstep(flou * 0.55, -flou * 0.75, d), sec = mix(1.0, smoothstep(0.20, 0.42, poil), 0.35 * (1.0 - chute));      // les poils du pinceau se voient tant que l'ombre est haute
	float d0 = forme(p, 1.0), bord = smoothstep(0.012 + 0.040 * gros, 0.004, abs(d0 + (poil - 0.5) * 0.05)), pas_ = step(0.30, vnv(vec2(atan(p.x, p.y) * 9.0 + graine, 3.0)) + verrou);
	float vif = smoothstep(0.34, 0.0, -d0) * step(d0, 0.0) * verrou * (0.5 + 0.5 * poil), haut = smoothstep(1.3, 0.35, q.y);
	float li = bord * pas_ * mix(0.35, 1.0, verrou) * smoothstep(0.0, 0.18, chute), a = encre * sec * mix(0.80, 0.94, smoothstep(0.0, 0.5, chute)) * smoothstep(0.0, 0.06, chute);
	vec3 froid = mix(L(vec3(0.36, 0.52, 0.90)), L(vec3(0.62, 0.80, 1.0)) * 1.15, verrou);
	ALBEDO = mix(L(vec3(0.045, 0.035, 0.10)), froid, clamp(li + vif * 0.45, 0.0, 1.0)); ALPHA = max(a, max(li, vif * 0.30)) * haut * (1.0 - fin);
}
