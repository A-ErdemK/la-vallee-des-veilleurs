shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "commun.gdshaderinc"
// papier huilé tendu sur des tiges : la flamme éclaire le bas, les plis restent sombres
uniform float bas = 0.0; uniform float haut = 0.57;      // où commence et finit le papier
varying vec3 o;
void vertex() { o = VERTEX; }
void fragment() {
	float a = atan(o.x, o.z), pli = smoothstep(0.10, 0.02, abs(fract(a / TAU * 8.0) - 0.5) * 0.8), h = clamp((o.y - bas) / (haut - bas), 0.0, 1.0), f = 0.9 + 0.1 * sin(TIME * 11.0) * sin(TIME * 7.3), grain = vn(vec2(a * 14.0, o.y * 60.0));
	vec3 c = mix(L(vec3(1.0, 0.90, 0.58)) * 1.7, L(vec3(0.93, 0.36, 0.12)) * 0.85, smoothstep(0.05, 0.95, h)) * (0.86 + 0.24 * grain) * f; c *= mix(1.0, 0.45, pli); c = mix(c, L(vec3(0.42, 0.16, 0.10)), smoothstep(0.035, 0.02, h) + smoothstep(0.012, 0.006, abs(h - 0.5)) * 0.6);
	ALBEDO = c * (FRONT_FACING ? 1.0 : 0.6);
}
