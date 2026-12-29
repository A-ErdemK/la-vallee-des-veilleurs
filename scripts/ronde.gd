class_name Ronde
extends Node3D
# La Ronde : la place d'armes au pied des remparts, nuit bleue. Huit grands candélabres sur la trace de ronde.
# Positions reçues et rendues en coordonnées monde, sauf chandelle(i) : position locale au nœud (qu'on pose sans rotation).
# Chandelle i à l'angle a = 22,5° + i * 45° : (sin a, 0, cos a) * 13 ; a = 0 vers +z (l'entrée).

const RAYON := 21.0
const NB_CHANDELLES := 8
const TRACE := 13.0

var soleil: DirectionalLight3D
var heros_p := Vector3(0, 0, 999)
var boss_p := Vector3(0, 0, 999)

var _bruit: Texture2D
var _mats: Array[ShaderMaterial] = []
var _temps := 0.0
var _humeur := 0.0
var _env: Environment
var _ciel: ShaderMaterial
var _ciel_t := 0.0
var _sol: ShaderMaterial
var _contre: DirectionalLight3D
var _ondes := PackedVector4Array()
var _onde_i := 0
var _foyers := PackedVector4Array()
var _force := PackedFloat32Array()
var _vu := PackedFloat32Array()
var _chand: Array = []                 # par chandelle : fer, flamme, halo, fumee, etin, lampe
var _gerbes: Array[MultiMeshInstance3D] = []
var _gerbe_i := 0
var _trame: Array[ShaderMaterial] = []
var _alea := RandomNumberGenerator.new()

func _origine() -> Vector3: return global_position if is_inside_tree() else position

func _mat(nom: String) -> ShaderMaterial:
	if _bruit == null: _bruit = load("res://modeles/ronde/ronde_bruit.png")
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/ronde_%s.gdshader" % nom)
	m.set_shader_parameter("bruit", _bruit)
	m.set_shader_parameter("humeur", _humeur)
	m.set_shader_parameter("temps", _temps)
	m.set_shader_parameter("origine", _origine())
	_mats.append(m)
	return m

func ambiance() -> Environment:
	if _env: return _env
	var sky := Sky.new()
	_ciel = _mat("ciel")
	_mats.erase(_ciel)
	sky.sky_material = _ciel
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.44, 0.50, 0.62)
	_env.ambient_light_energy = 0.55
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 1.12
	_env.tonemap_white = 4.0
	_env.fog_enabled = true                # pour les personnages ; les matières de l'arène écrivent leur propre brume
	_env.fog_mode = Environment.FOG_MODE_DEPTH
	_env.fog_depth_begin = 20.0
	_env.fog_depth_end = 170.0
	_env.fog_density = 0.8
	_env.fog_light_color = Color(0.21, 0.25, 0.34)
	_env.fog_sky_affect = 0.0
	return Poids.etalonner(_env, "ronde")

# 0 : clair de lune ; 1 : la lune se voile, il reste le rouge des chandelles et la nappe bleue
func humeur(x: float) -> void:
	_humeur = clampf(x, 0.0, 1.0)
	for m in _mats: m.set_shader_parameter("humeur", _humeur)
	if _ciel: _ciel.set_shader_parameter("humeur", _humeur)
	if soleil:
		soleil.light_energy = lerpf(0.75, 0.30, _humeur)
		soleil.light_color = Color(0.76, 0.84, 1.0).lerp(Color(0.55, 0.64, 0.90), _humeur)
		_contre.light_energy = lerpf(0.55, 0.42, _humeur)
	if _env:
		_env.fog_light_color = Color(0.21, 0.25, 0.34).lerp(Color(0.10, 0.12, 0.17), _humeur)
		_env.ambient_light_energy = lerpf(0.55, 0.34, _humeur)

# ---------------------------------------------------------------- les chandelles
func chandelle(i: int) -> Vector3:
	var a := TAU * (posmod(i, NB_CHANDELLES) + 0.5) / NB_CHANDELLES
	return Vector3(sin(a) * TRACE, 0, cos(a) * TRACE)

# 0 éteinte (filet de fumée), 1 flamme, 2 embrasement. Peut être appelée à chaque image.
func braise(i: int, force: float) -> void:
	_force[posmod(i, NB_CHANDELLES)] = clampf(force, 0.0, 2.0)

func souffler(i: int) -> void:
	i = posmod(i, NB_CHANDELLES)
	_force[i] = 0.0
	_gerbe(chandelle(i) + Vector3(0, 3.05, 0), Vector2.ZERO, 1.0, 1.0)

func _appliquer() -> void:
	var change := false
	for i in _chand.size():
		var f := _force[i]
		if f == _vu[i]: continue
		_vu[i] = f
		change = true
		var c: Dictionary = _chand[i]
		for k in ["fer", "flamme", "halo", "fumee", "etin"]:
			if k == "fer": (c.flaque.material_override as ShaderMaterial).set_shader_parameter("chaud", f)
			(c[k].material_override as ShaderMaterial).set_shader_parameter("chaud" if k == "fer" else "force", f if k != "fer" else minf(f, 1.0) + maxf(f - 1.0, 0.0) * 3.0)
		c.flamme.visible = f > 0.01
		c.halo.visible = f > 0.01
		c.fumee.visible = f < 0.5
		c.etin.visible = f > 1.01
		c.lampe.visible = f > 0.01
		c.lampe.light_energy = minf(f, 1.0) * 1.9 + maxf(f - 1.0, 0.0) * 5.0
		c.lampe.omni_range = 7.5 + maxf(f - 1.0, 0.0) * 6.0
		var p := chandelle(i)
		_foyers[i] = Vector4(p.x, p.z, f, 0)
	if change and _sol: _sol.set_shader_parameter("foyers", _foyers)

# ---------------------------------------------------------------- les appels du combat
func onde(p: Vector3, force: float) -> void:
	var q := p - _origine()
	_ondes[_onde_i] = Vector4(q.x, q.z, _temps, force)
	_onde_i = (_onde_i + 1) % 4
	if _sol: _sol.set_shader_parameter("ondes", _ondes)

func vague(_o: Vector3, _d: Vector3, _longueur: float) -> Node3D:       # neutre : pas d'eau ici
	var n := Node3D.new()
	add_child(n)
	get_tree().create_timer(4.0).timeout.connect(n.queue_free)
	return n

func eclabousser(p: Vector3, dir: Vector3, force: float) -> void:
	var s := Vector2(dir.x, dir.z)
	_gerbe(p - _origine(), s.normalized() if s.length() > 0.3 else Vector2.ZERO, clampf(force, 0.6, 1.8), 0.0)

func repousser() -> void:
	_ondes.fill(Vector4.ZERO)
	if _sol: _sol.set_shader_parameter("ondes", _ondes)
	for g in _gerbes: g.visible = false
	_force.fill(1.0)
	_appliquer()

func _gerbe(q: Vector3, sens: Vector2, force: float, monte: float) -> void:
	if _gerbes.is_empty(): return
	var g := _gerbes[_gerbe_i]
	_gerbe_i = (_gerbe_i + 1) % _gerbes.size()
	g.position = Vector3(q.x, maxf(q.y, 0.0), q.z)
	var m := g.material_override as ShaderMaterial
	m.set_shader_parameter("t0", _temps)
	m.set_shader_parameter("sens", sens)
	m.set_shader_parameter("force", force)
	m.set_shader_parameter("monte", monte)
	g.visible = true

func _process(delta: float) -> void:
	_temps += delta
	var o := _origine()
	for m in _mats:
		m.set_shader_parameter("temps", _temps)
		m.set_shader_parameter("origine", o)
	_ciel_t -= delta
	if _ciel and _ciel_t <= 0.0:
		_ciel_t = 0.25
		_ciel.set_shader_parameter("temps", _temps)
	_appliquer()
	if _sol:
		var h := heros_p - o
		_sol.set_shader_parameter("heros", h if h.length() < 60.0 else Vector3(0, 0, 999))
		for m in _trame: m.set_shader_parameter("devant", heros_p + Vector3(0, 1.0, 0))
		var oe := get_viewport().get_camera_3d()
		if oe:                                                                 # un candélabre entre l'œil et le combat s'efface en entier, flamme comprise
			for i in _chand.size():
				var p := o + chandelle(i); var veut := 0.0
				for but: Vector3 in [heros_p, boss_p]:
					var a := Vector2(oe.global_position.x, oe.global_position.z); var b := Vector2(but.x, but.z); if a.distance_to(b) > 40.0: continue
					var q := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), a, b); if q.distance_to(Vector2(p.x, p.z)) < 1.7 and (Vector2(p.x, p.z) - b).dot(a - b) > -0.4 * a.distance_to(b): veut = 1.0      # même quand il sort de celui-là
				if oe.global_position.distance_to(p + Vector3.UP * 1.6) < 5.2: veut = 1.0
				var e: float = move_toward(float(_chand[i].get("e", 0.0)), veut, delta * 5.0); if e == float(_chand[i].get("e", -1.0)): continue
				_chand[i]["e"] = e; for k in ["fer", "flamme", "halo"]: (_chand[i][k].material_override as ShaderMaterial).set_shader_parameter("efface", e)

# ---------------------------------------------------------------- construction
func batir() -> void:
	_alea.seed = 77
	_ondes.resize(4)
	_foyers.resize(NB_CHANDELLES)
	_force.resize(NB_CHANDELLES)
	_vu.resize(NB_CHANDELLES)
	_force.fill(1.0)
	_vu.fill(-1.0)
	ambiance()

	var corps := StaticBody3D.new()
	corps.collision_layer = 1
	var forme := CollisionShape3D.new()
	var boite := BoxShape3D.new()
	boite.size = Vector3(80, 1, 80)
	forme.shape = boite
	forme.position.y = -0.5
	corps.add_child(forme)
	add_child(corps)

	soleil = DirectionalLight3D.new()
	soleil.basis = Basis.looking_at(-Vector3(0.4506, 0.7010, 0.5529), Vector3.UP)
	soleil.shadow_enabled = true
	soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	soleil.directional_shadow_max_distance = 38.0
	soleil.shadow_blur = 1.2
	add_child(soleil)
	_contre = DirectionalLight3D.new()                  # le liseré : la lune vue à contre-jour
	_contre.basis = Basis.looking_at(-Vector3(0.349, 0.454, -0.820), Vector3.UP)
	_contre.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_contre.light_color = Color(0.55, 0.72, 1.0)
	add_child(_contre)

	_batir_sol()
	_batir_enceinte()
	_batir_cires()
	_batir_chandelles()
	_batir_effets()
	humeur(_humeur)
	_appliquer()

func _ou(angle: float, r: float, y := 0.0) -> Vector3:       # angle en degrés depuis -z (la porte), positif vers +x
	var a := deg_to_rad(angle)
	return Vector3(sin(a) * r, y, -cos(a) * r)

func _a(angle: float, r: float, y := 0.0, tourne := 0.0, echelle := Vector3.ONE) -> Transform3D:      # face (+z) vers le centre
	var p := _ou(angle, r, y)
	return Transform3D(Basis(Vector3.UP, atan2(-p.x, -p.z) + tourne).scaled_local(echelle), p)

func _batir_sol() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rayons := [0.0, 6.0, 12.0, 18.0, 24.0, 30.0, 40.0, 70.0, 140.0, 300.0]
	var S := 64
	for i in rayons.size():
		for k in S:
			var a := TAU * k / S
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(sin(a) * rayons[i], 0, cos(a) * rayons[i]))
	for i in rayons.size() - 1:
		for k in S:
			var a := i * S + k
			var b := i * S + (k + 1) % S
			for v in [a, b + S, a + S, a, b, b + S]: st.add_index(v)
	_sol = _mat("sol")
	_sol.set_shader_parameter("pave", load("res://modeles/ronde/ronde_pave.png"))
	_pose(st.commit(), _sol, Transform3D())

func _maillage(nom: String) -> Mesh:
	var s: Node = load("res://modeles/ronde/%s.glb" % nom).instantiate()
	var me: Mesh = (s.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	s.free()
	return me

func _pose(mesh: Mesh, mat: Material, t: Transform3D, ombre := false, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.transform = t
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent else self).add_child(mi)
	return mi

const MURS := [[18.0, "b"], [36.0, "a"], [54.0, "a"], [72.0, "b"], [90.0, "a"], [108.0, "a"], [126.0, "b"], [144.0, "a"], [162.0, "b"], [180.0, "a"],
		[-18.0, "a"], [-36.0, "a"], [-54.0, "b"], [-72.0, "a"], [-90.0, "b"], [-108.0, "a"], [-126.0, "a"], [-144.0, "b"], [-162.0, "a"]]
const R_MUR := 32.0

func _batir_enceinte() -> void:
	var m := _mat("pierre")
	var rond := _mat("pierre")
	rond.set_shader_parameter("rond", 1.0)
	var courtines := {"a": _maillage("courtine_a"), "b": _maillage("courtine_b")}
	for v in MURS:
		var haut := 1.0 + 0.07 * sin(v[0] * 0.13)
		_pose(courtines[v[1]], m, _a(v[0], R_MUR, 0.0, 0.0, Vector3(1, haut, 1)))
	_pose(_maillage("porte"), m, _a(0.0, R_MUR - 0.3))
	_pose(_maillage("guet"), rond, _a(30.0, 34.0))
	_pose(_maillage("beffroi"), m, _a(-42.0, 36.0, 0.0, 0.25))
	var tour_ := _maillage("tour_angle")
	for v in [[-69.0, 1.0], [81.0, 1.1], [-133.0, 1.15], [137.0, 0.95], [-171.0, 1.0]]:
		_pose(tour_, rond, _a(v[0], R_MUR, 0.0, 0.0, Vector3.ONE * v[1]))
	var ech := _maillage("echauguette")
	for v in [[-21.0, 1.0], [57.0, 1.1], [-99.0, 0.95], [111.0, 1.0], [167.0, 1.05]]:
		_pose(ech, rond, _a(v[0], R_MUR - 0.2, 0.0, 0.0, Vector3(1, v[1], 1)))
	# les escaliers qui montent aux murs
	var esc := _maillage("escalier")
	for v in [[-54.0, false], [63.0, true], [118.0, false], [-153.0, true]]:
		var t := _a(v[0], R_MUR - 1.3)
		if v[1]: t.basis = t.basis * Basis.from_scale(Vector3(-1, 1, 1))
		_pose(esc, m, t, true)
	# au-delà : des toits et des tours perdus dans la brume
	for v in [[14.0, 70.0, 0.9], [-24.0, 80.0, 1.2], [62.0, 75.0, 1.1], [-100.0, 68.0, 1.0], [151.0, 72.0, 1.15], [-160.0, 85.0, 1.3], [105.0, 90.0, 1.4]]:
		_pose(tour_, rond, _a(v[0], v[1], -3.0, 0.0, Vector3.ONE * v[2]))

func _essaim_libre(maille: Mesh, mat: Material, tr: Array[Transform3D]) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = maille
	mm.instance_count = tr.size()
	for i in tr.size(): mm.set_instance_transform(i, tr[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

# le millier de cierges morts : au pied des murs, sur les marches, dans les niches et les créneaux
func _batir_cires() -> void:
	var tas: Array = [[], [], []]
	var nappes: Array[Transform3D] = []
	var poser := func(p: Vector3, s: float) -> void:
		tas[_alea.randi() % 3].append(Transform3D(Basis(Vector3.UP, _alea.randf() * TAU).scaled_local(Vector3.ONE * s), p))
	for k in 34:                                                      # des amas, jamais une rangée régulière
		var a := -180.0 + k * 10.6 + _alea.randf_range(-4.0, 4.0)
		var centre_r := _alea.randf_range(27.5, 29.8)
		var gros := _alea.randi_range(2, 7)
		for j in gros:
			var p := _ou(a + _alea.randf_range(-4.0, 4.0), centre_r + _alea.randf_range(-1.6, 1.0))
			poser.call(p, _alea.randf_range(1.0, 1.9))
		nappes.append(Transform3D(Basis(Vector3.UP, _alea.randf() * TAU).scaled_local(Vector3.ONE * _alea.randf_range(1.1, 2.4)), _ou(a, centre_r)))
	for k in 26:                                                      # quelques-uns plus près, petits
		var a := _alea.randf_range(-180.0, 180.0)
		poser.call(_ou(a, _alea.randf_range(21.8, 26.0)), _alea.randf_range(0.7, 1.2))
	for v in [[-54.0, false], [63.0, true], [118.0, false], [-153.0, true]]:      # sur les marches
		var t := _a(v[0], R_MUR - 1.3)
		for i in range(1, 34, 2):
			var x := -34 * 0.42 / 2 + (i + 0.5) * 0.42
			var p := t * Vector3(-x if v[1] else x, 11.1 / 34 * (i + 1), _alea.randf_range(0.4, 1.7))
			poser.call(p, _alea.randf_range(0.6, 1.0))
	for v in MURS:
		var t := _a(v[0], R_MUR)
		var haut := 1.0 + 0.07 * sin(v[0] * 0.13)
		for j in _alea.randi_range(2, 4):                              # sur le parapet, entre les merlons
			poser.call(t * Vector3(_alea.randf_range(-4.8, 4.8), 12.4 * haut, 1.6), _alea.randf_range(0.45, 0.7))
		if v[1] == "b":
			for cx in [-2.6, 2.3]:                                     # dans les niches
				poser.call(t * Vector3(cx - 0.45, 2.3 * haut, 1.45), 0.55)
				poser.call(t * Vector3(cx + 0.45, 2.3 * haut, 1.45), 0.45)
	var m := _mat("pierre")
	var noms := ["grappe_a", "grappe_b", "grappe_c"]
	for i in 3:
		var t: Array[Transform3D] = []
		t.assign(tas[i])
		_essaim_libre(_maillage(noms[i]), m, t)
	_essaim_libre(_maillage("nappe"), m, nappes)
	print("CIERGES environ %d" % (tas[0].size() * 8 + tas[1].size() * 6 + tas[2].size() * 9))

func _batir_chandelles() -> void:
	var fer := _maillage("chandelier")
	var nappe := _maillage("nappe")
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	q.center_offset = Vector3(0, 0.5, 0)
	var petit := QuadMesh.new()
	petit.size = Vector2.ONE
	for i in NB_CHANDELLES:
		var p := chandelle(i)
		var m := _mat("pierre")
		m.set_shader_parameter("proche", 5.0)
		_trame.append(m)
		var c := {}
		c.fer = _pose(fer, m, Transform3D(Basis(Vector3.UP, i * 2.4), p), true)
		var sol := _mat("pierre")
		c.flaque = _pose(nappe, sol, Transform3D(Basis(Vector3.UP, i * 1.7).scaled_local(Vector3(0.95, 0.7, 0.95)), p))
		for k in [["flamme", "flamme", 3.04], ["halo", "halo", 3.15], ["fumee", "fumee", 3.03]]:
			var mm := _mat(k[1])
			mm.set_shader_parameter("graine", i * 0.137)
			var mi := _pose(q, mm, Transform3D(Basis(), p + Vector3(0, k[2], 0)))
			mi.custom_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 6, 6))
			c[k[0]] = mi
		var etin := _essaim(40, petit, _mat("etincelles"), func(_j: int) -> Color: return Color(_alea.randf(), _alea.randf(), _alea.randf(), _alea.randf()))
		etin.position = p + Vector3(0, 3.1, 0)
		etin.custom_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 8, 6))
		c.etin = etin
		var l := OmniLight3D.new()                      # pour les personnages seulement : l'arène calcule sa propre lueur
		l.position = p + Vector3(0, 3.3, 0)
		l.light_color = Color(1.0, 0.52, 0.24)
		l.omni_attenuation = 1.2
		add_child(l)
		c.lampe = l
		_chand.append(c)

func _essaim(nombre: int, maille: Mesh, mat: ShaderMaterial, custom: Callable) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = maille
	mm.instance_count = nombre
	for i in nombre:
		mm.set_instance_transform(i, Transform3D())
		mm.set_instance_custom_data(i, custom.call(i))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	return mi

func _anneau_brume(r: float, h: float, dense: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var S := 96
	for i in S + 1:
		var a := TAU * i / S
		for y in [0.0, h]:
			st.set_uv(Vector2(float(i) / S, y / h))
			st.add_vertex(Vector3(sin(a) * r, y, cos(a) * r))
	for i in S:
		var b := i * 2
		for v in [b, b + 1, b + 3, b, b + 3, b + 2]: st.add_index(v)
	var m := _mat("brume")
	m.set_shader_parameter("dense", dense)
	m.set_shader_parameter("hauteur", h)
	_pose(st.commit(), m, Transform3D())

func _batir_effets() -> void:
	_anneau_brume(25.5, 1.7, 0.60)
	_anneau_brume(30.2, 3.8, 0.9)
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	for k in 6:
		var g := _essaim(90, q, _mat("poussiere"), func(i: int) -> Color: return Color(_alea.randf(), _alea.randf(), _alea.randf(), 1.0 if i >= 60 else 0.0))
		g.custom_aabb = AABB(Vector3(-8, -5, -8), Vector3(16, 14, 16))
		g.visible = false
		_gerbes.append(g)
