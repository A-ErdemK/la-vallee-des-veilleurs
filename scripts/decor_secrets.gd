class_name DecorSecrets extends Node3D
## Trois traces, sans un mot, loin des chemins. Le banc de guet : une place creusée par l'attente, l'autre intacte. Le rocher aux mains : un enfant grandit, puis plus rien.
## La marche des lanternes : chacun y a rendu la sienne en partant ; une place est vide, et les braises se souviennent quand un veilleur approche.
const BANC := Vector2(13.0, 143.0); const MAINS := Vector2(-78.0, 29.5); const MARCHE := Vector2(-42.0, 54.0)
const NUS := [[BANC, 2.6], [MAINS + Vector2(0.3, -1.7), 2.8], [MARCHE, 3.4]]      # l'herbe s'y est usée : [centre, rayon]
var m: Monde
func batir(m_: Monde) -> void:
	m = m_; for q in NUS: _user(q[0], q[1])
	m.tex_ctrl.update(Image.create_from_data(Monde.N, Monde.N, false, Image.FORMAT_RGBA8, m.ctrl))
	m.mats["secret"] = m.shader("statue", {"ouvre": false, "seuil": 0.74}); m.mats["paroi"] = m.shader("statue", {"ouvre": false, "encre": true, "clair": Color("e2c6a6"), "fonce": Color("9a8088"), "mousse": 0.8, "seuil": 0.80})
	_banc(); _mains(); _marche()
func _user(c: Vector2, r: float) -> void:                                 # le sol foulé, là où quelqu'un est venu longtemps
	var n: int = Monde.N; var i0 := int((c.x / Monde.TAILLE + 0.5) * (n - 1)); var j0 := int((c.y / Monde.TAILLE + 0.5) * (n - 1)); var e := ceili(r / Monde.PAS) + 1
	for j in range(maxi(j0 - e, 0), mini(j0 + e + 1, n)):
		for i in range(maxi(i0 - e, 0), mini(i0 + e + 1, n)):
			var d := Vector2((float(i) / (n - 1) - 0.5) * Monde.TAILLE, (float(j) / (n - 1) - 0.5) * Monde.TAILLE).distance_to(c); var k := (j * n + i) * 4 + 1; m.ctrl[k] = maxi(m.ctrl[k], int(255.0 * (1.0 - smoothstep(r * 0.55, r, d))))
func _pierre(nom: String, c: Vector2, vers: float, y := 0.0, dur := true, ma := "secret") -> MeshInstance3D:
	var p := Vector3(c.x, m.hauteur(c.x, c.y) + y, c.y); var mi := m.pose("res://modeles/secrets/%s.glb" % nom, p, vers, 1.0, 0.0, m.mats[ma]); mi.visibility_range_end = 170.0; mi.visibility_range_end_margin = 12.0
	if dur: m.bloc(m.creux(mi.mesh), mi.transform)
	return mi
func _tour(profil: Array, seg := 12, plis := 0.0, nb := 5.0) -> ArrayMesh:            # une pièce tournée : [rayon, hauteur] de haut en bas
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := profil.size()
	for j in n:
		for i in seg + 1: var a := i * TAU / seg; var r: float = float(profil[j][0]) * (1.0 + plis * sin(a * nb + j)); st.set_uv(Vector2(float(i) / seg, float(j) / (n - 1))); st.add_vertex(Vector3(cos(a) * r, float(profil[j][1]), sin(a) * r))
	for j in n - 1:
		for i in seg: var a := j * (seg + 1) + i; for k in [a, a + seg + 1, a + 1, a + 1, a + seg + 1, a + seg + 2]: st.add_index(k)
	st.generate_normals(); return st.commit()
func _tissu(c: String, genre: int) -> ShaderMaterial: return m.shader("etoffe", {"teinte": Color(c), "genre": genre, "tours": 0.0})
func _piece(me: Mesh, ma: Material, t: Transform3D, portee := 70.0) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = me; n.material_override = ma; n.transform = t; n.visibility_range_end = portee; add_child(n); return n
func _fer() -> ArrayMesh:                                                # la lanterne des veilleurs : un toit en chapeau, quatre montants, un pied
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(_tour([[0.0, 0.262], [0.030, 0.250], [0.046, 0.222], [0.082, 0.190], [0.150, 0.152], [0.158, 0.140], [0.092, 0.150]], 14, 0.03), 0, Transform3D.IDENTITY)
	st.append_from(_tour([[0.090, -0.118], [0.112, -0.126], [0.118, -0.156], [0.100, -0.170], [0.0, -0.170]], 12), 0, Transform3D.IDENTITY)
	var t := TorusMesh.new(); t.inner_radius = 0.040; t.outer_radius = 0.054; t.rings = 12; t.ring_segments = 5; st.append_from(t, 0, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, 0.300, 0)))
	for k in 4: var a := k * PI / 2.0 + 0.4; var b := BoxMesh.new(); b.size = Vector3(0.015, 0.285, 0.015); st.append_from(b, 0, Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * 0.098, 0.010, sin(a) * 0.098)))
	return st.commit()
func _verre() -> ArrayMesh: return _tour([[0.055, 0.145], [0.078, 0.080], [0.086, 0.0], [0.080, -0.080], [0.060, -0.122]], 12)
func _plusieurs(me: Mesh, ma: Material, l: Array[Transform3D], ombre: bool) -> void:
	for t in l: var n := _piece(me, ma, t, 80.0 if ombre else 60.0); n.cast_shadow = 1 if ombre else 0
func _banc() -> void:
	var ry := 0.10; var mi := _pierre("banc", BANC, ry, -0.03); var o := mi.position; var b := Basis(Vector3.UP, ry)
	_piece(_fer(), _tissu("5c4a4e", 3), Transform3D(b * Basis(Vector3.BACK, 0.05), o + b * Vector3(-1.42, 0.17, 0.30))); _piece(_verre(), m.shader("decor_braise", {"porte": 3.4}), Transform3D(b * Basis(Vector3.BACK, 0.05), o + b * Vector3(-1.42, 0.17, 0.30)))
	var nu_ := _piece(m.modele("res://modeles/secrets/banc_peau.glb")[0], m.shader("decor_mains", {"mains": m._tex("decor_nuits"), "brun": Color("3a2630"), "rouge": Color("f3dfbd"), "use_": 0.3}), mi.transform, 45.0); nu_.cast_shadow = 0      # au dos, face à la vallée : les nuits comptées
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var idx := 0          # sur la place vide, une couverture pliée : trois plis, qui pendent un peu devant
	for k in 3:
		var y := 0.050 * k; var lx := 0.29 - 0.022 * k; var lz := 0.215 - 0.014 * k; var nu := 14
		for i in nu + 1:
			var a := i * TAU / nu; var c := Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.38) * lx, signf(sin(a)) * pow(absf(sin(a)), 0.38) * lz)
			for q in [[0.86, 0.0], [0.99, 0.012], [1.0, 0.034], [0.93, 0.051], [0.0, 0.056]]: st.set_uv(Vector2(float(i) / nu, float(q[1]) * 16.0 + k * 0.33)); st.add_vertex(Vector3(c.x * q[0] + 0.014 * k, y + float(q[1]) + 0.004 * sin(a * 3.0 + k), c.y * q[0]))
		for i in nu:
			for q in 4: var a := idx + i * 5 + q; for z in [a, a + 1, a + 5, a + 1, a + 6, a + 5]: st.add_index(z)
		idx += (nu + 1) * 5
	st.generate_normals(); var laine := _tissu("8e2c1a", 4); laine.set_shader_parameter("grain", 0.6); _piece(st.commit(), laine, Transform3D(b * Basis(Vector3.UP, 0.10), o + b * Vector3(0.58, 0.525, 0.06)))
func _mains() -> void:
	var ry := 2.92; var mi := _pierre("mains", MAINS, ry, -0.12, true, "paroi"); var p: Mesh = m.modele("res://modeles/secrets/mains_peau.glb")[0]
	var n := _piece(p, m.shader("decor_mains", {"mains": m._tex("decor_mains")}), mi.transform, 90.0); n.cast_shadow = 0
func _marche() -> void:
	var c := MARCHE; var ry := atan2(c.x, c.y + 124.0);                   # la place vide montre la tour : c'est là-haut qu'est la lanterne qui manque
	var mi := _pierre("marche", c, ry, -0.02); var b := Basis(Vector3.UP, ry); var fers: Array[Transform3D] = []; var r := RandomNumberGenerator.new(); r.seed = 12
	for i in 9:
		if i == 4: continue
		var t := (i - 4) * 0.335; var p := mi.position + b * Vector3(sin(t) * 2.55, 0.46, -cos(t) * 2.55); var e := r.randf_range(0.98, 1.32); var penche := Basis(Vector3.RIGHT, r.randfn(0.0, 0.03)) * Basis(Vector3.BACK, r.randfn(0.0, 0.03)); var y := 0.170 * e
		if i == 7: penche = Basis(Vector3.BACK, 1.45) * Basis(Vector3.UP, 0.5); y = 0.135 * e                # l'une est tombée, personne ne l'a relevée
		fers.append(Transform3D((b * Basis(Vector3.UP, r.randf() * TAU) if i != 7 else b) * penche * Basis().scaled(Vector3.ONE * e), p + Vector3.UP * y))
	_plusieurs(_fer(), _tissu("5c4a4e", 3), fers, true); _plusieurs(_verre(), m.shader("decor_braise"), fers, false)
