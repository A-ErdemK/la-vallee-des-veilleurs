class_name Luciole extends MultiMeshInstance3D
## Les lucioles : cachées dans la vallée, elles suivent ensuite la cape du veilleur. À la fin, elles s'envolent avec des centaines de lampions.
const LAMPIONS := 260
var jeu: Node; var lieu := PackedVector3Array(); var pos := PackedVector3Array(); var pris_ := PackedByteArray(); var ordre := PackedInt32Array(); var trace := PackedVector3Array(); var lampions: MultiMeshInstance3D; var t_env := -1.0; var bases := PackedVector3Array(); var sources: Array = []
func preparer(m: Monde) -> void:
	var L := Monde.LIEUX; var r := RandomNumberGenerator.new(); r.seed = 77; var p: Array[Vector3] = []; var sol := func(x: float, z: float, h := 1.1) -> Vector3: return Vector3(x, maxf(m.hauteur(x, z), Monde.MER) + h, z)
	for q in [[12, 112], [20, 100], [25, 90]]: p.append(sol.call(q[0], q[1]))                          # premier sentier
	for c in Monde.CHEMINS:
		for i in range(1, (c as Array).size() - 1, 2): p.append(sol.call(c[i][0] + r.randf_range(-3, 3), c[i][1] + r.randf_range(-3, 3)))
	for i in range(1, 6): p.append(Vector3(L[i][0], L[i][4] + 26.0, L[i][1]))                            # tout en haut des colonnes d'air chaud
	for k in [1, 2, 3, 6]: var a: Vector3 = Vector3(-4, 0, -57) + Vector3(-0.985, 0, 0.17) * 11.0 * k; p.append(Vector3(a.x, 33.0 if k != 3 else 27.0, a.z))   # sur l'aqueduc
	for i in 5: var a: Vector3 = Vector3(L[1][0], 0, L[1][1]).lerp(Vector3(L[2][0], 0, L[2][1]), (i + 1) / 6.0); p.append(Vector3(a.x, 34.0 - i * 4.2, a.z))      # un trajet en vol
	for i in 4: var a: Vector3 = Vector3(L[3][0], 0, L[3][1]).lerp(Vector3(L[5][0], 0, L[5][1]), (i + 1) / 5.0); p.append(Vector3(a.x, 52.0 - i * 4.0, a.z))
	for q in [[-24, 27], [-52, 2], [-30, -12], [96, 30], [60, -30], [-70, 40], [-100, -20], [14, -20], [-10, 78], [50, 60], [70, -90], [-60, -90]]: p.append(sol.call(q[0], q[1], 1.2))
	for q in p: lieu.append(q)
	pos = lieu.duplicate(); pris_.resize(lieu.size()); trace.resize(240); multimesh = _mm(jeu.m.shader("lueur", {"teinte": Color("ffd873"), "force": 1.7}), lieu.size()); cast_shadow = 0; physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF; custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 300, 400))
	for i in lieu.size(): multimesh.set_instance_custom_data(i, Color(r.randf() * 50.0, r.randf() * 50.0, 0, 1))
func _mm(ma: Material, n: int) -> MultiMesh: var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var q := QuadMesh.new(); q.size = Vector2.ONE; q.material = ma; mm.mesh = q; mm.instance_count = n; return mm
const PAR := 7                                                             # sept lucioles : une étoile sur la cape
func etoiles() -> int: return mini(ordre.size() / PAR, 6)
func _broder(vite := false) -> void:
	var n := etoiles(); var j: Joueur = jeu.j; j.etoiles = n; var c := j.cape.material_override as ShaderMaterial
	if vite: c.set_shader_parameter("etoiles", float(n)); return
	create_tween().tween_method(func(x: float) -> void: c.set_shader_parameter("etoiles", x), n - 1.0, float(n), 1.1).set_delay(0.25); create_tween().tween_method(func(x: float) -> void: c.set_shader_parameter("eclair", x), 1.0, 0.0, 2.6).set_trans(Tween.TRANS_SINE).set_delay(0.5)
	for k in 4: get_tree().create_timer(0.35 + k * 0.13, false).timeout.connect(func() -> void: jeu.so.jouer("luciole", 0.5, [0.5, 0.75, 1.0, 1.5][k], 0.0))
	jeu.so.effacer(6.0, 2.5); Touches.vibrer(0.3, 0.2, 0.4)
	jeu.ui.dire("Une étoile sur ta cape. Ton aile porte plus loin." if n == 1 else ("Les six étoiles brillent. Ton aile ne veut plus redescendre." if n == 6 else "%s étoiles sur ta cape. Ton aile porte plus loin." % ["", "", "Deux", "Trois", "Quatre", "Cinq"][n]), 5.0)
func _attraper(i: int) -> void:
	pris_[i] = 1; ordre.append(i); jeu.so.luciole(); jeu.ui.compter(ordre.size(), lieu.size()); var j: Joueur = jeu.j
	if j.etat in ["plane", "air"] and not j.is_on_floor(): j.elans = mini(j.elans + 1, j.elans_max); j.vit = minf(31.0, j.vit + 2.5); jeu.ui.elan_rendu()     # attrapée en vol, elle rend un élan
	if ordre.size() % PAR == 0 and ordre.size() / PAR <= 6: _broder()
func pris() -> int: return ordre.size()
func total() -> int: return lieu.size()
func liste() -> Array: return Array(ordre)
func reprendre(l: Array) -> void:
	for x in l: var i := int(x); if i >= 0 and i < lieu.size() and pris_[i] == 0: pris_[i] = 1; ordre.append(i); pos[i] = jeu.j.position
	_broder(true)
func envol(p: Vector3) -> void:
	t_env = 0.0; lampions = MultiMeshInstance3D.new(); lampions.multimesh = _mm(jeu.m.shader("lueur", {"teinte": Color("ff9a48"), "force": 1.25, "lampion": true}), LAMPIONS); lampions.cast_shadow = 0; lampions.custom_aabb = AABB(Vector3(-300, -20, -300), Vector3(600, 500, 600)); add_child(lampions)
	for i in LAMPIONS: var a := i * 2.39996; var d := 12.0 + sqrt(i / float(LAMPIONS)) * 120.0; bases.append(Vector3(p.x + cos(a) * d, 0, p.z + 50.0 + sin(a) * d)); bases[i].y = maxf(jeu.m.hauteur(bases[i].x, bases[i].z), 4.0) - randf() * 14.0; lampions.multimesh.set_instance_custom_data(i, Color(randf() * 50.0, randf() * 50.0, 0, 1)); lampions.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.01), bases[i]))
func _process(dt: float) -> void:
	if get_tree().paused or jeu.etat == "titre" and pos.is_empty(): return
	var h: Vector3 = jeu.j.get_global_transform_interpolated().origin + Vector3.UP * 1.3; var t := Time.get_ticks_msec() * 0.001
	if trace[0].distance_to(h) > 0.22:                                      # fil d'Ariane derrière le joueur
		for i in range(trace.size() - 1, 0, -1): trace[i] = trace[i - 1]
		trace[0] = h
	for i in lieu.size():
		var g := i * 1.7
		if pris_[i] == 0:
			pos[i] = lieu[i] + Vector3(sin(t * 0.9 + g), sin(t * 1.4 + g * 2.0) * 0.6, cos(t * 0.8 + g)) * 0.35
			if jeu.etat == "jeu" and pos[i].distance_squared_to(h) < 5.3: _attraper(i)
	for k in ordre.size():
		var i := ordre[k]; var g := i * 1.7; var b := trace[mini(3 + k * 3, trace.size() - 1)]; if b == Vector3.ZERO: b = h
		var ray := 0.55 + 0.02 * k; var but := b + Vector3(sin(t * 2.1 + g), 0.35 + 0.5 * sin(t * 1.7 + g * 1.3), cos(t * 1.9 + g)) * ray; pos[i] = pos[i].lerp(but, 1.0 - exp(-(9.0 - 3.0 * (k % 3)) * dt * 0.8))
	for i in lieu.size(): multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * (1.15 if pris_[i] == 0 else 0.62)), pos[i]))
	if t_env >= 0.0 and lampions:
		t_env += dt
		for i in LAMPIONS: var e := t_env - 1.5 - (i % 40) * 0.16; if e > 0.0: var mo := fmod(e * (1.5 + (i % 7) * 0.17), 150.0); lampions.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 2.4 * smoothstep(0.0, 6.0, mo) * smoothstep(150.0, 120.0, mo)), bases[i] + Vector3(sin(t * 0.3 + i) * 1.6 + mo * 0.10, mo, cos(t * 0.27 + i * 1.3) * 1.6)))
