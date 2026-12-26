shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "commun.gdshaderinc"
#include "crosse.gdshaderinc"
// trois crosses de braise en tourniquet derrière l'adversaire : une par contre réussi. À la troisième elles s'ouvrent, puis se consument l'une après l'autre : ce qu'il en reste est le temps qu'il reste pour frapper
uniform float n = 0.0; uniform float reste = 1.0; uniform float ouvre = 0.0; uniform float vie = 0.0; uniform float graine = 0.0; uniform float recul = 1.0;
void vertex() { vec4 v = VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0); v.xy += VERTEX.xy * length(MODEL_MATRIX[0].xyz); v.z -= recul; POSITION = PROJECTION_MATRIX * v; }
void fragment() {
	float t = floor(TIME * 12.0) / 12.0; vec2 q = (UV * 2.0 - 1.0) * vec2(1.0, -1.0) * 1.12; float l = length(q), tour = -t * 0.22 * ouvre + (1.0 - vie) * 0.9, d = -1.0, quel = 0.0, long_ = 0.0;
	q += (vec2(vnv(q * 9.0 + graine), vnv(q * 9.0 + 31.0)) - 0.5) * 0.050;
	for (int k = 0; k < 3; k++) {
		float a = float(k) * TAU / 3.0 + tour; vec2 p = mat2(vec2(cos(a), -sin(a)), vec2(sin(a), cos(a))) * q; p = (p - vec2(0.02, mix(0.16, 0.24, ouvre))) * mix(1.75, 1.35, ouvre); float s = p.y > -0.42 ? crosse(vec2(p.x, p.y - 0.02), 0.4) : -1.0; s = min(s, (p.y + 0.42) * 0.5);
		if (s > d) { d = s; quel = float(k); long_ = clamp((p.y + 0.4) / 1.2, 0.0, 1.0); } }
	float allume = step(quel + 0.5, n), feu_ = clamp(reste * 3.0 - quel, 0.0, 1.0), brule = mix(1.0, step(long_ + (vnv(q * 20.0 + t * 3.0) - 0.5) * 0.18, feu_ * 1.15), ouvre); allume *= brule;
	float fil = vnv(vec2(l * 30.0, atan(q.x, q.y) * 5.0 + t * 2.0)), dd = d + (fil - 0.5) * 0.030; vec3 c = teinte_feu(dd, 0.004, 0.030, 0.062, 0.090, 0.125); c = mix(L(vec3(0.07, 0.05, 0.12)), c, allume);
	float a_ = smoothstep(-0.020, -0.008, d) * mix(0.62, 1.0, allume), halo = smoothstep(1.1, 0.1, l) * smoothstep(-0.22, 0.05, d) * 0.34 * allume;
	ALBEDO = mix(L(vec3(1.0, 0.46, 0.14)) * 1.2, c, smoothstep(-0.020, -0.008, d)); ALPHA = max(a_, halo) * smoothstep(0.0, 0.25, vie);
}
