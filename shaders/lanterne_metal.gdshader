// Cuivre vert-de-gris et fonte noire : montants, sertissages, coupole, brûleur, chaînes.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://shaders/lanterne_commun.gdshaderinc"
uniform float force_mat = -1.0;        // >= 0 : impose la matière (les maillages sans couleur)
varying vec3 w; varying vec3 nw;
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - origine;
	nw = mat3(MODEL_MATRIX) * NORMAL;
}
void fragment() {
	float pres = -VERTEX.z;
	if (pres < 9.0 && trame(FRAGCOORD.xy) > smoothstep(5.0, 9.0, pres)) discard;
	vec3 v = normalize(w - (CAMERA_POSITION_WORLD - origine));
	vec3 n = normalize(nw);
	if (dot(n, v) > 0.0) n = -n;
	float u = atan(w.x, w.z) * 30.0;
	vec4 large = texture(bruit, vec2(u * 0.045, w.y * 0.050));
	vec4 fin = texture(bruit, vec2(u * 0.23 + w.z * 0.1, w.y * 0.19));
	float coule = texture(bruit, vec2(u * 0.19, w.y * 0.012)).g;
	float m = force_mat >= 0.0 ? force_mat : COLOR.b;
	vec3 base; float eclat;
	if (m < 0.25) {                                   // le cuivre : brun sombre rongé de vert
		float vert = smoothstep(0.55, 0.72, large.r * 0.45 + coule * 0.40 + fin.g * 0.15);
		base = mix(vec3(0.050, 0.028, 0.018), mix(vec3(0.028, 0.095, 0.075), vec3(0.030, 0.050, 0.035), humeur), vert) * (0.55 + 0.9 * fin.a);
		eclat = 0.55 * (1.0 - vert) + 0.06;
	} else if (m < 0.75) {                            // la fonte noire
		base = vec3(0.012, 0.013, 0.015) * (0.5 + 1.1 * large.g);
		eclat = 0.22;
	} else { base = vec3(0.004); eclat = 0.02; }
	n = normalize(n + (fin.rgb - 0.5) * 0.35);
	float feu_h = exp(-max(w.y, 0.0) * mix(0.085, 0.42, humeur)) * (0.8 + 0.3 * texture(bruit, vec2(u * 0.02, temps * 0.45)).r);
	vec3 bas = mix(vec3(0.025, 0.028, 0.036), vec3(0.80, 0.21, 0.020) * feu_h + vec3(0.030, 0.032, 0.040), humeur);
	vec3 haut = mix(vec3(0.060, 0.072, 0.100), vec3(0.034, 0.042, 0.060), humeur);
	vec3 c = base * (clarte() * max(dot(n, LUNE), 0.0) * mix(1.1, 0.30, humeur) + mix(bas, haut, n.y * 0.5 + 0.5));
	vec3 ref = reflect(v, n);
	c += (horizon_(ref) + clarte() * 0.05) * eclat * pow(1.0 - max(dot(-v, n), 0.0), 3.0);
	c += clarte() * pow(max(dot(ref, LUNE), 0.0), 18.0) * eclat * 0.5;
	c += vec3(1.0, 0.45, 0.10) * humeur * base * max(dot(n, -normalize(vec3(w.x, 0.0, w.z) + 1e-4)), 0.0) * 0.5 * feu_h;
	c += vec3(0.30, 0.42, 0.66) * (1.0 - humeur) * (base * 1.6 + 0.004) * pow(max(dot(n, ASTRE), 0.0), 2.0) * 2.4;      // un seul côté pris par la lune
	float f = clamp((length(w.xz) - 24.0) * 0.006 + max(w.y - 14.0, 0.0) * 0.006, 0.0, 0.35);
	ALBEDO = mix(c, horizon_(v) * 0.6, f);
}
