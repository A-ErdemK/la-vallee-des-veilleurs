class_name Arene extends Node3D
## L'arène d'un feu : une muraille de brume et de braises se lève tout autour, à la forme du lieu, et ne retombe qu'à la fin. Les armes de ceux qui ont essayé avant sortent de terre. En haut, le nom et la vie de l'adversaire.
const N := 96; const RAYON := 11.5
var c: Combat; var m: Monde; var j: Joueur; var mur: MeshInstance3D; var ma: ShaderMaterial; var tombes: Array[MultiMeshInstance3D] = []; var ray := {}; var feu := -1; var leve := 0.0; var rage := 0.0; var rage_but := 0.0; var teinte := Color.WHITE
var bar: Control; var bar_a := 0.0; var pv := 1.0; var traine := 1.0; var attend := 0.0; var chef: Eteint
func preparer(co: Combat) -> void:
	c = co; m = co.m; j = co.j; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; ma = m.shader("enceinte"); mur = MeshInstance3D.new(); mur.material_override = ma; mur.cast_shadow = 0; mur.visible = false; add_child(mur)
	for k in 5:
		var mi := MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mi.multimesh = mm; mi.visible = false; mi.cast_shadow = 0; add_child(mi); tombes.append(mi)
	for k in 4:
		var st := SurfaceTool.new(); for x: MeshInstance3D in c.gardien.armes[k]: st.append_from(x.mesh, 0, x.transform)
		tombes[k].multimesh.mesh = st.commit(); tombes[k].material_override = m.shader("etoffe", {"teinte": Color("241d20"), "genre": 2})
	tombes[4].multimesh.mesh = tombes[0].multimesh.mesh; tombes[4].material_override = tombes[0].material_override
	var l := CanvasLayer.new(); l.layer = 3; add_child(l); bar = Control.new(); bar.set_anchors_preset(Control.PRESET_CENTER_TOP); bar.position.y = 92; bar.mouse_filter = Control.MOUSE_FILTER_IGNORE; bar.draw.connect(_dessiner); l.add_child(bar)
func _rayons(n: int) -> PackedFloat32Array:                                # l'enceinte s'arrête au bord de l'eau, au pied des murs et avant le vide
	if ray.has(n): return ray[n]
	var f: Vector3 = c.jeu.feux[n].global_position; var r := PackedFloat32Array(); r.resize(N); var h0 := m.hauteur(f.x, f.z)
	for i in N:
		var a := i * TAU / N; var h := h0; var d := 4.5
		while d < RAYON:
			var q := m.hauteur(f.x + sin(a) * (d + 0.5), f.z + cos(a) * (d + 0.5)); if q < Monde.MER + 0.25 or absf(q - h) > 0.55 or absf(q - h0) > 3.2: break
			h = q; d += 0.5
		r[i] = d
	for p in 5:
		var s := r.duplicate(); for i in N: s[i] = r[(i + N - 1) % N] * 0.25 + r[i] * 0.5 + r[(i + 1) % N] * 0.25
		r = s
	ray[n] = r; return r
func bord(n: int, p: Vector3) -> float: var f: Vector3 = c.jeu.feux[n].global_position; var r := _rayons(n); var a := fposmod(atan2(p.x - f.x, p.z - f.z), TAU) / TAU * N; return lerpf(r[int(a) % N], r[(int(a) + 1) % N], a - floorf(a))
func contient(n: int, p: Vector3) -> bool: var f: Vector3 = c.jeu.feux[n].global_position; return Vector2(p.x - f.x, p.z - f.z).length() < bord(n, p) - 0.7
func lever(n: int, genre: int, t: Color) -> void:
	feu = n; genre_ = genre; teinte = t; rage = 0.0; rage_but = 0.0; ma.set_shader_parameter("teinte", t); var f: Vector3 = c.jeu.feux[n].global_position; var r := _rayons(n); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var tour := 0.0; var pre := Vector3.ZERO
	for i in N + 1:
		var a := (i % N) * TAU / N; var p := Vector3(f.x + sin(a) * r[i % N], 0, f.z + cos(a) * r[i % N]); p.y = m.hauteur(p.x, p.z); if i > 0: tour += Vector2(p.x - pre.x, p.z - pre.z).length()
		pre = p; for v in 2: st.set_uv(Vector2(tour, v)); st.add_vertex(p + Vector3(sin(a) * 0.5 * v, -0.4 + 4.6 * v, cos(a) * 0.5 * v))
		if i < N: for q in [0, 1, 2, 2, 1, 3]: st.add_index(i * 2 + q)
	mur.mesh = st.commit(); ma.set_shader_parameter("tour", tour); mur.visible = true
	var mm := tombes[genre].multimesh; mm.instance_count = 0; var l: Array[Transform3D] = []; var g := RandomNumberGenerator.new(); g.seed = 40 + n
	for i in 15:
		var a := (i + g.randf_range(-0.3, 0.3)) * TAU / 15; var d := r[int(fposmod(a, TAU) / TAU * N) % N] - g.randf_range(0.5, 1.5); var p := Vector3(f.x + sin(a) * d, 0, f.z + cos(a) * d); p.y = m.hauteur(p.x, p.z)
		var b := Basis(Vector3.UP, g.randf() * TAU) * Basis(Vector3.RIGHT, PI + g.randf_range(-0.38, 0.38)) if g.randf() < 0.35 else Basis(Vector3.UP, g.randf() * TAU) * Basis(Vector3.RIGHT, g.randf_range(-0.36, 0.36)); var e := g.randf_range(1.0, 1.45)
		l.append(Transform3D(b.scaled(Vector3.ONE * e), p + (Vector3.DOWN * 0.45 if b.y.y > 0.0 else Vector3.UP * (Tenue.LONG * e - 0.35))))
	mm.instance_count = l.size(); plantes = l; caches.clear(); for i in l.size(): mm.set_instance_transform(i, l[i])
	for k in 5: tombes[k].visible = k == genre
	c.jeu.so.jouer("vague", 0.9, 0.6, 0.0)
var plantes: Array[Transform3D] = []; var caches := {}; var genre_ := 0
func _degager() -> void:                                                  # une arme plantée ne vient jamais boucher la vue
	var o := get_viewport().get_camera_3d().global_position; var mm := tombes[genre_].multimesh
	for i in plantes.size():
		var pr := plantes[i].origin.distance_to(o) < 4.2; if pr == caches.has(i): continue
		if pr: caches[i] = true; mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), plantes[i].origin))
		else: caches.erase(i); mm.set_instance_transform(i, plantes[i])
func fureur() -> void: rage_but = 1.0      # la brume prend feu
func _process(dt: float) -> void:
	var la := feu >= 0 and c.lieu == feu and chef != null and chef.etat not in ["loin", "fin"]; leve = move_toward(leve, 1.0 if la else 0.0, dt * (0.9 if la else 0.6)); rage = move_toward(rage, rage_but, dt * 0.8)
	if mur.visible:
		ma.set_shader_parameter("leve", leve); ma.set_shader_parameter("rage", rage); for x in tombes: x.position.y = -2.6 * (1.0 - smoothstep(0.0, 1.0, leve))
		if leve <= 0.0 and not la: mur.visible = false; feu = -1; for x in tombes: x.visible = false
	if la: _degager()
	if la and not c.mort: _retenir(j, 0.7); _retenir(chef, 1.3)
	var e := chef if c.lieu < 5 else c.premier; var va: bool = e != null and c.lieu >= 0 and not c.mort and e.etat not in ["loin", "fin", "arrive", "leve", "veille", "genoux"] and c.jeu.etat == "jeu" and not (e.maitre and c.lieu != 5)
	bar_a = move_toward(bar_a, 1.0 if va else 0.0, dt * 2.5); bar.modulate.a = bar_a * (0.0 if c.formes.oeil.current or c.duel.cam.current else 1.0)
	if e and va:
		var x := clampf(e.pv / e.pvm, 0.0, 1.0); if x < pv - 0.001: attend = 0.55
		pv = x; attend -= dt; if attend <= 0.0: traine = move_toward(traine, pv, dt * 0.55)
		traine = maxf(traine, pv)
	elif e and e.etat == "fin": pv = 0.0; traine = move_toward(traine, 0.0, dt)
	elif bar_a <= 0.0: pv = 1.0; traine = 1.0
	if bar_a > 0.0: bar.queue_redraw(); c.jeu.ui.feux.visible = false
func _retenir(n: Node3D, marge: float) -> void:
	var f: Vector3 = c.jeu.feux[feu].global_position; var v := Vector2(n.global_position.x - f.x, n.global_position.z - f.z); var r := bord(feu, n.global_position) - marge
	if v.length() > r:
		var loin := v.length() > r + 6.0; v = v.normalized() * r; n.global_position.x = f.x + v.x; n.global_position.z = f.z + v.y; var h := m.hauteur(n.global_position.x, n.global_position.z)
		if loin or n.global_position.y < h - 1.5: n.global_position.y = h + 0.15; if n == j: j.velocity = Vector3.ZERO; j.reset_physics_interpolation(); if c.jeu.test: print("ARENE heros ramene ", j.etat)
	var hs := m.hauteur(n.global_position.x, n.global_position.z)
	if n.global_position.y < hs - 1.2:                                    # poussé dans la roche : on le repose au bord, côté feu
		var w := Vector2(n.global_position.x - f.x, n.global_position.z - f.z); w = w.normalized() * maxf(2.5, minf(w.length(), r) - 1.8); n.global_position = Vector3(f.x + w.x, m.hauteur(f.x + w.x, f.z + w.y) + 0.2, f.z + w.y)
		if n == j: j.velocity = Vector3.ZERO; j.reset_physics_interpolation(); if c.jeu.test: print("ARENE heros remonte ", j.etat, " ", j.global_position)
	if n == j and j.global_position.y > f.y + 12.0: j.velocity.y = minf(j.velocity.y, -2.0)      # la brume ferme aussi le ciel
func _dessiner() -> void:                                                  # un nom, un trait : rien derrière
	var e := chef if c.lieu < 5 else c.premier; if e == null: return
	var nom_: String = ("Le Premier Veilleur" if not e.colere else "Le Premier Veilleur, dans la tempête") if e.maitre else ((e as Gardien).pr.titre2 if e.colere else (e as Gardien).pr.titre) if e is Gardien else ("La Sonneuse" if not e.colere else "La Sonneuse, cloche fendue"); var l := 860.0; var x := -l * 0.5; var fo: Font = c.jeu.ui.titre_f
	bar.draw_string_outline(fo, Vector2(x, -12), nom_, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, 10, Color(0.07, 0.04, 0.10, 0.7)); bar.draw_string(fo, Vector2(x, -12), nom_, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color("f6ead2"))
	bar.draw_rect(Rect2(x - 3, -3, l + 6, 20), Color(0.06, 0.04, 0.08, 0.72)); bar.draw_rect(Rect2(x, 0, l * traine, 14), Color("f0cf86")); bar.draw_rect(Rect2(x, 0, l * pv, 14), Color("b5432a")); bar.draw_rect(Rect2(x, 0, l * pv, 4), Color("e8824a"))
	bar.draw_line(Vector2(0, -3), Vector2(0, 17), Color("f6ead2", 0.55), 1.5) if not e.colere else bar.draw_circle(Vector2(x + l * pv, 7.0), 7.0 + sin(Time.get_ticks_msec() * 0.01), Color("ffb45a"))
