shader_type spatial;
render_mode specular_disabled;
#include "commun.gdshaderinc"
// fenêtres de la grande tour : noires tant que la vallée dort, puis quelques-unes s'éclairent à chaque feu rallumé, quand son onde atteint la tour
uniform bool porte = false;
varying vec2 q; varying float lit; varying float gr; varying float la;
float feu(vec4 f) { return smoothstep(2.0, 26.0, f.w); }
void vertex() {
	q = VERTEX.xy; float k = floor(INSTANCE_CUSTOM.r * 6.0 + 0.5); gr = INSTANCE_CUSTOM.g; la = INSTANCE_CUSTOM.a;
	float n = feu(feu0) + feu(feu1) + feu(feu2) + feu(feu3) + feu(feu4); lit = k > 4.5 ? feu(feu5) : clamp(n - k, 0.0, 1.0); if (porte) lit = clamp(n - 4.0, 0.0, 1.0); else lit *= 1.0 - INSTANCE_CUSTOM.b;                 // b : soufflée ; a : quelqu'un s'y tient
}
void fragment() {
	if (porte) {
		float pl = floor(q.x * 3.2 + 20.0), j = smoothstep(0.0, 0.06, min(fract(q.x * 3.2), 1.0 - fract(q.x * 3.2))), fer = step(abs(abs(q.y - 1.55) - 0.95), 0.085), v = vn(vec2(q.x * 26.0, q.y * 2.0 + pl * 7.0));
		vec3 c = L(vec3(0.46, 0.29, 0.21)) * (0.62 + 0.55 * v + 0.18 * h21(vec2(pl, 3.0))) * mix(0.35, 1.0, j); c = mix(c, L(vec3(0.20, 0.19, 0.24)) * (0.8 + 0.5 * v), fer); ALBEDO = c; ROUGHNESS = 1.0; EMISSION = L(vec3(1.0, 0.62, 0.28)) * lit * (1.0 - j) * 1.6;
	} else {
		float croix = min(smoothstep(0.03, 0.05, abs(q.x)), smoothstep(0.03, 0.05, abs(q.y - 1.35))), l2 = smoothstep(0.02, 0.035, abs(abs(q.y - 1.35) - 0.72)); float f = 0.88 + 0.12 * vn(vec2(TIME * 2.2 + gr * 50.0, gr * 9.0));
		vec3 ch = mix(L(vec3(1.0, 0.50, 0.17)), L(vec3(1.0, 0.80, 0.42)), smoothstep(1.5, 0.2, length((q - vec2(0.0, 0.9)) * vec2(1.6, 0.8)))) * f; ALBEDO = vec3(0.010, 0.008, 0.016); ROUGHNESS = 1.0; EMISSION = ch * lit * 1.9 * croix * l2;
		if (la > 0.0) {
			vec2 s = q - vec2((1.0 - la) * -0.95, 0.0); float ax = abs(s.x), chap = smoothstep(0.02, -0.02, max(ax - 0.40 * (1.98 - s.y) / 0.36, 1.60 - s.y)), corps = smoothstep(0.02, -0.02, max(ax - mix(0.34, 0.13, smoothstep(0.7, 1.55, s.y)), s.y - 1.62)), yeux = smoothstep(0.030, 0.012, length(vec2(ax - 0.055, s.y - 1.53)));
			EMISSION = mix(EMISSION, vec3(0.004, 0.004, 0.010), max(chap, corps)) + L(vec3(0.56, 0.72, 1.0)) * yeux * 2.2 * lit;
		}
	}
}
