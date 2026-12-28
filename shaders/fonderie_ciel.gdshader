// Ciel de cendre : des nuages lourds, une bande claire à l'horizon pour que les silhouettes s'y détachent.
shader_type sky;
render_mode use_half_res_pass;
#include "res://shaders/fonderie_commun.gdshaderinc"
vec3 ciel(vec3 d) {
	float el = max(d.y, 0.0);
	vec2 p = d.xz / (el + 0.20);
	float a = textureLod(bruit, p * 0.060 + temps * vec2(0.0022, 0.0009), 0.0).r;
	float b = textureLod(bruit, p * 0.150 + a * 0.18 - temps * 0.0028, 0.0).g;
	float e = textureLod(bruit, p * 0.45 + b * 0.12, 0.0).b;
	float nuage = smoothstep(0.34, 0.68, a * 0.55 + b * 0.33 + e * 0.12);
	float s = pow(max(dot(normalize(d.xz + vec2(1e-5)), vec2(0.0, -1.0)), 0.0), 3.0);
	vec3 horizon = mix(mix(vec3(0.135, 0.170, 0.235), vec3(0.235, 0.295, 0.400), s), mix(vec3(0.125, 0.052, 0.028), vec3(0.190, 0.085, 0.052), s), humeur);
	vec3 haut = mix(vec3(0.028, 0.042, 0.074), vec3(0.0055, 0.0045, 0.0060), humeur);
	vec3 c = mix(horizon, haut, smoothstep(0.03, 0.46, el + (b - 0.5) * 0.10));
	c *= mix(1.0, 0.42 + 0.50 * e, nuage * smoothstep(0.06, 0.20, el));
	float trou = clamp((0.42 - a * 0.55 - b * 0.45) * 5.0, 0.0, 1.0);
	c += mix(vec3(0.13, 0.18, 0.27), vec3(0.06, 0.020, 0.008), humeur) * trou * smoothstep(0.10, 0.25, el) * (1.0 - smoothstep(0.55, 0.9, el));
	// la fumée bleutée qui sort du fourneau
	vec3 axe = normalize(vec3(0.02, 0.66, -0.75));
	c += GAZ * pow(max(dot(d, axe), 0.0), 60.0) * (0.3 + e) * mix(0.035, 0.03, humeur);
	return c;
}
void sky() {
	if (AT_HALF_RES_PASS || AT_CUBEMAP_PASS) COLOR = ciel(normalize(EYEDIR));
	else COLOR = HALF_RES_COLOR.rgb;
}
