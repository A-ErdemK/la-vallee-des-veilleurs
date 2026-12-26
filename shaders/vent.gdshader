shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "commun.gdshaderinc"
// un trait de vent, comme au pinceau : il naît, file, fait parfois une boucle, puis s'efface par la queue
varying float v; varying float al; varying float u;
vec3 courbe(float k, vec4 d) {                                            // d : avancée, boucle, graine, force
	float s = clamp((k - 0.46) / 0.24, 0.0, 1.0), a = s * TAU, r = d.y;
	float z = (k - 0.24 * s * step(0.01, r)) * 1.0; return vec3(sin(k * 7.0 + d.z * 40.0) * 0.35 + s * r * 0.5, sin(k * 5.0 + d.z * 17.0) * 0.45 + r * (1.0 - cos(a)), -z * 9.0 - r * sin(a)); }
void vertex() {
	vec4 d = INSTANCE_CUSTOM; u = UV.x; v = UV.y * 2.0 - 1.0; vec3 a = (MODEL_MATRIX * vec4(courbe(u, d), 1.0)).xyz, b = (MODEL_MATRIX * vec4(courbe(u + 0.01, d), 1.0)).xyz;
	float t = d.x * 1.6, forme = smoothstep(t - 0.62, t - 0.12, u) * smoothstep(t + 0.004, t - 0.05, u); vec3 vers = CAMERA_POSITION_WORLD - a; float l = length(vers);
	a += normalize(cross(b - a, vers)) * v * forme * (0.022 + 0.0052 * l); al = forme * d.w * smoothstep(1.2, 3.5, l) * smoothstep(1.0, 0.93, u) * smoothstep(0.0, 0.05, u); POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(a, 1.0));
}
void fragment() { float sec = smoothstep(0.30, 0.62, vn(vec2(u * 60.0, v * 4.0))); ALBEDO = mix(L(vec3(1.0, 0.93, 0.80)), L(vec3(0.80, 0.86, 1.0)), smoothstep(0.45, 0.9, heure)); ALPHA = al * smoothstep(1.0, 0.45, abs(v)) * mix(1.0, sec, 0.45); }
