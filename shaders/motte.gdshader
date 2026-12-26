shader_type spatial;
render_mode specular_disabled, depth_draw_always, cull_disabled;
#include "commun.gdshaderinc"
#include "peinture.gdshaderinc"
// les plaques de terre que le coup soulève au bord des fentes ; elles retombent quand la terre se referme. INSTANCE_CUSTOM : retard, hauteur, hasard
uniform float age = 0.0; uniform float duree = 7.0; varying float ha; varying vec3 ob; varying float feu_;
void vertex() { float t = age - INSTANCE_CUSTOM.x * 0.10, k = clamp(t / 0.16, 0.0, 1.0), s = k * (1.0 + 0.55 * sin(k * PI)) * smoothstep(duree, duree * 0.80, age + INSTANCE_CUSTOM.z * 0.9); ob = VERTEX + INSTANCE_CUSTOM.xyz * 7.0; VERTEX *= mix(0.4, 1.0, k); VERTEX.y += (s - 1.0) * 0.95;
	if (s < 0.02) VERTEX *= 0.0; ha = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y; feu_ = exp(-age * 1.1) * (1.0 - UV.y); }
void fragment() { float g = vn(ob.xz * 20.0 + ob.y * 13.0), f = vn(ob.xy * 60.0 + ob.z * 40.0); touche = g * 0.6 + f * 0.4; vec3 c = mix(L(vec3(0.20, 0.135, 0.14)), L(vec3(0.46, 0.34, 0.28)), smoothstep(0.3, 0.7, touche));
	c = mix(c, L(vec3(0.36, 0.36, 0.22)), smoothstep(0.55, 0.85, ha) * 0.7); ALBEDO = volume(c, ha); ROUGHNESS = 1.0; EMISSION = L(vec3(1.0, 0.35, 0.08)) * feu_ * smoothstep(0.55, 0.75, g) * 1.2; ALPHA = 1.0; }      // transparent pour passer après la fente, qui repeint tout le sol
