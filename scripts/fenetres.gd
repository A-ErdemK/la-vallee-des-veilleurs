class_name Fenetres extends Node
## Après le deuxième, le troisième et le quatrième feu, quelqu'un descend l'escalier de la tour et souffle ses fenêtres. Dans la dernière, il s'arrête et regarde. Aucun texte.
var jeu: Node; var mm: MultiMesh; var places: Array[Transform3D] = []; var nb := -1; var depuis := 0.0; var vu := 0.0; var occupe := false; var actives: Array[int] = []
func preparer(jeu_: Node, vitres: MultiMeshInstance3D, pl: Array[Transform3D]) -> void: jeu = jeu_; mm = vitres.multimesh; places = pl
func _regle(i: int, b: float, a: float) -> void: var k := mm.get_instance_custom_data(i); mm.set_instance_custom_data(i, Color(k.r, k.g, b, a))
func regarde(p: Vector3) -> bool:
	var cam := get_viewport().get_camera_3d(); var v := p - cam.global_position
	for f: Feu in jeu.feux: var w := f.global_position + Vector3.UP * 2.0 - cam.global_position; if w.dot(v) > 0.0 and w.length() < 60.0 and w.normalized().angle_to(v.normalized()) < atan(3.0 / maxf(w.length(), 1.0)): return false      # une flamme cache la tour
	return v.normalized().dot(-cam.global_basis.z) > 0.90 and v.length() < 260.0 and not (jeu.j as Joueur)._rayon(cam.global_position, p - v.normalized() * 6.0, 1)
func _process(dt: float) -> void:
	if not jeu.pret or mm == null: return
	var n: int = jeu._nb()
	if n != nb or jeu.fini and not actives.is_empty():                      # un nouveau feu, ou l'aube : les fenêtres reprennent
		nb = n; depuis = 0.0; vu = 0.0; for i in actives: _regle(i, 0.0, 0.0)
		actives.clear()
	depuis += dt
	if occupe or jeu.fini or n < 2 or n > 4 or jeu.vus.has("souffle%d" % n) or jeu.etat != "jeu" or jeu.combat.actif() or depuis < 22.0: return
	vu = vu + dt if regarde(jeu.m.sommet - Vector3.UP * 14.0) else 0.0
	if vu > 0.7: _souffler(n)
func choisir(n: int) -> Array[int]:                                        # une par étage, éclairée, tournée vers nous, du haut vers le bas
	var l: Array[int] = []; var cam := get_viewport().get_camera_3d().global_position
	for h: Vector2 in [Vector2(33, 60), Vector2(18, 33), Vector2(0, 18)]:
		var mieux := -1; var note := 0.40
		for i in places.size():
			var o := places[i].origin; var y: float = o.y - jeu.m.phare.c.y; if y < h.x or y >= h.y or floorf(mm.get_instance_custom_data(i).r * 6.0 + 0.5) > minf(n - 1, 4): continue
			var d := places[i].basis.z.normalized().dot((cam - o).normalized()); if d > note and not (jeu.j as Joueur)._rayon(o + places[i].basis.z.normalized() * 2.5, cam, 1): note = d; mieux = i
		if mieux >= 0: l.append(mieux)
	return l
func _souffler(n: int) -> void:
	var l := choisir(n); if l.is_empty(): depuis = 14.0; vu = 0.0; return
	occupe = true; jeu.vus["souffle%d" % n] = true; actives = l.duplicate(); if jeu.test: print("FENETRES ", n, " ", l)
	for k in l.size() - 1: await _eteindre(l[k], n); await get_tree().create_timer(1.5, false).timeout
	var i := l[-1]; var t := 0.0; var absent := 0.0
	while nb == n and t < 40.0 and absent < 2.5 and not jeu.fini:           # il s'arrête à la dernière, et reste tant qu'on le regarde
		await get_tree().process_frame; var dt := get_process_delta_time(); t += dt; absent = 0.0 if t < 3.0 or regarde(places[i].origin + places[i].basis.z * 3.0) else absent + dt; _regle(i, 0.0, smoothstep(0.0, 2.2, t))
	if nb == n and not jeu.fini: await _eteindre(i, n)
	occupe = false
func _eteindre(i: int, n: int) -> void:
	jeu.so.jouer("eteint", 0.16, 1.5, 0.0); var t := 0.0; var a := mm.get_instance_custom_data(i).a
	while t < 0.5 and nb == n: await get_tree().process_frame; t += get_process_delta_time(); _regle(i, smoothstep(0.0, 0.5, t), a)
