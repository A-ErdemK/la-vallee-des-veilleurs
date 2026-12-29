shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled, blend_premul_alpha;
#include "commun.gdshaderinc"
#include "braise_teinte.gdshaderinc"
// ce que le choc jette en l'air, une demi-seconde : des langues qui montent, se déchirent et retombent en rien
uniform vec3 teinte : source_color; uniform float chaude = 0.0; uniform float age = 0.0; uniform float duree = 0.62; uniform float graine = 0.0;
void vertex() { vec3 o = MODEL_MATRIX[3].xyz, v = CAMERA_POSITION_WORLD - o; v.y = 0.0; v = normalize(v); vec3 s = normalize(cross(vec3(0.0, 1.0, 0.0), v)); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + s * VERTEX.x + vec3(0.0, VERTEX.y, 0.0) + v * 0.4, 1.0); }
void fragment() {
	float u = age / duree, x = (UV.x - 0.5) * 2.0, y = 1.0 - UV.y, large = mix(0.30, 0.80, smoothstep(0.0, 0.5, u)) * (0.26 + 1.05 * smoothstep(0.0, 0.55, y));
	float n1 = fbm(vec2(x * 2.6 + graine, y * 1.8 - age * 6.0)), n2 = fbm(vec2(x * 6.5 - graine + n1, y * 4.2 - age * 11.0)), n3 = vn(vec2(x * 20.0, y * 13.0 - age * 22.0));
	float monte = smoothstep(0.0, 0.22, u), langue = vn(vec2(x * 3.4 + graine * 3.0, graine + age * 2.2)), haut = monte * (0.28 + 0.52 * n1 + 0.62 * langue * langue) * (1.0 - 0.35 * u) * (1.0 - 0.55 * x * x), corps = (1.0 - smoothstep(0.15, 1.0, abs(x + (n1 - 0.5) * 0.34 * y) / max(large, 0.01))) * smoothstep(-0.02, 0.10, y - 0.9 * x * x + 0.03);
	float h = corps * (1.0 - y / max(haut, 0.01)) * 1.25 + (n2 - 0.5) * 1.0 + (n3 - 0.5) * 0.24 - 1.15 * smoothstep(0.25, 1.0, u); h = clamp(h * smoothstep(0.0, 0.10, corps), 0.0, 1.0);
	float al = smoothstep(0.10, 0.55, h) * smoothstep(1.4, 3.4, -VERTEX.z); ALBEDO = chaleur_de(h, teinte, chaude) * al; ALPHA = al * 0.68;
}
