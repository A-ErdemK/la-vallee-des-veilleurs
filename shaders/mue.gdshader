shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, world_vertex_coords;
#include "commun.gdshaderinc"
// la mue : la peau d'encre que le veilleur laisse derrière lui quand il esquive. Le coup la fend, les deux moitiés glissent et brûlent depuis la coupe
global uniform float ailleurs;
uniform float cote = 1.0; uniform vec3 centre = vec3(0.0); uniform vec3 coupe = vec3(0.0, 1.0, 0.0); uniform vec3 pente = vec3(1.0, 0.0, 0.0); uniform float t = 0.0;
varying vec3 w; varying float d;
void vertex() {
	w = VERTEX; d = dot(VERTEX - centre, coupe) * cote;
	float g = max(t - 0.05, 0.0), s = 1.0 - exp(-7.0 * g), haut = step(0.0, cote);
	VERTEX += pente * cote * s * mix(0.10, 0.34, haut) + coupe * cote * s * 0.05 + vec3(0.0, -1.0, 0.0) * haut * g * g * 0.9;
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(VERTEX, 1.0));
}
void fragment() {
	if (d < 0.0) discard;
	if (-VERTEX.z < 0.7 + 1.3 * vn(FRAGCOORD.xy * 0.35)) discard;      // trop près de l'œil, elle s'efface au lieu de boucher la vue
	float n = vn(vec2(w.x + w.z, w.y) * 9.0) * 0.6 + vn(vec2(w.x - w.z, w.y * 1.7) * 27.0) * 0.4, front = max(t - 0.16, 0.0) * 1.75, reste = d + (n - 0.5) * 0.55 - front + 0.28;
	if (reste < 0.0) discard;
	if (ailleurs > 0.5 && fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) < 0.52 + 0.40 * smoothstep(0.0, 0.35, t)) discard;      // face a un geant, elle ne cache rien
	float feu = smoothstep(0.11, 0.0, reste) * step(0.001, front) + smoothstep(0.035, 0.0, d) * smoothstep(0.02, 0.08, t);
	float bord = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 4.5) * (0.4 + 0.8 * n);
	vec3 encre = L(vec3(0.085, 0.05, 0.125)) * (0.7 + 0.7 * n) + L(vec3(0.62, 0.20, 0.10)) * bord * 0.42;      // un liseré de braise : on la lit même de nuit
	encre = mix(encre, L(vec3(0.075, 0.085, 0.085)) * (0.6 + 0.8 * n) + L(vec3(0.40, 0.44, 0.42)) * bord * 0.35, ailleurs);
	feu = clamp(feu, 0.0, 1.0); ALBEDO = mix(encre, mix(L(vec3(0.95, 0.24, 0.05)), L(vec3(1.0, 0.85, 0.48)), feu) * 1.9, feu);
}
