class_name Greve extends Node3D
# La Grève noire : la mer s'est retirée et n'est pas revenue. Vase, eau de deux doigts, épaves géantes, orage et une trouée basse.
# batir() construit tout ; ambiance() donne l'Environment ; onde(), vague(), humeur() servent au combat.
# heros_p / boss_p : positions GLOBALES, à tenir à jour par le jeu pour les reflets sombres sous les combattants.
# Le nœud peut être posé n'importe où (sans rotation) : onde(), vague(), heros_p et boss_p parlent en coordonnées monde.

const RAYON := 22.0

var soleil: DirectionalLight3D
var heros_p := Vector3(0, 0, 999): set = _poser_heros
var boss_p := Vector3(0, 0, 999): set = _poser_boss

var _temps := 0.0
var _humeur := 0.0
var _env: Environment
var _mats: Array[ShaderMaterial] = []
var _sol: ShaderMaterial
var _bois: ShaderMaterial
var _bois_pieu: ShaderMaterial
var _pluie: MultiMeshInstance3D
var _ondes := PackedVector4Array()
var _onde_i := 0
var _bruit: Texture2D
var _gerbes: Array = []                       # [noeud, nappe, jets, instant]
var _gerbe_i := 0
var _marques := PackedVector4Array()
var _marques_dir := PackedVector2Array()
var _marque_i := 0

func _init() -> void:
	_ondes.resize(8)
	_marques.resize(4)
	_marques_dir.resize(4)

func _mat(nom: String) -> ShaderMaterial:
	if _bruit == null: _bruit = load("res://textures/greve_bruit.png")
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/greve_%s.gdshader" % nom)
	m.set_shader_parameter("bruit", _bruit)
	m.set_shader_parameter("humeur", _humeur)
	_mats.append(m)
	return m

func ambiance() -> Environment:
	if _env: return _env
	var sky := Sky.new()
	sky.sky_material = _mat("ciel")
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.42, 0.55, 0.50)
	_env.ambient_light_energy = 0.55
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 1.12
	_env.tonemap_white = 4.0
	_env.glow_enabled = true
	_env.glow_intensity = 0.55
	_env.glow_bloom = 0.0
	_env.glow_hdr_threshold = 1.0
	_env.fog_enabled = true                       # pour les personnages ; nos matières écrivent leur propre brume
	_env.fog_light_color = Color(0.27, 0.32, 0.29)
	_env.fog_density = 0.004
	_env.fog_sky_affect = 0.0
	return Poids.etalonner(_env, "greve")

func batir() -> void:
	ambiance()
	_collision()
	_lumiere()
	_batir_sol()
	_bois = _mat("bois")
	_bois_pieu = _mat("bois")
	_bois_pieu.set_shader_parameter("grain", 1.6)
	_batir_epaves()
	_batir_pieux()
	_batir_coquilles()
	_batir_pluie()
	_batir_gerbes()
	humeur(_humeur)

# ---------------------------------------------------------------- socle
func _collision() -> void:
	var c := StaticBody3D.new()
	c.collision_layer = 1
	var f := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(300, 1, 300)
	f.shape = b
	f.position.y = -0.5
	c.add_child(f)
	add_child(c)

func _lumiere() -> void:
	soleil = DirectionalLight3D.new()
	soleil.rotation_degrees = Vector3(-13, 180, 0)             # vient de -z : contre-jour
	soleil.light_color = Color(0.93, 0.95, 0.76)
	soleil.light_energy = 1.7
	soleil.light_angular_distance = 1.5
	soleil.shadow_enabled = true
	soleil.shadow_blur = 1.6
	soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL      # une seule découpe : moitié moins de triangles d'ombre
	soleil.directional_shadow_max_distance = 45.0
	soleil.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	add_child(soleil)

func _batir_sol() -> void:
	_sol = _mat("sol")
	_sol.set_shader_parameter("sol", load("res://textures/greve_sol.png"))
	_sol.set_shader_parameter("traces", load("res://textures/greve_traces.png"))
	_sol.set_shader_parameter("rides", load("res://textures/greve_rides.png"))
	_sol.set_shader_parameter("rayon", RAYON)
	_sol.set_shader_parameter("ondes", _ondes)
	# disque en anneaux : fin près du combat, de plus en plus lâche jusqu'à l'horizon
	var rayons: Array[float] = [0.0]
	var r := 0.0
	while r < 800.0:
		r += 0.30 if r < 27.0 else maxf(0.30, (r - 27.0) * 0.095 + 0.30)
		rayons.append(r)
	var n := 160
	var v := PackedVector3Array()
	var idx := PackedInt32Array()
	for i in rayons.size():
		for k in n:
			var a := TAU * (k + 0.5 * (i % 2)) / n
			v.append(Vector3(sin(a) * rayons[i], 0, cos(a) * rayons[i]))
	for i in rayons.size() - 1:
		for k in n:
			var a0 := i * n + k
			var a1 := i * n + (k + 1) % n
			var b0 := a0 + n
			var b1 := a1 + n
			if i > 0: idx.append_array([a0, a1, b0])
			idx.append_array([a1, b1, b0])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_INDEX] = idx
	var me := ArrayMesh.new()
	me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.mesh = me
	mi.material_override = _sol
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

# ---------------------------------------------------------------- épaves
func _maillage(nom: String) -> Mesh:
	var s: Node = load("res://modeles/greve/%s.glb" % nom).instantiate()
	var me: Mesh = (s.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	s.free()
	return me

# angle en degrés depuis la trouée (-z), positif vers +x
func _ou(angle: float, r: float, y := 0.0) -> Vector3:
	var a := deg_to_rad(angle)
	return Vector3(sin(a) * r, y, -cos(a) * r)

func _epave(me: Mesh, angle: float, r: float, tourne: float, e: float, y := 0.0, penche := 0.0, ombre := false, matiere: Material = null) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = me
	mi.material_override = matiere if matiere else _bois
	var base := Basis(Vector3.UP, deg_to_rad(-angle + tourne)) * Basis(Vector3.BACK, deg_to_rad(penche))
	mi.transform = Transform3D(base.scaled(Vector3.ONE * e), _ou(angle, r, y))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

func _batir_epaves() -> void:
	var coque := _maillage("coque")
	var quille := _maillage("quille")
	var etrave := _maillage("etrave")
	var cotes := _maillage("cotes")
	var ancre := _maillage("ancre")
	# le repère : le bac du passage, couché, rompu en deux, sa roue de halage et son mât
	_bac()
	_epave(cotes, 34, 47, -58, 1.38, -0.3)
	_epave(ancre, -15, 33, 25, 1.0, -0.2, 0.0, true)
	_epave(ancre, 112, 33, -70, 1.25, -0.8, -22.0)
	# sur les côtés et dans le dos : il y a toujours quelque chose à l'horizon
	_epave(etrave, 76, 50, 20, 1.15, -0.6, -6.0)
	_epave(cotes, -98, 47, 80, 1.0, -0.3)
	_epave(quille, 152, 58, -14, 1.35, -0.7, 4.0)
	_epave(etrave, -142, 50, 190, 0.9, -1.0, 9.0)
	# face à la trouée on a les silhouettes ; dos à elle, un second plan plus noir sur la lisière claire
	var sombre := _mat("bois")
	sombre.set_shader_parameter("brume_k", 0.45)
	sombre.set_shader_parameter("noir", 0.92)
	_epave(cotes, 183, 42, 14, 1.45, -0.3, 0.0, false, sombre)
	_epave(etrave, 208, 40, 205, 1.0, -0.8, -8.0, false, sombre)
	_epave(etrave, 155, 41, 150, 0.85, -1.2, 11.0, false, sombre)
	_epave(ancre, 169, 31, 35, 1.2, -0.5, 9.0, false, sombre)
	# le lointain, en couches de brume ; les coques éclairées de face y resteraient trop vertes
	var loin := _mat("bois")
	loin.set_shader_parameter("brume_k", 1.35)
	loin.set_shader_parameter("noir", 0.60)
	_epave(etrave, 9, 118, 160, 1.9, -3.0, 4.0)
	_epave(cotes, 16, 190, 75, 1.8, -1.5)
	_epave(coque, 52, 105, -25, 1.25, -4.6, -13.0, false, loin)          # la poupe avalée
	_epave(etrave, -62, 100, 15, 1.5, -2.0, 12.0)
	_epave(coque, -102, 118, 145, 1.5, -5.5, 7.0, false, loin)           # vue par l'autre bord, à demi noyée
	_epave(cotes, 118, 110, 20, 1.6, -0.8)

func _bac() -> void:
	var mat := _mat("bois")
	mat.set_shader_parameter("brume_k", 0.80)
	mat.set_shader_parameter("noir", 0.25)
	var base := Transform3D(Basis(Vector3.UP, deg_to_rad(40.0)).scaled(Vector3.ONE * 0.92), _ou(-35, 66, -0.4))
	for nom in ["bac", "bac_agres"]:
		var mi := MeshInstance3D.new()
		mi.mesh = _maillage(nom)
		mi.material_override = mat
		mi.transform = base
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
	# le gréement rompu et les chaînes du tablier
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tete := Vector3(-17.8, 21.6, -1.6)
	for l in [[tete, Vector3(-29.0, 7.4, 3.6), 1.4], [tete, Vector3(-1.4, 10.6, 5.0), 3.2], [Vector3(-21.6, 15.4, -1.4), Vector3(-22.9, 12.0, 4.6), 1.6],
			[Vector3(-11.6, 20.0, -1.4), Vector3(13.5, 9.6, -1.0), 5.5], [Vector3(-23.2, 13.2, -2.6), Vector3(-29.2, 7.2, -1.6), 0.4], [Vector3(-22.8, 12.1, 4.6), Vector3(-29.2, 7.2, 3.8), 0.4],
			[Vector3(-14.0, 17.6, -0.4), Vector3(-14.6, 8.0, 1.2), -0.3], [Vector3(-20.0, 16.1, -1.4), Vector3(-19.2, 9.0, -0.8), -0.2], [Vector3(13.5, 9.6, -1.0), Vector3(19.5, 0.0, 3.0), 1.2]]:
		var pts: Array = []
		for i in 7:
			var u := i / 6.0
			pts.append(base * (l[0].lerp(l[1], u) + Vector3(0, -4.0 * u * (1.0 - u) * l[2], 0)))
		_tube(st, pts, 0.11)
	st.generate_normals()
	var c := MeshInstance3D.new()
	c.mesh = st.commit()
	c.material_override = mat
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(c)

# ---------------------------------------------------------------- pieux, cordages, filets
func _batir_pieux() -> void:
	var alea := RandomNumberGenerator.new()
	alea.seed = 71
	var t: Array[Transform3D] = []
	var tetes := {}
	var plante := func(cle: String, pos: Vector3, e: float, lacet: float, pench: Vector2) -> void:
		var b := Basis.from_euler(Vector3(pench.x, lacet, pench.y)).scaled(Vector3.ONE * e)
		var tr := Transform3D(b, pos)
		t.append(tr)
		if cle != "": tetes[cle] = tr
	# deux files d'amarrage qui mènent vers la lumière
	for cote in [-1, 1]:
		for i in 11:
			var z := -29.0 - i * 6.5 - alea.randf() * 2.0
			var x: float = cote * (9.0 + i * 0.35) + alea.randf_range(-0.8, 0.8)
			if i == 6 and cote == 1: continue
			plante.call("f%d_%d" % [cote, i], Vector3(x, -0.3 - alea.randf() * 0.9, z), alea.randf_range(0.75, 1.2), alea.randf() * TAU,
				Vector2(alea.randf_range(-0.17, 0.17), alea.randf_range(-0.2, 0.2)))
	# grappes au bord de la grève
	for g in [[-58, 29.0, 4], [56, 28.5, 5], [97, 27.5, 3], [-84, 28.0, 4], [131, 29.0, 6], [-126, 28.5, 5], [172, 31.0, 4], [-27, 37.0, 3], [21, 30.0, 2]]:
		for i in int(g[2]):
			var a: float = g[0] + i * 3.6 + alea.randf_range(-1.0, 1.0)
			var rr: float = g[1] + alea.randf_range(0.0, 3.5)
			plante.call("g%d_%d" % [g[0], i], _ou(a, rr, -0.2 - alea.randf() * 1.0), alea.randf_range(0.7, 1.25), alea.randf() * TAU,
				Vector2(alea.randf_range(-0.28, 0.28), alea.randf_range(-0.28, 0.28)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _maillage("pieu")
	mm.instance_count = t.size()
	for i in t.size(): mm.set_instance_transform(i, t[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _bois_pieu
	add_child(mi)

	# cordages entre les têtes, filets sous certains
	var cordes := SurfaceTool.new()
	cordes.begin(Mesh.PRIMITIVE_TRIANGLES)
	var filets := SurfaceTool.new()
	filets.begin(Mesh.PRIMITIVE_TRIANGLES)
	var liens := [["f-1_0", "f-1_1", 3.0], ["f-1_1", "f-1_2", 0.0], ["f-1_3", "f-1_4", 2.6], ["f1_0", "f1_1", 0.0], ["f1_1", "f1_2", 3.2], ["f1_4", "f1_5", 0.0],
		["f-1_6", "f-1_7", 0.0], ["g-58_0", "g-58_1", 2.8], ["g-58_1", "g-58_2", 2.2], ["g56_1", "g56_2", 3.0], ["g56_3", "g56_4", 0.0], ["g131_0", "g131_1", 3.0],
		["g131_2", "g131_3", 2.4], ["g-126_1", "g-126_2", 2.9], ["g-84_0", "g-84_1", 0.0], ["g97_0", "g97_1", 2.5], ["g172_1", "g172_2", 0.0]]
	for l in liens:
		if not (tetes.has(l[0]) and tetes.has(l[1])): continue
		var a: Vector3 = tetes[l[0]] * Vector3(0, 3.55, 0)
		var b: Vector3 = tetes[l[1]] * Vector3(0, 3.45, 0)
		var creux: float = a.distance_to(b) * 0.14
		var pts: Array[Vector3] = []
		for i in 13:
			var u := i / 12.0
			pts.append(a.lerp(b, u) + Vector3(0, -4.0 * u * (1.0 - u) * creux, 0))
		_tube(cordes, pts, 0.055)
		var chute: float = l[2]
		if chute > 0.0:
			var lon := a.distance_to(b)
			for i in 12:
				for j in 5:
					var coins := [Vector2(i, j), Vector2(i + 1, j), Vector2(i + 1, j + 1), Vector2(i, j), Vector2(i + 1, j + 1), Vector2(i, j + 1)]
					for c in coins:
						var u: float = c.x / 12.0
						var vv: float = c.y / 5.0
						var h: float = chute * (0.55 + 0.45 * sin(u * PI) + 0.14 * sin(u * 17.0 + lon))
						var p: Vector3 = pts[int(c.x)] + Vector3(0, -vv * h, 0)
						p.y = maxf(p.y, 0.02)
						filets.set_uv(Vector2(u, vv))
						filets.set_uv2(Vector2(u * lon, vv * h))
						filets.add_vertex(p)
		else:
			# un bout de corde rompue qui pend
			var m := pts[4]
			_tube(cordes, [m, m + Vector3(0.1, -0.8, 0.05), m + Vector3(0.05, -1.7, 0.0)], 0.04)
	cordes.generate_normals()
	var c := MeshInstance3D.new()
	c.mesh = cordes.commit()
	c.material_override = _bois_pieu
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(c)
	var f := MeshInstance3D.new()
	f.mesh = filets.commit()
	f.material_override = _mat("filet")
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(f)

func _tube(st: SurfaceTool, pts: Array, r: float) -> void:
	var anneau := func(i: int, k: int) -> Vector3:
		var d: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var c := d.cross(Vector3.RIGHT if absf(d.x) < 0.9 else Vector3.FORWARD).normalized()
		return pts[i] + c.rotated(d, TAU * k / 5.0) * r
	for i in pts.size() - 1:
		for k in 5:
			for q in [[i, k], [i + 1, k], [i + 1, k + 1], [i, k], [i + 1, k + 1], [i, k + 1]]:
				st.set_color(Color(0.5, 0.8, 0, 1))
				st.add_vertex(anneau.call(q[0], q[1]))

# ---------------------------------------------------------------- coquilles et éclats posés dans la zone (2 cm au plus)
func _batir_coquilles() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 8
	var bord := func(k: int) -> Vector3:
		var a := -1.9 + 3.8 * k / n
		var r := 1.0 + 0.07 * (k % 2)
		return Vector3(sin(a) * r, 0.05 * (k % 2), cos(a) * r - 0.35)
	var dos := func(k: int) -> Vector3:
		var p: Vector3 = bord.call(k)
		return Vector3(p.x * 0.55, 0.24 + 0.09 * (k % 2), p.z * 0.55 - 0.15)
	var umbo := Vector3(0, 0.12, -0.55)
	for k in n:
		for tri in [[umbo, dos.call(k), dos.call(k + 1)], [dos.call(k), bord.call(k), bord.call(k + 1)], [dos.call(k), bord.call(k + 1), dos.call(k + 1)]]:
			for i in [0, 2, 1]:
				st.add_vertex(tri[i])
	st.generate_normals()
	var me := st.commit()
	var mat := StandardMaterial3D.new()
	mat.roughness = 0.32
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var alea := RandomNumberGenerator.new()
	alea.seed = 9
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = me
	mm.instance_count = 260
	var centre := Vector2.ZERO
	for i in 260:
		if i % 13 == 0: centre = Vector2.from_angle(alea.randf() * TAU) * sqrt(alea.randf()) * 24.0
		var p := centre + Vector2.from_angle(alea.randf() * TAU) * alea.randf() * alea.randf() * 2.2
		var e := 0.018 + 0.055 * pow(alea.randf(), 3.0)
		var b := Basis.from_euler(Vector3(alea.randf_range(-0.2, 0.2), alea.randf() * TAU, alea.randf_range(-0.2, 0.2))).scaled(Vector3(e, e * 0.8, e * alea.randf_range(0.6, 1.1)))
		mm.set_instance_transform(i, Transform3D(b, Vector3(p.x, -0.006, p.y)))
		var v := alea.randf_range(0.10, 0.34)
		mm.set_instance_color(i, Color(v, v * 1.02, v * 0.88))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 60.0
	add_child(mi)

func _batir_pluie() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.012, 0.55)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = 2600
	var alea := RandomNumberGenerator.new()
	alea.seed = 3
	for i in mm.instance_count:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(alea.randf(), alea.randf(), alea.randf(), 0))
	_pluie = MultiMeshInstance3D.new()
	_pluie.multimesh = mm
	_pluie.material_override = _mat("pluie")
	_pluie.custom_aabb = AABB(Vector3(-500, -50, -500), Vector3(1000, 120, 1000))
	_pluie.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_pluie)

# ---------------------------------------------------------------- gerbes : quatre prêtes d'avance, rien n'est créé en combat
func _batir_gerbes() -> void:
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var idx := PackedInt32Array()
	for c in 2:
		var base := v.size()
		for j in 9:
			for i in 73:
				v.append(Vector3.ZERO)
				uv.append(Vector2(i / 72.0, j / 8.0))
				uv2.append(Vector2(c, 0))
		for j in 8:
			for i in 72:
				var a := base + j * 73 + i
				idx.append_array([a, a + 1, a + 73, a + 1, a + 74, a + 73])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_INDEX] = idx
	var nappe := ArrayMesh.new()
	nappe.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var q := QuadMesh.new()
	var alea := RandomNumberGenerator.new()
	alea.seed = 17
	for k in 4:
		var n := Node3D.new()
		var a := MeshInstance3D.new()
		a.mesh = nappe
		a.material_override = _mat("gerbe")
		a.material_override.set_shader_parameter("graine", k * 0.231)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = q
		mm.instance_count = 60
		for i in 60:
			mm.set_instance_transform(i, Transform3D.IDENTITY)
			var sorte := 0.0 if i < 42 else (1.0 if i < 51 else 2.0)
			mm.set_instance_custom_data(i, Color(alea.randf() if sorte < 2.0 else (i - 51 + alea.randf() * 0.6) / 9.0, alea.randf(), alea.randf(), sorte))
		var b := MultiMeshInstance3D.new()
		b.multimesh = mm
		b.material_override = _mat("jet")
		for g in [a, b]:
			g.custom_aabb = AABB(Vector3(-14, -1, -14), Vector3(28, 10, 28))
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.add_child(g)
		n.visible = false
		add_child(n)
		_gerbes.append([n, a.material_override, b.material_override, -100.0])

# la gerbe d'un coup de géant. p, dir en monde ; force de 0,6 à 1,8. dir vers le haut : couronne ; à plat : jet couché.
func eclabousser(p: Vector3, dir: Vector3, force: float) -> void:
	if _gerbes.is_empty(): return
	var q := p - _origine()
	var f := clampf(force, 0.6, 1.8)
	var plat := Vector2(dir.x, dir.z)
	var sens := plat.normalized() if plat.length() > absf(dir.y) else Vector2.ZERO
	var g: Array = _gerbes[_gerbe_i]
	_gerbe_i = (_gerbe_i + 1) % 4
	g[0].position = Vector3(q.x, 0.0, q.z)
	g[0].reset_physics_interpolation()
	g[0].visible = true
	g[3] = _temps
	for m in [g[1], g[2]]:
		m.set_shader_parameter("t0", _temps)
		m.set_shader_parameter("force", f)
		m.set_shader_parameter("sens", sens)
	_marques[_marque_i] = Vector4(q.x, q.z, _temps, f)
	_marques_dir[_marque_i] = sens
	_marque_i = (_marque_i + 1) % 4
	if _sol:
		_sol.set_shader_parameter("marques", _marques)
		_sol.set_shader_parameter("marques_dir", _marques_dir)
		_sol.set_shader_parameter("fin_marques", _temps + 8.0)
	onde(p, f)

# ---------------------------------------------------------------- vie
func _process(delta: float) -> void:
	_temps += delta
	var o := global_position
	for g in _gerbes:
		if g[0].visible and _temps - g[3] > 1.3: g[0].visible = false
	for m in _mats:
		m.set_shader_parameter("temps", _temps)
		m.set_shader_parameter("origine", o)
	if _sol:
		_sol.set_shader_parameter("heros_p", heros_p - o)
		_sol.set_shader_parameter("boss_p", boss_p - o)

func _poser_heros(v: Vector3) -> void:
	heros_p = v
	if _sol: _sol.set_shader_parameter("heros_p", v - _origine())

func _poser_boss(v: Vector3) -> void:
	boss_p = v
	if _sol: _sol.set_shader_parameter("boss_p", v - _origine())

func _origine() -> Vector3:
	return global_position if is_inside_tree() else position

func onde(p: Vector3, force: float) -> void:
	var q := p - _origine()
	_ondes[_onde_i] = Vector4(q.x, q.z, _temps, force)
	_onde_i = (_onde_i + 1) % 8
	if _sol:
		_sol.set_shader_parameter("ondes", _ondes)
		_sol.set_shader_parameter("fin_ondes", _temps + 2.4)

func humeur(u: float) -> void:
	_humeur = clampf(u, 0.0, 1.0)
	for m in _mats:
		m.set_shader_parameter("humeur", _humeur)
	if soleil:
		soleil.light_energy = lerpf(1.7, 1.15, _humeur)
		soleil.light_color = Color(0.93, 0.95, 0.76).lerp(Color(0.70, 0.84, 0.82), _humeur)
	if _env:
		_env.ambient_light_energy = lerpf(0.55, 0.60, _humeur)
		_env.fog_light_color = Color(0.27, 0.32, 0.29).lerp(Color(0.21, 0.27, 0.28), _humeur)
		_env.fog_density = lerpf(0.004, 0.008, _humeur)
	if _pluie: _pluie.visible = _humeur > 0.02

func vague(a: Vector3, dir: Vector3, longueur: float) -> Node3D:
	var v := Vague.new()
	var d := Vector3(dir.x, 0, dir.z).normalized()
	if d.length_squared() < 0.5: d = Vector3.FORWARD
	v.greve = self
	v.longueur = longueur
	v.mat = _mat("vague")
	v.mat.set_shader_parameter("temps", _temps)
	var q := a - _origine()
	v.transform = Transform3D(Basis.looking_at(d, Vector3.UP), Vector3(q.x, 0, q.z))
	v.depart = v.position
	v.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF      # déplacée à chaque image
	v.dir = d
	add_child(v)
	return v

# La vague droite : file à 11 m/s, soulève son bourrelet, puis retombe et disparaît.
# global_position suit la crête ; « active » passe à faux quand elle retombe (elle ne touche plus).
class Vague extends Node3D:
	const VITESSE := 11.0
	var greve: Greve
	var mat: ShaderMaterial
	var _sol: ShaderMaterial
	var longueur := 12.0
	var depart := Vector3.ZERO
	var dir := Vector3.FORWARD
	var age := 0.0
	var active := true
	var _trace := 0.0
	var _gerbes: Array[CPUParticles3D] = []
	static var _maille: ArrayMesh

	func _ready() -> void:
		var mi := MeshInstance3D.new()
		mi.mesh = _bande()
		mi.material_override = mat
		mi.custom_aabb = AABB(Vector3(-3.0, -0.5, -2.0), Vector3(6.0, 2.5, 7.0))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		# le reflet devant, le sillage trempé derrière
		_sol = greve._mat("sillage")
		var nappe := MeshInstance3D.new()
		var plan := PlaneMesh.new()
		plan.size = Vector2(6.0, 10.0)
		plan.subdivide_depth = 8
		plan.center_offset = Vector3(0, 0, 2.0)
		nappe.mesh = plan
		nappe.material_override = _sol
		nappe.position.y = 0.04
		nappe.custom_aabb = AABB(Vector3(-3.0, -0.2, -3.0), Vector3(6.0, 0.4, 10.0))
		nappe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(nappe)
		var fondu := Gradient.new()
		fondu.set_color(0, Color(1, 1, 1, 1))
		fondu.set_color(1, Color(1, 1, 1, 0))
		fondu.add_point(0.55, Color(1, 1, 1, 0.75))
		for k in 2:                                   # gouttes fines arrachées à la crête, puis voile de brume
			var g := CPUParticles3D.new()
			var goutte := ShaderMaterial.new()
			goutte.shader = load("res://shaders/greve_embrun.gdshader")
			goutte.set_shader_parameter("etire", 5.0 if k == 0 else 0.6)
			goutte.set_shader_parameter("bruit", load("res://textures/greve_bruit.png"))
			var q := QuadMesh.new()
			q.size = Vector2.ONE * (0.026 if k == 0 else 0.9)
			g.mesh = q
			g.material_override = goutte
			g.amount = 300 if k == 0 else 34
			g.lifetime = 0.50 if k == 0 else 0.65
			g.local_coords = false
			g.particle_flag_align_y = true
			g.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			g.emission_box_extents = Vector3(1.55, 0.06, 0.15)
			g.position = Vector3(0, 0.90 if k == 0 else 0.68, -0.35 if k == 0 else 0.35)
			g.direction = Vector3(0, 0.75, 0.65 if k == 0 else 1.0)          # le vent de la course les rejette en arrière
			g.spread = 35.0
			g.initial_velocity_min = 1.0 if k == 0 else 0.3
			g.initial_velocity_max = 4.2 if k == 0 else 1.2
			g.gravity = Vector3(0, -8.0 if k == 0 else -0.6, 0)
			g.scale_amount_min = 0.5
			g.scale_amount_max = 1.4 if k == 0 else 1.1
			g.color = Color(1, 1, 1, 0.65 if k == 0 else 0.18)
			g.color_ramp = fondu
			add_child(g)
			_gerbes.append(g)
		greve.onde(global_position, 0.7)

	static func _bande() -> ArrayMesh:
		if _maille: return _maille
		var nx := 60
		var nz := 66
		var v := PackedVector3Array()
		var idx := PackedInt32Array()
		for j in nz + 1:
			for i in nx + 1:
				v.append(Vector3(-2.5 + 5.0 * i / nx, 0, 11.0 * j / nz))   # z : position sur le profil
		for j in nz:
			for i in nx:
				var a := j * (nx + 1) + i
				idx.append_array([a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1])
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_INDEX] = idx
		_maille = ArrayMesh.new()
		_maille.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		return _maille

	func _process(delta: float) -> void:
		age += delta
		var fin := longueur / VITESSE
		var parcouru := minf(age * VITESSE, longueur + (age - fin) * VITESSE * 0.25 if age > fin else longueur)
		position = depart + dir * parcouru
		var leve := smoothstep(0.0, 0.14, age) * (1.0 - smoothstep(fin, fin + 0.45, age))
		mat.set_shader_parameter("leve", leve)
		mat.set_shader_parameter("temps", age)
		_sol.set_shader_parameter("leve", leve)
		_sol.set_shader_parameter("temps", age)
		if age < fin:
			_trace -= delta
			if _trace <= 0.0:
				_trace = 0.17
				greve.onde(global_position, 0.3)
		elif active:
			active = false
			greve.onde(global_position, 0.9)
			for g in _gerbes: g.emitting = false
		if age > fin + 0.8:
			greve._mats.erase(mat)
			greve._mats.erase(_sol)
			queue_free()
