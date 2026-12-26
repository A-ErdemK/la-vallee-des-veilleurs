shader_type spatial;
render_mode specular_disabled, cull_disabled, fog_disabled;
#include "commun.gdshaderinc"
// le chapeau de la tour : des rangs de bardeaux usés, un bandeau rouge, la mousse au nord
uniform float rangs = 13.0; uniform float bande = 0.60; uniform vec4 brume = vec4(0.0);
varying vec3 w; varying vec3 wn; varying vec2 f;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); f = feux(w); }
void fragment() {
	vec3 n = normalize(wn); float r = UV.y * rangs, k = floor(r), nb = floor(mix(92.0, 14.0, (k + 0.5) / rangs)), a = UV.x * nb + mod(k, 2.0) * 0.5, id = h21(vec2(floor(a), k + 3.0)), y = fract(r), jx = min(fract(a), 1.0 - fract(a)), ec = fwidth(a);
	float grain = vn(vec2(UV.x * 900.0, UV.y * 30.0)), tache = fbm(w.xz * 0.5 + w.y * 0.3), fin = smoothstep(0.5, 0.12, ec);
	vec3 c = mix(L(vec3(0.62, 0.36, 0.23)), L(vec3(0.80, 0.55, 0.36)), id) * (0.72 + 0.42 * grain + 0.25 * (tache - 0.5));
	c *= mix(0.86, mix(0.42, 1.0, smoothstep(0.02, 0.09, jx)) * mix(0.55, 1.12, smoothstep(1.0, 0.72, y)), fin);      // l'ombre du rang du dessus, puis l'arête claire du bardeau
	float ro = step(abs(UV.y - bande), 0.5 * 2.0 / rangs); c = mix(c, L(vec3(0.72, 0.13, 0.10)) * (0.75 + 0.4 * grain), ro);
	c = mix(c, L(vec3(0.42, 0.47, 0.22)) * (0.7 + 0.6 * grain), smoothstep(0.56, 0.72, tache * 0.8 + 0.16 * -n.z + 0.12 * grain) * (1.0 - ro) * 0.85);
	if (n.y < 0.0) c = L(vec3(0.34, 0.20, 0.15)) * (0.7 + 0.5 * step(0.12, fract(UV.x * 48.0)) * grain);                            // dessous : les chevrons
	ALBEDO = c; ROUGHNESS = 1.0; EMISSION = c * L(vec3(1.0, 0.55, 0.2)) * (f.x + f.y * (n.y < 0.0 ? 0.9 : 0.22));
	if (brume.a > 0.0) { float kb = brume.a * mix(1.0, 0.22, smoothstep(44.0, 82.0, w.y)) * smoothstep(40.0, 190.0, distance(w, CAMERA_POSITION_WORLD)); ALBEDO *= (1.0 - kb) * mix(vec3(0.62, 0.56, 0.66), vec3(1.0), max(heure, smoothstep(190.0, 60.0, distance(w, CAMERA_POSITION_WORLD)))); EMISSION = EMISSION * (1.0 - kb) + brume.rgb * kb; }      // la tour sort de la brume : le pied s'y noie, la tête reste nette (son brouillard à elle, réglé par monde.regler)
}
