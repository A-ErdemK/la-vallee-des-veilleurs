class_name Champ
extends Node3D
# Le champ sans fin : l'arène du Grand Faucheur. Blé blanc jusqu'à l'horizon, coupé par chaque coup.
# Toutes les positions reçues et rendues sont en coordonnées monde ; le nœud peut être posé n'importe où (sans rotation).

const RAYON := 23.0
const CARTE := 46.0            # la carte de coupe couvre [-23, 23]
const N := 256
const PERCHE := Vector3(0.0, 0.0, -1.6)

var soleil: DirectionalLight3D
var heros_p := Vector3(0, 0, 999): set = _set_heros
var boss_p := Vector3(0, 0, 999): set = _set_boss

var _bruit: Texture2D
var _mats: Array[ShaderMaterial] = []
var _temps := 0.0
var _humeur := 0.0
var _env: Environment
var _ciel: ShaderMaterial
var _ciel_t := 0.0
var _eclair_dans := 4.0
var _eclair_age := 9.0
var _coupe: Image
var _couche: Image
var _coupe_tex: ImageTexture
var _couche_tex: ImageTexture
var _coupe_sale := false
var _couche_sale := false
var _ondes := PackedVector4Array()
var _onde_i := 0
var _ble_mat: ShaderMaterial
var _gerbes: Array[MultiMeshInstance3D] = []
var _gerbe_i := 0
var _derniere_gerbe := -9.0
var _oiseaux: MultiMeshInstance3D
var _perche_haut: MeshInstance3D
var _perche_bas: MeshInstance3D
var _perche_debout := true
var _alea := RandomNumberGenerator.new()
var _sol_bruit := FastNoiseLite.new()

func _origine() -> Vector3: return global_position if is_inside_tree() else position
func _local(p: Vector3) -> Vector3: return p - _origine()
func _set_heros(p: Vector3) -> void: heros_p = p
func _set_boss(p: Vector3) -> void: boss_p = p

func _mat(nom: String) -> ShaderMaterial:
	if _bruit == null: _bruit = load("res://textures/champ_bruit.png")
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/champ_%s.gdshader" % nom)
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
	_mats.erase(_ciel)              # le ciel bouge lentement : on ne le redessine que quelques fois par seconde
	sky.sky_material = _ciel
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.36, 0.43, 0.58)
	_env.ambient_light_energy = 0.70
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 1.0
	_env.tonemap_white = 4.0
	_env.fog_enabled = true                  # la brume ne commence qu'après 25 m
	_env.fog_mode = Environment.FOG_MODE_DEPTH
	_env.fog_depth_begin = 25.0
	_env.fog_depth_end = 520.0
	_env.fog_depth_curve = 0.8
	_env.fog_density = 0.82
	_env.fog_light_color = Color(0.20, 0.24, 0.30)
	_env.fog_sky_affect = 0.0
	return Poids.etalonner(_env, "champ")

# 0 → 1 : le vent se lève, le ciel se couvre, le blé se couche
func humeur(u: float) -> void:
	_humeur = clampf(u, 0.0, 1.0)
	for m in _mats: m.set_shader_parameter("humeur", _humeur)
	if _ciel: _ciel.set_shader_parameter("humeur", _humeur)
	if soleil:
		soleil.light_energy = lerpf(1.7, 0.95, _humeur)
		soleil.light_color = Color(1.0, 0.86, 0.62).lerp(Color(0.55, 0.66, 1.0), _humeur)
	if _env:
		_env.fog_light_color = Color(0.20, 0.24, 0.30).lerp(Color(0.055, 0.080, 0.150), _humeur)
		_env.ambient_light_energy = lerpf(0.70, 0.62, _humeur)

func tombe_la_nuit() -> void:                                              # un éclair, et le jour s'en va derrière lui
	_eclair_age = 0.0; var tw := create_tween(); tw.tween_method(humeur, _humeur, 1.0, 1.9).set_trans(Tween.TRANS_SINE)

# les éclairs lointains, muets et rares, quand l'orage est là
func _orage(delta: float) -> void:
	_eclair_age += delta
	if _humeur > 0.7:
		_eclair_dans -= delta
		if _eclair_dans <= 0.0:
			_eclair_dans = _alea.randf_range(5.0, 13.0)
			_eclair_age = 0.0
			if _ciel: _ciel.set_shader_parameter("eclair_az", _alea.randf_range(-2.8, 2.8))
	var e := 0.0
	if _eclair_age < 0.5 and _humeur > 0.02: e = maxf(0.0, 1.0 - _eclair_age * 9.0) + maxf(0.0, 1.0 - absf(_eclair_age - 0.22) * 8.0) * 0.7
	for m in _mats: m.set_shader_parameter("eclair", e)
	_ciel_t -= delta
	if _ciel and (_ciel_t <= 0.0 or _eclair_age < 0.6):
		_ciel_t = 0.25
		_ciel.set_shader_parameter("temps", _temps)
		_ciel.set_shader_parameter("eclair", e)

# le bord de l'arène : jamais un cercle
func _bord(a: float) -> float:
	return 24.0 + sin(a * 3.0 + 1.0) * 0.55 + sin(a * 5.0 + 2.6) * 0.40 + sin(a * 11.0) * 0.20

# le relief du sol, en coordonnées du champ
func _sol_y(x: float, z: float) -> float:
	var r := sqrt(x * x + z * z)
	var d := r - _bord(atan2(x, z))
	var y := 0.0
	if d > 0.0 and d < 1.6: y = -0.45 * sin(PI * d / 1.6)                                  # le fossé
	elif d >= 1.6 and d < 3.8: y = 0.42 * sin(PI * (d - 1.6) / 2.2) * (0.8 + 0.3 * _sol_bruit.get_noise_2d(x * 9.0, z * 9.0))   # le talus
	if r > 40.0:
		var loin := smoothstep(40.0, 130.0, r)
		y += (_sol_bruit.get_noise_2d(x, z) * 13.0 + _sol_bruit.get_noise_2d(x * 2.2 + 80.0, z * 2.2) * 1.6 + loin * 3.5) * loin
		y += smoothstep(130.0, 500.0, r) * 9.0 * (0.6 + _sol_bruit.get_noise_2d(x * 0.6, z * 0.6 + 300.0))
		var da := wrapf(atan2(x, -z) + 0.22, -PI, PI)
		y = minf(y, lerpf(y, y * 0.22, exp(-da * da * 4.0)))                           # la plaine s'ouvre sous la déchirure
	return y

# hauteur du blé à cet endroit : 0 (ras) à 1 (debout). Instantané.
func hauteur(p: Vector3) -> float:
	var q := _local(p)
	if q.x * q.x + q.z * q.z > 24.0 * 24.0: return 0.0 if q.x * q.x + q.z * q.z < 27.0 * 27.0 else 1.0
	var i := clampi(int((q.x / CARTE + 0.5) * N), 0, N - 1)
	var j := clampi(int((q.z / CARTE + 0.5) * N), 0, N - 1)
	if _coupe.get_pixel(i, j).r < 0.5: return 0.0
	return 1.0 - 0.75 * _couche.get_pixel(i, j).r

# remplit un disque de la carte, ligne par ligne, au bord un peu irrégulier ; dit s'il restait du blé debout
func _disque(img: Image, q: Vector3, r: float, c: Color) -> bool:
	var k := N / CARTE
	var cx := (q.x + CARTE * 0.5) * k
	var cz := (q.z + CARTE * 0.5) * k
	var cr := r * k
	var neuf := false
	for s in [Vector2(0, 0), Vector2(0.7, 0), Vector2(-0.7, 0), Vector2(0, 0.7), Vector2(0, -0.7)]:
		var a := int(cx + s.x * cr)
		var b := int(cz + s.y * cr)
		if a >= 0 and b >= 0 and a < N and b < N and img.get_pixel(a, b).r > 0.5: neuf = true
	for j in range(maxi(int(cz - cr), 0), mini(int(cz + cr) + 1, N)):
		var dz := j + 0.5 - cz
		var h2 := cr * cr - dz * dz
		if h2 <= 0.0: continue
		var w := sqrt(h2) + float((j * 37 + int(cx) * 13) % 5 - 2) * 0.45
		var x0 := maxi(int(cx - w), 0)
		var x1 := mini(int(cx + w), N - 1)
		if x1 >= x0: img.fill_rect(Rect2i(x0, j, x1 - x0 + 1, 1), c)
	return neuf

# un coup de faux : le blé tombe dans le disque, du côté gauche du faucheur. Presque gratuit.
func couper_disque(p: Vector3, r: float) -> void:
	var q := _local(p)
	if _perche_debout and r > 5.0 and Vector2(q.x - PERCHE.x, q.z - PERCHE.z).length() < r: _briser_perche()
	if q.x * q.x + q.z * q.z > (RAYON + 2.0 + r) * (RAYON + 2.0 + r): return
	var b := _local(boss_p)
	var d := Vector2(q.x - b.x, q.z - b.z)
	if d.length_squared() < 0.04 or boss_p.z > 900.0: d = Vector2(0, 1)
	var gauche := Vector2(d.y, -d.x).normalized()
	var ang := fposmod(atan2(gauche.x, gauche.y), TAU) / TAU
	if _disque(_coupe, q, r, Color(0.0, ang, 0.0)):
		_coupe_sale = true
		if _temps - _derniere_gerbe > 0.07:
			_derniere_gerbe = _temps
			_gerbe(q, gauche, clampf(r * 0.45, 0.6, 1.8))

# le blé se couche sous les pas du géant
func coucher(p: Vector3, r: float) -> void:
	_disque(_couche, _local(p), r, Color(1, 1, 1))
	_couche_sale = true

# tout repousse et la perche se redresse (nouvel essai)
func repousser() -> void:
	_coupe.fill(Color(1, 0, 0)); _couche.fill(Color(0, 0, 0))
	_coupe_sale = true; _couche_sale = true
	_perche_debout = true
	_derniere_gerbe = -9.0
	for g in _gerbes: g.visible = false
	if _oiseaux: _oiseaux.visible = false
	if _perche_haut: _perche_haut.visible = true; _perche_haut.transform = Transform3D(Basis(), PERCHE + Vector3(0, 1.7, 0)); _perche_bas.transform = Transform3D(Basis(), PERCHE)

func onde(p: Vector3, force: float) -> void:
	var q := _local(p)
	_ondes[_onde_i] = Vector4(q.x, q.z, _temps, force)
	_onde_i = (_onde_i + 1) % 4
	_ble_mat.set_shader_parameter("ondes", _ondes)

func eclabousser(p: Vector3, dir: Vector3, force: float) -> void:
	var s := Vector2(dir.x, dir.z)
	_gerbe(_local(p), s.normalized() if s.length() > 0.3 else Vector2.ZERO, clampf(force, 0.6, 1.8))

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

func envol(p: Vector3) -> void:
	_oiseaux.position = _local(p)
	(_oiseaux.material_override as ShaderMaterial).set_shader_parameter("t0", _temps)
	_oiseaux.visible = true

func _briser_perche() -> void:
	_perche_debout = false; _perche_bas.transform = Transform3D(Basis.from_scale(Vector3(1.0, 0.24, 1.0)), PERCHE)      # il ne reste qu'une souche au ras du chaume : rien ne gêne le combat
	_gerbe(PERCHE + Vector3(0, 1.5, 0), Vector2.ZERO, 1.1)
	var depart := _perche_haut.transform
	var t := create_tween()
	t.tween_method(func(u: float) -> void:
		var bas := Basis(Vector3(1.0, 0.0, 0.25).normalized(), u * u * 1.50)          # elle bascule vers l'avant, puis touche terre
		_perche_haut.transform = Transform3D(bas * depart.basis, depart.origin.lerp(PERCHE + Vector3(-5.5, 0.28, -6.5), u) + Vector3.UP * 2.2 * u * (1.0 - u)), 0.0, 1.0, 1.0)
	t.tween_interval(1.4); t.tween_property(_perche_haut, "position:y", -1.6, 2.2); t.parallel().tween_property(_perche_bas, "position:y", -1.2, 2.2); t.tween_callback(func() -> void: _perche_haut.visible = _perche_debout)      # puis le chaume l'avale

func _process(delta: float) -> void:
	_temps += delta
	_orage(delta)
	var o := _origine()
	for m in _mats:
		m.set_shader_parameter("temps", _temps)
		m.set_shader_parameter("origine", o)
	if _ble_mat:
		_ble_mat.set_shader_parameter("heros_p", heros_p - o if heros_p.z < 900.0 else Vector3(0, 0, 999))
		_ble_mat.set_shader_parameter("boss_p", boss_p - o if boss_p.z < 900.0 else Vector3(0, 0, 999))
	if _coupe_sale:
		_coupe_tex.update(_coupe); _coupe_sale = false
	if _couche_sale:
		_couche_tex.update(_couche); _couche_sale = false

# ---------------------------------------------------------------- construction
func batir() -> void:
	_alea.seed = 7
	_sol_bruit.seed = 3
	_sol_bruit.frequency = 0.011
	_sol_bruit.fractal_octaves = 2
	_coupe = Image.create(N, N, false, Image.FORMAT_RG8); _coupe.fill(Color(1, 0, 0))
	_couche = Image.create(N, N, false, Image.FORMAT_R8); _couche.fill(Color(0, 0, 0))
	_coupe_tex = ImageTexture.create_from_image(_coupe)
	_couche_tex = ImageTexture.create_from_image(_couche)
	_ondes.resize(4)

	var corps := StaticBody3D.new()
	var forme := CollisionShape3D.new()
	var boite := BoxShape3D.new()
	boite.size = Vector3(80, 1, 80)
	forme.shape = boite
	forme.position.y = -0.5
	corps.add_child(forme)
	corps.collision_layer = 1
	add_child(corps)

	soleil = DirectionalLight3D.new()
	soleil.basis = Basis.looking_at(-Vector3(-0.2347, 0.2419, -0.9413), Vector3.UP)
	soleil.light_color = Color(1.0, 0.965, 0.91)
	soleil.light_energy = 1.25
	soleil.shadow_enabled = true
	soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	soleil.directional_shadow_max_distance = 40.0
	soleil.shadow_blur = 2.0
	add_child(soleil)

	_batir_sol()
	_batir_ble()
	_batir_coquelicots()
	_batir_decor()
	_batir_cloture()
	_batir_lointain()
	_batir_gerbes()
	_batir_air()
	_batir_oiseaux()
	humeur(_humeur)

func _pose(mesh: Mesh, mat: Material, t: Transform3D, ombre := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.transform = t
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi

func _batir_sol() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rayons: Array[float] = [0.0]
	var r := 0.0
	while r < 900.0:
		r += 2.0 if r < 20.0 else (0.4 if r < 29.0 else maxf(1.0, r * 0.07))
		rayons.append(r)
	var S := 192
	for i in rayons.size():
		for k in S:
			var a := TAU * k / S
			var x := sin(a) * rayons[i]
			var z := cos(a) * rayons[i]
			var d := rayons[i] - _bord(a)
			st.set_color(Color(1.0 if d > -0.2 else 0.0, clampf(1.0 - absf(d - 1.7) / 2.0, 0.0, 1.0), 0.0))
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(x, _sol_y(x, z), z))
	for i in rayons.size() - 1:
		for k in S:
			var a := i * S + k
			var b := i * S + (k + 1) % S
			for v in [a, b + S, a + S, a, b, b + S]: st.add_index(v)
	st.generate_normals()
	var m := _mat("sol")
	m.set_shader_parameter("coupe", _coupe_tex)
	m.set_shader_parameter("coupe_net", _coupe_tex)
	_pose(st.commit(), m, Transform3D())

# ---------------------------------------------------------------- le blé
func _sommet(st: SurfaceTool, p: Vector3, pied: Vector2, h: float, partie: float, teinte: Color) -> void:
	st.set_color(teinte)
	st.set_uv(Vector2(h, partie))
	st.set_uv2(pied)
	st.add_vertex(p)

func _tri(st: SurfaceTool, pied: Vector2, partie: float, teinte: Color, a: Vector3, ha: float, b: Vector3, hb: float, c: Vector3, hc: float) -> void:
	_sommet(st, a, pied, ha, partie, teinte); _sommet(st, b, pied, hb, partie, teinte); _sommet(st, c, pied, hc, partie, teinte)

# une touffe de tiges fines ; l'épi est long et mince, ployé sous son poids, à barbes fines
func _touffe(graine: int, tiges: int, large: float, fine: bool) -> ArrayMesh:
	var a := RandomNumberGenerator.new()
	a.seed = graine
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in tiges:
		var ang := a.randf() * TAU
		var pied := Vector2(cos(ang), sin(ang)) * sqrt(a.randf()) * large
		var H := a.randf_range(1.08, 1.40)
		var lean := Vector3(a.randf_range(-1, 1), 0, a.randf_range(-1, 1)) * 0.11
		var face := a.randf() * TAU
		var c := Vector3(cos(face), 0, sin(face))
		var teinte := Color(a.randf(), a.randf(), 0, 1)
		var P := func(h: float) -> Vector3: return Vector3(pied.x, h * H, pied.y) + lean * h * h
		var e := 0.0046 if fine else 0.011
		var col := 0.87
		teinte.b = col * H / 2.0          # la hauteur du col : un blé abaissé garde son épi entier
		if fine:
			_tri(st, pied, 0, teinte, P.call(0.0) - c * e, 0.0, P.call(0.0) + c * e, 0.0, P.call(0.5) + c * e * 0.8, 0.5)
			_tri(st, pied, 0, teinte, P.call(0.0) - c * e, 0.0, P.call(0.5) + c * e * 0.8, 0.5, P.call(0.5) - c * e * 0.8, 0.5)
			_tri(st, pied, 0, teinte, P.call(0.5) - c * e * 0.8, 0.5, P.call(0.5) + c * e * 0.8, 0.5, P.call(col), col)
		else:
			_tri(st, pied, 0, teinte, P.call(0.0) - c * e, 0.0, P.call(0.0) + c * e, 0.0, P.call(col), col)
		var bas: Vector3 = P.call(col)
		var v := Vector3(a.randf_range(-1, 1) + 0.7, 0, a.randf_range(-1, 1) + 0.3).normalized()     # il ploie plutôt sous le vent
		var ploie := a.randf_range(0.35, 1.0)
		var m1 := bas + v * 0.045 * ploie + Vector3(0, 0.085, 0)
		var m2 := bas + v * 0.125 * ploie + Vector3(0, 0.140 - 0.02 * ploie, 0)
		var cime := bas + v * 0.215 * ploie + Vector3(0, 0.180 - 0.09 * ploie, 0)
		var w := v.cross(Vector3.UP).rotated(v, a.randf_range(-1.2, 1.2))
		if absf(w.y) < 0.7: w = (w + Vector3(0, 0.55, 0)).normalized()                       # jamais tout à fait par la tranche
		var l := 0.0165 if fine else 0.038
		if fine:
			_tri(st, pied, 1.0, teinte, bas, col, m1 - w * l, 0.92, m1 + w * l, 0.92)
			_tri(st, pied, 1.3, teinte, m1 - w * l, 0.92, m1 + w * l, 0.92, m2 + w * l * 0.85, 0.96)
			_tri(st, pied, 1.0, teinte, m1 - w * l, 0.92, m2 + w * l * 0.85, 0.96, m2 - w * l * 0.85, 0.96)
			_tri(st, pied, 1.3, teinte, m2 - w * l * 0.85, 0.96, m2 + w * l * 0.85, 0.96, cime, 0.95)
			var axe := (cime - m2).normalized()
			for k in [-1.0, 0.0, 1.0]:                                        # les barbes
				var rac: Vector3 = m1.lerp(m2, 0.5 + 0.4 * k)
				var bout: Vector3 = cime + axe * a.randf_range(0.05, 0.12) + w * k * 0.040 + Vector3(0, a.randf_range(0.0, 0.05), 0)
				_tri(st, pied, 1.0, teinte, rac - w * 0.0026, 0.95, rac + w * 0.0026, 0.95, bout, 1.04)
			if i % 6 == 0:                                                   # une feuille sèche, rare
				var hf := a.randf_range(0.25, 0.55)
				var f := Vector3(cos(face + 1.9), 0, sin(face + 1.9))
				var p0: Vector3 = P.call(hf)
				var p1 := p0 + f * 0.12 + Vector3(0, 0.07, 0)
				var p2 := p0 + f * a.randf_range(0.20, 0.34) - Vector3(0, a.randf_range(0.0, 0.14), 0)
				var fl := Vector3(-f.z, 0, f.x) * 0.009
				_tri(st, pied, 2, teinte, p0, hf, p1 - fl, hf + 0.04, p1 + fl, hf + 0.04)
				_tri(st, pied, 2, teinte, p1 - fl, hf + 0.04, p2, hf - 0.03, p1 + fl, hf + 0.04)
		else:
			_tri(st, pied, 1.0, teinte, bas, col, m2 - w * l, 0.94, m2 + w * l, 0.94)
			_tri(st, pied, 1.3, teinte, m2 - w * l, 0.94, m2 + w * l, 0.94, cime, 0.96)
	# le tapis de tiges basses, au ras du sol
	for i in (5 if fine else 1):
		var ang := a.randf() * TAU
		var pied := Vector2(cos(ang), sin(ang)) * sqrt(a.randf()) * large * 1.15
		var x := Vector3(pied.x, 0, pied.y)
		var face := a.randf() * TAU
		var c := Vector3(cos(face), 0, sin(face)) * (0.011 if fine else 0.024)
		var H := a.randf_range(0.22, 0.55)
		var bout := x + Vector3(a.randf_range(-0.2, 0.2), H, a.randf_range(-0.2, 0.2))
		_tri(st, pied, 2, Color(a.randf(), a.randf() * 0.85, 0, 1), x - c, 0.05, x + c, 0.05, bout, H * 1.05)
	st.index()
	return st.commit()

# la haie lointaine : une bande de 2,4 m à la crête dentelée d'épis
func _haie(graine: int) -> ArrayMesh:
	var a := RandomNumberGenerator.new()
	a.seed = graine
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 14:
		var pied := Vector2(-1.15 + i * 0.177 + a.randf_range(-0.06, 0.06), a.randf_range(-0.35, 0.35))
		var H := a.randf_range(1.05, 1.45)
		var teinte := Color(a.randf(), a.randf() * 0.88, 0, 1)
		var x := Vector3(pied.x, 0, pied.y)
		var dx := Vector3(a.randf_range(0.09, 0.15), 0, 0)
		var cime := x + Vector3(a.randf_range(-0.12, 0.12), H, 0)
		_tri(st, pied, 0, teinte, x - dx, 0.0, x + dx, 0.0, x + Vector3(0, H * 0.84, 0), 0.84)
		var mil := x.lerp(cime, 0.9)
		var w := Vector3(0.05, 0, 0)
		_tri(st, pied, 1, teinte, x + Vector3(0, H * 0.76, 0), 0.8, mil - w, 0.93, mil + w, 0.93)
		_tri(st, pied, 1, teinte, mil - w, 0.93, cime, 1.0, mil + w, 0.93)
	st.index()
	return st.commit()

# pose une touffe par point, rangée en carreaux pour que le moteur écarte ce qui n'est pas vu
func _semer(mailles: Array, pas: float, carreau: float, garde: Callable, debut: float, fin: float, echelle := 1.0) -> void:
	var cases := {}
	var n := int(ceil(carreau / pas))
	var p := carreau / n
	var etendue := int(ceil(130.0 / carreau))
	for ci in range(-etendue, etendue):
		for cj in range(-etendue, etendue):
			var centre := Vector3((ci + 0.5) * carreau, 0, (cj + 0.5) * carreau)
			var d := Vector2(centre.x, centre.z).length()
			if d > 115.0 or not garde.call(centre.x, centre.z, carreau): continue
			var t: Array[Transform3D] = []
			for i in n:
				for j in n:
					var x := ci * carreau + (i + _alea.randf()) * p
					var z := cj * carreau + (j + _alea.randf()) * p
					if not garde.call(x, z, 0.0): continue
					var b := Basis(Vector3.UP, _alea.randf() * TAU) if pas < 1.5 else Basis(Vector3.UP, atan2(x, z) + _alea.randf_range(-0.6, 0.6))
					b = b.scaled(Vector3.ONE * echelle * _alea.randf_range(0.92, 1.12))
					t.append(Transform3D(b, Vector3(x, _sol_y(x, z) if d > 20.0 else 0.0, z) - centre))
			if t.is_empty(): continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mailles[absi(ci * 7 + cj * 13) % mailles.size()]
			mm.instance_count = t.size()
			for i in t.size(): mm.set_instance_transform(i, t[i])
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.material_override = _ble_mat
			mi.position = centre
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.custom_aabb = AABB(Vector3(-carreau * 0.5 - 2.5, -1.0, -carreau * 0.5 - 2.5), Vector3(carreau + 5.0, 9.0, carreau + 5.0))
			mi.visibility_range_begin = debut
			mi.visibility_range_end = fin
			add_child(mi)

func _batir_ble() -> void:
	_ble_mat = _mat("ble")
	_ble_mat.set_shader_parameter("coupe", _coupe_tex)
	_ble_mat.set_shader_parameter("coupe_net", _coupe_tex)
	_ble_mat.set_shader_parameter("couche", _couche_tex)
	var pres := [_touffe(1, 9, 0.28, true), _touffe(2, 8, 0.30, true), _touffe(3, 8, 0.26, true)]
	var moyen := [_touffe(4, 8, 0.54, false), _touffe(5, 8, 0.58, false)]
	var dedans := func(x: float, z: float, marge: float) -> bool: return Vector2(x, z).length() < _bord(atan2(x, z)) - 0.5 + marge * 0.8
	_semer(pres, 0.40, 4.0, dedans, 0.0, 7.0)
	_semer(moyen, 0.98, 4.0, dedans, 7.0, 17.0)
	_semer([_touffe(9, 5, 0.62, false), _touffe(10, 5, 0.66, false)], 1.02, 4.0, dedans, 17.0, 0.0, 1.06)                  # au-delà, cinq tiges suffisent à l'œil
	var talus := func(x: float, z: float, marge: float) -> bool:
		var d := Vector2(x, z).length() - _bord(atan2(x, z))
		return d > 3.3 - marge and Vector2(x, z).length() < 37.0 + marge
	_semer(moyen, 1.05, 11.0, talus, 0.0, 0.0)
	var au_loin := func(x: float, z: float, marge: float) -> bool:
		var d := Vector2(x, z).length()
		return d > 36.0 - marge and d < 90.0 + marge and (marge > 0.0 or _sol_bruit.get_noise_2d(x * 4.0, z * 4.0) > -0.25 - (90.0 - d) * 0.006)
	_semer([_haie(6), _haie(7), _haie(8)], 2.8, 20.0, au_loin, 0.0, 0.0)

func _batir_coquelicots() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pied := Vector2.ZERO
	var t := Color(0.5, 0.5, 0, 1)
	_tri(st, pied, 0, t, Vector3(-0.006, 0, 0), 0.0, Vector3(0.006, 0, 0), 0.0, Vector3(0.02, 1.22, 0), 0.9)
	var c := Vector3(0.02, 1.22, 0)
	for i in 5:
		var a := TAU * i / 5.0
		var b := a + 1.45
		var p := c + Vector3(cos(a) * 0.042, 0.055, sin(a) * 0.042)
		var q := c + Vector3(cos(b) * 0.042, 0.055, sin(b) * 0.042)
		var m := c + Vector3(cos((a + b) * 0.5) * 0.050, 0.082, sin((a + b) * 0.5) * 0.050)
		_tri(st, pied, 3, t, c, 1.0, p, 1.0, m, 1.0)
		_tri(st, pied, 3, t, c, 1.0, m, 1.0, q, 1.0)
		_tri(st, pied, 4, t, c + Vector3(0, 0.03, 0), 1.0, c + Vector3(cos(a), 0, sin(a)) * 0.022 + Vector3(0, 0.02, 0), 1.0, c + Vector3(cos(b), 0, sin(b)) * 0.022 + Vector3(0, 0.02, 0), 1.0)
	var mesh := st.commit()
	var tr: Array[Transform3D] = []
	for g in 24:                                                        # rares, par deux ou trois
		var a := _alea.randf() * TAU
		var centre := Vector2(cos(a), sin(a)) * _alea.randf_range(4.0, 21.0)
		for i in _alea.randi_range(1, 4):
			var p := centre + Vector2(_alea.randf_range(-0.5, 0.5), _alea.randf_range(-0.5, 0.5))
			tr.append(Transform3D(Basis(Vector3.UP, _alea.randf() * TAU).scaled(Vector3.ONE * _alea.randf_range(0.85, 1.12)), Vector3(p.x, 0, p.y)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = tr.size()
	for i in tr.size(): mm.set_instance_transform(i, tr[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _ble_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

# ---------------------------------------------------------------- moissonneuse, meules, épouvantails, arbre, perche
func _maillage(nom: String) -> Mesh:
	var s: Node = load("res://modeles/champ/%s.glb" % nom).instantiate()
	var me: Mesh = (s.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	s.free()
	return me

func _bois(sombre: Color, clair: Color, seuil := 0.65, grain := Vector2(1.6, 0.35)) -> ShaderMaterial:
	var m := _mat("bois")
	m.set_shader_parameter("sombre", sombre)
	m.set_shader_parameter("clair", clair)
	m.set_shader_parameter("seuil", seuil)
	m.set_shader_parameter("grain", grain)
	return m

# angle en degrés depuis le soleil (-z), positif vers +x
func _ou(angle: float, r: float, y := 0.0) -> Vector3:
	var a := deg_to_rad(angle)
	var x := sin(a) * r
	var z := -cos(a) * r
	return Vector3(x, _sol_y(x, z) + y, z)

func _batir_decor() -> void:
	var gris := _bois(Color(0.23, 0.20, 0.17), Color(0.40, 0.36, 0.30), 0.72)
	_pose(_maillage("moissonneuse"), gris, Transform3D(Basis(Vector3.UP, deg_to_rad(14.0)).scaled(Vector3.ONE * 1.12), _ou(-14.0, 37.0, -0.35)))
	var paille := _bois(Color(0.47, 0.42, 0.31), Color(0.66, 0.60, 0.45), 0.6, Vector2(0.6, 3.0))
	var meules := [_maillage("meule_a"), _maillage("meule_b")]
	for v in [[0, 31, 62, 1.0], [1, -47, 49, 1.1], [0, -68, 74, 0.85], [1, 57, 47, 0.95], [0, -112, 45, 1.05], [1, 108, 58, 1.2], [0, 163, 47, 0.9], [1, -155, 66, 1.0], [0, 13, 118, 1.3], [1, -28, 105, 0.9]]:
		_pose(meules[v[0]], paille, Transform3D(Basis(Vector3.UP, v[1] * 0.7).scaled(Vector3.ONE * v[3]), _ou(v[1], v[2], -0.3)))
	var epouv := [_maillage("epouvantail_1"), _maillage("epouvantail_2"), _maillage("epouvantail_3"), _maillage("epouvantail_4")]
	var etoffe := _bois(Color(0.15, 0.125, 0.11), Color(0.52, 0.47, 0.36), 0.66, Vector2(5.0, 5.0))
	# la ligne des perches : elle file vers le fond, tailles et poses jamais deux fois pareilles
	var ligne := [[8, 31.0, 1.15], [15, 33.5, 0.82], [21, 37.0, 1.35], [26, 43.0, 0.95], [30, 50.0, 1.20], [33, 59.0, 0.75], [36, 71.0, 1.4], [-35, 33.0, 1.05], [-52, 31.5, 0.78],
			[74, 33.0, 1.25], [92, 38.0, 0.9], [134, 31.0, 1.1], [148, 36.0, 0.72], [-96, 34.0, 1.3], [-133, 32.0, 0.95], [-175, 39.0, 1.15]]
	for i in ligne.size():
		var v: Array = ligne[i]
		var p := _ou(v[0], v[1], -0.15)
		var b := Basis(Vector3.UP, atan2(-p.x, -p.z) + _alea.randf_range(-0.7, 0.7)) * Basis(Vector3.BACK, _alea.randf_range(-0.13, 0.13))
		_pose(epouv[(i * 3 + i / 4) % 4], etoffe, Transform3D(b.scaled_local(Vector3.ONE * v[2]), p))
	_pose(_maillage("arbre"), _bois(Color(0.13, 0.115, 0.10), Color(0.30, 0.27, 0.22), 0.45), Transform3D(Basis(Vector3.UP, -0.2).scaled(Vector3.ONE * 1.05), _ou(52.0, 40.0)))
	var pieu := _bois(Color(0.20, 0.165, 0.13), Color(0.55, 0.49, 0.37), 0.66)
	_perche_bas = _pose(_maillage("perche_bas"), pieu, Transform3D(Basis(), PERCHE), true)
	_perche_haut = _pose(_maillage("perche_haut"), pieu, Transform3D(Basis(), PERCHE + Vector3(0, 1.7, 0)), true)

# au loin : des haies noires en lignes brisées, un moulin mort, un clocher
func _batir_lointain() -> void:
	var noir := _bois(Color(0.055, 0.060, 0.045), Color(0.055, 0.060, 0.045), 0.5, Vector2(0.3, 0.3))
	var boule := SphereMesh.new()
	boule.radius = 1.0; boule.height = 2.0; boule.radial_segments = 5; boule.rings = 2
	var tr: Array[Transform3D] = []
	for ligne in 16:
		var p := _ou(_alea.randf_range(-180.0, 180.0), _alea.randf_range(75.0, 280.0))
		var vers := Vector2(p.z, -p.x).normalized().rotated(_alea.randf_range(-0.6, 0.6))
		var q := Vector2(p.x, p.z)
		for i in _alea.randi_range(8, 28):
			q += vers * _alea.randf_range(1.0, 2.6)
			if _alea.randf() < 0.12: q += vers * 9.0
			var t := Vector3(_alea.randf_range(1.6, 3.6), _alea.randf_range(0.7, 2.2), _alea.randf_range(1.2, 2.6))
			if _alea.randf() < 0.07: t = Vector3(1.3, _alea.randf_range(4.0, 6.5), 1.3)
			tr.append(Transform3D(Basis(Vector3.UP, _alea.randf() * TAU).scaled_local(t), Vector3(q.x, _sol_y(q.x, q.y) + t.y * 0.4, q.y)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = boule
	mm.instance_count = tr.size()
	for i in tr.size(): mm.set_instance_transform(i, tr[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = noir
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var fut := func(h: float, bas: float, haut: float, cotes: int) -> CylinderMesh:
		var c := CylinderMesh.new()
		c.height = h; c.bottom_radius = bas; c.top_radius = haut; c.radial_segments = cotes; c.rings = 0
		return c
	# le moulin, sur la droite de la déchirure ; une aile manque
	var m := _ou(9.0, 135.0, -1.0)
	_pose(fut.call(13.0, 3.6, 2.3, 8), noir, Transform3D(Basis(), m + Vector3(0, 6.5, 0)))
	_pose(fut.call(3.5, 2.8, 0.0, 8), noir, Transform3D(Basis(), m + Vector3(0, 14.7, 0)))
	var aile := BoxMesh.new()
	aile.size = Vector3(0.35, 10.0, 0.2)
	var latte := BoxMesh.new()
	latte.size = Vector3(1.8, 0.25, 0.1)
	for v in [[0.5, 1.0], [2.15, 0.85], [3.6, 0.35]]:
		var b := Basis(Vector3.BACK, v[0])
		_pose(aile, noir, Transform3D(b.scaled_local(Vector3(1, v[1], 1)), m + Vector3(0, 12.5, 3.0) + b.y * 5.0 * v[1]))
		for k in int(7 * v[1]):
			_pose(latte, noir, Transform3D(b, m + Vector3(0, 12.5, 3.05) + b.y * (2.6 + k * 1.15) + b.x * 0.8))
	# le clocher, très loin à gauche : la nef basse, la tour carrée, la flèche
	var k := _ou(-31.0, 215.0, -2.0)
	var tourne := Basis(Vector3.UP, 0.55)
	var bloc := BoxMesh.new()
	bloc.size = Vector3(13.0, 6.5, 6.5)
	var toit := PrismMesh.new()
	toit.size = Vector3(6.8, 4.2, 13.2)
	_pose(bloc, noir, Transform3D(tourne, k + Vector3(0, 3.2, 0) + tourne.x * 8.0))
	_pose(toit, noir, Transform3D(tourne * Basis(Vector3.UP, PI / 2), k + Vector3(0, 8.5, 0) + tourne.x * 8.0))
	_pose(fut.call(15.0, 3.0, 2.9, 4), noir, Transform3D(tourne * Basis(Vector3.UP, PI / 4), k + Vector3(0, 7.5, 0)))
	_pose(fut.call(11.0, 2.7, 0.0, 4), noir, Transform3D(tourne * Basis(Vector3.UP, PI / 4), k + Vector3(0, 20.3, 0)))

# la clôture cassée, sur le talus
func _batir_cloture() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var barre := func(a: Vector3, b: Vector3, r: float) -> void:
		var d := (b - a).normalized()
		var u := d.cross(Vector3.RIGHT if absf(d.x) < 0.9 else Vector3.FORWARD).normalized()
		var v := d.cross(u)
		var teinte := Color(_alea.randf() * 0.7, 0.8, 0, 1)
		for k in 4:
			var n0 := u.rotated(d, TAU * k / 4.0)
			var n1 := u.rotated(d, TAU * (k + 1) / 4.0)
			for q in [[a, n0], [b, n1], [b, n0], [a, n0], [a, n1], [b, n1]]:
				st.set_color(teinte)
				st.set_normal((n0 + n1).normalized())
				st.add_vertex(q[0] + q[1] * r)
	var ang := 0.0
	var avant = null
	while ang < TAU:
		var r := _bord(ang) + 2.7 + _alea.randf_range(-0.45, 0.45) + _sol_bruit.get_noise_2d(ang * 260.0, 40.0) * 1.2
		if _sol_bruit.get_noise_2d(ang * 150.0, 200.0) < -0.12:           # des pans entiers ont disparu
			avant = null
			ang += 0.09
			continue
		var x := sin(ang) * r
		var z := cos(ang) * r
		var pied := Vector3(x, _sol_y(x, z) - 0.1, z)
		var penche := 0.55 if _alea.randf() < 0.18 else 0.18
		var tete := pied + Vector3(_alea.randf_range(-penche, penche), _alea.randf_range(0.6, 1.65), _alea.randf_range(-penche, penche))
		if _alea.randf() < 0.88: barre.call(pied, tete, 0.075)
		if avant != null:
			for h in [0.55, 0.88]:
				var sort := _alea.randf()
				if sort < 0.55: barre.call(avant.lerp(pied, 0.0) + Vector3(0, h, 0), pied + Vector3(0, h + _alea.randf_range(-0.1, 0.1), 0), 0.04)
				elif sort < 0.75: barre.call(avant + Vector3(0, h, 0), pied + Vector3(_alea.randf_range(-0.3, 0.3), 0.1, _alea.randf_range(-0.3, 0.3)), 0.04)
		avant = pied if _alea.randf() < 0.85 else null
		ang += _alea.randf_range(1.1, 3.6) / 26.0
	_pose(st.commit(), _bois(Color(0.20, 0.17, 0.14), Color(0.36, 0.32, 0.26)), Transform3D())

# ---------------------------------------------------------------- paille en l'air, poussière, oiseaux
func _essaim(n: int, maille: Mesh, mat: ShaderMaterial, custom: Callable) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = maille
	mm.instance_count = n
	for i in n:
		mm.set_instance_transform(i, Transform3D())
		mm.set_instance_custom_data(i, custom.call(i))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.custom_aabb = AABB(Vector3(-30, -5, -30), Vector3(60, 50, 60))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	return mi

func _batir_gerbes() -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	for k in 6:
		var g := _essaim(180, q, _mat("paille"), func(i: int) -> Color:
			return Color(_alea.randf(), _alea.randf(), _alea.randf(), 1.0 if i >= 174 else 0.0))
		g.visible = false
		_gerbes.append(g)

func _batir_air() -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	var a := _essaim(420, q, _mat("air"), func(_i: int) -> Color: return Color(_alea.randf(), _alea.randf(), _alea.randf(), _alea.randf()))
	a.custom_aabb = AABB(Vector3(-500, -50, -500), Vector3(1000, 120, 1000))

func _batir_oiseaux() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in [Vector3(0, 0, -0.16), Vector3(-0.06, 0, 0.02), Vector3(0.06, 0, 0.02), Vector3(-0.06, 0, 0.02), Vector3(0, 0, 0.24), Vector3(0.06, 0, 0.02),
			Vector3(-0.04, 0, -0.08), Vector3(-0.46, 0, 0.08), Vector3(-0.05, 0, 0.09), Vector3(0.04, 0, -0.08), Vector3(0.05, 0, 0.09), Vector3(0.46, 0, 0.08)]:
		st.add_vertex(p)
	_oiseaux = _essaim(32, st.commit(), _mat("oiseau"), func(_i: int) -> Color: return Color(_alea.randf(), _alea.randf(), _alea.randf(), _alea.randf()))
	_oiseaux.visible = false
