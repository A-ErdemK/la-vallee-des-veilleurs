class_name Faune extends Node3D
## La vie qui n'attend pas le veilleur : passereaux sur les sentiers (ils s'envolent si on court, restent si on marche doucement), papillons dans les fleurs, poissons qui sautent.
const BANDES := 7; const PAR := 9; const PAPILLONS := 16; const SAUTS := 3
var jeu: Node; var mo: Monde; var h := Vector3.ZERO; var hv := 0.0; var calme := 0.0; var nuit := 0.0; var envols := 0
var ois: MultiMesh; var pap: MultiMesh; var lieux: Array[Vector3] = []; var ici: Array[int] = []; var chant: Array[float] = []
var p := PackedVector3Array(); var cap := PackedFloat32Array(); var t := PackedFloat32Array(); var dur := PackedFloat32Array(); var a0 := PackedVector3Array(); var a1 := PackedVector3Array(); var a2 := PackedVector3Array(); var a3 := PackedVector3Array(); var saut := PackedFloat32Array(); var g := PackedFloat32Array(); var taille := PackedFloat32Array()
var q := PackedVector3Array(); var qv := PackedVector3Array(); var qb := PackedVector3Array(); var qr := PackedFloat32Array(); var qe := PackedFloat32Array(); var pose_ := -1
var poissons: Array[Dictionary] = []; var voix: Array[AudioStreamPlayer3D] = []; var iv := 0; var r := RandomNumberGenerator.new()

func _facette(st: SurfaceTool, pts: Array, c: Color, ail := [0.0, 0.0, 0.0], l := 0.0) -> void:
	for i in 3: st.set_color(c); st.set_uv(Vector2(ail[i], l)); st.add_vertex(pts[i])
func _corps(st: SurfaceTool, an: Array, coul: Callable, n := 6) -> void:             # anneaux [z, rayon, hauteur] le long du corps
	for i in an.size() - 1:
		for k in n:
			var pt := func(a: Array, b: int) -> Vector3: var x := (b + 0.5) * TAU / n; return Vector3(cos(x) * a[1], a[2] + sin(x) * a[1], a[0])
			var u: Vector3 = pt.call(an[i], k); var v: Vector3 = pt.call(an[i], k + 1); var w: Vector3 = pt.call(an[i + 1], k); var z: Vector3 = pt.call(an[i + 1], k + 1); var c: Color = coul.call((u.y + z.y) * 0.5 - an[i][2], (an[i][0] + an[i + 1][0]) * 0.5)
			_facette(st, [u, v, w], c); _facette(st, [v, z, w], c)
func _passereau() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var dos := Color("4f5a72"); var gorge := Color("e8773a"); var ventre := Color("f3e2c4"); var aile := Color("3b435a")
	_corps(st, [[-0.14, 0.014, 0.112], [-0.06, 0.058, 0.098], [0.02, 0.074, 0.098], [0.075, 0.054, 0.125], [0.10, 0.054, 0.160], [0.145, 0.052, 0.178], [0.180, 0.030, 0.176], [0.190, 0.0, 0.172]], func(y: float, z: float) -> Color: return dos if y > 0.012 else gorge if z > 0.03 else ventre, 8)
	_facette(st, [Vector3(0.014, 0.168, 0.185), Vector3(-0.014, 0.168, 0.185), Vector3(0, 0.155, 0.245)], Color("e0a040")); _facette(st, [Vector3(0.012, 0.11, -0.11), Vector3(0.055, 0.10, -0.27), Vector3(0, 0.105, -0.24)], aile); _facette(st, [Vector3(-0.012, 0.11, -0.11), Vector3(-0.055, 0.10, -0.27), Vector3(0, 0.105, -0.24)], aile)
	for s in [1.0, -1.0]:
		for k in 5: _facette(st, [Vector3(0.0525 * s, 0.186, 0.142), Vector3(0.0525 * s, 0.186 + cos(k * TAU / 5) * 0.011, 0.142 + sin(k * TAU / 5) * 0.011), Vector3(0.0525 * s, 0.186 + cos((k + 1) * TAU / 5) * 0.011, 0.142 + sin((k + 1) * TAU / 5) * 0.011)], Color("15121c"))
		_facette(st, [Vector3(0.05 * s, 0.125, 0.075), Vector3(0.22 * s, 0.125, 0.04), Vector3(0.05 * s, 0.125, -0.06)], dos, [0.001, 0.5, 0.001], 0.34); _facette(st, [Vector3(0.22 * s, 0.125, 0.04), Vector3(0.38 * s, 0.125, -0.07), Vector3(0.05 * s, 0.125, -0.06)], aile, [0.5, 1.0, 0.001], 0.34)
		_facette(st, [Vector3(0.022 * s, 0.05, 0.02), Vector3(0.030 * s, 0.05, 0.02), Vector3(0.026 * s, 0.0, 0.03)], Color("c98a3c"))
	st.generate_normals(); return st.commit()
func _papillon() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var bord := Color("5a2c22"); var c := Color.WHITE
	_corps(st, [[-0.05, 0.0, 0.0], [-0.02, 0.008, 0.0], [0.04, 0.007, 0.0], [0.055, 0.0, 0.0]], func(_y: float, _z: float) -> Color: return bord, 4)
	for s in [1.0, -1.0]:
		for ai in [[[0.01, 0.035], [0.06, 0.085], [0.125, 0.09], [0.135, 0.05], [0.10, 0.005], [0.01, 0.0]], [[0.01, 0.0], [0.085, -0.005], [0.105, -0.045], [0.075, -0.085], [0.035, -0.07], [0.01, -0.02]]]:
			var o := Vector2(0.055, (ai[0][1] + ai[3][1]) * 0.5)
			for i in 6:
				var a := Vector2(ai[i][0], ai[i][1]); var b := Vector2(ai[(i + 1) % 6][0], ai[(i + 1) % 6][1]); var ia := o.lerp(a, 0.72); var ib := o.lerp(b, 0.72); var v := func(e: Vector2) -> Vector3: return Vector3(e.x * s, 0.004, e.y)
				var u := func(e: Vector2) -> float: return maxf(0.001, e.x / 0.14)
				_facette(st, [v.call(o), v.call(ia), v.call(ib)], c, [u.call(o), u.call(ia), u.call(ib)], 0.14)
				_facette(st, [v.call(ia), v.call(a), v.call(b)], bord, [u.call(ia), u.call(a), u.call(b)], 0.14); _facette(st, [v.call(ia), v.call(b), v.call(ib)], bord, [u.call(ia), u.call(b), u.call(ib)], 0.14)
	st.generate_normals(); return st.commit()
func _poisson() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var o := Color("ea7b3c"); var b := Color("fbe9cf")
	_corps(st, [[-0.20, 0.012, 0.0], [-0.08, 0.055, 0.0], [0.05, 0.075, 0.0], [0.15, 0.05, 0.0], [0.21, 0.0, 0.0]], func(y: float, z: float) -> Color: return b if y < -0.01 or absf(z - 0.02) < 0.05 else o)
	for s in [1.0, -1.0]: _facette(st, [Vector3(0, 0, -0.18), Vector3(0, 0.10 * s, -0.34), Vector3(0, 0.015 * s, -0.28)], o)
	_facette(st, [Vector3(0, 0.06, 0.05), Vector3(0, 0.12, -0.04), Vector3(0, 0.05, -0.08)], o); st.generate_normals(); return st.commit()
func _nuee(me: Mesh, ma: Material, n: int) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = me; mm.instance_count = n; var x := MultiMeshInstance3D.new(); x.multimesh = mm; x.material_override = ma; x.cast_shadow = 0; x.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 200, 400)); x.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(x)
	for i in n: mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.0001), Vector3(0, -50, 0))); mm.set_instance_custom_data(i, Color(r.randf(), 0, 0, 1))
	return mm

func preparer(m: Monde) -> void:
	mo = m; r.seed = 4242; process_mode = Node.PROCESS_MODE_PAUSABLE; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for c in Monde.CHEMINS:                                              # des haltes tous les quinze mètres le long des sentiers
		for i in (c as Array).size() - 1:
			var a := Vector2(c[i][0], c[i][1]); var b := Vector2(c[i + 1][0], c[i + 1][1]); var n := maxi(1, int(a.distance_to(b) / 9.0))
			for k in n:
				var x := a.lerp(b, (k + 0.5) / n); var y := m.hauteur(x.x, x.y)
				if Monde.LIEUX.any(func(e: Array) -> bool: return Vector2(e[0], e[1]).distance_to(x) < float(e[2]) + 3.5): continue      # pas sous les dalles des esplanades
				if y > Monde.MER + 0.6 and m.normale(x.x, x.y).y > 0.88: lieux.append(Vector3(x.x, y, x.y))
	ois = _nuee(_passereau(), m.shader("faune", {"range": true}), BANDES * PAR); pap = _nuee(_papillon(), m.shader("faune", {"cadence": 15.0, "amplitude": 1.05, "epaule": 0.006, "pliee": 1.35, "lueur": 0.16, "peint": true}), PAPILLONS)
	var n := BANDES * PAR
	p.resize(n); a0.resize(n); a1.resize(n); a2.resize(n); a3.resize(n); cap.resize(n); t.resize(n); dur.resize(n); saut.resize(n); g.resize(n); taille.resize(n)
	for b in BANDES: ici.append(-1); chant.append(r.randf_range(2.0, 9.0))
	for b in BANDES: _installer(b, _halte(Vector3(8, 0, 126), 16.0, 400.0))
	q.resize(PAPILLONS); qv.resize(PAPILLONS); qb.resize(PAPILLONS); qr.resize(PAPILLONS); qe.resize(PAPILLONS)
	for i in PAPILLONS: q[i] = Vector3(0, -50, 0); qe[i] = 0.0; qr[i] = 0.0
	var mp := _poisson(); var mf := m.shader("faune", {"lueur": 0.18})
	for i in SAUTS:
		var f := MeshInstance3D.new(); f.mesh = mp; f.material_override = mf; f.cast_shadow = 0; f.visible = false; add_child(f); var ro := []
		for k in 2: var e := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(2.6, 2.6); e.mesh = pm; e.material_override = m.shader("ronds", {"age": 1.0 + k * 0.0001 + i * 0.001}); e.cast_shadow = 0; e.visible = false; add_child(e); ro.append(e)
		poissons.append({"f": f, "ronds": ro, "t": -r.randf_range(2.0, 9.0), "a": Vector3.ZERO, "d": Vector3.ZERO, "h": 1.0})
	for i in 5: var v := AudioStreamPlayer3D.new(); v.bus = "Effets"; v.unit_size = 7.0; v.max_distance = 60.0; add_child(v); voix.append(v)
func dire(n: String, ou: Vector3, v := 1.0, ht := 1.0) -> void:
	var a := voix[iv]; iv = (iv + 1) % voix.size(); a.stream = Sons.charge(n); a.position = ou; a.volume_db = linear_to_db(v); a.pitch_scale = ht * r.randf_range(0.92, 1.08); a.play()
func _halte(de: Vector3, mini_: float, maxi_: float) -> int:
	var l: Array[int] = []
	for i in lieux.size():
		var d := Vector2(lieux[i].x - de.x, lieux[i].z - de.z).length(); if d > mini_ and d < maxi_ and not ici.has(i): l.append(i)
	return l[r.randi() % l.size()] if not l.is_empty() else -1
func _place(l: Vector3) -> Vector3: var x := l.x + r.randfn(0.0, 1.0); var z := l.z + r.randfn(0.0, 1.0); return Vector3(x, mo.hauteur(x, z), z)
func _installer(b: int, l: int) -> void:
	ici[b] = l
	for k in PAR: var i := b * PAR + k; p[i] = _place(lieux[l]) if l >= 0 else Vector3(0, -50, 0); t[i] = -1.0; cap[i] = r.randf() * TAU; saut[i] = r.randf_range(0.2, 2.5); g[i] = r.randf(); taille[i] = r.randf_range(1.05, 1.35)

func envoler(b: int) -> void:                                            # le plus proche part d'abord, la peur court dans la bande
	var l := _halte(h, 26.0, 75.0) if nuit < 0.5 else -1; envols += 1; dire("envolee", lieux[ici[b]] + Vector3.UP, 0.9); var but := lieux[l] if l >= 0 else h + Vector3(r.randf_range(-60, 60), 45, -90); ici[b] = l
	for k in PAR:
		var i := b * PAR + k; var fuite := p[i] - h; fuite.y = 0.0; fuite = fuite.normalized().rotated(Vector3.UP, r.randf_range(-0.5, 0.5)); a0[i] = p[i]; a3[i] = _place(but) if l >= 0 else but + Vector3(r.randf_range(-6, 6), r.randf_range(-4, 4), 0); a1[i] = p[i] + fuite * r.randf_range(5, 9) + Vector3.UP * r.randf_range(6, 11); a2[i] = a3[i].lerp(a1[i], 0.3) + Vector3.UP * r.randf_range(7, 13)
		t[i] = -p[i].distance_to(h) * 0.045 - r.randf() * 0.12 + 0.12; dur[i] = 4.2 + a0[i].distance_to(a3[i]) / 13.0 + r.randf() * 1.3; if t[i] >= 0.0: t[i] = -0.001
		t[i] -= 10.0                                                       # -10 et moins : attend son tour pour partir
func _process(dt: float) -> void:
	if mo == null or not jeu.pret: return
	var n: Vector3 = jeu.j.get_global_transform_interpolated().origin; hv = lerpf(hv, minf(20.0, n.distance_to(h) / maxf(dt, 0.001)), 1.0 - exp(-8.0 * dt)); h = n; calme = calme + dt if hv < 0.25 and jeu.etat == "jeu" else 0.0; nuit = smoothstep(0.55, 0.75, jeu.heure)
	_oiseaux(dt); _papillons(dt); _poissons(dt)
func _oiseaux(dt: float) -> void:
	var peur := 2.6 + clampf(hv * 0.75, 0.0, 7.0)
	for b in BANDES:
		if t[b * PAR] == -1.0:
			if ici[b] < 0:
				if nuit < 0.3 and r.randf() < dt * 0.2: _installer(b, _halte(h, 60.0, 400.0))
				continue
			var d := lieux[ici[b]].distance_to(h)
			if d > 110.0: continue
			if nuit > 0.9 and d > 45.0: _installer(b, -1); _cacher(b); continue
			chant[b] -= dt; if chant[b] < 0.0 and d < 32.0: chant[b] = r.randf_range(2.5, 8.0); dire("pepie%d" % (r.randi() % 3), lieux[ici[b]] + Vector3.UP * 0.3, 0.5)
			if d < peur + 4.0:
				for k in PAR: if p[b * PAR + k].distance_to(h) < peur: envoler(b); break
		for k in PAR: _un(b * PAR + k, dt)
func _cacher(b: int) -> void: for k in PAR: ois.set_instance_transform(b * PAR + k, Transform3D(Basis().scaled(Vector3.ONE * 0.0001), Vector3(0, -50, 0)))
func _un(i: int, dt: float) -> void:
	var av := Vector3.FORWARD.rotated(Vector3.UP, cap[i]); var y := 0.0; var ouv := 0.0; var bat := 0.0; var pi := 0.0; var e := taille[i]
	if t[i] <= -10.0:
		t[i] += dt; if t[i] > -10.0: t[i] = 0.0
	if t[i] >= 0.0:
		t[i] += dt; var u := minf(1.0, t[i] / dur[i]); var s := lerpf(u, 1.0 - (1.0 - u) * (1.0 - u), 0.45); var o := 1.0 - s; var x := a0[i] * o * o * o + a1[i] * 3.0 * o * o * s + a2[i] * 3.0 * o * s * s + a3[i] * s * s * s
		var w := sin(s * PI); var f := t[i] * 1.7 + g[i] * TAU; x += Vector3(cos(f) * 2.6, sin(f * 1.6) * 0.9, sin(f) * 2.6) * w; var v := x - p[i]; p[i] = x; ouv = smoothstep(0.0, 0.03, u) * (1.0 - smoothstep(0.985, 1.0, u)); bat = lerpf(1.0, 0.35 + 0.65 * smoothstep(-0.2, 0.6, sin(t[i] * 2.1 + g[i] * 20.0)), smoothstep(0.12, 0.3, u)) if u < 0.88 else 1.0
		if v.length() > 0.001: var c := atan2(-v.x, -v.z); cap[i] = lerp_angle(cap[i], c, 1.0 - exp(-9.0 * dt)); pi = clampf(asin(clampf(v.normalized().y, -1.0, 1.0)), -0.7, 0.9) + smoothstep(0.90, 0.98, u) * 0.8
		if u >= 1.0: t[i] = -1.0; p[i] = a3[i]; saut[i] = r.randf_range(0.3, 1.5); if ici[i / PAR] < 0: e = 0.0001; p[i].y = -50.0
		av = Vector3.FORWARD.rotated(Vector3.UP, cap[i])
	elif t[i] > -10.0:                                                    # au sol : petits bonds, coups de bec, un œil sur le visiteur
		saut[i] -= dt
		if saut[i] < 0.0:
			saut[i] = r.randf_range(0.7, 2.6); var l := lieux[ici[i / PAR]] if ici[i / PAR] >= 0 else p[i]; cap[i] += r.randf_range(-1.3, 1.3)
			if p[i].distance_to(l) > 2.6: cap[i] = atan2(-(l.x - p[i].x), -(l.z - p[i].z))
			if r.randf() < 0.6: var z := p[i] + Vector3.FORWARD.rotated(Vector3.UP, cap[i]) * r.randf_range(0.18, 0.4); z.y = mo.hauteur(z.x, z.z); a3[i] = z; a0[i] = p[i]; dur[i] = -0.20
			else: dur[i] = 0.0; a1[i].x = 0.75 if r.randf() < 0.75 else -0.35                # bec au sol, ou tête haute
		if dur[i] < 0.0: dur[i] = minf(0.0, dur[i] + dt); var u := 1.0 + dur[i] / 0.20; p[i] = a0[i].lerp(a3[i], u); y = sin(u * PI) * 0.10; ouv = sin(u * PI) * 0.25; bat = 0.5
		elif saut[i] > 0.0: a1[i].y += dt; var c := fmod(saut[i] * 2.3, 1.0); pi = -a1[i].x * smoothstep(0.62, 0.8, c) * (1.0 - smoothstep(0.88, 1.0, c))
	ois.set_instance_transform(i, Transform3D(Basis(Vector3.UP, cap[i] + PI) * Basis(Vector3.RIGHT, -pi) * Basis().scaled(Vector3.ONE * e), p[i] + Vector3.UP * y)); ois.set_instance_custom_data(i, Color(g[i], ouv, bat, 0.9 + 0.2 * g[i]))

func _fleur(de: Vector3, ray: float) -> Vector3:
	for e in 24: var f: Vector3 = mo.fleurs[r.randi() % mo.fleurs.size()]; if Vector2(f.x - de.x, f.z - de.z).length() < ray: return f
	return Vector3.INF
func _papillons(dt: float) -> void:
	if mo.fleurs.is_empty(): return
	var haut: Vector3 = jeu.j.chapeau.global_position if jeu.j.chapeau else h + Vector3.UP * 1.9
	if pose_ >= 0 and (calme <= 0.0 or nuit > 0.5): qb[pose_] = q[pose_] + Vector3(r.randf_range(-3, 3), 1.5, r.randf_range(-3, 3)); qr[pose_] = 0.0; qv[pose_] = Vector3.UP * 1.6; pose_ = -1
	for i in PAPILLONS:
		var loin := q[i].distance_to(h)
		if loin > 48.0:                                                    # il renaît dans les fleurs, hors de portée du regard
			qe[i] = 0.0; if nuit > 0.4 or r.randf() > dt * 3.0: continue
			var f := _fleur(h, 40.0); if f == Vector3.INF or f.distance_to(h) < 9.0: continue
			q[i] = f + Vector3.UP * r.randf_range(0.5, 1.4); qb[i] = f + Vector3.UP * 0.42; qv[i] = Vector3.ZERO
		if pose_ < 0 and calme > 5.0 and loin < 30.0 and nuit < 0.3: pose_ = i; qb[i] = haut; qr[i] = 0.0; loin = -1.0
		if i == pose_: qb[i] = haut
		var d := qb[i] - q[i]; var ouv := 1.0; var bat := 1.0; var tm := Time.get_ticks_msec() * 0.001 + i * 7.3
		if loin >= 0.0 and loin < 2.4 and hv > 2.0 and i != pose_: var fu := q[i] - h; fu.y = 1.2; qv[i] += fu.normalized() * dt * 16.0; qr[i] = 0.0; qb[i] = q[i] + fu.normalized() * 4.0
		if d.length() < 0.07 or qr[i] > 0.0:                               # posé : les ailes s'ouvrent et se ferment lentement
			q[i] = qb[i]; qv[i] = Vector3.ZERO; if qr[i] <= 0.0: qr[i] = r.randf_range(1.8, 5.0)
			qr[i] -= dt; ouv = 0.5 + 0.5 * sin(tm * 1.7); bat = 0.0
			if qr[i] <= 0.0 and i != pose_: var f := _fleur(q[i], 9.0); qb[i] = (f + Vector3.UP * 0.42) if f != Vector3.INF else q[i] + Vector3(r.randf_range(-3, 3), 0.6, r.randf_range(-3, 3))
			elif i == pose_: qr[i] = 1.0
		else:
			var amp := clampf(d.length() * 0.9, 0.0, 1.0); var ve := d.normalized() * minf(1.7 if i != pose_ else 4.5, 0.35 + d.length() * 1.6) + Vector3(sin(tm * 3.1) + sin(tm * 7.7) * 0.5, sin(tm * 5.3) * 1.3 + 0.25, cos(tm * 3.7) + cos(tm * 6.1) * 0.5) * 0.9 * amp; qv[i] = qv[i].lerp(ve, 1.0 - exp(-5.0 * dt)); q[i] += qv[i] * dt
			if qb[i].y > q[i].y + 0.0 and d.length() < 0.5: q[i].y = move_toward(q[i].y, qb[i].y, dt * 0.6)
		qe[i] = move_toward(qe[i], 0.0 if nuit > 0.5 else 1.0, dt * 0.8); var c := atan2(-qv[i].x, -qv[i].z) if qv[i].length() > 0.1 else float(i)
		pap.set_instance_transform(i, Transform3D(Basis(Vector3.UP, c + PI) * Basis(Vector3.RIGHT, -0.25 * bat) * Basis().scaled(Vector3.ONE * maxf(0.0001, qe[i] * (1.15 + 0.35 * fmod(i * 0.37, 1.0)))), q[i])); pap.set_instance_custom_data(i, Color(fmod(i * 0.618, 1.0), ouv, bat, 1.0))

func _poissons(dt: float) -> void:
	for f in poissons:
		f.t += dt; var fi: MeshInstance3D = f.f
		if f.t < 0.0: continue
		if not fi.visible and f.t < 0.5:                                    # cherche de l'eau profonde devant le regard
			var c: Transform3D = jeu.j.cam.global_transform; var a := r.randf_range(-0.8, 0.8); var x: Vector3 = h + (-c.basis.z).rotated(Vector3.UP, a) * r.randf_range(7.0, 34.0)
			if x.x < -79.0 or x.x > 11.0 or x.z < -88.0 or x.z > 48.0 or mo.hauteur(x.x, x.z) > Monde.MER - 0.9 or h.y > Monde.MER + 22.0: f.t = -0.7; continue
			f.a = Vector3(x.x, Monde.MER, x.z); f.d = Vector3.FORWARD.rotated(Vector3.UP, r.randf() * TAU) * r.randf_range(1.0, 1.7); f.h = r.randf_range(0.7, 1.35); f.t = 0.0; fi.visible = true; _rond(f, 0, f.a); dire("plouf", f.a, 0.22, 1.9)
		if fi.visible:
			var u: float = f.t / 0.95; var y: float = 4.0 * f.h * u * (1.0 - u); fi.position = f.a + f.d * u + Vector3.UP * (y - 0.1); var v: Vector3 = f.d + Vector3.UP * 4.0 * f.h * (1.0 - 2.0 * u); fi.basis = Basis.looking_at(-v.normalized(), Vector3.UP).scaled(Vector3.ONE * 1.25); fi.rotate_object_local(Vector3.UP, sin(f.t * 34.0) * 0.22)
			if u >= 1.0: fi.visible = false; f.t = 0.5; _rond(f, 1, f.a + f.d); dire("plouf", f.a + f.d, 0.40, 1.5)
		elif f.t > 3.0: f.t = -r.randf_range(3.0, 12.0)
func _rond(f: Dictionary, k: int, ou: Vector3) -> void:
	var e: MeshInstance3D = f.ronds[k]; var ma := e.material_override as ShaderMaterial; e.position = ou + Vector3.UP * 0.07; e.visible = true; var tw := create_tween(); tw.tween_method(func(x: float) -> void: ma.set_shader_parameter("age", x), 0.0, 1.0, 1.7); tw.tween_callback(e.hide)
