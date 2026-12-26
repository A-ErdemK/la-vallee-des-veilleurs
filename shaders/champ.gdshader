shader_type spatial;
render_mode cull_disabled, specular_disabled, world_vertex_coords, vertex_lighting;
#include "commun.gdshaderinc"
#include "loin.gdshaderinc"
// les champs de veilleuses (scripts/champs.gd). COLOR.r : clarté peinte, COLOR.a : 1 pour la goutte, 0 pour la tige
uniform int champ = 0;
varying vec3 co; varying vec3 lu;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float id = h21(o.xz), ouv, d = distance(o, CAMERA_POSITION_WORLD); vec3 te = teinte_du_champ(champ, o.xz, ouv);
	float front = 4.0 * ouv * (1.0 - ouv);                                                                    // au passage de la vague, la fleur bondit et s'embrase un instant
	float r = grande_vague(o.xz); if (r > -100.0) { front = max(smoothstep(20.0, 0.0, abs(r)), 0.30 * smoothstep(0.0, 20.0, r)); }      // la grande vague de la tour, à la fin
	vec3 v = (VERTEX - o) * (mix(0.70, 1.0, ouv) + 0.26 * front); float h = max(v.y, 0.0); v.xz *= 1.0 + smoothstep(30.0, 100.0, d) * 0.9;
	float s = vnv(o.xz * 0.055 - vec2(TIME * 0.9, TIME * 0.35)), t = h * h;                                  // le même vent que l'herbe : la vague traverse tout
	v.xz += vec2(0.55, 0.22) * (s * 1.05 - 0.22 + 0.10 * sin(TIME * 2.7 + id * 20.0)) * t;
	vec2 q = o.xz - joueur.xz; float lq = length(q), pr = step(abs(joueur.y - o.y), 1.6); v.xz += q / (lq + 0.01) * smoothstep(1.1, 0.15, lq) * h * 0.7 * pr; v.y -= smoothstep(1.1, 0.15, lq) * h * 0.3 * pr;
	vec2 bk = brule(o.xz), fk = fauche(o.xz); v *= (1.0 - 0.7 * bk.x) * (1.0 - 0.62 * fk.x);
	float g = COLOR.a; vec3 c = te * COLOR.r * (0.78 + 0.40 * id) * mix(0.72, 1.12, smoothstep(0.15, 0.95, h)); c = mix(mix(c, vec3(dot(c, vec3(0.3, 0.6, 0.1))) * vec3(0.92, 1.0, 0.72), 0.45), c, ouv);
	c += te * te * smoothstep(1.0, 1.45, COLOR.r) * 0.5; co = mix(L(vec3(0.42, 0.50, 0.22)) * mix(0.45, 0.9, h), c + te * s * s * 0.25, g); co = mix(co, L(vec3(0.17, 0.12, 0.15)), bk.x * 0.9);
	float passe = smoothstep(5.5, 1.0, lq) * pr;                                                              // elles s'avivent au passage du veilleur
	float onde = smoothstep(0.35, 0.75, vnv(o.xz * 0.035 + vec2(TIME * 0.22, -TIME * 0.12)));                    // la lueur respire en grandes nappes lentes
	lu = te * g * ouv * COLOR.r * COLOR.r * (heure * (0.16 + 0.95 * onde) * (0.7 + 0.6 * id) + passe * (0.25 + 1.1 * heure)) * (1.0 - bk.x);
	lu = mix(lu, lu * vec3(1.9, 1.15, 1.0) + dot(lu, vec3(0.33)) * vec3(0.55, 0.38, 0.30), smoothstep(0.7, 1.4, COLOR.r));      // le haut de la goutte tire vers la braise
	vec4 mf = champ == 0 ? feu0 : (champ == 1 ? feu1 : (champ == 2 ? feu2 : (champ == 3 ? feu3 : feu4))); vec2 f = un_feu(mf, o); lu += L(vec3(1.0, 0.52, 0.18)) * h * f.x * 0.8;
	lu += (te * 1.5 + L(vec3(1.0, 0.62, 0.26)) * 0.45) * front * g * COLOR.r * step(0.0, eclosion.w);
	lu += mix(L(vec3(0.95, 0.20, 0.05)), L(vec3(1.0, 0.82, 0.40)), fk.y) * fk.y * h * 6.0; co = mix(co, L(vec3(0.17, 0.12, 0.15)), fk.x * 0.45 * (1.0 - fk.y));      // la coupe rougeoie
	co *= eclaire(jour(o, 0.0), d);
	VERTEX = o + v; NORMAL = normalize(NORMAL + vec3(0.0, 0.8, 0.0));
}
void fragment() { ALBEDO = co; ROUGHNESS = 1.0; BACKLIGHT = co * 0.8; EMISSION = lu; }
