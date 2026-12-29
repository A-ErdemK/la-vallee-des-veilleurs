shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled;
#include "commun.gdshaderinc"
// montagnes peintes : un versant éclairé, un versant bleu, neige au sommet, brume au pied. Les pics nommés viennent de scripts/lointains.gd
uniform vec3 pied : source_color; uniform vec3 crete : source_color; uniform vec3 clair : source_color; uniform vec3 soleil = vec3(0.0, 1.0, 0.0); uniform float rang = 0.0; uniform float base = 90.0; uniform float haut = 0.0; uniform float couches = 0.0;
varying vec3 w; varying vec3 n;
void vertex() { w = VERTEX; n = NORMAL; }
void fragment() {
	vec3 m = normalize(n); if (dot(m.xz, w.xz) > 0.0) m = -m; if (m.y < 0.0) m.y = -m.y;
	float g = vn(vec2(w.x + w.z, w.y * 1.5) * 0.11) - 0.5, f = vn(vec2(w.x - w.z, w.y * 2.2) * 0.34) - 0.5, k = dot(m, normalize(soleil + vec3(0.0, 0.25, 0.0))) + g * 0.30 + f * 0.16;
	vec3 ombre = crete * 0.90, c = mix(ombre, mix(crete, clair, 0.22), smoothstep(0.05, 0.46, k)); c = mix(c, mix(crete, clair, 0.42), smoothstep(0.40, 0.78, k)); c *= 0.86 + 0.56 * (0.5 + 0.6 * f + 0.7 * g) * 0.5; if (haut > 0.0) c = mix(c, mix(pied, clair, 0.12), 0.82 * (1.0 - 0.32 * heure));      // l'air entre eux et nous : un pic reste plus pâle que la crête devant lui

	if (couches > 0.0) {                                                    // les tables et les tours de roche : des bancs inégaux, et des coulées sombres
		float b = vn(vec2(w.y * 0.16 + 3.0, (w.x + w.z) * 0.004)), fi = vn(vec2(w.y * 0.55, (w.x - w.z) * 0.01)), co = vn(vec2(atan(w.x, w.z) * 90.0, w.y * 0.03));
		c *= mix(vec3(0.91, 0.90, 0.95), vec3(1.05, 1.03, 1.0), smoothstep(0.42, 0.52, b)); c *= mix(0.90, 1.0, smoothstep(0.36, 0.44, fi)); c *= mix(0.88, 1.0, smoothstep(0.32, 0.42, co)); c = mix(c, mix(crete, clair, 0.40), smoothstep(0.80, 0.90, m.y) * 0.8); }
	float ns = haut > 0.0 ? haut * 0.34 : base * 0.20, neige = smoothstep(0.0, 1.5, ns - UV.x + g * ns * 1.1 + f * ns * 0.5 - step(k, 0.22) * ns * 0.30) * step(0.5, rang) * (1.0 - couches) * (haut > 0.0 ? 1.0 : smoothstep(0.95, 1.05, UV.y + 0.15)); c = mix(c, mix(crete, mix(clair, vec3(1.0), 0.18 * (1.0 - heure)), k > 0.22 ? 0.86 : mix(0.40, 0.55, heure)), neige);
	c = mix(c, mix(pied, clair, 0.30) * 1.02, 0.80 * pow(max(dot(normalize(w - CAMERA_POSITION_WORLD), normalize(soleil + vec3(0.0, 0.04, 0.0))), 0.0), 7.0) * (1.0 - smoothstep(0.45, 0.68, heure)));      // devant le soleil, l'air doré avale le relief : jamais un pic plus sombre que la crête devant lui
	float nappe = 25.0 + (vn(w.xz * 0.045 + TIME * 0.03) - 0.5) * 16.0 + g * 8.0;                  // les nuages lèchent le pied des pics
	ALBEDO = mix(pied, c, max(smoothstep(0.02, 0.72, UV.y + g * 0.10), 0.62 * step(rang, 0.5) * smoothstep(-0.05, 0.25, UV.y)) * mix(smoothstep(nappe - 5.0, nappe + 17.0, w.y), 1.0, max(step(1.5, rang), 0.55 * step(rang, 0.5))));
}
