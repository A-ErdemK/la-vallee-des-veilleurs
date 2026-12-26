class_name Grotte extends Node3D
## Derrière la cascade : une salle, des champignons qui luisent, et la fresque qui dit ce que sont devenus les feux.
const O := Vector3(-13.4, 0.0, -99.5); const S0 := 9.4; const SOL := 4.15
const L_ := [[0.0, 2.2], [1.5, 1.9], [3.5, 1.65], [5.5, 2.7], [8.0, 4.3], [10.5, 4.4], [12.5, 3.2], [13.6, 0.5]]; const H_ := [[0.0, 4.5], [1.5, 3.9], [3.5, 3.3], [5.5, 4.4], [8.0, 6.0], [10.5, 6.1], [12.5, 4.8], [13.6, 1.2]]
const AMAS := [[1.4, -1.65, 0.0], [1.9, 1.75, 0.0], [5.6, 2.1, 0.0], [6.6, -2.9, 0.0], [11.6, -2.6, 0.0], [10.6, 3.5, 0.0]]
static var X := Vector3(-0.42, 0, 0.91).normalized(); static var C := X.cross(Vector3.UP)
var jeu: Node; var mo: Monde; var revele := false; var mat: ShaderMaterial; var decor: ShaderMaterial; var lum: Array[OmniLight3D] = []; var dedans := 0.0; var t := 0.0; var echo := AudioEffectReverb.new(); var goutte := 3.0; var bruit_ := FastNoiseLite.new()

static func _l(t_: Array, d: float) -> float:
	for i in t_.size() - 1: if d <= t_[i + 1][0]: return lerpf(t_[i][1], t_[i + 1][1], smoothstep(0.0, 1.0, clampf((d - t_[i][0]) / (t_[i + 1][0] - t_[i][0]), 0.0, 1.0)))
	return t_[-1][1]
static func virage(d: float) -> float: return 2.4 * smoothstep(1.0, 8.0, d)
static func lieu(d: float, u: float, y := 0.0) -> Vector3: return O + X * (S0 - d) + C * (u + virage(d)) + Vector3.UP * (SOL + y)
static func repere(p: Vector3) -> Vector2: var q := p - O; return Vector2(S0 - q.dot(X), q.dot(C) - virage(S0 - q.dot(X)))      # (profondeur, écart à l'axe)
static func contient(p: Vector3, marge := 0.4) -> bool:
	if p.y > SOL + 7.0 or p.y < SOL - 1.0 or absf(p.x + 14.0) > 16.0 or absf(p.z + 97.0) > 16.0: return false
	var r := repere(p); return r.x > 0.9 and r.x < 13.8 and absf(r.y) < _l(L_, r.x) + marge
static func bouche(u: float, y: float, m := 1.0) -> bool: return y > 0.0 and pow(absf(u) / (2.2 * m), 2.667) + pow(maxf(y, 0.0) / (4.5 * m), 2.353) < 1.0
static func trou(p: Vector3) -> bool: var q := p - O; var s := q.dot(X); return s > 6.0 and s < 9.2 and absf(q.dot(C)) < 2.0      # sommets du relief à retirer des collisions
static func percer(code: String) -> String:                              # le relief dessiné s'ouvre au pixel près, sur cette seule tuile
	var x := "{ vec3 gq = w - vec3(%f, 0.0, %f); float gs = dot(gq, vec3(%f, 0.0, %f)), gu = dot(gq, vec3(%f, 0.0, %f)), gy = w.y - %f; float gn = 1.0 + 0.10 * sin(gu * 5.0 + gy * 3.0) * sin(gy * 4.3); if (gs > 5.0 && gs < 11.0 && gy > 0.0 && pow(abs(gu) / (2.12 * gn), 2.667) + pow(gy / (4.35 * gn), 2.353) < 1.0) discard; }\n" % [O.x, O.z, X.x, X.z, C.x, C.z, SOL]
	return code.replace("\r", "").replace("#include \"", "#include \"res://shaders/").replace("void fragment() {\n", "void fragment() {\n\t" + x)

func _falaise(u: float, y: float) -> float:                               # où la falaise passe à cette hauteur
	var a := 4.0; var b := 11.5
	for i in 22:
		var m := (a + b) * 0.5; var p := O + X * m + C * u
		if mo.hauteur(p.x, p.z) > y: a = m
		else: b = m
	return (a + b) * 0.5
func preparer(m: Monde) -> void:
	mo = m; process_mode = Node.PROCESS_MODE_PAUSABLE; bruit_.frequency = 0.28; bruit_.seed = 8
	var prof := [0.0, 0.5, 1.0, 1.6, 2.3, 3.0, 3.8, 4.6, 5.4, 6.2, 7.0, 7.8, 8.6, 9.4, 10.2, 11.0, 11.7, 12.4, 13.0, 13.6]; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var nv := 26; var ns := 9; var n := nv + ns
	for d in prof:
		var lar := _l(L_, d); var hau := _l(H_, d); var av := 1.0 - smoothstep(0.0, 3.0, d)
		for k in n:
			var u: float; var y: float
			if k < nv: var a := PI * k / (nv - 1.0); var ca := cos(a); u = lar * signf(ca) * pow(absf(ca), 0.75); y = hau * pow(sin(a), 0.85) if k > 0 and k < nv - 1 else 0.0
			else: u = lerpf(-lar, lar, (k - nv + 1.0) / (ns + 1.0)); y = 0.0
			var s := lerpf(S0 - d, _falaise(u, SOL + maxf(y, 0.05)) + 0.10 - d, av); var p := O + X * s + C * (u + virage(d)) + Vector3.UP * (SOL + y); var br := bruit_.get_noise_3dv(p * 2.2) * 0.75 + bruit_.get_noise_3dv(p * 6.0) * 0.28
			if y > 0.01: p += (p - lieu(d, 0.0, hau * 0.4)).normalized() * br * smoothstep(0.3, 1.8, d) * smoothstep(0.0, 0.8, y + 0.25)
			else: p.y += br * 0.16 * smoothstep(0.5, 2.0, d)
			st.set_uv(Vector2(u, d)); st.add_vertex(p)
	for i in prof.size() - 1:
		for k in n:
			var a := i * n + k; var b := i * n + (k + 1) % n
			for q in [a, b, a + n, b, b + n, a + n]: st.add_index(q)
	var der := (prof.size() - 1) * n                                      # le fond est refermé
	for k in range(1, n - 1): for q in [der, der + k, der + k + 1]: st.add_index(q)
	st.generate_normals(); var me := st.commit(); var lu := []
	for a in AMAS: var p := lieu(a[0], a[1], 0.45); lu.append(Vector4(p.x, p.y, p.z, 0.75))
	var par := {"peint": load("res://textures/peint_falaise.png"), "fresque": load("res://textures/fresque.png"), "lueurs": lu, "entree": lieu(0.0, 0.0), "axe": X, "centre": lieu(8.6, 0.0)}
	mat = m.shader("grotte", par); decor = m.shader("grotte", par); decor.set_shader_parameter("decor", true); decor.set_shader_parameter("teinte", Color("8f8a94"))
	var mi := MeshInstance3D.new(); mi.mesh = me; mi.material_override = mat; mi.cast_shadow = 0; add_child(mi)
	var forme := me.create_trimesh_shape(); forme.backface_collision = true; m.bloc(forme, Transform3D()); _facade()
	var pied := _tour([[0.0, 0.0], [0.035, 0.0], [0.024, 0.10], [0.028, 0.20]], 0.0); var chap := _tour([[0.028, 0.19], [0.10, 0.165], [0.13, 0.19], [0.115, 0.25], [0.06, 0.30], [0.0, 0.315]], 1.0); var ma := m.shader("champignon"); var r := RandomNumberGenerator.new(); r.seed = 12; var pos: Array[Transform3D] = []
	for a in AMAS:
		for i in r.randi_range(6, 9): var w := lieu(a[0] + r.randfn(0.0, 0.35), clampf(a[1] + r.randfn(0.0, 0.28), -_l(L_, a[0]) + 0.12, _l(L_, a[0]) - 0.12), -0.04); pos.append(Transform3D(Basis.from_euler(Vector3(r.randfn(0.0, 0.16), r.randf() * TAU, r.randfn(0.0, 0.16))).scaled(Vector3.ONE * r.randf_range(0.7, 2.4)), w))
	for me2 in [pied, chap]:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = me2; mm.instance_count = pos.size(); for i in pos.size(): mm.set_instance_transform(i, pos[i])
		var x := MultiMeshInstance3D.new(); x.multimesh = mm; x.material_override = ma; x.cast_shadow = 0; add_child(x)
	for q in [[3.0, 0.0, 1.8], [8.6, 0.0, 2.6]]: var l := OmniLight3D.new(); l.light_color = Color("58e0cc"); l.omni_range = 6.5; l.light_energy = 0.9; l.shadow_enabled = false; l.visible = false; l.position = lieu(q[0], q[1], q[2]); add_child(l); lum.append(l)
	echo.room_size = 0.72; echo.damping = 0.35; echo.wet = 0.0; echo.dry = 1.0; echo.predelay_msec = 40.0; var bi := AudioServer.get_bus_index("Effets"); while AudioServer.get_bus_effect_count(bi) > 0: AudioServer.remove_bus_effect(bi, 0)
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Effets"), echo)
func reprendre(o: bool) -> void: revele = o; if o: mat.set_shader_parameter("revele", 1.0)
func _tour(pts: Array, v: float) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 12
	for p in pts: for k in n: var a := k * TAU / n; st.set_uv(Vector2(0, v)); st.add_vertex(Vector3(cos(a) * p[0], p[1], sin(a) * p[0]))
	for i in pts.size() - 1:
		for k in n: var a := i * n + k; var b := i * n + (k + 1) % n; for q in [a, a + n, b, b, a + n, b + n]: st.add_index(q)
	st.generate_normals(); return st.commit()
func _facade() -> void:                                                   # le relief retiré des collisions est rebâti, sauf l'ouverture
	var f := PackedVector3Array(); var pa := 0.35
	for i in 28:
		for k in 24:
			var c := []; for e in [[0, 0], [1, 0], [0, 1], [1, 1]]: var p: Vector3 = O + X * (11.6 - (k + e[1]) * pa) + C * ((i + e[0]) * pa - 14 * pa); p.y = mo.hauteur(p.x, p.z); c.append(p)
			for tr in [[c[0], c[1], c[2]], [c[1], c[3], c[2]]]:
				var g: Vector3 = (tr[0] + tr[1] + tr[2]) / 3.0; if bouche((g - O).dot(C), g.y - SOL, 1.04): continue
				for x in tr: f.append(x)
	var s := ConcavePolygonShape3D.new(); s.backface_collision = true; s.set_faces(f); mo.bloc(s, Transform3D())

func _process(dt: float) -> void:
	if mo == null or not jeu.pret: return
	var h: Vector3 = jeu.j.global_position; var ici := contient(h); dedans = move_toward(dedans, 1.0 if ici else 0.0, dt * 1.4); echo.wet = 0.34 * dedans; t += dt
	var pres := h.distance_to(lieu(5.0, 0.0)) < 30.0; for l in lum: l.visible = pres
	if not ici: return
	goutte -= dt; if goutte < 0.0: goutte = randf_range(1.6, 5.0); jeu.so.jouer("goutte", 0.35, 1.0, 0.18)
	if not revele and jeu.etat == "jeu" and repere(h).x > 6.3: _eveiller()
func _eveiller() -> void:                                                 # la lanterne réchauffe la pierre : le dessin remonte, de gauche à droite
	revele = true; jeu.so.effacer(7.0, 7.0); jeu.so.jouer("souffle", 0.6, 0.8)
	create_tween().tween_method(func(x: float) -> void: mat.set_shader_parameter("revele", x), 0.0, 1.0, 7.5); var g := [0, 3, 5, 7, 10, 12, 15, 17, 19, 22, 24]
	for k in g.size(): get_tree().create_timer(0.5 + k * 0.62, false).timeout.connect(func() -> void: jeu.so.jouer("luciole", 0.42, pow(2.0, (g[k] - 12) / 12.0), 0.0))
	await get_tree().create_timer(4.6, false).timeout; jeu.ui.dire("« Quand les feux sont morts, on en a confié l'étincelle au ciel. »", 6.0); await get_tree().create_timer(7.0, false).timeout; jeu.ui.dire("« Pour qu'un soir, quelqu'un vienne la redescendre. »", 5.0); jeu.ui.noter("La fresque des veilleurs"); jeu._sauver()
