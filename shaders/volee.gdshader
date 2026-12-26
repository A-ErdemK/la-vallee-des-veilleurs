shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "commun.gdshaderinc"
// vol d'oiseaux de papier : chaque oiseau bat des ailes à son rythme, puis plane
varying vec3 p; varying vec3 nw;
void vertex() {
	float g = INSTANCE_CUSTOM.x, plane = 0.3 + 0.7 * smoothstep(-0.3, 0.6, sin(TIME * 0.8 + g * 9.0)), o = sin(TIME * (8.0 + g * 3.0) + g * 40.0) * 0.75 * plane + 0.18, x = max(abs(VERTEX.x) - 0.03, 0.0), s = sign(VERTEX.x); p = VERTEX;
	if (x > 0.05) { VERTEX.x = s * (0.03 + x * cos(o)); VERTEX.y += x * sin(o); } nw = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}
void fragment() { float bord = smoothstep(0.10, 0.62, length(p.xz)), pli = step(0.0, normalize(nw).y * (FRONT_FACING ? 1.0 : -1.0)); vec3 c = mix(L(vec3(1.0, 0.95, 0.80)) * 1.5, L(vec3(1.0, 0.62, 0.28)) * 1.25, bord); ALBEDO = c * mix(0.72, 1.0, pli); }
