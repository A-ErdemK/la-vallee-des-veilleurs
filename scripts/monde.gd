class_name Monde extends Node3D
## Relief, eau, forêt, ruines et ciel. Tout est placé par le code, donc facile à agrandir.

const TAILLE := 320.0
const N := 257
const PAS := TAILLE / (N - 1)
const MER := 4.0
## x, z, rayon plat, fondu, hauteur
const LIEUX := [[8.0, 126.0, 11.0, 44.0, 31.0], [26.0, 78.0, 8.0, 21.0, 16.0], [-40.0, 12.0, 6.5, 6.0, 5.7], [74.0, 2.0, 7.5, 27.0, 33.0], [-84.0, -44.0, 8.0, 23.0, 27.0], [38.0, -66.0, 9.0, 22.0, 22.0], [0.0, -124.0, 27.0, 11.0, 42.0]]
const CHEMINS := [[[8, 126], [14, 108], [24, 92], [26, 78], [18, 62], [2, 48], [-8, 30], [-6, 8], [6, -16], [22, -38], [34, -54], [38, -66]], [[-6, 8], [22, 4], [44, 10], [60, 6], [74, 2]], [[6, -16], [-18, -34], [-46, -36], [-66, -40], [-84, -44]]]

var haut := PackedFloat32Array()
var ctrl := PackedByteArray()
var tex_relief: ImageTexture
var tex_ctrl: ImageTexture
var mats := {}
var ciel: ShaderMaterial
var eau: ShaderMaterial
var monts: Array[ShaderMaterial] = []
var env: Environment
var vif := 1.18; var grave := 0.0                                         # grave : 1 dans une arène, les couleurs se taisent et les ombres se creusent
func aggraver(x: float) -> void: grave = x; env.adjustment_saturation = vif * lerpf(1.0, 0.86, x); env.adjustment_contrast = lerpf(1.07, 1.12, x)
var soleil: DirectionalLight3D
var cellules: Array[Node3D] = []
var b1 := FastNoiseLite.new()
var b2 := FastNoiseLite.new()
var hasard := RandomNumberGenerator.new()
var collisions: StaticBody3D; var sapins: Array[Vector3] = []; var fleurs: Array[Vector3] = []

func _init() -> void:
	b1.seed = 12; b1.frequency = 0.011; b1.fractal_octaves = 4
	b2.seed = 77; b2.frequency = 0.035; b2.fractal_octaves = 3
	hasard.seed = 2026

func _peindre(m: ShaderMaterial, image: String, e: float, teinte := Color.WHITE) -> void:      # applique une texture peinte si elle est là
	var c := "res://textures/peint_%s.png" % image
	if ResourceLoader.exists(c): m.set_shader_parameter("peint", load(c)); m.set_shader_parameter("peint_e", e); m.set_shader_parameter("peint_t", teinte)

static var _sh := {}                                                      # gardés en main : un effet qui s'éteint ne fait plus oublier son programme, donc plus d'accroc au coup suivant
static func sh(nom: String) -> Shader:
	if not _sh.has(nom): _sh[nom] = load("res://shaders/%s.gdshader" % nom)
	return _sh[nom]
func shader(nom: String, p := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = sh(nom)
	for k in p: m.set_shader_parameter(k, p[k])
	if nom in ECLAIRES: _eclairer(m)
	if nom == "toit": hauts.append(m)
	return m
const ECLAIRES := ["sol", "herbe", "feuille", "coeur", "matiere", "statue", "champ"]      # ceux qui reçoivent l'ombre des reliefs et des nuages (loin.gdshaderinc)
var eclaires: Array[ShaderMaterial] = []; var tex_horizon: ImageTexture; var _astre := [Vector4(0, 0, 0, 9), Vector4.ZERO]
func _eclairer(m: ShaderMaterial) -> void: eclaires.append(m); m.set_shader_parameter("horizon_t", tex_horizon); m.set_shader_parameter("astre", _astre[0]); m.set_shader_parameter("force_l", _astre[1])

func _forme(x: float, z: float) -> float:
	var n := b1.get_noise_2d(x, z); var h := 9.0 + n * 7.0 + b2.get_noise_2d(x, z) * 1.6
	h += smoothstep(92.0, 150.0, absf(x) + n * 16.0) * 44.0 + smoothstep(136.0, 158.0, absf(z + 6.0)) * 26.0
	h += smoothstep(-60.0, -118.0, z) * smoothstep(30.0, 90.0, absf(x)) * 16.0
	var dl := Vector2(x + 40.0, (z - 12.0) * 1.12).length() + b2.get_noise_2d(x * 1.4, z * 1.4) * 9.0
	h = lerpf(h, 0.2, 1.0 - smoothstep(23.0, 42.0, dl))
	var dr := _dist(Vector2(x, z), _ruisseau) + b2.get_noise_2d(x * 2.0, z * 2.0) * 1.6
	h = lerpf(h, 2.0, 1.0 - smoothstep(2.2, 11.0, dr))
	for l in LIEUX:
		var d := Vector2(x - l[0], z - l[1]).length() + b2.get_noise_2d(x * 1.7, z * 1.7) * minf(l[3] * 0.22, 4.0)
		h = lerpf(h, l[4], 1.0 - smoothstep(l[2], l[2] + l[3], d))
	return h

var _ruisseau := PackedVector2Array([Vector2(-21, -88), Vector2(-26, -70), Vector2(-20, -50), Vector2(-34, -28), Vector2(-38, -8)])

func _dist(p: Vector2, l: PackedVector2Array) -> float:
	var m := 1e9
	for i in l.size() - 1: m = minf(m, p.distance_to(Geometry2D.get_closest_point_to_segment(p, l[i], l[i + 1])))
	return m

var ailleurs := 0.0                                                       # au-delà de x = 1000, on est chez un gardien : le sol y est plat, à cette hauteur
func hauteur(x: float, z: float) -> float:
	if x > 1000.0 and ailleurs > 0.0: return ailleurs
	var u := clampf((x / TAILLE + 0.5) * (N - 1), 0, N - 1.001); var v := clampf((z / TAILLE + 0.5) * (N - 1), 0, N - 1.001)
	var i := int(u); var j := int(v); var fx := u - i; var fz := v - j; var k := j * N + i
	return lerpf(lerpf(haut[k], haut[k + 1], fx), lerpf(haut[k + N], haut[k + N + 1], fx), fz)

func sous(p: Vector3) -> float: return Grotte.SOL if Grotte.contient(p, 1.5) else hauteur(p.x, p.z)      # le sol réellement sous ce point, grotte comprise
func normale(x: float, z: float, e := 1.25) -> Vector3:
	return Vector3(hauteur(x - e, z) - hauteur(x + e, z), 2.0 * e, hauteur(x, z - e) - hauteur(x, z + e)).normalized()

func _etapes() -> Array[Callable]: return [_relief, _ciel, _terrain, _eaux, _herbe, _matieres, _foret, _champs, _ruines, herbe_des_dalles, _tour, _secrets, _contacts, _horizon]
func batir_doux(dit: Callable) -> void:                                    # le même travail, en rendant la main entre deux étapes : la fenêtre répond pendant le chargement
	var l := _etapes(); for i in l.size(): l[i].call(); dit.call((i + 1.0) / l.size()); await get_tree().process_frame
	regler(0.0)
func batir() -> void:
	for f in _etapes():
		var t := Time.get_ticks_msec(); f.call(); print("  ", f.get_method(), " ", Time.get_ticks_msec() - t, " ms")
	regler(0.0)

func _relief() -> void:
	var pistes: Array[PackedVector2Array] = []
	for c in CHEMINS:
		var courbe := Curve2D.new()
		for i in c.size():
			var a := Vector2(c[i][0], c[i][1]); var t := (Vector2(c[mini(i + 1, c.size() - 1)][0], c[mini(i + 1, c.size() - 1)][1]) - Vector2(c[maxi(i - 1, 0)][0], c[maxi(i - 1, 0)][1])) / 6.0
			courbe.add_point(a, -t, t)
		pistes.append(courbe.tessellate(3))
	haut.resize(N * N); ctrl.resize(N * N * 4)
	for j in N:
		for i in N: haut[j * N + i] = _forme((float(i) / (N - 1) - 0.5) * TAILLE, (float(j) / (N - 1) - 0.5) * TAILLE)
	for j in N:
		for i in N:
			var x := (float(i) / (N - 1) - 0.5) * TAILLE; var z := (float(j) / (N - 1) - 0.5) * TAILLE; var d := 1e9; var p := Vector2(x, z)
			for c in pistes: d = minf(d, _dist(p, c))
			var plat := 0.0
			for l in LIEUX.slice(1): plat = maxf(plat, 1.0 - smoothstep(l[2] * 0.62, l[2] * 0.95, p.distance_to(Vector2(l[0], l[1])) + b2.get_noise_2d(x * 3.0, z * 3.0) * 3.0))
			var foret := smoothstep(-0.05, 0.28, b1.get_noise_2d(x * 1.3 + 400.0, z * 1.3)); var k := (j * N + i) * 4
			ctrl[k] = int(255 * (1.0 - smoothstep(0.9, 3.0, d + b2.get_noise_2d(x * 4.0, z * 4.0) * 1.2))); ctrl[k + 1] = int(255 * plat); ctrl[k + 2] = int(255 * foret); ctrl[k + 3] = int(255 * Champs.masque(x, z, b2.get_noise_2d(x * 2.2 + 90.0, z * 2.2)) * smoothstep(0.80, 0.90, normale(x, z).y) * smoothstep(5.2, 6.0, haut[j * N + i]) * smoothstep(1.4, 2.6, d) * (1.0 - plat))
	tex_ctrl = ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_RGBA8, ctrl)); tex_horizon = Lointains.ombres(self)
	var pq := PackedFloat32Array(); pq.resize(N * N * 4); var ho := tex_horizon.get_image()      # hauteur, pente, et lieux que les nuages épargnent : l'herbe lit tout d'un coup au lieu de cinq fois
	for j in N:
		for i in N: var no := normale((float(i) / (N - 1) - 0.5) * TAILLE, (float(j) / (N - 1) - 0.5) * TAILLE); var k := (j * N + i) * 4; pq[k] = haut[j * N + i]; pq[k + 1] = no.x; pq[k + 2] = no.z; pq[k + 3] = ho.get_pixel(i, j).a
	var im := Image.create_from_data(N, N, false, Image.FORMAT_RGBAF, pq.to_byte_array()); im.convert(Image.FORMAT_RGBAH); tex_relief = ImageTexture.create_from_image(im)

func _c(x: float, z: float, k: int) -> float:
	var i := clampi(int((x / TAILLE + 0.5) * (N - 1) + 0.5), 0, N - 1); var j := clampi(int((z / TAILLE + 0.5) * (N - 1) + 0.5), 0, N - 1)
	return ctrl[(j * N + i) * 4 + k] / 255.0

func _terrain() -> void:
	var m := shader("sol", {"controle": tex_ctrl}); var q := 32; _peindre(m, "falaise", 0.085); m.set_shader_parameter("terre_p", load("res://textures/peint_terre.png")); m.set_shader_parameter("terre_e", 0.24); roc_sol = m; m.render_priority = 100
	for cj in range(0, N - 1, q):
		for ci in range(0, N - 1, q):
			var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for j in q + 1:
				for i in q + 1:
					var x := (float(ci + i) / (N - 1) - 0.5) * TAILLE; var z := (float(cj + j) / (N - 1) - 0.5) * TAILLE
					st.set_normal(normale(x, z)); st.add_vertex(Vector3(x, haut[(cj + j) * N + ci + i], z))
			for j in q:
				for i in q:
					var a := j * (q + 1) + i
					for k in [a, a + 1, a + q + 1, a + 1, a + q + 2, a + q + 1]: st.add_index(k)
			var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = m; add_child(mi); var bo: AABB = mi.mesh.get_aabb().grow(3.0); var en := Grotte.lieu(1.0, 0.0)
			if en.x > bo.position.x and en.x < bo.end.x and en.z > bo.position.z and en.z < bo.end.z: var m2: ShaderMaterial = m.duplicate(); var sh := Shader.new(); sh.code = Grotte.percer((m.shader as Shader).code); m2.shader = sh; mi.material_override = m2; _eclairer(m2)
	collisions = StaticBody3D.new(); add_child(collisions)
	var f := HeightMapShape3D.new(); f.map_width = N; f.map_depth = N; var h := haut.duplicate()
	for i in h.size(): h[i] = NAN if h[i] < 60.0 and Grotte.trou(Vector3((float(i % N) / (N - 1) - 0.5) * TAILLE, 0, (float(i / N) / (N - 1) - 0.5) * TAILLE)) else h[i] / PAS
	f.map_data = h; var c := CollisionShape3D.new(); c.shape = f; c.scale = Vector3.ONE * PAS; collisions.add_child(c)
	for k in 4:
		var mur := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(TAILLE, 300, 2); mur.shape = b
		mur.rotation.y = k * PI / 2; mur.position = Vector3(0, 60, TAILLE / 2 - 6).rotated(Vector3.UP, k * PI / 2); collisions.add_child(mur)

func _eaux() -> void:
	eau = shader("eau", {"relief": tex_relief}); var p := PlaneMesh.new(); p.size = Vector2(92, 150); var mi := MeshInstance3D.new()
	mi.mesh = p; mi.material_override = eau; mi.position = Vector3(-34, MER, -26); mi.cast_shadow = 0; add_child(mi)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var o := Vector3(-13.4, 0, -99.5); var dir := Vector3(-0.42, 0, 0.91).normalized(); var cote := dir.cross(Vector3.UP); var ny := 24
	for j in ny + 1:
		var t := float(j) / ny
		for i in 9:
			var u := i / 8.0; var q := o + dir * (-3.0 + 11.5 * pow(t, 0.42)) + cote * (u - 0.5) * (6.5 + t * 3.5); q.y = lerpf(42.2, MER - 0.2, clampf((t - 0.07) / 0.93, 0, 1) ** 1.25) + sin(u * PI) * 0.5 * t
			st.set_uv(Vector2(u, t)); st.set_normal(dir); st.add_vertex(q)
	for j in ny:
		for i in 8:
			var a := j * 9 + i
			for k in [a, a + 1, a + 9, a + 1, a + 10, a + 9]: st.add_index(k)
	var mc := st.commit(); var pied := o + dir * 8.5; pied.y = MER
	for k in 3: var ch := MeshInstance3D.new(); ch.name = "Cascade%d" % k; ch.mesh = mc; ch.material_override = shader("cascade", {"nappe": float(k)}); ch.cast_shadow = 0; add_child(ch)
	var dm := PlaneMesh.new(); dm.size = Vector2(15, 11); var ec := MeshInstance3D.new(); ec.mesh = dm; ec.material_override = shader("ecume"); ec.cast_shadow = 0; ec.position = pied + dir * 1.2 + Vector3.UP * 0.10; ec.rotation.y = atan2(dir.x, dir.z); add_child(ec)
	var br := GPUParticles3D.new(); var bp := ParticleProcessMaterial.new(); bp.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; bp.emission_box_extents = Vector3(4.2, 0.3, 1.0); bp.direction = Vector3(0, 1.0, 0.7); bp.spread = 30.0; bp.initial_velocity_min = 1.2; bp.initial_velocity_max = 3.0; bp.gravity = Vector3(0, -0.25, 0); bp.damping_min = 0.6; bp.damping_max = 1.0; bp.scale_min = 1.0; bp.scale_max = 1.9
	var c1 := Curve.new(); c1.add_point(Vector2(0, 0.25)); c1.add_point(Vector2(1, 1)); var c2 := CurveTexture.new(); c2.curve = c1; bp.scale_curve = c2; var gr := Gradient.new(); gr.offsets = PackedFloat32Array([0.0, 0.18, 1.0]); gr.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)]); var gt := GradientTexture1D.new(); gt.gradient = gr; bp.color_ramp = gt; var g2 := Gradient.new(); g2.colors = PackedColorArray([Color(0, 1, 1), Color(1, 1, 1)]); var g3 := GradientTexture1D.new(); g3.gradient = g2; bp.color_initial_ramp = g3
	var bq := QuadMesh.new(); bq.size = Vector2(4.6, 3.6); bq.material = shader("brume"); br.draw_pass_1 = bq; br.process_material = bp; br.amount = 22; br.lifetime = 4.2; br.preprocess = 4.0; br.position = pied + dir * 0.6 + Vector3.UP * 0.6; br.rotation.y = atan2(dir.x, dir.z); br.visibility_aabb = AABB(Vector3(-14, -3, -8), Vector3(28, 16, 26)); br.cast_shadow = 0; add_child(br)

const VENT := -0.38                                                       # le vent dominant de la vallée, celui des shaders (0.55, 0.22) : tout se couche vers lui
func _herbe() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var r := RandomNumberGenerator.new(); r.seed = 5; var idx := 0
	# une touffe : six coups de pinceau couchés du même côté (+x, le sens du vent), du long brin de paille au rejet d'encre qui part à contresens
	for b: Array in [[-0.16, 0.02, 0.10, 0.78, 0.40, 0.013, 0.95], [-0.10, -0.09, -0.42, 0.62, 0.36, 0.015, 0.62], [-0.05, 0.10, 0.55, 0.54, 0.30, 0.016, 0.55], [0.03, -0.03, -0.12, 0.44, 0.34, 0.017, 0.80], [0.09, 0.06, 1.05, 0.33, 0.20, 0.016, 0.18], [-0.20, -0.05, 2.75, 0.30, 0.12, 0.015, 0.12],
		[0.17, -0.14, 0.28, 0.66, 0.30, 0.013, 0.72], [-0.24, 0.16, -0.20, 0.50, 0.26, 0.015, 0.42], [0.14, 0.17, -0.70, 0.46, 0.28, 0.015, 0.66], [0.01, -0.20, 0.80, 0.36, 0.22, 0.016, 0.30], [0.24, 0.02, 0.05, 0.58, 0.44, 0.012, 1.00]]:
		var d := Vector3(cos(b[2]), 0, sin(b[2])); var pied := Vector3(b[0], 0, b[1]); var c := Vector3(-d.z, 0, d.x) * float(b[5]); st.set_color(Color(b[6], 0, 0))
		for q in [[0.0, 0.62], [0.52, 1.0]]:                             # le ventre du trait est au milieu, comme une touche appuyée puis relevée
			for s in [-1.0, 1.0]: st.set_uv(Vector2(s, q[0])); st.set_normal(Vector3.UP); st.add_vertex(pied + d * float(b[4]) * pow(q[0], 1.8) + Vector3.UP * float(b[3]) * (q[0] * 1.24 - 0.24 * q[0] * q[0]) + c * s * q[1] + Vector3.DOWN * (0.10 if q[0] == 0.0 else 0.0))
		st.set_uv(Vector2(0, 1)); st.set_normal(Vector3.UP); st.add_vertex(pied + d * float(b[4]) + Vector3.UP * float(b[3]))
		for k in [0, 1, 2, 1, 3, 2, 2, 3, 4]: st.add_index(idx + k)
		idx += 5
	var maille := st.commit(); touffe = maille; var m := shader("herbe", {"relief": tex_relief, "controle": tex_ctrl})
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)                # au loin : sept brins d'un seul triangle, un peu plus larges ; quatre fois moins de points à calculer
	for b: Array in [[-0.16, 0.02, 0.10, 0.78, 0.40, 0.026, 0.95], [-0.10, -0.09, -0.42, 0.62, 0.36, 0.029, 0.62], [0.17, -0.14, 0.28, 0.66, 0.30, 0.026, 0.72], [0.03, -0.03, -0.12, 0.48, 0.34, 0.032, 0.80], [-0.24, 0.16, -0.20, 0.50, 0.26, 0.029, 0.42], [0.24, 0.10, 0.05, 0.58, 0.44, 0.025, 1.00], [0.02, 0.19, 0.60, 0.42, 0.24, 0.031, 0.20]]:
		var d := Vector3(cos(b[2]), 0, sin(b[2])); var pied := Vector3(b[0], 0, b[1]); var c := Vector3(-d.z, 0, d.x) * float(b[5]); st.set_color(Color(b[6], 0, 0)); st.set_normal(Vector3.UP)
		for q: Array in [[-1.0, 0.0, pied - c + Vector3.DOWN * 0.1], [1.0, 0.0, pied + c + Vector3.DOWN * 0.1], [0.0, 1.0, pied + d * float(b[4]) + Vector3.UP * float(b[3])]]: st.set_uv(Vector2(q[0], q[1])); st.add_vertex(q[2])
	var loin := st.commit()
	for d: Array in [[720, maille], [440, loin]]:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = d[1]; mm.instance_count = d[0]
		for i in int(d[0]): mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, VENT + r.randfn(0.0, 0.5)).scaled(Vector3.ONE * r.randf_range(0.8, 1.35)), Vector3(r.randf() * 11.0, 0, r.randf() * 11.0)))
		_mm.append(mm)
	for i in 81:
		var g := MultiMeshInstance3D.new(); g.material_override = m; g.cast_shadow = 0; g.custom_aabb = AABB(Vector3(-1, -60, -1), Vector3(13, 160, 13)); g.multimesh = _mm[0]; add_child(g); cellules.append(g)
var _mm: Array[MultiMesh] = []; var touffe: Mesh; var mer: ShaderMaterial; var troncs: Array[Vector3] = []

func suivre(p: Vector3) -> void:                                      # l'herbe se replace autour de la caméra
	var cx := floori(p.x / 11.0) - 4; var cz := floori(p.z / 11.0) - 4
	for i in 81:
		var ix := i % 9; var iz := i / 9; var x := cx + posmod(ix - cx, 9); var z := cz + posmod(iz - cz, 9); var q := Vector3(x * 11.0, 0, z * 11.0); var g := cellules[i] as MultiMeshInstance3D
		if g.position != q:
			g.position = q; var h := hauteur(q.x + 5.5, q.z + 5.5); g.custom_aabb = AABB(Vector3(-1, h - 9, -1), Vector3(13, 19, 13)); g.reset_physics_interpolation()
		var dd := Vector2(q.x + 5.5 - p.x, q.z + 5.5 - p.z).length(); var v := _mm[0 if dd < 17.0 else 1]
		if g.multimesh != v: g.multimesh = v
		g.visible = dd < 50.0

func _tex(n: String) -> Texture2D: return load("res://textures/%s.png" % n)

func _matieres() -> void:
	mats = {
		"Ecorce_doree": shader("matiere", {"mousse": 0.4}),
		"Ecorce_crosse": shader("matiere", {"mousse": 0.3}),
		"Ecorce_morte": shader("matiere", {"mousse": 0.2}),
		"Feuille_Chapeaux": shader("feuille", {"forme": load("res://modeles/flore/feuille_chapeaux.res"), "bas": Color("3b4028"), "haut": Color("94803e"), "autre": Color("93602f"), "cime": 6.0, "loin": 38.0}),
		"Feuille_Capuche": shader("feuille", {"forme": load("res://modeles/flore/feuille_capuche.res"), "bas": Color("18292a"), "haut": Color("445c4c"), "autre": Color("5c6646"), "cime": 9.5, "souple": 0.05, "loin": 38.0}),
		"Feuille_Crosse": shader("feuille", {"forme": load("res://modeles/flore/feuille_crosse.res"), "bas": Color("4a1a1a"), "haut": Color("9c3a24"), "autre": Color("a65c30"), "cime": 10.0, "loin": 58.0}),
		"Feuille_Buisson": shader("feuille", {"forme": load("res://modeles/flore/feuille_buisson.res"), "bas": Color("2a3626"), "haut": Color("666a3c"), "autre": Color("87643a"), "cime": 1.6, "loin": 26.0}),
		"roche": shader("statue", {"ouvre": false, "encre": true, "clair": Color("a09a8c"), "fonce": Color("4e4e50"), "seuil": 0.74}),
		"Rocks": shader("matiere", {"mousse": 0.85}),
		"PathRocks": shader("matiere", {"mousse": 0.35}),
		"Herbier": shader("herbier"),
		"ruine": shader("matiere", {"mousse": 0.7, "ouvre": true}),
		"fut": shader("matiere", {"mousse": 0.42, "ouvre": true}),
		"tour": shader("matiere", {"mousse": 0.42, "detache": 1.0}),
	}
	for q in [["ruine", "pierre", 0.40], ["tour", "pierre", 0.26], ["fut", "pierre", 0.40], ["PathRocks", "pierre", 0.55], ["Rocks", "falaise", 0.22], ["Ecorce_doree", "ecorce", 0.55], ["Ecorce_crosse", "ecorce", 0.40], ["Ecorce_morte", "ecorce", 0.55]]: _peindre(mats[q[0]], q[1], q[2])
	for q in ["Ecorce_doree", "Ecorce_crosse", "Ecorce_morte"]: (mats[q] as ShaderMaterial).set_shader_parameter("ouvre", true)      # un tronc ne cache jamais un duel
	for q in [["Chapeaux", "Feuille_Chapeaux"], ["Capuche", "Feuille_Capuche"], ["Crosse", "Feuille_Crosse"], ["Buisson", "Feuille_Buisson"]]:
		var f: ShaderMaterial = mats[q[1]]; mats["Coeur_" + q[0]] = shader("coeur", {"bas": (f.get_shader_parameter("bas") as Color).lightened(0.02), "haut": f.get_shader_parameter("haut"), "autre": f.get_shader_parameter("autre"), "cime": f.get_shader_parameter("cime")})

	for k in mats:
		if (mats[k] as ShaderMaterial).shader.resource_path.ends_with("feuille.gdshader"): mats[k].render_priority = 2     # feuilles après les masses pleines : beaucoup sont alors cachées

func plante(nom: String, p: Vector3, ry: float, e: float, portee: float) -> void:      # fleurs, fougères, plumes
	var cle := "plante:" + nom
	if not _cache.has(cle): var me: ArrayMesh = load("res://modeles/flore/%s.res" % nom); me.surface_set_material(0, mats["Herbier"]); _cache[cle] = me
	var mi := MeshInstance3D.new(); mi.mesh = _cache[cle]; mi.transform = Transform3D(Basis(Vector3.UP, ry).scaled(Vector3.ONE * e), p); mi.cast_shadow = 0; mi.visibility_range_end = portee; mi.visibility_range_end_margin = 4.0; add_child(mi)

func roche(nom: String, p: Vector3, ry := 0.0, e := 1.0, dur := true) -> void:        # nos rochers, taillés à l'atelier (atelier/pierre.py)
	var mi := pose("res://modeles/veilleurs/%s.glb" % nom, p, ry, e, 0.0, mats["roche"])
	if dur: bloc(creux(mi.mesh) if nom.begins_with("chemi") else convexe(mi.mesh), mi.transform)

func arbre(nom: String, p: Vector3, ry := 0.0, e := 1.0, feuilles := 38.0) -> void:
	var cle := "arbre:" + nom
	if not _cache.has(cle):
		var nu := nom.begins_with("Mort"); var c: ArrayMesh = load("res://modeles/flore/%s.res" % (nom if nu else nom + "_corps")); var f: ArrayMesh = null if nu else load("res://modeles/flore/%s_feuilles.res" % nom)      # nos arbres : atelier/arbres.py
		for i in c.get_surface_count(): c.surface_set_material(i, mats[c.surface_get_material(i).resource_name])
		_cache[cle] = [c, f]; if f: f.surface_set_material(0, mats[f.surface_get_material(0).resource_name])
	var t := Transform3D(Basis(Vector3.UP, ry).scaled(Vector3.ONE * e), p)
	var a := MeshInstance3D.new(); a.mesh = _cache[cle][0]; a.transform = t; add_child(a); if nom.begins_with("Crosse"): crosses.append([t, _cache[cle][0]])
	if _cache[cle][1]: var b := MeshInstance3D.new(); b.mesh = _cache[cle][1]; b.transform = t; b.cast_shadow = 0; b.visibility_range_end = feuilles; add_child(b)
	appuis.append([Vector2(p.x, p.z), Vector2.ONE * (0.45 if nom.begins_with("Buisson") else 0.40) * e, 0.0, (1.1 if nom.begins_with("Buisson") else 2.6) * e])
	if nom.begins_with("Buisson"): a.visibility_range_end = 75.0

var crosses: Array[Array] = []                                           # les arbres-crosses posés : [place, maillage], pour leurs lanternes
var _cache := {}
func modele(chemin: String, matiere: Material = null) -> Array:          # [maillage, transformation]
	if _cache.has(chemin): return _cache[chemin]
	var s: Node = load(chemin).instantiate(); var mi := s.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var t := Transform3D.IDENTITY; var n: Node = mi
	while n is Node3D: t = (n as Node3D).transform * t; n = n.get_parent()
	var me: Mesh = mi.mesh.duplicate()
	for i in me.get_surface_count():
		var nom := mi.mesh.surface_get_material(i).resource_name if mi.mesh.surface_get_material(i) else ""
		if "Bush" in chemin and nom.begins_with("Leaves"): nom = "Feuille_Buisson"
		me.surface_set_material(i, matiere if matiere else mats.get(nom, mats["Rocks"]))
		if matiere == null and not mats.has(nom) : print("matière inconnue : ", nom, " ", chemin)
	s.free(); _cache[chemin] = [me, t]; return _cache[chemin]

func pose(chemin: String, p: Vector3, ry := 0.0, e := 1.0, portee := 0.0, matiere: Material = null, incl := Vector3.ZERO) -> MeshInstance3D:
	var d := modele(chemin, matiere); var mi := MeshInstance3D.new(); mi.mesh = d[0]
	mi.transform = Transform3D(Basis.from_euler(Vector3(incl.x, ry, incl.z)).scaled(Vector3.ONE * e), p) * d[1]
	if portee > 0.0: mi.visibility_range_end = portee; mi.visibility_range_end_margin = 4.0; mi.cast_shadow = 0
	add_child(mi); if portee == 0.0 and "Tree" not in chemin: _appui(mi)
	return mi

var _formes := {}
func convexe(m: Mesh) -> Shape3D:
	if not _formes.has(m): _formes[m] = m.create_convex_shape(true, false)
	return _formes[m]
func creux(m: Mesh) -> Shape3D:
	if not _formes.has(m): _formes[m] = m.create_trimesh_shape()
	return _formes[m]

var fins := StaticBody3D.new()                                          # colonnes et piliers : la caméra passe au travers
func bloc(forme: Shape3D, t: Transform3D, fin := false) -> void:
	if fin and not fins.is_inside_tree(): fins.collision_layer = 2; add_child(fins)
	var c := CollisionShape3D.new(); c.shape = forme; c.transform = t; (fins if fin else collisions).add_child(c)

var tex_contact: ImageTexture
const NC := 1024
var appuis: Array[Array] = []                                            # ce qui touche le sol : [centre, demi-largeurs, angle, portée de l'ombre]
func _appui(mi: MeshInstance3D) -> void:                                 # l'emprise au sol d'un maillage posé
	var b := mi.mesh.get_aabb(); var t := mi.transform; var c := t * b.get_center(); var e := t.basis.get_scale() * b.size * 0.5
	if absf(t.basis.y.normalized().y) < 0.8 or c.y - e.y > hauteur(c.x, c.z) + 1.4: return
	appuis.append([Vector2(c.x, c.z), Vector2(e.x, e.z), atan2(-t.basis.x.z, t.basis.x.x), clampf(e.y * 1.1, 0.6, 3.0)])
func _contacts() -> void:                                                # une fois pour toutes : le pied des choses s'assombrit, elles pèsent sur le sol
	var o := PackedByteArray(); o.resize(NC * NC); var pas := TAILLE / NC
	for a in appuis:
		var c: Vector2 = a[0]; var h: Vector2 = a[1]; var co := cos(a[2]); var si := sin(a[2]); var po: float = a[3]; var ra := h.length() + po
		var i0 := maxi(int((c.x - ra) / pas) + NC / 2, 0); var i1 := mini(int((c.x + ra) / pas) + NC / 2 + 1, NC - 1); var j0 := maxi(int((c.y - ra) / pas) + NC / 2, 0); var j1 := mini(int((c.y + ra) / pas) + NC / 2 + 1, NC - 1)
		for jj in range(j0, j1 + 1):
			for ii in range(i0, i1 + 1):
				var x := (ii + 0.5) * pas - TAILLE / 2 - c.x; var z := (jj + 0.5) * pas - TAILLE / 2 - c.y
				var qx := maxf(absf(x * co - z * si) - h.x, 0.0); var qz := maxf(absf(x * si + z * co) - h.y, 0.0); var u := 1.0 - sqrt(qx * qx + qz * qz) / po
				if u > 0.0: var k := jj * NC + ii; o[k] = 255 - int((255 - o[k]) * (1.0 - 0.95 * pow(u, 1.5)))
	tex_contact = ImageTexture.create_from_image(Image.create_from_data(NC, NC, false, Image.FORMAT_R8, o)); RenderingServer.global_shader_parameter_set("contact", tex_contact)      # gardée en main, sinon elle est libérée

func _champs() -> void: var c := Champs.new(); c.name = "Champs"; add_child(c); c.semer(self)
func _foret() -> void:
	var pris: Array[Vector2] = []; var nat := "res://modeles/nature/%s.gltf"
	var fut := CylinderShape3D.new(); fut.radius = 0.42; fut.height = 6.0
	var essais := 0
	while pris.size() < 330 and essais < 9000:
		essais += 1; var x := hasard.randf_range(-138, 138); var z := hasard.randf_range(-146, 150); var h := hauteur(x, z)
		if h < 5.4 or normale(x, z).y < 0.72 or _c(x, z, 0) > 0.05 or _c(x, z, 1) > 0.02: continue
		var f := _c(x, z, 2); var bord := smoothstep(80.0, 120.0, absf(x))
		if hasard.randf() > f * 0.85 + bord * 0.5 + 0.05: continue
		var p := Vector2(x, z); var ok := true
		for l in LIEUX: if p.distance_to(Vector2(l[0], l[1])) < l[2] + 5.0: ok = false
		if absf(x - 8.0) < 15.0 and z > 88.0: ok = false                    # garder la vue dégagée au départ
		for q in pris: if q.distance_squared_to(p) < 17.0: ok = false; break
		if not ok: continue
		pris.append(p); var pin := h > 15.0 or hasard.randf() < 0.42; var e := hasard.randf_range(0.8, 1.35)
		var na := ("Capuche_%d" % hasard.randi_range(1, 5)) if pin else ("Chapeaux_%d" % hasard.randi_range(1, 5)); var ra := hasard.randf() * TAU
		if _c(x, z, 3) > 0.3 and pris.size() % 12 != 0: continue                # un champ reste ouvert, avec un arbre seul de loin en loin
		arbre(na, Vector3(x, h - (0.50 if pin else 0.28), z), ra, e)
		troncs.append(Vector3(x, h, z))
		if pin: sapins.append(Vector3(x, h, z))
		bloc(fut, Transform3D(Basis(), Vector3(x, h + 2.5, z)))
	for a in [[36, 88, 1.1, 1], [35, 70, 1.0, 2], [-46, 16, 1.0, 3], [-33.5, 7, 0.8, 1], [82, 8, 1.1, 2], [66, -5, 0.9, 3], [48, -72, 1.2, 1], [29, -60, 0.95, 2], [-1, 131, 1.0, 3], [-20, -106, 1.25, 1], [21, -112, 1.15, 2]]:
		arbre("Crosse_%d" % a[3], Vector3(a[0], hauteur(a[0], a[1]) - 0.15, a[1]), a[0] * 1.7, a[2], 58.0); bloc(fut, Transform3D(Basis(), Vector3(a[0], hauteur(a[0], a[1]) + 2.5, a[1])))
	for a in [[-93, -40, 1.1, 1], [-76, -52, 0.9, 2], [-88, -53, 0.8, 1]]: arbre("Mort_%d" % a[3], Vector3(a[0], hauteur(a[0], a[1]) - 0.1, a[1]), a[0], a[2])
	var petits := [["Bush_Common", 110, 60.0], ["Bush_Common_Flowers", 50, 60.0], ["Fern_1", 170, 38.0], ["Flower_3_Group", 230, 34.0], ["Flower_4_Group", 210, 34.0], ["Plant_1", 60, 36.0], ["Plant_7", 60, 36.0]]
	for t in petits:
		var k := 0; var g := 0
		while k < t[1] and g < 4000:
			g += 1; var x := hasard.randf_range(-105, 105); var z := hasard.randf_range(-115, 140); var h := hauteur(x, z)
			if h < 5.2 or normale(x, z).y < 0.8 or _c(x, z, 0) > 0.35 or _c(x, z, 1) > 0.4: continue
			if hasard.randf() > (1.0 - _c(x, z, 2) * 0.7 if t[0].begins_with("Flower") else 0.3 + _c(x, z, 2)): continue
			k += 1; var ee := hasard.randf_range(0.8, 1.3)
			if t[0].begins_with("Flower"): fleurs.append(Vector3(x, h, z))
			if t[0] == "Bush_Common": arbre("Buisson_%d" % (1 + k % 2), Vector3(x, h - 0.05, z), hasard.randf() * TAU, ee, 26.0)
			elif t[0] == "Bush_Common_Flowers": arbre("Buisson_%d" % (1 + k % 2), Vector3(x, h - 0.05, z), hasard.randf() * TAU, ee * 0.8, 26.0); plante("Lanterne", Vector3(x + 0.7, hauteur(x + 0.7, z + 0.4) - 0.03, z + 0.4), k, ee, 34.0)
			else: plante({"Fern_1": "Fougere", "Flower_3_Group": "Lanterne", "Flower_4_Group": "Ombelle", "Plant_1": "Plume", "Plant_7": "Plume"}[t[0]], Vector3(x, h - 0.04, z), hasard.randf() * TAU, ee * (1.45 if t[0].begins_with("Flower") else 1.1), t[2])
	var k2 := 0
	while k2 < 120:
		var x := hasard.randf_range(-120, 120); var z := hasard.randf_range(-130, 140); var h := hauteur(x, z)
		if _c(x, z, 0) > 0.1 or _c(x, z, 1) > 0.1: continue
		k2 += 1; var e := hasard.randf_range(0.5, 1.5) * (1.9 if hasard.randf() < 0.18 else 1.0); roche("roc%d" % hasard.randi_range(1, 3), Vector3(x, h - 0.05 * e, z), hasard.randf() * TAU, e * 0.85, e > 0.8)
	var rc := RandomNumberGenerator.new(); rc.seed = 77; var ch := 0; var es := 0      # les rochers à chapeau, par deux ou trois, à l'écart des chemins : les premiers veilleurs les ont imités
	while ch < 9 and es < 4000:
		es += 1; var x := rc.randf_range(-105, 105); var z := rc.randf_range(-110, 125); var h := hauteur(x, z); var ok := h > 7.0 and normale(x, z).y > 0.80 and _c(x, z, 0) < 0.05 and _c(x, z, 1) < 0.02 and not (absf(x - 8.0) < 16.0 and z > 88.0)
		for l in LIEUX: if Vector2(x - l[0], z - l[1]).length() < l[2] + 9.0: ok = false
		for q: Vector3 in troncs: if Vector2(q.x - x, q.z - z).length() < 4.5: ok = false
		if not ok: continue
		ch += 1; var ec := rc.randf_range(1.0, 1.7); roche("chemi%d" % (1 + ch % 2), Vector3(x, h - 0.25, z), rc.randf() * TAU, ec); var a := rc.randf() * TAU; var x2 := x + cos(a) * 4.2; var z2 := z + sin(a) * 4.2
		roche("chemi1", Vector3(x2, hauteur(x2, z2) - 0.35, z2), rc.randf() * TAU, ec * rc.randf_range(0.45, 0.7)); roche("roc3", Vector3(x - cos(a) * 3.0, hauteur(x - cos(a) * 3.0, z - sin(a) * 3.0) - 0.1, z - sin(a) * 3.0), a, 0.7)

var sculptures: Array[MeshInstance3D] = []
const STATUES := ["droit", "penche", "ebreche", "sans_tete", "souche"]
func veilleur(nom: String, p: Vector3, vers: Vector3, e := 1.0, incl := Vector3.ZERO) -> MeshInstance3D:      # nos sculptures (atelier/pierre.py). Une statue regarde vers un point ; un mur ou une porte s'y présente de face
	if not mats.has("statue"): mats["statue"] = shader("statue")
	var ry := atan2(vers.x - p.x, vers.z - p.z); var mi := pose("res://modeles/veilleurs/%s.glb" % nom, p, ry, e, 0.0, mats["statue"], incl); sculptures.append(mi); var st := nom in STATUES
	bloc(convexe(mi.mesh) if st and nom != "sans_tete" else creux(mi.mesh), mi.transform, st or nom.begins_with("porte")); return mi
func _mur(nom: String, x: float, z: float, ry: float, e := 1.0) -> void:
	var d := Vector3(cos(ry), 0, -sin(ry)) * 1.9 * e; var y := minf(hauteur(x + d.x, z + d.z), hauteur(x - d.x, z - d.z)); var p := Vector3(x, minf(y + 0.12, hauteur(x, z) - 0.02), z); veilleur(nom, p, p + Vector3(sin(ry), 0, cos(ry)), e)
func _ruines() -> void:
	for i in range(1, 6):                                             # une esplanade ronde et des arches autour de chaque feu
		var l: Array = LIEUX[i]; var c := Vector3(l[0], l[4], l[1]); var r: float = l[2] * 0.72; var n := 6 + i % 2
		var dalle := CylinderMesh.new(); dalle.top_radius = r; dalle.bottom_radius = r + 0.5; dalle.height = 1.6; dalle.radial_segments = 18; dalle.rings = 1
		var md := MeshInstance3D.new(); md.mesh = dalle; var pierre := shader("dalle", {"centre": c + Vector3(0, 0.25, 0), "rayon": r, "graine": i * 3.7, "feuilles": [0.0, 1.0, 0.7, 0.8, 0.45, 1.0][i]}); _peindre(pierre, "pierre", 0.26, mats["tour"].get_shader_parameter("peint_t")); dalles.append([c + Vector3(0, 0.25, 0), r]); md.material_override = pierre; md.position = c - Vector3(0, 0.55, 0); add_child(md); bloc(dalle.create_convex_shape(), md.transform)
		var m2 := MeshInstance3D.new(); var d2 := dalle.duplicate(); d2.top_radius = 1.7; d2.bottom_radius = 2.1; d2.height = 0.5; m2.mesh = d2; m2.material_override = pierre; m2.position = c + Vector3(0, 0.45, 0); add_child(m2); bloc(d2.create_convex_shape(), m2.transform)
		for k in n:
			var a := k * TAU / n + i * 0.7
			if _sur_chemin(l, a): continue                                 # on laisse l'entrée libre
			var q := c + Vector3(cos(a), 0, sin(a)) * (r - 0.95) + Vector3(0, 0.25, 0); var rup := hasard.randf()      # les anciens gardiens, penchés vers leur feu
			veilleur(STATUES[0 if rup < 0.30 else (1 if rup < 0.55 else (2 if rup < 0.72 else (3 if rup < 0.87 else 4)))], q, c, 0.94 + 0.14 * fposmod(k * 0.618 + i * 0.3, 1.0), Vector3(0.03 * sin(k * 2.4), 0, 0.045 * sin(k * 3.7 + i)))
	var a1: Array = LIEUX[1]
	var po := Vector3(23.4, 0, 93.2); po.y = minf(hauteur(po.x - 1.9, po.z + 0.8), hauteur(po.x + 1.9, po.z - 0.8)) - 0.62; veilleur("porte", po, po + Vector3(sin(0.42), 0, cos(0.42)), 1.28)                         # une porte ouverte qui encadre le feu et, derrière, la tour
	_mur("mur_lune", a1[0] + 8.6, a1[1] + 5.0, 1.1, 1.1); _mur("muret", a1[0] - 9.0, a1[1] + 4.0, -1.0, 1.1)
	_aqueduc()
	for k in 9:                                                       # pas japonais et murets vers l'îlot
		var t := k / 8.0; var p := Vector2(-10, 20).lerp(Vector2(-33, 14), t) + Vector2(0, sin(k * 1.9) * 1.2); roche("pas", Vector3(p.x, MER + 0.12, p.y), k * 1.3, 0.92 + 0.1 * sin(k * 2.3))
	for d in [[12, 54, 0.4], [-2, 40, 1.9], [27, -44, 0.9], [-52, -35, 0.2], [52, 9, 1.4], [7, 97, 0.6]]:
		var y := hauteur(d[0], d[1]); _mur(["mur_ouvert", "mur_lune", "muret"][int(d[0] + d[1] + 200) % 3], d[0] + 4.0, d[1], d[2], 1.05); var qx := Vector3(d[0] - 3.4, y - 0.2, d[1] + 1.0); qx.y = hauteur(qx.x, qx.z) - 0.12; veilleur(STATUES[int(d[0] + 100) % 4], qx, qx + Vector3(sin(d[2] * 3.0), 0, cos(d[2] * 3.0)), 0.95, Vector3(0.05, 0, 0.10 * sin(d[0])))

func _secrets() -> void: var s := DecorSecrets.new(); s.name = "Secrets"; add_child(s); s.batir(self)      # trois traces du temps d'avant (scripts/decor_secrets.gd)
var dalles: Array = []
func herbe_des_dalles() -> void:                                         # l'herbe reprend les joints et le pourtour des esplanades
	var r := RandomNumberGenerator.new(); r.seed = 23; var pl: Array[Transform3D] = []
	for d in dalles:
		var c: Vector3 = d[0]; var ra: float = d[1]
		for b in 34:                                                      # par bouquets, plutôt au bord, jamais dans le passage du milieu
			var a := r.randf() * TAU; var q := ra * lerpf(0.60, 0.98, sqrt(r.randf())); var o := c + Vector3(cos(a), 0, sin(a)) * q
			for k in r.randi_range(1, 5): var p := o + Vector3(r.randf_range(-0.3, 0.3), 0, r.randf_range(-0.3, 0.3)); if Vector2(p.x - c.x, p.z - c.z).length() < ra - 0.06: pl.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.26, 0.52)), p))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = touffe; mm.instance_count = pl.size(); for i in pl.size(): mm.set_instance_transform(i, pl[i])
	var g := MultiMeshInstance3D.new(); g.multimesh = mm; g.material_override = shader("herbe", {"relief": tex_relief, "controle": tex_ctrl, "libre": true, "portee": 60.0}); g.cast_shadow = 0; add_child(g)

func _sur_chemin(l: Array, a: float) -> bool:
	for ch in CHEMINS:
		for i in (ch as Array).size():
			if absf(ch[i][0] - l[0]) + absf(ch[i][1] - l[1]) > 1.0: continue
			for v in [i - 1, i + 1]:
				if v >= 0 and v < ch.size() and absf(wrapf(atan2(ch[v][1] - l[1], ch[v][0] - l[0]) - a, -PI, PI)) < 0.5: return true
	return false

func _porte(p: Vector3, ry: float, h: float, ep: float) -> void:
	var d := Vector3(cos(ry), 0, -sin(ry)); var a := p - d * 3.5; var b := p + d * 3.5; var y := maxf(hauteur(a.x, a.z), hauteur(b.x, b.z)) + h; _arche(a, b, y, ep, true)
	for q in [p - d * 2.85, p + d * 2.85]:
		var s := hauteur(q.x, q.z) - 1.0; _boite(Vector3(q.x, (s + y) / 2.0, q.z), Vector3(1.5, y - s, ep + 0.2), ry, true); _boite(Vector3(q.x, y + 0.1, q.z), Vector3(1.8, 0.35, ep + 0.55), ry, true)

func _aqueduc() -> void:                                               # grandes arches qui enjambent la vallée, à moitié tombées
	var pas := 11.0; var y1 := 25.0; var dep := Vector3(-4.0, 0, -57.0); var dir := Vector3(-0.985, 0, 0.17)
	for k in 8:
		var p := dep + dir * pas * k; var sol := hauteur(p.x, p.z)
		var coupe: float = [0.35, 1.0, 1.0, 1.0, 0.55, 0.25, 1.0, 1.0][k]; var h := (y1 - sol + 3.0) * coupe
		_boite(Vector3(p.x, sol - 3.0 + h / 2.0, p.z), Vector3(2.6, h, 3.4), atan2(-dir.z, dir.x)); 
		if coupe == 1.0: _boite(Vector3(p.x, y1 + 0.25, p.z), Vector3(3.3, 0.6, 4.0), atan2(-dir.z, dir.x))
		if k in [1, 2, 6]: _arche(p, p + dir * pas, y1, 2.9)
		if coupe < 1.0: var gr := Vector3(p.x + 3.0, hauteur(p.x + 3.0, p.z + 3.0) - 0.05, p.z + 3.0); veilleur("gravats", gr, gr + Vector3(sin(k), 0, cos(k)), 1.5)

var _usure := FastNoiseLite.new(); var _taillees := {}
func user(src: Mesh, t: Transform3D, fixe := INF, maille := 0.55) -> ArrayMesh:      # la pierre vieillit : faces bosselées, arêtes ébréchées. Même maillage découpé fin, chaque point rentré selon sa place dans le monde
	_usure.seed = 31; _usure.frequency = 1.0; _usure.fractal_octaves = 2
	var pile: Array = []; var a := src.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ix: Variant = a[Mesh.ARRAY_INDEX]; var nb: int = ix.size() if ix else v.size(); var plans: Array[Vector3] = []
	for i in range(0, nb, 3):
		var p0 := v[ix[i]] if ix else v[i]; var p1 := v[ix[i + 1]] if ix else v[i + 1]; var p2 := v[ix[i + 2]] if ix else v[i + 2]; var n := (p2 - p0).cross(p1 - p0)
		if n.length_squared() < 1e-8: continue
		n = n.normalized(); var g := -1
		for k in plans.size(): if plans[k].dot(n) > 0.999: g = k; break
		if g < 0: g = plans.size(); plans.append(n)
		pile.append([p0, p1, p2, g])
	var tri := PackedVector3Array(); var gr := PackedInt32Array(); var l2 := maille * maille
	while not pile.is_empty():
		var q: Array = pile.pop_back(); var A: Vector3 = q[0]; var B: Vector3 = q[1]; var C: Vector3 = q[2]; var ab := A.distance_squared_to(B); var bc := B.distance_squared_to(C); var ca := C.distance_squared_to(A); var mx := maxf(ab, maxf(bc, ca))
		if mx <= l2: tri.append(A); tri.append(B); tri.append(C); gr.append(q[3])
		elif mx == ab: var M := (A + B) * 0.5; pile.append([A, M, C, q[3]]); pile.append([M, B, C, q[3]])
		elif mx == bc: var M := (B + C) * 0.5; pile.append([A, B, M, q[3]]); pile.append([A, M, C, q[3]])
		else: var M := (C + A) * 0.5; pile.append([A, B, M, q[3]]); pile.append([M, B, C, q[3]])
	var faces := {}; var cles: Array[Vector3i] = []; cles.resize(tri.size())
	for i in tri.size():
		var c := Vector3i((tri[i] * 250.0).round()); cles[i] = c; var m: int = faces.get(c, 0); faces[c] = m | (1 << mini(gr[i / 3], 60))
	var place := {}
	for i in tri.size():
		if place.has(cles[i]): continue
		var m: int = faces[cles[i]]; var so := Vector3.ZERO; var vus_: Array[Vector3] = []
		for k in mini(plans.size(), 61): if m & (1 << k): so += plans[k]; vus_.append(plans[k])
		var arete := 0.0
		for k in vus_.size(): for o in range(k + 1, vus_.size()): arete = maxf(arete, 1.0 - vus_[k].dot(vus_[o]))
		var w := t * tri[i]; var b := _usure.get_noise_3dv(w * 0.9) * 0.5 + 0.5; var e := _usure.get_noise_3dv(w * 1.35 + Vector3(40, 7, 3)) * 0.5 + 0.5
		place[cles[i]] = tri[i] if absf(tri[i].y - fixe) < 0.02 else tri[i] - so * (0.075 * b + smoothstep(0.25, 0.9, arete) * (0.03 + 0.42 * pow(e, 3.0)))
	var no := {}
	for i in range(0, tri.size(), 3):
		var p0: Vector3 = place[cles[i]]; var n: Vector3 = ((place[cles[i + 2]] as Vector3) - p0).cross((place[cles[i + 1]] as Vector3) - p0)
		for k in 3: var c := [cles[i + k], gr[i / 3]]; no[c] = (no.get(c, Vector3.ZERO) as Vector3) + n
	var sv := PackedVector3Array(); var sn := PackedVector3Array(); var si := PackedInt32Array(); var num := {}
	for i in tri.size():
		var c := [cles[i], gr[i / 3]]
		if not num.has(c): num[c] = sv.size(); sv.append(place[cles[i]]); sn.append((no[c] as Vector3).normalized())
		si.append(num[c])
	var s := []; s.resize(Mesh.ARRAY_MAX); s[Mesh.ARRAY_VERTEX] = sv; s[Mesh.ARRAY_NORMAL] = sn; s[Mesh.ARRAY_INDEX] = si; var uv := PackedVector2Array(); uv.resize(sv.size()); s[Mesh.ARRAY_TEX_UV] = uv
	var r := ArrayMesh.new(); r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s); return r
func _boite(p: Vector3, t: Vector3, ry := 0.0, fin := false) -> void:
	var m := BoxMesh.new(); m.size = t; var mi := MeshInstance3D.new(); mi.mesh = m; mi.material_override = mats["ruine" if fin else "tour"]; mi.transform = Transform3D(Basis(Vector3.UP, ry), p); add_child(mi); _appui(mi); mi.mesh = user(m, mi.transform)
	var b := BoxShape3D.new(); b.size = t; bloc(b, mi.transform, fin)

func _arche(a: Vector3, b: Vector3, y: float, ep: float, fin := false) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var d := (b - a); d.y = 0; var l := d.length() / 2.0; d = d.normalized(); var c := (a + b) / 2.0; var z := d.cross(Vector3.UP) * ep / 2.0; var ri := l - 1.3; var n := 14
	var pt := func(i: int, bas: bool) -> Vector3:
		var t := PI * i / n; var u := -cos(t) * ri; return Vector3(c.x, y, c.z) + d * u + Vector3.UP * (sin(t) * ri if bas else ri + 1.6)
	for e in [-1.0, 1.0]: _boite(Vector3(c.x, y + (ri + 1.6) / 2.0, c.z) + d * e * (l - 0.65), Vector3(1.3, ri + 1.6, ep), atan2(-d.z, d.x), fin)
	for i in n:
		var i0: Vector3 = pt.call(i, true); var i1: Vector3 = pt.call(i + 1, true); var o0: Vector3 = pt.call(i, false); var o1: Vector3 = pt.call(i + 1, false)
		for q in [[i0 + z, i1 + z, o1 + z, o0 + z], [i1 - z, i0 - z, o0 - z, o1 - z], [i1 + z, i0 + z, i0 - z, i1 - z], [o0 + z, o1 + z, o1 - z, o0 - z]]:
			var no: Vector3 = (q[2] - q[0]).cross(q[1] - q[0]).normalized()
			for k in [0, 2, 1, 0, 3, 2]: st.set_normal(-no); st.set_uv(Vector2.ZERO); st.add_vertex(q[k])
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = mats["ruine" if fin else "tour"]; add_child(mi); bloc(mi.mesh.create_trimesh_shape(), Transform3D.IDENTITY, fin); mi.mesh = user(mi.mesh, Transform3D.IDENTITY, y)

var hauts: Array[ShaderMaterial] = []; var halo_tour: ShaderMaterial      # la pierre et le toit de la grande tour, avec leur brume à elles
func _tour() -> void:                                                 # la grande lanterne, visible de partout
	var pierre: ShaderMaterial = mats["tour"]; var ph: ShaderMaterial = pierre.duplicate(); var sh := Shader.new(); sh.code = pierre.shader.code.replace("specular_disabled;", "specular_disabled, fog_disabled;").replace("#include \"", "#include \"res://shaders/"); ph.shader = sh; ph.set_shader_parameter("detache", 1.3); _eclairer(ph); hauts.append(ph); mats["tour"] = ph      # le temps de la bâtir
	var l: Array = LIEUX[6]; var c := Vector3(l[0], l[4] - 0.4, l[1]); var y := 0.0
	for e in [[10.5, 9.6, 2.0], [8.6, 7.4, 13.0], [8.4, 8.4, 1.1], [6.4, 5.4, 15.0], [7.2, 7.2, 1.0], [4.9, 4.3, 11.0], [7.0, 6.6, 1.2]]:
		_futs(c + Vector3(0, y + e[2] / 2, 0), e[1], e[0], e[2], 8, false, PI / 8 if e[0] != 7.0 else 0.0); y += e[2]      # une face regarde l'escalier
	sommet = c + Vector3(0, y, 0)
	for k in 8:
		var a := k * TAU / 8 + PI / 8
		if k != 5: _futs(sommet + Vector3(cos(a) * 5.4, 4.0, sin(a) * 5.4), 0.42, 0.55, 8.0, 6, true)
		var ca := c + Vector3(cos(a), 0, sin(a)) * 13.0
		if k % 3 != 0: ca.y = hauteur(ca.x, ca.z) - 0.1; veilleur(STATUES[k % 4], ca, ca + (ca - c) * Vector3(1, 0, 1), 1.7)      # ceux-là regardent la vallée
	_futs(sommet + Vector3(0, 8.5, 0), 6.3, 7.1, 1.0)
	_futs(sommet + Vector3(0, 0.6, 0), 1.6, 2.2, 1.2)
	veilleur("marches", c + Vector3(0, 0.25, 13.0), c + Vector3(0, 0, 30.0))
	var pente := ConvexPolygonShape3D.new(); var pp := PackedVector3Array()                # une pente invisible au nez des marches : on monte l'escalier en marchant
	for x in [-2.9, 2.9]: for q in [Vector2(20.75, 0.03), Vector2(13.74, 5.49), Vector2(12.9, 5.49), Vector2(12.9, 0.03)]: pp.append(Vector3(x, q.y, q.x))
	pente.points = pp; bloc(pente, Transform3D(Basis(), c)); phare = Phare.new(); add_child(phare); phare.batir(self, c, sommet)
	for s in [-1, 1]:
		for k in 3: var gq := Vector3(s * 5.6, 0, l[1] + 21.0 + k * 3.6); gq.y = hauteur(gq.x, gq.z) - 0.05; veilleur([["droit", "penche", "ebreche"], ["penche", "sans_tete", "droit"]][maxi(s, 0)][k], gq, Vector3(0, 0, gq.z), 1.15)
	mats["tour"] = pierre; halo_tour = shader("decor_halo"); var qm := QuadMesh.new(); qm.size = Vector2(210, 150); var ha := MeshInstance3D.new(); ha.name = "Halo"; ha.mesh = qm; ha.material_override = halo_tour; ha.cast_shadow = 0; ha.custom_aabb = AABB(Vector3(-150, -90, -150), Vector3(300, 220, 300)); halo_tour.render_priority = -20; add_child(ha); ha.position = c + Vector3(0, 34, 0)
var sommet := Vector3.ZERO; var phare: Phare
var _noir := StandardMaterial3D.new()

func _futs(p: Vector3, haut_r: float, bas_r: float, h: float, cotes := 8, fin := false, tourne := 0.0) -> MeshInstance3D:
	_noir.albedo_color = Color("1c1722"); var cy := CylinderMesh.new(); cy.top_radius = haut_r; cy.bottom_radius = bas_r; cy.height = h; cy.radial_segments = cotes; cy.rings = 1
	var st := SurfaceTool.new(); st.create_from(cy, 0); st.deindex(); var mdt := st.commit(); var arr := mdt.surface_get_arrays(0); var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var no := PackedVector3Array(); no.resize(v.size())
	for i in range(0, v.size(), 3):
		var n := (v[i + 2] - v[i]).cross(v[i + 1] - v[i]).normalized(); no[i] = n; no[i + 1] = n; no[i + 2] = n
	var a2 := []; a2.resize(Mesh.ARRAY_MAX); a2[Mesh.ARRAY_VERTEX] = v; a2[Mesh.ARRAY_NORMAL] = no; a2[Mesh.ARRAY_TEX_UV] = arr[Mesh.ARRAY_TEX_UV]
	var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a2); var mi := MeshInstance3D.new(); mi.mesh = am; mi.material_override = mats["fut" if fin else "tour"]; mi.position = p; mi.rotation.y = tourne; add_child(mi); _appui(mi); if not fin: mi.mesh = user(am, mi.transform, INF, 0.9)
	bloc(cy.create_convex_shape(), Transform3D(Basis(Vector3.UP, tourne), p), fin); return mi

func _horizon() -> void:                                              # trois chaînes en vrai relief : arêtes, ravins, puis la brume mange le pied
	var br := FastNoiseLite.new(); br.seed = 4; br.frequency = 0.9; br.fractal_octaves = 4; var ar := FastNoiseLite.new(); ar.seed = 11; ar.frequency = 1.0; ar.fractal_type = FastNoiseLite.FRACTAL_RIDGED; ar.fractal_octaves = 4; ar.fractal_gain = 0.5
	for k in 3:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var ray: float = [300.0, 430.0, 620.0][k]; var n: int = [300, 360, 420][k]; var nr := 9; var base: float = [40.0, 66.0, 92.0][k]
		for i in n + 1:
			var a := (i % n) * TAU / n; var cx := cos(a); var cz := sin(a); var h: float = base * (0.55 + 0.70 * absf(br.get_noise_2d(cx * 2.4 + k * 9.0, cz * 2.4)) + 0.30 * br.get_noise_2d(cx * 9.0, cz * 9.0 + k) + 0.26 * ar.get_noise_2d(cx * 7.0 + k * 5.0, cz * 7.0))
			for r in nr + 1:                                                 # de la crête (0) au pied (1)
				var s := r / float(nr); var d := ray - base * 1.15 * s; var ra := ar.get_noise_2d(cx * d / base * 1.5 + k * 3.0, cz * d / base * 1.5); var y := h * (1.0 - pow(s, 0.80)) + ra * base * 0.24 * s * (1.0 - s) * 4.0 - 40.0 * s
				st.set_uv(Vector2(h - y, clampf(y / base, 0.0, 1.5))); st.add_vertex(Vector3(cx * d, y, cz * d))
		for i in n:
			for r in nr: var q := i * (nr + 1) + r; for o in [q, q + nr + 1, q + 1, q + 1, q + nr + 1, q + nr + 2]: st.add_index(o)
		st.generate_normals(); var m := shader("mont", {"rang": float(k), "base": base}); monts.append(m); var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = m; mi.cast_shadow = 0; mi.sorting_offset = -850.0 - 20.0 * k; m.render_priority = 101 + k; add_child(mi)
	var cou := Lointains.couronne(self); var mc := MeshInstance3D.new(); mc.name = "Couronne"; mc.mesh = cou[0]; mc.material_override = roc_sol; mc.cast_shadow = 0; add_child(mc)
	for p: Vector3 in cou[1]: arbre("Capuche_%d" % (1 + int(absf(p.x + p.z)) % 5), p, p.x, 1.0 + 0.5 * absf(sin(p.z)))
	for i in Lointains.PICS.size():                                      # puis les pics qu'on reconnaît, chacun à son azimut
		var d: Array = Lointains.PICS[i]; var pres: bool = d[4] == "pile"; var m := shader("mont", {"rang": 0.0 if pres else 1.6, "base": float(d[3]) * 0.62, "haut": float(d[3]), "couches": 1.0 if d[4] in ["pile", "table"] else 0.0}); (piles if pres else pics).append(m); var mi := MeshInstance3D.new(); mi.mesh = Lointains.pic(self, d, i + 3); mi.material_override = m; mi.cast_shadow = 0; mi.sorting_offset = -840.0 if pres else -895.0; m.render_priority = 100 if pres else 103; add_child(mi)
	_mer_nuages()
var roc_sol: ShaderMaterial; var pics: Array[ShaderMaterial] = []; var piles: Array[ShaderMaterial] = []
func _mer_nuages() -> void:                                              # du bord carré de la vallée jusqu'au pied des dernières montagnes
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 240; var nr := 46
	for i in n + 1:
		var a := (i % n) * TAU / n; var cx := cos(a); var cz := sin(a); var r0 := TAILLE * 0.5 / maxf(absf(cx), absf(cz)) - 0.6
		for r in nr + 1: var s := r / float(nr); var d := lerpf(r0, 600.0, s * (0.45 + 0.55 * s)); st.set_uv(Vector2(s, 0)); st.add_vertex(Vector3(cx * d, 12.0 + 12.0 * smoothstep(0.0, 0.10, s), cz * d))
	for i in n:
		for r in nr: var q := i * (nr + 1) + r; for o in [q, q + nr + 1, q + 1, q + 1, q + nr + 1, q + nr + 2]: st.add_index(o)
	mer = shader("mer"); var mi := MeshInstance3D.new(); mi.name = "Mer"; mi.mesh = st.commit(); mi.material_override = mer; mi.cast_shadow = 0; mi.sorting_offset = -800.0; mer.render_priority = 100; mi.extra_cull_margin = 20.0; add_child(mi)

func _ciel() -> void:
	ciel = shader("ciel", {"nuages": _tex("peint_nuages")}); ciel.render_priority = 110; var s := SphereMesh.new(); s.radius = 900.0; s.height = 1800.0; s.radial_segments = 48; s.rings = 24; var mi := MeshInstance3D.new(); mi.name = "Voute"; mi.mesh = s; mi.material_override = ciel; mi.cast_shadow = 0; mi.extra_cull_margin = 9999.0; mi.sorting_offset = -1000.0; add_child(mi)
	env = Environment.new(); env.background_mode = Environment.BG_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.glow_enabled = true; env.glow_intensity = 0.55; env.glow_bloom = 0.03; env.glow_hdr_threshold = 1.0
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_depth_begin = 25.0; env.fog_depth_end = 420.0; env.fog_depth_curve = 0.9; env.fog_height = 9.0; env.fog_height_density = 0.018; env.fog_sun_scatter = 0.25
	Poids.etalonner(env, "vallee")
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	soleil = DirectionalLight3D.new(); soleil.shadow_enabled = true; soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; soleil.directional_shadow_max_distance = 52.0; soleil.directional_shadow_fade_start = 0.75; soleil.shadow_blur = 1.4; soleil.light_angular_distance = 0.0; add_child(soleil)
	regler(0.0)

func _mont(m: ShaderMaterial, pied: Color, crete: Color, clair: Color, s: Vector3) -> void: m.set_shader_parameter("pied", pied); m.set_shader_parameter("crete", crete); m.set_shader_parameter("clair", clair); m.set_shader_parameter("soleil", s)
## heure : 0 = soleil doré, 1 = pleine nuit étoilée
var aube := false                                                       # après la grande lanterne, l'heure redescend de l'autre côté : le soleil se lève à l'est
func regler(t: float) -> void:
	var g := func(cols: Array) -> Color:
		var u := clampf(t, 0, 1) * (cols.size() - 1); var i := mini(int(u), cols.size() - 2); return Color(cols[i]).lerp(Color(cols[i + 1]), u - i)
	var hz: Color = g.call(["d8bf92", "bd9f7c", "7f7872", "3f4d61", "26364a"]); var mi: Color = g.call(["8d938c", "7b7873", "50535c", "27343f", "152230"]); var ze: Color = g.call(["4d5c60", "3f484e", "272e38", "111a24", "080e16"])
	if aube: hz = g.call(["f3d7a4", "e0b48c", "a88a80", "47566c", "26364a"]); mi = g.call(["a9b6b4", "a89e98", "6f7078", "2d3b48", "152230"]); ze = g.call(["5b7d8c", "5c6f7c", "3a4452", "141e2a", "080e16"])
	var ang := deg_to_rad(lerpf(17.0, 4.0, clampf(t / 0.6, 0, 1))); var dir := Vector3(-0.62 * cos(ang), sin(ang), -0.78 * cos(ang)); if aube: dir = Vector3(-dir.x, dir.y, -dir.z)
	var dl := dir
	var nuit := smoothstep(0.6, 0.85, t)
	if t > 0.68: dl = Vector3(0.35, 0.62, -0.72)
	RenderingServer.global_shader_parameter_set("heure", t)
	ciel.set_shader_parameter("horizon", hz); ciel.set_shader_parameter("milieu", mi); ciel.set_shader_parameter("zenith", ze); ciel.set_shader_parameter("lueur", Color("e6a868")); ciel.set_shader_parameter("soleil", dir); ciel.set_shader_parameter("halo", g.call(["e9d3a8", "d8b48c", "a58c80", "6c7f94", "56697e"])); ciel.set_shader_parameter("halo_f", 0.30 + 0.55 * smoothstep(0.1, 0.5, t)); ciel.set_shader_parameter("tour", sommet if sommet != Vector3.ZERO else Vector3(0, 66, -124))
	if eau: eau.set_shader_parameter("horizon", hz); eau.set_shader_parameter("zenith", ze.lerp(mi, 0.4))
	# chaque plan est plus pâle que celui de devant, jamais plus que le ciel derrière lui ; la nuit aussi
	var cl := hz.lerp(Color("d9ccb0"), 0.45 * (1.0 - nuit)); var fo := mi.lerp(ze, 0.55).lerp(Color("515c62"), 0.55 * (1.0 - nuit))
	for k in monts.size(): _mont(monts[k], hz.lerp(mi, 0.46 - k * 0.16), fo.lerp(hz, [0.12, 0.46, 0.66][k] + 0.12 * nuit).darkened([0.24, 0.14, 0.05][k] * (1.0 - nuit)), cl, dl)
	for x in pics:                                                      # le grand mont, à droite de la tour, recule d'un cran le jour : un seul maître dans l'image
		var re := 0.30 * (1.0 - nuit) if x == pics[0] else 0.0; _mont(x, hz.lerp(mi, 0.12), fo.lerp(hz, minf(0.9, 0.62 - 0.18 * nuit + re * 0.6)).lerp(Color("44586e"), 0.30 * nuit).darkened(0.08 * (1.0 - nuit)), cl.lerp(Color("dcc8a4"), 0.4 * (1.0 - nuit)).lerp(hz, re), dl)
	for x in piles: _mont(x, hz.lerp(mi, 0.30), fo.lerp(Color("6e6660"), 0.45 * (1.0 - nuit)).lerp(hz, 0.24).darkened(0.05 * (1.0 - nuit)), cl, dl)
	if mer: for x in ["pied", "soleil", "clair", "crete"]: mer.set_shader_parameter(x, monts[1].get_shader_parameter(x))
	var fs := 1.0 - smoothstep(0.52, 0.66, t); _astre = [Vector4(0, 0, 1, 0.77) if t > 0.68 else Vector4(0.0 if aube else 1.0, 1.0 if aube else 0.0, 0, tan(ang)), Vector4(0.86 * fs + 0.45 * nuit, 0.62 * fs + 0.42 * nuit, fs, 0)]
	for x in eclaires: x.set_shader_parameter("astre", _astre[0]); x.set_shader_parameter("force_l", _astre[1])
	soleil.look_at_from_position(dl * 10.0, Vector3.ZERO); soleil.light_color = Color(g.call(["ffd6a2", "ecb88c", "c8a08a", "8ea8cc", "a2bcdc"])); soleil.light_energy = lerpf(2.45, 1.45, clampf(t / 0.6, 0, 1)) * (1.0 - smoothstep(0.55, 0.68, t)) + 0.80 * nuit
	env.background_color = hz; env.ambient_light_color = g.call(["8c9aa2", "828c94", "68727e", "4a5e76", "42566e"]); env.ambient_light_energy = lerpf(1.10, 1.48, t); vif = 1.0; aggraver(grave)
	env.fog_light_color = g.call(["a19c90", "8f837a", "605f64", "35444f", "20303e"]) if not aube else g.call(["bcbdb4", "b0a297", "7c7a80", "3c4a5c", "20303e"]); env.fog_sun_scatter = lerpf(0.24, 0.20, nuit);      # l'air est mauve et frais ; vers le soleil il devient or
	env.fog_light_energy = lerpf(0.95, 0.8, t) + 0.35 * nuit; env.fog_height = lerpf(9.0, 13.0, nuit); env.fog_height_density = lerpf(0.018, 0.042, smoothstep(0.35, 0.9, t)); env.fog_density = 0.72 if not aube else lerpf(0.44, 0.72, smoothstep(0.2, 0.8, t))
	var br := env.fog_light_color.srgb_to_linear() * env.fog_light_energy; for x in hauts: x.set_shader_parameter("brume", Vector4(br.r, br.g, br.b, lerpf(0.62, 0.50, nuit)))
	var jr := 1.0 - smoothstep(0.05, 0.40, t); if halo_tour: halo_tour.set_shader_parameter("halo", hz.lerp(Color("ffe2b4"), 0.30 + 0.35 * jr) * (1.0 + 0.10 * jr)); halo_tour.set_shader_parameter("force", lerpf(0.50, 0.84, jr) * (1.0 - 0.75 * nuit))
