shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
void vertex() { vec3 o = MODEL_MATRIX[3].xyz; float e = length(MODEL_MATRIX[0].xyz); vec4 v = VIEW_MATRIX * vec4(o, 1.0); v.xy += VERTEX.xy * e; POSITION = PROJECTION_MATRIX * v; }
void fragment() { float r = length(UV * 2.0 - 1.0); ALBEDO = L(vec3(1.0, 0.62, 0.26)) * pow(max(0.0, 1.0 - r), 2.2) * 0.9 + L(vec3(1.0, 0.92, 0.7)) * smoothstep(0.22, 0.10, r); }
