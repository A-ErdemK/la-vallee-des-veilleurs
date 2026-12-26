// la lumière dirigée : l'ombre portée des reliefs sur toute la vallée (scripts/lointains.gd la calcule une fois), et de grands nuages d'ombre qui glissent
uniform sampler2D horizon_t : filter_linear, repeat_disable, hint_default_black;                 // tangente de l'horizon vers le couchant (r), le levant (g), la lune (b) ; a : lieux que les nuages épargnent
uniform vec4 astre = vec4(0.0, 0.0, 0.0, 9.0);                                                    // quel canal regarder, et la tangente de la hauteur de l'astre
uniform vec4 force_l = vec4(0.0);                                                                 // ombre des reliefs, ombre des nuages, chaleur au soleil, inutilisé
float nuage(vec2 p) { vec2 n = textureLod(bruit, (p * 0.0175 - vec2(TIME * 0.022, TIME * 0.009)) * 0.015625, 0.0).rg; return smoothstep(0.40, 0.56, n.r * 0.70 + n.g * 0.30); }      // une seule lecture
// x : lumière du relief, y : lumière sous les nuages. dy : hauteur au-dessus du sol, une cime prend le soleil plus longtemps que son pied
vec2 jour(vec3 p, float dy) {
	vec4 a = textureLod(horizon_t, p.xz / 320.0 + 0.5, 0.0); float r = smoothstep(-0.045, 0.060, astre.w + dy * 0.016 - dot(a.rgb * 2.0, astre.xyz));
	return vec2(r, max(nuage(p.xz), a.a)); }
// teinte à appliquer : l'ombre tire vers le violet, la lumière vers l'or. d : de près, les vraies ombres portées prennent le relais
vec3 eclaire(vec2 j, float d) { float o = 1.0 - (1.0 - force_l.x * (1.0 - j.x) * smoothstep(34.0, 52.0, d)) * (1.0 - force_l.y * (1.0 - j.y)); return mix(mix(vec3(1.0), vec3(1.34, 1.19, 0.94), force_l.z), vec3(0.36, 0.39, 0.64), o); }
