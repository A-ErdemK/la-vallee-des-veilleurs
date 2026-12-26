shader_type spatial;
render_mode specular_disabled, cull_disabled;
#include "commun.gdshaderinc"
#include "peinture.gdshaderinc"
#include "contour.gdshaderinc"
uniform vec3 teinte : source_color = vec3(1.0); uniform int genre = 0; uniform float tours = 16.0; uniform float ebreche = 0.0; uniform float grain = 1.0; uniform float detache = 0.0;      // 0 tissu, 1 paille tressée, 2 cuir, 3 fer forgé, 4 laine enroulée, 5 bordages d'une barque, 6 bronze
varying vec3 ob; varying float ha;
void vertex() { ob = VERTEX; ha = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y; }
void fragment() {
	if (ebreche > 0.0) { float an = atan(ob.x, ob.z), dent = pow(vn(vec2(an * 3.0 + 9.0, 1.5)), 3.0) * 0.16 + 0.018 * vn(vec2(an * 22.0, 4.0)); if (length(ob.xz) > ebreche - dent) discard; }      // bord mangé par la route
	vec2 q = vec2(atan(ob.x, ob.z) * 0.16, ob.y); vec3 c = teinte, n = NORMAL; float fa = FRONT_FACING ? 1.0 : -1.0;
	float gros = vn((vec2(q.x * 60.0, ob.y * 34.0) + ob.x * 7.0) * grain), fin = vn(vec2(q.x * 260.0, ob.y * 90.0) * grain); touche = gros * 0.7 + fin * 0.3;
	if (genre == 0) c *= 0.86 + 0.22 * gros + 0.10 * fin;
	if (genre == 1) {
		float r = UV.y * tours, k = floor(r), a = fract(UV.x * 54.0 + k * 0.5), br = abs(fract(r) - 0.5) * 2.0;
		float brin = smoothstep(1.0, 0.55, br) * (0.72 + 0.28 * sin(a * PI)); c *= mix(0.60, 1.12, brin) * (0.88 + 0.26 * h21(vec2(k, floor(UV.x * 54.0 + k * 0.5)))) * (0.85 + 0.3 * gros);
	}
	if (genre == 6) {                                                 // le bronze : brun doré, vert-de-gris qui coule des creux, lèvre polie par les coups, un seul reflet net posé au pinceau
		float ve = smoothstep(0.42, 0.62, 0.55 * vn(vec2(q.x * 90.0, ob.y * 5.0)) + 0.45 * gros + 0.18 * (UV.y < 0.35 ? 1.0 : 0.0)); c *= 0.70 + 0.55 * gros; c = mix(c, mix(L(vec3(0.20, 0.42, 0.38)), L(vec3(0.46, 0.66, 0.54)), fin), ve * 0.8);
		float re = dot(normalize(n * fa), normalize(vec3(-0.45, 0.35, 0.82))) + 0.05 * (gros - 0.5); c = mix(c, L(vec3(1.0, 0.80, 0.46)) * 1.15, smoothstep(0.940, 0.955, re) * 0.8); c = mix(c, c * vec3(0.45, 0.42, 0.62), smoothstep(0.42, 0.30, re) * 0.7); c = mix(c, L(vec3(0.93, 0.66, 0.30)), smoothstep(0.74, 0.80, UV.y) * (0.55 + 0.45 * fin));
	}
	if (genre == 5) {
		float pl = abs(UV.y * 2.0 - 1.0) * 5.0, li = abs(fract(pl) - 0.5) * 2.0, id = floor(pl); c *= mix(0.80, 1.16, h21(vec2(id, 3.0))) * mix(1.0, 0.42, smoothstep(0.80, 0.97, li)) * (0.80 + 0.34 * vn(vec2(UV.x * 46.0, UV.y * 160.0)));
		float bande = step(3.99, pl) * smoothstep(0.30, 0.42, vn(vec2(UV.x * 26.0, UV.y * 60.0))); c = mix(c, L(vec3(0.72, 0.62, 0.48)), bande * 0.85); if (fa < 0.0) c *= 0.62;      // une lisse blanchie, écaillée par l'eau
	}
	if (genre == 4) { float tr = sin((UV.y * 3.0 + UV.x * 2.0 + gros * 0.5) * TAU), an = UV.x * 260.0; c *= 0.70 + 0.34 * smoothstep(-0.7, 0.8, tr); c *= 0.92 + 0.16 * step(0.5, fract(UV.y * 26.0 + 0.5 * step(0.5, fract(an)))); }
	if (genre == 3) { c *= 0.66 + 0.40 * gros; c = mix(c, L(vec3(0.62, 0.64, 0.70)), smoothstep(0.66, 0.86, fin) * 0.45); c = mix(c, L(vec3(0.66, 0.44, 0.20)) * (0.8 + 0.4 * gros), smoothstep(0.86, 0.90, UV.y) * step(0.5, tours)); c += c * pow(clamp(ha * fa, 0.0, 1.0), 3.0) * 0.55; float re = dot(normalize(n * fa), normalize(vec3(-0.45, 0.35, 0.82))) + 0.05 * (gros - 0.5); c = mix(c, L(vec3(0.80, 0.80, 0.86)), smoothstep(0.950, 0.965, re) * 0.30); }
	if (genre == 2) c *= 0.78 + 0.35 * gros + 0.30 * smoothstep(0.72, 0.80, fin);
	ALBEDO = volume(c, ha * fa); ROUGHNESS = 1.0; NORMAL = n * fa;
	EMISSION = c * L(vec3(1.0, 0.75, 0.5)) * 0.03 + contour(n * fa, VIEW) * detache;
}
