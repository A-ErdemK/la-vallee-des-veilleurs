class_name Gerbe extends Node3D
## Les éclaboussures : une couronne et des gouttes, toutes calculées par la carte graphique à partir d'un seul âge.
var n: Array[MeshInstance3D] = []; var k := 0; var tw: Array = []
func _init() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var c := 48
	for i in c:
		for y in 3:
			for o in [[0, 0], [0, 1], [1, 1], [0, 0], [1, 1], [1, 0]]: st.set_color(Color(0, 0, 0)); st.set_uv2(Vector2.ZERO); st.set_uv(Vector2((i + o[0]) / float(c), (y + o[1]) / 3.0)); st.add_vertex(Vector3.ZERO)
	for i in 44:
		var h := fposmod(i * 0.618, 1.0); var g := fposmod(i * 0.377, 1.0)
		for o in [[0, 0], [0, 1], [1, 1], [0, 0], [1, 1], [1, 0]]: st.set_color(Color(1, h, g)); st.set_uv(Vector2(fposmod(i * 0.7548, 1.0), 0)); st.set_uv2(Vector2(o[0], o[1])); st.add_vertex(Vector3.ZERO)
	var me := st.commit(); var sh: Shader = load("res://shaders/gerbe.gdshader")
	for i in 3: var x := MeshInstance3D.new(); x.mesh = me; var ma := ShaderMaterial.new(); ma.shader = sh; x.material_override = ma; x.cast_shadow = 0; x.custom_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 5, 6)); x.visible = false; add_child(x); n.append(x); tw.append(null)
func jaillir(p: Vector3, f: float) -> void:
	var x := n[k]; if tw[k]: (tw[k] as Tween).kill()
	var ma := x.material_override as ShaderMaterial; x.position = p; x.visible = true; ma.set_shader_parameter("force", f); ma.set_shader_parameter("gr", randf() * 20.0); ma.set_shader_parameter("age", 0.0)
	var t := create_tween(); t.tween_method(func(a: float) -> void: ma.set_shader_parameter("age", a), 0.02, 1.0, 0.55 + 0.35 * f); t.tween_callback(x.hide); tw[k] = t; k = (k + 1) % n.size()
