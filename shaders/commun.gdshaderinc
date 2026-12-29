global uniform float heure;
global uniform vec3 joueur; global uniform float melee;
global uniform vec4 feu0; global uniform vec4 feu1; global uniform vec4 feu2; global uniform vec4 feu3; global uniform vec4 feu4; global uniform vec4 feu5;
vec3 L(vec3 c) { return c * c * (c * 0.305306011 + 0.682171111) + c * 0.012522878; }
float h21(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.345); return fract(p.x * p.y); }
global uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
float vn(vec2 p) { return texture(bruit, p * 0.015625).r; }
float fbm(vec2 p) { return texture(bruit, p * 0.015625).g; }
global uniform sampler2D contact : filter_linear, repeat_disable;
vec3 pese(float k) { return mix(vec3(1.0), vec3(0.28, 0.28, 0.31), k); }                  // ombre de contact, tirant sur le violet comme les ombres peintes
// le même bruit, mais lissé entre les points de l'image : ses pentes restent douces, donc pas de marches d'escalier dans les reflets
float vnl(vec2 p) { vec2 q = p * 8.0 - 0.5, i = floor(q), u = q - i; return textureLod(bruit, (i + 0.5 + u * u * u * (u * (u * 6.0 - 15.0) + 10.0)) / 512.0, 0.0).r; }
float vnv(vec2 p) { return textureLod(bruit, p * 0.015625, 0.0).r; }
// texture peinte plaquée selon l'orientation de la surface, sans étirement
vec3 trois_faces(sampler2D t, vec3 p, vec3 n, float e) {      // une seule lecture presque partout : on ne lit que les faces qui comptent
	vec3 b = pow(abs(n), vec3(8.0)); b = max(b / (b.x + b.y + b.z) - 0.06, 0.0); b /= b.x + b.y + b.z; p *= e; vec3 dx = dFdx(p), dy = dFdy(p), c = vec3(0.0);
	if (b.x > 0.0) c += textureGrad(t, vec2(p.z, -p.y), vec2(dx.z, -dx.y), vec2(dy.z, -dy.y)).rgb * b.x;
	if (b.y > 0.0) c += textureGrad(t, p.xz, dx.xz, dy.xz).rgb * b.y;
	if (b.z > 0.0) c += textureGrad(t, vec2(p.x, -p.y), vec2(dx.x, -dx.y), vec2(dy.x, -dy.y)).rgb * b.z;
	return c; }
// onde de chaleur : anneau qui s'étend, puis lueur qui reste autour du feu
vec2 un_feu(vec4 f, vec3 p) { float d = distance(f.xz, p.xz); return vec2(smoothstep(5.0, 0.0, abs(d - f.w)) * step(0.1, f.w) * smoothstep(60.0, 20.0, f.w), smoothstep(f.w, f.w * 0.3, d) * step(0.1, f.w) * smoothstep(40.0, 4.0, d)); }
global uniform vec4 eclosion;                                             // x, z : d'où part la vague, z : numéro du champ + 1, w : son rayon (négatif : pas de vague en cours)
float grande_vague(vec2 p) { return eclosion.z > 50.0 && eclosion.w >= 0.0 ? eclosion.w - distance(eclosion.xy, p) : -999.0; }      // à la fin, la lumière de la tour descend toute la vallée ; positif une fois passée
vec2 feux(vec3 p) { return un_feu(feu0, p) + un_feu(feu1, p) + un_feu(feu2, p) + un_feu(feu3, p) + un_feu(feu4, p) + un_feu(feu5, p) + vec2(0.85 * smoothstep(13.0, 0.0, abs(grande_vague(p.xz))), 0.0); }
// la cendre : autour d'un foyer éteint la vallée a perdu ses couleurs ; l'onde du feu (w) les lui rend
float une_cendre(vec4 f, vec2 p) { float d = distance(f.xz, p); return step(0.01, abs(f.x)) * smoothstep(27.0, 10.0, d) * smoothstep(1.5, -1.5, f.w - d); }
float cendre(vec2 p) { return max(max(max(une_cendre(feu0, p), une_cendre(feu1, p)), max(une_cendre(feu2, p), une_cendre(feu3, p))), une_cendre(feu4, p)); }
vec3 en_cendre(vec3 c, float k) { return mix(c, (dot(c, vec3(0.3, 0.6, 0.1)) * 0.80 + 0.035) * vec3(1.02, 0.93, 1.10), k * 0.82); }
vec3 herbe_couleur(vec2 p) {
	float a = fbm(p * 0.021), b = vn(p * 0.11 + 4.0), c = vn(p * 0.007 + 9.0);
	vec3 g = mix(L(vec3(0.27, 0.31, 0.19)), L(vec3(0.50, 0.46, 0.28)), smoothstep(0.32, 0.68, a));
	g = mix(g, L(vec3(0.66, 0.54, 0.34)), smoothstep(0.55, 0.8, a * 0.7 + b * 0.35) * 0.75);
	return en_cendre(mix(g, L(vec3(0.21, 0.29, 0.26)), smoothstep(0.55, 0.75, c) * 0.55), cendre(p));
}
// les champs de veilleuses : une couleur par foyer (mêmes ellipses que Champs.LIEUX). ouv : 1 une fois l'onde du feu passée
const vec4 CH[5] = { vec4(-20.0, 62.0, 23.0, 16.0), vec4(18.0, 13.0, 12.5, 17.0), vec4(74.0, -40.0, 19.0, 14.0), vec4(-80.0, -90.0, 23.0, 14.0), vec4(6.0, -52.0, 17.0, 11.0) };
const vec3 CT[5] = { vec3(0.34, 0.15, 0.62), vec3(0.90, 0.52, 0.14), vec3(0.78, 0.07, 0.05), vec3(0.09, 0.36, 0.42), vec3(0.80, 0.20, 0.36) };
vec3 teinte_du_champ(int n, vec2 p, out float ouv) {
	vec4 f = n == 0 ? feu0 : (n == 1 ? feu1 : (n == 2 ? feu2 : (n == 3 ? feu3 : feu4))); ouv = step(0.1, f.w) * smoothstep(0.0, 7.0, f.w - distance(f.xz, p)); if (eclosion.w >= 0.0 && int(eclosion.z + 0.5) == n + 1) ouv = smoothstep(0.0, 6.5, eclosion.w - distance(eclosion.xy, p) + (h21(floor(p * 1.7)) - 0.5) * 3.0); float b = textureLod(bruit, p * 0.0011 + 0.3, 0.0).g; return CT[n] * mix(vec3(0.72, 0.66, 0.92), vec3(1.22, 1.24, 1.06), smoothstep(0.30, 0.70, b)); }      // des veines plus sombres et plus claires, comme peintes à grands coups
vec3 teinte_champ(vec2 p, out float ouv) {
	int n = 0; float m = 99.0; for (int i = 0; i < 5; i++) { float u = length((p - CH[i].xy) / CH[i].zw); if (u < m) { m = u; n = i; } }
	return teinte_du_champ(n, p, ouv); }
// la marque de la Chute d'Étoile : cinq branches d'herbe brûlée, rouges puis noires, que la vallée efface. x : charbon, y : braise
global uniform vec4 brulure;                                              // x, z, angle, âge en secondes
vec2 brule(vec2 p) {
	if (brulure.w > 14.0) return vec2(0.0);
	vec2 v = p - brulure.xy; float d = length(v); if (d > 8.0) return vec2(0.0);
	float n = vnv(p * 5.0), br = pow(abs(cos((atan(v.x, v.y) - brulure.z) * 2.5)), 3.0), r = min(1.7 + 4.6 * br, brulure.w * 34.0) + (n - 0.5) * 1.5, k = smoothstep(r + 0.35, r - 0.35, d);
	float froid = smoothstep(0.3, 5.0, brulure.w + (n - 0.5) * 2.2), bord = smoothstep(0.42, 0.05, abs(d - r + 0.10)), fente = smoothstep(0.055, 0.012, abs(vnv(p * 9.0 + 7.0) - 0.5)) * smoothstep(4.2, 0.6, d), vif = exp(-brulure.w * 3.2);
	return vec2(k * smoothstep(14.0, 8.0, brulure.w), k * clamp(max(bord * 0.50, fente * 0.75) + vif * 0.35, 0.0, 1.0) * (1.0 - froid));
}
// le passage de la hampe : l'herbe fauchée en arc, la coupe encore rouge, puis la vallée repousse. x : coupé, y : braise
global uniform vec4 fauche0; global uniform vec4 fauche1;                  // x, z, angle, âge en secondes
vec2 un_fauche(vec4 f, vec2 p) {
	if (f.w > 6.0) return vec2(0.0);
	vec2 v = p - f.xy; float d = length(v); if (d > 3.4 || d < 0.45) return vec2(0.0);
	float n = vnv(p * 6.0), a = abs(mod(atan(v.x, v.y) - f.z + PI, TAU) - PI), k = smoothstep(1.35, 1.05, a + (n - 0.5) * 0.3) * smoothstep(3.1, 2.7, d + (n - 0.5) * 0.7);
	float li = smoothstep(0.34, 0.06, abs(d - 2.35 + (n - 0.5) * 0.5));      // la ligne où la hampe a mordu
	return vec2(k * smoothstep(6.0, 2.2, f.w), k * max(li, 0.35 * smoothstep(0.9, 2.2, d)) * exp(-max(f.w - 0.35, 0.0) * (0.55 + 0.8 * n)));
}
vec2 fauche(vec2 p) { return max(un_fauche(fauche0, p), un_fauche(fauche1, p)); }
// feuillage trop près de la caméra, ou entre elle et le veilleur : il s'efface en pointillé
float place(vec3 w, vec3 cam) {
	vec3 v = joueur + vec3(0.0, 1.1, 0.0) - cam; float l = length(v), k = clamp(dot(w - cam, v) / max(l * l, 0.01), 0.0, 1.0);
	float pres = l > 10.0 ? smoothstep(7.0, 12.0, distance(w, cam)) : smoothstep(1.2, 3.4, distance(w, cam)), tube = l < 14.0 ? max(smoothstep(0.7, 1.7, distance(w, cam + v * k)), smoothstep(0.90, 0.99, k)) : 1.0;
	return min(pres, tube);
}
bool gene(vec3 w, vec3 cam, vec2 px) { return place(w, cam) < fract(52.9829189 * fract(dot(floor(px), vec2(0.06711056, 0.00583715)))) * 0.98 + 0.01; }
