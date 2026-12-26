class_name DecorFilm extends RefCounted
## Outil : photos du décor dans le jeu complet. film.tscn -- --test --scene=dec_vues --sortie=<dossier> --nom=avant --vues=x,dy,z,cx,dcy,cz,heure[,feux[,champ]];...
## --scene=dec_titre : l'image d'ouverture telle que le jeu la montre. --scene=dec_liste : où sont les rochers.
static func arg(n: String, d := "") -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--" + n + "="): return a.substr(n.length() + 3)
	return d
static func photo(j: Node, nom: String) -> void:
	await RenderingServer.frame_post_draw; var c := arg("sortie", ProjectSettings.globalize_path("user://")) + "/%s_%s.jpg" % [arg("nom", "x"), nom]; j.get_viewport().get_texture().get_image().save_jpg(c, 0.93); print("PHOTO ", c)
static func jouer(jeu: Node, quoi: String) -> void:
	var m: Monde = jeu.m; var arbre: SceneTree = jeu.get_tree(); jeu.luret.process_mode = Node.PROCESS_MODE_DISABLED; jeu.get_viewport().scaling_3d_scale = float(arg("net", "1.0"))
	if quoi == "dec_liste":
		for n in m.get_children():
			if n is MeshInstance3D and n.material_override == null and n.mesh and n.mesh.surface_get_material(0) == m.mats["roche"]: print("ROC %.1f %.1f %.1f e %.2f h %.1f" % [n.position.x, n.position.y, n.position.z, n.scale.x, n.mesh.get_aabb().size.y * n.scale.x])
		return
	if quoi == "dec_places":
		var obs: Array[Vector3] = []; for n in jeu.find_children("*", "GeometryInstance3D", true, false):
			if n is MeshInstance3D and n.mesh and n.is_inside_tree() and not jeu.j.is_ancestor_of(n): var bo: AABB = n.global_transform * n.get_aabb(); if bo.size.length() < 24.0: obs.append(bo.get_center())
		var pi: Array[PackedVector2Array] = []; for c in Monde.CHEMINS: var q := PackedVector2Array(); for e in c: q.append(Vector2(e[0], e[1])); pi.append(q)
		var li: Array[Array] = []
		for x in range(-112, 113, 4):
			for z in range(-112, 147, 4):
				var h := m.hauteur(x, z); if h < 4.6 or m.normale(x, z, 2.5).y < 0.93: continue
				var dc := 1e9; for q in pi: dc = minf(dc, m._dist(Vector2(x, z), q))
				var df := 1e9; for l in Monde.LIEUX.slice(1): df = minf(df, Vector2(x - l[0], z - l[1]).length() - float(l[2]))
				if dc < 7.0 or df < 7.0: continue
				var nu := 1e9; for o in obs: nu = minf(nu, Vector2(o.x - x, o.z - z).length())
				var vus := ""
				for i in range(1, 7):
					var l: Array = Monde.LIEUX[i]; var b := Vector3(l[0], float(l[4]) + (2.5 if i < 6 else 30.0), l[1]); var o := Vector3(x, h + 1.4, z); var ok := true
					for k in range(1, 40): var p := o.lerp(b, k / 40.0); if p.y < m.hauteur(p.x, p.z): ok = false; break
					vus += str(i) if ok else "-"
				li.append([vus.replace("-", "").length(), "P %d %d h %.1f chemin %.0f feu %.0f libre %.1f vus %s" % [x, z, h, dc, df, nu, vus]])
		li.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0]); for q in li: print(q[1])
		return
	if quoi == "dec_plats":                                              # autour d'une liste de points : le plus plat, sans rien dessus, d'où l'on voit la tour
		var es := jeu.get_viewport().get_world_3d().direct_space_state; await arbre.physics_frame
		for c in arg("points").split(";"):
			var q := c.split_floats(","); var res: Array[Array] = []
			for dx in range(-14, 15, 2):
				for dz in range(-14, 15, 2):
					var x: float = q[0] + dx; var z: float = q[1] + dz; var a := 1e9; var b := -1e9; var libre := true; var t := 0.0
					for k in 24: var u := k * TAU / 8.0; var ra := 1.2 * (1 + k / 8); var h := m.hauteur(x + cos(u) * ra, z + sin(u) * ra); a = minf(a, h); b = maxf(b, h)
					for k in 3: var bo := SphereShape3D.new(); bo.radius = 2.6; var pr := PhysicsShapeQueryParameters3D.new(); pr.shape = bo; pr.collision_mask = 3; pr.transform.origin = Vector3(x, m.hauteur(x, z) + 3.4 + 2.5 * k, z); if not es.intersect_shape(pr, 1).is_empty(): libre = false
					for tr in m.troncs: if Vector2(tr.x - x, tr.z - z).length() < 3.4: libre = false
					if m.hauteur(x, z) < 5.0 or m._c(x, z, 0) > 0.0 or not libre: continue
					var o := Vector3(x, m.hauteur(x, z) + 2.0, z); var but := m.sommet - Vector3.UP * 30.0; for k in range(1, 60): var p := o.lerp(but, k / 60.0); if m.hauteur(p.x, p.z) > p.y and p.distance_to(but) > 26.0: t = 9.0
					res.append([b - a + t, "PLAT %d %d ecart %.2f tour %s champ %.2f" % [x, z, b - a, t == 0.0, m._c(x, z, 3)]])
			res.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); for r in res.slice(0, 4): print(r[1])
		return
	if quoi == "dec_titre":
		jeu.etat = "titre"; jeu.t_titre = 0.0; jeu.cine.current = true; jeu.ui.titre.visible = false
		for k in 3:
			jeu.t_titre = [0.5, 18.0, 52.0][k]
			if k == 2: jeu.ui.titre.visible = true
			for i in 14: await arbre.process_frame
			await photo(jeu, "titre%d" % k)
		jeu.ui.titre.visible = false; jeu.etat = "jeu"; jeu.j.cam.current = true; jeu.j.lacet = 0.0
		for i in 40: await arbre.process_frame
		await photo(jeu, "depart"); return
	if quoi == "dec_cout": await cout(jeu, m, arbre); return
	jeu.etat = "cine"; jeu.j.actif = false; jeu.cine.current = true; jeu.cine.fov = float(arg("fov", "60")); jeu.ui.visible = false; var i := 0
	for s in arg("vues").split(";"):
		var v := s.split_floats(","); var h: float = v[6] if v.size() > 6 else 0.0; jeu.heure = h; jeu.heure_but = h; m.regler(h)
		if v.size() > 7: for k in int(v[7]): if not jeu.feux[k].allume: jeu.feux[k].allumer(true)
		if v.size() > 10: jeu.j.global_position = Vector3(v[9], m.hauteur(v[9], v[10]) + 0.1, v[10]); jeu.j.reset_physics_interpolation()      # où se tient le veilleur
		var p := Vector3(v[0], maxf(m.hauteur(v[0], v[2]) + v[1], 4.3), v[2]); jeu.cine.look_at_from_position(p, Vector3(v[3], m.hauteur(v[3], v[5]) + v[4], v[5])); m.suivre(p)
		for k in 12: await arbre.process_frame
		await photo(jeu, "%d" % i); i += 1
## Comparer dans la même image : chaque matière passe de l'ancien shader (dossier shaders_av) au nouveau, plusieurs fois de suite. 1080p à 60 %.
static func cout(jeu: Node, m: Monde, arbre: SceneTree) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); jeu.get_window().size = Vector2i(1920, 1080); jeu.get_viewport().scaling_3d_scale = 0.6; jeu.ui.visible = false; jeu.etat = "cine"; jeu.j.actif = false; jeu.cine.current = true; jeu.cine.fov = 60.0
	var mat: Array = []; for x in m.eclaires + [m.ciel, m.mer]: mat.append([x, x.shader, null])
	for q in mat: var c: String = (q[1] as Shader).resource_path; var a := c.replace("res://shaders/", "res://shaders_av/"); q[2] = load(a) if c != "" and ResourceLoader.exists(a) else q[1]
	var noms := arg("seuls").split(",", false); var nds: Array[Node3D] = []; for n in arg("noeuds").split(",", false): nds.append(m.find_child(n, true, false) as Node3D)      # --noeuds=Secrets,Halo : cachés, puis montrés
	for s in arg("vues").split(";"):
		var v := s.split_floats(","); jeu.heure = v[6]; jeu.heure_but = v[6]; m.regler(v[6]); var p := Vector3(v[0], maxf(m.hauteur(v[0], v[2]) + v[1], 4.3), v[2]); jeu.cine.look_at_from_position(p, Vector3(v[3], m.hauteur(v[3], v[5]) + v[4], v[5])); m.suivre(p)
		var rel := [[], []]; var ec: Array[float] = []
		for i in 10: await arbre.process_frame
		for tour in 20:                                                    # par paires serrées : un autre programme qui charge la puce gêne les deux de la même façon
			var duo := [0.0, 0.0]
			for k in ([0, 1] if tour % 2 == 0 else [1, 0]):
				for n in nds: n.visible = k == 1
				if nds.is_empty(): for q in mat: if noms.is_empty() or (q[1] as Shader).resource_path.get_file().get_basename() in noms: (q[0] as ShaderMaterial).shader = q[2] if k == 0 else q[1]
				for i in 4: await arbre.process_frame
				var g: Array[float] = []; for i in 7: await arbre.process_frame; g.append(RenderingServer.viewport_get_measured_render_time_gpu(jeu.vp))
				g.sort(); duo[k] = g[2]; rel[k].append(g[2])
			ec.append(duo[1] - duo[0])
		ec.sort(); for k in 2: rel[k].sort()
		print("COUT %s | avant %.2f (min %.2f) | après %.2f (min %.2f) | écart médian des paires %+.2f [%+.2f %+.2f]" % [s, rel[0][10], rel[0][0], rel[1][10], rel[1][0], ec[10], ec[5], ec[15]])
