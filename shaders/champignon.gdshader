shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
#include "commun.gdshaderinc"
// champignon lumineux : chapeau qui respire, bord plus clair, pied pâle
varying float y; varying float g; varying vec3 lo;
void vertex() { y = UV.y; lo = VERTEX; g = fract(dot(MODEL_MATRIX[3].xz, vec2(3.7, 9.1))); }
void fragment() { float r = 0.86 + 0.14 * sin(TIME * 1.3 + g * TAU), b = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.0); float ro = length(lo.xz), an = atan(lo.z, lo.x), sommet = smoothstep(0.21, 0.31, lo.y), pois = smoothstep(0.35, 0.55, sin(an * 5.0 + 1.0)) * smoothstep(0.030, 0.010, abs(ro - 0.082)) * step(0.22, lo.y), lames = step(lo.y, 0.195) * (0.75 + 0.25 * sin(an * 26.0)); vec3 c = mix(L(vec3(0.42, 0.98, 0.86)) * 1.7, L(vec3(0.07, 0.40, 0.52)) * 1.15, sommet * 0.92); c = mix(c, L(vec3(0.86, 1.0, 0.92)) * 1.7, pois); c = mix(c, L(vec3(0.75, 1.0, 0.90)) * 1.8 * lames, step(0.01, lames)); c += L(vec3(0.3, 0.9, 0.8)) * b * 0.35; ALBEDO = mix(L(vec3(0.55, 0.78, 0.74)) * 0.55, c, step(0.5, y)) * r; }
