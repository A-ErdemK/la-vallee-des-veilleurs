shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never, blend_premul_alpha;
#include "commun.gdshaderinc"
#include "braisier.gdshaderinc"
// le feu des foyers et des lanternes : une masse chaude qui monte, se tord et se déchire en langues
uniform float force = 1.0; uniform float graine = 0.0; uniform float rond = 0.0; uniform float prop = 0.607; uniform float recul = 0.0; uniform int nb = 4;      // rond : flamme portée, sans foyer dessous ; prop : largeur / hauteur ; recul : nappe du fond, plus sombre
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz, d = normalize(vec3(CAMERA_POSITION_WORLD.x - o.x, 0.001, CAMERA_POSITION_WORLD.z - o.z)), r = normalize(cross(vec3(0.0, 1.0, 0.0), d));
	float el = length(MODEL_MATRIX[0].xyz), eh = length(MODEL_MATRIX[1].xyz); vec3 w = o + r * VERTEX.x * el + vec3(0.0, 1.0, 0.0) * VERTEX.y * eh; POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
}
void fragment() {
	float t = TIME + graine * 3.7, y = 1.0 - UV.y, e = 0.607 / prop, x = (UV.x - 0.5) * prop, X = x * e;
	float n1 = fbm(vec2(X * 7.0 + graine * 5.0, y * 3.0 - t * 3.2)), n2 = fbm(vec2(X * 24.0 + graine * 9.0 + n1 * 5.0, y * 6.0 - t * 8.5)), n3 = fbm(vec2(X * 58.0 + n2 * 7.0, y * 15.0 - t * 17.0 + graine));
	float fil = 1.0 - abs(2.0 * n2 - 1.0) * 1.6;                                                                  // des filets clairs qui montent dans la masse
	float xx = X + ((n1 - 0.5) * 0.46 + 0.05 * sin(t * 2.3 + y * 4.0) + 0.02 * sin(t * 5.1 - y * 8.0)) * smoothstep(0.02, 0.9, y);
	float l = 0.255 * smoothstep(-0.12, 0.16, y) * pow(max(1.0 - y, 0.0), 0.50) + 0.012, s = 1.0 - abs(xx) / l;
	float h = s * 0.80 + (n2 - 0.50) * (0.50 + 1.55 * y) + (n3 - 0.5) * (0.28 + 0.40 * y) + 0.10 * fil - 0.10 - 0.40 * y * y;
	h -= 1.2 * smoothstep(0.38, 0.50, abs(UV.x - 0.5)) + 1.2 * smoothstep(0.84, 1.0, y); float pied = max(1.0 - y / 0.20, 0.0); h -= rond * pied * pied * 0.9;
	if (h < 0.0) discard;
	vec3 c = chaleur_feu(clamp(h * mix(1.25, 1.0, y), 0.0, 1.0)); if (recul > 0.0) c = chaleur_feu(clamp(h * 0.55, 0.0, 0.5));       // la nappe du fond reste rouge
	float a = smoothstep(0.0, 0.30, h) * (recul > 0.0 ? 0.62 : 1.0) * force;
	ALBEDO = c * a; ALPHA = a * smoothstep(0.02, 0.62, h) * 0.88;                                                   // là où il est tiède, il éclaire sans cacher : aucun bord sombre entre deux langues
}
