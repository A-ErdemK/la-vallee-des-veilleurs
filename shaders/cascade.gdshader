shader_type spatial;
render_mode cull_disabled, specular_disabled, shadows_disabled;
#include "commun.gdshaderinc"
// trois nappes décalées : quatre tons d'eau en longs filets, bords nets qui se déchirent, eau qui bombe
uniform float nappe = 0.0;
varying float bosse;
float filets(vec2 u) { return vn(vec2(u.x * 19.0 + nappe * 17.0, u.y * 1.5 - TIME * (1.7 + nappe * 0.3))) * 0.55 + vn(vec2(u.x * 44.0 - nappe * 9.0, u.y * 2.6 - TIME * 2.9)) * 0.30 + vn(vec2(u.x * 7.0 + nappe * 5.0, u.y * 4.0 - TIME * 3.4)) * 0.15; }
void vertex() { vec2 u = vec2(UV.x, UV.y * UV.y * 2.2 + UV.y); bosse = vnv(vec2(u.x * 6.0 + nappe * 17.0, u.y * 3.0 - TIME * 2.3)); VERTEX += NORMAL * ((bosse - 0.5) * mix(0.25, 1.5, UV.y) + nappe * 0.45); }
bool ecarte(vec3 w, vec3 cam, vec2 px) {                          // le rideau s'ouvre quand il passe entre la caméra et le veilleur
	vec3 v = joueur + vec3(0.0, 1.1, 0.0) - cam; float l = length(v), k = clamp(dot(w - cam, v) / max(l * l, 0.01), 0.0, 1.0);
	float tube = l < 14.0 ? max(smoothstep(0.9, 2.1, distance(w, cam + v * k)), smoothstep(0.93, 1.0, k)) : 1.0, pres = smoothstep(0.8, 2.6, distance(w, cam));
	return min(pres, tube) < fract(52.9829189 * fract(dot(floor(px), vec2(0.06711056, 0.00583715)))) * 0.98 + 0.01;
}
void fragment() {
	if (ecarte((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, CAMERA_POSITION_WORLD, FRAGCOORD.xy)) discard;
	vec2 u = vec2(UV.x, UV.y * UV.y * 2.2 + UV.y); float n = filets(u), bas = smoothstep(0.35, 1.0, UV.y);
	float bord = min(UV.x, 1.0 - UV.x) * 5.0 - nappe * 0.35;                                                     // le bord s'effiloche avec la chute
	float trou = bord + 0.35 - n * mix(0.7, 1.7, UV.y); if (nappe > 0.5) trou = min(trou, n - mix(0.60, 0.53, bas)); if (trou < 0.0) discard;      // les nappes de devant ne sont que des filets
	float k = n + bas * 0.07 + smoothstep(0.08, 0.0, UV.y) * 0.25 + smoothstep(0.90, 1.0, UV.y) * 0.18;                                             // la lèvre et le pied moussent
	vec3 c = L(vec3(0.24, 0.47, 0.60)); c = mix(c, L(vec3(0.42, 0.68, 0.76)), smoothstep(0.40, 0.42, k)); c = mix(c, L(vec3(0.70, 0.87, 0.89)), smoothstep(0.52, 0.54, k)); c = mix(c, L(vec3(0.97, 0.99, 0.97)), smoothstep(0.62, 0.64, k));
	ALBEDO = c * mix(0.80, 0.42, heure); EMISSION = c * mix(0.20, 0.10, heure); ROUGHNESS = 1.0;
}
