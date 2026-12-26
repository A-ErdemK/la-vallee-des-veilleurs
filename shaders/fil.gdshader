shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// le fil du voyage : tout le chemin du joueur, redessiné d'un seul trait de feu. NORMAL = sens de la marche, UV.x = mètres parcourus, UV.y = bord (-1, 1)
uniform float tete = 0.0; uniform float force = 1.0; varying float larg;
void vertex() {
	vec3 v = CAMERA_POSITION_WORLD - VERTEX; float d = length(v); vec3 w = normalize(cross(NORMAL, v / d) + vec3(0.0, 0.0001, 0.0)); float chaud = exp(-max(tete - UV.x, 0.0) / 26.0);
	larg = clamp(d * 0.0052, 0.10, 1.1) * (1.0 + 1.5 * chaud); VERTEX += w * UV.y * larg;      // la même épaisseur de pinceau, de près comme de loin
}
void fragment() {
	float av = tete - UV.x; if (av < 0.0) discard;
	float t = floor(TIME * 12.0) / 12.0, chaud = exp(-av / 26.0), g = vn(vec2(UV.x * 0.32 - t * 1.6, UV.y * 2.0)), v = abs(UV.y) + (g - 0.5) * 0.7; if (v > 0.86) discard;
	float pas = smoothstep(0.80, 1.0, vn(vec2(UV.x * 0.055 - TIME * 1.1, 3.0)));      // des lueurs continuent de remonter le chemin
	vec3 c = mix(L(vec3(0.86, 0.24, 0.07)) * 1.3, L(vec3(1.0, 0.62, 0.17)) * 1.8, step(v, 0.56)); c = mix(c, L(vec3(1.0, 0.95, 0.76)) * 2.4, step(v, 0.10 + 0.55 * max(chaud, pas * 0.7)));
	ALBEDO = c; ALPHA = force * step(0.16, g + chaud);
}
