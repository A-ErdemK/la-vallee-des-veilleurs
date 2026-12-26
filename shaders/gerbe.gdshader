shader_type spatial;
render_mode specular_disabled, cull_disabled, shadows_disabled;
#include "commun.gdshaderinc"
// la couronne d'eau d'un plongeon, dessinée à quinze images par seconde comme un dessin animé. COLOR.r : 0 la couronne, 1 les gouttes
uniform float age = 1.0; uniform float force = 1.0; uniform float gr = 0.0;
varying float a2; varying float haut; varying float go; varying vec2 u2;
void vertex() {
	a2 = floor(age * 12.0) / 12.0; go = COLOR.r; u2 = UV; haut = UV.y; float an = UV.x * TAU, m = 4.0 * a2 * (1.0 - a2); vec3 d = vec3(cos(an), 0.0, sin(an));
	if (go < 0.5) {
		float pic = 0.16 + 0.20 * vn(d.xz * 2.0 + gr) + (0.30 + 0.75 * vn(d.xz * 3.1 + gr * 1.7)) * pow(abs(sin(an * 6.5 + gr + 1.2 * sin(an * 2.0 + gr))), 5.0); float r = mix(0.22, 0.85, sqrt(a2)) * (0.6 + 0.4 * force);
		VERTEX = d * (r + UV.y * (0.16 + 0.55 * a2) * force * (0.4 + pic)) + vec3(0.0, UV.y * pic * m * 1.05 * force, 0.0);
	} else {
		float h = COLOR.g, k = COLOR.b; vec3 c = d * (0.25 + a2 * (0.7 + 1.5 * h)) * (0.6 + 0.6 * force) + vec3(0.0, (a2 * (2.2 + 3.2 * k) - a2 * a2 * 5.8) * force, 0.0); float t = (0.018 + 0.034 * h * h) * (1.0 - a2 * 0.5);
		vec3 dr = (inverse(MODEL_MATRIX) * vec4(INV_VIEW_MATRIX[0].xyz, 0.0)).xyz, ht = (inverse(MODEL_MATRIX) * vec4(INV_VIEW_MATRIX[1].xyz, 0.0)).xyz; VERTEX = c + (dr * (UV2.x - 0.5) + ht * (UV2.y - 0.5) * 1.5) * t * 2.0; u2 = UV2;
	}
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() {
	vec3 bl = L(vec3(0.97, 0.98, 0.96)), eau = L(vec3(0.45, 0.72, 0.80)); float bord;
	if (go < 0.5) { float n = vn(vec2(u2.x * 46.0 + gr, haut * 3.4 - a2 * 5.0)), s = smoothstep(0.12, 0.95, a2) * 0.95 + 0.10; if (n < s) discard; bord = step(0.62, haut + n * 0.3) + step(n, s + 0.12); eau = mix(eau, L(vec3(0.62, 0.84, 0.88)), haut); }
	else { if (length(u2 - 0.5) > 0.5 || a2 > 0.96) discard; bord = step(length(u2 - vec2(0.42, 0.58)), 0.34); }
	ALBEDO = mix(eau, bl, clamp(bord, 0.0, 1.0)); ROUGHNESS = 1.0; EMISSION = ALBEDO * 0.10;
}
