// Les grands panneaux de lentille de Fresnel : verre vert d'eau en prismes étagés ; morts, puis pleins d'or blanc.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/lanterne_commun.gdshaderinc"
uniform float haut = 11.0;
uniform float large = 6.0;
uniform float casse = 0.0;          // hauteur au-dessus de laquelle le verre manque (0 : entier)
uniform float graine = 0.0;
uniform float foyer = 0.0;
uniform float touche = 0.0;         // le rayon du phare la frappe
varying vec3 w; varying vec3 nw;
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - origine;
	nw = mat3(MODEL_MATRIX) * NORMAL;
}
void fragment() {
	float pres = -VERTEX.z;
	if (pres < 9.0 && trame(FRAGCOORD.xy) > smoothstep(5.0, 9.0, pres)) discard;
	vec2 m = vec2((UV.x - 0.5) * large, UV.y * haut);              // mètres sur le panneau
	float dent = texture(bruit, vec2(UV.x * 1.7 + graine, graine)).g;
	float dent2 = texture(bruit, vec2(UV.x * 6.0 + graine, 0.5)).b;
	if (casse > 0.0 && m.y > casse + (dent - 0.5) * 7.0 + (dent2 - 0.5) * 2.2) discard;
	vec2 centre = m - vec2(0.0, haut * 0.42);
	float oeil = length(centre);
	float r_oeil = min(large * 0.46, haut * 0.24);
	float x = oeil < r_oeil ? oeil / 0.34 : abs(centre.y) / 0.40;      // l'oeil-de-boeuf, puis les prismes couchés
	float aa = fwidth(x);
	float dentelure = mix(fract(x), 0.5, clamp(aa * 1.3 - 0.3, 0.0, 1.0));
	float arete = 1.0 - smoothstep(0.0, 0.14 + aa, min(fract(x), 1.0 - fract(x)));
	vec3 v = normalize(w - (CAMERA_POSITION_WORLD - origine));
	vec3 n = normalize(nw);
	if (dot(n, v) > 0.0) n = -n;
	vec2 sens = oeil < r_oeil ? centre / max(oeil, 0.05) : vec2(0.0, sign(centre.y));
	vec3 tx = normalize(vec3(-n.z, 0.0, n.x));
	n = normalize(n + (tx * sens.x + vec3(0.0, sens.y, 0.0)) * (dentelure - 0.5) * 1.1);
	vec3 ref = reflect(v, n);
	float fres = pow(1.0 - max(dot(-v, n), 0.0), 2.5);
	vec3 c = EAU * (0.010 + 0.040 * dentelure) * (0.6 + 0.8 * texture(bruit, m * 0.09 + graine).r);
	c += (horizon_(ref) * 1.6 + EAU * 0.05) * (0.15 + 0.85 * fres);
	c += vec3(0.11, 0.22, 0.28) * arete * (0.04 + 0.55 * pow(max(dot(ref, LUNE), 0.0), 3.0));
	c += clarte() * pow(max(dot(ref, ASTRE), 0.0), 30.0) * 0.8;
	// seconde phase : le verre reste sombre et transparent, il prend la braise du feu qui monte derrière
	float al = 0.46 + arete * 0.3;
	if (humeur > 0.001) {
		c *= 1.0 - 0.72 * humeur;
		float court = 0.55 + 0.45 * sin(atan(w.x, w.z) * 9.0 - temps * 5.0 + m.y * 1.3 + graine * 17.0);
		if (foyer < 0.5) {
			float bas_ = exp(-max(m.y, 0.0) / 1.5);
			c += (vec3(0.42, 0.11, 0.010) * (0.08 + 0.45 * dentelure + 0.65 * arete) * bas_ * (0.45 + 0.8 * court)
					+ vec3(0.010, 0.013, 0.020) * arete) * humeur;
			al = mix(al, 0.40 + arete * 0.4, humeur);
		} else {                                        // la lentille du plafond : un foyer ambré, ramassé
			float k = exp(-pow((UV.y - 0.45) * 4.6, 2.0));
			c = mix(c, vec3(0.90, 0.43, 0.08) * (0.16 + 0.55 * dentelure + 0.55 * arete) * (0.7 + 0.4 * court), k * humeur);
			al = mix(al, 0.92, k * humeur);
		}
	}
	c += OR * touche * (exp(-pow((m.y - 0.6) * 0.8, 2.0)) * 2.5 + 0.25 * arete);
	ALBEDO = c;
	ALPHA = clamp(al + touche * 0.3, 0.0, 1.0);
}
