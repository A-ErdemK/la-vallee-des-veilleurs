shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
#include "crosse.gdshaderinc"
// la coupe qui apparaît d'un coup : une ligne blanche, puis la plaie s'ouvre et le feu en sort
uniform float age = 0.0; uniform float incl = 0.0;
void vertex() { vec3 o = MODEL_MATRIX[3].xyz; vec4 v = VIEW_MATRIX * vec4(o, 1.0); float e = length(MODEL_MATRIX[0].xyz) * min(1.0, 0.25 + length(v.xyz) / 9.0); v.xyz -= normalize(v.xyz) * 0.9; v.xy += mat2(vec2(cos(incl), sin(incl)), vec2(-sin(incl), cos(incl))) * VERTEX.xy * e; POSITION = PROJECTION_MATRIX * v; }
void fragment() {
	float a = floor(age * 12.0) / 12.0; vec2 p = UV * 2.0 - 1.0; float x = abs(p.x), ou = mix(0.016, 0.075, smoothstep(0.10, 0.35, a)) * (1.0 - smoothstep(0.40, 1.0, a)), l = 1.0 - pow(x, 1.6), br = vn(vec2(p.x * 14.0 + incl * 9.0, a * 30.0)), w = ou * l * (0.8 + 0.7 * br * step(0.2, a)), d = w - abs(p.y + 0.05 * p.x * p.x);
	float q = d / max(w, 0.004); ALBEDO = teinte_feu(q, 0.0, 0.22, 0.42, 0.62, 0.85) * mix(1.5, 0.9, a); ALPHA = smoothstep(-0.10, 0.28, q) * smoothstep(1.0, 0.82, x) * (1.0 - smoothstep(0.55, 0.95, a));
}
