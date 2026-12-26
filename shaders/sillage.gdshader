shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "commun.gdshaderinc"
// ruban peint : bords doux, attaque effacée, matière sèche ; en mode écume il se casse en touches
uniform float ecume = 0.0; varying float dist_; varying float al;
void vertex() { dist_ = UV2.x; al = UV2.y; }
void fragment() {
	float x = abs(UV.y * 2.0 - 1.0), n = vn(vec2(dist_ * 22.0, UV.y * 7.0)), g = vn(vec2(dist_ * 60.0 + 9.0, UV.y * 20.0));
	float bord = smoothstep(1.0, 0.25, x + (n - 0.5) * 0.7), casse = smoothstep(0.30 + UV.x * 0.35, 0.48 + UV.x * 0.35, n * 0.7 + g * 0.3 + (1.0 - x) * 0.18);
	ALBEDO = mix(mix(L(vec3(1.0, 0.92, 0.76)), L(vec3(0.97, 0.95, 0.92)), ecume), L(vec3(0.74, 0.82, 1.0)), smoothstep(0.45, 0.9, heure)); ALPHA = al * mix(bord * (0.55 + 0.45 * n), casse, ecume);
}
