shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
#include "commun.gdshaderinc"
#include "crosse.gdshaderinc"
// les cinq gardiens, géants, faits d'encre puis de feu. Tirés vers l'œil en profondeur seulement (prof) : ni arbre ni falaise ne les cache, et leur taille à l'écran ne change pas
uniform float haut = 2.93; uniform float prof = 0.5; uniform float monte = 1.0; uniform float braise = 0.0; uniform float feu = 0.0; uniform float mort = 0.0; uniform float courbe = 0.0; uniform float graine = 0.0;
varying vec3 p; varying float bord; varying float bas;
void vertex() {
	p = VERTEX; float h = clamp(p.y / haut, 0.0, 1.1), a = courbe * h * h, t = floor(TIME * 12.0) / 12.0; vec3 q = p; q.y = p.y - (1.0 - monte) * haut * 1.15; bas = q.y;
	q = vec3(q.x, q.y * cos(a), q.z + max(q.y, 0.0) * sin(a)); q.xz += vec2(sin(t * 7.0 + p.y * 5.0 + graine), cos(t * 6.0 + p.y * 4.0)) * 0.035 * h * feu;
	vec4 v = MODELVIEW_MATRIX * vec4(q, 1.0); vec3 n = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL); bord = 1.0 - abs(dot(n, normalize(v.xyz))); v.xyz *= prof; POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	float t = floor(TIME * 14.0) / 14.0, h = p.y / haut; vec2 l = vec2(p.x + p.z * 0.8, p.y);
	float poil = vn(vec2(l.x * 9.0 + graine, l.y * 2.4)), nap = vn(vec2(l.x * 3.4 + graine, l.y * 2.2 - t * 3.4)), fin_ = vn(vec2(l.x * 17.0, l.y * 3.6 - t * 6.0 + graine));
	if (bas < 0.10 + 0.55 * (poil - 0.35) * (1.0 - 0.5 * feu)) discard;                                   // le pied se perd dans la brume, à la touche
	if (mort > 0.0 && nap * 0.62 + fin_ * 0.38 < mort * 1.15 - 0.18 * (1.0 - h)) discard;
	float brume = clamp(1.0 - bas * 0.34 + 0.30 * (poil - 0.5), 0.0, 1.0) * (1.0 - feu); vec3 c = mix(L(vec3(0.13, 0.12, 0.20)), L(vec3(0.24, 0.24, 0.35)), step(0.60, poil + 0.25 * bord)); c = mix(c, L(vec3(0.66, 0.68, 0.82)), floor(brume * 4.0 + 0.5) / 4.0); c = mix(c, L(vec3(0.70, 0.73, 0.88)), step(0.78, bord + 0.34 * (poil - 0.5)));      // l'encre, et un filet de lune sur l'arête
	float br = step(0.5, COLOR.b) * braise; c = mix(c, L(vec3(1.0, 0.66, 0.24)) * 2.4, br);
	if (feu > 0.0) { float d = smoothstep(0.35, 0.95, bord) * 0.42 + (nap - 0.60) * 0.95 + (fin_ - 0.5) * 0.52 + 0.16 * (1.0 - h); vec3 fe = d < -0.06 ? L(vec3(0.10, 0.03, 0.07)) : teinte_feu(d, 0.04, 0.17, 0.30, 0.44, 0.58); fe = mix(fe, L(vec3(1.0, 0.74, 0.30)) * 1.5, br); c = mix(c, fe, step(h * 0.9 + 0.25 * poil, feu * 1.4)); }
	ALBEDO = c;
}
