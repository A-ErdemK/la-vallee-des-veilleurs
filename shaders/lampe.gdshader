shader_type spatial;
render_mode unshaded, shadows_disabled;
#include "commun.gdshaderinc"
// lampe de papier : INSTANCE_CUSTOM.x = allumée (0 à 1)
varying float a; varying vec3 p;
void vertex() { a = INSTANCE_CUSTOM.x; p = VERTEX; }
void fragment() { float n = 0.5 + 0.5 * dot(NORMAL, VIEW); vec3 off = L(vec3(0.62, 0.55, 0.46)) * mix(0.75, 0.22, heure) * (0.5 + 0.5 * n), on = mix(L(vec3(1.0, 0.55, 0.22)) * 1.4, L(vec3(1.0, 0.90, 0.62)) * 1.9, n * n); ALBEDO = mix(off, on, a) * (0.86 + 0.14 * step(0.18, abs(fract(p.y * 16.0) - 0.5))); }
