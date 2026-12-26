class_name Tenue
## Pièces de la tenue du veilleur, fabriquées par le calcul : épaulière de fer, brassards, hampe d'allumeur.
static func _grille(nu: int, nv: int, f: Callable) -> ArrayMesh:          # f(u, v) -> point ; u et v de 0 à 1
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in nv + 1:
		for i in nu + 1: st.set_uv(Vector2(i / float(nu), j / float(nv))); st.add_vertex(f.call(i / float(nu), j / float(nv)))
	for j in nv:
		for i in nu:
			var q := j * (nu + 1) + i
			for k in [q, q + nu + 1, q + 1, q + 1, q + nu + 1, q + nu + 2]: st.add_index(k)
	st.generate_normals(); return st.commit()
static func lame(x0: float, x1: float, r0: float, r1: float, ouv: float) -> ArrayMesh:      # une lame de l'épaulière : demi-coque autour du bras (axe x, bras tendu), pointe vers le bas du bras
	return _grille(20, 6, func(u: float, v: float) -> Vector3:
		var a := (u * 2.0 - 1.0) * ouv; var r := lerpf(r0, r1, sin(v * PI * 0.5)) + 0.006 * smoothstep(0.8, 1.0, v); var bec := 0.030 * v * pow(maxf(0.0, cos(a)), 3.0)
		return Vector3(lerpf(x0, x1, v) + bec, cos(a) * r, sin(a) * r * 1.05))
static func genou() -> ArrayMesh:                                         # plaque de genou, en amande, arête au milieu
	return _grille(12, 10, func(u: float, v: float) -> Vector3:
		var a := (u * 2.0 - 1.0) * 1.05 * sqrt(maxf(0.02, sin(PI * lerpf(0.10, 0.97, v)))); var r := 0.094 + 0.012 * exp(-pow(a / 0.22, 2.0)); return Vector3(sin(a) * r, lerpf(0.085, -0.095, v), cos(a) * r))
static func tube(pts: PackedVector3Array, ray: PackedFloat32Array, plat := 1.0, seg := 8) -> ArrayMesh:   # tige qui suit une courbe dans le plan xy ; plat < 1 : lame
	var n := pts.size()
	return _grille(seg, n - 1, func(u: float, v: float) -> Vector3:
		var i := clampi(int(round(v * (n - 1))), 0, n - 1); var t := (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized(); var cote := Vector3(-t.y, t.x, 0.0); var a := u * TAU
		return pts[i] + cote * cos(a) * ray[i] + Vector3(0, 0, 1) * sin(a) * ray[i] * plat)
const LONG := 1.96                                                       # longueur de la hampe
static func crochet() -> ArrayMesh:                                       # le fer : une crosse en croissant, qui finit en pointe
	var p := PackedVector3Array(); var r := PackedFloat32Array(); var n := 26
	for i in n + 1:
		var k := i / float(n); var a := lerpf(PI, -PI * 0.42, k); var ray := lerpf(0.150, 0.118, k); p.append(Vector3(0.150 + cos(a) * ray, LONG - 0.20 + sin(a) * ray * 1.25, 0)); r.append(0.004 + 0.024 * pow(sin(PI * clampf(0.16 + 0.84 * k, 0, 1)), 0.8))
	return tube(p, r, 0.42, 8)
static func dard() -> ArrayMesh:                                          # la pointe, dans l'axe de la hampe
	return tube(PackedVector3Array([Vector3(0, LONG - 0.26, 0), Vector3(-0.004, LONG - 0.18, 0), Vector3(-0.014, LONG - 0.06, 0), Vector3(-0.034, LONG + 0.10, 0), Vector3(-0.062, LONG + 0.21, 0)]), PackedFloat32Array([0.022, 0.030, 0.027, 0.015, 0.001]), 0.40, 8)
static func hampe(j: Joueur, mat_braise: ShaderMaterial) -> Node3D:        # origine au talon, la hampe monte le long de y
	var h := Node3D.new(); h.name = "Hampe"; var fer := j._etoffe("4b4f5c", 3); var bois := j._etoffe("3a251c", 2)
	j._piece(h, j._tour([[0.0, 0.0], [0.013, 0.05], [0.019, 0.16], [0.0165, 0.45], [0.0165, 1.2], [0.019, LONG - 0.24]], 10), bois); j._piece(h, j._tour([[0.0, -0.05], [0.017, 0.02], [0.024, 0.15], [0.020, 0.16]], 10), fer)
	for y in [0.62, 0.66, 1.18, 1.22, LONG - 0.27]: j._piece(h, j._tour([[0.018, -0.010], [0.0245, 0.0], [0.018, 0.010]], 10), fer, Transform3D(Basis(), Vector3(0, y, 0)))
	j._piece(h, j._tour([[0.0205, -0.17], [0.0225, -0.08], [0.0225, 0.08], [0.0205, 0.17]], 10), j._etoffe("a8391f"), Transform3D(Basis(), Vector3(0, 0.92, 0)))
	j._piece(h, crochet(), fer); j._piece(h, dard(), fer)
	var pan := Node3D.new(); pan.name = "Braise"; h.add_child(pan); pan.position = Vector3(0.150, LONG - 0.045, 0)               # la cage pend au creux du croissant
	j._piece(pan, j._tour([[0.004, 0.02], [0.004, -0.06]], 5), fer); j._piece(pan, j._tour([[0.0, -0.055], [0.036, -0.075], [0.042, -0.085], [0.036, -0.088]], 8), fer); j._piece(pan, j._tour([[0.036, -0.170], [0.042, -0.176], [0.030, -0.192], [0.0, -0.215]], 8), fer)
	for k in 4: j._piece(pan, j._tour([[0.0032, -0.082], [0.0032, -0.176]], 4), fer, Transform3D(Basis(), Vector3(cos(k * TAU / 4) * 0.037, 0, sin(k * TAU / 4) * 0.037)))
	if j.boule == null: j.boule = MeshInstance3D.new(); var qb := QuadMesh.new(); qb.size = Vector2(1.8, 1.8); j.boule.mesh = qb; j.boule.material_override = j.monde.shader("boule", {"charge": 0.0, "serre": 0.0}); j.boule.cast_shadow = 0; j.boule.extra_cull_margin = 1.0; j.boule.visible = false; pan.add_child(j.boule); j.boule.position.y = -0.14
	j._piece(pan, j._tour([[0.0, -0.092], [0.018, -0.112], [0.026, -0.140], [0.020, -0.166], [0.0, -0.176]], 10), mat_braise); return h
