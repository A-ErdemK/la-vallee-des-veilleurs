// Le bronze : métal brun, vert-de-gris en plaques et en coulures, cordons polis, terre au pied.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://shaders/fosse_commun.gdshaderinc"
uniform float lueur = 0.0;
varying vec3 w; varying vec3 nw; varying vec3 lo; varying flat float alea; varying float dessus; varying flat float ech;
uniform float proche = 0.0;
uniform vec3 devant = vec3(0.0, 0.0, 99999.0);
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - origine;
	nw = mat3(MODEL_MATRIX) * NORMAL;
	float e = length(MODEL_MATRIX[0].xyz);
	ech = e;
	lo = VERTEX * e;
	dessus = abs(NORMAL.y);
	alea = fract(dot(MODEL_MATRIX[3].xyz, vec3(0.173, 0.291, 0.137)) + COLOR.r);
}
void fragment() {
	if (proche > 0.0 && !IN_SHADOW_PASS && ouvert(VERTEX, (VIEW_MATRIX * vec4(devant, 1.0)).xyz, proche, FRAGCOORD.xy)) discard;
	vec3 cam = CAMERA_POSITION_WORLD - origine;
	vec3 v = w - cam; float dist = length(v); v /= dist;
	if (!IN_SHADOW_PASS && dist < 7.5 && fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) > smoothstep(4.0, 7.5, dist)) discard;
	vec3 n = normalize(nw);
	if (dot(n, v) > 0.0) n = -n;
	float tour = atan(lo.z, lo.x) * 0.85 * ech;         // autour de la robe
	float plat = smoothstep(0.55, 0.85, dessus);                                 // le dôme se projette à plat, sans tourbillon
	vec4 large = texture(bruit, vec2(tour * 0.21 + alea * 7.0, lo.y * 0.27 + alea * 3.0));
	vec4 fin = texture(bruit, vec2(tour * 0.95 + alea, lo.y * 0.95));
	if (plat > 0.0) {
		large = mix(large, texture(bruit, lo.xz * 0.24 + alea * 5.0), plat);
		fin = mix(fin, texture(bruit, lo.xz * 0.95 + alea), plat);
	}
	float coule = mix(texture(bruit, vec2(tour * 0.80 + alea * 5.0, lo.y * 0.085)).g, large.g, plat);
	float vert = smoothstep(0.42, 0.62, large.r * 0.40 + coule * 0.35 + fin.r * 0.25 + (alea - 0.5) * 0.30 + (fin.b - 0.5) * 0.55);
	vec3 metal = mix(vec3(0.040, 0.022, 0.009), vec3(0.100, 0.055, 0.019), large.g * 0.5 + fin.b * 0.5);
	vec3 patine = mix(vec3(0.022, 0.052, 0.038), vec3(0.078, 0.150, 0.102), smoothstep(0.35, 0.75, fin.g));
	vec3 base = mix(metal, patine, vert);
	base = mix(base, vec3(0.19, 0.27, 0.19), smoothstep(0.66, 0.78, fin.r) * vert * 0.6);       // croûtes pâles
	float cordon = step(0.3, COLOR.b) * step(COLOR.b, 0.75);
	base = mix(base, vec3(0.190, 0.105, 0.030) * (0.6 + 0.8 * fin.g), cordon * 0.70);
	if (COLOR.b > 0.75) { base = vec3(0.010, 0.012, 0.009) * (0.5 + fin.g); vert = 1.0; }
	float terre = smoothstep(0.55, 0.0, w.y + (large.b - 0.5) * 0.9);
	base = mix(base, vec3(0.070, 0.030, 0.012), terre);
	n = normalize(n + (vec3(fin.r, fin.g, fin.b) - 0.5) * 0.45);                                // grain : jamais lisse
	float brut = (1.0 - vert) * (1.0 - terre);
	float occ = COLOR.g * (0.45 + 0.55 * smoothstep(-0.1, 1.1, w.y)) * (0.82 + 0.36 * large.a);
	vec3 c = eclairer(base * (0.72 + 0.28 * max(dot(v, SOLEIL) + 0.6, 0.0)), n, v, mix(6.0, 26.0, brut), mix(0.006, 0.16, brut) * (0.4 + 1.2 * fin.a), occ, w.y);
	if (lueur > 0.001) c += vec3(1.15, 0.56, 0.10) * lueur * (0.08 + 1.0 * cordon + pow(1.0 - max(dot(n, -v), 0.0), 2.0));
	float f = brume(w, cam);
	ALBEDO = mix(c, brume_teinte(v), f);
}
