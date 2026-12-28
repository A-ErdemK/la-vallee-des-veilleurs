// Ciel de nuit bleu profond, horizon pâle, lune basse ; à la seconde phase elle se voile.
shader_type sky;
render_mode use_half_res_pass;
#include "res://shaders/ronde_commun.gdshaderinc"
vec3 ciel(vec3 d) {
	float el = max(d.y, 0.0);
	vec2 p = d.xz / (el + 0.25);
	float a = textureLod(bruit, p * 0.070 + temps * vec2(0.0025, 0.0008), 0.0).r;
	float b = textureLod(bruit, p * 0.190 + a * 0.15 - temps * 0.0022, 0.0).g;
	float nuage = smoothstep(0.46, 0.72, a * 0.6 + b * 0.4);
	vec3 horizon = brume_teinte(d) * 1.12;
	vec3 haut = mix(vec3(0.003, 0.008, 0.036), vec3(0.002, 0.005, 0.026), humeur);
	vec3 c = mix(horizon, haut, smoothstep(0.02, 0.60, el));
	c = mix(c, c * 0.55 + vec3(0.012, 0.025, 0.070) * (1.0 - humeur * 0.6), nuage * smoothstep(0.05, 0.25, el));
	float cosl = dot(d, ASTRE);
	float ang = acos(clamp(cosl, -1.0, 1.0));
	float voile = humeur * (0.55 + 0.45 * nuage);
	float disque = 1.0 - smoothstep(0.052, 0.057, ang);
	float mers = textureLod(bruit, d.xy * 7.0, 0.0).g;
	vec3 lune = vec3(0.80, 0.90, 1.12) * (0.72 + 0.5 * mers);
	c = mix(c, lune, disque * (1.0 - nuage * 0.35) * (1.0 - voile * 0.96));
	c += vec3(0.20, 0.34, 0.66) * (exp(-ang * 9.0) * 0.9 + exp(-ang * 2.6) * 0.20) * (1.0 - voile * 0.85) * (0.7 + 0.6 * nuage);
	vec3 g = floor(d * 430.0);
	float e = fract(sin(dot(g, vec3(127.1, 311.7, 74.7))) * 43758.5);
	c += vec3(0.5, 0.65, 0.9) * step(0.9986, e) * smoothstep(0.15, 0.40, el) * (1.0 - nuage) * (1.0 - humeur);
	return c;
}
void sky() {
	if (AT_HALF_RES_PASS || AT_CUBEMAP_PASS) COLOR = ciel(normalize(EYEDIR));
	else COLOR = HALF_RES_COLOR.rgb;
}
