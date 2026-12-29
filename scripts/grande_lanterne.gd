class_name GrandeLanterne
extends Node3D
# La Grande Lanterne, au sommet du monde : l'arène du Premier Veilleur.
# Positions reçues en coordonnées monde ; le nœud peut être posé n'importe où (sans rotation).
# Le nord (le brûleur éteint) est vers -z.

const RAYON := 23.0
const NB_ANNEAUX := 4
const R_LENTILLE := 29.5
const R_VITRE := 35.0

var soleil: DirectionalLight3D
var _contre: DirectionalLight3D
var heros_p := Vector3(0, 0, 999)
var boss_p := Vector3(0, 0, 999)

var _bruit: Texture2D
var _mats: Array[ShaderMaterial] = []
var _temps := 0.0
var _humeur := 0.0
var _aube := 0.0
var _env: Environment
var _ciel: ShaderMaterial
var _ciel_t := 0.0
var _sol: ShaderMaterial
var _anneaux: Array[Dictionary] = []
var _id := 0
var _ondes := PackedVector4Array()
var _onde_i := 0
var _gerbes: Array[MultiMeshInstance3D] = []
var _gerbe_i := 0
var _rai: ShaderMaterial
var _rai_noeud: MeshInstance3D
var _eclat: MeshInstance3D
var _lentilles: Array[Dictionary] = []      # a (angle atan2(x,z)), mat
var _touchee: ShaderMaterial
var _alea := RandomNumberGenerator.new()
var _allume := 0.0
var _tourne := 0.0

func _origine() -> Vector3: return global_position if is_inside_tree() else position

func _mat(nom: String) -> ShaderMaterial:
	if _bruit == null: _bruit = load("res://modeles/ronde/ronde_bruit.png")
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/lanterne_%s.gdshader" % nom)
	m.set_shader_parameter("bruit", _bruit)
	m.set_shader_parameter("humeur", _humeur)
	m.set_shader_parameter("aube", _aube)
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
	_env.ambient_light_color = Color(0.44, 0.49, 0.62)
	_env.ambient_light_energy = 0.50
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 1.15
	_env.tonemap_white = 4.0
	_env.fog_enabled = true
	_env.fog_mode = Environment.FOG_MODE_DEPTH
	_env.fog_depth_begin = 30.0
	_env.fog_depth_end = 140.0
	_env.fog_density = 0.6
	_env.fog_light_color = Color(0.022, 0.032, 0.058)
	_env.fog_sky_affect = 0.0
	return Poids.etalonner(_env, "lanterne")

# 0 : tout est éteint, froid ; 1 : les lentilles et les vitres prennent l'or blanc
func humeur(x: float) -> void:
	_humeur = clampf(x, 0.0, 1.0)
	_teinter()

# 0 à 1 : l'aube rose et or monte dehors
func aube(x: float) -> void:
	_aube = clampf(x, 0.0, 1.0)
	_teinter()

func _teinter() -> void:
	RenderingServer.global_shader_parameter_set("froid", _humeur * (1.0 - _aube))        # le héros se détache d'un trait de lune sur l'armure rouge
	for m in _mats:
		m.set_shader_parameter("humeur", _humeur)
		m.set_shader_parameter("aube", _aube)
	if _ciel:
		_ciel.set_shader_parameter("humeur", _humeur)
		_ciel.set_shader_parameter("aube", _aube)
	if soleil:
		soleil.light_color = Color(0.76, 0.84, 1.0).lerp(Color(1.0, 0.86, 0.62), _humeur).lerp(Color(1.0, 0.72, 0.56), _aube)
		soleil.light_energy = lerpf(lerpf(0.42, 1.60, _humeur), 1.1, _aube)
	if _contre:
		_contre.light_color = Color(0.60, 0.74, 1.0)
		_contre.light_energy = lerpf(1.4, 1.8, _humeur)
	if _env:
		_env.ambient_light_color = Color(0.44, 0.49, 0.62).lerp(Color(0.56, 0.52, 0.50), _humeur).lerp(Color(0.85, 0.56, 0.55), _aube)
		_env.tonemap_exposure = lerpf(1.15, 1.75, _humeur * (1.0 - _aube))
		_env.fog_light_color = Color(0.022, 0.032, 0.058).lerp(Color(0.026, 0.026, 0.034), _humeur).lerp(Color(0.60, 0.36, 0.30), _aube)

# ---------------------------------------------------------------- les anneaux d'ombre (comme la Fosse)
func anneau(p: Vector3, vitesse: float, rayon_max: float, force := 1.0) -> int:
	var a: Dictionary = _anneaux[0]
	for b in _anneaux:
		if not b.vivant and not b.casse_en_cours: a = b; break
		if b.id < a.id: a = b
	_id += 1
	var q := p - _origine()
	a.merge({"id": _id, "c": Vector3(q.x, 0, q.z), "r": 0.5, "v": vitesse, "max": rayon_max, "f": force, "vivant": true, "casse_en_cours": false, "casse_t": -1.0, "fin": 0.0}, true)
	var m: ShaderMaterial = a.mat
	m.set_shader_parameter("centre", a.c)
	m.set_shader_parameter("casse_t", -1.0)
	m.set_shader_parameter("rayon", a.r)
	m.set_shader_parameter("force", force)
	a.noeud.visible = true
	return _id

func rayon_anneau(id: int) -> float:
	for a in _anneaux:
		if a.id == id and a.vivant and a.r < a.max: return a.r
	return -1.0

func briser_anneau(id: int, p: Vector3) -> void:
	for a in _anneaux:
		if a.id != id or not a.vivant: continue
		var q: Vector3 = p - _origine() - a.c
		a.vivant = false
		a.casse_en_cours = true
		a.casse_t = 0.0
		a.mat.set_shader_parameter("casse_a", atan2(q.z, q.x))
		_gerbe(a.c + Vector3(q.x, 0, q.z).normalized() * a.r, Vector2.ZERO, 1.4)

func _anneaux_avancent(delta: float) -> void:
	var sol := PackedVector4Array()
	sol.resize(NB_ANNEAUX)
	for i in _anneaux.size():
		var a := _anneaux[i]
		if not a.vivant and not a.casse_en_cours:
			a.noeud.visible = false
			continue
		var force: float = a.f
		if a.vivant:
			a.r += a.v * delta
			if a.r >= a.max:
				a.fin += delta
				if a.fin > 0.35: a.vivant = false
			force = a.f * maxf(0.0, 1.0 - a.fin / 0.35)
		else:
			a.casse_t += delta
			if a.casse_t > 0.8: a.casse_en_cours = false
		a.mat.set_shader_parameter("rayon", a.r)
		a.mat.set_shader_parameter("force", force)
		a.mat.set_shader_parameter("casse_t", a.casse_t)
		sol[i] = Vector4(a.c.x, a.c.z, a.r, force if a.vivant else force * maxf(0.0, 1.0 - a.casse_t * 2.5))
	_sol.set_shader_parameter("anneaux", sol)

# ---------------------------------------------------------------- le phare
# de p jusqu'aux lentilles, direction (sin a, 0, cos a) ; à appeler à chaque image. 0 : rien ; 0,25 : un fil au sol ; 1 : plein
func phare(p: Vector3, angle: float, force: float) -> void:
	if _rai == null: return
	var q := p - _origine()
	if force > 0.001: _tourne = angle             # les ombres des montants suivent le rayon (sur la fonte seulement : le boss reste éclairé)
	var o := Vector2(q.x, q.z)
	var d := Vector2(sin(angle), cos(angle))
	var b := o.dot(d)
	var lon := -b + sqrt(maxf(b * b - o.length_squared() + R_LENTILLE * R_LENTILLE, 0.0))
	var rai := Vector4(o.x, o.y, lon, angle)
	for m in [_rai, _sol]:
		m.set_shader_parameter("rai", rai)
		m.set_shader_parameter("rai_force", force)
	_rai_noeud.visible = force > 0.28
	_eclat.visible = force > 0.4
	(_eclat.material_override as ShaderMaterial).set_shader_parameter("rai_force", force)
	var bout := o + d * lon
	_eclat.position = Vector3(bout.x, 0.55, bout.y)
	var touche: ShaderMaterial = null
	if force > 0.4:
		var an := atan2(bout.x, bout.y)
		for l in _lentilles:
			if absf(wrapf(an - l.a, -PI, PI)) < l.demi: touche = l.mat
	if _touchee and _touchee != touche: _touchee.set_shader_parameter("touche", 0.0)
	_touchee = touche
	if touche: touche.set_shader_parameter("touche", smoothstep(0.4, 0.95, force))
	else: _eclat.visible = _eclat.visible and true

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
	_gerbe(p - _origine(), s.normalized() if s.length() > 0.3 else Vector2.ZERO, clampf(force, 0.6, 2.0))

func repousser() -> void:
	for a in _anneaux:
		a.vivant = false
		a.casse_en_cours = false
		a.noeud.visible = false
	_ondes.fill(Vector4.ZERO)
	if _sol: _sol.set_shader_parameter("ondes", _ondes)
	for g in _gerbes: g.visible = false
	phare(_origine(), 0.0, 0.0)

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

func _process(delta: float) -> void:
	_temps += delta
	_allume = move_toward(_allume, _humeur, delta / 3.0 if _humeur > _allume else delta / 1.0)      # les pavés un par un
	_tourne += delta * 0.05 * _humeur
	var o := _origine()
	for m in _mats:
		m.set_shader_parameter("temps", _temps)
		m.set_shader_parameter("origine", o)
		m.set_shader_parameter("allume", _allume)
		m.set_shader_parameter("tourne", _tourne)
	_ciel_t -= delta
	if _ciel and _ciel_t <= 0.0:
		_ciel_t = 0.25
		_ciel.set_shader_parameter("temps", _temps)
	if _sol:
		var h := heros_p - o
		_sol.set_shader_parameter("heros", h if h.length() < 60.0 else Vector3(0, 0, 999))
		_anneaux_avancent(delta)

# ---------------------------------------------------------------- construction : tout est fait ici, sans modèle importé
class Forme:
	var st := SurfaceTool.new()
	var n := 0
	func _init() -> void: st.begin(Mesh.PRIMITIVE_TRIANGLES)
	func point(p: Vector3, nn: Vector3, mat: float, uv := Vector2.ZERO) -> void:
		st.set_color(Color(0, 1, mat)); st.set_normal(nn); st.set_uv(uv); st.add_vertex(p); n += 1
	func quad(a: int, b: int, c: int, d: int) -> void:
		for v in [a, b, c, a, c, d]: st.add_index(v)
	func boite(t: Transform3D, d: Vector3, mat: float) -> void:
		for face in [[Vector3.RIGHT, Vector3.UP, Vector3.BACK], [Vector3.LEFT, Vector3.UP, Vector3.FORWARD], [Vector3.UP, Vector3.BACK, Vector3.RIGHT],
				[Vector3.DOWN, Vector3.FORWARD, Vector3.RIGHT], [Vector3.BACK, Vector3.UP, Vector3.LEFT], [Vector3.FORWARD, Vector3.UP, Vector3.RIGHT]]:
			var b := n
			for s in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				point(t * ((face[0] + face[2] * s[0] + face[1] * s[1]) * d * 0.5), t.basis * face[0], mat)
			quad(b, b + 1, b + 2, b + 3)
	func tube(chemin: Array, rayons: Array, cotes: int, mat: float) -> void:
		var b := n
		var ref := Vector3.ZERO
		for i in chemin.size():
			var d: Vector3 = (chemin[mini(i + 1, chemin.size() - 1)] - chemin[maxi(i - 1, 0)]).normalized()
			if i == 0: ref = d.cross(Vector3.RIGHT if absf(d.x) < 0.8 else Vector3.UP).normalized()
			ref = (ref - d * ref.dot(d)).normalized()
			var c := d.cross(ref)
			for k in cotes:
				var a := TAU * k / cotes
				var u := ref * cos(a) + c * sin(a)
				point(chemin[i] + u * rayons[i], u, mat)
		for i in chemin.size() - 1:
			for k in cotes:
				var x := b + i * cotes + k
				var y := b + i * cotes + (k + 1) % cotes
				quad(x, y, y + cotes, x + cotes)
	# profil : [rayon, hauteur, matière] ; tourné autour de l'axe
	func tour(profil: Array, seg: int, centre := Vector3.ZERO) -> void:
		var m := profil.size()
		for k in m - 1:                                        # arêtes vives : chaque bande a ses sommets
			var p: Array = profil[k]
			var q: Array = profil[k + 1]
			var pente := Vector2(q[1] - p[1], p[0] - q[0]).normalized()
			var b := n
			for i in seg + 1:
				var a := TAU * i / seg
				var d := Vector3(sin(a), 0, cos(a))
				var nn := d * pente.x + Vector3.UP * pente.y
				point(centre + d * p[0] + Vector3(0, p[1], 0), nn, p[2])
				point(centre + d * q[0] + Vector3(0, q[1], 0), nn, p[2])
			for i in seg:
				var x := b + i * 2
				quad(x, x + 2, x + 3, x + 1)

func _pose(mesh: Mesh, mat: Material, t: Transform3D, ombre := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.transform = t
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi

func _dir(a: float) -> Vector3: return Vector3(sin(a), 0, cos(a))      # a = 0 vers +z (le sud), PI vers le nord

func batir() -> void:
	_alea.seed = 41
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
	soleil.basis = Basis.looking_at(-Vector3(0.465, 0.667, 0.582), Vector3.UP)
	soleil.shadow_enabled = true
	soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	soleil.directional_shadow_max_distance = 40.0
	soleil.shadow_blur = 1.2
	add_child(soleil)

	_contre = DirectionalLight3D.new()                  # le liseré des combattants : la lune à contre-jour
	_contre.basis = Basis.looking_at(-Vector3(-0.51, 0.40, -0.76), Vector3.UP)
	_contre.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_contre.light_color = Color(0.60, 0.74, 1.0)
	_contre.light_energy = 0.9
	_contre.light_cull_mask = 1                        # pas le sol (couche 2)
	add_child(_contre)

	_batir_sol()
	_batir_lentilles()
	_batir_charpente()
	_batir_bruleur()
	_batir_plafond()
	_batir_eclats_sol()
	_batir_neige()
	_batir_effets()
	_teinter()

func _batir_sol() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rayons := [0.0, 8.0, 16.0, 24.0, R_VITRE + 0.3]
	var S := 96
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
	_pose(st.commit(), _sol, Transform3D()).layers = 2

# un panneau courbe : arc de rayon R_LENTILLE, et son sertissage de cuivre
func _batir_lentilles() -> void:
	var cuivre := Forme.new()
	#          angle en degrés (180 = nord), hauteur, hauteur cassée (0 = entier)
	var panneaux := [[0, 11.0, 0.0], [23, 13.5, 0.0], [46, 9.5, 5.0], [69, 12.0, 0.0], [92, 14.0, 0.0], [115, 10.0, 0.0], [138, 12.5, 7.5],
			[222, 13.0, 0.0], [245, 9.0, 0.0], [268, 12.0, 4.0], [291, 14.0, 0.0], [314, 10.5, 0.0], [337, 12.5, 8.0], [160, 9.0, 3.5]]
	var demi := deg_to_rad(8.6)
	for v in panneaux:
		var a := deg_to_rad(float(v[0]))
		var h: float = v[1]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 13:
			var u := i / 12.0
			var an := a - demi + 2.0 * demi * u
			var bombe := R_LENTILLE + 0.9 * (1.0 - cos((u - 0.5) * PI))      # le panneau se creuse vers la salle
			for y in [0.0, 1.0]:
				st.set_normal(-_dir(an))
				st.set_uv(Vector2(u, y))
				st.add_vertex(_dir(an) * bombe + Vector3(0, 0.9 + y * h, 0))
		for i in 12:
			var b := i * 2
			for k in [b, b + 2, b + 3, b, b + 3, b + 1]: st.add_index(k)
		var m := _mat("lentille")
		m.set_shader_parameter("haut", h)
		m.set_shader_parameter("large", 2.0 * demi * R_LENTILLE)
		m.set_shader_parameter("casse", v[2])
		m.set_shader_parameter("graine", float(v[0]) * 0.0131)
		var mi := _pose(st.commit(), m, Transform3D())
		mi.sorting_offset = 2.0
		_lentilles.append({"a": wrapf(a, -PI, PI), "demi": demi, "mat": m})
		var casse: float = v[2]
		var hm := casse if casse > 0.0 else h
		# le sertissage : deux montants, des traverses cintrées, un socle
		for s in [-1.0, 1.0]:
			var an: float = a + s * demi
			var bord := R_LENTILLE + 0.9 * (1.0 - cos(0.5 * PI))
			var haut_m: float = h + 0.9 if casse == 0.0 or s < 0.0 else casse + 2.0
			cuivre.boite(Transform3D(Basis(Vector3.UP, an), _dir(an) * (bord - 0.1) + Vector3(0, haut_m * 0.5, 0)), Vector3(0.28, haut_m, 0.34), 0.0)
		for y in [0.0, 0.33, 0.66, 1.0]:
			var yy: float = 0.9 + y * h
			if casse > 0.0 and y * h > hm: continue
			var pts: Array = []
			var rr: Array = []
			for i in 9:
				var u := i / 8.0
				var an := a - demi + 2.0 * demi * u
				pts.append(_dir(an) * (R_LENTILLE + 0.9 * (1.0 - cos((u - 0.5) * PI)) - 0.12) + Vector3(0, yy, 0))
				rr.append(0.11 if y > 0.0 and y < 1.0 else 0.17)
			cuivre.tube(pts, rr, 6, 0.0)
		cuivre.boite(Transform3D(Basis(Vector3.UP, a), _dir(a) * (R_LENTILLE + 0.2) + Vector3(0, 0.45, 0)), Vector3(2.0 * demi * R_LENTILLE + 0.3, 0.9, 0.9), 0.5)
	_pose(cuivre.st.commit(), _mat("metal"), Transform3D())

# les montants de cuivre, les vitres, la corniche
func _batir_charpente() -> void:
	var f := Forme.new()
	for k in 16:
		var a := TAU * (k + 0.5) / 16
		var d := _dir(a)
		f.tube([d * 33.8, d * 33.8 + Vector3(0, 10, 0), d * 33.8 + Vector3(0, 20, 0), d * 32.0 + Vector3(0, 24.5, 0)], [0.62, 0.50, 0.46, 0.40], 8, 0.0)
		for y in [0.3, 7.0, 14.0, 20.0]:
			f.boite(Transform3D(Basis(Vector3.UP, a), d * 33.8 + Vector3(0, y, 0)), Vector3(1.5, 0.6, 1.5), 0.0)
	f.tour([[34.4, 20.0, 0.0], [32.6, 20.3, 0.0], [32.6, 21.2, 0.5], [33.4, 21.5, 0.0], [31.8, 22.2, 0.0], [32.4, 23.0, 0.5], [35.5, 23.0, 0.5]], 64)
	f.tour([[R_VITRE - 1.4, 0.0, 0.5], [R_VITRE - 1.4, 0.55, 0.0], [R_VITRE - 0.4, 0.75, 0.0], [R_VITRE, 0.75, 0.5]], 64)
	_pose(f.st.commit(), _mat("metal"), Transform3D())
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var S := 64
	for i in S + 1:
		var a := TAU * i / S
		for y in [0.0, 21.0]:
			st.add_vertex(_dir(a) * R_VITRE + Vector3(0, y, 0))
	for i in S:
		var b := i * 2
		for v in [b, b + 1, b + 3, b, b + 3, b + 2]: st.add_index(v)
	_pose(st.commit(), _mat("vitre"), Transform3D()).sorting_offset = -5.0

# le brûleur éteint, grand comme une maison basse, au nord, hors de l'aire de combat
func _batir_bruleur() -> void:
	var f := Forme.new()
	var c := Vector3(0, 0, -29.0)
	f.tour([[4.3, 0.0, 0.5], [4.3, 0.7, 0.0], [3.9, 0.95, 0.5], [3.5, 1.1, 0.5], [3.5, 2.6, 0.0], [3.9, 2.8, 0.0], [3.9, 3.2, 0.0], [3.0, 3.6, 0.5], [1.6, 3.9, 0.5],
			[1.4, 4.8, 0.0], [2.6, 5.2, 0.0], [2.9, 5.9, 0.5], [2.4, 6.0, 0.5], [2.0, 5.6, 0.5], [0.7, 5.5, 0.0], [0.6, 6.2, 0.0]], 40, c)
	f.tour([[0.55, 6.2, 1.0], [0.62, 6.7, 1.0], [0.45, 7.3, 1.0], [0.55, 7.7, 1.0], [0.05, 8.0, 1.0]], 14, c)      # la mèche noire
	for k in 3:
		f.tour([[1.2 - k * 0.2, 5.6, 0.5], [1.25 - k * 0.2, 5.75, 0.5]], 24, c)
	for k in 8:
		var a := TAU * (k + 0.5) / 8
		var d := _dir(a)
		f.tube([c + d * 4.6, c + d * 4.9 + Vector3(0, 2.4, 0), c + d * 3.9 + Vector3(0, 5.4, 0), c + d * 2.7 + Vector3(0, 5.9, 0)], [0.34, 0.24, 0.18, 0.14], 7, 0.0)
		f.boite(Transform3D(Basis(Vector3.UP, a), c + d * 4.6 + Vector3(0, 0.25, 0)), Vector3(1.0, 0.5, 1.0), 0.0)
		f.boite(Transform3D(Basis(Vector3.UP, a), c + d * 3.52 + Vector3(0, 1.85, 0)), Vector3(1.1, 1.0, 0.1), 1.0)   # les trappes
	for s in [-1.0, 1.0]:                                       # les conduites d'huile
		f.tube([c + Vector3(s * 3.4, 1.4, 0.5), c + Vector3(s * 6.0, 1.4, 0.5), c + Vector3(s * 6.6, 0.3, 0.5)], [0.3, 0.3, 0.3], 8, 0.0)
		f.tour([[1.2, 0.0, 0.0], [1.3, 0.3, 0.0], [1.15, 2.2, 0.0], [0.3, 2.7, 0.0], [0.05, 2.75, 0.0]], 16, c + Vector3(s * 7.6, 0, 0.6))
	_pose(f.st.commit(), _mat("metal"), Transform3D())

# la coupole de cuivre, ouverte au centre ; la lentille morte pendue à ses chaînes
func _batir_plafond() -> void:
	var f := Forme.new()
	f.tour([[35.5, 23.0, 0.0], [32.0, 28.0, 0.5], [26.0, 33.0, 0.0], [18.0, 36.5, 0.5], [11.0, 38.5, 0.0], [10.0, 39.2, 0.0], [9.4, 38.0, 0.0]], 64)
	for k in 24:
		var d := _dir(TAU * k / 24)
		f.tube([d * 35.0 + Vector3(0, 23, 0), d * 31.6 + Vector3(0, 27.7, 0), d * 25.8 + Vector3(0, 32.7, 0), d * 17.9 + Vector3(0, 36.2, 0), d * 10.2 + Vector3(0, 38.4, 0)], [0.45, 0.4, 0.35, 0.3, 0.28], 6, 0.0)
	# la monture de la lentille centrale, très haut au-dessus du combat
	for y in [[18.0, 2.6], [20.0, 4.3], [22.2, 4.6], [24.4, 3.4], [25.8, 1.4]]:
		var pts: Array = []
		var rr: Array = []
		for i in 33:
			pts.append(_dir(TAU * i / 32) * y[1] + Vector3(0, y[0], 0))
			rr.append(0.16)
		f.tube(pts, rr, 6, 0.0)
	for k in 8:
		var d := _dir(TAU * k / 8)
		f.tube([d * 2.6 + Vector3(0, 18, 0), d * 4.3 + Vector3(0, 20, 0), d * 4.6 + Vector3(0, 22.2, 0), d * 3.4 + Vector3(0, 24.4, 0), d * 1.4 + Vector3(0, 25.8, 0)], [0.14, 0.14, 0.14, 0.14, 0.14], 6, 0.0)
	f.tour([[1.5, 25.8, 0.0], [1.7, 26.4, 0.5], [0.3, 27.2, 0.0]], 16)
	f.tour([[0.05, 17.2, 0.0], [0.5, 17.7, 0.0], [0.2, 18.2, 0.0]], 12)
	_pose(f.st.commit(), _mat("metal"), Transform3D())
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prof := [[2.6, 18.0], [4.3, 20.0], [4.6, 22.2], [3.4, 24.4], [1.4, 25.8]]
	var S := 32
	for j in prof.size():
		for i in S + 1:
			var d := _dir(TAU * i / S)
			st.set_normal(-d)
			st.set_uv(Vector2(float(i) / S, (prof[j][1] - 18.0) / 7.8))
			st.add_vertex(d * prof[j][0] + Vector3(0, prof[j][1], 0))
	for j in prof.size() - 1:
		for i in S:
			var a := j * (S + 1) + i
			for v in [a, a + S + 1, a + S + 2, a, a + S + 2, a + 1]: st.add_index(v)
	var m := _mat("lentille")
	m.set_shader_parameter("haut", 7.8)
	m.set_shader_parameter("large", 26.0)
	_pose(st.commit(), m, Transform3D())
	m.set_shader_parameter("foyer", 1.0)
	var chaine: Node = load("res://modeles/fonderie/chaine.glb").instantiate()
	var maille: Mesh = (chaine.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	chaine.free()
	var fer := _mat("metal")
	fer.set_shader_parameter("force_mat", 0.5)
	for k in 4:
		var d := _dir(TAU * (k + 0.5) / 4)
		var haut := Vector3(d.x * 9.6, 39.0, d.z * 9.6)
		var bas := Vector3(d.x * 4.5, 22.2, d.z * 4.5)
		var y := (haut - bas).normalized()
		var x := y.cross(Vector3.BACK).normalized()
		var lon := (haut - bas).length()
		_pose(maille, fer, Transform3D(Basis(x * 3.0, y * (lon / 6.0), x.cross(y) * 3.0), haut))
	for v in [[0.9, 27.0, 15.0], [2.5, 29.0, 19.0], [4.1, 28.0, 13.0], [5.4, 26.5, 17.0]]:       # des chaînes perdues, loin du combat
		_pose(maille, fer, Transform3D(Basis().scaled(Vector3(2.2, v[2] / 6.0, 2.2)), _dir(v[0]) * v[1] + Vector3(0, 30, 0)))

# le verre tombé : au pied des panneaux, et quelques paillettes plates dans la salle
func _batir_eclats_sol() -> void:
	var f := Forme.new()
	for p in [Vector3(-0.6, 0.0, -0.3), Vector3(0.7, 0.0, -0.2), Vector3(0.05, 0.14, 0.75)]:
		f.point(p, Vector3(0.1, 1, 0.2).normalized(), 0.0, Vector2(0.5 + p.x * 0.6, 0.4 + p.z * 0.4))
	for k in 3: f.st.add_index(k)
	var maille := f.st.commit()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = maille
	mm.instance_count = 260
	for i in 260:
		var a := _alea.randf() * TAU
		var r := _alea.randf_range(23.8, 29.0)
		var s := _alea.randf_range(0.15, 0.75)
		if i < 60:
			r = _alea.randf_range(8.0, 23.0)
			s = _alea.randf_range(0.04, 0.12)
		elif i % 17 == 0: s *= 2.2
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, _alea.randf() * TAU).scaled_local(Vector3(s, s * (1.6 if r > 24.5 else 0.25), s)), _dir(a) * r + Vector3(0, 0.01, 0)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var m := _mat("lentille")
	m.set_shader_parameter("haut", 1.0)
	m.set_shader_parameter("large", 1.0)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

# le vent et la neige qui entrent par les trois trouées ; ils meurent bien avant l'aire du combat rapproché
func _batir_neige() -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	var k := 0
	for a in [-2.70, 3.02, 1.05]:
		var n := _essaim(260, q, _mat("neige"), func(_i: int) -> Color: return Color(_alea.randf(), _alea.randf(), _alea.randf(), _alea.randf()))
		n.position = _dir(a) * R_VITRE + Vector3(0, 9.0 if k == 1 else 4.5, 0)
		n.custom_aabb = AABB(Vector3(-20, -10, -20), Vector3(40, 20, 40))
		k += 1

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
	mi.custom_aabb = AABB(Vector3(-10, -5, -10), Vector3(20, 16, 20))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	return mi

func _ruban() -> ArrayMesh:
	var bandes := [
		[0.0, [Vector2(0.175, 0.0), Vector2(0.135, 0.20), Vector2(0.075, 0.36), Vector2(0.0, 0.46), Vector2(-0.075, 0.36), Vector2(-0.135, 0.20), Vector2(-0.175, 0.0)]],
		[2.0, [Vector2(-0.12, 0.03), Vector2(-0.40, 0.20), Vector2(-0.75, 0.18), Vector2(-1.10, 0.10), Vector2(-1.50, 0.01)]]]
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

func _batir_effets() -> void:
	var ruban := _ruban()
	for k in NB_ANNEAUX:
		var m := _mat("anneau")
		var mi := _pose(ruban, m, Transform3D())
		mi.custom_aabb = AABB(Vector3(-60, -1, -60), Vector3(120, 4, 120))
		mi.visible = false
		_anneaux.append({"id": 0, "vivant": false, "casse_en_cours": false, "mat": m, "noeud": mi})
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 40
	for couche in 2:
		for i in n + 1:
			for j in 2:
				st.set_uv(Vector2(float(i) / n, j))
				st.set_uv2(Vector2(couche, 0))
				st.add_vertex(Vector3(float(i) / n, j - 0.5, 0))
		for i in n:
			var b := couche * (n + 1) * 2 + i * 2
			for v in [b, b + 1, b + 3, b, b + 3, b + 2]: st.add_index(v)
	_rai = _mat("rai")
	_rai_noeud = _pose(st.commit(), _rai, Transform3D())
	_rai_noeud.custom_aabb = AABB(Vector3(-60, -1, -60), Vector3(120, 4, 120))
	_rai_noeud.visible = false
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	_eclat = _pose(q, _mat("eclat"), Transform3D())
	_eclat.custom_aabb = AABB(Vector3(-5, -5, -5), Vector3(10, 10, 10))
	_eclat.visible = false
	for k in 6:
		var g := _essaim(70, q, _mat("gerbe"), func(i: int) -> Color: return Color(_alea.randf(), _alea.randf(), _alea.randf(), 1.0 if i >= 26 else 0.0))
		g.visible = false
		_gerbes.append(g)
