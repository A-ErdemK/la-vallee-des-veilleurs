shader_type spatial;
render_mode specular_disabled, cull_disabled;
#include "commun.gdshaderinc"
#include "peinture.gdshaderinc"
#include "contour.gdshaderinc"
varying float ha;
void vertex() { ha = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y; }
uniform vec3 dehors : source_color = vec3(0.13, 0.215, 0.30); uniform vec3 dedans : source_color = vec3(0.78, 0.23, 0.10);
uniform float etoiles = 0.0; uniform float eclair = 0.0;                                    // une étoile brodée s'allume toutes les sept lucioles
uniform float braise = 0.0;                                                                // récompense : l'ourlet et la frise couvent comme une braise
// six étoiles à quatre branches, en arc sur le dos de la cape : d'abord un simple fil, puis de l'or qui luit
vec2 etoile(vec2 uv) {
	vec2 o = vec2(0.0);
	for (int i = 0; i < 6; i++) {
		float k = (floor(float(i) * 0.5) + 0.5) * (i % 2 == 0 ? -1.0 : 1.0); vec2 q = (uv - vec2(0.5 + k * 0.128, 0.40 + 0.017 * k * k)) * vec2(1.0, 1.15) / (0.066 + 0.010 * float(i < 2)); if (max(abs(q.x), abs(q.y)) > 1.3) continue;
		float f = sqrt(abs(q.x)) + sqrt(abs(q.y)), a = clamp(etoiles - float(i), 0.0, 1.0), plein = smoothstep(1.02, 0.92, f), fil = smoothstep(0.10, 0.03, abs(f - 0.97)) * step(max(abs(q.x), abs(q.y)), 1.05);
		o = max(o, vec2(mix(fil * 0.55, plein, a), a * (plein + 0.35 * smoothstep(1.3, 0.1, length(q)))));
	}
	return o;
}
// une flamme brodée sur chacune des cinq pointes, une par foyer : simple fil tant qu'il est éteint, braise vivante dès qu'il brûle
vec3 foyers(vec2 uv) {
	int i = int(clamp(floor(uv.x * 5.0), 0.0, 4.0)); float w = i == 0 ? feu0.w : (i == 1 ? feu1.w : (i == 2 ? feu2.w : (i == 3 ? feu3.w : feu4.w)));
	float a = smoothstep(0.1, 14.0, w), neuf = a * smoothstep(80.0, 30.0, w); vec2 q = vec2(uv.x - (float(i) + 0.5) * 0.2, 0.745 - uv.y) / vec2(0.047, 0.088); if (abs(q.x) > 1.6 || abs(q.y) > 1.5) return vec3(0.0);
	float h = clamp(q.y * 0.5 + 0.5, 0.0, 1.0); q.x -= 0.62 * sin(h * 4.6 - 0.9) * h * (i % 2 == 0 ? 1.0 : -1.0) + a * 0.14 * h * sin(TIME * 3.1 + float(i) * 1.9 + h * 3.0);
	float l = 1.95 * pow(h, 0.42) * pow(1.0 - h, 1.15), d = abs(q.x) - l, bas = step(-1.0, q.y) * step(q.y, 1.0);
	float plein = smoothstep(0.05, -0.05, d) * bas, fil = smoothstep(0.17, 0.07, abs(d + 0.06)) * bas, coeur = smoothstep(0.02, -0.16, abs(q.x) - l * 0.55 + smoothstep(0.30, 0.62, h) * 0.6) * bas;
	return vec3(mix(fil * 0.62, plein, a), a * (plein * (0.55 + 0.75 * coeur) + 0.30 * smoothstep(1.5, 0.2, length(q))) * (1.0 + 2.2 * neuf), coeur * a);
}
// bas déchiré : cinq longues pointes, chacune avec ses accrocs
float pan(float x) { float k = x * 5.0, q = abs(fract(k) - 0.5) * 2.0; return 1.0 - (0.20 + 0.10 * h21(vec2(floor(k), 3.0))) * pow(q, 1.5) - 0.035 * vn(vec2(x * 46.0, 2.0)) - 0.10 * smoothstep(0.80, 1.0, vn(vec2(x * 17.0, 7.0))); }
void fragment() {
	float fin_ = pan(UV.x) - UV.y; if (fin_ < 0.0) discard;
	float bord = max(smoothstep(0.022, 0.012, fin_), max(smoothstep(0.045, 0.035, UV.x), smoothstep(0.955, 0.965, UV.x)));
	float frise = smoothstep(0.012, 0.004, abs(fin_ - 0.075)) * smoothstep(0.30, 0.55, vn(UV * vec2(40.0, 9.0)));
	float nx = abs(fract(UV.x * 5.0 + 0.5) - 0.5) / 5.0, nerf = smoothstep(0.0075, 0.0035, nx - 0.003 * UV.y) * smoothstep(0.10, 0.22, UV.y) * step(0.05, UV.x) * step(UV.x, 0.95);      // nervures cousues, du dos jusqu'aux pointes
	vec3 c = mix(dehors, dedans, max(max(bord, nerf * 0.85), frise * 0.9)); if (!FRONT_FACING) c = dedans * 0.82;
	vec2 et = etoile(UV); c = mix(c, mix(dedans * 0.75, vec3(1.0, 0.74, 0.30), step(0.01, et.y)), et.x);
	vec3 fo = foyers(UV); c = mix(c, mix(dedans * 0.80, mix(vec3(1.0, 0.44, 0.12), vec3(1.0, 0.80, 0.38), fo.z), step(0.01, fo.y)), fo.x);
	float gros = vn(UV * vec2(13.0, 26.0)), fin = vn(UV * vec2(120.0, 40.0)); touche = gros * 0.6 + fin * 0.4;
	c *= 0.80 + 0.26 * gros + 0.14 * fin; c *= 1.0 - 0.22 * smoothstep(0.30, 0.08, abs(fract(UV.x * 5.0 + (gros - 0.5) * 0.5) - 0.5)) * smoothstep(0.0, 0.35, UV.y);   // plis tombants
	c = mix(c, c * vec3(0.80, 0.70, 0.62), smoothstep(0.82, 1.0, UV.y + (gros - 0.5) * 0.25) * 0.7);                                                        // bas usé par la route
	ALBEDO = volume(c, ha * (FRONT_FACING ? 1.0 : -1.0)); ROUGHNESS = 1.0; BACKLIGHT = mix(dehors * 1.2, dedans, 0.45) * 0.9; EMISSION = c * 0.10 + mix(L(vec3(1.0, 0.40, 0.10)), L(vec3(1.0, 0.76, 0.34)), fo.z) * fo.y * (0.62 + 0.16 * sin(TIME * 3.7 + floor(UV.x * 5.0) * 2.1)) * (FRONT_FACING ? 1.0 : 0.35) + L(vec3(1.0, 0.76, 0.34)) * et.y * (0.75 + 0.25 * sin(TIME * 2.2 + UV.x * 20.0) + eclair * 3.0) + L(vec3(1.0, 0.56, 0.20)) * max(bord, frise) * braise * (0.55 + 0.65 * vn(vec2(UV.x * 30.0, UV.y * 30.0 - TIME * 1.4))); NORMAL = FRONT_FACING ? NORMAL : -NORMAL; EMISSION += contour(NORMAL, VIEW) * 0.8;
}
