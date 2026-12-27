shader_type canvas_item;
render_mode blend_add;
// Le fil de braise sous le nom : une étincelle qui court, un trait qui refroidit derrière elle.
uniform float pose = 0.0;
uniform float parti = 0.0;
void fragment() {
	float av = pose - UV.x; float y = abs(UV.y - 0.5) * 2.0;
	float fin = smoothstep(0.0, 0.03, UV.x) * (1.0 - smoothstep(0.55, 1.0, UV.x));
	float vit = 0.75 + 0.25 * sin(UV.x * 60.0 - TIME * 9.0) * sin(UV.x * 23.0 + TIME * 5.0);
	float trait = exp(-y * y * 260.0) * step(0.0, av) * fin * vit * (0.55 + 0.9 * exp(-av * 5.0));
	float halo = exp(-y * y * 14.0) * step(0.0, av) * fin * 0.16 * exp(-av * 2.0);
	vec2 d = vec2((UV.x - pose) * 24.0, y); float tete = exp(-dot(d, d) * 16.0) * (1.0 - smoothstep(0.95, 1.05, pose));
	float a = (trait + halo) * (1.0 - smoothstep(0.0, 0.7, parti + UV.x * 0.3 * step(0.001, parti)));
	COLOR = vec4(mix(vec3(1.0, 0.42, 0.10), vec3(1.0, 0.90, 0.62), clamp(tete + trait * 0.5, 0.0, 1.0)), clamp(a + tete, 0.0, 1.0));
}
