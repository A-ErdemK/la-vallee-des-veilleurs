shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// la coupe qui apparaît d'un coup : une ligne blanche, puis la plaie s'ouvre et le feu en sort
uniform float age = 0.0; uniform float incl = 0.0;
void vertex() { vec3 o = MODEL_MATRIX[3].xyz; vec4 v = VIEW_MATRIX * vec4(o, 1.0); float e = length(MODEL_MATRIX[0].xyz) * min(1.0, 0.25 + length(v.xyz) / 9.0); v.xyz -= normalize(v.xyz) * 0.9; v.xy += mat2(vec2(cos(incl), sin(incl)), vec2(-sin(incl), cos(incl))) * VERTEX.xy * e; POSITION = PROJECTION_MATRIX * v; }
void fragment() {
	float a = floor(age * 8.0) / 8.0; vec2 p = UV * 2.0 - 1.0; float x = abs(p.x), ou = mix(0.022, 0.17, smoothstep(0.10, 0.35, a)) * (1.0 - smoothstep(0.40, 1.0, a)), l = 1.0 - pow(x, 1.6), br = vn(vec2(p.x * 14.0 + incl * 9.0, a * 30.0)), w = ou * l * (0.8 + 0.7 * br * step(0.2, a)), d = w - abs(p.y + 0.05 * p.x * p.x);
	vec3 c = L(vec3(0.30, 0.04, 0.06)); c = mix(c, L(vec3(1.0, 0.40, 0.08)) * 1.8, step(0.0, d)); c = mix(c, L(vec3(1.0, 0.97, 0.84)) * 3.0, step(w * 0.45, d)); ALBEDO = c; ALPHA = step(-0.014 * l, d) * step(x, 0.98) * step(a, 0.95);
}
