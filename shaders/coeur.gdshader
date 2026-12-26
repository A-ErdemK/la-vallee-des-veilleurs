shader_type spatial;
render_mode specular_disabled, world_vertex_coords;
#include "commun.gdshaderinc"
#include "loin.gdshaderinc"
uniform vec3 bas : source_color; uniform vec3 haut : source_color; uniform vec3 autre : source_color; uniform float cime = 9.0;
varying float t; varying float id; varying vec3 w; varying vec2 f; varying vec3 lj;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; id = h21(o.xz); w = VERTEX; t = clamp((w.y - o.y) / cime, 0.0, 1.0); float d = distance(o, CAMERA_POSITION_WORLD);
	VERTEX += NORMAL * mix(-0.22, 0.10, smoothstep(18.0, 38.0, d)) + vec3(0.8, 0.0, 0.3) * (sin(TIME * 1.3 + o.x * 0.3 + o.z * 0.2) * 0.5 + 0.5) * 0.2 * t; f = feux(w); lj = eclaire(jour(o, w.y - o.y), d);
}
void fragment() {
	if (!IN_SHADOW_PASS && gene(w, CAMERA_POSITION_WORLD, FRAGCOORD.xy)) discard;
	float dc = distance(w, CAMERA_POSITION_WORLD), ech = mix(5.5, 1.5, smoothstep(12.0, 90.0, dc));              // bord du feuillage découpé en touffes, plus grosses au loin
	float fr = abs(dot(normalize(NORMAL), VIEW)), tou = vn(vec2(w.x - w.z * 0.8, w.y * 1.2 + w.z * 0.5) * ech) * 0.65 + vn(vec2(w.x * 0.7 + w.z, w.y) * ech * 2.3) * 0.35;
	if (fr < (tou - 0.28) * 1.15) discard;
	float a = vn(vec2(w.x + w.z * 0.6, w.y * 1.1 - w.z * 0.5) * 2.6), b = vn(vec2(w.x - w.z, w.y) * 9.0);
	vec3 c = mix(bas, mix(haut, autre, smoothstep(0.55, 0.95, id)), clamp(t * 1.0 + 0.02 + (a - 0.5) * 0.35 + (b - 0.5) * 0.45, 0.0, 1.0));
	float eclat = smoothstep(0.52, 0.60, tou); c = mix(c * 0.80, c * 1.16, eclat);                                 // taches de lumière franches, comme à la gouache
	c *= lj; ALBEDO = c; ROUGHNESS = 1.0; BACKLIGHT = c * 0.6; EMISSION = c * L(vec3(1.0, 0.55, 0.2)) * (f.x * 1.2 + f.y * 0.20);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(a - 0.5, b - 0.5, vn(w.zy * 3.1) - 0.5, 0.0)).xyz * 0.7);
}
