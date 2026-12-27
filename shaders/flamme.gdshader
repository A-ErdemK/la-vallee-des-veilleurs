shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
#include "crosse.gdshaderinc"
// le feu des foyers, au même pinceau que les formes : une masse qui monte et se déchire, des poils dans le sens du courant, des crosses qui s'en échappent. 15 dessins par seconde
uniform float force = 1.0; uniform float graine = 0.0; uniform float rond = 0.0; uniform float prop = 0.607; uniform float recul = 0.0; uniform int nb = 4;      // rond : flamme portée, sans foyer dessous ; prop : largeur / hauteur ; recul : nappe du fond, plus sombre
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz, d = normalize(vec3(CAMERA_POSITION_WORLD.x - o.x, 0.001, CAMERA_POSITION_WORLD.z - o.z)), r = normalize(cross(vec3(0.0, 1.0, 0.0), d));
	float el = length(MODEL_MATRIX[0].xyz), eh = length(MODEL_MATRIX[1].xyz); vec3 w = o + r * VERTEX.x * el + vec3(0.0, 1.0, 0.0) * VERTEX.y * eh; POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
}
float smax(float a, float b, float k) { float h = clamp(0.5 + 0.5 * (a - b) / k, 0.0, 1.0); return mix(b, a, h) + k * h * (1.0 - h); }
void fragment() {
	float t = floor(TIME * CADENCE) / CADENCE + graine * 3.7, y = 1.0 - UV.y, x = (UV.x - 0.5) * prop, d = -1.0;
	x += (0.055 * sin(t * 2.3 + y * 4.0) + 0.030 * sin(t * 4.9 - y * 9.0) + 0.05 * (vn(vec2(y * 3.0 - t * 1.9, graine)) - 0.5)) * y;                   // le vent couche toute la masse
	for (int k = 0; k < 5; k++) {
		float i = float(k), s = t * (0.75 + 0.35 * h21(vec2(i, graine))) + i * 1.7, c = (i - 2.0) * 0.085 * prop / 0.607, m = 1.0 - abs(i - 2.0) * 0.27;
		float g = 0.5 + 0.5 * sin(s * 3.3 + i * 2.4), ha = (0.24 + 0.62 * m * m) * (0.80 + 0.20 * g), q = y / ha; if (q > 1.05) continue;
		float cx = c * (1.0 - 0.45 * q) + 0.060 * sin(s * 4.0 - q * 3.6) * q + 0.10 * sin(s * 1.9 + i) * pow(max(q, 0.0), 3.5);                       // la pointe se couche et s'accroche, jamais droite
		float la = (0.050 + 0.058 * m) * smoothstep(-0.10, 0.24, q) * pow(max(1.0 - q, 0.0), 0.95) * (1.0 + 0.7 * q); d = smax(d, la - abs(x - cx), 0.022 * (1.0 - 0.8 * y));
	}
	if (d < -0.20 && nb == 0) discard;
	float troue = vn(vec2(x * 13.0 + graine, y * 5.0 - t * 2.6)); d -= 0.075 * smoothstep(0.60, 0.92, troue) * smoothstep(0.28, 0.75, y);                                                                        // elle se déchire en montant
	for (int k = 0; k < nb; k++) {                                                                                                                 // les crosses : elles naissent au flanc, montent, s'enroulent et meurent
		float i = float(k), v = t * 0.62 + i * 0.27, p = fract(v), n = floor(v), h = h21(vec2(n + graine, i)), co = (h > 0.5 ? 1.0 : -1.0), e = (0.13 + 0.09 * h21(vec2(n, i + 5.0))) * pow(sin(PI * p), 0.8); if (e < 0.02) continue;
		vec2 u = vec2(x - co * (0.125 - 0.070 * p) * prop / 0.607, y - (0.16 + 0.60 * p + 0.10 * h)) / e; u.x *= co; if (abs(u.x) > 0.95 || abs(u.y - 0.1) > 1.15) continue; d = max(d, (crosse(u, h * 2.0 - 1.0) - 0.60 * smoothstep(0.35, -0.85, u.y)) * 0.46 * e);      // la queue s'effile : une virgule de feu, pas une colonne
	}
	d -= 0.35 * smoothstep(0.40, 0.50, abs(UV.x - 0.5)) + 0.35 * smoothstep(0.90, 1.0, y);      // jamais de bord coupé
	float pied = max(1.0 - y / 0.20, 0.0); d -= rond * pied * pied * 0.13;
	if (d < -0.036) discard;      // rien à peindre ici : on s'épargne les poils
	float fil = vn(vec2(x * 62.0 + 3.0 * sin(y * 5.0 - t * 2.0), y * 4.2 - t * 5.2 + graine)), gros = vn(vec2(x * 24.0, y * 3.0 - t * 3.4 + graine * 2.0)), dd = d + (fil - 0.5) * 0.030 + (gros - 0.5) * 0.030;      // les poils du pinceau, puis la matière
	vec3 c = teinte_feu(dd, 0.003, 0.017, 0.038 + 0.030 * y, 0.064 + 0.055 * y, 0.090 + 0.16 * y);
	if (recul > 0.0) c = mix(L(vec3(0.30, 0.10, 0.07)), L(vec3(0.72, 0.27, 0.10)) * 1.15, fondu(0.0, 0.07 + 0.05 * y, dd));       // la nappe du fond ne monte jamais jusqu'au jaune
	float tr = smoothstep(0.62, 0.80, fil) * smoothstep(0.0, 0.03, dd) * smoothstep(0.12, 0.40, y); c = mix(c, c * vec3(0.90, 0.62, 0.42), tr * 0.40);                                                                                       // des traits plus sombres laissés par les poils
	ALBEDO = c; ALPHA = smoothstep(-0.012, 0.020 + 0.030 * y, dd) * mix(1.0, 0.62, smoothstep(0.35, 1.0, y)) * (recul > 0.0 ? 0.62 : 1.0) * force;
}
