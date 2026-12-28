// La gueule du four : la lueur vient du dedans. Fond bleu de gaz très sombre, langues lentes et douces, jamais de blanc.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://shaders/fonderie_commun.gdshaderinc"
varying vec3 w; varying vec3 lo;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - origine; lo = VERTEX; }
float langue(float x, float y, float t) {                     // des sinus croisés : lisse à toute distance
	float a = sin(x * 2.1 + sin(y * 1.3 - t * 1.1) * 1.4 + t * 0.35);
	float b = sin(x * 3.7 - sin(y * 0.9 - t * 0.8) * 1.9 - t * 0.27);
	return 0.5 + 0.28 * a + 0.22 * b;
}
void fragment() {
	float x = atan(lo.x, lo.z) * 6.4;
	float l = langue(x, lo.y, temps * 0.9);
	float haut = smoothstep(1.2 + 3.0 * l, 0.3, lo.y - 0.2);   // les langues montent du lit
	float creux = 1.0 - smoothstep(0.3, 1.7, abs(x));
	vec3 c = vec3(0.004, 0.008, 0.030) + vec3(0.018, 0.050, 0.200) * creux * smoothstep(5.0, 0.5, lo.y);
	c += vec3(0.045, 0.140, 0.620) * haut * (0.35 + 0.65 * creux);
	c += vec3(0.120, 0.300, 0.550) * smoothstep(1.5, 0.2, lo.y) * creux * l;
	c *= 0.90 + 0.06 * sin(temps * 2.3) + 0.04 * sin(temps * 5.1 + 1.7);
	ALBEDO = mix(c, brume_teinte(normalize(w - CAMERA_POSITION_WORLD + origine)), brume(w, CAMERA_POSITION_WORLD - origine) * 0.25);
}
