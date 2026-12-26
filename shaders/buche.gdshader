shader_type spatial;
render_mode specular_disabled;
#include "commun.gdshaderinc"
#include "peinture.gdshaderinc"
// une bûche : bois peint, puis charbon craquelé dont les fentes respirent quand le feu a pris
uniform float vie = 0.0; varying vec3 o;
void vertex() { o = VERTEX; }
void fragment() {
	float a = atan(o.x, o.z), ec = vn(vec2(a * 1.6, o.y * 2.6)), fi = vn(vec2(a * 11.0, o.y * 3.0)), fe = abs(vn(vec2(a * 1.3 + 7.0 + 0.6 * fi, o.y * 4.4)) - 0.5) * 2.0; touche = fi;
	vec3 bois = mix(L(vec3(0.24, 0.13, 0.10)), L(vec3(0.46, 0.29, 0.19)), fi * 0.7 + ec * 0.3), noir = mix(L(vec3(0.07, 0.05, 0.06)), L(vec3(0.30, 0.25, 0.25)), step(0.66, fi) * 0.7);
	float b = smoothstep(0.20, 0.06, fe) * vie, p = 0.65 + 0.35 * sin(TIME * 2.6 + ec * 9.0); ALBEDO = volume(mix(bois, noir, vie * 0.9), NORMAL.y); ROUGHNESS = 1.0; EMISSION = mix(L(vec3(0.9, 0.16, 0.04)), L(vec3(1.0, 0.62, 0.20)) * 1.6, b * p) * b * p * 2.2;
}
