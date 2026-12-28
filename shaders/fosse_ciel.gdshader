// Ciel d'or sale : strates de fumée de fonderie, soleil voilé ; la nuit, une bande de braise reste derrière les acteurs.
shader_type sky;
render_mode use_half_res_pass;
#include "res://shaders/fosse_commun.gdshaderinc"
vec3 ciel(vec3 d) {
	float el = max(d.y, 0.0);
	vec2 q = normalize(d.xz + vec2(1e-5, 0.0));
	float s = max(dot(q, normalize(SOLEIL.xz)), 0.0);
	vec2 p = d.xz / (el + 0.16);
	float a = textureLod(bruit, p * vec2(0.045, 0.10) + temps * vec2(0.0016, 0.0004), 0.0).r;
	float b = textureLod(bruit, p * vec2(0.13, 0.27) + a * 0.35 - temps * 0.002, 0.0).g;
	float fumee = smoothstep(0.40, 0.66, a * 0.66 + b * 0.34);
	float st = textureLod(bruit, vec2(q.x * 0.40 + q.y * 0.23, el * 3.3 + a * 0.30), 0.0).r;
	float strate = smoothstep(0.44, 0.64, st);
	vec3 horizon = mix(mix(vec3(0.48, 0.25, 0.070), vec3(1.65, 0.90, 0.24), s * s * s), mix(vec3(0.55, 0.180, 0.050), vec3(0.95, 0.30, 0.045), s * s * s), humeur);
	vec3 milieu = mix(mix(vec3(0.135, 0.078, 0.036), vec3(0.45, 0.21, 0.048), s * s), vec3(0.028, 0.011, 0.016), humeur);
	vec3 zenith = mix(vec3(0.028, 0.022, 0.020), vec3(0.0030, 0.0024, 0.0065), humeur);
	vec3 c = mix(horizon, milieu, smoothstep(0.02, mix(0.22, 0.23, humeur), el + (b - 0.5) * 0.06));
	c = mix(c, zenith, smoothstep(0.16, 0.60, el));
	// les fumées : sombres, à ventre doré
	vec3 noir = mix(vec3(0.040, 0.025, 0.016), vec3(0.006, 0.003, 0.006), humeur);
	c = mix(c, noir, fumee * smoothstep(0.05, 0.22, el) * 0.82);
	float ventre = clamp((fumee - smoothstep(0.40, 0.66, textureLod(bruit, p * 0.92 * vec2(0.045, 0.10) + temps * vec2(0.0016, 0.0004), 0.0).r * 0.66 + b * 0.34)) * 2.5, 0.0, 1.0);
	c += mix(vec3(0.55, 0.30, 0.08), vec3(0.22, 0.055, 0.010), humeur) * ventre * (0.15 + s * s) * exp(-el * 3.0);
	c += mix(vec3(0.10, 0.030, 0.018), vec3(0.030, 0.008, 0.012), humeur) * (1.0 - s) * exp(-el * 9.0);
	c = mix(c, c * 0.45, strate * (1.0 - 0.55 * humeur) * smoothstep(0.015, 0.05, el) * (1.0 - smoothstep(0.10, 0.30, el)));
	// le soleil, large et voilé
	float ss = max(dot(d, SOLEIL), 0.0);
	vec3 or_ = mix(vec3(1.0, 0.60, 0.20), vec3(0.55, 0.15, 0.022), humeur);
	c += or_ * (pow(ss, 30.0) * 0.55 + pow(ss, 260.0) * 1.5) * (1.0 - 0.45 * strate);
	c = mix(c, or_ * 3.2, smoothstep(0.99945, 0.99975, ss) * (1.0 - 0.6 * strate) * (1.0 - humeur));
	return c;
}
void sky() {
	if (AT_CUBEMAP_PASS) COLOR = ciel(normalize(EYEDIR));
	else if (AT_HALF_RES_PASS) COLOR = ciel(normalize(EYEDIR));
	else COLOR = HALF_RES_COLOR.rgb;
}
