shader_type canvas_item;
// Le nom d'une forme : une étincelle passe, chaque lettre s'allume, blanchit puis refroidit. À la fin il se consume par le bas.
uniform float large = 800.0;
uniform float haut = 110.0;
uniform float pose = 0.0;      // 0 -> 1.25 : où en est l'étincelle
uniform float parti = 0.0;     // 0 -> 1 : les lettres se consument
uniform float encre = 0.0;     // 1 : le nom devient encre sur le papier, 2 : papier dans l'encre
uniform vec3 braise : source_color = vec3(1.0, 0.45, 0.12);
varying vec2 p;
float h(vec2 a) { return fract(sin(dot(a, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 a) { vec2 i = floor(a); vec2 f = fract(a); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y); }
void vertex() { p = VERTEX; }
void fragment() {
	vec4 c = COLOR;
	float clair = step(0.4, max(c.r, max(c.g, c.b)));                    // l'ombre des lettres ne chauffe pas
	float r = n(p / 9.0) * 0.6 + n(p / 3.5) * 0.4;
	float av = pose - p.x / large + (r - 0.5) * 0.05;                     // depuis combien de chemin l'étincelle est passée
	c.a *= smoothstep(0.0, 0.03, av);
	float chaud = exp(-max(av, 0.0) * 4.0);
	c.rgb = mix(c.rgb, mix(braise, vec3(1.0, 0.95, 0.78), smoothstep(0.5, 1.0, chaud)), clair * smoothstep(0.04, 0.5, chaud));
	float reste = r * 0.75 + (1.0 - p.y / haut) * 0.45 + 0.02 - parti * 1.3;      // se consume du bas vers le haut
	c.rgb = mix(c.rgb, mix(braise * 1.3, vec3(1.0, 0.86, 0.5), smoothstep(0.10, 0.0, reste)), clair * (1.0 - smoothstep(0.02, 0.34, reste)) * step(0.001, parti));
	c.a *= mix(1.0, smoothstep(0.0, 0.04, reste), step(0.001, parti));
	if (encre > 0.5) { c.a *= clair; c.rgb = encre > 1.5 ? vec3(1.0, 0.93, 0.80) : vec3(0.10, 0.05, 0.14); }
	COLOR = c;
}
