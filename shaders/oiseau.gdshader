shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "commun.gdshaderinc"
// papier éclairé de l'intérieur : clair au centre, bord orangé, pli franc entre deux faces
uniform float force = 1.0;
varying vec3 p; varying vec3 nw;
void vertex() { p = VERTEX; nw = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz; }
void fragment() {
	if (force < fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))))) discard;
	float bord = smoothstep(0.10, 0.62, length(p.xz)), pli = step(0.0, normalize(nw).y * (FRONT_FACING ? 1.0 : -1.0));
	vec3 c = mix(L(vec3(1.0, 0.95, 0.80)) * 1.5, L(vec3(1.0, 0.62, 0.28)) * 1.25, bord); ALBEDO = c * mix(0.72, 1.0, pli);
}
