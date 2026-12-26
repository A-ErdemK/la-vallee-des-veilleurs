shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, world_vertex_coords;
#include "commun.gdshaderinc"
// l'ombre d'un disparu : le corps, aplati sur le sol depuis le feu. Elle reste après lui, et se consume là où l'on marche
uniform sampler2D relief : filter_linear, repeat_disable;
uniform float taille = 320.0; uniform vec3 foyer = vec3(0.0); uniform float sol = 0.0; uniform float encre = 0.0; uniform vec4 trous[16];
varying vec3 w;
void vertex() {
	float h = clamp(VERTEX.y - sol, 0.0, 2.3); vec2 d = VERTEX.xz - foyer.xz; vec2 q = foyer.xz + d * (foyer.y - sol) / max(foyer.y - sol - h, 0.5);
	float loin = smoothstep(5.0, 6.6, length(q - foyer.xz)), y = mix(sol, max(textureLod(relief, q / taille + 0.5, 0.0).r, sol - 1.6), loin);
	VERTEX = vec3(q.x, y + 0.035 + 0.03 * loin, q.y); w = VERTEX; NORMAL = vec3(0.0, 1.0, 0.0);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(VERTEX, 1.0)); POSITION.z += 0.0006 * POSITION.w;
}
void fragment() {
	float n = vn(w.xz * 5.0) * 0.65 + vn(w.xz * 17.0) * 0.35, r = length(w.xz - foyer.xz), s = encre * 1.35 - 0.20 - smoothstep(6.2, 10.5, r) * 1.15 - n * 0.95 + 0.55 * encre;      // elle coule depuis les pieds, et s'effiloche au bout comme un pinceau sec
	float feu = 1.0 - smoothstep(0.0, 0.09, s);
	for (int i = 0; i < 16; i++) { if (trous[i].w <= 0.0) continue; float t = distance(w.xz, trous[i].xy) - trous[i].z * (0.65 + 0.7 * n); if (t < 0.0) discard; feu = max(feu, smoothstep(0.16, 0.02, t) * trous[i].w); }
	if (s < 0.0) discard;
	ALBEDO = mix(L(vec3(0.075, 0.045, 0.11)) * (0.8 + 0.4 * n), mix(L(vec3(0.95, 0.22, 0.05)), L(vec3(1.0, 0.82, 0.42)), feu), feu) * (1.0 + 1.2 * feu);
}
