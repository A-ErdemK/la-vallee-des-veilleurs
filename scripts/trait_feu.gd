class_name TraitFeu extends MeshInstance3D
## Un coup de pinceau enflammé le long d'une courbe ; il se peint d'un trait, tient un instant, puis se défait par la queue.
static func courbe(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n := 28) -> PackedVector3Array:
	var l := PackedVector3Array()
	for i in n + 1: l.append(a.bezier_interpolate(b, c, d, i / float(n)))
	return l
## centre : le trait s'ouvre en éventail autour de ce point ; sans centre (INF), il fait face à l'œil.
static func peindre(parent: Node, mo: Monde, pts: PackedVector3Array, centre: Vector3, oeil: Vector3, larg: float, pose := 0.07, tenue := 0.10, fin := 0.45, pointe := 0.25) -> TraitFeu:
	var r := TraitFeu.new(); parent.add_child(r); r.top_level = true; r.global_transform = Transform3D.IDENTITY; r.cast_shadow = 0; r.physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF; r.extra_cull_margin = 5.0
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); var n := pts.size() - 1; var long := 0.0
	for i in n: long += pts[i].distance_to(pts[i + 1])
	for i in n + 1:
		var u := i / float(n); var dir := (pts[mini(i + 1, n)] - pts[maxi(i - 1, 0)]).normalized(); var w := dir.cross(pts[i] - oeil).normalized()
		if centre != Vector3.INF: var rad := (pts[i] - centre); rad -= dir * rad.dot(dir); w = rad.normalized()
		var e := larg * pow(sin(PI * clampf(u * 0.90 + 0.02, 0.0, 1.0)), 0.8) * lerpf(pointe, 1.0, smoothstep(0.0, 0.55, u))
		v.append(pts[i] + w * e * 0.5); v.append(pts[i] - w * e * 0.5); uv.append(Vector2(u, 0)); uv.append(Vector2(u, 1))
	for i in n: var o := i * 2; ix.append_array([o, o + 1, o + 2, o + 1, o + 3, o + 2])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_TEX_UV] = uv; ar[Mesh.ARRAY_INDEX] = ix; var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); r.mesh = am
	var ma := mo.shader("trait", {"graine": randf() * 40.0, "long": long}); r.material_override = ma
	var t := r.create_tween(); t.tween_method(func(x: float) -> void: ma.set_shader_parameter("tete", x), 0.0, 1.2, pose); t.tween_interval(tenue)
	t.tween_method(func(x: float) -> void: ma.set_shader_parameter("queue", x), 0.0, 1.5, fin).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); t.tween_callback(r.queue_free); return r
