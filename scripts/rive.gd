class_name Rive extends Node3D
## Le bord du lac : roseaux à massettes dans l'eau peu profonde, nénuphars plus loin, en taches et jamais sur les passages.
var m: Monde
func preparer(mo: Monde) -> void:
	m = mo; var r := RandomNumberGenerator.new(); r.seed = 41; var br := FastNoiseLite.new(); br.seed = 8; br.frequency = 0.055; var ro: Array[Transform3D] = []; var ne: Array[Transform3D] = []; var fl: Array[Transform3D] = []; var n := 0
	while n < 26000 and ro.size() < 520:
		n += 1; var p := _ici(r); var f := Monde.MER - p.y
		if f < -0.12 or f > 0.62 or br.get_noise_2d(p.x, p.z) < 0.10 or _passage(p): continue
		ro.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.7, 1.25)), p - Vector3(0, 0.05, 0)))
	n = 0
	while n < 26000 and ne.size() < 300:
		n += 1; var p := _ici(r); var f := Monde.MER - p.y
		if f < 0.45 or f > 2.3 or br.get_noise_2d(p.x + 300.0, p.z) < 0.24 or _passage(p): continue
		p.y = Monde.MER + r.randf_range(0.012, 0.03); var e := r.randf_range(0.55, 1.5); if ne.any(func(t: Transform3D) -> bool: return t.origin.distance_to(p) < 0.62): continue
		ne.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(e, 1, e)), p)); if r.randf() < 0.16: fl.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.8, 1.25)), p + Vector3(0.08, 0.015, 0.05)))
	_semer(_roseau(), ro, false, 58.0); _semer(_feuille(), ne, true, 70.0); _semer(_fleur(), fl, true, 50.0); print("rive ", ro.size(), " ", ne.size(), " ", fl.size())
func _ici(r: RandomNumberGenerator) -> Vector3: var x := r.randf_range(-80, 8); var z := r.randf_range(-40, 48); return Vector3(x, m.hauteur(x, z), z)
func _passage(p: Vector3) -> bool: return m._c(p.x, p.z, 0) > 0.05 or m._c(p.x, p.z, 1) > 0.3 or Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(-10, 20), Vector2(-33, 14)).distance_to(Vector2(p.x, p.z)) < 3.2
func _semer(me: Mesh, pl: Array[Transform3D], flotte: bool, portee: float) -> void:
	var tas := {}                                                            # par carrés de 22 m : ce qui est derrière la caméra n'est pas dessiné
	for t in pl: var k := Vector2i(floori(t.origin.x / 22.0), floori(t.origin.z / 22.0)); if not tas.has(k): tas[k] = []; 
	for t in pl: tas[Vector2i(floori(t.origin.x / 22.0), floori(t.origin.z / 22.0))].append(t)
	var ma := m.shader("rive", {"flotte": flotte, "portee": portee})
	for k in tas:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = me; mm.instance_count = tas[k].size(); for i in tas[k].size(): mm.set_instance_transform(i, tas[k][i])
		var g := MultiMeshInstance3D.new(); g.multimesh = mm; g.material_override = ma; g.cast_shadow = 0; g.extra_cull_margin = 1.5; add_child(g)
func _brin(st: SurfaceTool, pied: Vector3, pench: Vector3, h: float, l: float, a: Color, b: Color, seg := 3) -> void:
	var c := Vector3(-pench.z, 0, pench.x).normalized() * l; var pr: Array = []
	for i in seg + 1:
		var t := i / float(seg); var q := pied + pench * t * t + Vector3.UP * h * (t - 0.18 * t * t * pench.length()); var la := (1.0 - 0.25 * t) if i < seg else 0.0; pr.append([q - c * la, q + c * la, t])
	for i in seg:
		for q in [[i, 0], [i, 1], [i + 1, 1], [i, 0], [i + 1, 1], [i + 1, 0]]: var t: float = pr[q[0]][2]; st.set_color(a.lerp(b, t)); st.set_uv(Vector2(0, t)); st.set_normal(c.cross(Vector3.UP).normalized()); st.add_vertex(pr[q[0]][q[1]])
func _roseau() -> Mesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var r := RandomNumberGenerator.new(); r.seed = 3
	for k in 8: var a := k * TAU / 8 + r.randf() * 0.6; var d := Vector3(cos(a), 0, sin(a)); _brin(st, d * r.randf_range(0.02, 0.16), d * r.randf_range(0.15, 0.55), r.randf_range(0.85, 1.55), r.randf_range(0.016, 0.027), Color("4d5a3a"), Color("b9ab62"))
	for k in 2:
		var a := r.randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); var h := r.randf_range(1.45, 1.8); var pe := d * 0.12; _brin(st, d * 0.05, pe, h, 0.009, Color("5c6440"), Color("a89a5a"), 2); var o := d * 0.05 + pe * 0.72 + Vector3.UP * h * 0.80
		for s in 5:                                                      # la massette : un petit fût brun à cinq pans
			var u := Vector3(cos(s * TAU / 5), 0, sin(s * TAU / 5)) * 0.021; var v := Vector3(cos((s + 1) * TAU / 5), 0, sin((s + 1) * TAU / 5)) * 0.021; var hh := Vector3(pe.x * 0.2, 0.19, pe.z * 0.2)
			for q in [o + u, o + v, o + v + hh, o + u, o + v + hh, o + u + hh, o + u + hh, o + v + hh, o + hh + Vector3.UP * 0.05]: st.set_color(Color("7a4a30") if s % 2 else Color("5e3826")); st.set_uv(Vector2(0, 0.85)); st.set_normal(u.normalized()); st.add_vertex(q)
	return st.commit()
func _feuille() -> Mesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 13; var pts: Array[Vector3] = []
	for i in n + 1: var a := 0.22 + (TAU - 0.44) * i / n; pts.append(Vector3(cos(a), 0, sin(a)) * 0.30 * (1.0 + 0.05 * sin(a * 5.0)) + Vector3.UP * (0.012 if i % 3 else 0.030))
	for i in n:
		var cl := Color("6f8a4a") if i % 2 else Color("5f7c45")
		for q in [[Vector3(0.03, 0, 0), cl.darkened(0.25)], [pts[i], cl], [pts[i + 1], cl.lightened(0.10)]]: st.set_color(q[1]); st.set_uv(Vector2(0, 0.5)); st.set_normal(Vector3.UP); st.add_vertex(q[0])
	return st.commit()
func _fleur() -> Mesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for e in [[8, 0.15, 0.05, Color("f3c9c4")], [6, 0.10, 0.11, Color("ffeede")], [5, 0.035, 0.09, Color("f2b94a")]]:
		for k in e[0]:
			var a: float = k * TAU / e[0] + e[1] * 9.0; var d := Vector3(cos(a), 0, sin(a)); var c: Vector3 = Vector3(-d.z, 0, d.x) * e[1] * 0.30; var b: Vector3 = d * e[1] * 0.55 + Vector3.UP * e[2] * 0.45; var p: Vector3 = d * e[1] + Vector3.UP * e[2]
			for q in [Vector3(0, 0.01, 0), b - c, b + c, b - c, p, b + c]: st.set_color((e[3] as Color).darkened(0.18) if q.y < 0.02 else e[3]); st.set_uv(Vector2(0, 0.6)); st.set_normal(Vector3.UP); st.add_vertex(q)
	return st.commit()
