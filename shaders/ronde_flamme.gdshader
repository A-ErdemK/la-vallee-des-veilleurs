// La flamme rouge d'une chandelle : normale (0,55 m) ou embrasée (2,5 m).
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/ronde_commun.gdshaderinc"
uniform float force = 0.0;
uniform float efface = 0.0;
varying float pres;
uniform float graine = 0.0;
void vertex() {
	pres = smoothstep(2.5, 6.0, distance(CAMERA_POSITION_WORLD, MODEL_MATRIX[3].xyz));                                   // le quad : x de -0.5 à 0.5, y de 0 à 1 ; il fait face à la caméra, debout
	float fort = clamp(force - 1.0, 0.0, 1.0);
	float h = mix(0.62, 2.55, fort) * min(force, 1.0), l = mix(0.34, 1.15, fort) * min(force, 1.0);
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 vers = CAMERA_POSITION_WORLD - o; vers.y = 0.0;
	vec3 cote = normalize(cross(vec3(0.0, 1.0, 0.0), vers));
	vec3 p = o + cote * VERTEX.x * l + vec3(0.0, (VERTEX.y - 0.08) * h, 0.0);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
}
void fragment() {
	vec2 q = vec2(UV.x - 0.5, 1.0 - UV.y);                   // q.y : 0 au pied
	float a = texture(bruit, vec2(q.x * 0.55 + graine, q.y * 0.40 - temps * 0.75)).g;
	float b = texture(bruit, vec2(q.x * 1.30 + graine * 2.0, q.y * 0.90 - temps * 1.60)).b;
	float x = q.x + (a - 0.5) * 0.55 * q.y + sin(temps * 7.0 + graine * 20.0) * 0.04 * q.y;
	float large = 0.40 * smoothstep(0.0, 0.16, q.y) * pow(max(1.0 - q.y, 0.0), 0.65);
	float corps = smoothstep(large, large * 0.35, abs(x) + (b - 0.5) * 0.30 * (0.3 + q.y));
	float coeur = smoothstep(large * 0.55, 0.0, abs(x)) * smoothstep(0.55, 0.12, q.y);
	float fort = clamp(force - 1.0, 0.0, 1.0);
	ALBEDO = mix(BRAISE * 1.5, vec3(5.0, 1.10, 0.35), coeur) * (1.0 + fort * (0.8 + 0.4 * sin(temps * 17.0)));
	ALPHA = clamp(corps * 1.25, 0.0, 1.0) * min(force * 1.5, 1.0);
	ALPHA *= pres * (1.0 - efface);
}
