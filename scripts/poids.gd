class_name Poids extends Node3D
## Le poids des géants, commun aux six. Avant le coup, le corps se ramasse et l'arme prend feu ; au coup, il se jette dedans ;
## après, le sol garde la marque. Chacun a sa couleur : on sait qui frappe, avec quoi et par où, sans rien lire.
const TEINTES := {"passeur": Color("4fb4c6"), "faucheur": Color("cfc58a"), "sonneuse": Color("58c795"), "cendre": Color("76a6ff"), "rondier": Color("ff5a2a"), "veilleur": Color("ffb45a")}
const DOS := ["spine_01", "spine_02", "spine_03"]
const LOURDS := {"sol": 1.15, "bond": 1.6, "bond_": 1.6, "fend": 1.3, "braises": 1.5, "plonge": 1.3, "embrase": 1.35, "braise": 1.3, "poing_l": 0.9, "poing_r": 0.9, "poings": 1.35, "tombe": 1.6, "paume": 1.25, "pied": 1.0, "coulee": 1.2, "eteins": 1.2, "plante": 1.0, "talon": 0.6, "talon_": 0.6, "vague0": 0.8, "vague1": 0.8, "vague2": 0.8}
var c: Colosse; var teinte := Color.WHITE; var chaude := 0.0; var gardes := {}; var arme_ := 0.0; var rage := 0.0; var coup := 0.0; var dose := 0.0; var tordu := Basis.IDENTITY
var fers: Array[MeshInstance3D] = []; var traces: Array[Dictionary] = []; var eclair_l := OmniLight3D.new(); var eclats: Array[MeshInstance3D] = []; var debris: Array[Dictionary] = []; var faites := {}
func preparer(k: Colosse) -> void:
	c = k; top_level = true; teinte = TEINTES.get(c.fichier, Color("ffb45a")); chaude = 1.0 if c.fichier in ["rondier", "veilleur"] else 0.0
	for x: String in ["c_garde", "d_garde"]:
		var an := c.ap.get_animation(x); var g := {}; for i in an.get_track_count():
			var os := String(an.track_get_path(i).get_concatenated_subnames()); if os in DOS and an.track_get_type(i) == Animation.TYPE_ROTATION_3D: g[os] = an.rotation_track_interpolate(i, 0.0)
		gardes[x] = g
	var pm := PlaneMesh.new(); pm.size = Vector2.ONE; pm.subdivide_width = 26; pm.subdivide_depth = 1
	for i in 2:
		var f := MeshInstance3D.new(); f.mesh = pm; f.cast_shadow = 0; f.extra_cull_margin = 12.0; f.top_level = true; f.visible = false; f.material_override = c.mo.shader("fer_feu", {"teinte": teinte, "chaude": chaude, "graine": i * 3.7}); add_child(f); fers.append(f)
	for x in c.mats: x.set_shader_parameter("veine", Vector3(teinte.srgb_to_linear().r, teinte.srgb_to_linear().g, teinte.srgb_to_linear().b) * 1.5)
	eclair_l.light_color = teinte.lerp(Color("ffd9a0"), 0.25); eclair_l.omni_range = 13.0; eclair_l.omni_attenuation = 1.4; eclair_l.light_energy = 0.0; eclair_l.shadow_enabled = false; eclair_l.top_level = true; add_child(eclair_l)
	for i in 16:
		var m := MeshInstance3D.new(); m.mesh = _caillou(i); m.material_override = c.mo.shader("eclat_sol", {"teinte": teinte, "chaude": chaude}); m.top_level = true; m.visible = false; add_child(m); eclats.append(m)
func _caillou(n: int) -> Mesh:                                             # un éclat de sol : huit coins tirés au sort, aucune boîte
	var r := RandomNumberGenerator.new(); r.seed = 91 + n; var p: Array[Vector3] = []
	for i in 8: p.append(Vector3((i & 1) - 0.5, (i >> 1 & 1) - 0.5, (i >> 2 & 1) - 0.5) * Vector3(1.0, 0.45, 0.75) * r.randf_range(0.55, 1.25) + Vector3(r.randf() - 0.5, r.randf() - 0.5, r.randf() - 0.5) * 0.2)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(-1)
	for q: Array in [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]: for k: int in [0, 2, 1, 0, 3, 2]: st.add_vertex(p[q[k]])
	st.generate_normals(); return st.commit()
# ---- La couleur de chaque lieu : les ombres et les clairs tirés de deux côtés, un vrai noir, une seule teinte vive (celle du gardien)
const LIEUX := {"vallee": [Color(0.004, 0.010, 0.018), Color(0.485, 0.495, 0.505), Color(1.0, 0.975, 0.92), 1.07, 1.0],                                                         # ombre, milieu, clair, contraste, saturation
	"greve": [Color(0.0, 0.012, 0.030), Color(0.40, 0.475, 0.545), Color(1.0, 0.965, 0.90), 1.10, 1.12], "champ": [Color(0.0, 0.006, 0.030), Color(0.50, 0.475, 0.47), Color(1.0, 0.975, 0.92), 1.09, 1.10],
	"fosse": [Color(0.004, 0.004, 0.012), Color(0.425, 0.42, 0.425), Color(1.0, 0.965, 0.89), 1.13, 1.0], "fonderie": [Color(0.0, 0.006, 0.026), Color(0.47, 0.47, 0.51), Color(1.0, 0.95, 0.89), 1.12, 1.14],
	"ronde": [Color(0.0, 0.006, 0.024), Color(0.44, 0.475, 0.55), Color(0.96, 0.98, 1.0), 1.09, 1.12], "lanterne": [Color(0.0, 0.004, 0.020), Color(0.46, 0.48, 0.525), Color(1.0, 0.975, 0.93), 1.08, 1.10]}
static func etalonner(e: Environment, nom: String) -> Environment:
	var l: Array = LIEUX[nom]; var g := Gradient.new(); g.offsets = PackedFloat32Array([0.0, 0.5, 1.0]); g.colors = PackedColorArray([l[0], l[1], l[2]]); g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC
	var t := GradientTexture1D.new(); t.gradient = g; t.width = 256; e.adjustment_enabled = true; e.adjustment_contrast = l[3]; e.adjustment_saturation = l[4]; e.adjustment_color_correction = t; return e
# ---- Le temps du coup : il retient, il lâche, il pèse
func tempo() -> float:
	if c.etat != "frappe": return 1.0
	var p := c._premier(); var d := p - c.t; if p > 0.0 and d > 0.0: return lerpf(1.0, 0.74, smoothstep(0.46, 0.34, d) * smoothstep(0.08, 0.16, d)) if d > 0.08 else 1.22
	return lerpf(1.22, 0.72, smoothstep(0.55, 0.30, coup)) if coup > 0.28 else 1.0
# ---- Le corps : le dos force sa torsion, le bassin descend et part vers l'avant, les pieds restent plantés
func peser(dt: float) -> void:
	tordu = Basis.IDENTITY; var frappe := c.etat == "frappe" and not c.geste.ends_with("pied") and not c.geste in ["c_rame", "c_ronde", "d_phare"]; var p := c._premier() if frappe else 0.0; var d := p - c.t
	arme_ = lerpf(arme_, smoothstep(0.62, 0.20, d) if frappe and p > 0.0 and d > 0.04 else 0.0, 1.0 - exp(-(9.0 if d > 0.04 else 30.0) * dt))
	rage = lerpf(rage, maxf(arme_, maxf(coup * 0.8, 0.22 if c.colere and c.visible and c.vivant() else 0.0)), 1.0 - exp(-10.0 * dt))
	if frappe and p > 0.0 and d < 0.06 and d > -0.05: coup = 1.0
	else: coup = maxf(0.0, coup - dt * 1.9)
	dose = lerpf(dose, 1.0 if frappe else 0.0, 1.0 - exp(-7.0 * dt)); if dose < 0.01 or c.etat in ["arrive", "fin", "felure", "loin"]: return
	var sq := c.sq; var sol := smoothstep(0.35, 0.0, c.corps.position.y); var pied := {}; for s: String in ["l", "r"]: pied[s] = sq.get_bone_global_pose(sq.find_bone("foot_" + s))
	var i3 := sq.find_bone("spine_03"); var avant := sq.get_bone_global_pose(i3).basis.orthonormalized(); var ga: Dictionary = gardes["d_garde" if c.colere else "c_garde"]; var penche := (-0.10 * arme_ + 0.17 * smoothstep(0.0, 0.8, coup)) * dose
	for n: String in DOS:
		var i := sq.find_bone(n); var q := sq.get_bone_pose_rotation(i); if ga.has(n):
			var e: Quaternion = (ga[n] as Quaternion).inverse() * q; if e.w < 0.0: e = -e
			var an := e.get_angle(); if an > 0.01: q = q * Quaternion(e.get_axis().normalized(), minf(an * 0.42, 0.20) * dose)
		sq.set_bone_pose_rotation(i, q); var par := sq.get_bone_global_pose(sq.get_bone_parent(i)).basis.orthonormalized(); sq.set_bone_pose_rotation(i, (par.inverse() * Basis(Vector3.RIGHT, penche * 0.36) * par * Basis(q)).get_rotation_quaternion())
	var ib := sq.find_bone("pelvis"); var dec := Vector3(0, -0.085 * arme_ - 0.10 * smoothstep(0.0, 0.7, coup), -0.07 * arme_ + 0.11 * smoothstep(0.0, 0.7, coup)) * dose * sol
	sq.set_bone_pose_position(ib, sq.get_bone_pose_position(ib) + sq.get_bone_global_pose(sq.get_bone_parent(ib)).basis.inverse() * dec)
	for s: String in ["l", "r"]: _jambe(sq, s, pied[s])
	tordu = (sq.get_bone_global_pose(i3).basis.orthonormalized() * avant.inverse()).orthonormalized()
func _jambe(sq: Skeleton3D, s: String, voulu: Transform3D) -> void:        # hanche, genou, cheville : le pied ne glisse pas d'un doigt
	var hc := sq.find_bone("thigh_" + s); var hm := sq.find_bone("calf_" + s); var hp := sq.find_bone("foot_" + s); var a := sq.get_bone_global_pose(hc); var b := sq.get_bone_global_pose(hm); var p := sq.get_bone_global_pose(hp)
	var l1 := a.origin.distance_to(b.origin); var l2 := b.origin.distance_to(p.origin); var v := voulu.origin - a.origin; var lg := clampf(v.length(), 0.2, (l1 + l2) * 0.998); var u := v.normalized(); var but := a.origin + u * lg; var x := (l1 * l1 - l2 * l2 + lg * lg) / (2.0 * lg)
	var pole := b.origin - a.origin + Vector3(0, 0, 0.05); pole = (pole - u * pole.dot(u)).normalized(); var genou := a.origin + u * x + pole * sqrt(maxf(l1 * l1 - x * x, 0.0))
	var r1 := Basis(Quaternion((b.origin - a.origin).normalized(), (genou - a.origin).normalized())); var nc := (r1 * a.basis).orthonormalized(); var r2 := Basis(Quaternion((r1 * (p.origin - b.origin)).normalized(), (but - genou).normalized())); var nm := (r2 * r1 * b.basis).orthonormalized()
	var par := sq.get_bone_global_pose(sq.get_bone_parent(hc)).basis.orthonormalized(); sq.set_bone_pose_rotation(hc, (par.inverse() * nc).get_rotation_quaternion()); sq.set_bone_pose_rotation(hm, (nc.inverse() * nm).get_rotation_quaternion()); sq.set_bone_pose_rotation(hp, (nm.inverse() * voulu.basis.orthonormalized()).get_rotation_quaternion())
# ---- L'arme prend feu avant de partir : c'est le signal, et c'est elle qu'on suit des yeux
func bruler(dt: float) -> void:
	var g := c._g(); var ici := c.etat == "frappe" and c.visible and c.corps.visible; var p := c._premier()
	for k in 2:
		var liste: Array = g.get("arme" if k == 0 else "gauche", []); var veut := 0.0
		if ici: for w: Array in liste: veut = maxf(veut, smoothstep(float(w[0]) - 0.62, float(w[0]) - 0.16, c.t) * (1.0 - smoothstep(float(w[1]) + 0.05, float(w[1]) + 0.40, c.t)))
		var f := fers[k]; var v: float = f.get_meta("v", 0.0); v = lerpf(v, veut, 1.0 - exp(-(16.0 if veut > v else 9.0) * dt)); f.set_meta("v", v); f.visible = v > 0.02; if not f.visible: continue
		var a: Vector3; var b: Vector3; var dos: Vector3; var arc := 0.0
		if k == 0:
			var r := c.rame.global_transform; var bout := r * Vector3(0, c.LONG_RAME, 0)
			if c.LAME != Vector3.ZERO: a = bout; b = r * (Vector3(0, c.LONG_RAME, 0) + c.LAME * 1.05); dos = r.basis.y.normalized(); arc = 0.13 * c.K
			else: a = r * Vector3(0, c.LONG_RAME * 0.42, 0); b = r * Vector3(0, c.LONG_RAME * 1.02, 0); dos = r.basis.z.normalized()
		else: var l := c._fer_gauche(); a = l[0]; b = l[1]; dos = l[2]; arc = l[3]
		var ax := (b - a); var lo := ax.length(); ax /= maxf(lo, 0.01); var x := (dos - ax * dos.dot(ax)).normalized(); if x.length() < 0.5: x = ax.cross(Vector3.UP).normalized()
		f.global_transform = Transform3D(Basis(x, ax, x.cross(ax)), a); var m := f.material_override as ShaderMaterial; m.set_shader_parameter("long", lo); m.set_shader_parameter("force", v); m.set_shader_parameter("arc", arc); m.set_shader_parameter("vif", clampf(coup, 0.0, 1.0)); m.set_shader_parameter("large", 0.92 if c.LAME == Vector3.ZERO or k == 1 else 1.05)
	eclair_l.light_energy = maxf(0.0, eclair_l.light_energy - dt * (6.0 + eclair_l.light_energy * 7.0))
	for q in traces:
		q.t += dt; (q.m as ShaderMaterial).set_shader_parameter("age", q.t); if float(q.t) > float(q.d): (q.n as Node3D).queue_free()
	traces = traces.filter(func(q: Dictionary) -> bool: return float(q.t) <= float(q.d))
	for e in debris:
		var n: MeshInstance3D = e.n; e.t += dt; if not e.pose: e.v += Vector3.DOWN * 17.0 * dt; e.x += (e.v as Vector3) * dt; e.b = Basis((e.w as Vector3).normalized(), (e.w as Vector3).length() * dt) * (e.b as Basis)
		if not e.pose and (e.x as Vector3).y < c.centre.y + 0.05 and (e.v as Vector3).y < 0.0: e.v = (e.v as Vector3) * Vector3(0.45, -0.28, 0.45); e.w *= 0.5; e.x.y = c.centre.y + 0.05; if (e.v as Vector3).length() < 1.3: e.pose = true
		n.global_transform = Transform3D((e.b as Basis).scaled(Vector3.ONE * float(e.s) * smoothstep(2.6, 1.9, float(e.t))), e.x); (n.material_override as ShaderMaterial).set_shader_parameter("chaud", exp(-float(e.t) * 1.9)); if float(e.t) > 2.6: n.visible = false
	debris = debris.filter(func(e: Dictionary) -> bool: return float(e.t) <= 2.6)
# ---- Ce qui reste au sol
func balafrer(li: PackedVector3Array) -> void:                             # l'arc du coup, brûlé dans la terre sous la lame
	var pts: Array[Vector3] = []; for i in range(1, li.size(), 2): var p := li[i]; if p.y < c.centre.y + 2.1: pts.append(Vector3(p.x, c.centre.y + 0.10, p.z))
	if pts.size() < 8 or pts[0].distance_to(pts[-1]) < 1.6: return
	var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var nb := pts.size(); var lon := 0.0
	for i in nb:
		var v := (pts[i] - c.global_position) * Vector3(1, 0, 1); v = v.normalized(); if i > 0: lon += pts[i].distance_to(pts[i - 1])
		for h in 2: im.surface_set_uv(Vector2(i / (nb - 1.0), h)); im.surface_set_uv2(Vector2(lon, 0)); im.surface_add_vertex(pts[i] - v * (0.75 if h == 0 else -0.25))
	im.surface_end(); _poser(im, "balafre", Transform3D.IDENTITY, 1.7, {})
func _poser(me: Mesh, sh: String, tf: Transform3D, d: float, pa: Dictionary) -> void:
	var m := MeshInstance3D.new(); m.mesh = me; m.cast_shadow = 0; m.top_level = true; var ma: ShaderMaterial = c.mo.shader(sh, {"teinte": teinte, "chaude": chaude, "duree": d, "graine": randf() * 9.0}); for k: String in pa: ma.set_shader_parameter(k, pa[k])
	m.material_override = ma; add_child(m); m.global_transform = tf; traces.append({"n": m, "m": ma, "t": 0.0, "d": d}); if traces.size() > 7: traces[0].t = 99.0
func choc(g: String) -> void:
	if not LOURDS.has(g) or not c.visible: return
	var f: float = LOURDS[g]; var b := Basis(Vector3.UP, c.cap); var p := c.rame.global_transform * (Vector3(0, c.LONG_RAME, 0) + c.LAME * 0.6)
	match g:
		"pied", "talon", "talon_": p = c._os(c.pied_leve)
		"paume", "poing_l": p = c._main("hand_l")
		"poing_r": p = c._main("hand_r")
		"poings", "coulee": p = c.global_position + b * Vector3(0, 0, 2.3)
		"tombe": if c.fichier != "faucheur": p = c.global_position + b * Vector3(0, 0, 0.8)
		"braise": p = c.fanal.global_position
		"vague0", "vague1", "vague2": p = c.global_position + b * Vector3(0, 0, 2.6)
	fracasser(p, f)
func fracasser(p: Vector3, f: float) -> void:
	p.y = c.centre.y; var q := QuadMesh.new(); q.size = Vector2.ONE * 7.0 * f; q.orientation = PlaneMesh.FACE_Y; _poser(q, "fracas", Transform3D(Basis(Vector3.UP, randf() * TAU), p + Vector3.UP * 0.085), 3.2, {"rayon": 3.5 * f})
	var h := PlaneMesh.new(); h.size = Vector2(3.4 * f, 4.2 * f); h.orientation = PlaneMesh.FACE_Z; h.center_offset = Vector3(0, 2.1 * f, 0); _poser(h, "gerbe_feu", Transform3D(Basis.IDENTITY, p), 0.62, {})
	eclair_l.global_position = p + Vector3.UP * 1.3; eclair_l.light_energy = 7.0 * f
	var n := 0; for m in eclats:
		if m.visible or n >= int(8.0 * f): continue
		n += 1; m.visible = true; var a := randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); debris.append({"n": m, "t": 0.0, "x": p + d * randf_range(0.2, 0.8) + Vector3.UP * 0.15, "v": d * randf_range(2.0, 5.5) * sqrt(f) + Vector3.UP * randf_range(4.0, 8.0) * sqrt(f), "w": Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized() * randf_range(5.0, 13.0), "b": Basis(Vector3.UP, a), "s": randf_range(0.14, 0.40) * f, "pose": false})
func ranger() -> void:
	rage = 0.0
	for q in traces: (q.n as Node3D).queue_free()
	traces.clear(); debris.clear(); eclair_l.light_energy = 0.0; dose = 0.0; coup = 0.0; arme_ = 0.0; for m in eclats: m.visible = false
	for f in fers: f.visible = false; f.set_meta("v", 0.0)
