shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// neige fine : chaque flocon tombe en boucle dans une boîte, en se balançant ; INSTANCE_CUSTOM = départ x, y, z, taille
uniform float force = 0.0; uniform vec3 boite = vec3(34.0, 16.0, 34.0); varying float a;
void vertex() {
	vec4 g = INSTANCE_CUSTOM; float y = fract(g.y - TIME * (0.055 + 0.04 * g.w)), t = TIME * (0.6 + g.w) + g.x * 40.0;
	vec3 p = vec3(g.x - 0.5, y, g.z - 0.5) * boite; p.x += sin(t) * 0.7 + (1.0 - y) * 3.0; p.z += cos(t * 0.8) * 0.6; float bord = length(p.xz) / (boite.x * 0.5);
	a = force * smoothstep(0.0, 0.10, y) * smoothstep(1.0, 0.85, y) * smoothstep(1.15, 0.75, bord);
	vec4 v = VIEW_MATRIX * MODEL_MATRIX * vec4(p, 1.0); float e = (0.05 + 0.075 * g.w) * smoothstep(0.6, 2.5, -v.z); v.xy += VERTEX.xy * e; POSITION = PROJECTION_MATRIX * v; VERTEX = v.xyz;
}
void fragment() { float d = length(UV * 2.0 - 1.0); ALBEDO = L(vec3(0.94, 0.97, 1.0)) * mix(1.15, 0.75, heure); ALPHA = a * smoothstep(1.0, 0.35, d); }
