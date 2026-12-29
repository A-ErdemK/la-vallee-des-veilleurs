class_name Champs extends Node3D
## Cinq champs de veilleuses, une couleur par foyer : boutons fermés tant que le feu est mort, ouverts quand son onde passe, allumés la nuit.
## Trois distances : la fleur modelée, puis une fleur simplifiée, puis la teinte du sol (canal alpha de la carte de contrôle).
const LIEUX := [[-20.0, 62.0, 23.0, 16.0], [18.0, 13.0, 12.5, 17.0], [74.0, -40.0, 19.0, 14.0], [-80.0, -90.0, 23.0, 14.0], [6.0, -52.0, 17.0, 11.0]]      # les mêmes que CH dans commun.gdshaderinc
const PAS := 10.0
static func masque(x: float, z: float, bruit: float) -> float:
	var u := 9.0
	for l in LIEUX: u = minf(u, Vector2((x - l[0]) / l[2], (z - l[1]) / l[3]).length())
	return pow(1.0 - smoothstep(0.42, 1.12, u + bruit * 0.62), 1.25)

static func _goutte(st: SurfaceTool, c: Vector3, r: float, h: float, a: float, clair: float) -> void:      # deux losanges croisés : la goutte de feu
	for q in 2:
		var d := Vector3(cos(a + q * PI / 2), 0, sin(a + q * PI / 2)) * r; var n := (d.cross(Vector3.UP)).normalized()
		var p := [c - Vector3.UP * h * 0.35, c + d, c + Vector3.UP * h * 0.65, c - d]; var g := [0.55, 0.9, 1.25, 0.9]
		for t in [0, 1, 2, 0, 2, 3]: st.set_color(Color(g[t] * clair, 0, 0, 1)); st.set_normal(n.lerp(Vector3.UP, 0.6).normalized()); st.add_vertex(p[t])

static func _bulbe(st: SurfaceTool, c: Vector3, r: float, h: float, a: float, clair: float) -> void:      # tout près : une goutte pleine, ventre large, col étroit, pointe qui se courbe comme une flamme
	var pt := c + Vector3(cos(a), 0, sin(a)) * r * 0.55 + Vector3.UP * h * 0.72; var bas := c - Vector3.UP * h * 0.34; var an: Array = [[], []]
	for k in 3:
		var d := Vector3(cos(a + k * TAU / 3.0), 0, sin(a + k * TAU / 3.0)); an[0].append([c - Vector3.UP * h * 0.08 + d * r, d]); an[1].append([c + Vector3.UP * h * 0.28 + d * r * 0.55 + Vector3(cos(a), 0, sin(a)) * r * 0.12, d])
	for k in 3:
		var j := (k + 1) % 3; var v := [[bas, Vector3.DOWN, 0.45], [an[0][k][0], an[0][k][1], 0.80], [an[0][j][0], an[0][j][1], 0.80], [an[1][k][0], an[1][k][1], 1.10], [an[1][j][0], an[1][j][1], 1.10], [pt, Vector3.UP, 1.45]]
		for t in [0, 2, 1, 1, 2, 3, 2, 4, 3, 3, 4, 5]: st.set_color(Color(v[t][2] * clair, 0, 0, 1)); st.set_normal((v[t][1] as Vector3).lerp(Vector3.UP, 0.3).normalized()); st.add_vertex(v[t][0])

static func _tige(st: SurfaceTool, a: Vector3, b: Vector3, l: float, cote: Vector3) -> void:
	for v in [a - cote * l, a + cote * l, b + cote * l * 0.6, a - cote * l, b + cote * l * 0.6, b - cote * l * 0.6]: st.set_color(Color(1, 0, 0, 0)); st.set_normal(Vector3.UP); st.add_vertex(v)

static func _touffe(fin: bool, plein := false) -> Mesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var r := RandomNumberGenerator.new(); r.seed = 12
	for k in (5 if fin else 3):
		var a := k * TAU / (5.0 if fin else 3.0) + r.randf() * 0.7; var pied := Vector3(cos(a), 0, sin(a)) * r.randf_range(0.08, 0.30); var h := r.randf_range(0.62, 0.98); var va := Vector3(cos(a), 0, sin(a)); var cote := Vector3(-va.z, 0, va.x)
		if fin:
			var m := pied + va * 0.05 + Vector3.UP * h * 0.62; var s := m + va * 0.09 + Vector3.UP * h * 0.38; var c := s + va * 0.10 + Vector3.UP * 0.0      # la crosse : la tige monte, se penche, et retombe
			_tige(st, pied, m, 0.014, cote); _tige(st, m, s, 0.010, cote); _tige(st, s, c, 0.008, cote)
			var g: Callable = _bulbe if plein else _goutte
			g.call(st, c - Vector3.UP * 0.07, 0.062, 0.19, a, 1.0); g.call(st, m + va * 0.05 + Vector3.UP * h * 0.20, 0.053, 0.165, a + 0.9, 0.94); g.call(st, m - va * 0.02 + Vector3.UP * h * 0.06, 0.045, 0.145, a + 2.1, 0.87); g.call(st, m + cote * 0.04 - Vector3.UP * h * 0.10, 0.035, 0.115, a + 3.6, 0.80)
		else: _goutte(st, pied + Vector3.UP * h * 0.74, 0.115, 0.62, a, 0.95)
	return st.commit()

func semer(m: Monde) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var formes := [_touffe(true, true), _touffe(true), _touffe(false), _touffe(false)]; var portees := [0.0, 7.5, 21.0, 62.0, 125.0]; var r := RandomNumberGenerator.new(); r.seed = 87; var total := 0
	for n in LIEUX.size():
		var l: Array = LIEUX[n]; var mat := m.shader("champ", {"champ": n}); var nx := ceili(l[2] * 2.4 / PAS); var nz := ceili(l[3] * 2.4 / PAS)
		for ix in nx:
			for iz in nz:
				var x0: float = l[0] + (ix - nx * 0.5) * PAS; var z0: float = l[1] + (iz - nz * 0.5) * PAS; var tas: Array[Transform3D] = []; var bas := 1e9; var ht := -1e9
				for e in 330:
					var x := x0 + r.randf() * PAS; var z := z0 + r.randf() * PAS; var k := m._c(x, z, 3); var u := r.randf(); var t := r.randf(); var a := r.randf() * TAU
					if u > k * 0.94 or k < 0.03: continue
					var h := m.hauteur(x, z); bas = minf(bas, h); ht = maxf(ht, h); tas.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * lerpf(0.72, 1.22, t) * lerpf(0.7, 1.0, k)), Vector3(x - x0, h - 0.04, z - z0)))
				if tas.is_empty(): continue
				total += tas.size()
				for q in 4:
					var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = formes[q]; var pas := 2 if q == 3 else 1; mm.instance_count = ceili(tas.size() / float(pas))      # au loin, une touffe sur deux, un peu plus large
					for i in mm.instance_count: mm.set_instance_transform(i, tas[i * pas] if pas == 1 else tas[i * pas].scaled_local(Vector3(1.4, 1.1, 1.4)))
					var g := MultiMeshInstance3D.new(); g.multimesh = mm; g.material_override = mat; g.cast_shadow = 0; g.position = Vector3(x0, 0, z0); g.custom_aabb = AABB(Vector3(-0.5, bas - 0.5, -0.5), Vector3(PAS + 1.0, ht - bas + 2.5, PAS + 1.0))
					g.visibility_range_begin = portees[q]; g.visibility_range_end = portees[q + 1]
					add_child(g)
	print("champs ", total)
