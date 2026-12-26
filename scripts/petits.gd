class_name Petits extends Node3D
## Sept petits veilleurs de pierre sont cachés dans la vallée. Quand on en trouve un, il s'éveille, sa bougie s'allume et il dit un mot.
const LIEUX := [[2.5, 131.0, 60.0], [-14.5, -101.4, 7.0], [-25.8, -53.3, 40.0], [26.6, 92.0, 60.0], [-45.5, 7.5, 9.0], [98.0, -14.0, 90.0], [4.5, -139.0, 48.0]]
const MOTS := ["« Je comptais les nuages. J'en étais à douze. »", "« Chut. La cascade raconte la fin. »", "« D'ici, personne ne me trouve. Enfin, presque. »", "« Tu es venu à pied ? Moi aussi. Il y a longtemps. »", "« Le chapeau, c'est pour la dignité. »", "« J'attendais qu'il fasse nuit. C'est bientôt ? »", "« Si tu vois les autres, dis-leur que j'ai gagné. »"]
var jeu: Node; var corps: Array[Node3D] = []; var bougies: Array = []; var eveil := PackedFloat32Array(); var ordre: Array = []; var t := 0.0

func preparer(mo: Monde) -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	for l in LIEUX:                                                       # les pieds dans l'eau, non : on lui glisse un rocher dessous
		if mo.hauteur(l[0], l[1]) < Monde.MER + 0.15: mo.roche("pas", Vector3(l[0], Monde.MER + 0.12, l[1]), 1.3, 0.95)
	await get_tree().physics_frame; await get_tree().physics_frame; var j: Joueur = jeu.j; var pierre: Material = mo.shader("etoffe", {"teinte": Color("a59b90"), "genre": 0, "tours": 5.0})
	for i in LIEUX.size():
		var l: Array = LIEUX[i]; var r := j._rayon(Vector3(l[0], l[2], l[1]), Vector3(l[0], -5.0, l[1])); var p: Vector3 = r.position if r else Vector3(l[0], mo.hauteur(l[0], l[1]), l[1]); var n := Node3D.new(); add_child(n); n.global_position = p; n.rotation.y = i * 2.1; n.scale = Vector3.ONE * 1.25; corps.append(n); eveil.append(-1.0)
		var pi := Node3D.new(); n.add_child(pi); j._piece(pi, j._tour([[0.0, 0.0], [0.17, 0.0], [0.205, 0.06], [0.20, 0.18], [0.165, 0.30], [0.12, 0.36], [0.135, 0.42], [0.13, 0.52], [0.08, 0.60], [0.0, 0.62]], 16, 0.03, 3.0), pierre)
		var ch := Node3D.new(); pi.add_child(ch); ch.position = Vector3(0, 0.575, 0); ch.rotation = Vector3(-0.10, 0, 0.13 * (1.0 if i % 2 else -1.0)); j._piece(ch, j._tour([[0.004, 0.19], [0.06, 0.12], [0.10, 0.02], [0.27, -0.03], [0.275, -0.042], [0.10, -0.01]], 24, 0.02, 5.0, 0.10), mo.shader("etoffe", {"teinte": Color("8b8377"), "genre": 1, "tours": 14.0}))
		var ma := j._piece(pi, j._masque(), mo.shader("masque", {"eclat": 0.0}), Transform3D(Basis().scaled(Vector3(0.92, 0.80, 0.92)), Vector3(0, 0.565, -0.005)))
		j._piece(pi, j._tour([[0.0, 0.0], [0.045, 0.0], [0.045, 0.09], [0.0, 0.095]], 10), jeu.moments._uni("e8dcc0"), Transform3D(Basis(), Vector3(0.11, 0.0, 0.25)))
		var q := QuadMesh.new(); q.size = Vector2(0.17, 0.28); q.center_offset = Vector3(0, 0.14, 0); var f := j._piece(pi, q, mo.shader("flamme", {"graine": i * 3.1, "nb": 0}), Transform3D(Basis(), Vector3(0.11, 0.09, 0.25))); f.cast_shadow = 0; f.visible = false
		var lu := OmniLight3D.new(); lu.light_color = Color("ffb066"); lu.omni_range = 5.5; lu.light_energy = 0.0; lu.visible = false; lu.position = Vector3(0.11, 0.45, 0.35); pi.add_child(lu)
		bougies.append([f, lu, ma.material_override, pi])
	for i in ordre: _poser(int(i))
	if ordre.size() == LIEUX.size(): recompense(true)
func lieu(i: int) -> Vector3: return corps[i].global_position if i < corps.size() else Vector3(0, -999, 0)
func reprendre(l: Array) -> void:
	for x in l: if int(x) >= 0 and int(x) < LIEUX.size() and not ordre.has(int(x)): ordre.append(int(x)); if not corps.is_empty(): _poser(int(x))
func _poser(i: int) -> void: eveil[i] = 9.0; bougies[i][0].visible = true; bougies[i][1].visible = true; bougies[i][1].light_energy = 1.1; (bougies[i][2] as ShaderMaterial).set_shader_parameter("eclat", 0.6)
func recompense(vite := false) -> void:
	var c: ShaderMaterial = jeu.j.cape.material_override
	if vite: c.set_shader_parameter("braise", 1.0); return
	create_tween().tween_method(func(x: float) -> void: c.set_shader_parameter("braise", x), 0.0, 1.0, 3.0).set_delay(4.5); await get_tree().create_timer(5.0).timeout; jeu.so.jouer("allume", 0.6, 1.4, 0.0); jeu.ui.dire("Les sept petits veilleurs te confient leur braise.", 6.0)
func _process(dt: float) -> void:
	if corps.is_empty(): return
	t += dt; var h: Vector3 = jeu.j.global_position
	for i in corps.size():
		var n := corps[i]; var d := n.global_position.distance_to(h); var pi: Node3D = bougies[i][3]
		if eveil[i] < 0.0:
			if jeu.etat == "jeu" and d < 2.3: _trouver(i)
			continue
		var fondu := smoothstep(40.0, 30.0, d) * smoothstep(0.35, 0.8, eveil[i] + dt); (bougies[i][1] as OmniLight3D).visible = fondu > 0.05
		if d > 40.0: continue
		eveil[i] += dt; var e := eveil[i]; var v := h - n.global_position
		n.rotation.y = lerp_angle(n.rotation.y, atan2(v.x, v.z), 1.0 - exp(-3.0 * dt)) if d < 9.0 and e > 0.25 else n.rotation.y                  # il suit le visiteur du regard
		var saut := maxf(0.0, sin(e * 9.0)) * 0.22 * exp(-e * 2.2); var ec := sin(e * 18.0) * 0.20 * exp(-e * 3.6); pi.position.y = saut; pi.scale = Vector3(1.0 - ec * 0.5, 1.0 + ec, 1.0 - ec * 0.5); pi.rotation.z = sin(t * 1.1 + i) * 0.035; var a := smoothstep(0.35, 0.8, e); bougies[i][0].scale = Vector3.ONE * maxf(0.01, a); (bougies[i][1] as OmniLight3D).light_energy = maxf(0.05, fondu) * (1.0 + 0.12 * sin(t * 13.0 + i))
func _trouver(i: int) -> void:
	eveil[i] = 0.0; ordre.append(i); bougies[i][0].visible = true; bougies[i][1].visible = true; jeu.so.jouer("sol", 0.5, 1.7); Touches.vibrer(0.35, 0.0, 0.14); (bougies[i][2] as ShaderMaterial).set_shader_parameter("eclat", 0.6)
	jeu.ui.noter("%d / %d petits veilleurs" % [ordre.size(), LIEUX.size()]); jeu.ui.dire(MOTS[i], 4.0); await get_tree().create_timer(0.4).timeout
	for k in 3: jeu.so.jouer("luciole", 0.5, [0.75, 1.0, 1.5][k], 0.0); await get_tree().create_timer(0.11).timeout
	if ordre.size() == LIEUX.size(): recompense()
