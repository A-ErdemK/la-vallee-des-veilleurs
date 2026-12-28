// La vague droite : un rouleau d'eau sombre. Dos long et lisse, lèvre courbée vers l'avant, écume en dentelle.
// x : largeur ; VERTEX.z : position le long du profil (0 la traîne, 11 le pied). Avant = -z.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_prepass_alpha;
#include "res://shaders/greve_ciel.gdshaderinc"
uniform float leve = 1.0;
varying vec3 w; varying float hn; varying vec3 pr;          // x, position sur le profil, z local

// deux profils (z, hauteur) : le rouleau au milieu, la simple houle sur les bords
const vec2 ROULE[12] = { vec2(3.3, 0.0), vec2(2.25, 0.09), vec2(1.30, 0.34), vec2(0.55, 0.76), vec2(0.05, 1.0), vec2(-0.55, 0.96),
	vec2(-1.00, 0.70), vec2(-0.66, 0.60), vec2(-0.22, 0.52), vec2(-0.12, 0.26), vec2(-0.52, 0.05), vec2(-1.15, -0.01) };
const vec2 HOULE[12] = { vec2(3.3, 0.0), vec2(2.25, 0.09), vec2(1.30, 0.34), vec2(0.65, 0.68), vec2(0.22, 0.92), vec2(-0.08, 1.0),
	vec2(-0.34, 0.92), vec2(-0.52, 0.76), vec2(-0.68, 0.54), vec2(-0.86, 0.31), vec2(-1.08, 0.11), vec2(-1.40, -0.01) };
vec2 point(int i, float c) { i = clamp(i, 0, 11); return mix(HOULE[i], ROULE[i], c); }
vec3 forme(float x, float u) {
	int i = int(floor(u)); float f = u - float(i);
	float bord = pow(max(1.0 - x * x / 6.4, 0.0), 1.15);                           // un dos arrondi : encore 50 cm à 1,75 m, les bouts meurent dans la vase
	vec2 n = textureLod(bruit, vec2(x * 0.11 + 0.2, temps * 0.45), 1.0).rg - 0.5, n2 = textureLod(bruit, vec2(x * 0.23, temps * 0.8 + 0.5), 1.0).gb - 0.5;
	float H = 1.07 * leve * bord * (1.0 + clamp(n.x * 0.55, -0.14, 0.02));
	float c = smoothstep(0.30, 0.90, bord * leve) * clamp(1.0 + n.y * 0.9, 0.6, 1.15);
	vec2 a = point(i - 1, c), b = point(i, c), d = point(i + 1, c), e = point(i + 2, c);
	vec2 q = 0.5 * (2.0 * b + (d - a) * f + (2.0 * a - 5.0 * b + 4.0 * d - e) * f * f + (3.0 * b - a - 3.0 * d + e) * f * f * f);
	float z = q.x + pow(abs(x) / 2.5, 2.0) * 1.15 + n2.x * 0.32 * smoothstep(2.0, 4.5, u);
	float y = q.y * H + n2.y * 0.05 * leve * bord * smoothstep(1.0, 3.0, u) * (1.0 - smoothstep(8.0, 10.0, u));
	return vec3(x, y, z);
}
void vertex() {
	float x = VERTEX.x, u = VERTEX.z;
	vec3 p = forme(x, u);
	vec3 a = forme(x + 0.07, u) - p, b = forme(x, u + 0.06) - p;
	NORMAL = normalize(cross(a, b + vec3(0.0, 0.0, -0.0002)));
	hn = p.y / 1.05; pr = vec3(x, u, p.z);
	VERTEX = p;
	w = (MODEL_MATRIX * vec4(p, 1.0)).xyz;
}
float filet(float n, float fin) { return smoothstep(1.0 - fin, 1.0, 1.0 - abs(n - 0.5) * 2.0); }
void fragment() {
	float x = pr.x, u = pr.y;
	float bouts = smoothstep(2.50, 1.60, abs(x)) * smoothstep(0.0, 2.2, u) * smoothstep(11.0, 8.4, u);
	float alpha = smoothstep(0.0, mix(0.14, 0.36, smoothstep(7.0, 9.0, u)), hn) * bouts;
	if (alpha < 0.01) discard;
	vec3 vue = normalize(CAMERA_POSITION_WORLD - w);
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	// de longues stries dans le sens de la course, pas de grain
	vec2 st = textureLod(bruit, vec2(x * 0.55, u * 0.045 - temps * 0.55), 1.0).gb - 0.5;
	vec2 st2 = textureLod(bruit, vec2(x * 1.35 + 0.4, u * 0.11 - temps * 1.3), 1.0).rg - 0.5;
	vec3 cote = normalize(MODEL_MATRIX[0].xyz);
	n = normalize(n + cote * (st.x * 0.55 + st2.x * 0.30) + vec3(0.0, (st.y + st2.y) * 0.12, 0.0));
	if (dot(n, vue) < 0.0) n = reflect(n, vue);
	float fres = 0.03 + 0.97 * pow(1.0 - clamp(dot(n, vue), 0.0, 1.0), 5.0);
	vec3 r = reflect(-vue, n); r.y = abs(r.y) + 0.01;
	vec3 c = vec3(0.0020, 0.0070, 0.0060) + ciel_reflet(normalize(r)) * min(fres + 0.03, 0.55);
	// la crête est mince : la lumière la traverse, en vert d'orage, surtout à contre-jour
	float mince = smoothstep(2.3, 4.6, u) * (1.0 - smoothstep(7.6, 9.6, u)) * smoothstep(0.20, 0.95, hn);
	float contre = pow(max(dot(-vue, vec3(0.0, 0.0, -1.0)), 0.0), 1.5);
	float veine = 0.75 + 1.2 * st.x + 0.8 * st2.y;
	c += vec3(0.013, 0.027, 0.019) * mince * max(veine, 0.15) * (0.35 + 1.10 * contre) * smoothstep(3.4, 5.8, u) * mix(1.0, 0.65, humeur);
	// écume : une dentelle étirée par la vitesse, sur la crête et dans la traîne seulement
	vec2 tord = textureLod(bruit, vec2(x * 0.4, u * 0.13 - temps * 1.0), 1.0).rg - 0.5;
	float a1 = textureLod(bruit, vec2(x * 1.25, u * 0.115 - temps * 0.95) + tord * 0.16, 0.0).g;
	float a2 = textureLod(bruit, vec2(x * 2.6 + 0.3, u * 0.30 - temps * 1.9) - tord * 0.10, 0.0).b;
	float dentelle = max(filet(a1, 0.13), filet(a2, 0.22) * 0.8) * smoothstep(0.30, 0.62, a1 * 0.6 + a2 * 0.4 + tord.y * 0.5);
	float crete = exp(-pow((u - 5.45 - tord.y * 1.2) / 0.80, 2.0));
	float levre = exp(-pow((u - 6.05 - tord.x * 0.9) / 0.26, 2.0)) * smoothstep(0.24, 0.50, a2 + tord.y * 0.4);
	float chute = smoothstep(6.3, 7.0, u) * smoothstep(10.2, 8.0, u) * filet(textureLod(bruit, vec2(x * 1.5, u * 0.03 - temps * 0.4), 0.0).g, 0.10);      // l'eau qui retombe en fils sous la lèvre
	float pied = smoothstep(8.0, 9.2, u) * filet(a2, 0.30);
	float traine = smoothstep(0.8, 2.4, u) * (1.0 - smoothstep(3.2, 4.8, u));
	float ecume = clamp(crete * (0.05 + 0.80 * dentelle) + levre * 0.95 + traine * filet(a1, 0.09) * 0.55 + chute * 0.35, 0.0, 0.92) * smoothstep(0.10, 0.40, hn) + pied * 0.35 * bouts;
	vec3 argent = vec3(0.40, 0.45, 0.41) * (0.80 + 0.55 * contre) * (0.9 + 0.6 * st2.x) * mix(1.0, 0.68, humeur);
	c = mix(c, argent, ecume);
	// le fil d'argent de la lèvre : continu, c'est lui qui se lit de loin
	float fil = exp(-pow((u - 6.0 - tord.x * 0.5) / 0.11, 2.0)) * smoothstep(0.12, 0.45, hn) * bouts;
	c = mix(c, vec3(0.66, 0.80, 0.72) * (0.85 + 0.35 * contre) * mix(1.0, 0.72, humeur), fil * 0.85);
	ALBEDO = c;
	ALPHA = alpha * smoothstep(2.2, 5.0, length(CAMERA_POSITION_WORLD - w)) * mix(1.0, 0.80, mince * smoothstep(4.8, 6.2, u) * (1.0 - ecume));
}
