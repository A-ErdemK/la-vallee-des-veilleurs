shader_type spatial;
render_mode specular_disabled;
#include "commun.gdshaderinc"
// braise de la hampe : croûte noire, veines qui respirent
uniform float souffle = 0.0; varying vec3 ob;
void vertex() { ob = VERTEX; }
void fragment() {
	float v = vn(ob.xy * 95.0 + ob.z * 60.0 + vec2(0.0, -TIME * 0.35)), r = 0.72 + 0.28 * sin(TIME * 1.7 + v * 5.0); float k = smoothstep(0.34, 0.72, v) * r + souffle;
	ALBEDO = L(vec3(0.10, 0.05, 0.04)); ROUGHNESS = 1.0; EMISSION = mix(L(vec3(0.85, 0.16, 0.04)), L(vec3(1.0, 0.66, 0.26)), k) * (0.9 + 2.6 * k);
}
