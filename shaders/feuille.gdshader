shader_type spatial;
render_mode cull_disabled, specular_disabled, world_vertex_coords, vertex_lighting;
#include "commun.gdshaderinc"
#include "loin.gdshaderinc"
uniform sampler2D forme : source_color, filter_linear_mipmap;
uniform vec3 bas : source_color = vec3(0.2, 0.3, 0.15);
uniform vec3 haut : source_color = vec3(0.7, 0.6, 0.2);
uniform vec3 autre : source_color = vec3(0.8, 0.4, 0.2);
uniform float cime = 9.0; uniform float souple = 0.10; uniform bool image = false; uniform float loin = 0.0;
varying float t; varying float id; varying vec3 w; varying vec2 f; varying vec3 co; varying float se; varying flat float pg;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; w = VERTEX; id = h21(o.xz); t = clamp((w.y - o.y) / cime, 0.0, 1.0);
	float g = sin(TIME * 1.3 + o.x * 0.3 + o.z * 0.2) * 0.5 + 0.5, fr = sin(TIME * 4.0 + w.x * 1.7 + w.y * 1.1 + w.z * 1.3);
	if (loin > 0.0) {
		vec3 c = (MODEL_MATRIX * vec4(CUSTOM0.xyz, 1.0)).xyz; float e = smoothstep(loin, loin * 0.6, distance(o, CAMERA_POSITION_WORLD));
		if (!IN_SHADOW_PASS && distance(o, CAMERA_POSITION_WORLD) < 26.0) { float h = 0.12 + 0.70 * h21(c.xz * 3.1 + c.y); e *= smoothstep(h - 0.10, h + 0.12, place(c, CAMERA_POSITION_WORLD)); }      // la feuille qui gêne se rétracte : rien à calculer pour elle
		VERTEX = c + (VERTEX - c) * e;
	}
	pg = loin > 0.0 ? 0.0 : min(distance(o, CAMERA_POSITION_WORLD), distance(o, joueur)) < 24.0 ? 1.0 : 0.0;                                   // loin de tout, inutile de tester l'effacement
	vec3 dec = vec3(0.8, 0.0, 0.3) * (g * souple * t * 2.2 + fr * souple * 0.35 * t);
	VERTEX += dec; f = feux(w);
	co = mix(bas, mix(haut, autre, smoothstep(0.55, 0.95, id)), clamp(t * 1.15 - 0.1 + (vnv(w.xz * 0.9 + w.y) - 0.5) * 0.5, 0.0, 1.0)); co *= eclaire(jour(o, w.y - o.y), distance(o, CAMERA_POSITION_WORLD)); se = mix(0.45, 0.2, smoothstep(10.0, 70.0, distance(w, CAMERA_POSITION_WORLD)));
}
void fragment() {
	vec4 s = texture(forme, UV); if (s.a < se) discard;                                       // d'abord le trou, le moins cher
	if (pg > 0.5 && !IN_SHADOW_PASS && gene(w, CAMERA_POSITION_WORLD, FRAGCOORD.xy)) discard;
	ALPHA = s.a; ALPHA_SCISSOR_THRESHOLD = se;
	vec3 c = image ? s.rgb * (0.7 + 0.5 * id) : co * mix(0.62, 1.34, s.r);      // la touche peinte sur chaque feuille
	if (image) { float ve = clamp((c.g - max(c.r, c.b)) * 6.0, 0.0, 1.0); c = mix(c, dot(c, vec3(0.3, 0.6, 0.1)) * vec3(1.02, 1.10, 0.42), ve * 0.72); }      // les verts d'origine criaient : on les ramène à la palette de la vallée
	ALBEDO = c; ROUGHNESS = 1.0; BACKLIGHT = c * 0.85; EMISSION = c * L(vec3(1.0, 0.55, 0.2)) * (f.x * 1.2 + f.y * 0.20);
}
