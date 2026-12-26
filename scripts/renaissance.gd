class_name Renaissance extends Node3D
## Autour d'un foyer éteint, l'herbe est cendre et les fleurs sont fermées. Quand le feu prend, une onde rend les couleurs et des centaines de fleurs-lanternes sortent de terre.
const NB := 90
func preparer(m: Monde) -> void:
	var r := RandomNumberGenerator.new(); r.seed = 41; var mat := m.shader("herbier", {"neuf": 1.0}); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for i in range(1, 6):
		var l: Array = Monde.LIEUX[i]; var c := Vector2(l[0], l[1]); var bord: float = l[2] * 0.72 + 0.7; var tas := [[], []]; var essais := 0
		while tas[0].size() + tas[1].size() < NB and essais < 1400:
			essais += 1; var q := c + Vector2.from_angle(r.randf() * TAU) * (bord + 15.0 * pow(r.randf(), 1.5)); var h := m.hauteur(q.x, q.y)
			if h < Monde.MER + 0.35 or m._c(q.x, q.y, 0) > 0.12 or m.normale(q.x, q.y).y < 0.72: continue
			var libre := true
			for x in m.appuis: if (x[0] as Vector2).distance_to(q) < maxf((x[1] as Vector2).x, (x[1] as Vector2).y) + 0.25: libre = false; break
			if libre: tas[0 if r.randf() < 0.62 else 1].append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.75, 1.35)), Vector3(q.x, h - 0.03, q.y)))
		for k in 2:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = load("res://modeles/flore/%s.res" % ["Lanterne", "Ombelle"][k]); mm.instance_count = tas[k].size(); for n in tas[k].size(): mm.set_instance_transform(n, tas[k][n])
			var x := MultiMeshInstance3D.new(); x.multimesh = mm; x.material_override = mat; x.cast_shadow = 0; x.visibility_range_end = 85.0; add_child(x)
