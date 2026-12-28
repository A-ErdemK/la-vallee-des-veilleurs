// Gerbe : des lambeaux de fumée sombre, déchirés et transparents, et des éclats de verre.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/lanterne_commun.gdshaderinc"
uniform float t0 = -100.0;
uniform float force = 1.0;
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
	float frein = (1.0 - exp(-t * 2.6)) / 2.6;
	vec3 p; vec2 taille; vec3 axe;
	if (sorte < 0.5) {
		p = o + d * (0.2 + frein * (0.8 + 3.0 * g.y) * force) + vec3(0.0, 0.1 + g.z * 0.3 + t * 0.4 * g.y, 0.0);
		axe = normalize(d + vec3(0.0, g.z, 0.0));
		taille = vec2(0.20 + t * 0.35, 0.55 + t * 1.1) * (0.6 + 0.4 * force);
		teinte = vec4(vec3(0.008, 0.013, 0.032), 0.50 * smoothstep(0.0, 0.05, age) * (1.0 - smoothstep(0.25, 1.2, age)));
	} else {
		float vh = (1.0 + 4.5 * g.y) * (jet ? 1.4 : 1.0) * sqrt(force), vy = (1.5 + 4.0 * g.z) * sqrt(force);
		p = o + d * (vh * frein) + vec3(0.0, 0.2 + vy * frein - 3.0 * t * t, 0.0);
		p.y = max(p.y, origine.y + 0.03);
		float r = t * (7.0 + 9.0 * g.y) + g.x * 20.0;
		axe = normalize(vec3(cos(r) * d.x, sin(r), cos(r) * d.z + 0.2));
		taille = vec2(0.030 + 0.030 * g.y, 0.050 + 0.070 * g.z);
		vec3 ec = mix(vec3(0.25, 0.60, 0.55), OR * 1.6, max(humeur, step(0.85, g.z)));
		teinte = vec4(ec * (0.6 + 0.6 * sin(r * 3.0)), 1.0 - smoothstep(0.9, 1.5, age));
	}
	vec3 vers = normalize(CAMERA_POSITION_WORLD - p);
	vec3 cote = normalize(cross(axe, vers));
	teinte.a *= smoothstep(1.8, 3.4, distance(CAMERA_POSITION_WORLD, p));
	if (age < 0.0 || age > 1.6 || teinte.a < 0.005) taille = vec2(0.0);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + cote * VERTEX.x * taille.x + axe * VERTEX.y * taille.y, 1.0);
}
void fragment() {
	vec2 q = UV - 0.5;
	float al;
	if (sorte < 0.5) al = smoothstep(0.50, 0.10, length(q)) * smoothstep(0.42, 0.70, textureLod(bruit, UV * vec2(0.45, 0.16) + grainf, 0.0).b) * 1.5;
	else al = step(abs(q.x) * 1.6 + abs(q.y), 0.5);
	ALBEDO = teinte.rgb;
	ALPHA = clamp(teinte.a * al, 0.0, 1.0);
}
