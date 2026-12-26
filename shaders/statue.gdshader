shader_type spatial;
render_mode specular_disabled;
#include "commun.gdshaderinc"
#include "loin.gdshaderinc"
#include "peinture.gdshaderinc"
// la pierre des Veilleurs. COLOR : r creux/arête, g ombre de contact, b braise. Aucune texture : tout est peint ici, à la touche
uniform bool ouvre = true; uniform vec3 clair : source_color = vec3(0.93, 0.83, 0.70); uniform vec3 fonce : source_color = vec3(0.50, 0.43, 0.47); uniform float mousse = 1.0; uniform float seuil = 0.62; uniform bool encre = false;      // encre : un rocher nu, peint à plat et repris à la plume
varying vec3 w; varying vec3 wn; varying vec2 f; varying float feu_; varying vec3 lj;
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); f = feux(w); lj = eclaire(jour(w, 1.0), distance(w, CAMERA_POSITION_WORLD));
	float n = smoothstep(2.0, 26.0, feu0.w) + smoothstep(2.0, 26.0, feu1.w) + smoothstep(2.0, 26.0, feu2.w) + smoothstep(2.0, 26.0, feu3.w) + smoothstep(2.0, 26.0, feu4.w); vec3 o = MODEL_MATRIX[3].xyz;
	feu_ = max(max(clamp(f.y * 1.6, 0.0, 1.0), 0.07 * n), 0.75 * smoothstep(5.5, 2.0, distance(joueur.xz, o.xz)) * smoothstep(6.0, 3.0, abs(joueur.y - o.y)));      // elle se réveille au passage du veilleur, et pour de bon quand son feu brûle
}
void fragment() {
	if (ouvre) {
		vec3 h = joueur + vec3(0.0, 1.1, 0.0) - CAMERA_POSITION_WORLD, q = w - CAMERA_POSITION_WORLD; float lh = length(h), k = dot(q, h / lh), e = length(q - h / lh * k), v = (1.0 - smoothstep(0.55 + 1.35 * melee, 1.15 + 1.75 * melee, e)) * step(k, lh - 0.9 + 0.75 * melee) + (1.0 - smoothstep(0.8, 1.6, length(q)));
		ivec2 b = ivec2(FRAGCOORD.xy) % 4; float s = float((b.x * 5 + b.y * 9 + (b.x ^ b.y) * 3) % 16) / 16.0; if (v * 0.93 > s + 0.02) discard;
	}
	if (encre) {                                                            // trois aplats francs, un contour brisé, des fissures à la plume. Quatre lectures de bruit au lieu de cinq
		vec3 n = normalize(wn); vec2 lat = abs(n.y) > 0.72 ? w.xz : vec2(w.x + w.z * 0.8, w.y); float cr = COLOR.r;
		vec2 a = texture(bruit, (lat * vec2(0.42, 0.55) + n.xz * 1.7) * 0.015625).rg, b = texture(bruit, vec2(dot(lat, vec2(0.92, 0.39)) * 1.6, dot(lat, vec2(-0.39, 0.92)) * 6.5) * 0.015625).rg;      // a : les grandes taches ; b : la touche, couchée dans le sens du vent
		touche = b.r; float v = n.y * 0.42 + 0.46 + (a.r - 0.5) * 0.85 + (b.r - 0.5) * 0.30;
		vec3 c = v < 0.40 ? fonce * vec3(0.80, 0.76, 0.98) : (v < 0.70 ? mix(fonce, clair, 0.56) : clair * vec3(1.06, 1.04, 0.96)); c *= 0.93 + 0.14 * b.g;
		c = mix(c, min(clair * 1.32, vec3(1.0)), smoothstep(0.66, 0.74, cr + (b.r - 0.5) * 0.30) * 0.85);                                 // la craie, sur l'arête, posée puis lâchée
		float mo = n.y * 0.62 + a.g * 0.72 + (b.r - 0.5) * 0.26 - 0.28 * smoothstep(0.55, 0.9, cr); c = mix(c, b.r > 0.52 ? L(vec3(0.60, 0.60, 0.25)) : L(vec3(0.40, 0.46, 0.20)), step(seuil + 0.05, mo) * mousse);
		// la plume : elle suit les creux, court en fissures cassées, et cerne la forme d'un trait qui s'épaissit, maigrit et s'interrompt
		vec2 q = lat * 0.62 + (a - 0.5) * 1.5; float dr = distance(w, CAMERA_POSITION_WORLD), z1 = abs(fract(q.x * 0.55 + abs(fract(q.y * 0.9) - 0.5) * 0.62) - 0.5), z2 = abs(fract(q.y * 0.42 + abs(fract(q.x * 0.7 + 0.3) - 0.5) * 0.40) - 0.5);
		float tr = 0.006 + 0.016 * b.g + dr * 0.0011, fi = max(smoothstep(tr * 1.6, tr * 0.7, z1) * step(0.50, a.g), smoothstep(tr * 1.4, tr * 0.6, z2) * step(a.r, 0.47)) * smoothstep(34.0, 18.0, dr);
		float nv = abs(dot(NORMAL, VIEW)), px = nv / max(fwidth(nv), 1e-4), ce = smoothstep(4.4, 2.0, px / (0.35 + 1.9 * a.r)) * step(0.36, b.g) * smoothstep(0.42, 0.30, nv);
		c = mix(c, L(vec3(0.17, 0.11, 0.17)), max(max(fi * 0.86, ce * 0.92), smoothstep(0.34, 0.26, cr + (b.r - 0.5) * 0.12) * 0.88));
		c *= mix(vec3(0.46, 0.40, 0.60), vec3(1.0), smoothstep(0.10, 0.80, COLOR.g)); ALBEDO = volume(c * lj, n.y); ROUGHNESS = 1.0; EMISSION = c * L(vec3(1.0, 0.55, 0.2)) * (f.x + f.y * 0.22);
	} else {
	vec3 n = normalize(wn); float cr = COLOR.r, ao = COLOR.g, br = COLOR.b; vec2 lat = abs(n.y) > 0.72 ? w.xz * vec2(1.0, 0.8) : vec2(w.x + w.z * 0.8, w.y);      // le dessus se peint à plat, sinon la touche s'étire en rayures
	
	float gros = fbm(lat * vec2(0.9, 0.6) + n.xz), trait = vn(vec2(lat.x * 9.0 + n.x * 3.0, lat.y * 2.2)), grain = vn(lat * 26.0 + w.zz * 11.0), coule = vn(vec2(lat.x * 7.0, lat.y * 0.55)) * smoothstep(0.7, 0.1, abs(n.y)); touche = trait * 0.65 + grain * 0.35;
	vec3 c = mix(fonce, clair, clamp(0.22 + 0.55 * gros + 0.34 * (trait - 0.5) + 0.16 * (grain - 0.5), 0.0, 1.0));
	c *= mix(1.0, 0.72, smoothstep(0.52, 0.80, coule));                                                                             // les traînées de pluie
	c = mix(c, c * L(vec3(0.42, 0.33, 0.42)), smoothstep(0.50, 0.16, cr)); c = mix(c, min(clair * 1.22, vec3(1.0)), smoothstep(0.60, 0.92, cr + 0.10 * (grain - 0.5)) * 0.72);      // l'encre dans les creux, la craie sur les arêtes
	c *= mix(vec3(0.46, 0.40, 0.60), vec3(1.0), smoothstep(0.10, 0.80, ao));
	float mo = n.y * 0.62 + gros * 0.72 + (trait - 0.5) * 0.22 - 0.28 * smoothstep(0.55, 0.9, cr); c = mix(c, mix(L(vec3(0.27, 0.35, 0.17)), L(vec3(0.58, 0.60, 0.26)), grain * 0.7 + 0.3 * trait), smoothstep(seuil, seuil + 0.12, mo) * mousse);
	float li = smoothstep(0.70, 0.76, vn(lat * 5.5 + n.xz * 2.0 + 31.0)) * (1.0 - smoothstep(0.62, 0.70, mo)); c = mix(c, mix(L(vec3(0.86, 0.80, 0.58)), L(vec3(0.80, 0.52, 0.28)), step(0.55, gros)), li * 0.55 * mousse);      // le lichen, en pastilles
	float ba = 0.86 + 0.14 * sin(TIME * 2.1 + w.x * 3.0 + w.z) * vn(vec2(TIME * 1.7, w.x)); vec3 bz = mix(L(vec3(0.13, 0.09, 0.10)), L(vec3(1.0, 0.60, 0.22)), feu_), hz = L(vec3(1.0, 0.48, 0.14));
	ALBEDO = mix(volume(c * lj, n.y), bz, step(0.5, br)); ROUGHNESS = 1.0;
	EMISSION = c * L(vec3(1.0, 0.55, 0.2)) * (f.x + f.y * 0.22) + hz * feu_ * ba * (step(0.5, br) * 2.4 + 0.0);
	}
}
