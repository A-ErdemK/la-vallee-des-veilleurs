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
static func _acier(bas: float, haut: float, large: float, ep: float, courbe: float) -> ArrayMesh:      # une lame de sabre : dos épais, fil fin, pointe coupée en biais
	return _grille(8, 26, func(u: float, v: float) -> Vector3:
		var a := u * TAU; var w := large * (1.0 if v < 0.90 else sqrt(maxf(0.0, (1.0 - v) / 0.10))); var x := cos(a); return Vector3(courbe * v * v + large * 0.5 - (large - w) - x * w * 0.5 - (large - w) * 0.0, lerpf(bas, haut, v), sin(a) * ep * (0.35 + 0.65 * smoothstep(-1.0, 0.6, x)) * (1.0 - 0.7 * smoothstep(0.9, 1.0, v))))
static func sabre(j: Joueur, i: int) -> Array:                            # [la lame et sa poignée, son fourreau] ; même axe que la hampe, les deux mains tombent sur la tresse
	var n := Node3D.new(); var f := Node3D.new(); var large: float = [0.036, 0.074, 0.046][i]; var haut: float = [2.02, 2.06, 1.98][i]; var courbe: float = [0.075, 0.035, 0.060][i]; var bas := 1.10
	var acier := j._etoffe(["d4dde4", "4d4a58", "3a2b32"][i], 3); var tresse := j._etoffe(["3f6d78", "5a3a2a", "8a2c2a"][i], 0, 26.0); var metal := j._etoffe(["9fb9c2", "6f6a7a", "b98a4a"][i], 3)
	j._piece(n, j._tour([[0.0, 0.44], [0.021, 0.445], [0.023, 0.48], [0.019, 0.50], [0.0185, 0.78], [0.021, 1.06], [0.022, 1.08], [0.0, 1.082]], 12), tresse); j._piece(n, j._tour([[0.0, 0.425], [0.024, 0.43], [0.025, 0.47], [0.0, 0.475]], 12), metal)
	j._piece(n, j._tour([[0.0, 1.080], [0.062 + large * 0.25, 1.083], [0.066 + large * 0.25, 1.090], [0.062 + large * 0.25, 1.097], [0.0, 1.10]], 24, 0.05, [6.0, 4.0, 5.0][i]), metal)
	var a := Node3D.new(); a.name = "Acier"; n.add_child(a); j._piece(a, _acier(bas, haut, large, [0.0055, 0.012, 0.007][i], courbe), acier)
	var fil := StandardMaterial3D.new(); fil.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; fil.albedo_color = Color(["eef6fa", "b7b1c6", "ff8a3c"][i]); fil.emission_enabled = i == 2; fil.emission = Color("ff6a24"); fil.emission_energy_multiplier = 1.6
	var p := PackedVector3Array(); var r := PackedFloat32Array(); for k in 21: var v := k / 20.0; var w := large * (1.0 if v < 0.90 else sqrt(maxf(0.0, (1.0 - v) / 0.10))); p.append(Vector3(courbe * v * v + large - (large - w) * 0.5 - (large - w) * 0.0, lerpf(bas + 0.02, haut, v), 0.0)); r.append(lerpf([0.0028, 0.0040, 0.0055][i], 0.0008, pow(v, 6.0)))
	for k in 21: var v := k / 20.0; var w := large * (1.0 if v < 0.90 else sqrt(maxf(0.0, (1.0 - v) / 0.10))); p[k].x = courbe * v * v + large * 0.5 - (large - w) + w * 0.5
	j._piece(a, tube(p, r, 1.0, 5), fil).cast_shadow = 0
	var q := PackedVector3Array(); var s := PackedFloat32Array(); for k in 15: var v := k / 14.0; q.append(Vector3(courbe * v * v + large * 0.5, lerpf(bas, haut + 0.05, v), 0)); s.append((large * 0.5 + 0.013) * (1.0 if v < 0.96 else 0.75))
	j._piece(f, tube(q, s, 0.62, 10), j._etoffe(["274049", "2a262e", "3d1b1c"][i], 2)); for v: float in [0.02, 0.22, 0.97]: j._piece(f, j._tour([[large * 0.5 + 0.012, -0.012], [large * 0.5 + 0.019, 0.0], [large * 0.5 + 0.012, 0.012]], 12), metal, Transform3D(Basis.from_scale(Vector3(1, 1, 0.66)), Vector3(courbe * v * v + large * 0.5, lerpf(bas, haut + 0.05, v), 0)))
	return [n, f]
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
