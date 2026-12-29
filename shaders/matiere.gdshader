shader_type spatial;
render_mode specular_disabled;
#include "commun.gdshaderinc"
#include "loin.gdshaderinc"
uniform float mousse = 0.7; uniform bool ouvre = false; uniform float detache = 0.0; uniform vec4 brume = vec4(0.0);
uniform sampler2D peint : source_color, filter_linear_mipmap, repeat_enable; uniform float peint_e = 0.2; uniform vec3 peint_t : source_color = vec3(1.0);
varying vec3 w; varying vec2 f; varying vec3 wn; varying vec3 lj;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); f = feux(w); vec3 o = MODEL_MATRIX[3].xyz; lj = eclaire(jour(w, max(w.y - o.y, 0.0)), distance(w, CAMERA_POSITION_WORLD)); }
void fragment() {
	if (ouvre) {                                                   // une colonne passe devant le veilleur : elle s'efface en pointillé
		vec3 h = joueur + vec3(0.0, 1.1, 0.0) - CAMERA_POSITION_WORLD, q = w - CAMERA_POSITION_WORLD; float lh = length(h), k = dot(q, h / lh), e = length(q - h / lh * k), v = (1.0 - smoothstep(0.55 + 1.35 * melee, 1.15 + 1.75 * melee, e)) * step(k, lh - 0.9 + 0.75 * melee) + (1.0 - smoothstep(0.8, 1.6, length(q)));
		ivec2 b = ivec2(FRAGCOORD.xy) % 4; float s = float((b.x * 5 + b.y * 9 + (b.x ^ b.y) * 3) % 16) / 16.0; if (v * 0.93 > s + 0.02) discard;
	}
	vec3 n = normalize(wn); float tache = fbm(vec2(w.x + w.z * 0.7, w.y - w.z * 0.3) * 0.7);
	vec3 c = trois_faces(peint, w, n, peint_e) * peint_t * (0.82 + tache * 0.36); c = mix(vec3(dot(c, vec3(0.3, 0.6, 0.1))) * vec3(1.05, 1.0, 0.92), c, 0.46);
	c = mix(c, L(vec3(0.40, 0.46, 0.22)) * (0.7 + tache * 0.7), smoothstep(0.45, 0.75, n.y * 0.75 + tache * 0.55) * mousse);
	c *= lj * mix(vec3(1.0), vec3(0.50, 0.40, 0.52), detache * smoothstep(50.0, 190.0, distance(w, CAMERA_POSITION_WORLD)) * (1.0 - 0.6 * heure)); ALBEDO = c; ROUGHNESS = 1.0; EMISSION = c * L(vec3(1.0, 0.55, 0.2)) * (f.x * 1.0 + f.y * 0.22);
	if (brume.a > 0.0) { float kb = brume.a * mix(1.0, 0.22, smoothstep(44.0, 82.0, w.y)) * smoothstep(40.0, 190.0, distance(w, CAMERA_POSITION_WORLD)); ALBEDO *= 1.0 - kb; EMISSION = EMISSION * (1.0 - kb) + brume.rgb * kb; }      // la tour sort de la brume : le pied s'y noie, la tête reste nette (son brouillard à elle, réglé par monde.regler)
}
