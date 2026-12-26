shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// bouffée de suie : un paquet d'encre aux bords mangés, qui tourne lentement
varying float g;
void vertex() { vec3 o = MODEL_MATRIX[3].xyz; float e = length(MODEL_MATRIX[0].xyz); g = float(INSTANCE_ID % 16) * 1.7; float a = g + TIME * 0.4; vec4 v = VIEW_MATRIX * vec4(o, 1.0); v.xy += mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xy * e; POSITION = PROJECTION_MATRIX * v; }
void fragment() { vec2 p = UV * 2.0 - 1.0; float r = length(p), n = vn(p * 2.6 + g), f = vn(p * 9.0 + g * 2.0); float m = smoothstep(0.86, 0.50, r + (n - 0.5) * 0.7 + (f - 0.5) * 0.25); if (m < 0.02) discard; ALBEDO = mix(L(vec3(0.07, 0.07, 0.10)), L(vec3(0.20, 0.24, 0.36)), smoothstep(0.3, 0.8, n) * 0.6); ALPHA = m * 0.55; }
