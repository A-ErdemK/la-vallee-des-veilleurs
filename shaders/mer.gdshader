shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled;
#include "commun.gdshaderinc"
// mer de nuages autour de la vallée : des dômes serrés, peints en trois tons, qui dérivent et cachent la fin du monde
uniform vec3 pied : source_color; uniform vec3 crete : source_color; uniform vec3 clair : source_color; uniform vec3 soleil = vec3(0.0, 1.0, 0.0);
varying vec3 w; varying float bord;
vec4 domes(vec2 p, float g) {                                                                  // hauteur du dôme le plus haut, et sa pente : pas besoin de dériver
	vec2 c = floor(p); vec4 o = vec4(0.0, 0.0, 1.0, 0.0);
	for (int j = -1; j < 2; j++) for (int i = -1; i < 2; i++) {
		vec2 q = c + vec2(float(i), float(j)); float a = h21(q + g), b = h21(q * 1.7 + g + 5.3); vec2 d = p - q - vec2(a, b) * 0.8 - 0.1; float r = 0.62 + 0.38 * fract(a * 7.3), k = r * r - dot(d, d); if (k <= 0.0) continue;
		float h = sqrt(k) * (0.6 + 0.4 * b); if (h > o.w) o = vec4(d.x / r, sqrt(k) / r, d.y / r, h);
	}
	return o;
}
vec2 gliss() { return vec2(TIME * 0.55, TIME * 0.2); }
void vertex() { vec2 p = VERTEX.xz + gliss(); float h = domes(p / 44.0, 0.0).w * 15.0 + domes(p / 17.0, 3.0).w * 5.0 + (vn(p * 0.012) - 0.5) * 12.0; bord = UV.x; VERTEX.y += (h - 7.0) * smoothstep(0.0, 0.10, UV.x) * smoothstep(1.0, 0.6, UV.x); w = VERTEX; }
void fragment() {
	vec2 p = w.xz + gliss(); vec2 tr = (vec2(vn(p * 0.22), vn(p * 0.22 + 40.0)) - 0.5) * 3.4 + (vec2(vn(p * 0.8), vn(p * 0.8 + 9.0)) - 0.5) * 1.0; vec4 a = domes((p + tr) / 44.0, 0.0), b = domes((p + tr) / 17.0, 3.0), e = domes((p + tr) / 7.5, 8.0);
	float loin = smoothstep(150.0, 420.0, length(w - CAMERA_POSITION_WORLD)); vec3 n = normalize(a.xyz * 1.1 + b.xyz + e.xyz * 0.55 * (1.0 - loin)); float haut = a.w * 0.6 + b.w * 0.4, k = dot(n, normalize(soleil + vec3(0.0, 0.55, 0.0))) + (haut - 0.45) * 0.7;
	vec3 creux = mix(pied, crete, 0.58 - 0.16 * heure), c = mix(creux, pied, smoothstep(0.44, 0.52, k)); c = mix(c, mix(pied, clair, 0.75), smoothstep(0.74, 0.80, k)); c = mix(c, mix(clair, vec3(1.0), 0.30 * (1.0 - heure)), smoothstep(1.02, 1.07, k));
	ALBEDO = mix(c, pied, max(loin * 0.80, smoothstep(0.55, 1.0, bord)));
}
