class_name Lointains extends RefCounted
## Ce qui fait un paysage de loin : l'ombre des reliefs sur toute la vallée, et des montagnes qui ont chacune leur silhouette.
const COUCHANT := Vector2(-0.62, -0.78); const LEVANT := Vector2(0.62, 0.78); const LUNE := Vector2(0.35, -0.72)
const NB := 129
## Pour chaque point, la pente du plus haut relief dans la direction de l'astre : l'ombre s'allonge ensuite toute seule quand il descend.
static func ombres(m: Monde) -> ImageTexture:
	var n := Monde.N; var pas := (n - 1) / (NB - 1); var o := PackedByteArray(); o.resize(NB * NB * 4); var h := m.haut; var loin := PackedFloat32Array([2.5, 4.0, 6.0, 9.0, 13.0, 18.0, 24.0, 31.0, 40.0, 50.0, 62.0, 77.0, 95.0, 118.0]); var dirs: Array[Vector2] = [COUCHANT.normalized(), LEVANT.normalized(), LUNE.normalized()]
	for j in NB:
		for i in NB:
			var ci := i * pas; var cj := j * pas; var y := h[cj * n + ci] + 0.6; var k := (j * NB + i) * 4
			for c in 3:
				var d := dirs[c]; var t := 0.0
				for l in loin:
					var x := int(ci + d.x * l / Monde.PAS + 0.5); var z := int(cj + d.y * l / Monde.PAS + 0.5); if x < 0 or z < 0 or x >= n or z >= n: break
					t = maxf(t, (h[z * n + x] - y) / l)
				o[k + c] = int(clampf(t * 0.5, 0.0, 1.0) * 255.0)
			var p := Vector2((float(i) / (NB - 1) - 0.5) * Monde.TAILLE, (float(j) / (NB - 1) - 0.5) * Monde.TAILLE); var e := 0.0
			for q in Monde.LIEUX.slice(1): e = maxf(e, 1.0 - smoothstep(float(q[2]) * 1.2, float(q[2]) * 1.2 + 14.0, p.distance_to(Vector2(q[0], q[1]))))
			for q in Champs.LIEUX: e = maxf(e, 1.0 - smoothstep(0.9, 1.7, Vector2((p.x - q[0]) / q[2], (p.y - q[1]) / q[3]).length()))
			o[k + 3] = int(e * 255.0)
	var im := Image.create_from_data(NB, NB, false, Image.FORMAT_RGBA8, o); im.resize(80, 80, Image.INTERPOLATE_TRILINEAR); im.resize(Monde.N, Monde.N, Image.INTERPOLATE_CUBIC); return ImageTexture.create_from_image(im)      # adouci : sinon les mailles se voient en damier sur les parois

## Les pics qu'on reconnaît : azimut (degrés, 0 = nord, 90 = est), distance, rayon, hauteur, forme. Aucun derrière la tour : le ciel y reste clair.
## Au couchant, le soleil descend entre deux cornes ; au levant, il sort derrière la table ; à droite de la tour, le grand mont blanc veille seul.
const PICS := [[27.0, 640.0, 250.0, 262.0, "veilleur"], [-56.0, 600.0, 150.0, 196.0, "corne"], [-22.5, 610.0, 135.0, 158.0, "corne2"], [80.0, 560.0, 170.0, 132.0, "table"], [118.0, 600.0, 120.0, 112.0, "table"], [158.0, 590.0, 170.0, 172.0, "aiguilles"], [-95.0, 610.0, 180.0, 168.0, "aiguilles"], [-140.0, 630.0, 250.0, 214.0, "veilleur"],
	[54.0, 370.0, 74.0, 112.0, "pile"], [-72.0, 380.0, 80.0, 124.0, "pile"], [104.0, 390.0, 70.0, 104.0, "pile"], [174.0, 375.0, 76.0, 112.0, "pile"], [-120.0, 385.0, 84.0, 118.0, "pile"]]

static func _profil(f: String, t: float, a: float, ri: float) -> float:              # hauteur (0 à 1) à la distance t (0 à 1) de l'axe
	match f:
		"veilleur": return clampf(pow(1.0 - t, 1.75) * 1.04 + ri * 0.13 * t * (1.0 - t) * 4.0, 0.0, 0.965)      # long cône creux, cime à peine tronquée
		"corne", "corne2": return pow(1.0 - t, 1.22) * (1.0 + 0.10 * sin(a * 3.0)) + ri * 0.20 * t * (1.0 - t) * 4.0
		"table": return lerpf(1.0, 0.44, smoothstep(0.50, 0.60, t + ri * 0.10)) * (1.0 - smoothstep(0.62, 1.0, t)) + 0.02 * ri
		"aiguilles": return pow(1.0 - t, 0.95) * (0.62 + 0.38 * pow(absf(sin(a * 2.5 + 0.6)), 3.0)) + ri * 0.26 * t * (1.0 - t) * 4.0
	return 0.0

## La couronne : passé le mur invisible, la crête de la vallée continue en vraies dents et en vrais cols, dans la même roche. Elle s'ouvre devant chaque pic, au couchant, au levant et derrière la tour.
const COLS := [[0.0, 26.0], [27.0, 13.0], [-38.5, 11.0], [-56.0, 9.0], [80.0, 11.0], [141.5, 12.0], [-95.0, 8.0], [-140.0, 13.0], [54.0, 5.0], [-72.0, 5.0], [174.0, 9.0]]
static func couronne(m: Monde) -> Array:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 512; var nr := 18; var b := FastNoiseLite.new(); b.seed = 9; b.frequency = 0.017; var ar := FastNoiseLite.new(); ar.seed = 21; ar.frequency = 0.030; ar.fractal_type = FastNoiseLite.FRACTAL_RIDGED; ar.fractal_octaves = 3; var pins: Array[Vector3] = []; var rg := RandomNumberGenerator.new(); rg.seed = 3
	for i in n + 1:
		var u := fposmod(i * 4.0 / n, 4.0); var s := (u - floorf(u)) * 2.0 - 1.0; var d := Vector2(s, -1.0).rotated(floorf(u) * PI / 2.0) * (Monde.TAILLE * 0.5 - 0.02); var rad := d.normalized(); var az := rad_to_deg(atan2(d.x, -d.y)); var h0 := m.hauteur(d.x, d.y); var amp := 1.0
		for c in COLS: var e: float = wrapf(az - float(c[0]), -180.0, 180.0) / float(c[1]); amp *= 1.0 - 0.94 * exp(-e * e)
		for r in nr + 1:
			var t := r / float(nr); var p := d + rad * 62.0 * t; var cr := 14.0 + 46.0 * smoothstep(-0.35, 0.45, b.get_noise_2d(p.x, p.y)); var y := h0 + amp * cr * smoothstep(0.0, 0.42, t) * (0.62 + 0.38 * ar.get_noise_2d(p.x, p.y)) * (1.0 - smoothstep(0.50, 1.0, t)) - (h0 + 30.0) * smoothstep(0.42, 1.0, t)
			st.set_smooth_group(0); st.add_vertex(Vector3(p.x, y, p.y))
			if r > 2 and r < 8 and rg.randf() < 0.018 and amp > 0.25: pins.append(Vector3(p.x, y - 0.4, p.y))
	for i in n:
		for r in nr: var q := i * (nr + 1) + r; for o in [q, q + nr + 1, q + 1, q + 1, q + nr + 1, q + nr + 2]: st.add_index(o)
	st.generate_normals(); return [st.commit(), pins]

static func pic(m: Monde, d: Array, graine: int) -> Mesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var az := deg_to_rad(d[0]); var c := Vector3(sin(az), 0, -cos(az)) * float(d[1]); var ra: float = d[2]; var h: float = d[3]; var f: String = d[4]; var na := 72; var nr := 22; var rg := RandomNumberGenerator.new(); rg.seed = graine * 7; var tours: Array = []      # une pile : trois à cinq doigts de roche serrés, de hauteurs inégales
	for i in rg.randi_range(3, 5): var ta := rg.randf() * TAU; tours.append([Vector2(cos(ta), sin(ta)) * ra * (0.0 if i == 0 else rg.randf_range(0.30, 0.52)), ra * rg.randf_range(0.26, 0.42), 1.0 if i == 0 else rg.randf_range(0.42, 0.86), rg.randf_range(-0.004, 0.004)])
	var no := FastNoiseLite.new(); no.seed = graine; no.frequency = 1.0; no.fractal_type = FastNoiseLite.FRACTAL_RIDGED; no.fractal_octaves = 3
	var cote := Vector3(cos(az), 0, sin(az)); var pench: float = {"corne": 0.30, "corne2": -0.34, "aiguilles": 0.10}.get(f, 0.0)
	for i in na + 1:
		var a := (i % na) * TAU / na; var u := Vector3(cos(a), 0, sin(a))
		for r in nr + 1:
			var t := r / float(nr); var q := u * (0.6 + t * 1.5); var ri := no.get_noise_3d(q.x, q.z, 3.0); var y := h * _profil(f, t, a, ri)
			if f == "pile":
				var pp := Vector2(u.x, u.z) * ra * t; y = -10.0
				for to in tours: var ec := pp - (to[0] as Vector2); var dt: float = ec.length() * (1.0 + 0.30 * no.get_noise_2d(ec.normalized().x * 0.9 + to[1], ec.normalized().y * 0.9)) / float(to[1]); y = maxf(y, h * float(to[2]) * (1.0 - 0.20 * dt + 0.16 * no.get_noise_2d(ec.x * 0.05, ec.y * 0.05) + ec.x * float(to[3])) * (1.0 - smoothstep(0.80, 1.28, dt)))
			var bo := 1.0 + 0.22 * no.get_noise_2d(cos(a) * 0.8 + 5.0, sin(a) * 0.8)
			var p := c + u * ra * t * bo * (Vector3(1.0, 1.0, 1.0)) + cote * pench * ra * pow(clampf(y / h, 0.0, 1.0), 1.4); p.y = y - 14.0 * t; st.set_uv(Vector2(h - y, clampf(y / (h * 0.62), 0.0, 1.5))); st.set_uv2(Vector2(h, 1.0)); st.add_vertex(p)
	for i in na:
		for r in nr: var q := i * (nr + 1) + r; for o in [q, q + nr + 1, q + 1, q + 1, q + nr + 1, q + nr + 2]: st.add_index(o)
	st.generate_normals(); return st.commit()
