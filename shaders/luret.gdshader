shader_type spatial;
render_mode specular_disabled;
#include "commun.gdshaderinc"
#include "peinture.gdshaderinc"
uniform float braise = 0.0;                                      // la lumière au bout de la queue : éteinte tant qu'il se méfie
varying vec3 ob; varying float ha; varying vec4 co;
void vertex() { ob = VERTEX; co = COLOR; ha = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y; }
void fragment() {
	float an = atan(ob.x, ob.y - 0.3); float meche = vn(vec2(an * 34.0 + ob.x * 60.0, ob.z * 46.0 + ob.y * 30.0)), gros = vn(vec2(ob.z * 26.0 + ob.x * 14.0, ob.y * 30.0)); touche = meche * 0.6 + gros * 0.4;
	float q = 1.0 - co.a; vec3 c = pow(co.rgb, vec3(1.42)); float ty = clamp((ob.y - 0.478) / 0.118, 0.0, 1.0); if (ob.z > 0.20 && q < 0.1) c = mix(c, L(vec3(0.27, 0.29, 0.40)), 0.85 * smoothstep(1.0, 0.8, abs(ob.x) / (0.004 + 0.030 * sin(ty * PI * 0.85 + 0.25) * step(0.001, ty))) * step(0.481, ob.y) * step(ob.y, 0.60));      // la raie du front c *= 0.84 + 0.22 * gros + 0.14 * smoothstep(0.52, 0.66, meche); c = mix(c, c * vec3(0.62, 0.56, 0.72) , q * (1.0 - clamp(braise, 0.0, 1.0)) * 0.75);
	float bord = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5); c += c * bord * 0.35;                        // duvet pris dans la lumière
	ALBEDO = volume(c, ha); ROUGHNESS = 1.0;
	float fl = 0.6 + 0.4 * vn(vec2(ob.x * 60.0 + 3.0, ob.y * 40.0 - TIME * 22.0)); EMISSION = c * L(vec3(1.0, 0.78, 0.55)) * 0.05 + mix(L(vec3(0.98, 0.30, 0.06)), L(vec3(1.0, 0.70, 0.26)), pow(q * fl, 2.0)) * q * (0.35 + fl) * braise * 0.95;
}
