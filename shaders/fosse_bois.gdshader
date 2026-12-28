// Vieux chêne fendu, ferrures rouillées (B = 0.25), cordes de chanvre (B = 0.75).
shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;
#include "res://shaders/fosse_commun.gdshaderinc"
varying vec3 w; varying vec3 nw; varying vec3 lo;
uniform float proche = 0.0;
uniform vec3 devant = vec3(0.0, 0.0, 99999.0);
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - origine;
	nw = mat3(MODEL_MATRIX) * NORMAL;
	lo = VERTEX * length(MODEL_MATRIX[0].xyz);
}
void fragment() {
	if (proche > 0.0 && !IN_SHADOW_PASS && ouvert(VERTEX, (VIEW_MATRIX * vec4(devant, 1.0)).xyz, proche, FRAGCOORD.xy)) discard;
	vec3 cam = CAMERA_POSITION_WORLD - origine;
	vec3 v = w - cam; float dist = length(v); v /= dist;
	if (!IN_SHADOW_PASS && dist < 7.5 && fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) > smoothstep(4.0, 7.5, dist)) discard;
	vec3 n = normalize(nw);
	float fil = texture(bruit, vec2((lo.x + lo.z) * 0.62, lo.y * 0.11)).a;
	vec4 g = texture(bruit, vec2((lo.x - lo.z) * 0.33, lo.y * 0.33));
	vec3 base = mix(vec3(0.028, 0.017, 0.009), vec3(0.078, 0.050, 0.028), smoothstep(0.30, 0.72, fil * 0.7 + g.g * 0.3));
	float eclat = 0.008;
	if (COLOR.b > 0.6) base = vec3(0.19, 0.125, 0.055) * (0.45 + 0.9 * texture(bruit, vec2(lo.y * 6.0 + lo.x * 4.0, lo.z * 5.0)).a);
	else if (COLOR.b > 0.1) { base = mix(vec3(0.020, 0.013, 0.010), vec3(0.085, 0.032, 0.010), g.r); eclat = 0.05; }
	n = normalize(n + (vec3(fil, g.g, g.b) - 0.5) * 0.5);
	vec3 c = eclairer(base, n, v, 10.0, eclat, 0.55 + 0.45 * smoothstep(-0.1, 1.4, w.y), w.y);
	ALBEDO = mix(c, brume_teinte(v), brume(w, cam));
}
