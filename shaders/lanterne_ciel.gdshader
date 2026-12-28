// Au-dessus des nuages : la nuit, la lune, la mer de nuages sous l'horizon, cinq feux très loin ; puis l'aube.
shader_type sky;
render_mode use_half_res_pass;
#include "res://shaders/lanterne_commun.gdshaderinc"
vec3 ciel(vec3 d) {
	vec3 h = horizon_(d);
	vec3 zenith = mix(vec3(0.0008, 0.0016, 0.0070), vec3(0.070, 0.085, 0.220), aube);
	vec3 c = mix(h, zenith, smoothstep(0.0, mix(0.45, 0.60, aube), d.y));
	float cosl = dot(d, ASTRE);
	float ang = acos(clamp(cosl, -1.0, 1.0));
	vec3 g = floor(d * 420.0);
	float e = fract(sin(dot(g, vec3(127.1, 311.7, 74.7))) * 43758.5);
	c += vec3(0.55, 0.70, 0.95) * step(0.9985, e) * smoothstep(0.05, 0.3, d.y) * (1.0 - aube);
	float mers = textureLod(bruit, d.xy * 7.0, 0.0).g;
	c = mix(c, vec3(0.85, 0.95, 1.15) * (0.7 + 0.55 * mers), (1.0 - smoothstep(0.040, 0.044, ang)) * (1.0 - aube));
	c += vec3(0.20, 0.34, 0.62) * (exp(-ang * 10.0) * 0.7 + exp(-ang * 2.8) * 0.08) * (1.0 - aube);
	c += vec3(1.6, 0.85, 0.40) * pow(max(dot(d, normalize(vec3(0.55, 0.03, -0.835))), 0.0), 60.0) * aube * 1.4;
	// dehors, très loin en bas : la mer de nuages sous la lune, les crêtes, et la vallée où brûlent les cinq feux
	if (d.y < 0.115) {
		float az = atan(d.x, -d.z);
		float s = pow(max(dot(normalize(d.xz + vec2(1e-5)), normalize(ASTRE.xz)), 0.0), 2.0);
		vec3 clair = mix(mix(vec3(0.014, 0.022, 0.040), vec3(0.085, 0.130, 0.215), s), vec3(1.05, 0.55, 0.36), aube);
		vec3 sombre = mix(vec3(0.0016, 0.0026, 0.0055), vec3(0.16, 0.08, 0.12), aube);
		float m1 = textureLod(bruit, vec2(az * 0.55 + temps * 0.0012, d.y * 3.2), 0.0).r;
		float m2 = textureLod(bruit, vec2(az * 1.9, d.y * 9.0), 0.0).g;
		float bande = smoothstep(0.035, 0.010, abs(d.y - 0.092 - (m1 - 0.5) * 0.05)) * smoothstep(0.35, 0.65, m2 * 0.5 + m1 * 0.5);
		c = mix(c, clair * (0.6 + 0.9 * m2), bande);                                   // la mer de nuages, là-bas
		float crete = 0.066 + (textureLod(bruit, vec2(az * 0.42, 0.21), 0.0).a - 0.5) * 0.055 + (textureLod(bruit, vec2(az * 2.3, 0.63), 0.0).b - 0.5) * 0.012;
		float val = smoothstep(crete + 0.002, crete - 0.002, d.y);
		vec3 fond = sombre * (0.7 + m2) + clair * 0.10 * smoothstep(0.45, 0.75, m1 * 0.6 + m2 * 0.4) * smoothstep(-0.05, 0.02, d.y);
		c = mix(c, fond, val);
		for (int i = 0; i < 5; i++) {
			float fa = i == 0 ? -0.86 : (i == 1 ? -0.50 : (i == 2 ? -0.22 : (i == 3 ? 0.30 : 0.66)));
			float fh = i == 0 ? 0.030 : (i == 1 ? 0.046 : (i == 2 ? 0.020 : (i == 3 ? 0.038 : 0.026)));
			vec2 e = vec2(atan(sin(az - fa), cos(az - fa)), (d.y - fh) * 1.6);
			float df = length(e);
			float bat = 0.82 + 0.12 * sin(temps * 7.0 + float(i) * 2.0) + 0.06 * sin(temps * 17.0 + float(i));
			c += vec3(3.4, 1.35, 0.30) * bat * (1.0 - smoothstep(0.0055, 0.0090, df)) * (1.0 - aube * 0.6);
			c += vec3(1.0, 0.34, 0.06) * bat * (exp(-df * 75.0) * 0.55 + exp(-length(e * vec2(1.0, 3.5)) * 22.0) * 0.09) * (1.0 - aube * 0.8);
		}
	}
	return c;
}
void sky() {
	if (AT_CUBEMAP_PASS) COLOR = vec3(0.01, 0.015, 0.03);      // aucune surface ne lit le ciel
	else if (AT_HALF_RES_PASS) COLOR = ciel(normalize(EYEDIR));
	else COLOR = HALF_RES_COLOR.rgb;
}
