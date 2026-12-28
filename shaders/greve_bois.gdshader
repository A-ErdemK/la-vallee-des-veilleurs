// Bois noyé des épaves : fil du bois, sel, vase au pied, coquillages, liseré de contre-jour.
shader_type spatial;
render_mode cull_back, specular_schlick_ggx;
#include "res://shaders/greve_ciel.gdshaderinc"
uniform float grain = 1.0;
uniform float brume_k = 1.0;                 // le second plan : moins de brume
uniform float noir = 0.0;                    // et plus sombre
uniform vec3 origine;                       // où la grève est posée dans le monde
varying vec3 om; varying vec3 on; varying vec3 w; varying vec3 wn; varying vec2 ca;
void vertex() {
	om = VERTEX * grain; on = NORMAL; ca = COLOR.rg;
	mat4 M = MODEL_MATRIX;
	w = (M * vec4(VERTEX, 1.0)).xyz; wn = normalize((M * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	vec3 b = pow(abs(normalize(on)), vec3(4.0)); b /= b.x + b.y + b.z;
	// le fil suit la longueur de la pièce (x pour les coques, y pour les pieux et les côtes dressées)
	float fil = texture(bruit, vec2(om.x * 0.045, om.y * 0.95)).a * b.z + texture(bruit, vec2(om.x * 0.045, om.z * 0.95 + 0.3)).a * b.y + texture(bruit, vec2(om.z * 0.9, om.y * 0.06)).a * b.x;
	float gros = texture(bruit, om.xy * 0.035 + om.z * 0.021).g, petit = texture(bruit, om.xz * 0.21 + om.y * 0.17).b;
	vec3 c = mix(vec3(0.010, 0.0085, 0.0065), vec3(0.070, 0.062, 0.046), smoothstep(0.28, 0.75, fil));
	c = mix(c, vec3(0.085, 0.100, 0.080), smoothstep(0.52, 0.72, gros) * 0.55);         // gris de sel et mousse morte
	c *= 0.55 + 0.9 * ca.x;
	float haut_sol = w.y - origine.y;
	float pied = smoothstep(2.6, 0.35, haut_sol + (petit - 0.5) * 2.2 + (gros - 0.5) * 1.6);
	c = mix(c, vec3(0.004, 0.006, 0.0045), pied * 0.88);
	float bernacle = smoothstep(0.64, 0.73, texture(bruit, om.xy * 0.55 + om.z * 0.41).a) * smoothstep(3.6, 1.4, haut_sol + (gros - 0.5) * 3.0) * smoothstep(0.45, 0.6, petit) * smoothstep(0.25, 0.9, haut_sol);
	c = mix(c, vec3(0.135, 0.140, 0.115), bernacle);
	vec3 vue = normalize(CAMERA_POSITION_WORLD - w); float dist = distance(CAMERA_POSITION_WORLD, w);
	// relief à partir du fil, sans carte de normales
	float haut = (fil * 0.030 + petit * 0.035 + bernacle * 0.030) * smoothstep(90.0, 25.0, dist);
	vec3 dx = dFdx(VERTEX), dy = dFdy(VERTEX); vec3 r1 = cross(dy, NORMAL), r2 = cross(NORMAL, dx); float det = dot(dx, r1);
	NORMAL = normalize(abs(det) * NORMAL - sign(det) * (dFdx(haut) * r1 + dFdy(haut) * r2));
	ALBEDO = c * (1.0 - noir);
	ROUGHNESS = mix(0.78, 0.26, pied * (1.0 - bernacle));
	SPECULAR = 0.35 * (1.0 - noir);
	AO = ca.y; AO_LIGHT_AFFECT = 0.4;
	vec3 nm = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float bord = pow(1.0 - clamp(dot(nm, vue), 0.0, 1.0), 4.0);
	float contre = pow(max(dot(-vue, normalize(vec3(0.0, 0.1, -1.0))), 0.0), 2.0);
	float vers = smoothstep(-0.5, 0.6, -nm.z + nm.y * 0.6);
	EMISSION = vec3(0.30, 0.34, 0.22) * bord * contre * vers * ca.y * mix(1.0, 0.45, humeur) + vec3(0.010, 0.017, 0.015) * max(nm.y, 0.0) * ca.y;
	EMISSION *= 1.0 - noir;
	float fg = 1.0 - exp(-max(dist - 14.0, 0.0) * (0.0062 + 0.004 * humeur));
	float nappe = exp(-max(haut_sol, 0.0) * 0.30) * smoothstep(25.0, 90.0, dist) * 0.45;       // la brume traîne au ras de la vase
	FOG = vec4(brume_teinte(-vue), clamp((fg * 0.93 + nappe) * brume_k, 0.0, 0.94));
}
