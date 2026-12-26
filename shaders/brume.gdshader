shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// bouffée d'embruns : un petit nuage peint, bord mangé
void vertex() { MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0]), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1]), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment() { vec2 p = UV * 2.0 - 1.0; float n = vn(p * 3.0 + COLOR.r * 40.0) * 0.6 + vn(p * 8.0 + COLOR.r * 90.0) * 0.4, f = 1.0 - length(p) - n * 0.55; ALBEDO = mix(L(vec3(0.98, 0.90, 0.80)), L(vec3(0.42, 0.50, 0.68)), heure); ALPHA = smoothstep(0.0, 0.22, f) * 0.34 * COLOR.a; }
