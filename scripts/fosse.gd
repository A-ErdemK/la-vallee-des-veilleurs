class_name Fosse
extends Node3D
# La fosse aux cloches : l'arène de la Sonneuse géante. Terre cuite gravée, cloches de bronze à demi enterrées.
# Toutes les positions reçues et rendues sont en coordonnées monde ; le nœud peut être posé n'importe où (sans rotation).

const RAYON := 20.0
const NB_ANNEAUX := 6

var soleil: DirectionalLight3D
var heros_p := Vector3(0, 0, 999)
var boss_p := Vector3(0, 0, 999)
var petites: Array[Node3D] = []          # les trois cloches à frapper (global_position : au sol)

var _bruit: Texture2D
var _terre: Texture2D
var _mats: Array[ShaderMaterial] = []
var _temps := 0.0
var _humeur := 0.0
var _env: Environment
var _ciel: ShaderMaterial
var _ciel_t := 0.0
var _sol: ShaderMaterial
var _ondes := PackedVector4Array()
var _onde_i := 0
var _gerbes: Array[MultiMeshInstance3D] = []
var _gerbe_i := 0
var _anneaux: Array[Dictionary] = []
var _id := 0
var _pivots: Array[Node3D] = []
var _petit_mat: Array[ShaderMaterial] = []
var _trame: Array[ShaderMaterial] = []     # leurs matières et celle de leurs supports : elles s'ouvrent devant l'objectif
var _frappe := [-99.0, -99.0, -99.0]
var _alea := RandomNumberGenerator.new()
var _relief := FastNoiseLite.new()

func _origine() -> Vector3: return global_position if is_inside_tree() else position

func _mat(nom: String) -> ShaderMaterial:
	if _bruit == null: _bruit = load("res://modeles/fosse/fosse_bruit.png")
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fosse_%s.gdshader" % nom)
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
	_mats.erase(_ciel)              # la fumée bouge lentement : le ciel n'est redessiné que quelques fois par seconde
	sky.sky_material = _ciel
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.52, 0.50, 0.40)
	_env.ambient_light_energy = 0.75
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 1.08
	_env.tonemap_white = 4.0
	_env.fog_enabled = true                # pour les personnages ; les matières de l'arène écrivent leur propre brume
	_env.fog_mode = Environment.FOG_MODE_DEPTH
	_env.fog_depth_begin = 20.0
	_env.fog_depth_end = 220.0
	_env.fog_density = 0.85
	_env.fog_light_color = Color(0.48, 0.34, 0.20)
	_env.fog_sky_affect = 0.0
	return Poids.etalonner(_env, "fosse")

# 0 : fin de jour ; 1 : la nuit tombe, les braises montent, la brume s'abaisse
func humeur(x: float) -> void:
	_humeur = clampf(x, 0.0, 1.0)
	for m in _mats: m.set_shader_parameter("humeur", _humeur)
	if _ciel: _ciel.set_shader_parameter("humeur", _humeur)
	if soleil:
		soleil.light_energy = lerpf(1.6, 0.8, _humeur)
		soleil.light_color = Color(1.0, 0.74, 0.44).lerp(Color(1.0, 0.45, 0.22), _humeur)
	if _env:
		_env.fog_light_color = Color(0.48, 0.34, 0.20).lerp(Color(0.20, 0.09, 0.07), _humeur)
		_env.ambient_light_color = Color(0.52, 0.50, 0.40).lerp(Color(0.36, 0.36, 0.56), _humeur)
		_env.ambient_light_energy = lerpf(0.75, 0.62, _humeur)

# ---------------------------------------------------------------- les ondes sonores
# une crête circulaire part de p à vitesse constante ; rend son identifiant
func anneau(p: Vector3, vitesse: float, rayon_max: float, force := 1.0) -> int:
	var a: Dictionary = _anneaux[0]
	for b in _anneaux:
		if not b.vivant and not b.casse_en_cours: a = b; break
		if b.id < a.id: a = b
	_id += 1
	var q := p - _origine()
	a.merge({"id": _id, "c": Vector3(q.x, 0, q.z), "r": 0.5, "v": vitesse, "max": rayon_max, "f": force, "vivant": true, "casse_en_cours": false, "casse_t": -1.0, "casse_a": 0.0, "fin": 0.0}, true)
	for m: ShaderMaterial in a.mats:
		m.set_shader_parameter("centre", a.c)
		m.set_shader_parameter("casse_t", -1.0)
		m.set_shader_parameter("rayon", a.r)
		m.set_shader_parameter("force", force)
	for n: Node3D in a.noeuds: n.visible = true
	return _id

func rayon_anneau(id: int) -> float:
	for a in _anneaux:
		if a.id == id and a.vivant and a.r < a.max: return a.r          # arrivée au bout : finie pour le combat, la poussière retombe
	return -1.0

# l'onde se casse en éclats dorés à partir du point p
func briser_anneau(id: int, p: Vector3) -> void:
	for a in _anneaux:
		if a.id != id or not a.vivant: continue
		var q: Vector3 = p - _origine() - a.c
		a.vivant = false
		a.casse_en_cours = true
		a.casse_t = 0.0
		a.casse_a = atan2(q.z, q.x)
		for m: ShaderMaterial in a.mats: m.set_shader_parameter("casse_a", a.casse_a)
		_gerbe(a.c + Vector3(cos(a.casse_a), 0, sin(a.casse_a)) * a.r, Vector2.ZERO, 1.6)

func _anneaux_avancent(delta: float) -> void:
	var sol := PackedVector4Array()
	sol.resize(NB_ANNEAUX)
	for i in _anneaux.size():
		var a := _anneaux[i]
		var force := 0.0
		if a.vivant or a.casse_en_cours:
			if a.vivant:
				a.r += a.v * delta
				if a.r >= a.max:                       # au bout de sa course elle retombe
					a.fin += delta
					if a.fin > 0.35: a.vivant = false
				force = a.f * maxf(0.0, 1.0 - a.fin / 0.35)
			else:
				a.casse_t += delta
				force = a.f
				if a.casse_t > 1.5: a.casse_en_cours = false
			for m: ShaderMaterial in a.mats:
				m.set_shader_parameter("rayon", a.r)
				m.set_shader_parameter("force", force)
				m.set_shader_parameter("casse_t", a.casse_t)
			sol[i] = Vector4(a.c.x, a.c.z, a.r, force if a.vivant else force * maxf(0.0, 1.0 - a.casse_t * 2.5))
		if not a.vivant and not a.casse_en_cours:
			for n: Node3D in a.noeuds: n.visible = false
	_sol.set_shader_parameter("anneaux", sol)

# ---------------------------------------------------------------- les appels du combat
func onde(p: Vector3, force: float) -> void:
	var q := p - _origine()
	_ondes[_onde_i] = Vector4(q.x, q.z, _temps, force)
	_onde_i = (_onde_i + 1) % 4
	_sol.set_shader_parameter("ondes", _ondes)

# neutre ici : il n'y a pas d'eau dans la fosse ; rend un nœud vide qui disparaît seul
func vague(_o: Vector3, _d: Vector3, _longueur: float) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	get_tree().create_timer(4.0).timeout.connect(n.queue_free)
	return n

func eclabousser(p: Vector3, dir: Vector3, force: float) -> void:
	var s := Vector2(dir.x, dir.z)
	_gerbe(p - _origine(), s.normalized() if s.length() > 0.3 else Vector2.ZERO, clampf(force, 0.6, 1.8))

func _gerbe(q: Vector3, sens: Vector2, force: float) -> void:
	if _gerbes.is_empty(): return
	var g := _gerbes[_gerbe_i]
	_gerbe_i = (_gerbe_i + 1) % _gerbes.size()
	g.position = Vector3(q.x, maxf(q.y, 0.0), q.z)
	var m := g.material_override as ShaderMaterial
	m.set_shader_parameter("t0", _temps)
	m.set_shader_parameter("sens", sens)
	m.set_shader_parameter("force", force)
	g.visible = true

# une petite cloche sonne : elle oscille et luit
func frapper(i: int) -> void:
	if i < 0 or i >= petites.size(): return
	_frappe[i] = _temps
	onde(petites[i].global_position, 1.0)
	_gerbe(petites[i].position, Vector2.ZERO, 0.8)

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
	if _sol: _anneaux_avancent(delta)
	for m in _trame: m.set_shader_parameter("devant", heros_p + Vector3(0, 1.0, 0))
	for i in _pivots.size():
		var t: float = _temps - _frappe[i]
		_pivots[i].rotation = Vector3(0, 0, 0.38 * exp(-t * 0.9) * sin(t * 7.0)) if t < 6.0 else Vector3.ZERO
		_petit_mat[i].set_shader_parameter("lueur", exp(-t * 1.4) * 0.9 if t < 5.0 else 0.0)

# ---------------------------------------------------------------- construction
func batir() -> void:
	_alea.seed = 23
	_relief.seed = 5
	_relief.frequency = 0.013
	_relief.fractal_octaves = 2
	_terre = load("res://modeles/fosse/fosse_terre.png")
	_ondes.resize(4)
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
	soleil.basis = Basis.looking_at(-Vector3(0.17, 0.36, -0.92).normalized(), Vector3.UP)
	soleil.shadow_enabled = true
	soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	soleil.directional_shadow_max_distance = 38.0
	soleil.shadow_blur = 1.0
	add_child(soleil)

	_batir_sol()
	_batir_bord()
	_batir_mere()
	_batir_loin()
	_batir_debris()
	_batir_petites()
	_batir_anneaux()
	_batir_gerbes()
	_batir_air()
	humeur(_humeur)

# le relief : plat dans l'arène, un bourrelet de terre au bord, des tertres au loin
func _sol_y(x: float, z: float) -> float:
	var r := sqrt(x * x + z * z)
	var y := 0.0
	if r > 20.4 and r < 25.0: y = sin(PI * (r - 20.4) / 4.6) * (0.55 + 0.9 * _relief.get_noise_2d(x * 11.0, z * 11.0))
	if r > 34.0:
		var loin := smoothstep(34.0, 110.0, r)
		y += (_relief.get_noise_2d(x, z) * 8.0 + _relief.get_noise_2d(x * 3.3 + 50.0, z * 3.3) * 1.8 + smoothstep(90.0, 320.0, r) * 11.0) * loin
		var da := wrapf(atan2(x, -z) - 0.17, -PI, PI)
		y = minf(y, lerpf(y, y * 0.25, exp(-da * da * 6.0)))           # l'horizon reste ouvert sous le soleil
	return y

func _ou(angle: float, r: float, y := 0.0) -> Vector3:       # angle en degrés depuis -z, positif vers +x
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
		r += 2.0 if r < 18.0 else (0.6 if r < 27.0 else maxf(1.2, r * 0.075))
		rayons.append(r)
	var S := 144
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
	_sol.set_shader_parameter("terre", _terre)
	_pose(st.commit(), _sol, Transform3D())

func _maillage(nom: String) -> Mesh:
	var s: Node = load("res://modeles/fosse/%s.glb" % nom).instantiate()
	var me: Mesh = (s.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	s.free()
	return me

func _pose(mesh: Mesh, mat: Material, t: Transform3D, ombre := false, parent: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.transform = t
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

# penchée dans une direction quelconque, puis tournée sur elle-même
func _penche(pente: float, echelle: float) -> Basis:
	var axe := Vector3(cos(_alea.randf() * TAU), 0, sin(_alea.randf() * TAU)).normalized()
	return (Basis(axe, pente) * Basis(Vector3.UP, _alea.randf() * TAU)).scaled_local(Vector3.ONE * echelle * Vector3(1, _alea.randf_range(0.9, 1.12), 1))

# le bord de l'arène : deux rangs de cloches pressées, des beffrois, des jougs, des cordes
func _batir_bord() -> void:
	var bronze := _mat("bronze")
	var bois := _mat("bois")
	var sortes := [_maillage("cloche_a"), _maillage("cloche_b"), _maillage("cloche_c"), _maillage("cloche_d"), _maillage("cloche_e")]
	for rang in 2:
		var a := _alea.randf() * 4.0
		var fin := a + 360.0
		while a < fin:
			var s := _alea.randf_range(0.65, 1.45) if rang == 0 else _alea.randf_range(1.1, 2.3)
			if _alea.randf() < 0.07: s *= 1.5
			var r := 20.45 + 1.0 * s + _alea.randf_range(0.0, 0.7) + rang * 2.8
			var couchee := _alea.randf() < 0.16
			var pente := _alea.randf_range(1.25, 1.75) if couchee else _alea.randf_range(0.0, 0.55) * _alea.randf_range(0.3, 1.0)
			var y := 0.35 * s if couchee else -s * _alea.randf_range(0.10, 0.75)
			var devant_mere := absf(wrapf(a, -180.0, 180.0)) < 9.0
			if devant_mere: s *= 0.6
			var sorte: int = _alea.randi() % 5
			if sorte == 4 and _alea.randf() < 0.5: sorte = 0
			_pose(sortes[sorte], bronze, Transform3D(_penche(pente, s), _ou(a, r, y)), r < 24.0)
			a += rad_to_deg((1.55 * s + _alea.randf_range(0.0, 0.8)) / r)
	var beffroi := _maillage("beffroi")
	for v in [[-41.0, 29.0, 1.05], [58.0, 31.0, 0.8], [118.0, 27.5, 1.0], [-112.0, 28.0, 0.75], [172.0, 31.0, 1.2], [-152.0, 27.0, 0.9]]:
		var p := _ou(v[0], v[1], -_alea.randf_range(0.4, 1.8))
		var b := Basis(Vector3.UP, atan2(-p.x, -p.z) + _alea.randf_range(-0.5, 0.5)) * Basis(Vector3.BACK, _alea.randf_range(-0.22, 0.22))
		_pose(beffroi, bois, Transform3D(b.scaled_local(Vector3.ONE * v[2]), p))
		# des cloches pendent ou gisent sous chaque beffroi
		_pose(sortes[_alea.randi() % 3], bronze, Transform3D(Basis(Vector3.UP, _alea.randf() * TAU).scaled_local(Vector3.ONE * 0.75), p + Vector3(0, 3.2 * v[2], 0) + b.x * _alea.randf_range(-0.8, 0.8)))
	var joug := _maillage("joug")
	for i in 16:
		var a := i * 22.5 + _alea.randf_range(-8.0, 8.0)
		var p := _ou(a, _alea.randf_range(20.9, 23.0), _alea.randf_range(0.2, 0.9))
		var b := Basis(Vector3.UP, _alea.randf() * TAU) * Basis(Vector3.BACK, _alea.randf_range(-0.9, 0.9)) * Basis(Vector3.RIGHT, _alea.randf_range(-0.5, 0.5))
		_pose(joug, bois, Transform3D(b.scaled_local(Vector3.ONE * _alea.randf_range(0.8, 1.3)), p))

# la cloche-mère, haute comme une maison, fendue, sur son berceau de madriers
func _batir_mere() -> void:
	var p := Vector3(-1.2, -0.6, -28.5)
	_pose(_maillage("mere"), _mat("bronze"), Transform3D(Basis(Vector3.BACK, 0.035).scaled(Vector3.ONE * 1.22), p))
	_pose(_maillage("mere_bois"), _mat("bois"), Transform3D(Basis().scaled(Vector3.ONE * 1.22), p + Vector3(0, 0.1, 0)))

func _essaim_libre(maille: Mesh, mat: Material, tr: Array[Transform3D]) -> void:
	if tr.is_empty(): return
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

# le cimetière : des centaines de cloches jusqu'à la brume, en amas et en rangs, et des charpentes
func _batir_loin() -> void:
	var bronze := _mat("bronze")
	var sortes := [_maillage("loin_a"), _maillage("loin_b")]
	var secteurs := {}
	var n := 0
	while n < 520:
		var a := _alea.randf_range(-180.0, 180.0)
		var r := 26.5 + pow(_alea.randf(), 1.5) * 120.0
		var p := _ou(a, r)
		if _relief.get_noise_2d(p.x * 6.0 + 200.0, p.z * 6.0) < -0.12 and r > 34.0: continue
		if Vector2(p.x + 1.2, p.z + 28.5).length() < 9.0: continue
		var s := _alea.randf_range(0.7, 1.9)
		if _alea.randf() < 0.05 and r > 38.0: s *= _alea.randf_range(2.0, 3.0)
		if absf(wrapf(a - 9.0, -180.0, 180.0)) < 8.0: s *= 0.6
		var pente := _alea.randf_range(1.2, 1.8) if _alea.randf() < 0.18 else _alea.randf_range(0.0, 0.6)
		var y := 0.3 * s if pente > 1.0 else -s * _alea.randf_range(0.1, 0.8)
		var cle := [int((a + 180.0) / 45.0), _alea.randi() % 2]
		if not secteurs.has(cle):
			var vide: Array[Transform3D] = []
			secteurs[cle] = vide
		secteurs[cle].append(Transform3D(_penche(pente, s), p + Vector3(0, y, 0)))
		n += 1
	for cle in secteurs: _essaim_libre(sortes[cle[1]], bronze, secteurs[cle])
	var beffroi := _maillage("beffroi")
	var bois := _mat("bois")
	for v in [[-19.0, 82.0, 1.7], [33.0, 96.0, 2.4], [-67.0, 52.0, 1.2], [88.0, 70.0, 1.5], [141.0, 56.0, 1.3], [-131.0, 66.0, 1.8], [178.0, 80.0, 2.2]]:
		var p := _ou(v[0], v[1], -0.5)
		_pose(beffroi, bois, Transform3D((Basis(Vector3.UP, _alea.randf() * TAU) * Basis(Vector3.BACK, _alea.randf_range(-0.12, 0.12))).scaled_local(Vector3.ONE * v[2]), p))

# dans l'arène : des éclats de bronze et de terre, plus serrés vers le bord ; rien de plus haut que la cheville
func _batir_debris() -> void:
	var tr: Array[Transform3D] = []
	for i in 260:
		var a := _alea.randf() * TAU
		var r := 20.6 * pow(_alea.randf(), 0.42)
		var s := _alea.randf_range(0.20, 0.55) * (0.6 + 0.9 * smoothstep(14.0, 20.0, r))
		if _alea.randf() < 0.3: r = _alea.randf_range(19.0, 21.0); s = _alea.randf_range(0.45, 0.9)
		tr.append(Transform3D(Basis(Vector3.UP, _alea.randf() * TAU).scaled_local(Vector3(s, s * _alea.randf_range(0.5, 1.0), s)), Vector3(sin(a) * r, 0.0, cos(a) * r)))
	_essaim_libre(_maillage("eclats"), _mat("bronze"), tr)

func _batir_petites() -> void:
	var support := _maillage("support")
	var cloche := _maillage("petite")
	var petit_joug := _maillage("petit_joug")
	var bois := _mat("bois")
	bois.set_shader_parameter("proche", 5.0)
	_trame.append(bois)
	for i in 3:
		var a := deg_to_rad(120.0 * i)
		var n := Node3D.new()
		n.position = Vector3(sin(a) * 11.0, 0.0, -cos(a) * 11.0)
		n.rotation.y = -a                       # de face pour qui vient du centre
		add_child(n)
		_pose(support, bois, Transform3D(), true, n)
		var pivot := Node3D.new()
		pivot.position.y = 1.50
		n.add_child(pivot)
		var m := _mat("bronze")
		m.set_shader_parameter("proche", 5.0)
		_trame.append(m)
		_pose(cloche, m, Transform3D(), true, pivot)
		_pose(petit_joug, bois, Transform3D(Basis(), Vector3(0, 1.50, 0)), false, n)
		petites.append(n)
		_pivots.append(pivot)
		_petit_mat.append(m)

# la crête : un bourrelet fin, et derrière lui un voile bas ; les deux circulaires
func _ruban() -> ArrayMesh:
	var bandes := [
		[0.0, [Vector2(0.175, 0.0), Vector2(0.135, 0.17), Vector2(0.075, 0.32), Vector2(0.0, 0.40), Vector2(-0.075, 0.32), Vector2(-0.135, 0.17), Vector2(-0.175, 0.0)]],
		[2.0, [Vector2(-0.12, 0.03), Vector2(-0.40, 0.17), Vector2(-0.70, 0.16), Vector2(-1.00, 0.09), Vector2(-1.32, 0.01)]]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var S := 360
	var base := 0
	for bande in bandes:
		var profil: Array = bande[1]
		var n := profil.size()
		for k in S + 1:
			for i in n:
				st.set_uv(Vector2(float(k) / S, bande[0] + float(i) / (n - 1)))
				st.add_vertex(Vector3(profil[i].x, profil[i].y, 0))
		for k in S:
			for i in n - 1:
				var a := base + k * n + i
				for v in [a, a + 1, a + n + 1, a, a + n + 1, a + n]: st.add_index(v)
		base += (S + 1) * n
	return st.commit()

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

func _batir_anneaux() -> void:
	var ruban := _ruban()
	var tesson := SurfaceTool.new()
	tesson.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in [Vector3(-1, -0.5, 0), Vector3(1.1, -0.3, 0.2), Vector3(0, 1.0, -0.2)]: tesson.add_vertex(p)
	var maille := tesson.commit()
	for k in NB_ANNEAUX:
		var mur := _mat("anneau")
		var mi := _pose(ruban, mur, Transform3D())
		mi.custom_aabb = AABB(Vector3(-60, -1, -60), Vector3(120, 4, 120))
		var me := _mat("eclats")
		var ec := _essaim(300, maille, me, func(i: int) -> Color: return Color((i + _alea.randf()) / 300.0, _alea.randf(), _alea.randf(), _alea.randf()))
		mi.visible = false
		ec.visible = false
		_anneaux.append({"id": 0, "vivant": false, "casse_en_cours": false, "mats": [mur, me], "noeuds": [mi, ec]})

func _batir_gerbes() -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	for k in 6:
		var g := _essaim(120, q, _mat("poussiere"), func(i: int) -> Color: return Color(_alea.randf(), _alea.randf(), _alea.randf(), 1.0 if i >= 108 else 0.0))
		g.visible = false
		_gerbes.append(g)

func _batir_air() -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	var a := _essaim(380, q, _mat("air"), func(_i: int) -> Color: return Color(_alea.randf(), _alea.randf(), _alea.randf(), _alea.randf()))
	a.custom_aabb = AABB(Vector3(-500, -50, -500), Vector3(1000, 120, 1000))
