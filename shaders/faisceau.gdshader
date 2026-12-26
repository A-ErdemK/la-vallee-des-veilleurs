shader_type spatial;
render_mode unshaded, blend_add, cull_front, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
uniform vec3 teinte : source_color = vec3(1.0, 0.7, 0.35); uniform float force = 0.5; uniform float traits = 0.0;
varying vec3 no; varying vec3 vi;
void vertex() { no = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz; vi = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - CAMERA_POSITION_WORLD; }
void fragment() {
	float d = length(vi.xz), b = pow(abs(dot(normalize(no.xz), normalize(vi.xz))), 2.2), h = 1.0 - UV.y;
	float a = b * pow(1.0 - h, 1.6) * smoothstep(0.0, 0.03, h);
	if (traits > 0.0) {                                                 // filets d'air chaud, fins, qui montent en spirale
		float x = UV.x * 26.0 + h * 5.0 + sin(h * 9.0 + TIME * 0.4) * 0.35, k = floor(x), f = abs(fract(x) - 0.5), r = h21(vec2(k, 3.0)), y = fract(h * 1.3 - TIME * (0.16 + 0.16 * r) + r * 7.0);
		a = step(0.35, r) * smoothstep(0.075, 0.0, f) * smoothstep(0.0, 0.10, y) * smoothstep(0.42, 0.12, y) * smoothstep(0.0, 0.10, h) * smoothstep(0.75, 0.25, h) * 0.5; }
	ALBEDO = teinte * a * force * smoothstep(3.0, 14.0, d + traits * 14.0);
}
