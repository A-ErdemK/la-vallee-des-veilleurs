shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
#include "crosse.gdshaderinc"
// la colonne de l'ulti : un tronc de feu qui vrille et monte, des crosses s'en échappent des deux côtés. UV dressé, y = 0 en bas
uniform float tete = 1.0; uniform float queue = 0.0; uniform float graine = 0.0; uniform float elance = 5.6;
void fragment() {
	float t = floor(TIME * CADENCE) / CADENCE, x = UV.x * 2.0 - 1.0, v = 1.0 - UV.y, y = v * elance, vit = 3.6;
	float axe = 0.10 * sin(y * 1.5 - t * 7.0 + graine) * v + 0.05 * sin(y * 3.7 - t * 11.0), poil = vn(vec2((x - axe) * 13.0 + graine, y * 1.5 - t * 9.0)), gros = vn(vec2(x * 2.0 + graine, y * 1.3 - t * 6.0));
	float bout = smoothstep(tete + 0.02, tete - 0.34, v + 0.10 * (gros - 0.5)), pied = smoothstep(queue - 0.30, queue + 0.10, v + 0.25 * (gros - 0.5)), vie = bout * mix(1.0, pied, step(0.001, queue));
	float l = (0.27 + 0.50 * exp(-y * 1.5) + 0.16 * (gros - 0.5)) * vie, d = (l - abs(x - axe)) * 0.62;
	for (int s = 0; s < 2; s++) for (int k = 0; k < 3; k++) {                                              // des langues se détachent du tronc, montent, et s'enroulent au bout comme la crosse
		float c = float(s) * 2.0 - 1.0, Y = y * 0.80 - t * vit * 0.50 + float(s) * 0.5, n = floor(Y) - float(k), g = h21(vec2(n + graine, float(s) + 2.0)), u = (Y - n) / (1.75 + 0.9 * g), yn = (n + t * vit * 0.50 - float(s) * 0.5) / 0.80;
		float gr = vie * smoothstep(0.0, 0.5, yn) * (0.75 + 0.45 * g); if (gr < 0.08 || g < 0.12) continue;
		float X = (x - axe) * c, xt = 0.10 + 0.50 * gr, haut_ = (1.75 + 0.9 * g) / 0.80 * 0.62, yt = yn + haut_, w = clamp((y - yn) / haut_, 0.0, 1.0);
		if (y < yt && y > yn) d = max(d, ((0.24 * (1.0 - w) * (1.0 - w) + 0.052) * gr * smoothstep(0.0, 0.45, w) - 0.30 * smoothstep(0.30, 0.0, w) - abs(X - 0.10 - (xt - 0.10) * (1.0 - (1.0 - w) * (1.0 - w)))) * 0.75);
		float R = 0.17 * gr; vec2 q = vec2(X - xt - R, y - yt); float r = length(q), an = mod(atan(q.y, -q.x) + 0.12, TAU) / (1.45 * PI); if (an < 1.0) d = max(d, (0.052 * gr * (1.0 - 0.75 * an) - abs(r - R * exp(-0.65 * an))) * 0.9);
	}
	d += (poil - 0.5) * 0.045 * smoothstep(-0.05, 0.05, d); d -= 0.5 * smoothstep(0.90, 1.0, abs(x));
	float tr = step(fract((x - axe) * 6.0 + 0.8 * sin(y * 1.8 - t * 6.0) + 0.5 * poil), 0.12) * step(0.05, d);
	ALBEDO = mix(teinte_feu(d + 0.05 * (poil - 0.5) + 0.05 * (gros - 0.5), 0.010, 0.040, 0.105, 0.165, 0.225), L(vec3(0.66, 0.24, 0.09)) * 1.1, 0.45 * tr * step(d, 0.15)); ALPHA = smoothstep(-0.020, 0.045, d) * smoothstep(0.02, 0.12, vie);
}
