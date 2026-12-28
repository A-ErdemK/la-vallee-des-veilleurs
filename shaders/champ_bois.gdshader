// Bois gris, paille des meules, étoffe et sacs : éclairés aux sommets, un grain au fragment.
shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/champ_commun.gdshaderinc"
uniform vec3 sombre : source_color = vec3(0.20, 0.17, 0.14);
uniform vec3 clair : source_color = vec3(0.55, 0.50, 0.40);
uniform float seuil = 0.65;
uniform vec2 grain = vec2(1.6, 0.35);
varying vec3 teinte; varying vec3 lo; varying float pres;
void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 n = normalize(mat3(MODEL_MATRIX) * NORMAL);
	vec3 c = COLOR.r > seuil ? clair : sombre;
	c *= c;                                                              // vers le linéaire
	float soleil = max(dot(n, SOLEIL), 0.0);
	float ciel = 0.55 + 0.45 * n.y;
	vec3 vers = normalize(p - CAMERA_POSITION_WORLD);
	float lisere = pow(1.0 - abs(dot(n, vers)), 3.0) * max(dot(vers, SOLEIL), 0.0) * (1.0 - 0.8 * humeur);
	teinte = c * (0.55 + 0.75 * fract(COLOR.r * 7.7)) * (ciel * 0.28 + soleil * 1.4) * mix(0.55, 1.0, COLOR.g) + vec3(0.42, 0.29, 0.13) * lisere;
	teinte *= jour();
	lo = VERTEX; pres = distance(p, CAMERA_POSITION_WORLD);
}
void fragment() {
	if (pres < 9.0 && fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) > smoothstep(5.0, 9.0, pres)) discard;      // rien ne passe entre l'œil et le combat
	float g = texture(bruit, vec2((lo.x + lo.z) * grain.x, lo.y * grain.y) * 0.5).a;
	ALBEDO = teinte * (0.55 + 0.9 * g);
}
