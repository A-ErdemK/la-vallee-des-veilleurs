class_name Oiseau extends Node3D
## L'oiseau-lanterne : quand une luciole se cache tout près, il vient tourner autour du veilleur, puis lui montre le chemin sans un mot.
var jeu: Node; var corps := Node3D.new(); var ailes: Array[MeshInstance3D] = []; var etat := "loin"; var attente := 14.0; var t := 0.0; var cible := Vector3.INF; var num := -1; var v := Vector3.ZERO; var bat := 0.0; var force := 0.0; var ma: ShaderMaterial; var vus := {}

func _tri(pts: Array) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in pts: st.add_vertex(p)
	st.generate_normals(); return st.commit()
func preparer(mo: Monde) -> void:
	ma = mo.shader("oiseau"); add_child(corps); var a := Vector3(0, 0.02, 0.34); var b := Vector3(0.075, 0, 0.06); var c := Vector3(-0.075, 0, 0.06); var h := Vector3(0, 0.075, 0.06); var q := Vector3(0, 0.01, -0.22); var s := Vector3(0, -0.06, 0.06)
	var tr := [a, h, b, a, c, h, h, q, b, h, c, q, a, b, s, a, s, c, s, b, q, s, q, c, q, Vector3(0.10, 0.0, -0.50), Vector3(0.015, 0.01, -0.30), q, Vector3(-0.015, 0.01, -0.30), Vector3(-0.10, 0.0, -0.50)]   # corps plié comme du papier, queue fourchue
	var n := MeshInstance3D.new(); n.mesh = _tri(tr); n.material_override = ma; n.cast_shadow = 0; corps.add_child(n)
	for k in 2:
		var x := 1.0 if k == 0 else -1.0; var w := MeshInstance3D.new(); w.mesh = _tri([Vector3(0.03 * x, 0.03, 0.13), Vector3(0.36 * x, 0.05, 0.10), Vector3(0.03 * x, 0.02, -0.12), Vector3(0.36 * x, 0.05, 0.10), Vector3(0.80 * x, 0.02, -0.16), Vector3(0.03 * x, 0.02, -0.12)]); w.material_override = ma; w.cast_shadow = 0; corps.add_child(w); ailes.append(w)
	visible = false; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; scale = Vector3.ONE * 1.15

func _chercher(h: Vector3) -> int:                                       # la luciole cachée la plus proche, ni trop loin ni déjà sous le nez
	var l: Luciole = jeu.lucioles; var m := -1; var d := 46.0
	for i in l.lieu.size():
		if l.pris_[i] == 0 and not vus.has(i) and l.lieu[i].y - h.y < 9.0:
			var x := l.lieu[i].distance_to(h); if x > 9.0 and x < d: d = x; m = i
	return m
func _process(dt: float) -> void:
	if get_tree().paused or jeu.lucioles == null or jeu.lucioles.pos.is_empty(): return
	var h: Vector3 = jeu.j.get_global_transform_interpolated().origin + Vector3.UP * 1.7; t += dt; var but := h; var vite := 9.0
	if etat == "loin":
		force = move_toward(force, 0.0, dt * 0.8); visible = force > 0.01
		if jeu.etat == "jeu" and jeu.j.etat == "sol" and jeu.temps > 25.0: attente -= dt
		if attente <= 0.0:
			attente = 6.0; num = _chercher(h)
			if num >= 0: cible = jeu.lucioles.lieu[num]; etat = "salue"; t = 0.0; var c: Basis = jeu.j.cam.global_basis; global_position = h - c.z * 22.0 + c.x * 9.0 + Vector3.UP * 9.0; v = (h - global_position).normalized() * 11.0; visible = true; jeu.so.jouer("oiseau", 0.8, 1.0, 0.05)
		if not visible: return
		but = global_position + Vector3(4, 5, -3)
	elif jeu.lucioles.pris_[num] == 1: _partir()
	elif etat == "salue":                                                # d'abord se faire voir : un tour et demi autour du chapeau
		force = move_toward(force, 1.0, dt * 1.5); var a := t * 2.1; var av3: Vector3 = -jeu.j.cam.global_basis.z; av3.y = 0.0; but = h + av3.normalized() * 1.9 + Vector3(cos(a) * 2.3, 0.35 + sin(t * 1.7) * 0.3, sin(a) * 2.3)
		if t > 5.2: etat = "guide"; t = 0.0; jeu.so.jouer("oiseau", 0.6, 1.12, 0.05)
	else:                                                                # puis avancer de quelques mètres et attendre qu'on suive
		var d := cible - h; var plat := Vector3(d.x, 0, d.z); var av := minf(plat.length(), 7.5); var p := h + plat.normalized() * av if plat.length() > 0.1 else h; var r := 1.5 if plat.length() > 7.5 else 1.0
		var y := maxf(jeu.m.hauteur(p.x, p.z), Monde.MER) + 2.3; but = Vector3(p.x, maxf(y, lerpf(cible.y + 0.6, y, clampf(plat.length() / 12.0, 0, 1))), p.z) + Vector3(cos(t * 2.6) * r, sin(t * 2.0) * 0.3, sin(t * 2.6) * r); vite = 13.0
		if h.distance_to(cible) > 75.0 or t > 75.0: _partir()
	var k := (but - global_position); var vx := k.normalized() * minf(vite, k.length() * 3.2); v = v.lerp(vx, 1.0 - exp(-3.4 * dt)); global_position += v * dt
	if v.length() > 0.3: var av2 := v.normalized(); var g := global_basis.orthonormalized().slerp(Basis.looking_at(-av2, Vector3.UP), 1.0 - exp(-7.0 * dt)); global_basis = g.scaled(Vector3.ONE * 1.15)
	var plane := 0.35 + 0.65 * smoothstep(-0.4, 0.6, sin(t * 0.9)); bat += dt * lerpf(9.0, 17.0, clampf(v.y * 0.3 + 0.4, 0, 1)); var o := sin(bat) * 0.75 * plane + 0.18                 # quelques battements, puis il se laisse porter
	ailes[0].rotation.z = o; ailes[1].rotation.z = -o; corps.position.y = -sin(bat) * 0.05 * plane; ma.set_shader_parameter("force", force)
func _partir() -> void: etat = "loin"; vus[num] = true; attente = 40.0; num = -1
