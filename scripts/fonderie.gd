class_name Fonderie
extends Node3D
# La fonderie morte : l'arène du Porte-Cendre. Sable de moulage, huit rigoles de coulée en étoile, haut fourneau fendu.
# Toutes les positions reçues et rendues sont en coordonnées monde ; le nœud peut être posé n'importe où (sans rotation).
# Rigoles : rigole 0 vers +z, puis tous les 45 degrés ; l'angle est celui de Basis(Vector3.UP, a) * Vector3.BACK.

const RAYON := 21.0
const NB_RIGOLES := 8
const INSTANT := 1.1                     # la fonte éblouit : l'instant de la blessure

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
var _etincelles: ShaderMaterial
var _etin_noeud: MultiMeshInstance3D
var _coulees := PackedVector4Array()
var _ondes := PackedVector4Array()
var _onde_i := 0
var _gerbes: Array[MultiMeshInstance3D] = []
var _gerbe_i := 0
var _alea := RandomNumberGenerator.new()
var _relief := FastNoiseLite.new()

func _origine() -> Vector3: return global_position if is_inside_tree() else position

func _mat(nom: String) -> ShaderMaterial:
	if _bruit == null: _bruit = load("res://modeles/fonderie/fonderie_bruit.png")
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fonderie_%s.gdshader" % nom)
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
	_mats.erase(_ciel)              # le ciel bouge lentement : redessiné quelques fois par seconde seulement
	sky.sky_material = _ciel
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.56, 0.60, 0.70)
	_env.ambient_light_energy = 0.85
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 1.12
	_env.tonemap_white = 4.0
	_env.fog_enabled = true                # pour les personnages ; les matières de l'arène écrivent leur propre brume
	_env.fog_mode = Environment.FOG_MODE_DEPTH
	_env.fog_depth_begin = 22.0
	_env.fog_depth_end = 220.0
	_env.fog_density = 0.85
	_env.fog_light_color = Color(0.33, 0.39, 0.50)
	_env.fog_sky_affect = 0.0
	return Poids.etalonner(_env, "fonderie")

# 0 : jour de cendre ; 1 : le sol chauffe, les rigoles rougeoient, le ciel noircit, la cendre porte des braises
func humeur(x: float) -> void:
	_humeur = clampf(x, 0.0, 1.0)
	for m in _mats: m.set_shader_parameter("humeur", _humeur)
	if _ciel: _ciel.set_shader_parameter("humeur", _humeur)
	if soleil:
		soleil.light_energy = lerpf(1.15, 0.85, _humeur)
		soleil.light_color = Color(1.0, 0.85, 0.68).lerp(Color(1.0, 0.56, 0.36), _humeur)
	if _env:
		_env.fog_light_color = Color(0.33, 0.39, 0.50).lerp(Color(0.21, 0.13, 0.11), _humeur)
		_env.ambient_light_color = Color(0.56, 0.60, 0.70).lerp(Color(0.62, 0.38, 0.30), _humeur)
		_env.ambient_light_energy = lerpf(0.85, 0.95, _humeur)

# ---------------------------------------------------------------- la coulée
func rigole(i: int) -> Vector3:
	var a := TAU * posmod(i, NB_RIGOLES) / NB_RIGOLES
	return Vector3(sin(a), 0, cos(a))

# la fonte court dans les rigoles choisies (angles en radians, ramenés à la rigole la plus proche) :
# au bord en 0,7 s, elle couve, éblouit à 1,1 s, s'éteint à « duree »
func couler(angles: PackedFloat32Array, duree: float) -> void:
	for a in angles:
		var i := posmod(roundi(a / (TAU / NB_RIGOLES)), NB_RIGOLES)
		_coulees[i] = Vector4(_temps, maxf(duree, INSTANT + 0.6), 0.0, 1.0)
	_pousser_coulees()

func _pousser_coulees() -> void:
	if _sol: _sol.set_shader_parameter("coulee", _coulees)
	if _etincelles: _etincelles.set_shader_parameter("coulee", _coulees)

# un disque de cendre soulevée, de rayon r
func cendre(p: Vector3, r: float) -> void:
	_gerbe(p - _origine(), Vector2.ZERO, clampf(0.6 + r * 0.12, 0.7, 1.6), maxf(r, 0.1))
	onde(p, 0.8)

# ---------------------------------------------------------------- les appels du combat
func onde(p: Vector3, force: float) -> void:
	var q := p - _origine()
	_ondes[_onde_i] = Vector4(q.x, q.z, _temps, force)
	_onde_i = (_onde_i + 1) % 4
	if _sol: _sol.set_shader_parameter("ondes", _ondes)

# neutre : pas d'eau ici ; rend un nœud vide qui disparaît seul
func vague(_o: Vector3, _d: Vector3, _longueur: float) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	get_tree().create_timer(4.0).timeout.connect(n.queue_free)
	return n

func eclabousser(p: Vector3, dir: Vector3, force: float) -> void:
	var s := Vector2(dir.x, dir.z)
	_gerbe(p - _origine(), s.normalized() if s.length() > 0.3 else Vector2.ZERO, clampf(force, 0.6, 1.8), 0.0)

func repousser() -> void:
	_coulees.fill(Vector4(-100, 0, 0, 0))
	_ondes.fill(Vector4.ZERO)
	_pousser_coulees()
	if _sol: _sol.set_shader_parameter("ondes", _ondes)
	for g in _gerbes: g.visible = false

func _gerbe(q: Vector3, sens: Vector2, force: float, disque: float) -> void:
	if _gerbes.is_empty(): return
	var g := _gerbes[_gerbe_i]
	_gerbe_i = (_gerbe_i + 1) % _gerbes.size()
	g.position = Vector3(q.x, maxf(q.y, 0.0), q.z)
	var m := g.material_override as ShaderMaterial
	m.set_shader_parameter("t0", _temps)
	m.set_shader_parameter("sens", sens)
	m.set_shader_parameter("force", force)
	m.set_shader_parameter("disque", disque)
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
	if _sol:
		var h := heros_p - o
		_sol.set_shader_parameter("heros", h if h.length() < 60.0 else Vector3(0, 0, 999))
		var actif := false
		for c in _coulees:
			if c.w > 0.0 and _temps - c.x < 2.2: actif = true
		_etin_noeud.visible = actif

# ---------------------------------------------------------------- construction
func batir() -> void:
	_alea.seed = 31
	_relief.seed = 9
	_relief.frequency = 0.014
	_relief.fractal_octaves = 2
	_ondes.resize(4)
	_coulees.resize(NB_RIGOLES)
	_coulees.fill(Vector4(-100, 0, 0, 0))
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
	soleil.basis = Basis.looking_at(-Vector3(0.53, 0.689, 0.494).normalized(), Vector3.UP)
	soleil.shadow_enabled = true
	soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	soleil.directional_shadow_max_distance = 38.0
	soleil.shadow_blur = 1.2
	add_child(soleil)

	_batir_sol()
	_batir_fourneau()
	_batir_murs()
	_batir_bord()
	_batir_loin()
	_batir_effets()
	humeur(_humeur)

func _sol_y(x: float, z: float) -> float:
	var r := sqrt(x * x + z * z)
	var y := 0.0
	if r > 22.0 and r < 27.0: y = sin(PI * (r - 22.0) / 5.0) * (0.30 + 0.9 * _relief.get_noise_2d(x * 9.0, z * 9.0))
	if r > 40.0:
		var loin := smoothstep(40.0, 120.0, r)
		y += (_relief.get_noise_2d(x, z) * 7.0 + _relief.get_noise_2d(x * 3.1 + 40.0, z * 3.1) * 1.6 + smoothstep(120.0, 340.0, r) * 9.0) * loin
	return y

func _ou(angle: float, r: float, y := 0.0) -> Vector3:       # angle en degrés depuis -z (le fourneau), positif vers +x
	var a := deg_to_rad(angle)
	var x := sin(a) * r
	var z := -cos(a) * r
	return Vector3(x, _sol_y(x, z) + y, z)

func _batir_sol() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rayons: Array[float] = [0.0]
	var r := 0.0
	while r < 420.0:
		r += 2.0 if r < 20.0 else (0.7 if r < 29.0 else maxf(1.3, r * 0.08))
		rayons.append(r)
	var S := 128
	for i in rayons.size():
		for k in S:
			var a := TAU * k / S
			var x := sin(a) * rayons[i]
			var z := cos(a) * rayons[i]
			st.add_vertex(Vector3(x, _sol_y(x, z), z))
	for i in rayons.size() - 1:
		for k in S:
			var a := i * S + k
			var b := i * S + (k + 1) % S
			for v in [a, b + S, a + S, a, b, b + S]: st.add_index(v)
	st.generate_normals()
	_sol = _mat("sol")
	_sol.set_shader_parameter("sable", load("res://modeles/fonderie/fonderie_sable.png"))
	_pose(st.commit(), _sol, Transform3D())

func _maillage(nom: String) -> Mesh:
	var s: Node = load("res://modeles/fonderie/%s.glb" % nom).instantiate()
	var me: Mesh = (s.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	s.free()
	return me

func _pose(mesh: Mesh, mat: Material, t: Transform3D, ombre := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.transform = t
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi

# posé à (angle, distance), tourné vers le centre puis de « tour » en plus, penché de « pente »
func _a(angle: float, r: float, y: float, tourne: float, pente := 0.0, echelle := Vector3.ONE) -> Transform3D:
	var p := _ou(angle, r, y)
	var b := Basis(Vector3.UP, atan2(-p.x, -p.z) + tourne) * Basis(Vector3.BACK, pente)
	return Transform3D(b.scaled_local(echelle), p)

func _batir_fourneau() -> void:
	var t := Transform3D(Basis().scaled(Vector3.ONE * 1.12), Vector3(0.0, -0.3, -37.0))
	var rond := _mat("matiere")
	rond.set_shader_parameter("rond", 1.0)
	rond.set_shader_parameter("fendu", 1.0)
	_pose(_maillage("fourneau"), rond, t)
	_pose(_maillage("coeur"), _mat("coeur"), t)

# la halle au toit crevé : des pans de murs, jamais deux pareils côte à côte
func _batir_murs() -> void:
	var m := _mat("matiere")
	var murs := {"a": _maillage("mur_a"), "b": _maillage("mur_b"), "c": _maillage("mur_c")}
	#          angle, distance, pan, échelle, hauteur
	for v in [[-36.0, 34.0, "b", 1.05, 1.0], [-58.0, 30.5, "c", 0.95, 0.9], [-137.0, 33.0, "b", 0.9, 0.85], [-163.0, 30.0, "a", 1.0, 1.0],
			[171.0, 34.0, "c", 1.2, 1.15], [147.0, 29.5, "b", 0.85, 0.65], [121.0, 34.0, "a", 1.05, 0.9], [96.0, 30.0, "c", 0.9, 1.2], [68.0, 34.5, "b", 1.1, 0.75], [39.0, 33.0, "a", 1.1, 1.15]]:
		_pose(murs[v[2]], m, _a(v[0], v[1], -0.3, _alea.randf_range(-0.22, 0.22), _alea.randf_range(-0.03, 0.03), Vector3(v[3], v[4] * v[3], 1.1)))

func _essaim_libre(maille: Mesh, mat: Material, tr: Array[Transform3D], ombre := false) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = maille
	mm.instance_count = tr.size()
	for i in tr.size(): mm.set_instance_transform(i, tr[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

# autour de l'arène : creusets renversés, tas de gueuses, ponts roulants, fermes tombées, chaînes, briques
func _batir_bord() -> void:
	var m := _mat("matiere")
	var ca := _maillage("creuset_a")
	var cb := _maillage("creuset_b")
	#   angle, distance, lequel, échelle, couché, tourné, y
	for v in [[-24.0, 25.0, 0, 1.0, 1.68, 0.9, 1.7], [33.0, 27.5, 1, 1.25, 0.0, 0.4, -0.5], [77.0, 24.0, 0, 0.72, 0.16, 2.0, -0.3],
			[133.0, 25.5, 1, 0.95, 1.9, 2.6, 1.5], [178.0, 26.0, 0, 0.8, 0.0, 1.1, -0.4], [17.0, 45.0, 0, 1.7, 0.09, 0.0, -1.0]]:
		_pose(ca if v[2] == 0 else cb, m, _a(v[0], v[1], v[6], v[5] + 0.9, v[4], Vector3.ONE * v[3]), v[1] < 26.0)
	var pa := _maillage("pont_a")
	var pb := _maillage("pont_b")
	_pose(pa, m, _a(-49.0, 27.0, -0.2, 0.25, 0.0, Vector3(0.95, 1.0, 1.0)))
	_pose(pb, m, _a(55.0, 27.5, -0.2, -0.3))
	_pose(pa, m, _a(158.0, 28.0, -0.6, 0.15, 0.03, Vector3(0.85, 0.82, 1.0)))
	_pose(pb, m, _a(-95.0, 41.0, -0.5, 2.9, 0.0, Vector3.ONE * 1.2))
	var ferme := _maillage("ferme")
	for i in 11:
		var a := -180.0 + i * 33.0 + _alea.randf_range(-9.0, 9.0)
		if absf(a) < 14.0: continue
		_pose(ferme, m, _a(a, _alea.randf_range(24.0, 29.0), _alea.randf_range(-0.6, 0.3), _alea.randf_range(-1.6, 1.6), _alea.randf_range(-0.35, 0.35), Vector3.ONE * _alea.randf_range(0.6, 1.15)))
	var chaine := _maillage("chaine")
	# de travers (-x) : la lignée des creusets géants, debout sur leurs massifs de briques
	#   angle, distance, taille, penché, hauteur du massif
	for v in [[-73.0, 31.0, 2.1, 0.05, 1.6], [-91.0, 29.0, 3.0, -0.10, 2.4], [-111.0, 32.0, 2.4, 0.16, 1.8]]:
		for j in 3:
			_pose(_maillage("scorie"), m, _a(v[0] + (j - 1) * 4.0, v[1], 0.0, j * 1.7, 0.0, Vector3(v[2] * 0.9, v[4], v[2] * 0.9)), true)
		_pose(ca, m, _a(v[0], v[1], v[4] * 0.75, 1.2 + v[2], v[3], Vector3.ONE * v[2]), true)
	# de dos (+z) : le pont roulant effondré d'un côté, sa poche encore pendue
	var bd := Basis(Vector3.BACK, 0.17)
	var centre := _ou(180.0, 27.5, 0.0)
	_pose(_maillage("pont_a"), m, Transform3D((Basis(Vector3.UP, PI) * bd).scaled_local(Vector3(1.15, 1.45, 1.1)), centre + Vector3(0, -0.6, 0)), true)
	_pose(ca, m, Transform3D(Basis(Vector3.UP, 0.7) * Basis(Vector3.BACK, -0.22).scaled_local(Vector3.ONE * 2.3), centre + Vector3(1.0, 4.6, -1.3)), true)
	for c in [-1.0, 1.0]:
		_pose(chaine, m, Transform3D(Basis(Vector3.BACK, c * 0.22).scaled_local(Vector3(2.0, 1.45, 2.0)), centre + Vector3(1.0 + c * 0.9, 15.2 - c * 0.3, -1.3)), true)
	for j in 6:
		_pose(_maillage("scorie"), m, Transform3D(Basis(Vector3.UP, j * 1.3).scaled_local(Vector3(1.8, 1.2 - j * 0.12, 1.5)), centre + Vector3(-1.5 + j * 0.9, -0.3, -1.0 - (j % 2) * 0.9)), true)
	for v in [[-41.0, 25.5, 8.6, 1.2], [-17.0, 29.0, 12.0, 1.9], [21.0, 30.0, 11.0, 1.6], [47.0, 26.0, 8.0, 1.0], [118.0, 25.5, 7.0, 1.1], [-146.0, 25.0, 8.0, 1.3]]:
		_pose(chaine, m, Transform3D(Basis(Vector3.UP, _alea.randf() * TAU).scaled_local(Vector3.ONE * v[3]), _ou(v[0], v[1], v[2])))
	# les gueuses : des tas croisés, de travers, chacun à sa façon
	var gueuses: Array[Transform3D] = []
	for v in [[-13.0, 23.3], [12.0, 24.0], [-36.0, 22.6], [44.0, 22.8], [-57.0, 23.0], [66.0, 25.5], [-88.0, 22.7], [92.0, 23.2], [-111.0, 23.4], [110.0, 22.8], [-151.0, 23.0], [149.0, 23.6], [-172.0, 22.8], [163.0, 22.9]]:
		var c := _ou(v[0] + _alea.randf_range(-3, 3), v[1], 0.0)
		var base := _alea.randf() * PI
		var rangs := _alea.randi_range(2, 6)
		var large := _alea.randi_range(3, 6)
		for k in rangs:
			var b := Basis(Vector3.UP, base + (PI / 2 if k % 2 else 0.0) + _alea.randf_range(-0.12, 0.12))
			for j in maxi(1, large - k / 2):
				if _alea.randf() < 0.12: continue
				var off := b * Vector3(_alea.randf_range(-0.14, 0.14), 0, (j - (large - k / 2 - 1) * 0.5) * 0.36)
				gueuses.append(Transform3D(b * Basis(Vector3.RIGHT, _alea.randf_range(-0.07, 0.07)), c + off + Vector3(0, k * 0.19, 0)))
		for j in 5:                                                   # quelques lingots tombés du tas
			var p := c + Vector3(_alea.randf_range(-1.8, 1.8), 0, _alea.randf_range(-1.8, 1.8))
			gueuses.append(Transform3D(Basis(Vector3.UP, _alea.randf() * TAU) * Basis(Vector3.RIGHT, _alea.randf_range(-0.2, 0.2)), Vector3(p.x, _sol_y(p.x, p.z), p.z)))
	# quelques gueuses oubliées dans le sable de l'arène, à demi enfouies (9 cm dépassent)
	for v in [[24.0, 10.5], [-47.0, 15.0], [71.0, 17.5], [128.0, 12.0], [-101.0, 9.0], [-158.0, 16.0], [163.0, 18.5], [-19.0, 19.0]]:
		var c := _ou(v[0], v[1], -0.10)
		var sens := _alea.randf() * TAU
		for j in _alea.randi_range(1, 3):
			var b := Basis(Vector3.UP, sens + _alea.randf_range(-0.25, 0.25))
			gueuses.append(Transform3D(b * Basis(Vector3.RIGHT, _alea.randf_range(-0.12, 0.12)), c + b * Vector3(_alea.randf_range(-0.2, 0.2), 0, j * 0.45)))
	_essaim_libre(_maillage("gueuse"), m, gueuses, true)
	var briques: Array[Transform3D] = []
	for i in 90:
		var a := _alea.randf() * TAU
		var r := _alea.randf_range(17.0, 26.0) if i < 70 else _alea.randf_range(6.0, 17.0)
		var p := Vector3(sin(a) * r, 0, cos(a) * r)
		p.y = _sol_y(p.x, p.z) - (0.03 if r < 21.0 else 0.0)
		briques.append(Transform3D(Basis(Vector3.UP, _alea.randf() * TAU).scaled_local(Vector3.ONE * _alea.randf_range(0.5, 1.1) * (1.0 if r > 17.0 else 0.45)), p))
	_essaim_libre(_maillage("briques"), m, briques)
	var scories: Array[Transform3D] = []
	for i in 130:
		var a := _alea.randf_range(-180.0, 180.0)
		var r := _alea.randf_range(22.4, 33.0)
		var s := _alea.randf_range(0.25, 1.0) * (1.7 if _alea.randf() < 0.08 else 1.0)
		scories.append(Transform3D(Basis(Vector3.UP, _alea.randf() * TAU).scaled_local(Vector3(s, s * _alea.randf_range(0.4, 0.9), s * _alea.randf_range(0.6, 1.4))), _ou(a, r, -0.15 * s)))
	_essaim_libre(_maillage("scorie"), m, scories)

# l'horizon : la rangée des cheminées, et d'autres pans de halles perdus dans la cendre
func _batir_loin() -> void:
	var m := _mat("matiere")
	var rond := _mat("matiere")
	rond.set_shader_parameter("rond", 1.0)
	var ca := _maillage("cheminee_a")
	var cb := _maillage("cheminee_b")
	var a := -180.0
	var k := 0
	while a < 180.0:
		var devant := absf(a) < 75.0
		var r := _alea.randf_range(72.0, 130.0)
		if absf(a) > 9.0:
			var s := _alea.randf_range(0.75, 1.45)
			_pose(cb if _alea.randf() < 0.35 else ca, rond, Transform3D((Basis(Vector3.UP, _alea.randf() * TAU) * Basis(Vector3.BACK, _alea.randf_range(-0.025, 0.025))).scaled_local(Vector3(s, s * _alea.randf_range(0.8, 1.25), s)), _ou(a, r, -1.0)))
		a += _alea.randf_range(5.0, 11.0) if devant else _alea.randf_range(12.0, 24.0)
		k += 1
	var noms := ["mur_a", "mur_b", "mur_c"]
	var mailles := [_maillage("mur_a"), _maillage("mur_b"), _maillage("mur_c")]
	var tr: Array = [[] as Array, [], []]
	for i in 34:
		var an := -180.0 + i * 10.6 + _alea.randf_range(-4.0, 4.0)
		var r := _alea.randf_range(48.0, 68.0)
		var s := _alea.randf_range(0.8, 1.5)
		tr[(i * 2 + _alea.randi() % 2) % 3].append(_a(an, r, -1.0, _alea.randf_range(-0.7, 0.7), 0.0, Vector3(s, s * _alea.randf_range(0.6, 1.3), s)))
	for i in 3:
		var t: Array[Transform3D] = []
		t.assign(tr[i])
		_essaim_libre(mailles[i], m, t)
	for v in [[-152.0, 44.0, 0.85], [166.0, 52.0, 1.15], [128.0, 43.0, 0.7]]:          # derrière le joueur, trois fûts plus proches
		_pose(cb if v[2] < 0.9 else ca, rond, Transform3D((Basis(Vector3.UP, v[0]) * Basis(Vector3.BACK, 0.05 if v[2] < 0.8 else -0.03)).scaled_local(Vector3.ONE * v[2]), _ou(v[0], v[1], -1.0)))
	var pont := _maillage("pont_a")
	for v in [[-30.0, 52.0, 1.3], [62.0, 58.0, 1.2], [-135.0, 55.0, 1.4]]:
		_pose(pont, m, _a(v[0], v[1], -0.8, _alea.randf_range(-0.6, 0.6), 0.0, Vector3.ONE * v[2]))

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
	mi.custom_aabb = AABB(Vector3(-60, -5, -60), Vector3(120, 30, 120))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	return mi

func _batir_effets() -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	for k in 6:
		var g := _essaim(130, q, _mat("poussiere"), func(i: int) -> Color: return Color(_alea.randf(), _alea.randf(), _alea.randf(), 1.0 if i >= 86 else 0.0))
		g.visible = false
		_gerbes.append(g)
	_etincelles = _mat("etincelles")
	_etin_noeud = _essaim(480, q, _etincelles, func(i: int) -> Color: return Color((i % NB_RIGOLES + 0.5) / NB_RIGOLES, _alea.randf(), _alea.randf(), _alea.randf()))
	_etin_noeud.visible = false
	var f := _essaim(2200, q, _mat("flocons"), func(_i: int) -> Color: return Color(_alea.randf(), _alea.randf(), _alea.randf(), _alea.randf()))
	f.custom_aabb = AABB(Vector3(-500, -50, -500), Vector3(1000, 120, 1000))
	_pousser_coulees()
