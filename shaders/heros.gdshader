shader_type spatial;
render_mode specular_disabled, cull_disabled;
#include "commun.gdshaderinc"
#include "peinture.gdshaderinc"
#include "contour.gdshaderinc"
uniform vec3 peau : source_color = vec3(0.20, 0.17, 0.19); uniform vec3 pantalon : source_color = vec3(0.17, 0.18, 0.24); uniform vec3 bottes : source_color = vec3(0.25, 0.16, 0.13); uniform vec3 tunique : source_color = vec3(0.27, 0.28, 0.35); uniform vec3 gants : source_color = vec3(0.30, 0.19, 0.15);
varying vec3 z; varying float ha; varying float devant;
void vertex() { z = COLOR.rgb; devant = UV2.x; ha = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y; }
void fragment() {
	float h = z.y * 1.8; float zx = z.x > 0.15 && z.x < 0.55 ? (h < 0.40 ? 0.45 : 0.25) : z.x; vec3 c = zx < 0.15 ? peau : zx < 0.35 ? pantalon : zx < 0.55 ? bottes : zx < 0.75 ? tunique : gants;
	vec2 q = vec2(z.z * 2.0, h); float gros = vn(q * vec2(22.0, 30.0)), fin = vn(UV * 150.0); touche = gros * 0.65 + fin * 0.35;
	// plis du tissu : traits sombres en biais, plus serrés aux genoux, aux chevilles et aux coudes
	float serre = max(max(smoothstep(0.16, 0.0, abs(h - 0.52)), smoothstep(0.10, 0.0, abs(h - 0.34))), smoothstep(0.14, 0.0, abs(h - 1.16)));
	float pli = smoothstep(0.34, 0.20, abs(fract(h * 11.0 + z.z * 3.5 + gros * 1.6) - 0.5)) * smoothstep(0.42, 0.62, vn(q * vec2(9.0, 7.0) + 3.0));
	bool tissu = (zx > 0.15 && zx < 0.35) || (zx > 0.55 && zx < 0.75);
	if (tissu) c *= 1.0 - pli * mix(0.14, 0.34, serre);
	if (zx > 0.55 && zx < 0.75 && FRONT_FACING) {                                                    // veste croisée : le pan gauche passe sur le droit, bord en cuir cousu
		float x = z.z - 0.5, hc = clamp((h - 1.0) / 0.48, 0.0, 1.0), g1 = x - mix(0.10, -0.075, hc), g2 = x + mix(0.02, -0.075, hc); bool av = devant > 0.0;
		if (av && h > 1.0) { float b1 = abs(g1), b2 = abs(g2) + step(0.0, -g1) * 0.0; vec3 liser = L(vec3(0.62, 0.50, 0.36)) * (0.8 + 0.35 * gros); if (g1 < 0.0 && b2 < 0.016) c = liser * 0.75; if (b1 < 0.018) c = liser; else if (g1 > 0.0 && g1 < 0.032) c *= 0.55; if (abs(b1 - 0.013) < 0.002 && fract(h * 60.0) > 0.45) c = L(vec3(0.24, 0.13, 0.09)); }
		if (h < 1.42) c *= 0.80 + 0.24 * smoothstep(0.06, 0.20, abs(fract(z.z * 15.0) - 0.5));                       // matelassage
	}
	if (zx > 0.55 && zx < 0.75) { float sg = abs((h - 1.24) + (z.z - 0.5) * 1.15); c *= 0.90 + 0.18 * fin; c = mix(c, L(vec3(0.40, 0.25, 0.17)) * (0.8 + 0.4 * gros), smoothstep(0.030, 0.026, sg)); c = mix(c, L(vec3(0.70, 0.52, 0.34)), smoothstep(0.004, 0.002, abs(sg - 0.021)) * step(0.5, fract(z.z * 60.0)) * 0.7); c = mix(c, L(vec3(0.66, 0.22, 0.12)), smoothstep(0.012, 0.0, abs(h - 1.02) - 0.028)); }
	else if (tissu) c *= 0.84 + 0.26 * gros + 0.10 * fin;
	else c *= 0.80 + 0.30 * gros + 0.22 * smoothstep(0.70, 0.78, fin);
	// bandes nouées autour des avant-bras et du haut des bottes
	if (zx > 0.75 || (zx > 0.35 && zx < 0.55 && h > 0.22)) { float b = zx > 0.75 ? z.z * 34.0 : h * 22.0; c *= mix(0.62, 1.08, smoothstep(0.02, 0.22, abs(fract(b + gros * 0.5) - 0.5))); }
	if (zx > 0.35 && zx < 0.55 && h > 0.345) c = L(vec3(0.36, 0.23, 0.17)) * (0.8 + 0.35 * gros);      // revers de la botte
	if (zx > 0.35 && zx < 0.55 && h < 0.022) c = L(vec3(0.10, 0.08, 0.09));                      // semelle
	if (zx > 0.35 && zx < 0.55 && abs(h - 0.115) < 0.014) c = L(vec3(0.42, 0.33, 0.24)) * (0.8 + 0.35 * gros);   // sangle de cheville
	if (!FRONT_FACING) c *= 0.35;                                                            // fond des plis entre deux pièces
	ALBEDO = volume(c, ha); ROUGHNESS = 1.0; EMISSION = c * L(vec3(1.0, 0.75, 0.5)) * 0.03 + contour(NORMAL, VIEW) * (FRONT_FACING ? 1.0 : 0.0);
}
