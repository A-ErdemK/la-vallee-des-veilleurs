// Les hautes vitres : montants en losange, verres fêlés ; à la seconde phase ils prennent l'or blanc.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/lanterne_commun.gdshaderinc"
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - origine; }
void fragment() {
	float pres = -VERTEX.z;
	if (pres < 9.0 && trame(FRAGCOORD.xy) > smoothstep(5.0, 9.0, pres)) discard;
	float u = atan(w.x, w.z) * 35.0;                              // mètres le long du mur
	vec2 q = vec2(u + w.y, u - w.y) / 3.2;
	vec2 f = abs(fract(q) - 0.5);
	float bord = 0.5 - max(f.x, f.y);
	float aa = fwidth(q.x) + 0.002;
	float plomb = 1.0 - smoothstep(0.030, 0.030 + aa, bord);
	float h = fract(sin(dot(floor(q), vec2(127.1, 311.7))) * 43758.5);
	float rail = 1.0 - smoothstep(0.14, 0.14 + aa * 3.0, abs(fract(w.y / 7.0 + 0.5) - 0.5) * 7.0);
	float bas = 1.0 - smoothstep(1.1, 1.1 + aa * 3.0, w.y);
	float angle = atan(w.x, w.z);
	// les vitres manquantes : trois trouées, carreau par carreau
	vec2 cel = (floor(q) + 0.5) * 3.2;
	vec2 milieu = vec2((cel.x + cel.y) * 0.5, (cel.x - cel.y) * 0.5);       // (u, y) du centre du carreau
	float manque = 0.0, autour = 0.0;
	for (int i = 0; i < 3; i++) {
		float an = i == 0 ? -2.70 : (i == 1 ? 3.02 : 1.05);
		vec2 e = vec2(atan(sin(milieu.x / 35.0 - an), cos(milieu.x / 35.0 - an)) * 35.0, milieu.y - (i == 1 ? 9.5 : 5.0));
		float loin_trou = length(e / vec2(3.6, 4.4)) + (h - 0.5) * 0.7;
		manque = max(manque, step(loin_trou, 1.0));
		autour = max(autour, step(loin_trou, 1.55));
	}
	// quatre grandes fêlures, chacune la sienne : des rayons brisés depuis le point d'impact et deux cercles en éclats
	float felure = 0.0;
	for (int i = 0; i < 4; i++) {
		float an = i == 0 ? 2.62 : (i == 1 ? -2.36 : (i == 2 ? 1.75 : -1.15));
		float yc = i == 0 ? 6.5 : (i == 1 ? 11.0 : (i == 2 ? 8.0 : 5.0));
		vec2 e = vec2(atan(sin(angle - an), cos(angle - an)) * 35.0, w.y - yc);
		float d = length(e), portee = 3.2 + float(i) * 0.9;
		if (d > portee) continue;
		float th = atan(e.y, e.x) + (texture(bruit, vec2(d * 0.11, float(i) * 0.31)).g - 0.5) * 0.9;
		float nb = 7.0 + float(i);
		float k = th / 6.28318 * nb + float(i) * 0.37;
		float hr = fract(sin(floor(k + 0.5) * 91.7 + float(i) * 13.0) * 43758.5);
		float ecart = abs(fract(k + 0.5) - 0.5) / nb * 6.28318 * d;
		float ep = 0.010 + aa * 0.55;
		felure = max(felure, (1.0 - smoothstep(ep, ep * 2.2, ecart)) * (1.0 - smoothstep(portee * (0.45 + 0.55 * hr) - 0.3, portee * (0.45 + 0.55 * hr), d)));
		float cercle = abs(d - (0.8 + float(i) * 0.2) - hr * 0.7);
		cercle = min(cercle, abs(d - 2.0 - hr * 1.1) + step(0.55, hr) * 9.0);
		felure = max(felure, 1.0 - smoothstep(ep, ep * 2.2, cercle));
	}
	vec3 v = normalize(w - (CAMERA_POSITION_WORLD - origine));
	float lune = pow(max(dot(v, ASTRE), 0.0), 8.0);
	vec3 verre = EAU * 0.05 + horizon_(v) * 0.20;
	float al = 0.04 + 0.04 * step(0.7, fract(h * 7.3));
	// les dents de verre restées dans les carreaux voisins du trou
	float dents = autour * (1.0 - manque) * step(bord, 0.22 * smoothstep(0.50, 0.75, texture(bruit, q * 1.3).b)) * step(0.45, fract(h * 11.0));
	felure = max(felure, dents * 0.8) * (1.0 - manque);
	verre += (horizon_(v) * 2.0 + vec3(0.12, 0.20, 0.28) * (0.3 + lune)) * felure * 0.8;
	al = max(al, felure * 0.55);
	al *= 1.0 - manque;
	float fer = max(max(plomb * (1.0 - manque * step(0.5, fract(h * 29.0))), rail), bas);
	vec3 metal = vec3(0.006, 0.008, 0.010) * (1.0 + lune * 2.0);
	// seconde phase : la nuit reste derrière ; le feu monte du bas du vitrage, la fumée au-dessus
	if (humeur > 0.001) {
		// le feu : un foyer clair au ras du sol, des langues fondues qui rougissent, puis la fumée noire ; jamais plus haut que la taille du colosse
		float n1 = texture(bruit, vec2(u * 0.021, temps * 0.11)).r;
		float n2 = texture(bruit, vec2(u * 0.060, 0.4 + temps * 0.21)).g;
		float langue = smoothstep(0.30, 0.74, n1 * 0.6 + n2 * 0.4);
		float H = (1.5 + 4.0 * langue * langue) * humeur;
		vec2 q2 = vec2(u * 0.085 + sin(w.y * 0.9 - temps * 3.2 + u * 0.3) * 0.030, w.y * 0.060 - temps * 0.42);
		float turb = texture(bruit, q2).b * 0.66 + texture(bruit, q2 * 2.1 + 0.3).a * 0.34;
		float haut = max(w.y - 0.7, 0.0) / max(H, 0.1);                     // 0 au foyer, 1 à la pointe
		float f = 1.0 - haut + (turb - 0.5) * (0.5 + 1.1 * min(haut, 1.0));
		float corps = smoothstep(0.0, 0.95, f); corps *= corps * humeur;     // bord fondu, aucune découpe
		float t_ = clamp(f * 0.85 + (turb - 0.5) * 0.5, 0.0, 1.0);
		vec3 flamme = mix(vec3(0.030, 0.0025, 0.0008), vec3(0.34, 0.040, 0.003), smoothstep(0.05, 0.50, t_));
		flamme = mix(flamme, vec3(0.86, 0.23, 0.020), smoothstep(0.42, 0.80, t_));
		flamme = mix(flamme, vec3(1.30, 0.68, 0.20), smoothstep(0.78, 1.08, t_) * (1.0 - smoothstep(0.0, 0.55, haut)));
		float fumee = smoothstep(0.32, 0.66, texture(bruit, vec2(u * 0.040, w.y * 0.045 - temps * 0.10)).r * 0.6 + turb * 0.4)
				* smoothstep(H * 0.45, H * 1.2, w.y) * (1.0 - smoothstep(H + 3.0, H + 10.0, w.y)) * humeur;
		float braise = exp(-max(w.y - 0.8, 0.0) * 0.55);
		verre += vec3(0.16, 0.030, 0.002) * braise * humeur * (0.3 + 1.2 * texture(bruit, q * 0.23).g) * (1.0 - manque);
		verre = mix(verre, vec3(0.0050, 0.0050, 0.0065), fumee * 0.9);
		al = mix(al, 0.80, fumee * 0.9);
		al = max(al, 0.40 * braise * humeur * (1.0 - manque));
		verre = mix(verre, flamme, corps);
		al = mix(al, 0.95, corps);
		float chaud = humeur * braise * 0.8;
		verre = mix(verre, vec3(0.95, 0.24, 0.022) * (0.7 + 0.5 * turb), felure * chaud);      // les cassures incandescentes, au ras du feu
		al = max(al, felure * chaud * 0.95);
		metal += vec3(0.30, 0.055, 0.004) * humeur * braise * (0.15 + 1.1 * texture(bruit, vec2(u * 0.21, w.y * 0.21 - temps * 0.5)).a);
	}
	ALBEDO = mix(verre, metal, fer);
	ALPHA = clamp(max(al, fer) * smoothstep(21.0, 17.0, w.y - (h - 0.5) * 2.0) , 0.0, 1.0);
}
