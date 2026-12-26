class_name Marques extends Node3D
## Ce que les grands adversaires laissent au sol : l'ombre qui annonce, la terre qui s'ouvre.
const DUREE := 7.0
var combat: Combat; var m: Monde; var ombre: MeshInstance3D; var mo_: ShaderMaterial; var ombre_f := 0.0; var fentes: Array[MeshInstance3D] = []; var ages: Array[float] = [99.0, 99.0, 99.0]; var ifn := 0
func preparer(c: Combat) -> void:
	combat = c; m = c.m; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; process_priority = 5
	ombre = _boite(Vector3(11, 2.6, 11), "ombre_battant"); mo_ = ombre.material_override
	var me := _plaque(); var ma := RandomNumberGenerator.new(); ma.seed = 7
	for k in 3:
		var f := _boite(Vector3(7.4, 1.8, 7.4), "fracture"); fentes.append(f); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = me; mm.instance_count = 18
		for i in 18:                                                       # debout au bord des fentes, penchées vers le dehors
			var a := i * TAU / 10.0 + ma.randf_range(-0.2, 0.2); var p := Vector3(sin(a), 0, cos(a)) * ma.randf_range(0.72, 1.12); var de := p.normalized()
			if i >= 10: var s := -1.0 if i % 2 == 0 else 1.0; p = Vector3(s * ma.randf_range(0.30, 0.42), 0, [1.45, 1.6, 2.2, 2.35, -1.3, -1.5, -2.2, -2.4][i - 10]); de = Vector3(s, 0, 0)
			var e := ma.randf_range(0.55, 1.0) * (1.0 if i < 10 else 0.72); var b := Basis(Vector3.UP.cross(de), ma.randf_range(0.35, 0.85)) * Basis(Vector3.UP, atan2(de.x, de.z)) * Basis.from_scale(Vector3(e * ma.randf_range(0.8, 1.3), e, e))
			mm.set_instance_transform(i, Transform3D(b, p)); mm.set_instance_custom_data(i, Color(ma.randf(), e, ma.randf(), 0))
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m.shader("motte"); mi.cast_shadow = 0; mi.name = "mottes"; f.add_child(mi)
func _boite(t: Vector3, s: String) -> MeshInstance3D:
	var b := BoxMesh.new(); b.size = t; var n := MeshInstance3D.new(); n.mesh = b; n.material_override = m.shader(s); n.cast_shadow = 0; n.visible = false; (n.material_override as ShaderMaterial).render_priority = -5; add_child(n); return n
func _plaque() -> ArrayMesh:                                              # un éclat de sol : dessus plat à cinq côtés, dessous arraché
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(-1); var h: Array[Vector3] = []; var b: Array[Vector3] = []
	for i in 5: var a: float = i * TAU / 5.0 + [0.0, 0.2, -0.15, 0.1, -0.2][i]; var r: float = [0.30, 0.36, 0.27, 0.34, 0.31][i]; h.append(Vector3(sin(a) * r, 0.10, cos(a) * r)); b.append(Vector3(sin(a) * r * 0.55, -0.20 - 0.05 * (i % 2), cos(a) * r * 0.55))
	var f := func(l: Array) -> void:
		for v: Vector3 in l: st.set_uv(Vector2(0, smoothstep(-0.25, 0.1, v.y))); st.add_vertex(v)
	for i in 5: var k := (i + 1) % 5; f.call([Vector3(0, 0.12, 0), h[k], h[i]]); f.call([h[i], h[k], b[i]]); f.call([h[k], b[k], b[i]])
	st.generate_normals(); return st.commit()
func _caler(n: Node3D, p: Vector3, dir: Vector3) -> void:                  # posé sur le sol, incliné comme lui, tourné dans le sens du coup
	var h := func(q: Vector3) -> float: var s: Dictionary = combat.j._rayon(q + Vector3.UP * 1.4, q + Vector3.DOWN * 2.6, 1); return (s.position as Vector3).y if s else p.y
	var c := dir.cross(Vector3.UP); var y: float = h.call(p); var av: float = h.call(p + dir * 1.1); var ar: float = h.call(p - dir * 1.1); var ga: float = h.call(p - c * 1.1); var dr: float = h.call(p + c * 1.1)
	var z := (dir * 2.2 + Vector3.UP * clampf(av - ar, -1.3, 1.3)).normalized(); var x := (c * 2.2 + Vector3.UP * clampf(dr - ga, -1.3, 1.3)).normalized(); var no := x.cross(z); no = no if no.y > 0.0 else -no; x = no.cross(z).normalized()
	n.global_transform = Transform3D(Basis(x, no.normalized(), z), Vector3(p.x, y, p.z))
func sol(p: Vector3) -> Vector3: var s: Dictionary = combat.j._rayon(p + Vector3.UP * 1.6, p + Vector3.DOWN * 3.5, 1); return s.position if s else p
func annoncer(p: Vector3, dir: Vector3, elle: Vector3, chute: float, verrou: float, rayon: float, tige: float) -> void:      # appelé à chaque image tant que l'arme est levée
	if not ombre.visible: mo_.set_shader_parameter("graine", randf() * 20.0); if verrou < 0.5: combat.jeu.so.jouer("ombre", 0.9, 1.0, 0.0)
	ombre_f = 0.0; ombre.visible = true; _caler(ombre, p, dir); for k: Array in [["fin", 0.0], ["chute", chute], ["verrou", verrou], ["rayon", rayon], ["tige", tige], ["elle", Vector4(elle.x, elle.y, elle.z, 1.55)]]: mo_.set_shader_parameter(k[0], k[1])
func fendre(p: Vector3, dir: Vector3, elle: Vector3, rayon := 1.45) -> void:
	var f := fentes[ifn]; ages[ifn] = 0.0; ifn = (ifn + 1) % 3; _caler(f, p, dir); f.visible = true; f.get_node("mottes").scale = Vector3.ONE * rayon / 1.45; var ma: ShaderMaterial = f.material_override
	var cl := Color(1, 1, 1).lerp(Color(0.42, 0.40, 0.62), smoothstep(0.45, 0.80, combat.jeu.heure)); ma.set_shader_parameter("clair", Vector3(cl.r, cl.g, cl.b)); ma.set_shader_parameter("graine", randf() * 20.0); ma.set_shader_parameter("rayon", rayon); ma.set_shader_parameter("elle", Vector4(elle.x, elle.y, elle.z, 1.45)); ma.set_shader_parameter("age", 0.0); ma.set_shader_parameter("duree", DUREE)
# ---- L'arc de feu froid que laisse un balayage : on saute par-dessus, ou on le laisse mourir
const FROID := 3.4
var arcs: Array[Dictionary] = []
func arc_froid(o: Vector3, cap: float, r: float, demi := 1.3) -> void:
	var n := 30; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var base: Array[Vector3] = []; var de: Array[Vector3] = []
	for i in n + 1: var a := cap + lerpf(demi, -demi, i / float(n)); var d := Vector3(sin(a), 0, cos(a)); de.append(d); base.append(sol(o + d * r))
	for i in range(1, n): if absf(base[i].y - base[i - 1].y) > 0.7: base[i].y = base[i - 1].y      # une pierre dressée : l'arc passe à son pied
	var q := func(a: Array, c: float) -> void:
		for k in [0, 1, 2, 1, 3, 2]: st.set_uv(a[k][1]); st.set_uv2(Vector2(c, 0)); st.add_vertex(a[k][0])
	for c in 3:
		for i in n:
			var u0 := i / float(n); var u1 := (i + 1) / float(n); var h := 1.55 if c == 1 else 1.25
			if c == 0: q.call([[base[i] - de[i] * 0.55 + Vector3.UP * 0.05, Vector2(u0, 0)], [base[i] + de[i] * 0.55 + Vector3.UP * 0.05, Vector2(u0, 1)], [base[i + 1] - de[i + 1] * 0.55 + Vector3.UP * 0.05, Vector2(u1, 0)], [base[i + 1] + de[i + 1] * 0.55 + Vector3.UP * 0.05, Vector2(u1, 1)]], 0.0)
			else:
				var ec := 0.10 if c == 1 else -0.20; q.call([[base[i] + de[i] * ec, Vector2(u0, 0)], [base[i] + de[i] * (ec + 0.22) + Vector3.UP * h, Vector2(u0, 1)], [base[i + 1] + de[i + 1] * ec, Vector2(u1, 0)], [base[i + 1] + de[i + 1] * (ec + 0.22) + Vector3.UP * h, Vector2(u1, 1)]], float(c))
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = m.shader("feu_froid", {"graine": randf() * 30.0, "duree": FROID, "rap": r * demi * 2.0 * 1.12}); mi.cast_shadow = 0; mi.extra_cull_margin = 1.0; add_child(mi)
	arcs.append({"n": mi, "o": o, "cap": cap, "r": r, "demi": demi, "age": 0.0, "vu": false}); combat.jeu.so.jouer("givre", 0.9, 1.0, 0.03)
func dans_arc(p: Vector3) -> bool:                                        # vrai si ce point est dans les flammes, une fois qu'elles sont levées
	for a in arcs:
		var v: Vector3 = p - a.o; var h := absf(v.y); v.y = 0.0
		if a.age > 0.50 and a.age < FROID - 0.45 and not a.vu and absf(v.length() - a.r) < 0.40 and absf(wrapf(atan2(v.x, v.z) - a.cap, -PI, PI)) < a.demi and h < 1.6 and p.y - sol(p).y < 0.50: return true
	return false
func _arcs(dt: float) -> void:
	for a: Dictionary in arcs.duplicate():
		a.age += dt; if combat.lieu < 0: a.age = maxf(a.age, FROID - 0.5)      # le combat est fini : il s'éteint
		if a.age > FROID: (a.n as Node).queue_free(); arcs.erase(a); continue
		((a.n as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("age", a.age)
	if not arcs.is_empty() and not combat.mort and combat.lieu >= 0 and dans_arc(combat.j.global_position):
		var a: Dictionary = arcs[0]; for x in arcs: if absf((combat.j.global_position - x.o).length() - x.r) < absf((combat.j.global_position - a.o).length() - a.r): a = x
		var v: Vector3 = combat.j.global_position - a.o; v.y = 0.0; if combat.bruler(a.o + v.normalized() * a.r): a.vu = true
# ---- Trois crosses, une par contre : à la troisième, la garde est tombée et elles comptent le temps qu'il reste
var ros: MeshInstance3D; var ros_m: ShaderMaterial; var ros_e: Eteint; var ros_t := 9.0; var ros_n := 0; var ros_v := 0.0
func rosace_(e: Eteint, n: int) -> void:
	if ros == null: var q := QuadMesh.new(); q.size = Vector2(2, 2); ros = MeshInstance3D.new(); ros.mesh = q; ros_m = m.shader("rosace"); ros.material_override = ros_m; ros.cast_shadow = 0; ros.extra_cull_margin = 6.0; add_child(ros)
	ros_e = e; ros_n = n; ros_t = 0.0; ros_v = 0.0; ros.visible = true; ros_m.set_shader_parameter("n", float(n)); ros_m.set_shader_parameter("graine", randf() * 9.0)
func _rosace(dt: float) -> void:
	if ros == null or not ros.visible: return
	ros_t += dt; var tient := ros_e.etat == "brise" and (ros_t < ros_e.longue if ros_n >= 3 else ros_t < 1.0); var g := ros_e.grand; ros_v = move_toward(ros_v, 1.0 if tient else 0.0, dt * (5.0 if tient else 3.0)); if ros_v <= 0.0 and not tient: ros.visible = false; return
	var o := smoothstep(0.0, 0.45, ros_t) if ros_n >= 3 else 0.0; ros.global_position = ros_e.global_position + Vector3.UP * (1.45 * g); ros.scale = Vector3.ONE * lerpf(0.72, 1.45, o) * (0.4 + 0.6 * g) * (0.8 + 0.2 * ros_v) * (1.0 + 0.25 * exp(-ros_t * 7.0))
	ros_m.set_shader_parameter("vie", ros_v); ros_m.set_shader_parameter("ouvre", o); ros_m.set_shader_parameter("reste", clampf(1.0 - (ros_t - 0.5) / maxf(0.1, ros_e.longue - 0.9), 0.0, 1.0) if ros_n >= 3 else 1.0); ros_m.set_shader_parameter("recul", 0.7 * g)
func effacer() -> void:
	ombre.visible = false
	for k in 3: ages[k] = maxf(ages[k], DUREE * 0.72)
func _process(dt: float) -> void:
	_arcs(dt); _rosace(dt)
	if ombre.visible: ombre_f += dt * 9.0; if ombre_f > dt * 9.5: mo_.set_shader_parameter("fin", clampf(ombre_f, 0.0, 1.0)); ombre.visible = ombre_f < 1.0      # plus personne ne l'entretient : elle s'efface
	for k in 3:
		if ages[k] > DUREE: fentes[k].visible = false; continue
		ages[k] += dt; (fentes[k].material_override as ShaderMaterial).set_shader_parameter("age", ages[k]); ((fentes[k].get_node("mottes") as MultiMeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("age", ages[k])
