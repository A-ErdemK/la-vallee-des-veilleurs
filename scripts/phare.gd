class_name Phare extends Node3D
## La grande tour est un veilleur de pierre : chapeau de bardeaux, écharpe rouge au vent, une échauguette sur l'épaule, et des fenêtres qui s'éclairent à mesure que la vallée se réveille.
var m: Monde; var c := Vector3.ZERO
var vitres: MultiMeshInstance3D; var places: Array[Transform3D] = []
func batir(mo: Monde, pied: Vector3, haut: Vector3) -> void:
	m = mo; c = pied; var toit := m.shader("toit"); var tour: Material = m.mats["tour"]
	_chapeau(haut + Vector3(0, 8.75, 0), 8.3, 9.4, toit); _echarpe(c + Vector3(0, 40.6, 0), 4.75)
	var fe: Array[Transform3D] = []; var r := RandomNumberGenerator.new(); r.seed = 12
	for n in 3:
		for k in 8:
			if n == 0 and k == 2: continue                                 # la porte est là
			var a := k * TAU / 8; var d := Vector3(cos(a), 0, sin(a)); var ap: float = [7.36, 5.44, 4.24][n]; var pe: float = [0.085, 0.062, 0.05][n]; var h: float = [7.7, 22.7, 36.7][n]
			fe.append(Transform3D(Basis(Vector3.UP, PI / 2 - a) * Basis(Vector3.RIGHT, -pe), c + d * (ap + 1.3 * pe) + Vector3.UP * h).scaled_local(Vector3.ONE * ([1.0, 0.95, 0.85][n] as float)))
	var y0 := 24.6; var ae := -0.35; var de := Vector3(cos(ae), 0, sin(ae)); var pe := c + de * 6.5                                # l'échauguette, en encorbellement
	m._futs(pe + Vector3(0, y0 + 1.7, 0), 2.05, 0.35, 3.4); m._futs(pe + Vector3(0, y0 + 6.2, 0), 1.85, 1.85, 5.6); m._futs(pe + Vector3(0, y0 + 3.6, 0), 2.25, 2.25, 0.5); _chapeau(pe + Vector3(0, y0 + 8.9, 0), 3.5, 3.9, toit, false)
	for k: int in [0, 2, 6]: var a := ae + k * TAU / 8 + TAU / 16.0; var d := Vector3(cos(a), 0, sin(a)); fe.append(Transform3D(Basis(Vector3.UP, PI / 2 - a), pe + d * 1.73 + Vector3.UP * (y0 + 5.1)).scaled_local(Vector3.ONE * 0.6))
	var vi := _multi(_ogive(0.52, 2.7), m.shader("vitre"), fe, true); vi.name = "Vitres"; vitres = vi; places = fe; _multi(_cadre(0.52, 2.7, 0.30, 0.34), tour, fe)
	var po: Array[Transform3D] = [Transform3D(Basis(Vector3.RIGHT, -0.085), c + Vector3(0, 5.45, 7.78))]; _multi(_ogive(1.05, 3.5), m.shader("vitre", {"porte": true}), po, true); _multi(_cadre(1.05, 3.5, 0.5, 0.55), tour, po)
	m._boite(c + Vector3(0, 2.6, 10.2), Vector3(7.4, 5.75, 5.9))                                                                         # le palier, entre l'escalier et la porte
	var co: Array[Transform3D] = []                                         # corbeaux sous chaque couronne
	for x in [[14.95, 7.1, 6], [30.95, 5.35, 5], [42.95, 4.35, 4]]:
		for k in 8:
			var a := k * TAU / 8; var d := Vector3(cos(a), 0, sin(a)); var t := Vector3(-d.z, 0, d.x); var n: int = x[2]; var lar: float = float(x[1]) * 0.80
			for i in n: co.append(Transform3D(Basis(Vector3.UP, PI / 2 - a), c + d * (float(x[1]) + 0.22) + t * lar * ((i + 0.5) / n - 0.5) + Vector3.UP * (float(x[0]) - 0.45)))
	var bm := BoxMesh.new(); bm.size = Vector3(0.42, 0.9, 0.9); _multi(m.user(bm, Transform3D(Basis(), c), INF, 0.5), tour, co)
func _multi(me: Mesh, ma: Material, pl: Array[Transform3D], perso := false) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = perso; mm.mesh = me; mm.instance_count = pl.size(); var g := MultiMeshInstance3D.new(); g.multimesh = mm; g.material_override = ma; g.cast_shadow = 0
	for i in pl.size(): mm.set_instance_transform(i, pl[i]); if perso: mm.set_instance_custom_data(i, Color(float((i * 7 + 3) % 6) / 6.0, fposmod(i * 0.618, 1.0), 0, 0))
	add_child(g); return g
func _contour(l: float, h: float, n := 8) -> Array[Vector2]:                # un arc en tiers-point, du pied gauche au pied droit
	var p: Array[Vector2] = [Vector2(-l, 0)]; var hb := h - l * 1.35
	for i in n + 1: var u := i / float(n) * 2.0 - 1.0; p.append(Vector2(u * l, hb + l * 1.35 * sqrt(maxf(0.0, 1.0 - pow(absf(u), 1.7)))))
	p.append(Vector2(l, 0)); return p
func _ogive(l: float, h: float) -> Mesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var p := _contour(l, h)
	for i in p.size() - 1:
		for q in [Vector2(0, 0.01), p[i], p[i + 1]]: st.set_normal(Vector3.BACK); st.add_vertex(Vector3(q.x, q.y, 0.05))
	return st.commit()
func _cadre(l: float, h: float, ep: float, sail: float) -> Mesh:           # l'encadrement : même arc, plus grand, en relief
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var a := _contour(l, h); var b := _contour(l + ep, h + ep * 1.15)
	for i in a.size() - 1:
		var a0 := Vector3(a[i].x, a[i].y, 0); var a1 := Vector3(a[i + 1].x, a[i + 1].y, 0); var b0 := Vector3(b[i].x, b[i].y, 0); var b1 := Vector3(b[i + 1].x, b[i + 1].y, 0); var z := Vector3(0, 0, sail); var f := Vector3(0, 0, -0.2)
		for q in [[a0 + z, b0 + z, b1 + z, a1 + z], [b0 + z, b0 + f, b1 + f, b1 + z], [a0 + f, a0 + z, a1 + z, a1 + f]]: _quad(st, q)
	var s := l + ep + 0.12; for q in [[Vector3(-s, 0, sail + 0.12), Vector3(-s, 0.0, -0.2), Vector3(s, 0.0, -0.2), Vector3(s, 0, sail + 0.12)], [Vector3(-s, -0.28, sail + 0.12), Vector3(-s, 0, sail + 0.12), Vector3(s, 0, sail + 0.12), Vector3(s, -0.28, sail + 0.12)]]: _quad(st, q)
	return st.commit()
func _quad(st: SurfaceTool, q: Array) -> void:
	var n: Vector3 = ((q[2] as Vector3) - q[0]).cross((q[1] as Vector3) - q[0]).normalized()
	for k in [0, 1, 2, 0, 2, 3]: st.set_normal(n); st.set_uv(Vector2.ZERO); st.add_vertex(q[k])
func _chapeau(p: Vector3, r: float, h: float, ma: Material, solide := true) -> void:      # le profil d'un chapeau de paille, en rangs qui se recouvrent
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 13; var cotes := 28; var pr := func(t: float) -> Vector2: return Vector2(r * pow(1.0 - t, 1.45) + 0.05, h * pow(t, 1.10) - 0.10 * r * pow(1.0 - t, 6.0))
	var pli := func(a: float, t: float) -> float: return 1.0 + 0.030 * sin(a * 3.0 + 1.0) * (1.0 - t) + 0.018 * sin(a * 7.0)
	for i in n:
		var b: Vector2 = pr.call(i / float(n)); var g: Vector2 = pr.call((i + 1) / float(n)); var ep := 0.020 * r
		for k in cotes:
			var a0 := k * TAU / cotes; var a1 := (k + 1) * TAU / cotes; var d0 := Vector3(sin(a0), 0, cos(a0)) * float(pli.call(a0, i / float(n))); var d1 := Vector3(sin(a1), 0, cos(a1)) * float(pli.call(a1, i / float(n)))
			var q := [d0 * (b.x + ep) + Vector3.UP * (b.y - ep), d0 * g.x + Vector3.UP * g.y, d1 * g.x + Vector3.UP * g.y, d1 * (b.x + ep) + Vector3.UP * (b.y - ep)]; var nn: Vector3 = ((q[2] as Vector3) - q[0]).cross((q[1] as Vector3) - q[0]).normalized()
			var uv := [Vector2(k / float(cotes), i / float(n) + 0.001), Vector2(k / float(cotes), (i + 1) / float(n) - 0.001), Vector2((k + 1) / float(cotes), (i + 1) / float(n) - 0.001), Vector2((k + 1) / float(cotes), i / float(n) + 0.001)]
			for o in [0, 1, 2, 0, 2, 3]: st.set_normal(nn); st.set_uv(uv[o]); st.add_vertex(q[o])
			if i == 0:                                                       # le dessous du bord, qu'on voit d'en bas
				var e := [d0 * (b.x + ep) + Vector3.UP * (b.y - ep), d1 * (b.x + ep) + Vector3.UP * (b.y - ep), d1 * r * 0.55 + Vector3.UP * 0.06, d0 * r * 0.55 + Vector3.UP * 0.06]
				for o in [0, 1, 2, 0, 2, 3]: st.set_normal(Vector3(0, -1, 0)); st.set_uv(Vector2((k + (1 if o in [1, 2] else 0)) / float(cotes), 0.0)); st.add_vertex(e[o])
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = ma; add_child(mi); mi.global_position = p
	var pts := PackedVector3Array(); for t in [0.0, 1.0]: var b: Vector2 = pr.call(t); for k in 12: pts.append(Vector3(sin(k * TAU / 12) * b.x, b.y, cos(k * TAU / 12) * b.x))
	var s := ConvexPolygonShape3D.new(); s.points = pts
	if solide: s = null; var cs := ConcavePolygonShape3D.new(); cs.backface_collision = true; cs.set_faces(mi.mesh.get_faces()); m.bloc(cs, Transform3D(Basis(), p))
	else: m.bloc(s, Transform3D(Basis(), p))
func _echarpe(p: Vector3, r: float) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var nu := 32; var nv := 6
	for i in nu + 1:
		for k in nv + 1: var a := i * TAU / nu; var b := k * PI / nv; var e := 0.55 + 0.10 * sin(a * 3.0); var d := Vector3(sin(a), 0, cos(a)); st.set_uv(Vector2(i / float(nu), k / float(nv))); st.set_normal((d * sin(b) + Vector3.UP * cos(b)).normalized()); st.add_vertex(d * (r - 0.15 + sin(b) * e) + Vector3.UP * (cos(b) * 1.15 + 0.22 * sin(a * 2.0)))
	for i in nu:
		for k in nv: var q := i * (nv + 1) + k; for o in [q, q + nv + 1, q + 1, q + 1, q + nv + 1, q + nv + 2]: st.add_index(o)
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = m.shader("echarpe", {"noeud": true}); add_child(mi); mi.global_position = p; mi.cast_shadow = 0
	for k in 2:
		var s2 := SurfaceTool.new(); s2.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 40
		for i in n + 1:
			for j in 4: s2.set_uv(Vector2(j / 3.0, i / float(n))); s2.set_normal(Vector3.BACK); s2.add_vertex(Vector3(i * 0.4, j * 0.5, 0))
		for i in n:
			for j in 3: var q := i * 4 + j; for o in [q, q + 4, q + 1, q + 1, q + 4, q + 5]: s2.add_index(o)
		var t := MeshInstance3D.new(); t.mesh = s2.commit(); t.material_override = m.shader("echarpe", {"retard": 0.0 if k == 0 else 1.9}); t.cast_shadow = 0; t.custom_aabb = AABB(Vector3(-20, -20, -20), Vector3(40, 30, 40)); add_child(t); t.global_position = p + Vector3(0.92, 0, 0.38).normalized() * (r + 0.35) + Vector3(-0.38, -0.2 - 0.5 * k, 0.92) * (0.5 - k)
