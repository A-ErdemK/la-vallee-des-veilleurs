// Une gerbe de paille et de poussière, tout calculé ici : des brins qui tournoient, quelques bouffées.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
#include "res://shaders/champ_commun.gdshaderinc"
uniform float t0 = -100.0;
uniform float force = 1.0;
uniform vec2 sens = vec2(0.0);
varying flat float sorte; varying vec4 teinte; varying flat float grainf;
void vertex() {
	vec4 g = INSTANCE_CUSTOM;
	float age = temps - t0;
	vec3 o = MODEL_MATRIX[3].xyz;
	bool jet = dot(sens, sens) > 0.01;
	float a = jet ? atan(sens.x, sens.y) + (g.x - 0.5) * 1.6 : g.x * TAU;
	vec3 d = vec3(sin(a), 0.0, cos(a));
	sorte = g.w; grainf = g.x * 9.0 + g.y;
	float t = max(age - g.z * 0.08, 0.0);
	float frein = (1.0 - exp(-t * 2.6)) / 2.6;
	vec3 p; vec2 taille; vec3 axe;
	vec3 vers;
	if (sorte > 0.5) {                                                  // poussière
		p = o + d * (0.4 + frein * (1.5 + 3.0 * g.y) * force) + vec3(VENT.x, 0.0, VENT.y) * t * 0.8 + vec3(0.0, 0.25 + g.z * 0.45 + t * 0.22, 0.0);
		taille = vec2(2.3, 0.62) * (0.7 + t * 1.5) * (0.6 + 0.4 * force) * max(1.0, distance(CAMERA_POSITION_WORLD, p) / 18.0);
		teinte = vec4(0.40, 0.31, 0.19, 0.24 * smoothstep(0.0, 0.1, age) * (1.0 - smoothstep(0.4, 1.6, age)));
		axe = vec3(0.0, 1.0, 0.0);
	} else {
		float vh = (2.0 + 7.0 * g.y) * (jet ? 1.4 : 1.0) * sqrt(force), vy = (3.0 + 9.0 * g.z) * sqrt(force);
		p = o + d * (0.2 + 0.8 * g.z + vh * frein) + vec3(0.0, 1.0 + g.y * 0.7 + vy * frein - 1.5 * t * t, 0.0) + vec3(VENT.x, 0.0, VENT.y) * t * t * 0.9;
		p.y = max(p.y, o.y + 0.05);
		float r = t * (6.0 + 8.0 * g.y) + g.x * 20.0;
		axe = normalize(vec3(cos(r) * d.x, sin(r * 0.8), cos(r) * d.z + 0.2));
		float gros = max(1.0, distance(CAMERA_POSITION_WORLD, p) / 16.0);          // au loin les brins restent visibles
		taille = vec2(0.012 + 0.012 * g.z, 0.11 + 0.20 * g.y) * vec2(gros, sqrt(gros));
		teinte = vec4((g.z > 0.5 ? vec3(0.90, 0.68, 0.36) : vec3(0.40, 0.27, 0.10) * (0.6 + g.z)), 1.0 - smoothstep(1.3, 1.9, age));
	}
	vers = normalize(CAMERA_POSITION_WORLD - p);
	vec3 cote = normalize(cross(axe, vers));
	vec3 haut = sorte > 0.5 ? cross(vers, cote) : axe;
	teinte.a *= smoothstep(2.0, 3.5, distance(CAMERA_POSITION_WORLD, p));
	teinte.rgb *= jour();
	if (age < 0.0 || age > 2.0 || teinte.a < 0.005) taille = vec2(0.0);
	vec3 v = p + cote * VERTEX.x * taille.x + haut * VERTEX.y * taille.y;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(v, 1.0);
}
void fragment() {
	vec2 q = UV - 0.5;
	float al;
	if (sorte > 0.5) { float u_ = clamp((temps - t0) / 1.6, 0.0, 1.0); vec2 w_ = UV * vec2(0.34, 0.15) + grainf; float n_ = textureLod(bruit, w_, 0.0).b * 0.6 + textureLod(bruit, w_ * 2.7 + 0.3, 0.0).g * 0.4; al = smoothstep(0.5, 0.0, length(q)) * smoothstep(0.30 + 0.32 * u_, 0.72 + 0.20 * u_, n_ + 0.12) * 1.8; }
	else al = smoothstep(0.5, 0.2, abs(q.y)) * smoothstep(0.5, 0.25, abs(q.x));
	ALBEDO = teinte.rgb;
	ALPHA = clamp(teinte.a * al, 0.0, 1.0);
}
