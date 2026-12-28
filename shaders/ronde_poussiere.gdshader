// Gerbe : bouffées de fumée bleutée et gouttes de cire ivoire.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/ronde_commun.gdshaderinc"
uniform float t0 = -100.0;
uniform float force = 1.0;
uniform float monte = 0.0;              // 1 : la bouffée d'une chandelle soufflée
uniform vec2 sens = vec2(0.0);
varying flat float sorte; varying vec4 teinte; varying flat float grainf;
void vertex() {
	vec4 g = INSTANCE_CUSTOM;
	float age = temps - t0;
	vec3 o = MODEL_MATRIX[3].xyz;
	bool jet = dot(sens, sens) > 0.01;
	float a = jet ? atan(sens.x, sens.y) + (g.x - 0.5) * 1.7 : g.x * 6.2832;
	vec3 d = vec3(sin(a), 0.0, cos(a));
	sorte = g.w; grainf = g.x * 9.0 + g.y;
	float t = max(age - g.z * 0.06, 0.0);
	float frein = (1.0 - exp(-t * 2.8)) / 2.8;
	vec3 p; vec2 taille; vec3 axe;
	if (sorte < 0.5) {
		p = o + d * (0.1 + frein * (0.5 + 1.8 * g.y) * force) + vec3(0.0, g.z * 0.5 + t * (0.3 + monte * 1.1 * g.z), 0.0);
		taille = vec2(1.0) * (0.30 + t * 0.70) * (0.6 + 0.4 * force);
		teinte = vec4(vec3(0.050, 0.050, 0.056) * (0.5 + 0.7 * g.y), 0.40 * smoothstep(0.0, 0.05, age) * (1.0 - smoothstep(0.3, 1.5, age)));
		axe = vec3(0.0, 1.0, 0.0);
	} else {
		float vh = (0.8 + 3.5 * g.y) * (jet ? 1.4 : 1.0) * sqrt(force), vy = (1.0 + 3.5 * g.z) * sqrt(force);
		p = o + d * (vh * frein) + vec3(0.0, vy * frein - 3.2 * t * t, 0.0);
		p.y = max(p.y, origine.y + 0.03);
		axe = vec3(0.0, 1.0, 0.0);
		taille = vec2(0.016, 0.052) * (0.6 + 0.8 * g.y);
		teinte = vec4(vec3(0.50, 0.44, 0.30), 1.0 - smoothstep(0.9, 1.5, age));
	}
	vec3 vers = normalize(CAMERA_POSITION_WORLD - p);
	vec3 cote = normalize(cross(axe, vers));
	vec3 haut = cross(vers, cote);
	teinte.a *= smoothstep(1.8, 3.4, distance(CAMERA_POSITION_WORLD, p));
	if (age < 0.0 || age > 1.7 || teinte.a < 0.005) taille = vec2(0.0);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + cote * VERTEX.x * taille.x + haut * VERTEX.y * taille.y, 1.0);
}
void fragment() {
	vec2 q = UV - 0.5;
	float al;
	if (sorte < 0.5) { float n = textureLod(bruit, UV * 0.34 + grainf + vec2(0.0, -temps * 0.05), 0.0).b, m = textureLod(bruit, UV * 0.95 - grainf + vec2(temps * 0.04, 0.0), 0.0).a; float u = n * 0.62 + m * 0.38; float r = length(q) * 2.0; al = smoothstep(0.40, 0.74, u + 0.10 - 0.22 * r) * (1.0 - r * r) * step(r, 1.0) * 0.62; }
	else al = smoothstep(0.50, 0.25, length(q));
	ALBEDO = teinte.rgb;
	ALPHA = clamp(teinte.a * al, 0.0, 1.0);
}
