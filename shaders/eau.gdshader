shader_type spatial;
render_mode specular_schlick_ggx, cull_disabled;
#include "commun.gdshaderinc"
uniform sampler2D relief : filter_linear, repeat_disable; uniform float taille = 320.0;
uniform vec3 horizon : source_color = vec3(0.9, 0.6, 0.4); uniform vec3 zenith : source_color = vec3(0.3, 0.45, 0.6);
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
// touches de pinceau couchées en travers du vent ; elles changent huit fois par seconde, jamais toutes ensemble
float touches(vec2 p, float dens, float vite) {
	vec2 q = vec2(dot(p, vec2(-0.22, 0.975)), dot(p, vec2(0.975, 0.22))); q.x -= TIME * vite; q *= vec2(1.05, 0.55); vec2 c = floor(q); float r = h21(c * 0.137 + 3.0), k = floor(TIME * 1.7 + r * 9.0), a = h21(c * 0.071 + k * 0.313);
	vec2 f = fract(q) - 0.5 - (vec2(h21(c + k * 0.17), h21(c.yx + 5.0)) - 0.5) * 0.45; f.x += f.y * f.y * 0.5; float vie = sin(fract(TIME * 1.7 + r * 9.0) * PI);
	return step(1.0 - dens, a) * vie * smoothstep(0.055 + 0.02 * r, 0.02, abs(f.x)) * smoothstep(0.34, 0.10, abs(f.y));
}
void fragment() {
	float fond = w.y - texture(relief, w.xz / taille + 0.5).r; vec2 p = w.xz;
	vec2 g = vec2(vnl(p * 0.55 + TIME * 0.35) - vnl(p * 0.55 + vec2(0.6, 0.0) + TIME * 0.35), vnl(p * 0.6 - TIME * 0.28) - vnl(p * 0.6 + vec2(0.0, 0.6) - TIME * 0.28)) * 0.22
		+ vec2(vnl(p * 2.3 - TIME * 0.7) - 0.5, vnl(p * 2.3 + 9.0 + TIME * 0.6) - 0.5) * 0.10 * smoothstep(110.0, 30.0, distance(CAMERA_POSITION_WORLD, w));
	vec3 n = normalize(vec3(g.x, 1.0, g.y)), V = normalize(CAMERA_POSITION_WORLD - w), R = reflect(-V, n);
	float fr = 0.05 + 0.95 * pow(1.0 - max(dot(n, V), 0.0), 5.0);
	float loin = distance(CAMERA_POSITION_WORLD, w), gros = vn(p * 0.21 + 3.0), creux = fond + (gros - 0.5) * 1.3;
	vec3 eau = mix(L(vec3(0.42, 0.78, 0.68)), L(vec3(0.16, 0.52, 0.56)), smoothstep(0.2, 1.3, creux)); eau = mix(eau, L(vec3(0.08, 0.35, 0.47)), smoothstep(1.3, 3.6, creux));
	vec2 vent = vec2(dot(p, vec2(0.89, 0.45)), dot(p, vec2(-0.45, 0.89))); float risee = smoothstep(0.47, 0.60, vn(vec2(vent.x * 0.16 - TIME * 0.42, vent.y * 0.075) + 7.0) * 0.72 + vn(vec2(vent.x * 0.9 - TIME * 1.1, vent.y * 0.30)) * 0.28);   // la risée glisse sur le lac
	eau = mix(eau, eau * 1.38 + L(vec3(0.10, 0.16, 0.16)), risee * 0.62 * smoothstep(0.5, 1.8, fond)); vec2 kp = p * 1.25 + (vec2(vn(p * 0.9 + TIME * 0.5), vn(p * 0.9 + 20.0 - TIME * 0.45)) - 0.5) * 1.5; float cau = smoothstep(0.075, 0.015, abs(vn(kp * 1.6) - 0.5)) * smoothstep(1.9, 0.5, fond) * smoothstep(0.08, 0.4, fond) * smoothstep(60.0, 25.0, loin);
	eau += L(vec3(0.62, 0.80, 0.66)) * cau * 0.30; eau *= mix(1.0, 0.30, heure);
	vec3 ciel = mix(horizon, zenith, smoothstep(0.0, 0.55, R.y));
	ciel *= mix(vec3(0.62, 0.92, 1.0), vec3(1.0), fr * 0.6);
	float bord = smoothstep(0.62 + 0.16 * sin(TIME * 1.1 + vn(p * 0.8) * 8.0), 0.0, fond - vn(p * 2.1 + TIME * 0.2) * 0.28);
	float ecume = smoothstep(0.45, 0.6, bord) * step(0.0, fond);
	float rond = length(p - joueur.xz); ecume = max(ecume, smoothstep(0.10, 0.0, abs(fract(rond * 0.9 - TIME * 1.3) - 0.5)) * smoothstep(2.6, 0.4, rond) * step(joueur.y, w.y + 0.2) * 0.6);
	float t1 = touches(p * 0.62, 0.10 + 0.34 * risee, 0.35) * smoothstep(0.7, 1.4, fond) * smoothstep(150.0, 60.0, loin); vec3 eclat = mix(horizon * 1.25 + 0.12, vec3(0.42, 0.52, 0.80), smoothstep(0.45, 0.9, heure));
	ALBEDO = mix(eau, vec3(0.9, 0.92, 0.88), ecume) * 0.36; EMISSION = ciel * fr * 0.62 + eau * 0.82 * (1.0 - fr) + eclat * t1 * 0.55;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); ROUGHNESS = 0.26; SPECULAR = 0.35; ALPHA = clamp(smoothstep(0.0, 1.4, fond) * 0.72 + fr * 0.6 + ecume + 0.18 + t1, 0.0, 1.0);
}
