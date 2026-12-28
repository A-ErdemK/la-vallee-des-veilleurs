shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled, depth_prepass_alpha;
#include "commun.gdshaderinc"
#include "braisier.gdshaderinc"
// les cinq gardiens, géants : de la pierre froide sous la lune, qui se fend et s'embrase de l'intérieur. Tirés vers l'oeil en profondeur seulement (prof) : rien ne les cache, et leur taille à l'écran ne change pas
uniform float haut = 2.93; uniform float prof = 0.5; uniform float monte = 1.0; uniform float braise = 0.0; uniform float feu = 0.0; uniform float mort = 0.0; uniform float courbe = 0.0; uniform float graine = 0.0;
varying vec3 p; varying vec3 nv; varying vec3 nm; varying vec3 oeil_; varying float bas;
void vertex() {
	p = VERTEX; nm = NORMAL; float h = clamp(p.y / haut, 0.0, 1.1), a = courbe * h * h; vec3 q = p; q.y = p.y - (1.0 - monte) * haut * 1.15; bas = q.y;
	q = vec3(q.x, q.y * cos(a), q.z + max(q.y, 0.0) * sin(a));
	vec4 v = MODELVIEW_MATRIX * vec4(q, 1.0); nv = MODELVIEW_NORMAL_MATRIX * NORMAL; oeil_ = normalize(v.xyz); v.xyz *= prof; POSITION = PROJECTION_MATRIX * v;
}
float grain(vec3 q, vec3 n, float e) { vec3 b = abs(n) + 0.001; b /= b.x + b.y + b.z; return fbm(q.zy * e + graine) * b.x + fbm(q.xz * e + graine) * b.y + fbm(q.xy * e + graine) * b.z; }
void fragment() {
	float t = TIME, h = p.y / haut; vec3 n = normalize(nv), nn = normalize(nm);
	float gros = grain(p, nn, 2.2), fin_ = grain(p + 3.1, nn, 9.0); n = normalize(n + vec3(gros - 0.5, fin_ - 0.5, 0.0) * 0.55);      // la pierre mangée par le temps
	float bord = 1.0 - max(dot(n, -oeil_), 0.0), lune = max(dot(n, normalize(vec3(-0.62, 0.66, 0.22))), 0.0);
	vec3 pierre = vec3(0.060, 0.066, 0.078) * (0.55 + 0.9 * gros) * (0.65 + 0.7 * fin_), c = pierre * (0.16 + 2.3 * lune) + vec3(0.16, 0.21, 0.30) * pow(bord, 3.0) * (0.35 + 0.65 * lune);
	float br = step(0.5, COLOR.b) * braise; c = mix(c, vec3(2.4, 1.05, 0.26), br);
	if (feu > 0.0) {
		float front = smoothstep(h * 0.9 - 0.10, h * 0.9 + 0.30, feu * 1.35 + 0.35 * (gros - 0.5));                 // l'embrasement monte du sol
		float fente = pow(1.0 - min(abs(gros - 0.5) * 11.0, 1.0), 2.5), veine = pow(1.0 - min(abs(fin_ - 0.5) * 7.0, 1.0), 3.0);
		float l1 = fbm(vec2(p.x * 1.5 + p.z + graine, p.y * 1.1 - t * 2.6)), l2 = fbm(vec2(p.x * 4.0 + p.z * 2.0 + l1 * 1.5, p.y * 2.2 - t * 5.0 + graine));
		float ch = fente * (0.25 + 1.0 * smoothstep(0.35, 0.65, l1)) + veine * 0.20 + (l2 - 0.60) * 1.10 * smoothstep(0.42, 0.72, l1) + 0.50 * pow(bord, 2.5) * l2 + 0.34 * (1.0 - h) * (1.0 - h) - 0.12;
		c = mix(c, vec3(0.012, 0.007, 0.006) * (0.5 + gros) + chaleur_feu(clamp(ch, 0.0, 1.0)) * smoothstep(0.0, 0.22, ch), front * (1.0 - br));
	}
	if (mort > 0.0) { float m = gros * 0.6 + fin_ * 0.4 + 0.18 * (1.0 - h) - mort * 1.25 + 0.05; if (m < 0.0) discard; c = mix(vec3(1.5, 0.42, 0.06), c, smoothstep(0.0, 0.10, m)); }      // il part en cendres, bord rouge
	ALBEDO = c; ALPHA = smoothstep(0.02, 0.95, bas + 0.5 * (gros - 0.5));                                       // le pied se perd dans la brume
}
