class_name Moments extends Node3D
## Chaque grand feu change la vallée à sa façon, et pour toujours : lampes du sentier, bateaux de papier, neige du sommet, vol d'oiseaux, étoiles filantes.
const BATEAUX := 40; const VOL := 22
var jeu: Node; var m: Monde; var fait := [-1.0, -1.0, -1.0, -1.0, -1.0]; var t := 0.0
var lampes: MultiMesh; var halos: MultiMesh; var l_pos := PackedVector3Array(); var l_t := PackedFloat32Array(); var l_a := PackedFloat32Array()
var bateaux: MultiMesh; var feux_b: MultiMesh; var b_but := PackedVector3Array(); var b_noeuds: Array[Node3D] = []; var vol: MultiMeshInstance3D; var neige: MultiMeshInstance3D; var filantes: Array = []; var att_f := 0.0; var pluie := 0

func _mm(me: Mesh, ma: Material, n: int) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = me; mm.instance_count = n; var x := MultiMeshInstance3D.new(); x.multimesh = mm; x.material_override = ma; x.cast_shadow = 0; x.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(x); return x
func _uni(c: String) -> StandardMaterial3D: var s := StandardMaterial3D.new(); s.albedo_color = Color(c); s.roughness = 1.0; s.metallic_specular = 0.1; return s
func _tri(pts: Array) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in pts: st.add_vertex(p)
	st.generate_normals(); return st.commit()
func _cyl(h: float, b: float, l: float, c := 8) -> CylinderMesh: var x := CylinderMesh.new(); x.top_radius = h; x.bottom_radius = b; x.height = l; x.radial_segments = c; x.rings = 1; return x

func preparer(mo: Monde) -> void:
	m = mo; process_mode = Node.PROCESS_MODE_PAUSABLE; _sentier(); _lac(); _sommet(); _envol(); _etoiles()

func _sentier() -> void:                                                 # une lampe tous les treize mètres, d'un côté puis de l'autre
	var bases: Array[Transform3D] = []; var cote := 1.0
	for ch in Monde.CHEMINS:
		var reste := 7.0
		for i in (ch as Array).size() - 1:
			var a := Vector2(ch[i][0], ch[i][1]); var b := Vector2(ch[i + 1][0], ch[i + 1][1]); var l := a.distance_to(b); var d := (b - a) / l; var x := reste
			while x < l:
				for essai in 2:
					var s := cote * (1.0 if essai == 0 else -1.0); var p := a + d * x + Vector2(-d.y, d.x) * 2.7 * s; var ok := m.hauteur(p.x, p.y) > Monde.MER + 0.35 and m.normale(p.x, p.y).y > 0.72
					for q in Monde.LIEUX: if p.distance_to(Vector2(q[0], q[1])) < q[2] * 0.95 and q[2] < 10.0: ok = false
					if ok: bases.append(Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y) + (0.0 if s > 0.0 else PI)), Vector3(p.x, m.hauteur(p.x, p.y) - 0.08, p.y))); break
				cote = -cote; x += 6.5
			reste = x - l
	var st := SurfaceTool.new(); st.append_from(_cyl(0.15, 0.24, 0.34), 0, Transform3D(Basis(), Vector3(0, 0.12, 0))); st.append_from(_cyl(0.045, 0.06, 2.0, 6), 0, Transform3D(Basis(Vector3.FORWARD, 0.04), Vector3(0, 1.1, 0))); st.append_from(_cyl(0.03, 0.035, 0.62, 6), 0, Transform3D(Basis(Vector3.FORWARD, 1.30), Vector3(0.30, 2.02, 0))); st.append_from(_cyl(0.012, 0.012, 0.20, 5), 0, Transform3D(Basis(), Vector3(0.52, 1.99, 0))); st.append_from(_cyl(0.02, 0.21, 0.13, 8), 0, Transform3D(Basis(), Vector3(0.52, 1.86, 0))); st.append_from(_cyl(0.10, 0.05, 0.05, 8), 0, Transform3D(Basis(), Vector3(0.52, 1.47, 0))); st.generate_normals()
	var po := _mm(st.commit(), m.shader("etoffe", {"teinte": Color("5a4032"), "genre": 2, "grain": 0.35}), bases.size()); po.cast_shadow = 1; var pap := SurfaceTool.new(); pap.append_from(_cyl(0.11, 0.09, 0.16, 10), 0, Transform3D(Basis(), Vector3(0, 0.08, 0))); pap.append_from(_cyl(0.09, 0.11, 0.17, 10), 0, Transform3D(Basis(), Vector3(0, -0.085, 0)))
	lampes = _mm(pap.commit(), m.shader("lampe"), bases.size()).multimesh; var q := QuadMesh.new(); q.size = Vector2.ONE * 2.6; halos = _mm(q, m.shader("lueur", {"teinte": Color("ffa550"), "force": 0.62}), bases.size()).multimesh; var o: Vector2 = Vector2(Monde.LIEUX[1][0], Monde.LIEUX[1][1])
	for i in bases.size():
		po.multimesh.set_instance_transform(i, bases[i]); var p := bases[i] * Vector3(0.52, 1.65, 0); l_pos.append(p); l_t.append(o.distance_to(Vector2(p.x, p.z)) * 0.055); l_a.append(0.0); lampes.set_instance_transform(i, Transform3D(bases[i].basis, p)); lampes.set_instance_custom_data(i, Color(0, 0, 0, 0)); halos.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.001), p)); halos.set_instance_custom_data(i, Color(i * 3.7, i * 1.9, 0, 1))

func _lac() -> void:                                                     # des bateaux de papier partent de l'îlot et se dispersent
	var a := Vector3(0, 0.26, 0.52); var r := Vector3(0, 0.26, -0.52); var g := Vector3(0.24, 0.15, 0); var d := Vector3(-0.24, 0.15, 0); var k1 := Vector3(0, -0.04, 0.26); var k2 := Vector3(0, -0.04, -0.26); var s := Vector3(0, 0.56, 0); var s1 := Vector3(0.02, 0.10, 0.24); var s2 := Vector3(-0.02, 0.10, -0.24)
	var me := _tri([a, g, k1, g, k2, k1, g, r, k2, a, k1, d, d, k1, k2, d, k2, r, s, s1, s2, s, s2, s1]); var c := Vector2(Monde.LIEUX[2][0], Monde.LIEUX[2][1]); var h := RandomNumberGenerator.new(); h.seed = 9; var essais := 0
	while b_but.size() < BATEAUX and essais < 900:
		essais += 1; var an := h.randf() * TAU; var ra := h.randf_range(11.0, 36.0); var p := c + Vector2(cos(an), sin(an)) * ra; var ok := true
		for e in [Vector2.ZERO, Vector2(1.2, 0), Vector2(-1.2, 0), Vector2(0, 1.2), Vector2(0, -1.2)]: if m.hauteur(p.x + e.x, p.y + e.y) > Monde.MER - 0.45: ok = false
		for q in b_but: if Vector2(q.x, q.z).distance_to(p) < 2.6: ok = false
		if ok: b_but.append(Vector3(p.x, Monde.MER, p.y))
	var x := _mm(me, m.shader("oiseau"), b_but.size()); bateaux = x.multimesh; var qm := QuadMesh.new(); qm.size = Vector2.ONE * 2.2; var y := _mm(qm, m.shader("lueur", {"teinte": Color("ff9d4a"), "force": 0.5}), b_but.size()); feux_b = y.multimesh; b_noeuds = [x, y]
	for n in b_noeuds: n.visible = false; (n as MultiMeshInstance3D).custom_aabb = AABB(Vector3(c.x - 40, 0, c.y - 40), Vector3(80, 12, 80))
	for i in b_but.size(): feux_b.set_instance_custom_data(i, Color(i * 2.3, i * 5.1, 0, 1))
func _placer(age: float) -> void:
	var c := Vector2(Monde.LIEUX[2][0], Monde.LIEUX[2][1])
	for i in b_but.size():
		var e := clampf((age - (i % 13) * 0.22) / (9.0 + i % 5), 0.0, 1.0); var u := 1.0 - pow(1.0 - e, 2.4); var f := b_but[i]; var d := (Vector2(f.x, f.z) - c); var p2 := c + d.normalized() * lerpf(9.5, d.length(), u) + Vector2(sin(t * 0.21 + i), cos(t * 0.17 + i * 1.7)) * 0.7 * u; var n := sin(t * 1.3 + i * 2.1)
		var ba := Basis(Vector3.UP, atan2(d.x, d.y) + sin(t * 0.13 + i * 0.9) * 0.9) * Basis(Vector3.FORWARD, n * 0.07) * Basis(Vector3.RIGHT, sin(t * 1.1 + i) * 0.05); var s := smoothstep(0.0, 0.06, e); var p := Vector3(p2.x, Monde.MER + 0.05 + n * 0.035, p2.y)
		bateaux.set_instance_transform(i, Transform3D(ba.scaled(Vector3.ONE * maxf(0.001, s * 1.15)), p)); feux_b.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * maxf(0.001, s)), p + Vector3.UP * 0.34))

func _sommet() -> void:                                                 # la première neige ne tombe que là-haut
	var q := QuadMesh.new(); q.size = Vector2.ONE * 2.0; neige = _mm(q, m.shader("neige"), 700); neige.visible = false; neige.custom_aabb = AABB(Vector3(-20, -2, -20), Vector3(44, 20, 40)); var l: Array = Monde.LIEUX[3]; neige.position = Vector3(l[0], l[4] - 3.0, l[1])
	for i in 700: neige.multimesh.set_instance_transform(i, Transform3D()); neige.multimesh.set_instance_custom_data(i, Color(randf(), randf(), randf(), randf()))

func _envol() -> void:
	var a := Vector3(0, 0.02, 0.34); var b := Vector3(0.05, 0, 0.06); var c := Vector3(-0.05, 0, 0.06); var h := Vector3(0, 0.07, 0.06); var q := Vector3(0, 0.01, -0.22); var s := Vector3(0, -0.06, 0.06); var tr := [a, h, b, a, c, h, h, q, b, h, c, q, a, b, s, a, s, c, s, b, q, s, q, c]
	for x in [1.0, -1.0]: tr.append_array([Vector3(0.03 * x, 0.03, 0.13), Vector3(0.36 * x, 0.05, 0.10), Vector3(0.03 * x, 0.02, -0.12), Vector3(0.36 * x, 0.05, 0.10), Vector3(0.80 * x, 0.02, -0.16), Vector3(0.03 * x, 0.02, -0.12)])
	vol = _mm(_tri(tr), m.shader("volee"), VOL); vol.visible = false; vol.custom_aabb = AABB(Vector3(-140, 0, -140), Vector3(280, 140, 280))
	for i in VOL: vol.multimesh.set_instance_custom_data(i, Color(fmod(i * 0.618, 1.0), 0, 0, 0))
func _route(u: float) -> Vector3:                                        # une spirale au-dessus du feu, puis de grands tours de la vallée
	var l: Array = Monde.LIEUX[4]; var o := Vector3(l[0], l[4] + 2.0, l[1]); var a := u * 1.5; var s := o + Vector3(cos(a) * (2.0 + u * 1.1), maxf(0.0, u) * 3.0, sin(a) * (2.0 + u * 1.1)); var g := u * 0.105 + 3.6; var v := Vector3(cos(g) * 78.0, 60.0 + sin(u * 0.23) * 7.0, -18.0 + sin(g) * 74.0); return s.lerp(v, smoothstep(6.0, 15.0, u))
func _voler(age: float) -> void:
	for i in VOL:
		var u := age - i * 0.16; var g := float(i); var ec := Vector3(sin(g * 2.4) * 3.6, sin(g * 1.7 + t * 0.6) * 1.5, cos(g * 3.1) * 3.6) * smoothstep(0.5, 7.0, u); var p := _route(u) + ec; var d := _route(u + 0.25) + ec - p; if d.length() < 0.01: d = Vector3.FORWARD
		vol.multimesh.set_instance_transform(i, Transform3D(Basis.looking_at(-d.normalized(), Vector3.UP).scaled(Vector3.ONE * 1.5 * smoothstep(0.0, 0.8, u) + Vector3.ONE * 0.001), p))

func _etoiles() -> void:
	for k in 7: var q := QuadMesh.new(); q.size = Vector2(1, 1); var x := MeshInstance3D.new(); x.mesh = q; x.material_override = m.shader("filante"); x.cast_shadow = 0; x.visible = false; x.extra_cull_margin = 9999.0; x.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(x); filantes.append([x, 9.0, Vector3.ZERO, Vector3.ZERO, 1.0])
func _filer() -> void:
	for f in filantes:
		if f[1] < 1.0: continue
		var c: Basis = get_viewport().get_camera_3d().global_basis; var az := atan2(-c.z.x, -c.z.z) + randf_range(-0.75, 0.75); var el := randf_range(0.34, 0.78); f[2] = Vector3(sin(az) * cos(el), sin(el), cos(az) * cos(el)); var lat: Vector3 = f[2].cross(Vector3.UP).normalized(); f[3] = (lat * (1.0 if randf() < 0.8 else -1.0) - Vector3.UP * randf_range(0.45, 0.8)).normalized(); f[1] = 0.0; f[4] = randf_range(0.75, 1.25); return

func chauffer(cam: Camera3D) -> void:                                    # derrière le rideau, on montre tout une fois : plus d'accroc à la première apparition
	var av := cam.global_transform; var l: Array = [neige, vol, b_noeuds[0], b_noeuds[1]]; for f in filantes: l.append(f[0])
	for b in jeu.petits.bougies: l.append(b[0])
	var vu := l.map(func(x: Node3D) -> bool: return x.visible); for x in l: x.visible = true
	for f in filantes: f[0].global_position = Vector3(0, 60, 0)
	for x in [[Vector3(-62, 15, 40), Vector3(-38, 4, 8)], [Vector3(73, 38, 16), Vector3(73, 32, -8)], [Vector3(0, 70, 110), Vector3(0, 20, 0)]]:
		cam.look_at_from_position(x[0], x[1]); for k in 3: await get_tree().process_frame
	for i in l.size(): l[i].visible = vu[i]
	await _chauffer_feu(cam)
	await jeu.combat.chauffer(cam)
	cam.global_transform = av

func _chauffer_feu(cam: Camera3D) -> void:                               # le premier feu est le plus grand moment du début : sa flamme, son ombre étoilée et l'image d'encre ont déjà été dessinées une fois
	var f: Feu = jeu.feux[0]; var la: Array = [f.col, f.air, f.lumiere] + f.flammes; var neuf: bool = not f.allume; var c := f.global_position; cam.look_at_from_position(c + Vector3(0, 5, 11), c + Vector3.UP * 2.0)
	if neuf: for n in la: n.visible = true
	if neuf: f.lumiere.light_energy = 2.0; f.lumiere.shadow_enabled = true; f.braises.emitting = true; f.fumee.emitting = true; for x in f.flammes: x.scale = Vector3.ONE * 0.5
	var pl := Control.new(); pl.mouse_filter = Control.MOUSE_FILTER_IGNORE; jeu.ui.racine.add_child(pl); jeu.ui.racine.move_child(pl, 0); var x := 0
	for n in ["impact", "titre", "trait_titre", "filtre", "nom_feu", "fil_feu", "silence"]: var r := ColorRect.new(); r.size = Vector2(24, 24); r.position = Vector2(x, 0); x += 30; r.material = jeu.m.shader(n); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; pl.add_child(r)
	var l3: Array[MeshInstance3D] = []
	for n in ["enseigne", "fil"]: var q := QuadMesh.new(); var mi := MeshInstance3D.new(); mi.mesh = q; mi.material_override = jeu.m.shader(n); mi.cast_shadow = 0; mi.extra_cull_margin = 4.0; add_child(mi); mi.global_position = c + Vector3(l3.size() * 1.5, 5, 6); l3.append(mi)
	for k in 4: await get_tree().process_frame
	pl.queue_free(); for mi in l3: mi.queue_free()
	if neuf: for n in la: n.visible = false
	if neuf: f.lumiere.light_energy = 0.0; f.lumiere.shadow_enabled = false; f.braises.emitting = false; f.braises.restart(); f.braises.emitting = false; f.fumee.emitting = false

func jouer(n: int, vite := false) -> void:
	if n < 0 or n > 4 or fait[n] >= 0.0: return
	fait[n] = 60.0 if vite else 0.0
	match n:
		0: if vite: for i in l_a.size(): _allumer_lampe(i, 1.0)
		1: for x in b_noeuds: x.visible = true
		2: neige.visible = true
		3: vol.visible = true; if not vite: for k in 4: _cri(0.3 + k * 0.45, 0.9 + k * 0.12)
		4:
			if vite: att_f = 20.0
			else: pluie = 26; att_f = 0.0
func _cri(d: float, h: float) -> void: await get_tree().create_timer(d).timeout; jeu.so.jouer("oiseau", 0.6, h, 0.05)
func _allumer_lampe(i: int, a: float) -> void: l_a[i] = a; lampes.set_instance_custom_data(i, Color(minf(a, 1.0), 0, 0, 0)); halos.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * maxf(0.001, a)), l_pos[i]))

func _process(dt: float) -> void:
	if jeu == null or not jeu.pret: return
	t += dt; for i in 5: if fait[i] >= 0.0: fait[i] += dt
	var cam := get_viewport().get_camera_3d(); if cam == null: return
	var o := cam.global_position
	if fait[0] >= 0.0 and fait[0] < 16.0:
		for i in l_a.size():
			var e: float = fait[0] - 0.9 - l_t[i]; if e <= 0.0 or l_a[i] == 1.0: continue
			if l_a[i] == 0.0 and l_pos[i].distance_to(o) < 90.0: jeu.so.jouer("luciole", 0.30, pow(2.0, [-12, -9, -7, -5, -2, 0, 3, 5][i % 8] / 12.0), 0.0)
			_allumer_lampe(i, 1.0 if e > 0.9 else maxf(0.01, 1.0 - exp(-7.0 * e) * cos(11.0 * e)))
	if fait[1] >= 0.0 and Vector2(o.x + 40.0, o.z - 12.0).length() < 190.0: _placer(fait[1] - 0.8)
	if fait[2] >= 0.0 and fait[2] < 62.0: (neige.material_override as ShaderMaterial).set_shader_parameter("force", smoothstep(0.3, 4.0, fait[2]))
	if fait[3] >= 0.0: _voler(fait[3] - 0.6)
	if fait[4] >= 0.0:
		att_f -= dt
		if att_f <= 0.0:
			if pluie > 0:
				pluie -= 1; att_f = randf_range(0.10, 0.55); _filer()
				if pluie % 4 == 0: jeu.so.jouer("souffle", 0.22, 1.9, 0.15)
			else: att_f = randf_range(9.0, 24.0); if jeu.heure > 0.4: _filer()
	for f in filantes:
		if f[1] >= 1.0: continue
		f[1] += dt / f[4]; var x: MeshInstance3D = f[0]; x.visible = f[1] < 1.0; var u: float = f[1]; var tete: Vector3 = o + f[2] * 560.0 + f[3] * (u * 230.0 - 60.0); var lg := 130.0 * smoothstep(0.0, 0.35, u) + 4.0; var z: Vector3 = (o - tete).normalized(); var ax: Vector3 = (f[3] - z * z.dot(f[3])).normalized()
		x.global_transform = Transform3D(Basis(ax * lg, z.cross(ax) * 7.0, z), tete - ax * lg * 0.5); (x.material_override as ShaderMaterial).set_shader_parameter("force", smoothstep(0.0, 0.12, u) * smoothstep(1.0, 0.45, u))
