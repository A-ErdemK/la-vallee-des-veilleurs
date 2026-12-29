shader_type spatial;
render_mode unshaded, cull_front, fog_disabled, shadows_disabled;
#include "commun.gdshaderinc"
uniform vec3 horizon : source_color; uniform vec3 milieu : source_color; uniform vec3 zenith : source_color; uniform vec3 lueur : source_color;
uniform sampler2D nuages : filter_linear, repeat_disable;
uniform vec3 soleil = vec3(-0.5, 0.25, -0.8); uniform vec3 lune = vec3(0.35, 0.42, -0.84); uniform vec3 tour = vec3(0.0, 60.0, -124.0); uniform vec3 halo : source_color = vec3(1.0, 0.8, 0.6); uniform float halo_f = 0.0; uniform float tempete = 0.0; uniform float derive = 0.0;
varying vec3 d;
void vertex() { d = VERTEX; }
void fragment() {
	vec3 v = normalize(d); float y = v.y;
	vec3 c = mix(horizon, milieu, smoothstep(-0.02, 0.22, y)); c = mix(c, zenith, smoothstep(0.15, 0.75, y));
	float s = max(dot(v, normalize(soleil)), 0.0); c += lueur * (pow(s, 7.0) * 0.34 + pow(s, 60.0) * 0.55 + pow(s, 700.0) * 1.6) * (1.0 - heure);
	c = mix(c, vec3(4.2, 3.2, 2.0), smoothstep(0.9993, 0.9996, s) * (1.0 - smoothstep(0.5, 0.8, heure)));
	if (heure > 0.05 && y > 0.0) {
		vec2 q = v.xz / (y + 0.35) * 46.0; float e = h21(floor(q)); vec2 o = fract(q) - 0.5; c += vec3(0.9, 0.95, 1.2) * step(0.93, e) * smoothstep(0.16, 0.0, length(o - (vec2(h21(floor(q) + 1.0), h21(floor(q) + 2.0)) - 0.5) * 0.6)) * (0.5 + 0.5 * sin(TIME * (1.0 + e * 3.0) + e * 90.0)) * smoothstep(0.25, 0.9, heure) * smoothstep(0.0, 0.25, y) * 1.6;
		float vl = fbm(vec2(v.x * 2.0 + v.y, v.z * 1.4 - v.y) * 2.4); c += vec3(0.10, 0.12, 0.24) * smoothstep(0.35, 0.0, abs(v.x * 0.7 + v.z * 0.35 + 0.12)) * vl * smoothstep(0.55, 1.0, heure);
	}
	vec3 lu = normalize(lune); float m = dot(v, lu); vec3 a = normalize(cross(vec3(0.0, 1.0, 0.0), lu)); vec2 ql = vec2(dot(v, a), dot(v, cross(lu, a))) / 0.042; float kl = smoothstep(0.35, 0.85, heure);
	c = mix(c, mix(vec3(1.7, 1.65, 1.45), vec3(1.1, 1.15, 1.15), smoothstep(0.5, 0.58, fbm(ql * 1.8 + 4.0))), smoothstep(1.0, 0.96, length(ql)) * step(0.0, m) * kl); c += vec3(0.20, 0.26, 0.42) * pow(max(m, 0.0), 40.0) * kl;
	// voile très léger en hauteur, puis nuages peints à la gouache, rééclairés selon l'heure et le côté du soleil
	vec2 n = v.xz / (max(y, 0.0) + 0.22) + 38.0; float f = fbm(n * 0.55 + vec2(TIME * 0.006, 0.0)); c = mix(c, mix(milieu, horizon, 0.5), smoothstep(0.48, 0.66, f) * smoothstep(0.25, 0.5, y) * 0.28);
	float an = atan(v.x, -v.z) / 6.2831853, dos = pow(s, 5.0) * (1.0 - heure);
	vec3 ombre = mix(mix(milieu, zenith, 0.55) * 0.84, mix(milieu, zenith, 0.5) * 1.25, heure), clair = mix(mix(horizon, vec3(1.0, 0.86, 0.70), 0.55) * 1.18 + lueur * 0.22 * dos, horizon * 0.9 + vec3(0.05, 0.07, 0.13) * (1.0 + 3.0 * pow(max(m, 0.0), 4.0)), heure);
	{	// des nappes roulées par le vent, éclairées par la tranche : la même matière de ciel que chez les gardiens
		vec2 p = v.xz / (max(y, 0.0) + 0.17), de = vec2(0.0030, 0.0011) * TIME + vec2(derive * 3.0, 0.0), so_ = normalize(soleil.xz + 1e-4) * 0.16;
		p *= vec2(1.0, 0.62); vec2 q1 = p * 0.030 + de, q2 = p * 0.071 + de * 1.8 + 0.37, q3 = p * 0.19 + de * 2.6 + 0.71;                    // trois échelles de la même nuée, sans la tordre
		float n1 = textureLod(bruit, q1, 0.0).g, n2 = textureLod(bruit, q2, 0.0).g, n3 = textureLod(bruit, q3, 0.0).g, n1b = textureLod(bruit, q1 + so_ * 0.10, 0.0).g, n2b = textureLod(bruit, q2 + so_ * 0.16, 0.0).g;
		float nu = n1 * 0.48 + n2 * 0.33 + n3 * 0.19, vers = (n1 - n1b) * 0.5 + (n2 - n2b) * 0.5, cou = smoothstep(0.42, 0.60, nu), ep = smoothstep(0.50, 0.70, nu);
		vec3 cn = mix(clair, ombre * 0.72, clamp(ep * 0.75 + 0.38 - vers * 2.6, 0.0, 1.0)); cn += (lueur * 0.9 * dos + clair * 0.10) * smoothstep(0.62, 0.42, nu) * (1.0 - 0.6 * heure);
		c = mix(c, mix(mix(horizon, milieu, 0.35), cn, smoothstep(0.03, 0.26, y)), cou * smoothstep(-0.01, 0.10, y) * 0.92 * (1.0 - smoothstep(0.9985, 0.9996, s) * (1.0 - heure) * 0.7));
	}
	// la clairière du ciel : derrière la grande lanterne l'air reste plus clair, sa silhouette se lit de partout, même de nuit
	vec3 vt = tour - CAMERA_POSITION_WORLD; float lt = length(vt.xz); vec2 ht2 = vt.xz / max(lt, 0.1), hv = normalize(v.xz + 1e-5); float dv = (y - vt.y / max(length(vt), 1.0)) / 0.20, da = acos(clamp(dot(hv, ht2), -1.0, 1.0)) / 0.30;
	float cl = exp(-(da * da + dv * dv * (dv < 0.0 ? 0.35 : 1.0))) * smoothstep(35.0, 90.0, lt) * halo_f * (1.0 - tempete); c = mix(c, max(c, halo), cl);
	if (tempete > 0.0) {                                                    // la nuit qu'il souffle : le ciel tourne autour de la tour, en longues traînées d'encre
		float aa = an + derive * 2.2, tr = vnv(vec2(aa * 64.0, y * 90.0 - aa * 64.0)), fi = vnv(vec2(aa * 128.0 + 9.0, y * 260.0 - aa * 128.0));
		vec3 so = c * vec3(0.34, 0.40, 0.62) + vec3(0.05, 0.08, 0.17) * smoothstep(0.52, 0.80, tr) + vec3(0.16, 0.22, 0.36) * smoothstep(0.70, 0.86, fi) * smoothstep(0.02, 0.2, y); c = mix(c, so, tempete);
	}
	ALBEDO = c;
}
