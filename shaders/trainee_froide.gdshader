shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
// La lumière du fanal répandue dans la vase : un filet qui court, qui couve, puis l'eau éclate le long du trait. UV.y va du choc vers le bout.
global uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float t = 0.0; uniform float graine = 0.0; uniform float longueur = 7.5; uniform vec3 teinte : source_color = vec3(0.46, 0.88, 0.93);
varying vec3 w;
vec3 S(vec3 c) { return c * c * (c * 0.305306011 + 0.682171111) + c * 0.012522878; }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float y = 1.0 - UV.y, x = (UV.x - 0.5) * 1.9, m = y * longueur;
	float n1 = textureLod(bruit, vec2(m * 0.021 + graine, graine * 0.37), 0.0).r - 0.5, n2 = textureLod(bruit, vec2(m * 0.085 - graine, x * 0.05), 0.0).r, g = textureLod(bruit, w.xz * 0.11 + graine, 0.0).r;
	float tete = smoothstep(0.0, 0.42, t), court = smoothstep(tete + 0.02, tete - 0.10, y) * smoothstep(0.0, 0.06, y) * smoothstep(1.0, 0.80, y);
	float ax = x + n1 * 0.55;                                                  // un filet qui serpente, jamais une règle
	float gonfle = smoothstep(0.30, 1.05, t), l = 0.030 + 0.050 * gonfle, fil = exp(-ax * ax / (l * l * 1.1)) * smoothstep(0.22, 0.62, n2 * 0.6 + g * 0.6) * 0.75, lueur = exp(-ax * ax * 7.0) * (0.05 + 0.15 * gonfle * gonfle) * (0.35 + 1.3 * g);
	float bat = 0.75 + 0.25 * sin(t * 22.0 + m * 1.6);
	float e = t - 1.05, ouvre = step(0.0, e), r = e * mix(2.6, 1.1, step(teinte.b, teinte.r)), meurt = exp(-max(e, 0.0) * 5.2);
	float jet = ouvre * meurt * smoothstep(mix(0.20, 0.13, step(teinte.b, teinte.r)) + r, r * 0.45, abs(ax)) * smoothstep(0.36, 0.72, g + 0.35 * meurt - abs(ax) * 0.25);      // l'eau s'écarte du trait en lambeaux
	float cuit = step(teinte.b, teinte.r);                                      // une traînée chaude reste une braise : étroite et sombre, elle ne blanchit pas
	vec3 froid = teinte, blanc = mix(mix(teinte, vec3(0.85), 0.72), teinte * vec3(1.0, 0.62, 0.35) * 0.95, cuit);
	float a1 = (fil * bat + lueur) * court * (1.0 - ouvre * (1.0 - meurt));
	ALBEDO = mix(froid * (0.9 + 1.3 * gonfle), blanc, clamp(jet, 0.0, 1.0)); ALPHA = clamp(a1 * 0.85 + jet * 0.70 * court, 0.0, 0.92);
}
