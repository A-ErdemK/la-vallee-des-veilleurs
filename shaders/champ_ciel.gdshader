// Front d'orage : encre et ardoise, ventres sombres, et une seule déchirure basse, blanc-or, derrière la moissonneuse.
shader_type sky;
render_mode use_half_res_pass;
#include "res://shaders/champ_commun.gdshaderinc"
uniform float eclair_az = 0.6;
const float AZ = -0.20;
float amas(vec2 p) {
	float a = textureLod(bruit, p * vec2(0.030, 0.052), 0.0).r;
	float b = textureLod(bruit, p * vec2(0.075, 0.125) + a * 0.30, 0.0).g;
	float c = textureLod(bruit, p * 0.26 + b * 0.18, 0.0).b;
	return smoothstep(0.31, 0.62, a * 0.64 + b * 0.29 + c * 0.07);
}
vec3 ciel(vec3 d) {
	float el = max(d.y, 0.0);
	float az = atan(d.x, -d.z);
	float da = mod(az - AZ + PI, TAU) - PI;
	vec2 derive = vec2(1.0, 0.35) * temps * 0.02 * (1.0 + 3.0 * humeur);
	vec2 p = d.xz / (el + 0.11);
	float n = amas(p + derive);
	float dessous = amas(d.xz / (max(el - 0.022, 0.0) + 0.11) + derive);
	// les nuages : masses presque noires, trouées d'ardoise, liseré sur les ventres
	vec3 trou = mix(vec3(0.042, 0.064, 0.096), vec3(0.004, 0.007, 0.018), smoothstep(0.03, 0.42, el));
	vec3 masse = mix(vec3(0.013, 0.019, 0.032), vec3(0.0008, 0.0013, 0.0038), smoothstep(0.03, 0.36, el));
	vec3 c = mix(trou, masse, n);
	float pres = exp(-da * da * 1.3) * exp(-el * 4.5);
	float ventre = clamp((n - dessous) * 2.2, 0.0, 1.0);
	c += (vec3(0.36, 0.24, 0.115) * pres + vec3(0.012, 0.019, 0.033) * (1.0 - pres) * exp(-el * 1.5)) * ventre;
	// le front : un mur de nuages en rouleau, au bord déchiqueté, posé sur la lumière
	vec2 q = normalize(d.xz + vec2(1e-5, 0.0));
	float b1 = textureLod(bruit, q * 0.23 + temps * 0.0015, 0.0).r;
	float b2 = textureLod(bruit, q * 0.85 + vec2(el * 0.9, -temps * 0.004), 0.0).g;
	float lev = 0.165 + (b1 - 0.5) * 0.20 + (b2 - 0.5) * 0.11 - humeur * 0.075;
	float mur = smoothstep(lev - 0.030, lev + 0.060, el) * (1.0 - smoothstep(lev + 0.09, lev + 0.30, el));
	float raie = smoothstep(0.38, 0.66, textureLod(bruit, q * 0.30 + vec2(0.0, el * 2.6 + b2 * 0.35), 0.0).r);
	c = mix(c, mix(vec3(0.0016, 0.0024, 0.0055), vec3(0.014, 0.022, 0.038), raie * raie), mur * 0.96);
	float lis = (el - lev - 0.010) / (0.022 + 0.030 * b2);
	c += smoothstep(0.30, 0.62, raie * 0.4 + b2 * 0.6) * mix(vec3(0.006, 0.009, 0.017), vec3(0.24, 0.16, 0.075) * (1.0 - 0.9 * humeur), exp(-da * da * 1.6)) * exp(-lis * lis);
	// la déchirure
	float ouvert = 1.0 - humeur;
	float g1 = textureLod(bruit, vec2(az * 0.55, el * 1.4) + derive.x * 0.02, 0.0).g;
	float g2 = textureLod(bruit, vec2(az * 2.1, el * 5.0) + 0.4, 0.0).b;
	float bas = 0.022 + humeur * 0.012 + (g2 - 0.5) * 0.010;
	float haut = 0.034 + humeur * 0.020 + ouvert * (0.135 * exp(-da * da * 3.2) + (g1 - 0.5) * 0.11 + (g2 - 0.5) * 0.040);
	float large = smoothstep(1.15, 0.25, abs(da + (g1 - 0.5) * 0.5));
	float t = smoothstep(bas - 0.005, bas + 0.008, el) * (1.0 - smoothstep(haut - 0.012, haut + 0.010, el)) * large;
	float lames = smoothstep(0.52, 0.66, textureLod(bruit, vec2(az * 0.5, el * 9.0 + g1 * 0.4), 0.0).r);
	t *= 1.0 - 0.80 * lames * smoothstep(0.025, 0.06, el);
	vec3 or_pale = mix(vec3(0.90, 0.56, 0.24), vec3(2.9, 2.45, 1.70), exp(-da * da * 7.0) * (1.0 - smoothstep(0.0, haut, el) * 0.6));
	c += vec3(0.20, 0.13, 0.060) * exp(-da * da * 2.5) * exp(-max(el - haut, 0.0) * 13.0) * ouvert;
	c = mix(c, mix(vec3(0.34, 0.46, 0.72) * exp(-da * da * 2.0) + vec3(0.04, 0.06, 0.11), or_pale, ouvert), t);
	// la nuit qui tombe
	c = mix(c, mix(vec3(0.0010, 0.0014, 0.0026), vec3(0.030, 0.036, 0.048), (1.0 - n) * (1.0 - 0.55 * smoothstep(0.1, 0.7, el))) + vec3(0.040, 0.046, 0.056) * ventre * exp(-el * 1.6) + c * 0.45, humeur * (1.0 - t));      // l'orage est d'ardoise, pas de bleu : les masses gardent leurs ventres
	// les éclairs muets, loin derrière les collines
	float e = mod(az - eclair_az + PI, TAU) - PI;
	c += vec3(0.30, 0.38, 0.62) * eclair * exp(-e * e * 5.0) * exp(-el * 7.0) * (0.25 + 1.3 * ventre + 0.5 * (1.0 - n));
	return c;
}
void sky() {
	if (AT_CUBEMAP_PASS) COLOR = ciel(normalize(EYEDIR));
	else if (AT_HALF_RES_PASS) COLOR = ciel(normalize(EYEDIR));
	else COLOR = HALF_RES_COLOR.rgb;
}
