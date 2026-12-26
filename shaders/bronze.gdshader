shader_type spatial;
render_mode specular_disabled, cull_disabled;
#include "commun.gdshaderinc"
#include "peinture.gdshaderinc"
// la cloche qu'elle porte : bronze verdi, frise de crosses, fêlure qui laisse voir le feu du dedans ; apaisée, elle redevient or
uniform float pied = 0.0; uniform float nait = 1.0; uniform float taille = 2.0; uniform float parti = 0.0; uniform float felure = 0.0; uniform float eclair = 0.0; uniform float revenu = 0.0; uniform float chant = 0.0; uniform float graine = 0.0; uniform float frise = 1.0;
varying vec3 w; varying vec3 ob; varying float ha;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; ob = VERTEX; ha = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y; }
float crosse_(vec2 p) { float r = length(p), a = atan(p.y, p.x) / TAU + 0.5; return min(abs(r - 0.10 - 0.16 * a), abs(r - 0.26 - 0.16 * a) + step(0.45, a)); }
void fragment() {
	float bas = w.y - pied, n = vn(vec2((w.x + w.z * 0.7) * 3.0, w.y * 2.0 - TIME)), f = vn(vec2((w.x - w.z) * 17.0, w.y * 13.0 - TIME * 3.0));
	if (nait < 0.999 && bas > nait * 2.8 * taille - 0.6 * n || f * 0.8 + 0.1 < parti) discard;
	float g = vn(ob.xy * 11.0 + ob.z * 8.0 + graine), coule = vn(vec2(UV.x * 70.0 + graine, UV.y * 5.0)), fin = vn(ob.xy * 70.0 + ob.z * 50.0); touche = g * 0.6 + fin * 0.4;
	// un seul grand ton sombre, pour que la forme se lise de loin ; le vert-de-gris ne fait que couler sous les moulures ; la lèvre de la cloche, polie par le battant, reste claire
	float sous_ = 0.0; if (frise > 0.5) for (int k = 0; k < 4; k++) { float y0 = float[](0.17, 0.33, 0.52, 0.80)[k]; sous_ = max(sous_, step(y0, UV.y) * smoothstep(0.05 + 0.13 * coule, 0.0, UV.y - y0)); }
	float pat = smoothstep(0.42, 0.60, coule * 0.7 + g * 0.3) * max(sous_, (1.0 - frise) * 0.45) * 0.75, levre = frise * smoothstep(0.655, 0.675, UV.y + 0.008 * (g - 0.5)) * step(UV.y, 0.86);
	vec3 c = mix(L(vec3(0.150, 0.115, 0.150)), L(vec3(0.225, 0.165, 0.175)), smoothstep(0.30, 0.70, g * 0.7 + fin * 0.3)); c = mix(c, L(vec3(0.15, 0.34, 0.36)), pat); c = mix(c, mix(L(vec3(0.44, 0.40, 0.38)), L(vec3(0.60, 0.55, 0.48)), smoothstep(0.35, 0.65, coule * 0.5 + fin * 0.5)), levre);
	float relief = 0.0; if (frise > 0.5) {
		float l = 1.0; for (int k = 0; k < 5; k++) { float y = float[](0.17, 0.21, 0.33, 0.52, 0.80)[k]; l = min(l, abs(UV.y - y)); } relief = smoothstep(0.010, 0.004, l);
		vec2 q = vec2(fract(UV.x * 14.0) - 0.5, (UV.y - 0.425) * 5.0); float m_ = step(abs(UV.y - 0.425), 0.088) * smoothstep(0.066, 0.044, crosse_(q)); relief = max(relief, m_);
		c = mix(c, c * 0.42, smoothstep(0.030, 0.012, abs(l - 0.008)) * (1.0 - relief) * 0.7); c = mix(c, mix(L(vec3(0.56, 0.42, 0.27)), L(vec3(0.40, 0.60, 0.56)), pat * 0.6), relief * 0.85);
	}
	float qr = vn(ob.xy * 5.5 + ob.z * 4.7) * 0.62 + fin * 0.38, k_ = smoothstep(0.0, 0.03, revenu * 1.12 - qr), front = smoothstep(0.09, 0.0, abs(revenu * 1.12 - qr - 0.01)) * step(0.001, revenu) * step(revenu, 0.999);
	c = mix(c, mix(L(vec3(0.78, 0.50, 0.20)), L(vec3(1.0, 0.80, 0.42)), max(relief, smoothstep(0.4, 0.7, fin))), k_);
	vec3 nn = dot(NORMAL, VIEW) < 0.0 ? -NORMAL : NORMAL; float rasant = 1.0 - clamp(dot(nn, VIEW), 0.0, 1.0), bord = pow(rasant, 2.4), trait = smoothstep(0.66, 0.80, rasant + (fin - 0.5) * 0.12) * (0.55 + 0.45 * smoothstep(-0.6, 0.5, ha));      // trait : le liseré froid, posé d'un coup de pinceau, plus large vers le haut
	// la fêlure part du bord, devant, et monte en se ramifiant
	float y = 1.0 - UV.y, x = UV.x - 0.25; float zig = 0.022 * sin(UV.y * 31.0) + 0.030 * (vn(vec2(UV.y * 60.0, 3.0)) - 0.5), h1 = smoothstep(felure * 0.92, felure * 0.92 - 0.25, y), d1 = abs(x - zig) - 0.020 * felure * h1;
	float br = abs(x - zig - (y - 0.30) * 0.42) - 0.010 * felure * step(0.30, y) * smoothstep(felure * 0.75, felure * 0.75 - 0.2, y), bl = abs(x - zig + (y - 0.18) * 0.50) - 0.009 * felure * step(0.18, y) * smoothstep(felure * 0.62, felure * 0.62 - 0.2, y); float fe = min(d1, min(br, bl)); float ouv = step(0.02, felure) * frise * (1.0 - k_);
	float trou = smoothstep(0.003, -0.001, fe) * ouv, noir = smoothstep(0.016, 0.004, fe) * ouv, halo = smoothstep(0.10, 0.0, fe) * ouv * felure; c = mix(c, L(vec3(0.06, 0.04, 0.05)), noir);
	if (!FRONT_FACING) c = mix(c * 0.30, L(vec3(0.55, 0.20, 0.07)), felure * 0.5);
	float bat = 0.80 + 0.20 * sin(TIME * 7.0 + UV.y * 9.0);
	ALBEDO = volume(c, ha * (FRONT_FACING ? 1.0 : -1.0)); ROUGHNESS = 1.0; NORMAL = nn;
	EMISSION = (L(vec3(0.62, 0.88, 1.0)) * trait * 0.85 + L(vec3(0.30, 0.50, 0.80)) * bord * 0.18) * (1.0 - k_) * (FRONT_FACING ? 1.0 : 0.0) + L(vec3(0.45, 0.86, 1.0)) * relief * chant * 2.2 + mix(L(vec3(1.0, 0.36, 0.08)), L(vec3(1.0, 0.86, 0.50)), smoothstep(-0.002, -0.014, fe)) * trou * 3.6 * bat + L(vec3(1.0, 0.40, 0.10)) * halo * 0.35 * bat + L(vec3(1.0, 0.60, 0.24)) * (eclair * (0.25 + bord) + front * 3.2 + smoothstep(0.10, 0.0, abs(f * 0.8 + 0.1 - parti)) * step(0.01, parti) * 3.0) + L(vec3(1.0, 0.72, 0.34)) * k_ * bord * 0.6;
}
