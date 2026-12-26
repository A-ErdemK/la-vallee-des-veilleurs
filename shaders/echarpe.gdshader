shader_type spatial;
render_mode specular_disabled, cull_disabled;
#include "commun.gdshaderinc"
// l'écharpe de la tour : deux longs pans rouges, accrochés d'un côté, que le vent couche vers l'est. UV.y : 0 à l'attache, 1 au bout ; CUSTOM.x : retard du pan
uniform float retard = 0.0; uniform vec3 vent = vec3(0.92, 0.0, 0.38); uniform bool noeud = false;
varying vec3 w; varying float t; varying float pli; varying vec2 f;
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; t = UV.y; pli = 0.0;
	if (!noeud) {
		float g = 0.62 + 0.38 * vnv(vec2(TIME * 0.35 + retard, 3.0)), p = t * 9.0 - TIME * 2.3 - retard, L0 = 17.0 - retard * 2.0; vec3 v = normalize(vent), c = normalize(cross(v, vec3(0.0, 1.0, 0.0)));
		vec3 axe = v * t * L0 * g * 0.92 - vec3(0.0, 1.0, 0.0) * (t * L0 * (1.0 - g) * 1.15 + t * t * 3.2); pli = sin(p) * t; float bat = pli * 1.05 + sin(p * 0.53 + 1.0) * t * 1.3;
		vec3 larg = normalize(vec3(0.0, 1.0, 0.0) + c * 0.55 * cos(p * 0.8)) * (UV.x - 0.5) * (1.9 + t * 0.7); vec3 o = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz + axe + c * bat + larg; w = o; VERTEX = (inverse(MODEL_MATRIX) * vec4(o, 1.0)).xyz; NORMAL = normalize(mat3(inverse(MODEL_MATRIX)) * normalize(c + v * cos(p) * 0.7));
	}
	f = feux(w);
}
void fragment() {
	if (!noeud) { float d = vn(vec2(UV.x * 34.0 + retard * 9.0, 2.0)) * 0.055 + 0.05 * abs(fract(UV.x * 3.0) - 0.5); if (UV.y > 1.0 - d || h21(floor(vec2(UV.x * 11.0, UV.y * 60.0)) + retard) < smoothstep(0.80, 1.05, UV.y) * 0.5) discard; }
	vec3 c = L(vec3(0.80, 0.15, 0.11)) * (0.74 + 0.30 * vn(vec2(UV.x * 70.0, UV.y * 340.0)) + 0.26 * pli); float bord = smoothstep(0.075, 0.055, min(UV.x, 1.0 - UV.x)); if (!noeud) c = mix(c, L(vec3(0.95, 0.62, 0.26)), bord);
	else c *= 0.62 + 0.5 * abs(sin((UV.y * 3.0 + UV.x * 5.0) * 3.14159));
	ALBEDO = c; ROUGHNESS = 1.0; BACKLIGHT = c * 0.7; EMISSION = c * (0.05 + L(vec3(1.0, 0.55, 0.2)) * (f.x + f.y * 0.3)); if (!FRONT_FACING) NORMAL = -NORMAL;
}
