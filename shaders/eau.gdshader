shader_type spatial;
render_mode specular_schlick_ggx, cull_disabled;
#include "commun.gdshaderinc"
uniform sampler2D relief : filter_linear, repeat_disable; uniform float taille = 320.0;
uniform vec3 horizon : source_color = vec3(0.9, 0.6, 0.4); uniform vec3 zenith : source_color = vec3(0.3, 0.45, 0.6);
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float fond = w.y - texture(relief, (w.xz / taille + 0.5) * (256.0 / 257.0) + 0.5 / 257.0).r; vec2 p = w.xz;
	float dv = distance(CAMERA_POSITION_WORLD, w); vec2 u1 = p * 0.0115 + TIME * vec2(0.0052, 0.0031), u2 = vec2(p.y, -p.x) * 0.0290 + TIME * vec2(-0.0085, 0.0062);      // deux lectures : la houle, puis les rides ; chaque canal est un bruit à part, leur écart tient lieu de pente
	vec4 h1 = texture(bruit, u1), h2 = texture(bruit, u2); vec2 g = (h1.rg - 0.5) * 0.050 + (h2.rg - 0.5) * 0.11 * smoothstep(90.0, 12.0, dv);
	if (dv < 70.0) {                                                       // près de l'œil : de vraies vaguelettes croisées, à crêtes, que le bruit tord pour qu'aucune ne se répète
		vec2 q = p + (h2.rg - 0.5) * 1.3 + (h1.gb - 0.5) * 2.2; float t = TIME, rafale = 0.55 + 0.9 * h1.b; vec2 v = vec2(0.0);
		v += vec2(0.80, 0.60) * cos(dot(q, vec2(0.80, 0.60)) * 2.3 + t * 1.9) * 0.042; v += vec2(-0.45, 0.89) * cos(dot(q, vec2(-0.45, 0.89)) * 3.1 - t * 2.2) * 0.038;
		if (dv < 36.0) { float k = smoothstep(36.0, 14.0, dv); v += vec2(0.98, -0.20) * cos(dot(q, vec2(0.98, -0.20)) * 5.3 + t * 3.0) * 0.050 * k; v += vec2(0.30, 0.95) * cos(dot(q, vec2(0.30, 0.95)) * 6.9 + t * 3.5) * 0.046 * k; }
		if (dv < 16.0) { float k = smoothstep(16.0, 5.0, dv); v += vec2(-0.75, 0.66) * cos(dot(q, vec2(-0.75, 0.66)) * 11.7 - t * 4.6) * 0.050 * k; v += vec2(0.62, 0.78) * cos(dot(q, vec2(0.62, 0.78)) * 15.3 + t * 5.2) * 0.042 * k; }
		g += v * rafale * smoothstep(70.0, 20.0, dv);
	}
	vec3 n = normalize(vec3(g.x, 1.0, g.y)), V = normalize(CAMERA_POSITION_WORLD - w), R = reflect(-V, n);
	float fr = 0.04 + 0.90 * pow(1.0 - max(dot(n, V), 0.0), 5.0);
	float loin = distance(CAMERA_POSITION_WORLD, w), gros = vn(p * 0.21 + 3.0), creux = fond + (gros - 0.5) * 1.3;
	vec3 eau = mix(L(vec3(0.33, 0.37, 0.31)), L(vec3(0.15, 0.22, 0.22)), smoothstep(0.2, 1.3, creux)); eau = mix(eau, L(vec3(0.06, 0.11, 0.13)), smoothstep(1.3, 3.6, creux));
	vec2 vent = vec2(dot(p, vec2(0.89, 0.45)), dot(p, vec2(-0.45, 0.89))); float risee = smoothstep(0.47, 0.60, vn(vec2(vent.x * 0.16 - TIME * 0.42, vent.y * 0.075) + 7.0) * 0.72 + vn(vec2(vent.x * 0.9 - TIME * 1.1, vent.y * 0.30)) * 0.28);   // la risée glisse sur le lac
	eau = mix(eau, eau * 1.15 + L(vec3(0.04, 0.05, 0.055)), risee * 0.62 * smoothstep(0.5, 1.8, fond)); vec2 kp = p * 1.25 + (vec2(vn(p * 0.9 + TIME * 0.5), vn(p * 0.9 + 20.0 - TIME * 0.45)) - 0.5) * 1.5; float cau = smoothstep(0.075, 0.015, abs(vn(kp * 1.6) - 0.5)) * smoothstep(1.9, 0.5, fond) * smoothstep(0.08, 0.4, fond) * smoothstep(60.0, 25.0, loin);
	eau += L(vec3(0.60, 0.62, 0.50)) * cau * 0.10; eau *= mix(1.0, 0.30, heure);
	vec3 ciel = mix(horizon, zenith, smoothstep(0.0, 0.55, R.y));
	float mir = 0.0, ml = 0.0;                                              // le miroir : on suit le rayon réfléchi au-dessus du relief, et ce qu'il touche se peint dans l'eau
	if (dv < 170.0) { vec2 rd = R.xz / max(length(R.xz), 0.001); float mo = R.y / max(length(R.xz), 0.001), pas = 3.0 + 3.0 * h1.a;
		for (int i = 0; i < 6; i++) { vec2 m = p + rd * pas; float ht = texture(relief, (m / taille + 0.5) * (256.0 / 257.0) + 0.5 / 257.0).r; ht += 2.4 * smoothstep(5.0, 7.0, ht); float o = smoothstep(-0.2, 0.5 + 0.05 * pas, ht - w.y - mo * pas); if (o > mir) { mir = o; ml = pas; } pas *= 1.85; } }
	vec3 terre_m = mix(L(vec3(0.17, 0.18, 0.13)) * mix(1.0, 0.30, heure), horizon * 0.62, smoothstep(12.0, 110.0, ml)); ciel = mix(ciel, terre_m, mir * smoothstep(170.0, 110.0, dv) * 0.92);
	ciel *= mix(vec3(0.80, 0.90, 0.94), vec3(1.0), fr * 0.6);
	float bord = smoothstep(0.62 + 0.16 * sin(TIME * 1.1 + vn(p * 0.8) * 8.0), 0.0, fond - vn(p * 2.1 + TIME * 0.2) * 0.28);
	float ecume = smoothstep(0.45, 0.6, bord) * step(0.0, fond);
	float rond = length(p - joueur.xz); ecume = max(ecume, smoothstep(0.10, 0.0, abs(fract(rond * 0.9 - TIME * 1.3) - 0.5)) * smoothstep(2.6, 0.4, rond) * step(joueur.y, w.y + 0.2) * 0.6);
	ALBEDO = mix(eau, vec3(0.55, 0.58, 0.56), ecume) * 0.36; EMISSION = ciel * fr * 0.92 + eau * 0.55 * (1.0 - fr);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); ROUGHNESS = 0.14; SPECULAR = 0.5; ALPHA = clamp(smoothstep(0.0, 1.4, fond) * 0.72 + fr * 0.6 + ecume + 0.30, 0.0, 1.0);
}
