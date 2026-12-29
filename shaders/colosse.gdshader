shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// La matière des gardiens. COLOR : r creux 0 / arête 1, g ombre de contact, b lumière propre, a matière (0 peau, .25 bois, .5 toile, .75 fer, 1 corde).
// Tout est noyé, sali, mouillé : aucune couleur franche, sauf la lumière du fanal et les braises que nos coups y laissent.
global uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float mourante = 0.0; uniform float eclair = 0.0; uniform float chaleur = 0.0; uniform float feu = 1.0; uniform float rendu = 0.0; uniform float mouille = 0.75; uniform float arme = 0.0; uniform float plein = 0.0; uniform float verre = 0.0; uniform float flamme_y = -0.262; uniform float coeur_y = 1.12; uniform vec4 devant = vec4(0.0);
// la palette de chacun : par defaut celle du Passeur, noye et sale
uniform vec3 c_peau = vec3(0.37, 0.375, 0.345); uniform vec3 c_toile_a = vec3(0.20, 0.215, 0.205); uniform vec3 c_toile_b = vec3(0.36, 0.355, 0.32); uniform vec3 c_bois_a = vec3(0.15, 0.115, 0.09); uniform vec3 c_bois_b = vec3(0.33, 0.27, 0.21); uniform vec3 c_corde_a = vec3(0.22, 0.19, 0.14); uniform vec3 c_corde_b = vec3(0.42, 0.37, 0.28); uniform vec3 c_pied = vec3(0.075, 0.066, 0.055); uniform vec3 c_fer_a = vec3(0.17, 0.18, 0.19); uniform vec3 c_fer_b = vec3(0.30, 0.19, 0.12); uniform float bronze = 0.0; uniform float noyade = 1.0;
uniform vec3 lisere = vec3(0.0); uniform vec3 veine = vec3(0.0); uniform float rage = 0.0;
uniform vec3 couleur_feu : source_color = vec3(0.42, 0.90, 0.95);
varying vec3 o; varying vec3 on;
vec3 S(vec3 c) { return c * c * (c * 0.305306011 + 0.682171111) + c * 0.012522878; }
float tri(vec3 p, vec3 n, float k) { vec3 b = pow(abs(n), vec3(4.0)); b /= b.x + b.y + b.z; p *= k * 0.015625; return texture(bruit, p.zy).r * b.x + texture(bruit, p.xz).r * b.y + texture(bruit, p.xy).r * b.z; }
float trig(vec3 p, vec3 n, float k) { vec3 b = pow(abs(n), vec3(4.0)); b /= b.x + b.y + b.z; p *= k * 0.015625; return texture(bruit, p.zy).g * b.x + texture(bruit, p.xz).g * b.y + texture(bruit, p.xy).g * b.z; }
void vertex() { o = VERTEX; on = NORMAL; if (mourante > 0.5 && COLOR.b > 0.55) { float h = TIME * 11.0 + dot(o.xz, vec2(37.0, 23.0)), l = smoothstep(0.55, 1.0, COLOR.b); VERTEX.xz += vec2(sin(h + o.y * 60.0), cos(h * 1.3 + o.y * 47.0)) * 0.0055 * l; VERTEX.y += (0.5 + 0.5 * sin(h * 0.7)) * 0.012 * l; } }
void fragment() {
	if (plein > 0.5 && devant.w > 1.01 && !IN_SHADOW_PASS) { float tp = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))); if (tp < clamp(devant.w - 1.0, 0.0, 1.0) * mix(0.72, 0.45, arme)) discard; }      // l'arme et la lanterne s'allègent avec lui, sans jamais disparaitre
	if (devant.w > 0.5 && plein < 0.5 && !IN_SHADOW_PASS) {                                // rien ne passe entre l'oeil et le heros : la matiere s'ouvre en trame
		vec3 h = (VIEW_MATRIX * vec4(devant.xyz, 1.0)).xyz; float k = VERTEX.z / h.z;
		if (k < 0.93) { float d = length(VERTEX.xy - h.xy * k) / k, v = (1.0 - smoothstep(1.05, 1.9, d)) * smoothstep(0.93, 0.84, k), tr = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))); if (tr < max(v * 0.97, clamp(devant.w - 1.0, 0.0, 1.0) * 0.86)) discard; }
	}
	if (plein > 0.5 && !IN_SHADOW_PASS && -VERTEX.z < 5.4) { float tr = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))); if (tr > smoothstep(2.8, 5.4, -VERTEX.z)) discard; }      // une arme qui frole l'objectif ne le bouche pas
	if (mourante > 0.5 && plein < 0.5 && COLOR.b > 0.55 && feu < 0.05) discard;      // une bougie soufflee n'a plus de flamme
	float id = COLOR.a, cr = COLOR.r, ao = COLOR.g; vec3 n = normalize(on);
	float peau = 1.0 - smoothstep(0.08, 0.16, id), bois = smoothstep(0.08, 0.16, id) * (1.0 - smoothstep(0.33, 0.41, id)), toile = smoothstep(0.33, 0.41, id) * (1.0 - smoothstep(0.58, 0.66, id)), fer = smoothstep(0.58, 0.66, id) * (1.0 - smoothstep(0.83, 0.91, id)), corde = smoothstep(0.83, 0.91, id);
	float gros = trig(o, n, 5.0), moyen = tri(o, n, 26.0), fin = tri(o, n, 110.0), fibre = tri(o * vec3(1.0, 0.09, 1.0), n, 150.0);
	vec3 c = S(c_peau) * peau + S(mix(c_bois_a, c_bois_b, fibre * 0.75)) * bois + S(mix(c_toile_a, c_toile_b, moyen)) * toile + S(mix(c_fer_a, c_fer_b, smoothstep(0.48, 0.70, gros + 0.25 * (moyen - 0.5)))) * fer + S(mix(c_corde_a, c_corde_b, moyen)) * corde;
	float dore = 0.0;
	if (bronze > 0.5) {                                                                     // le vieux bronze : vert-de-gris dans les plats, presque noir au creux, poli et doré sur les arêtes et là où les mains passent
		dore = max(smoothstep(0.70, 0.86, cr), smoothstep(0.64, 0.74, gros * 0.7 + 0.3 * moyen)); vec3 v = mix(vec3(0.045, 0.075, 0.055), S(vec3(0.27, 0.42, 0.335)) * (0.62 + 0.75 * moyen), smoothstep(0.12, 0.42, cr)); v = mix(v, v * vec3(0.42, 0.40, 0.34), smoothstep(0.50, 0.68, trig(o * vec3(2.2, 0.20, 2.2), n, 12.0)));
		c = mix(c, mix(v, S(vec3(0.60, 0.46, 0.22)), dore), fer);
	}
	c = mix(c, c * vec3(0.72, 0.60, 0.66), peau * smoothstep(0.52, 0.72, gros));                          // des veines et des meurtrissures
	float algue = smoothstep(0.54, 0.70, gros * 0.7 + 0.3 * (1.0 - cr)) * (1.0 - fer * 0.6); c = mix(c, S(vec3(0.115, 0.14, 0.075)), algue * 0.62 * noyade * (1.0 - 0.6 * peau));      // les algues mortes dans les creux
	float sel = smoothstep(0.60, 0.80, moyen * 0.55 + cr * 0.55) * smoothstep(0.1, 0.8, n.y); c = mix(c, S(vec3(0.56, 0.57, 0.53)), sel * 0.42 * noyade * (1.0 - peau * 0.7) * (1.0 - bois * 0.55));      // le sel séché sur les arêtes
	// la peau et la toile vieillies par l'eau : rides serrees, trame, coulures, vase qui monte des pieds
	float ride = tri(o * vec3(0.8, 1.7, 0.8), n, 40.0), trame = tri(o * vec3(0.30, 3.2, 0.30), n, 150.0), coulure = trig(o * vec3(2.6, 0.16, 2.6), n, 22.0);
	c *= 1.0 - peau * 0.20 * smoothstep(0.50, 0.32, ride) - toile * 0.34 * smoothstep(0.50, 0.34, trame);
	c = mix(c, S(vec3(0.105, 0.095, 0.080)), (peau * 0.38 + toile * 0.70) * smoothstep(0.56, 0.72, coulure));
	c = mix(c, S(vec3(0.50, 0.50, 0.455)), (peau * 0.14 + toile * 0.55) * smoothstep(0.56, 0.72, moyen * 0.6 + fin * 0.4) * smoothstep(0.45, 0.8, cr));
	c = mix(c, S(c_pied), smoothstep(0.62, 0.10, o.y + 0.30 * (gros - 0.5) + 0.20 * (moyen - 0.5)) * (peau + toile + corde) * 0.92);
	c *= mix(0.26, 1.0, smoothstep(0.08, 0.55, cr)) * (1.0 + 0.55 * smoothstep(0.62, 0.95, cr)) * mix(0.32, 1.0, ao) * (0.80 + 0.40 * fin);
	// le relief fin : la hauteur change d'un pixel à l'autre, la normale suit
	float h = (moyen * 0.6 + fin * 0.35) * (peau * 0.26 + toile * 0.75 + fer * 0.4 + corde * 0.6) + fibre * 0.9 * bois + ride * 0.30 * peau + trame * 0.45 * toile; float loin = -VERTEX.z; float px = dFdx(h), py = dFdy(h); vec3 vx = dFdx(VERTEX), vy = dFdy(VERTEX), r1 = cross(vy, NORMAL), r2 = cross(NORMAL, vx); float de = dot(vx, r1); vec3 gr = sign(de) * (px * r1 + py * r2);
	vec3 lisse_n = normalize(NORMAL);
	NORMAL = normalize(abs(de) * NORMAL - gr * 0.020 * smoothstep(26.0, 6.0, loin));
	c += S(vec3(0.60, 0.60, 0.55)) * arme * (0.03 + 0.24 * smoothstep(0.50, 0.85, cr)) * (0.6 + 0.6 * fibre);      // le bois de l'arme est poli par les mains : on suit le coup des yeux
	float eau = mouille * smoothstep(0.35, 0.65, gros * 0.6 + 0.4 * (1.0 - cr)) * (1.0 - 0.45 * peau);
	ALBEDO = c * mix(1.0, 0.66, eau); ROUGHNESS = clamp(mix(0.86 - 0.30 * fer - 0.12 * peau, 0.24 + 0.16 * bois, eau) + 0.20 * (fin - 0.5), 0.12 + 0.24 * bois, 1.0); METALLIC = fer * mix(0.75 * (1.0 - smoothstep(0.48, 0.70, gros)), 0.85 * dore, bronze); SPECULAR = 0.45 - 0.18 * bois;
	float bord = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.5);
	vec3 lum = mix(S(couleur_feu), S(vec3(1.0, 0.66, 0.30)), rendu);
	if (mourante > 0.5 && plein < 0.5) { float fa = abs(dot(normalize(NORMAL), VIEW)); lum = mix(vec3(0.95, 0.16, 0.02), vec3(1.0, 0.62, 0.20) * 1.25, smoothstep(0.35, 0.95, fa)) * (0.16 + 0.26 * fa); }      // une bougie : le coeur clair, le bord orange
	// nos coups le fendent : des fissures noires, d'où l'eau suinte, froide ; aucun feu sur lui
	float ve = abs(tri(o, n, 60.0) - 0.5), fente = smoothstep(0.045, 0.0, ve) * smoothstep(0.55, 0.25, cr) * smoothstep(0.52, 0.70, trig(o + 3.7, n, 6.0) + 0.14 * chaleur) * smoothstep(0.05, 0.6, chaleur) * (0.45 + 0.55 * bois) * smoothstep(0.2, 0.7, fin);
	ALBEDO *= 1.0 - 0.92 * smoothstep(0.0, 0.5, fente); ROUGHNESS = mix(ROUGHNESS, 0.18, fente);
	float flamme = exp(-pow((o.y - flamme_y) / 0.052, 2.0)) * pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0) * (0.75 + 0.5 * tri(o + vec3(0.0, -TIME * 0.10, 0.0), n, 34.0)) * plein;      // une flamme derriere un verre sale, pas une ampoule
	EMISSION = mix(lum * COLOR.b * COLOR.b * 5.5, (lum * (0.26 + 3.4 * flamme) + mix(vec3(3.0), lum * 5.0, 0.35) * flamme * flamme) * COLOR.b * COLOR.b * (0.55 + 0.9 * moyen), plein) * feu + S(vec3(0.40, 0.62, 0.64)) * fente * fente * 0.10 * (1.0 - COLOR.b) + S(vec3(0.60, 0.70, 0.72)) * bord * (0.10 + 0.20 * arme) * ao + S(vec3(1.0, 0.72, 0.42)) * bord * eclair * 0.10;
	float vit = corde * (1.0 - step(0.5, arme)) * step(0.5, verre);
	if (verre > 0.5 && (COLOR.b > 0.30 || vit > 0.05)) {                                                    // du verre soufflé où couve un feu : bulles sombres, veines d'or, le bord rouge ; jamais un aplat blanc
		float fa = clamp(dot(NORMAL, VIEW), 0.0, 1.0), ve2 = tri(o + vec3(0.0, -TIME * 0.035, 0.0), n, 15.0), la = tri(o * vec3(1.0, 0.35, 1.0) + vec3(0.0, -TIME * 0.09, 0.0), n, 42.0);
		float ch = smoothstep(0.40, 0.62, ve2 * 0.62 + la * 0.38), vif = smoothstep(0.55, 0.70, ve2 * 0.4 + la * 0.6) * fa;
		vec3 br = mix(vec3(0.045, 0.006, 0.001), vec3(0.62, 0.135, 0.014), ch) + vec3(1.5, 0.72, 0.20) * vif + vec3(0.40, 0.07, 0.008) * pow(1.0 - fa, 2.0);
		float k = max(smoothstep(0.30, 0.55, COLOR.b), vit), pas = mix(0.42 * smoothstep(0.05, 0.55, cr) * mix(0.35, 1.0, ao), 1.0, smoothstep(0.30, 0.55, COLOR.b)), coeur_ = smoothstep(0.30, 0.06, distance(o, vec3(0.0, coeur_y, 0.22)));
		EMISSION = mix(EMISSION, br * pas * (0.30 * step(vit, 0.05) + 0.88 * feu) * (1.0 + 2.2 * coeur_), k); ALBEDO = mix(ALBEDO, mix(vec3(0.05, 0.022, 0.012), vec3(0.045, 0.065, 0.062), vit * smoothstep(0.6, 0.1, feu)), k); ROUGHNESS = mix(ROUGHNESS, 0.16, k); METALLIC *= 1.0 - k; SPECULAR = mix(SPECULAR, 0.6, k);
	}
	if (rage > 0.01) {                                                        // il s'arme : sa lumière monte par les creux du corps, entre les planches, les plis et les muscles, puis crève la peau par endroits ; quand tout luit, le coup part
		float ga_ = trig(o + 5.1, n, 3.6), creux_ = smoothstep(0.46, 0.10, cr) * smoothstep(0.42, 0.62, ga_ + 0.26 * rage - 0.06 + 0.22 * (moyen - 0.5)), pouls = 0.80 + 0.20 * sin(TIME * 8.0 - o.y * 6.0);
		float r1_ = abs(tri(o * vec3(1.0, 0.45, 1.0) + 1.7 + 0.10 * (moyen - 0.5), n, 21.0) - 0.5), fil_ = smoothstep(0.018, 0.002, r1_) * smoothstep(0.52, 0.66, ga_ + 0.10 * rage) * smoothstep(0.35, 0.60, moyen) * mix(0.45, 1.0, plein);
		float t_ = clamp(creux_ * (0.55 + 0.75 * fin) + fil_, 0.0, 1.3) * rage * pouls * (1.0 - step(0.30, COLOR.b));
		EMISSION += veine * (t_ * 1.1 + t_ * t_ * 2.6) + vec3(0.55) * dot(veine, vec3(0.33)) * pow(t_, 3.0); ALBEDO *= 1.0 - 0.7 * min(t_, 1.0);
	}
	// le contre-jour : un trait sur le contour seul, pris sur la forme lisse et non sur le grain du tissu
	EMISSION += lisere * pow(1.0 - clamp(dot(lisse_n, VIEW), 0.0, 1.0), 3.0) * smoothstep(-0.25, 0.75, dot(lisse_n, vec3(-0.45, 0.87, -0.2))) * (ALBEDO * 1.5 + 0.03);
}
