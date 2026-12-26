class_name Mue extends Node3D
## La mue : rouler au bon moment laisse une peau d'encre debout ; c'est elle que l'arme fend. Une seule copie, prise au départ de la roulade.
signal mue(ou: Vector3)
const DUREE := 1.15
var j: Joueur; var sk := Skeleton3D.new(); var peau := MeshInstance3D.new(); var voile := MeshInstance3D.new(); var toile := ArrayMesh.new(); var pieces: Array[MeshInstance3D] = []; var sources: Array[MeshInstance3D] = []; var ma: ShaderMaterial; var mb: ShaderMaterial
var t := -1.0; var prete := false; var ou := Vector3.ZERO

func preparer(jo: Joueur) -> void:
	j = jo; top_level = true; ma = j.monde.shader("mue", {"cote": 1.0}); mb = j.monde.shader("mue", {"cote": -1.0}); ma.next_pass = mb; add_child(sk)
	for i in j.sq.get_bone_count(): sk.add_bone(j.sq.get_bone_name(i))
	for i in j.sq.get_bone_count(): sk.set_bone_parent(i, j.sq.get_bone_parent(i)); sk.set_bone_rest(i, j.sq.get_bone_rest(i))
	var src: MeshInstance3D = j.corps.find_children("*", "MeshInstance3D", true, false).filter(func(n: Node) -> bool: return (n as MeshInstance3D).skin != null)[0]
	sk.add_child(peau); peau.mesh = src.mesh; peau.skin = src.skin; peau.transform = src.transform if src.get_parent() == j.sq else Transform3D.IDENTITY; peau.skeleton = NodePath(".."); add_child(voile); voile.mesh = toile
	for n: MeshInstance3D in j.sq.find_children("*", "MeshInstance3D", true, false):
		if n != src and n != j.boule: sources.append(n); var c := MeshInstance3D.new(); c.mesh = n.mesh; add_child(c); pieces.append(c)
	for c: MeshInstance3D in pieces + [peau, voile]: c.material_override = ma; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; c.extra_cull_margin = 2.0
	sk.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; visible = false
	j.bruit.connect(func(n: String, _f: float) -> void: if n == "roule": prendre()); j.esquive.connect(laisser)
func prendre() -> void:                                                   # la pose d'avant la roulade
	if t >= 0.0: return
	for i in j.sq.get_bone_count(): sk.set_bone_pose(i, j.sq.get_bone_pose(i))
	sk.global_transform = j.sq.get_global_transform_interpolated(); ou = j.global_position; prete = true
	for i in pieces.size(): pieces[i].visible = sources[i].is_visible_in_tree(); pieces[i].global_transform = sources[i].get_global_transform_interpolated()
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = j.cape.p; ar[Mesh.ARRAY_TEX_UV] = j.cape.uv; ar[Mesh.ARRAY_INDEX] = j.cape.idx
	var no := PackedVector3Array(); no.resize(j.cape.p.size()); no.fill(-j.regard); ar[Mesh.ARRAY_NORMAL] = no; toile.clear_surfaces(); toile.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); voile.global_transform = Transform3D.IDENTITY
func laisser(de: Vector3) -> void:                                        # le coup est passé : il ne reste que la peau
	if not prete or t >= 0.0: return
	prete = false; t = 0.0; visible = true; var v := ou - de; v.y = 0.0; v = v.normalized() if v.length() > 0.05 else -j.regard; var c := v.cross(Vector3.UP).normalized(); if c.dot(ou - j.cam.global_position) < 0.0: c = -c                      # la moitié haute glisse loin de l'œil
	var k := (Vector3.UP * 0.80 + c * 0.60).normalized()
	for m: ShaderMaterial in [ma, mb]: m.set_shader_parameter("centre", ou + Vector3.UP * 1.08); m.set_shader_parameter("coupe", k); m.set_shader_parameter("pente", (c * 0.80 - Vector3.UP * 0.60).normalized()); m.set_shader_parameter("t", 0.0)
	mue.emit(ou)
func _process(dt: float) -> void:
	if t < 0.0: return
	t += dt; for m: ShaderMaterial in [ma, mb]: m.set_shader_parameter("t", t)
	if t > DUREE: t = -1.0; visible = false
