shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never, blend_premul_alpha;
#include "commun.gdshaderinc"
#include "braise_teinte.gdshaderinc"
// le fer d'un géant qui s'embrase avant de frapper : un tranchant blanc, des flammes couchées du côté du dos, toujours face à l'oeil
uniform vec3 teinte : source_color; uniform float chaude = 0.0; uniform float force = 0.0; uniform float vif = 0.0; uniform float long = 3.0; uniform float large = 0.9; uniform float graine = 0.0; uniform float arc = 0.0; varying float ax; varying float ay;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz, a = normalize(MODEL_MATRIX[1].xyz), f = normalize(MODEL_MATRIX[0].xyz); float x = UV.x; vec3 p = o + a * x * long + f * arc * 4.0 * x * (1.0 - x);      // une faux se cambre
	vec3 s = normalize(cross(a, normalize(CAMERA_POSITION_WORLD - p))); if (dot(s, f) < 0.0) s = -s; ax = x; ay = UV.y;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + s * (UV.y - 0.30) * large * (1.0 + 0.35 * vif), 1.0);
}
void fragment() {
	float t = TIME + graine, y = (ay - 0.30) * large, m = ax * long, bout = smoothstep(0.0, 0.30, ax) * smoothstep(1.0, 0.74, ax);
	float n1 = fbm(vec2(m * 1.1 - t * 2.2, y * 2.6 - t * 1.5)), n2 = fbm(vec2(m * 2.9 - t * 4.4 + n1, y * 6.5 - t * 3.6)), n3 = vn(vec2(m * 9.0 - t * 9.0, y * 18.0 - t * 6.0));
	float w = 0.030 * large, haut = large * (0.16 + 0.62 * n1) * (0.35 + 0.65 * force) * bout, u = (y - w) / max(haut, 0.001);
	float h = y > 0.0 ? 0.86 - u * 0.95 + (n2 - 0.5) * 1.05 * smoothstep(0.0, 0.5, u) + (n3 - 0.5) * 0.22 : 0.86 - max(-y - w, 0.0) / (0.055 * large);
	h = clamp(h * bout * smoothstep(1.0, 0.80, ay), 0.0, 1.0) * smoothstep(0.0, 0.35, force); float fil = smoothstep(w * 1.3, w * 0.35, abs(y)) * bout * force;
	vec3 c = chaleur_de(h, teinte, chaude) + (teinte * 0.6 + vec3(1.3)) * fil; float al = max(smoothstep(0.05, 0.55, h) * 0.86, fil) * smoothstep(1.2, 3.0, -VERTEX.z);
	ALBEDO = c * al; ALPHA = al * 0.8;
}
