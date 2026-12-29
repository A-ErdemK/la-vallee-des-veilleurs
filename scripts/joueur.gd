class_name Joueur extends CharacterBody3D
## Le veilleur : marche, course, saut, escalade, roulade, nage et vol plané.
signal bruit(nom: String, force: float)
signal esquive(de: Vector3)                                              # la roulade vient de traverser un coup
const COURSE := 5.4; const SPRINT := 8.8; const SAUT := 8.0; const GRAV := 21.0
var monde: Monde; var cam := Camera3D.new(); var pivot := Node3D.new(); var corps: Node3D; var sq: Skeleton3D; var ap: AnimationPlayer; var cape := Cape.new(); var lanterne := OmniLight3D.new()
var lacet := 0.0; var tangage := -0.12; var dist := 5.0; var actif := false; var etat := "sol"; var coyote := 0.0; var tampon := 0.0; var roul := 0.0; var regard := Vector3.FORWARD; var penche := 0.0; var air := 0.0; var vmax := 0.0; var lisse := Vector3.ZERO
var grimpe := 0.0; var g_dur := 0.62; var g_vit := 0.0; var pousse_mur := 0.0; var g0 := Vector3.ZERO; var g1 := Vector3.ZERO; var g2 := Vector3.ZERO; var anim := ""; var pas_t := 0.0; var courants: Array = []; var secousse := 0.0; var recul_c := Vector2.ZERO; var recul_v := Vector2.ZERO; var secoue := 1.0; var rase := 0.0; var coup := 0.0; var sensations := 1.0; var geste := 0.0; var dernier_sur := Vector3.ZERO; var fov := 64.0; var sensi := 0.0024; var souris_t := 9.0
var ombre_tete: Node3D; var couche := 0.0; var elans := 1; var etoiles := 0; var elans_max := 1; var elan_t := 0.0; var vit := 0.0; var angle := 0.0; var porte := 0.0; var recul := 5.0; var recul_t := 0.0; var visee := Vector3.ZERO; var appui := Vector2.ZERO; var v_prec := Vector3.ZERO; var tourne := 0.0; var centre := Vector3.ZERO; var ecrase := 0.0; var ecrase_v := 0.0; var trainee := Trainee.new(); var repos := 0.0

func _ready() -> void:
	var c := CollisionShape3D.new(); var f := CapsuleShape3D.new(); f.radius = 0.3; f.height = 1.76; c.shape = f; c.position.y = 0.88; add_child(c); collision_mask = 3; floor_max_angle = deg_to_rad(50); floor_snap_length = 0.45; floor_constant_speed = true
	add_child(pivot); corps = load("res://modeles/heros/corps.glb").instantiate(); pivot.add_child(corps); sq = corps.find_children("*", "Skeleton3D", true, false)[0]; var mi: MeshInstance3D = corps.find_children("*", "MeshInstance3D", true, false)[0]
	mi.mesh = load("res://modeles/heros/corps_colore.res"); mi.material_override = monde.shader("heros", {"lisere": 0.55})
	ap = AnimationPlayer.new(); sq.get_parent().add_child(ap); ap.root_node = NodePath(".."); ap.add_animation_library("", load("res://modeles/heros/anims.res")); ap.playback_default_blend_time = 0.0; ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_habiller(); add_child(cape); cape.preparer(sq, monde.shader("cape", {"traverse": 0.5})); add_child(trainee)
	add_child(cam); cam.top_level = true; cam.far = 1500.0; cam.near = 0.08; cam.fov = fov; cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; jouer("repos")

func _attache(os: String) -> BoneAttachment3D: var b := BoneAttachment3D.new(); sq.add_child(b); b.bone_name = os; return b
func _tour(profil: Array, seg := 18, plis := 0.0, nb := 9.0, vague := 0.0) -> ArrayMesh:                       # pièce tournée, comme sur un tour de potier
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in profil.size():
		for i in seg + 1: var a := i * TAU / seg; st.set_uv(Vector2(i / float(seg), j / float(profil.size() - 1))); var b := j / float(profil.size() - 1); var r: float = profil[j][0] * (1.0 + plis * (sin(a * nb + b * 1.3) * 0.65 + sin(a * roundf(nb * 1.7) + 2.0) * 0.35) * (b if vague == 0.0 else 1.0)); st.add_vertex(Vector3(cos(a) * r, profil[j][1] + vague * profil[j][0] * profil[j][0] * (sin(a * 2.0 + 0.7) + 0.6 * sin(a * 3.0 + 2.1)), sin(a) * r))
	for j in profil.size() - 1:
		for i in seg: var a := j * (seg + 1) + i; for k in [a, a + seg + 1, a + 1, a + 1, a + seg + 1, a + seg + 2]: st.add_index(k)
	st.generate_normals(); return st.commit()
func _mat(c: String, lueur := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = Color(c); m.roughness = 1.0; m.metallic_specular = 0.1; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.rim_enabled = true; m.rim = 0.35; m.rim_tint = 0.6
	if lueur > 0.0: m.emission_enabled = true; m.emission = Color(c); m.emission_energy_multiplier = lueur
	return m
func _etoffe(c: String, genre := 0, tours := 16.0) -> ShaderMaterial: return monde.shader("etoffe", {"teinte": Color(c), "genre": genre, "tours": tours, "detache": 1.0})
func _piece(par: Node, me: Mesh, m: Material, t := Transform3D.IDENTITY) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = me; n.material_override = m; n.transform = t; par.add_child(n); return n

var masque: MeshInstance3D
func _masque() -> ArrayMesh:                                             # plaque de bois bombée, arête du nez, menton resserré
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var nu := 20; var nv := 22
	for j in nv + 1:
		for i in nu + 1:
			var u := i / float(nu) * 2.0 - 1.0; var v := j / float(nv); var l := (1.0 - 0.10 * pow(1.0 - v, 4.0)) * (1.0 - 0.40 * pow(v, 2.6)) * sqrt(1.0 - 0.80 * pow(v, 9.0)); var a := u * 1.02 * l
			var r := 0.156 - 0.018 * pow(v, 3.0) + 0.020 * exp(-pow(u / 0.13, 2.0)) * smoothstep(0.28, 0.62, v) * smoothstep(0.74, 0.64, v) - 0.007 * exp(-pow((absf(u) - 0.42) / 0.20, 2.0)) * exp(-pow((v - 0.49) / 0.09, 2.0))
			st.set_uv(Vector2(u * 0.5 + 0.5, v)); st.add_vertex(Vector3(sin(a) * r, -0.012 - v * 0.205 + 0.016 * u * u * maxf(v - 0.5, 0.0), cos(a) * r - 0.004))
	for j in nv:
		for i in nu: var q := j * (nu + 1) + i; for k in [q, q + 1, q + nu + 1, q + 1, q + nu + 2, q + nu + 1]: st.add_index(k)
	st.generate_normals(); return st.commit()
func _habiller() -> void:
	var rest := sq.get_bone_global_rest(sq.find_bone("Head")); var inv := rest.affine_inverse(); var tete := _attache("Head"); var pose := Node3D.new(); tete.add_child(pose); pose.transform = inv * Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0, rest.origin.y + 0.195, rest.origin.z + 0.01)); ombre_tete = pose; var chap := Node3D.new(); pose.add_child(chap); chapeau = Node3D.new(); chap.add_child(chapeau); chapeau.position = Vector3(0.0, 0.205, 0.0); chap.transform = Transform3D(Basis(Vector3.RIGHT, -0.13), Vector3(0, 0.022, -0.012))
	var paille := _etoffe("6e5540", 1, 26.0); paille.set_shader_parameter("ebreche", 0.452); _piece(chap, _tour([[0.004, 0.225], [0.05, 0.185], [0.115, 0.115], [0.20, 0.045], [0.32, -0.030], [0.445, -0.105], [0.449, -0.118], [0.30, -0.040], [0.13, 0.040]], 64, 0.010, 5.0, 0.10), paille); _piece(chap, _tour([[0.178, 0.060], [0.182, 0.072], [0.118, 0.128], [0.110, 0.122]], 32, 0.02, 7.0, 0.05), _etoffe("a8391f"))
	_piece(pose, _tour([[0.10, 0.075], [0.132, 0.035], [0.139, -0.03], [0.139, -0.10], [0.126, -0.19], [0.07, -0.24]], 28, 0.02, 7.0, 0.05), _etoffe("1c1a22"))
	masque = _piece(pose, _masque(), monde.shader("masque"))
	var ech := _attache("neck_01"); var rn := sq.get_bone_global_rest(sq.find_bone("neck_01")); var pe := Node3D.new(); ech.add_child(pe); pe.transform = rn.affine_inverse() * Transform3D(Basis(Vector3.RIGHT, 0.12), rn.origin + Vector3(0, 0.0, 0.01)); var laine := _etoffe("8e2c1a", 4); _piece(pe, _tour([[0.108, 0.150], [0.136, 0.142], [0.148, 0.110], [0.142, 0.078], [0.118, 0.066]], 40, 0.05, 3.0, 0.7), laine, Transform3D(Basis(Vector3.BACK, 0.10), Vector3.ZERO)); _piece(pe, _tour([[0.120, 0.095], [0.158, 0.084], [0.176, 0.045], [0.166, 0.004], [0.130, -0.014]], 40, 0.06, 4.0, 0.7), laine, Transform3D(Basis(Vector3.BACK, -0.13), Vector3.ZERO)); _piece(pe, _tour([[0.13, 0.03], [0.182, 0.012], [0.196, -0.028], [0.182, -0.062], [0.12, -0.070]], 40, 0.06, 5.0, 0.7), laine, Transform3D(Basis(Vector3.BACK, 0.07), Vector3.ZERO))
	var ba := _attache("pelvis"); var rb := sq.get_bone_global_rest(sq.find_bone("pelvis")); var pb := Node3D.new(); ba.add_child(pb); pb.transform = rb.affine_inverse() * Transform3D(Basis(), rb.origin)
	_piece(pb, _tour([[0.158, 0.13], [0.172, 0.06], [0.186, -0.02], [0.222, -0.15], [0.236, -0.235]], 54, 0.075, 9.0), _etoffe("2a2b36")); _piece(pb, _tour([[0.238, -0.232], [0.243, -0.262], [0.232, -0.264]], 54, 0.075, 9.0, 0.0001), _etoffe("b8431f")); _piece(pb, _tour([[0.168, 0.115], [0.180, 0.112], [0.186, 0.06], [0.176, 0.055]], 24), _etoffe("6a4430", 2))
	_armer()
	la = Node3D.new(); la.name = "Lanterne"; hanche = pb; poing = _attache("hand_r"); pb.add_child(la); la.position = Vector3(-0.25, -0.10, 0.05)
	_piece(la, _tour([[0.0, 0.10], [0.045, 0.07], [0.05, 0.06]], 8), _mat("3b2c26")); _piece(la, _tour([[0.036, 0.06], [0.046, 0.0], [0.036, -0.06]], 8), _mat("ffb45c", 2.6)); _piece(la, _tour([[0.05, -0.06], [0.05, -0.08], [0.0, -0.085]], 8), _mat("3b2c26"))
	lanterne.light_color = Color("ffae5e"); lanterne.omni_range = 7.0; lanterne.light_energy = 0.0; lanterne.shadow_enabled = false; la.add_child(lanterne)
	var ts := Transform3D(Basis().scaled(Vector3(0.62, 1.0, 1.05)), Vector3(0.225, -0.05, -0.03)); _piece(pb, _tour([[0.0, 0.082], [0.062, 0.078], [0.082, 0.05], [0.090, -0.03], [0.078, -0.078], [0.0, -0.09]], 24), _etoffe("8a5c3e", 2), ts)
	_piece(pb, _tour([[0.0, 0.090], [0.068, 0.086], [0.090, 0.052], [0.096, 0.0], [0.092, -0.012]], 24, 0.02, 3.0), _etoffe("6a4430", 2), ts); _piece(pb, _tour([[0.0, 0.014], [0.013, 0.0], [0.0, -0.014]], 8), _etoffe("e0b45c"), Transform3D(Basis(), Vector3(0.287, -0.062, -0.03)))

var hampe: Node3D; var dos_: Node3D; var braise_: ShaderMaterial
func _armer() -> void:                                                    # fer d'un seul côté, brassards, et la hampe d'allumeur en travers du dos
	var fer := _etoffe("4b4f5c", 3); var ep := _repere("upperarm_l"); var bras := Transform3D(Basis(), Vector3(0, 1.441, -0.066)); var cuir := _etoffe("3d271d", 2); _piece(ep, Tenue.lame(0.262, 0.345, 0.074, 0.078, 1.75), fer, bras); _piece(ep, Tenue.lame(0.205, 0.292, 0.084, 0.090, 1.75), fer, bras); _piece(ep, Tenue.lame(0.128, 0.238, 0.082, 0.104, 1.70), fer, bras)
	for c in ["l", "r"]: var s := 1.0 if c == "l" else -1.0; _piece(_repere("lowerarm_" + c), _tour([[0.050, 0.0], [0.063, 0.015], [0.060, 0.10], [0.051, 0.165], [0.056, 0.175]], 16), fer, Transform3D(Basis(Vector3.BACK, -s * PI * 0.5), Vector3(s * 0.425, 1.441, -0.068))); _piece(_repere("lowerarm_" + c), _tour([[0.058, -0.035], [0.066, 0.0], [0.066, 0.03], [0.058, 0.05]], 16), cuir, Transform3D(Basis(Vector3.BACK, -s * PI * 0.5), Vector3(s * 0.373, 1.441, -0.068))); _piece(_repere("calf_" + c), _tour([[0.080, 0.080], [0.089, 0.060], [0.088, -0.055], [0.074, -0.085]], 18), cuir, Transform3D(Basis(), Vector3(s * 0.089, 0.532, 0.0))); _piece(_repere("calf_" + c), Tenue.genou(), fer, Transform3D(Basis(), Vector3(s * 0.089, 0.532, 0.002)))
	dos_ = _repere("spine_03"); braise_ = monde.shader("braise"); hampe = Tenue.hampe(self, braise_); dos_.add_child(hampe); hampe.transform = AU_DOS; hampe.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
const AU_DOS := Transform3D(Vector3(0.788, 0.612, 0.069), Vector3(-0.612, 0.788, -0.07), Vector3(-0.097, 0.013, 0.995), Vector3(0.585, 0.50, -0.265)); const EN_TRAVERS := Transform3D(Vector3(0, 1, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0.95, 1.30, -0.21))
func _repere(os: String) -> Node3D:                                       # un repère debout, posé sur un os : on y place les pièces aux mesures du corps
	var n := Node3D.new(); _attache(os).add_child(n); n.transform = sq.get_bone_global_rest(sq.find_bone(os)).affine_inverse(); return n
## Le combat à la hampe. nom du geste, instant du choc, fin de l'engagement (on peut enchaîner), durée.
const COUPS := {1: ["coup1", 0.185, 0.33, 0.78], 2: ["coup2", 0.155, 0.32, 0.78], 3: ["coup3", 0.325, 0.70, 1.2], 4: ["plante", 0.02, 0.42, 0.85], 5: ["roue", 0.14, 0.60, 1.25], 6: ["roue", 0.14, 0.66, 1.25],
	21: ["estoc", 0.20, 0.35, 0.80], 22: ["leve", 0.185, 0.32, 0.80], 23: ["saute", 0.165, 0.3, 0.6], 24: ["fracas", 9.0, 9.0, 9.0], 25: ["glisse", 0.135, 0.28, 0.80], 26: ["fente", 0.165, 0.38, 0.90], 27: ["final", 0.325, 0.80, 1.25], 28: ["abat", 0.03, 0.44, 0.88]}
const SUITES := [[1, 2, 21, 3], [1, 2, 21, 22, 27], [22, 1, 3], [22, 1, 25, 27]]      # la phrase de chaque lame : la Crosse, Rosée, Basalte, Dernière Braise
const FAMILLE := {21: 2, 22: 2, 23: 3, 25: 1, 26: 3, 27: 3, 28: 4}; const PORTEES := {21: 1.3, 25: 1.0, 26: 2.4, 27: 1.4}
const FORCES := {21: [1.15, 1.0], 22: [1.0, 1.0], 23: [0.75, 1.8], 25: [1.1, 1.2], 26: [0.75, 1.4], 27: [1.5, 2.0], 28: [1.6, 3.0]}      # blessure, et poids sur la garde : sauter ou finir sa phrase casse bien plus qu'un coup simple
var touche_ := false; var etape := 0; var suite_t := 0.0; var lourd := false
func _suivant() -> int: etape = (etape + 1) % (SUITES[arme_k] as Array).size(); return SUITES[arme_k][etape]
func _attaquer(veut: Vector3) -> void:                                    # quel coup part, selon ce que le corps était en train de faire
	if etat == "roule": etape = etape if suite_t > 0.0 else 0; _frapper(25, veut)
	elif suite_t > 0.0: _frapper(_suivant(), veut)
	elif Input.is_action_pressed("sprint") and Vector2(velocity.x, velocity.z).length() > 6.5: etape = 0; _frapper(26, veut)
	else: etape = 0; _frapper(SUITES[arme_k][0], veut)
	suite_t = 0.0
func _proie(l0: float) -> Vector3:                                        # l'ennemi visé, sinon le plus proche devant soi
	if vise and vise.global_position.distance_to(global_position) < l0: return vise.global_position
	var b := Vector3.INF
	for e in ennemis: var d := (e - global_position) * Vector3(1, 0, 1); if d.length() < l0 and (d.normalized().dot(regard) > 0.2 or d.length() < 3.5): l0 = d.length(); b = e
	return b
func _tailler() -> void:                                                  # un coup en plein saut ; bouton tenu, il devient le grand fracas à deux mains
	etat = "taille"; tampon_f = 0.0; arme = 3.2; coup_n = 23; coup_t = 0.0; coup_fait = false; second = false; lourd = false; art = 0; art_v = 1.0; attente = ""; immobile = 0.0; velocity.y = maxf(velocity.y, 2.2); depenser(23); anim = ""; jouer("saute", 1.0, 0.04); bruit.emit("fouet", 0.9)
	var p := _proie(7.5); if p != Vector3.INF: regard = ((p - global_position) * Vector3(1, 0, 1)).normalized()
func _en_taille(dt: float) -> void:
	coup_t += dt; var p := _proie(8.0); var plat := Vector3(velocity.x, 0, velocity.z)
	if not lourd and coup_t >= 0.13 and not coup_fait and Input.is_action_pressed("frappe") and actif: lourd = true; coup_n = 24; coup_t = 0.0; velocity.y = 5.6; depenser(28); anim = ""; jouer("fracas", 1.0, 0.06); bruit.emit("serre", 0.7)
	if p != Vector3.INF and (lourd or not coup_fait): var d := (p - global_position) * Vector3(1, 0, 1); regard = d.normalized() if d.length() > 0.2 else regard; plat = regard * clampf((d.length() - (1.9 if lourd else 1.6) - (0.45 if geant_but > 0.0 else 0.0)) / (0.30 if lourd else 0.16), 0.0, 10.5)
	elif p != Vector3.INF: plat = plat.move_toward(Vector3.ZERO, 160.0 * dt)
	velocity = Vector3(plat.x, velocity.y - GRAV * dt * ((0.55 if coup_t < 0.26 else 3.2) if lourd else (0.5 if coup_t < 0.22 else 1.3)), plat.z)
	if not lourd and not coup_fait and coup_t >= 0.165: coup_fait = true; frappe_.emit(23)
	if is_on_floor() and coup_t > 0.06:
		vmax = 0.0; ecrase_v = -2.4 if lourd else -1.2
		if lourd: coup_n = 28; etat = "frappe"; coup_t = 0.0; coup_fait = false; velocity = Vector3.ZERO; etape = 0; anim = ""; jouer("abat", 1.0, 0.0); secousse = maxf(secousse, 0.6); return
		if not coup_fait: coup_fait = true; frappe_.emit(23)
		etat = "sol"; etape = 0; suite_t = 0.45; geste = 0.10; anim = ""; jouer("reception", 1.2, 0.10); bruit.emit("sol", 0.5)
	elif coup_t > 3.0: etat = "air"
var serre_cam := 0.0; var fourreau := Vector3.ZERO; var f_vit := Vector3.ZERO                    # pendant une forme (formes.gd) : direction de la hampe tenue en fourreau, vitesse imposée
var serre_t := 0.0; var serre_n := 0; var vrille := 0.0; var second := false; var boule: MeshInstance3D; var boule_f := 0.0
signal frappe_(n: int)
var enclos := Vector4.ZERO; var serre_g := 0.0; var biais := 0.0;      # biais : face à un géant, la caméra se met de trois quarts pour que le héros ne soit jamais devant lui
var geant := 0.0; var geant_but := 0.0; var envol := 0.0; var envol_but := 0.0; var combats := true; var melee := 0.0; var fleuri := 0.0; var elan_cam := 0.0; var sens_y := 1.0; var vers_e := Vector3.ZERO; var arme := 0.0; var prise := 0.0; var coup_n := 0; var coup_t := 0.0; var coup_fait := false; var tampon_f := 0.0; var intouchable := 0.0; var bond := 1.0; var ennemis: Array[Vector3] = []
var vise: Eteint; var bascule := 0.0; var recentre := 0.0; var ravive_t := 0.0; var ravive := false      # l'adversaire fixé (combat.gd) ; un coup sec de souris ou de stick passe au suivant
var sac: Sac; var endu := 100.0; var endu_m := 100.0; var endu_t := 0.0; var refus := 0.0; var art := 0; var art_de := Vector3.ZERO; var art_v := 1.0; var av_etat := ""      # l'endurance ne compte qu'au combat : on explore librement
func peut() -> bool:
	if endu > 0.0 or melee < 0.4: return true
	refus = 1.0; return false
func depenser(n: int) -> void: if melee > 0.4 and sac: endu = maxf(-12.0, endu - sac.cout(n)); endu_t = 0.45 if endu > 0.0 else 0.95
func esquive_() -> bool: return Input.is_action_just_pressed("roule") and peut()
func _souffler(dt: float) -> void:
	if etat == "roule" and av_etat != "roule": depenser(0)
	av_etat = etat; refus = maxf(0.0, refus - dt * 3.0); endu_t -= dt
	if endu_t <= 0.0 and etat not in ["serre", "ravive"]: endu = minf(endu_m, endu + dt * (48.0 if melee > 0.4 else 160.0))
var lames: Array[Node3D] = []; var fourreaux: Array[Node3D] = []; var arme_k := 0
func prendre_arme(k: int) -> void:
	arme_k = k
	if lames.is_empty():
		var bois := Node3D.new(); hampe.add_child(bois); for x in hampe.get_children(): if x is MeshInstance3D: x.reparent(bois)
		lames.append(bois); fourreaux.append(Node3D.new()); hampe.add_child(fourreaux[0])
		for i in 3: var l := Tenue.sabre(self, i); hampe.add_child(l[0]); hampe.add_child(l[1]); lames.append(l[0]); fourreaux.append(l[1])
	for x in hampe.get_node("Braise").get_children(): if x != boule: x.visible = k == 0
	_degainer()
func _degainer() -> void:                                                 # au fourreau sur le dos, nue dans la main
	var nue := hampe.get_parent() == dos_ and hampe.transform.is_equal_approx(AU_DOS) or etat == "forme"
	for i in lames.size(): lames[i].visible = i == arme_k; fourreaux[i].visible = i == arme_k and nue
	if arme_k > 0: (lames[arme_k].get_node("Acier") as Node3D).visible = not nue
func raviver() -> void: etat = "ravive"; ravive_t = 0.0; ravive = false; attente = ""; immobile = 0.0; arme = 3.0; anim = ""; jouer("lanterne", 2.3, 0.10); bruit.emit("fouet", 0.35)
func _frapper(n: int, veut: Vector3) -> void:
	tampon_f = 0.0; arme = 3.2; etat = "frappe"; coup_n = n; coup_t = 0.0; coup_fait = false; second = false; attente = ""; immobile = 0.0; bond = float(PORTEES.get(n, 0.4 if n < 3 or n > 20 else 0.9)); suite_t = 0.0
	if veut.length() > 0.1: regard = veut.normalized()
	var mieux := 1e9; var ou := Vector3.INF                               # le coup se tourne de lui-même vers l'ennemi visé
	for e in ennemis:
		var d := e - global_position; d.y = 0.0; var l := d.length(); if l > 5.5 or l < 0.05: continue
		var s := l - 3.0 * d.normalized().dot(regard); if s < mieux and d.normalized().dot(regard) > -0.35 + (0.35 if veut.length() > 0.1 else 0.0) - (0.7 if l < 2.4 else 0.0): mieux = s; ou = e
	if vise and vise.global_position.distance_to(global_position) < (9.0 if n in [5, 6] else 6.5): ou = vise.global_position
	depenser(n); art = 0; art_v = sac.vit() if sac else 1.0; if n in [5, 6] and arme_k == 1: art = 1; art_de = global_position; n = 3; coup_n = 3; art_v = 1.6; intouchable = maxf(intouchable, 0.45)
	elif n in [5, 6] and arme_k == 2: art = 2; n = 3; coup_n = 3
	touche_ = ou != Vector3.INF and art != 1
	if ou != Vector3.INF: var d2 := ou - global_position; d2.y = 0.0; regard = d2.normalized(); bond = clampf(d2.length() - (2.3 if n == 21 else 1.55) - (0.45 if geant_but > 0.0 else 0.0), 0.0, 4.2 if n == 26 else 2.9); if art == 1: bond = d2.length() + 2.6
	elif art == 1: bond = 5.0
	if n in [5, 6]: bond = 0.0
	anim = ""; jouer(COUPS[n][0], art_v, 0.02 if n in [5, 6] else 0.045); bruit.emit("fouet", 0.55 + 0.2 * int(FAMILLE.get(n, n)))
func _serrer(dt: float, veut: Vector3) -> void:                          # le coup retenu : la braise enfle, un palier, deux paliers, puis on relâche
	serre_t += dt; arme = 3.2; velocity.y -= GRAV * dt; var plat := Vector3(velocity.x, 0, velocity.z).move_toward(veut * 1.7, 30.0 * dt); velocity.x = plat.x; velocity.z = plat.z; jouer("serre", 1.0 + serre_n * 0.35, 0.10)
	var d := vers_proche(); _tourner(d if d != Vector3.ZERO else veut, 6.0, dt)
	var n := 2 if serre_t > 1.15 else (1 if serre_t > 0.42 else 0)
	if n > serre_n: serre_n = n; boule_f = 1.6; secousse = maxf(secousse, 0.12 + 0.14 * n); bruit.emit("palier", float(n))
	if n > 0: secousse = maxf(secousse, 0.03 + 0.05 * n)
	if not is_on_floor(): etat = "air"
	elif actif and esquive_():
		etat = "roule"; roul = 0.55; anim = ""; if veut.length() > 0.1: regard = veut.normalized()
		jouer("roulade", 1.2, 0.05); bruit.emit("roule", 0.6)
	elif tampon > 0.0: _sauter()
	elif not actif: etat = "sol"
	elif not Input.is_action_pressed("frappe"):
		if n > 0: _frapper(4 + n, Vector3.ZERO); bruit.emit("elan", 0.5 + 0.2 * n)
		else: etat = "sol"
func vers_proche() -> Vector3:
	var b := Vector3.ZERO; var l := 6.0
	for e in ennemis: var d := e - global_position; d.y = 0.0; if d.length() < l and d.length() > 0.05: l = d.length(); b = d / l
	return b
func _boule(dt: float) -> void:                                          # le feu qui se rassemble dans la petite cage, au bout de la hampe
	boule_f = lerpf(boule_f, 1.0, 1.0 - exp(-9.0 * dt)); var ma := boule.material_override as ShaderMaterial; var c: float = ma.get_shader_parameter("charge"); var but := ([0.35, 0.72, 1.15][serre_n] as float) * boule_f if etat == "serre" else (1.0 if etat == "frappe" and coup_n >= 5 and coup_t < 0.34 else 0.0)
	c = lerpf(c, but, 1.0 - exp(-(14.0 if but > c else 9.0) * dt)); ma.set_shader_parameter("charge", c); boule.visible = c > 0.03; braise_.set_shader_parameter("souffle", c * 0.8)
func pousser(x: float, y: float) -> void: recul_v = Vector2(x, y)               # la caméra part dans le sens de la lame, puis revient
var lien_t := 0.0; var lien := 0.0; var lien_a := 0.0
func lier(v: Vector3) -> void:                                            # les deux crosses se prennent : il tient, puis ouvre (combat.gd, le Nœud)
	etat = "lien"; lien_t = 0.0; regard = v; velocity = Vector3.ZERO; intouchable = maxf(intouchable, 1.1); arme = 3.0; attente = ""; anim = ""; tampon_f = 0.0; jouer("noeud", 1.0, 0.03)
func encaisser(de: Vector3) -> bool:                                      # la roulade traverse les coups
	if etat == "roule" and roul > 0.10 and intouchable <= 0.0 and actif: esquive.emit(de); return false
	if intouchable > 0.0 or etat == "roule" and roul > 0.10 or etat in ["pique", "grimpe", "forme", "lien"] or not actif: return false
	if arme_k == 2 and etat == "frappe" and coup_t < float(COUPS[coup_n][1]) + 0.05: intouchable = 0.7; secousse = maxf(secousse, 0.6); return true      # Basalte : le coup lancé ne s'arrête plus, même sous le choc
	var d := global_position - de; d.y = 0.0; d = d.normalized(); etat = "touche"; coup_t = 0.0; velocity = d * 8.5 + Vector3.UP * 1.5; regard = -d; intouchable = 1.0; arme = 3.0; attente = ""; anim = ""; jouer("touche", 1.0, 0.02); secousse = maxf(secousse, 0.6); return true
func _tenir(dt: float) -> void:                                           # la hampe suit les deux mains ; en courant, la seule main droite, pointe vers l'arrière
	var gs := sq.global_transform; var md := gs * sq.get_bone_global_pose(sq.find_bone("hand_r")) * Vector3(0, 0.09, 0); var mg := gs * sq.get_bone_global_pose(sq.find_bone("hand_l")) * Vector3(0, 0.09, 0)
	var deux := etat in ["taille", "frappe", "pique", "touche", "serre", "lien"] or anim == "garde"; var bc := gs.basis.orthonormalized(); var ax := (mg - md).normalized() if deux else (bc * Vector3(-0.30, 0.42, -0.86)).normalized(); var o := md - ax * (0.62 if deux else 0.80)
	var haut := Vector3.UP if absf(ax.y) < 0.92 else regard; var bx := (haut - ax * haut.dot(ax)).normalized()
	if etat == "forme" and fourreau != Vector3.ZERO: ax = fourreau; o = mg - ax * 0.36; bx = (haut - ax * haut.dot(ax)).normalized()
	var but := dos_.global_transform.affine_inverse() * Transform3D(Basis(bx, ax, bx.cross(ax)), o)
	prise = minf(1.0, prise + dt * 8.0); hampe.transform = but if etat in ["frappe", "taille"] and coup_t > 0.07 or etat in ["forme", "lien"] else hampe.transform.interpolate_with(but, 1.0 - exp(-lerpf(9.0, 26.0, prise) * dt))
var chapeau: Node3D                                                      # le sommet du chapeau : un papillon s'y pose quand on ne bouge plus
func charger(mo: Monde) -> Node3D:                                       # le feu se rassemble dans la main droite, puis se comprime d'un coup avant le lancer
	var h := _attache("hand_r"); var q := QuadMesh.new(); q.size = Vector2(1.8, 1.8); var ma: ShaderMaterial = mo.shader("boule", {"charge": 0.0, "serre": 0.0}); var n := _piece(h, q, ma, Transform3D(Basis(), Vector3(0, 0.09, 0))); n.cast_shadow = 0; n.extra_cull_margin = 1.0; n.name = "Boule"
	var l := OmniLight3D.new(); l.light_color = Color("ff9a48"); l.omni_range = 6.0; l.light_energy = 0.05; n.add_child(l); var t := h.create_tween()
	t.tween_method(func(x: float) -> void: ma.set_shader_parameter("charge", x); l.light_energy = 0.05 + 1.9 * x * (0.88 + 0.12 * sin(x * 40.0)), 0.0, 1.0, 0.56).set_delay(0.06).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_method(func(x: float) -> void: ma.set_shader_parameter("serre", x); l.light_energy = 1.9 + 2.2 * x, 0.0, 1.0, 0.13).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN); return h

func jouer(n: String, v := 1.0, f := 0.18) -> void:                    # f : temps donné au corps pour passer de sa pose à la nouvelle (voir _animer)
	if anim != n: anim = n; ap.play(n, 0.0); ap.seek(0.0, false); _fondu = f
	ap.speed_scale = v
## Fondu inertiel : un seul geste est lu à la fois. Au changement, on note l'écart et l'élan de chaque os par rapport à la pose affichée,
## puis un ressort amorti efface cet écart. Le corps garde son mouvement au lieu de sauter d'une pose à l'autre.
var _fondu := -1.0; var _actif := false; var _demi := 0.05; var _vus: Array[Quaternion] = []; var _vus2: Array[Quaternion] = []; var _ecart := PackedVector3Array(); var _elan_os := PackedVector3Array(); var _bv := Vector3.ZERO; var _bv2 := Vector3.ZERO; var _be := Vector3.ZERO; var _bev := Vector3.ZERO; var _dt_vu := 0.0166
static func _log(q: Quaternion) -> Vector3:                              # rotation -> vecteur, toujours par le plus court
	var v := Vector3(q.x, q.y, q.z) * (1.0 if q.w >= 0.0 else -1.0); var l := v.length(); return v * (2.0 * atan2(l, absf(q.w)) / l) if l > 1e-6 else v * 2.0
static func ressort(x: float, v: float, but: float, h: float, dt: float) -> Vector2:      # ressort amorti exact, h : temps pour faire l'essentiel du chemin
	var y := 1.3863 / h; var e := x - but; var j1 := v + e * y; var k := exp(-y * dt); return Vector2(but + k * (e + j1 * dt), k * (v - j1 * y * dt))
func _animer(dt: float) -> void:
	var nb := sq.get_bone_count(); var he := sq.find_bone("pelvis"); var d := maxf(dt, 0.001)
	if _vus.size() != nb: _vus.resize(nb); _vus2.resize(nb); _ecart.resize(nb); _elan_os.resize(nb); _fondu = -1.0; ap.advance(0.0); for i in nb: _vus[i] = sq.get_bone_pose_rotation(i); _vus2[i] = _vus[i]
	var aile := 1.0 if etat == "plane" and anim != "fuse" else 0.0; if aile != _pb: _pb = aile; _fondu = maxf(_fondu, 0.36 if aile > 0.5 else 0.30)      # l'aile s'ouvre ou se ferme : une pose comme une autre, le ressort fait le passage
	if _fondu >= 0.0:
		_demi = clampf(_fondu * 0.30, 0.010, 0.13); _fondu = -1.0; _actif = true; ap.advance(0.0); _bras(); var a: Array[Quaternion] = []; a.resize(nb); for i in nb: a[i] = sq.get_bone_pose_rotation(i)
		var ab := sq.get_bone_pose_position(he); ap.advance(dt); _bras()
		for i in nb:
			var x := _log(_vus[i] * a[i].inverse()); var v := _log(_vus[i] * _vus2[i].inverse()) / _dt_vu - _log(sq.get_bone_pose_rotation(i) * a[i].inverse()) / d
			if v.dot(x) > 0.0: v *= 0.5                                       # un élan qui éloigne encore de la nouvelle pose est retenu
			_ecart[i] = x; _elan_os[i] = v.limit_length(16.0)
		_be = _bv - ab; _bev = ((_bv - _bv2) / _dt_vu - (sq.get_bone_pose_position(he) - ab) / d).limit_length(4.0)
	else: ap.advance(dt); _bras()
	if _actif:
		var y := 1.3863 / _demi; var k := exp(-y * d); var reste := 0.0
		for i in nb:
			var x := _ecart[i]; var v := _elan_os[i]; var j1 := v + x * y; x = k * (x + j1 * d); _ecart[i] = x; _elan_os[i] = k * (v - j1 * y * d); var l := x.length(); reste = maxf(reste, l)
			if l > 0.0005: sq.set_bone_pose_rotation(i, (Quaternion(x / l, l) * sq.get_bone_pose_rotation(i)).normalized())
		var j2 := _bev + _be * y; _be = k * (_be + j2 * d); _bev = k * (_bev - j2 * y * d); sq.set_bone_pose_position(he, sq.get_bone_pose_position(he) + _be); _actif = reste > 0.004 or _be.length() > 0.001
	var t := _vus2; _vus2 = _vus; _vus = t; for i in nb: _vus[i] = sq.get_bone_pose_rotation(i)
	_bv2 = _bv; _bv = sq.get_bone_pose_position(he); _dt_vu = d
## Les foulées gardent la même phase d'une allure à l'autre : un pied droit posé reste un pied droit posé.
const FOULEES := ["marche", "course", "sprint"]; const REPRISES := {"depart": 0.5, "volte": 0.5, "volte_g": 0.0, "emerge": 0.5, "roulade": 0.5}
var phase := 0.0; var pose_t := 0.0; var volte := 0.0; var volte_d := 1.0; var volte_s := 1.0; var volte_y := 0.0; var volte_v := Vector3.ZERO; var cap := 0.0; var cap_v := 0.0; var couche_v := 0.0; var epaule := 0.32; var haut_c := 1.55; var flex := 0.0; var flex_v := 0.0
func _phase() -> float: return fposmod(ap.current_animation_position / ap.current_animation_length, 1.0) if anim in FOULEES and ap.is_playing() else phase
func _foulee(n: String, v: float) -> void:
	if anim == n: jouer(n, v); phase = _phase(); return
	var p: float = _phase() if anim in FOULEES else (REPRISES[anim] if REPRISES.has(anim) else phase); jouer(n, v, 0.22 if anim not in ["saut", "bond", "bond_g", "chute", "tombee"] else 0.26); ap.seek(p * ap.current_animation_length, false); phase = p
func _droit() -> bool: return cos(TAU * (_phase() - 0.87)) > 0.0            # le pied droit est-il devant ?
func _allure(dt: float, veut: Vector3, allait: Vector3) -> void:         # marcher, courir, partir, s'arrêter, faire demi-tour
	var v := Vector2(get_real_velocity().x, get_real_velocity().z).length(); var pousse_ := veut.length() > 0.1; var calme := ennemis.is_empty() and melee < 0.3; pose_t = maxf(0.0, pose_t - dt)
	if pousse_ and anim in ["freine", "freine_g", "glissade", "reception"]: pose_t = 0.0
	if not pousse_ and anim in ["depart", "volte", "volte_g", "emerge"]: pose_t = 0.0
	if pose_t > 0.0 or volte > 0.0: return
	if calme and not pousse_ and allait.length() > 3.2 and (anim in FOULEES or REPRISES.has(anim)):
		if allait.length() > 7.2: jouer("glissade", 1.0, 0.20); pose_t = 0.70
		else: jouer("freine" if _droit() else "freine_g", 1.0, 0.18); pose_t = 0.44
	elif calme and veut.length() > 0.7 and v > 0.35 and allait.length() < 3.0 and anim not in FOULEES and not REPRISES.has(anim): jouer("depart", 1.0 if not Input.is_action_pressed("sprint") else 1.12, 0.16); pose_t = 0.24
	elif v < 0.35:
		phase = 0.5
		if arme > 0.0: jouer("garde", 1.0, 0.24)
		else: _attendre(dt)
	elif v < (2.6 if anim != "course" else 2.1): _foulee("marche", clampf(v / 1.55, 0.6, 1.6))
	elif v < (7.0 if anim != "sprint" else 6.4): _foulee("course", clampf(v / 5.0, 0.7, 1.35))
	else: _foulee("sprint", clampf(v / 8.6, 0.80, 1.32))
	pas_t -= dt * v
	if pas_t < 0.0 and v > 0.6: pas_t = lerpf(0.95, 2.35, clampf(v / SPRINT, 0, 1)); bruit.emit("pas", clampf(v / SPRINT, 0.3, 1.0))
func _volter(dt: float, veut: Vector3, allait: Vector3) -> bool:         # demi-tour : le pied de devant bloque, le corps pivote bas, puis relance. La vitesse, elle, ne change pas.
	if volte <= 0.0:
		if etat != "sol" or geste > 0.0 or not ennemis.is_empty() or veut.length() < 0.5 or allait.length() < 3.6 or allait.normalized().dot(veut.normalized()) > -0.6: return false
		var d := _droit(); volte_s = 1.0 if d else -1.0; var al := clampf(5.4 / allait.length(), 0.62, 1.1); volte_d = 0.46 / al; volte = volte_d; volte_y = atan2(regard.x, regard.z); volte_v = allait.normalized(); jouer("volte" if d else "volte_g", al, 0.18)
	volte -= dt; if etat != "sol" or veut.length() < 0.1 or veut.dot(volte_v) > 0.2: volte = 0.0; return false
	var u := 1.0 - volte / volte_d; var tour := fposmod(volte_s * (atan2(veut.x, veut.z) - volte_y), TAU)
	var a := volte_y + volte_s * minf(tour, 4.4) * smoothstep(0.08, 0.56, u); regard = Vector3(sin(a), 0, cos(a)); return true

func _unhandled_input(e: InputEvent) -> void:
	if not actif: return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and vise: bascule += e.relative.x / 170.0
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: lacet -= e.relative.x * sensi; tangage = clampf(tangage - e.relative.y * sensi * sens_y, -1.25, 0.9); souris_t = 0.0
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP: dist = maxf(2.6, dist - 0.4)
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN: dist = minf(8.0, dist + 0.4)

func _physics_process(dt: float) -> void:
	var e := Input.get_vector("gauche", "droite", "avance", "recule") if actif else Vector2.ZERO; var lc := lacet - (biais if vise and geant_but > 0.05 else 0.0); var av := Vector3(-sin(lc), 0, -cos(lc)); var dr := Vector3(cos(lc), 0, -sin(lc)); var veut := (dr * e.x - av * e.y); if veut.length() > 1.0: veut = veut.normalized()
	tampon = 0.13 if actif and Input.is_action_just_pressed("saute") else tampon - dt; coyote = 0.12 if is_on_floor() else coyote - dt; geste = maxf(0.0, geste - dt)
	var plat := Vector3(velocity.x, 0, velocity.z); var prof := Monde.MER - global_position.y; var dans_eau := prof > 1.15 and monde.sous(global_position) < Monde.MER - 1.1
	if etat == "grimpe": _grimper(dt); return
	suite_t = maxf(0.0, suite_t - dt); _souffler(dt); tampon_f = 0.22 if actif and Input.is_action_just_pressed("frappe") and peut() else tampon_f - dt; intouchable = maxf(0.0, intouchable - dt); arme = maxf(0.0, arme - dt); if not ennemis.is_empty() and arme > 0.0: arme = maxf(arme, 1.0)
	if tampon_f > 0.0 and actif:
		if etat == "sol" and geste <= 0.0 or etat == "roule" and roul < 0.16: _attaquer(veut)
		elif etat in ["air", "plane"] and global_position.y - monde.sous(global_position) > 2.6: etat = "pique"; tampon_f = 0.0; arme = 3.0; coup_t = 0.0; velocity = regard * 4.0 + Vector3.UP * 3.0; anim = ""; jouer("pique", 1.0, 0.06); bruit.emit("fouet", 0.8)
		elif etat == "air" and (global_position.y - monde.sous(global_position) > 0.45 or velocity.y > 1.0): _tailler()
	if dans_eau and etat != "nage" and velocity.y < 1.0: etat = "nage"; bruit.emit("plouf", clampf(-velocity.y / 14.0, 0.25, 1.0)); velocity.y *= 0.25
	if veut.length() > 0.1 or etat != "sol":
		attente = ""; immobile = 0.0
	elan_t = maxf(0.0, elan_t - dt); if veut.length() > 0.1 or etat != "sol" or souris_t < 0.1: repos = minf(repos, 0.0)
	if is_on_floor() or etat == "nage": elans = elans_max
	if actif and etat in ["air", "plane"] and elans > 0 and elan_t <= 0.0 and Input.is_action_just_pressed("roule"):
		elans -= 1; elan_t = 0.45; coup = 1.0; var dv := veut.normalized() if veut.length() > 0.1 else regard; regard = dv; velocity = dv * 19.0 + Vector3.UP * 8.5; vit = minf(31.0, maxf(vit, 12.0) + 9.0); angle = maxf(angle, 0.38); plat = Vector3(velocity.x, 0, velocity.z); bruit.emit("elan", 1.0); anim = ""; jouer("elan", 1.0, 0.09); air = -0.25; secousse = maxf(secousse, 0.35)
	match etat:
		"nage":
			plat = plat.lerp(veut * (4.6 if Input.is_action_pressed("sprint") else 3.3) * (0.82 + 0.75 * pousse), 1.0 - exp(-3.5 * dt)); velocity = Vector3(plat.x, lerpf(velocity.y, (prof - (1.33 if plat.length() < 0.8 else 0.98)) * 5.0, 1.0 - exp(-7.0 * dt)), plat.z); _tourner(veut, 5.0, dt)
			if tampon > 0.0: velocity.y = SAUT * 0.82; etat = "air"; air = 0.0; tampon = 0.0; bruit.emit("plouf", 0.3); anim = ""; jouer("jaillit", 1.0, 0.16)
			elif not dans_eau and is_on_floor():
				etat = "sol"; if plat.length() > 0.5: jouer("emerge", 1.0, 0.30); pose_t = 0.50
			else:
				var nv := plat.length(); var va := nv > (0.8 if anim != "nage" else 0.5); jouer("nage" if va else "flotte", clampf(nv / 2.7, 0.7, 1.6) if va else 1.0, 0.38)
				if anim == "nage": var ph := fposmod(ap.current_animation_position, 1.42) / 1.42; pousse = lerpf(pousse, 1.0 if ph > 0.52 and ph < 0.78 else 0.0, 1.0 - exp(-9.0 * dt))      # le coup de jambes fait avancer, puis on glisse
			if etat == "nage" and veut.length() > 0.3: _essai_grimpe(veut)
		"roule":
			roul -= dt; var v := 9.4 * clampf(roul / 0.35, 0.55, 1.0); plat = regard * v; velocity.x = plat.x; velocity.z = plat.z; velocity.y -= GRAV * dt
			if roul <= 0.0: etat = "sol" if is_on_floor() else "air"
			if tampon > 0.0 and coyote > 0.0: _sauter()
		"serre": _serrer(dt, veut)
		"ravive":                                                         # il lève sa lanterne et souffle dessus : à découvert le temps de le faire
			ravive_t += dt; plat = plat.move_toward(veut * 1.5, 30.0 * dt); velocity = Vector3(plat.x, velocity.y - GRAV * dt, plat.z); _tourner(veut, 4.0, dt)
			if not is_on_floor(): etat = "air"
			elif actif and ravive_t > 0.62 and esquive_():
				etat = "roule"; roul = 0.55; anim = ""; if veut.length() > 0.1: regard = veut.normalized()
				jouer("roulade", 1.2, 0.05); bruit.emit("roule", 0.6)
			elif ravive_t > 1.05: etat = "sol"
		"forme": velocity = f_vit; vmax = 0.0
		"lien":                                                           # n'importe quel geste neuf l'abrège
			lien_t += dt; velocity = Vector3(0, velocity.y - GRAV * dt, 0); plat = Vector3.ZERO; vmax = 0.0
			if actif and lien_t > 0.10 and esquive_(): etat = "roule"; roul = 0.55; anim = ""; jouer("roulade", 1.2, 0.05); bruit.emit("roule", 0.6)
			elif actif and lien_t > 0.16 and Input.is_action_just_pressed("frappe"): etat = "sol"; tampon_f = 0.0; _frapper(1, veut)
			elif actif and tampon > 0.0 and coyote > 0.0: _sauter()
			elif lien_t > 0.66 and veut.length() > 0.1 or lien_t > 1.0: etat = "sol"
		"frappe":                                                         # préparer, frapper en une image, tenir la pose ; l'appui est retenu, l'esquive reste possible au retour
			var c: Array = COUPS[coup_n]; coup_t += dt * art_v; var imp: float = c[1]; var deb := maxf(0.0, imp - (0.20 if coup_n in [3, 27] else 0.10)); velocity.y -= GRAV * dt
			var allant := art_v * bond / maxf(0.05, imp - deb) if coup_t >= deb and coup_t < imp + 0.01 and coup_n not in [4, 5, 6, 28] else 0.0; plat = regard * allant if allant > 0.0 else plat.move_toward(Vector3.ZERO, (500.0 if touche_ else 60.0) * dt); velocity.x = plat.x; velocity.z = plat.z      # devant quelqu'un, l'élan s'arrête net : on ne le traverse pas
			if not coup_fait and coup_t >= imp: coup_fait = true; frappe_.emit(coup_n)
			if not second and (coup_n == 6 and coup_t >= 0.345 or art == 2 and coup_t >= imp + 0.10): second = true; frappe_.emit(7)
			vrille = smoothstep(0.07, 0.35, coup_t) * TAU * (coup_n - 4) if coup_n in [5, 6] and coup_t < 0.35 else (smoothstep(0.10, 0.29, coup_t) * TAU if coup_n == 27 and coup_t < 0.29 else 0.0)
			if actif and (coup_t < imp - 0.05 or coup_t > imp + 0.08) and is_on_floor() and esquive_():
				suite_t = 0.95; etat = "roule"; roul = 0.55; anim = ""; if veut.length() > 0.1: regard = veut.normalized()
				jouer("roulade", 1.2, 0.05); bruit.emit("roule", 0.6)
			elif coup_t > float(c[2]):
				if tampon_f > 0.0: _frapper(_suivant() if coup_n not in [4, 5, 6] else SUITES[arme_k][0], veut)
				elif actif and coup_n not in [5, 6] and Input.is_action_pressed("frappe"): etat = "serre"; serre_t = 0.0; serre_n = 0; boule_f = 1.0; anim = ""; bruit.emit("serre", 0.6)
				elif tampon > 0.0 and coyote > 0.0: _sauter()
				elif veut.length() > 0.1 or coup_t > float(c[3]): etat = "sol"
			if etat == "frappe" and not is_on_floor() and coup_t > imp + 0.15 and coup_n not in [4, 28]: etat = "air"
		"taille": _en_taille(dt); plat = Vector3(velocity.x, 0, velocity.z)
		"pique":
			coup_t += dt; plat = regard * 7.0; velocity = Vector3(plat.x, 3.0 if coup_t < 0.12 else -30.0, plat.z)
			if is_on_floor() and coup_t > 0.1: coup_n = 4; art = 0; art_v = 1.0; depenser(4); etat = "frappe"; coup_t = 0.0; coup_fait = false; velocity = Vector3.ZERO; vmax = 0.0; anim = ""; jouer("plante", 1.0, 0.0); secousse = maxf(secousse, 0.75); ecrase_v = -2.6; elans = elans_max
			elif dans_eau or coup_t > 5.0: etat = "air"
		"touche":
			coup_t += dt; plat = plat.move_toward(Vector3.ZERO, 26.0 * dt); velocity.x = plat.x; velocity.z = plat.z; velocity.y -= GRAV * dt
			if coup_t > 0.34: etat = "sol" if is_on_floor() else "air"
		"plane":
			# vol : on va où l'on regarde. Piquer donne vite de la vitesse, remonter la rend plus lentement en hauteur.
			if absf(e.x) > 0.05: lacet -= e.x * 1.5 * dt; souris_t = 0.0
			var bx := maxf(absf(global_position.x), absf(global_position.z)); var hors := Vector3(global_position.x if absf(global_position.x) > absf(global_position.z) else 0.0, 0, global_position.z if absf(global_position.z) >= absf(global_position.x) else 0.0).normalized()
			if bx > 128.0 and av.dot(hors) > -0.35:                          # au bord du monde, le vent de la mer de nuages fait tourner l'aile vers la vallée
				var cote := signf(av.cross(-hors).y); lacet += (cote if cote != 0.0 else 1.0) * 1.9 * smoothstep(128.0, 146.0, bx) * dt; av = Vector3(-sin(lacet), 0, -cos(lacet)); vit = maxf(vit, 12.0)
			var but := av; var avant := atan2(regard.x, regard.z)
			if tourne <= 0.0: _tourner(but, 3.2, dt)
			var vire := wrapf(atan2(regard.x, regard.z) - avant, -PI, PI) / dt
			penche = lerpf(penche, clampf(-vire * 0.55 - e.x * 0.25, -0.95, 0.95), 1.0 - exp(-5.0 * dt))
			var veut_a := clampf((tangage + 0.02) * 1.15 + e.y * 0.42, -1.05, 0.62); veut_a = minf(veut_a, lerpf(-0.30, 0.62, smoothstep(6.0, 11.0, vit)))     # trop lent : le nez retombe
			angle = lerpf(angle, veut_a, 1.0 - exp(-3.6 * dt)); var s := sin(angle); vit += (-s * (25.0 if s < 0.0 else 12.5) - 0.0135 * (1.0 - 0.055 * etoiles) * vit * vit) * dt; vit = clampf(vit, 4.0, 31.0)
			# effet de sol : au ras de l'eau ou de l'herbe, l'aile porte mieux, et le relief se suit tout seul tant qu'on ne pique pas
			var sol_h := maxf(monde.sous(global_position), Monde.MER); var dev := global_position + velocity * 0.32; var sol_d := maxf(maxf(monde.sous(dev), Monde.MER), sol_h); var garde := global_position.y - sol_h
			rase = lerpf(rase, smoothstep(3.6, 1.5, garde) * smoothstep(10.0, 15.0, vit), 1.0 - exp(-7.0 * dt))
			if rase > 0.05: vit += rase * 2.3 * dt; if tangage > -0.62: angle = maxf(angle, lerpf(-1.0, clampf((sol_d + 1.15 - global_position.y) * 0.45, -0.25, 0.5), smoothstep(0.05, 0.6, rase)))
			var asc := _courant(); porte = lerpf(porte, asc, 1.0 - exp(-(3.0 if asc > porte else 1.1) * dt))
			var bercer := porte > 2.0 and e.y > -0.1 and tangage > -0.55                       # dans l'air chaud, sans avancer, on monte en tournant
			if bercer: vit = lerpf(vit, 5.0, 1.0 - exp(-2.6 * dt)); angle = lerpf(angle, 0.12, 1.0 - exp(-4.0 * dt)); tourne += dt * 1.3; regard = regard.slerp(Vector3(sin(lacet + PI + tourne), 0, cos(lacet + PI + tourne)), 1.0 - exp(-3.0 * dt)).normalized(); penche = lerpf(penche, -0.45, 1.0 - exp(-3.0 * dt))
			else: tourne = 0.0
			velocity = regard * cos(angle) * vit + Vector3.UP * (s * vit + porte) + (centre * 1.1 if bercer else Vector3.ZERO); if elan_t <= 0.24: jouer("voile", 1.0, 0.30)
			elif anim == "elan": jouer("fuse", 1.0, 0.10)
			if not Input.is_action_pressed("saute") or not actif: etat = "air"
			if is_on_floor(): _atterrir()
			elif is_on_wall():
				etat = "air"
				if veut.length() > 0.1: _essai_grimpe(veut)
		_:
			var sol := is_on_floor(); if anim == "retombee" and geste > 0.42: veut = Vector3.ZERO
			elif anim == "retombee" and veut.length() > 0.1: geste = 0.0
			var vc := (SPRINT * (1.0 + 0.36 * fleuri) if Input.is_action_pressed("sprint") else COURSE * (1.0 + 0.15 * fleuri)) * veut.length(); var acc := (34.0 if veut.length() > 0.1 else 26.0) if sol else (11.0 if elan_t <= 0.0 else 2.0); var allait := plat; plat = plat.move_toward(veut * vc, acc * dt); velocity.x = plat.x; velocity.z = plat.z
			if sol:
				if etat == "air": _atterrir()
				air = 0.0; velocity.y = minf(velocity.y, 0.0); vmax = 0.0; if not _volter(dt, veut, allait): _tourner(veut, 14.0, dt)
				if global_position.y > Monde.MER: dernier_sur = global_position
				if tampon > 0.0: _sauter()
				elif actif and etat == "sol" and geste <= 0.0 and melee < 0.3 and veut.length() > 0.5 and _pousse_mur(veut, dt): return
				elif actif and esquive_():
					etat = "roule"; roul = 0.62
					if veut.length() > 0.1: regard = veut.normalized()
				if etat == "roule": anim = ""; jouer("roulade", 1.08, 0.14); bruit.emit("roule", 0.6)
				elif etat == "sol" and (geste <= 0.0 or anim == "reception" and veut.length() > 0.1): _allure(dt, veut, allait)
			else:
				if etat == "sol": etat = "air"
				air += dt; vmax = minf(vmax, velocity.y); velocity.y -= GRAV * (1.3 if velocity.y < 0.0 else (1.0 if Input.is_action_pressed("saute") else 1.9)) * dt; velocity.y = maxf(velocity.y, -30.0); _tourner(veut, 5.0, dt)
				if air > 1.2 and get_real_velocity().length() < 0.3: coyote = 0.12; elans = maxi(elans, 1)      # calé entre deux pentes : il peut toujours repartir d'un saut
				if tampon > 0.0 and coyote > 0.0: _sauter()
				elif actif and Input.is_action_pressed("saute") and air > 0.22 and velocity.y < 1.5 and global_position.y - monde.sous(global_position) > 1.6: etat = "plane"; bruit.emit("cape", 0.8); vit = clampf(Vector2(velocity.x, velocity.z).length() + maxf(0.0, -velocity.y) * 0.45, 7.5, 24.0); angle = clampf(atan2(velocity.y, maxf(4.0, Vector2(velocity.x, velocity.z).length())), -0.7, 0.2); porte = 0.0
				elif velocity.y < -7.5 and air > 0.35 and global_position.y - monde.sous(global_position) > 3.2: jouer("tombee", 1.0, 0.34)
				elif velocity.y < 1.0 and air > 0.12 and anim != "tombee": jouer("chute", 1.0, 0.30)
				if veut.length() > 0.3 and velocity.y < 5.5: _essai_grimpe(veut)
	if etat != "plane": rase = lerpf(rase, 0.0, 1.0 - exp(-6.0 * dt)); penche = lerpf(penche, 0.0, 1.0 - exp(-8.0 * dt))
	if etat in ["sol", "roule"] and is_on_floor(): _marche(dt)
	move_and_slide()
	if global_position.y < -20.0: global_position = dernier_sur + Vector3.UP; velocity = Vector3.ZERO; reset_physics_interpolation()
	_orienter(dt)
func _orienter(dt: float) -> void:                                       # cap, bascule et tassement du corps : tout passe par des ressorts, rien ne claque
	var r := ressort(couche, couche_v, clampf(1.22 - angle * 0.9, 0.6, 2.1) if etat == "plane" else 0.0, 0.11 if etat == "plane" else 0.085, dt); couche = r.x; couche_v = r.y
	var acc3 := (velocity - v_prec) / dt; v_prec = velocity; var drt := Vector3(-regard.z, 0, regard.x)
	var ap2 := Vector2(clampf(acc3.dot(regard) * 0.0075, -0.2, 0.2), clampf(-acc3.dot(drt) * 0.011, -0.26, 0.26)) if etat == "sol" and volte <= 0.0 else Vector2.ZERO; appui = appui.lerp(ap2, 1.0 - exp(-7.0 * dt))
	ecrase_v += (-ecrase * 320.0 - ecrase_v * 20.0) * dt; ecrase += ecrase_v * dt; r = ressort(flex, flex_v, 0.0, 0.075, dt); flex = r.x; flex_v = r.y
	if etat not in ["frappe", "forme"]: vrille = 0.0
	var but := atan2(regard.x, regard.z)
	if etat == "forme": cap = but; cap_v = 0.0
	else: r = ressort(cap, cap_v, cap + wrapf(but - cap, -PI, PI), 0.022 if etat in ["taille", "frappe", "touche", "pique", "lien"] else 0.050, dt); cap = wrapf(r.x, -PI, PI); cap_v = r.y
	if etat != "sol": volte = 0.0
	var bp := Basis(Vector3.UP, cap + vrille) * Basis(Vector3.FORWARD, -penche + appui.y) * Basis(Vector3.RIGHT, couche + appui.x); pivot.position = Vector3(0, 1.1, 0) * smoothstep(0.0, 0.3, couche) - bp * Vector3(0, 1.1, 0) * smoothstep(0.0, 0.3, couche); pivot.basis = bp * Basis.from_scale(Vector3(1.0 - ecrase * 0.5, 1.0 + ecrase, 1.0 - ecrase * 0.5)); _voir()

func _marche(dt: float) -> void:                                       # monte les petites marches sans s'arrêter
	var d := Vector3(velocity.x, 0, velocity.z); if d.length() < 0.5: return
	var pas := d * dt; var devant := d.normalized() * 0.16; if not test_move(global_transform, pas): return
	var haut := global_transform.translated(Vector3.UP * 0.45); if test_move(global_transform, Vector3.UP * 0.45) or test_move(haut, devant): return
	var c := KinematicCollision3D.new(); if not test_move(haut.translated(devant), Vector3.DOWN * 0.5, c): return
	var gain := 0.45 + c.get_travel().y; if gain > 0.02 and c.get_normal().y > 0.7: global_position.y += gain + 0.01

func _courant() -> float:
	var m := 0.0; centre = Vector3.ZERO
	for c in courants:
		var p: Vector4 = c; var d := Vector2(global_position.x - p.x, global_position.z - p.z).length()
		if d < 6.5 and global_position.y > p.y - 1.0 and global_position.y < p.y + p.w:
			m = maxf(m, 11.0 * (1.0 - smoothstep(4.5, 6.5, d)) * smoothstep(p.w, p.w - 8.0, global_position.y - p.y)); centre = Vector3(p.x - global_position.x, 0, p.z - global_position.z)
	return m
func _tourner(v: Vector3, k: float, dt: float) -> void:
	if v.length() > 0.08: var a := lerp_angle(atan2(regard.x, regard.z), atan2(v.x, v.z), 1.0 - exp(-k * dt)); regard = Vector3(sin(a), 0, cos(a))
func _sauter() -> void:
	velocity.y = SAUT; ecrase_v = 1.4; tampon = 0.0; coyote = 0.0; air = 0.0; etat = "air"; bruit.emit("saut", 0.6); var gauche := cos(TAU * (_phase() - 0.65)) > 0.0; anim = ""      # en courant, c'est le pied posé qui pousse
	if Vector2(velocity.x, velocity.z).length() > 3.0: jouer("bond" if gauche else "bond_g", 1.0, 0.16); phase = 0.0 if gauche else 0.5
	else: jouer("saut", 1.0, 0.13)
func _atterrir() -> void:
	etat = "sol"; var f := clampf(-vmax / 20.0, 0.0, 1.0); bruit.emit("sol", 0.3 + f * 0.7); secousse = maxf(secousse, f * 0.5); vmax = 0.0; ecrase_v = -0.8 - f * 2.6
	if f > 0.45 and Vector2(velocity.x, velocity.z).length() > 3.0: etat = "roule"; roul = 0.55; anim = ""; jouer("roulade", 1.22, 0.14)
	elif f > 0.5: anim = ""; jouer("retombee", 1.0, 0.11); geste = 0.72; bruit.emit("cape", 0.5)
	elif f > 0.3 and Vector2(velocity.x, velocity.z).length() < 3.0: anim = ""; jouer("reception", 1.0, 0.13); geste = 0.28
	else: flex_v = -3.0 - 9.0 * f
func _rayon(a: Vector3, b: Vector3, masque := 3) -> Dictionary: var q := PhysicsRayQueryParameters3D.create(a, b, masque); q.exclude = [get_rid()]; return get_world_3d().direct_space_state.intersect_ray(q)
func _pousse_mur(veut: Vector3, dt: float) -> bool:                                     # en poussant contre un rebord, on l'enjambe tout de suite ; un mur plus haut demande d'insister un peu
	if not is_on_wall() or get_wall_normal().dot(veut.normalized()) > -0.55: pousse_mur = 0.0; return false
	for l in Monde.LIEUX: if Vector2(l[0] - global_position.x, l[1] - global_position.z).length() < 2.6: return false      # jamais sur le foyer que l'on vient allumer
	pousse_mur += dt; if pousse_mur < 0.20 and _rayon(global_position + Vector3.UP * 1.35, global_position + Vector3.UP * 1.35 - get_wall_normal() * 0.85): return false
	_essai_grimpe(veut); return etat == "grimpe"
func _essai_grimpe(v: Vector3) -> void:
	var d := v.normalized(); var p := global_position; var mur := {}
	for h in [0.5, 1.0, 1.5]:
		mur = _rayon(p + Vector3.UP * h, p + Vector3.UP * h + d * 0.75)
		if mur: break
	if not mur or absf(mur.normal.y) > 0.55: return
	var n := Vector3(mur.normal.x, 0, mur.normal.z).normalized(); if n.dot(d) > -0.5: return
	var s := _rayon(mur.position - n * 0.38 + Vector3.UP * (p.y + 2.55 - mur.position.y), mur.position - n * 0.38 + Vector3.UP * (p.y + 0.55 - mur.position.y)); if not s or s.normal.y < 0.7: return
	var haut: Vector3 = s.position; if _rayon(haut + Vector3.UP * 0.1, haut + Vector3.UP * 1.7): return
	etat = "grimpe"; grimpe = 0.0; g0 = p; regard = -n; g1 = Vector3(mur.position.x + n.x * 0.33, haut.y - 1.0, mur.position.z + n.z * 0.33); g2 = haut + Vector3.UP * 0.03; var hh := haut.y - p.y; g_vit = v.length() * (SPRINT if Input.is_action_pressed("sprint") else COURSE); velocity = Vector3.ZERO; anim = ""; pousse_mur = 0.0
	if hh < 1.3: g_dur = lerpf(0.30, 0.42, clampf((hh - 0.55) / 0.75, 0.0, 1.0)); jouer("enjambe", 0.36 / g_dur, 0.13); bruit.emit("grimpe", 0.4)
	else: g_dur = lerpf(0.52, 0.66, clampf((hh - 1.3) / 1.2, 0.0, 1.0)); jouer("grimpe", 0.62 / g_dur, 0.15); bruit.emit("grimpe", 0.6)
func _grimper(dt: float) -> void:
	grimpe += dt / g_dur; var t := clampf(grimpe, 0, 1)
	var trajet := Vector2(g2.x - g0.x, g2.z - g0.z).length()
	if anim == "enjambe":
		var k := _suite(t, minf(g_vit * g_dur, trajet * 1.5) / maxf(trajet, 0.1), minf(maxf(2.0, minf(g_vit, SPRINT)) * g_dur, trajet * 2.2) / maxf(trajet, 0.1)); global_position = Vector3(lerpf(g0.x, g2.x, k), lerpf(g0.y, g2.y, smoothstep(0.0, 0.62, t)) + 0.10 * sin(t * PI), lerpf(g0.z, g2.z, k))
	elif t < 0.25: global_position = g0.lerp(g1, _suite(t * 4.0, 1.6, 0.0))
	else: var k := _suite(clampf((t - 0.45) / 0.55, 0.0, 1.0), 0.0, 2.6 * g_dur * 0.55 / maxf(0.2, Vector2(g2.x - g1.x, g2.z - g1.z).length())); global_position = Vector3(lerpf(g1.x, g2.x, k), lerpf(g1.y, g2.y, smoothstep(0.22, 0.75, t)), lerpf(g1.z, g2.z, k))
	_orienter(dt)
	if grimpe >= 1.0: etat = "sol"; coyote = 0.12; phase = 0.0; var ga := maxf(2.0, minf(g_vit, SPRINT) if anim == "enjambe" else 2.6); velocity = regard * ga
static func _suite(t: float, a: float, b: float) -> float: return ((a + b - 2.0) * t + 3.0 - 2.0 * a - b) * t * t + a * t      # de 0 à 1, pente a au départ et b à l'arrivée
func _voir() -> void: RenderingServer.global_shader_parameter_set("joueur", global_position)

func _process(dt: float) -> void:
	if actif:
		var r := Input.get_vector("cam_g", "cam_d", "cam_h", "cam_b", 0.14); var rl := r.length(); elan_cam = move_toward(elan_cam, 1.0 if rl > 0.94 else 0.0, dt * (1.6 if rl > 0.94 else 6.0)); r *= pow(rl, 0.7) * sensi / 0.0028      # zone morte ronde, départ doux, et le regard n'accélère que le stick à fond
		if vise: bascule += r.x * dt * 7.0; r = Vector2.ZERO
		lacet -= r.x * dt * (2.5 + 1.4 * elan_cam); tangage = clampf(tangage - r.y * dt * (1.8 + 0.5 * elan_cam) * sens_y, -1.25, 0.9)
		if r.length() > 0.1: souris_t = 0.0
	souris_t += dt; var vp := Vector3(velocity.x, 0, velocity.z); bascule = move_toward(bascule, 0.0, dt * 2.0)
	if recentre > 0.0: recentre -= dt; lacet = lerp_angle(lacet, atan2(-regard.x, -regard.z), 1.0 - exp(-12.0 * dt)); tangage = lerpf(tangage, -0.12, 1.0 - exp(-8.0 * dt))
	if vise and actif and etat != "forme":                                 # fixé : l'adversaire au centre, le héros sur le côté, et le regard monte s'il est grand
		souris_t = 0.0; var dv := vise.milieu() - global_position; var lv := maxf(1.2, Vector2(dv.x, dv.z).length()); vers_e = vers_e.lerp((dv * Vector3(1, 0, 1)).limit_length(5.0) * 0.24, 1.0 - exp(-5.0 * dt))
		if Vector2(dv.x, dv.z).length() > 0.7: lacet = lerp_angle(lacet, atan2(-dv.x, -dv.z) + atan2(epaule, lv + dist), 1.0 - exp(-9.0 * dt)) if geant_but < 2.0 else lacet + clampf(wrapf(atan2(-dv.x, -dv.z) + _biais(lv, dt) - lacet, -PI, PI) * 5.0, -2.4, 2.4) * dt * smoothstep(0.7, 2.0, Vector2(dv.x, dv.z).length())      # un géant qui passe par-dessus nous ne retourne pas l'image d'un coup
		tangage = lerpf(tangage, clampf(-0.24 + 0.42 * atan2(dv.y - 1.4, lv), -0.52, 0.08) + 0.16 * envol if geant_but < 2.0 else 0.07 + 0.02 * clampf(geant_but - 2.3, 0.0, 0.8) + 0.10 * envol, 1.0 - exp(-(6.0 + 7.0 * envol) * dt))
	if souris_t > 1.2 and vp.length() > 3.0 and actif and etat != "plane": lacet = lerp_angle(lacet, atan2(-vp.x, -vp.z), (1.0 - exp(-0.55 * dt)) * clampf(1.0 + vp.normalized().dot(-cam.global_basis.z), 0, 1))
	if not ennemis.is_empty() and arme > 0.0 and souris_t > (0.9 if geant_but < 0.05 else 0.35) and actif:      # au combat, la caméra garde doucement l'ennemi le plus proche dans l'image
		var pe := ennemis[0]; for e in ennemis: if e.distance_to(global_position) < pe.distance_to(global_position): pe = e
		var de := pe - global_position; var ec := wrapf(lacet - atan2(-de.x, -de.z), -PI, PI); vers_e = vers_e.lerp((de * Vector3(1, 0, 1)).limit_length(5.0) * 0.30, 1.0 - exp(-3.0 * dt))
		if absf(ec) < 0.34 and de.length() < 7.0 and geant_but < 0.05: lacet += (0.36 - absf(ec)) * (1.0 if ec >= 0.0 else -1.0) * (1.0 - exp(-1.6 * dt))      # jamais l'un derrière l'autre : l'adversaire reste visible à côté du héros
		var ve_ := atan2(-de.x, -de.z) + (_biais(Vector2(de.x, de.z).length(), dt) if geant_but > 0.05 else 0.0)      # face à un géant : lui au centre, le héros sur le côté
		if Vector2(de.x, de.z).length() > 1.2 and absf(wrapf(ve_ - lacet, -PI, PI)) > (0.45 if geant_but < 0.05 else 0.05): lacet = lerp_angle(lacet, ve_, 1.0 - exp(-(1.5 if geant_but < 0.05 else 4.2) * dt))
	if ennemis.is_empty(): vers_e = vers_e.lerp(Vector3.ZERO, 1.0 - exp(-2.0 * dt))
	if souris_t > 1.4 and actif and etat == "sol" and vp.length() > 3.0:           # sans la main du joueur, le regard suit la pente : on voit où l'on monte, on voit la vallée en descendant
		tangage = lerpf(tangage, clampf(-0.13 + atan2(get_real_velocity().y, vp.length()) * 0.42, -0.42, 0.16), 1.0 - exp(-0.6 * dt))
	intime = move_toward(intime, 1.0 if intime_but else 0.0, dt * (0.55 if intime_but else 0.9)); var fi := intime * intime * (3.0 - 2.0 * intime)      # face à face : la caméra se glisse de côté, à hauteur de ceux qui sont assis
	if intime_but and souris_t > 0.8 and actif: var kf := 1.0 - exp(-1.5 * fi * dt); lacet = lerp_angle(lacet, intime_a, kf); tangage = lerpf(tangage, -0.09, kf)
	songe = move_toward(songe, 1.0 if attente == "assis" and souris_t > 2.5 and not intime_but else 0.0, dt * (0.11 if attente == "assis" else 1.1)); var sg := songe * songe * (3.0 - 2.0 * songe); if songe > 0.0 and actif: lacet += 0.022 * sg * dt; tangage = lerpf(tangage, -0.16, 1.0 - exp(-0.5 * sg * dt))
	var p := get_global_transform_interpolated().origin; lisse = lisse.lerp(p, 1.0 - exp(-14.0 * dt)) if lisse.distance_to(p) < (6.0 if etat != "forme" else 40.0) else p; var sv := 20.0 if etat != "forme" else 5.0; lisse.x = lerpf(lisse.x, p.x, 1.0 - exp(-sv * dt)); lisse.z = lerpf(lisse.z, p.z, 1.0 - exp(-sv * dt))
	_animer(dt); _pieds(dt); _tete(dt); _porter(dt)
	visee = visee.lerp((vp * (0.05 if etat == "plane" else 0.10)).limit_length(1.1), 1.0 - exp(-2.2 * dt))                          # la caméra anticipe la direction
	haut_c = lerpf(haut_c, 1.55 if etat != "nage" else 1.75, 1.0 - exp(-5.0 * dt))
	var yeux := lisse + Vector3.UP * haut_c; var vl := visee.length(); if vl > 0.05: var tv := _rayon(yeux, yeux + visee / vl * (vl + 0.32), 1); if tv: visee *= maxf(0.0, tv.position.distance_to(yeux) - 0.32) / vl      # jamais le regard dans un mur
	var ec_g := 9.0; if geant > 1.2: var tg := _rayon(lisse + Vector3.UP * 1.35, lisse + Vector3.UP * 1.35 + Basis(Vector3.UP, lacet).x * 3.4, 1); if tg: ec_g = maxf(0.3, tg.position.distance_to(lisse + Vector3.UP * 1.35) - 0.45)
	var but := lisse + visee + vers_e + Vector3.UP * (haut_c - 0.35 * sg - 0.42 * serre_cam + 0.55 * geant + (0.35 if vise else 0.0) * minf(1.0, melee)); var q := Basis(Vector3.UP, lacet) * Basis(Vector3.RIGHT, tangage - 0.13 * melee); var dd := (dist * (1.0 - 0.13 * serre_cam) + 0.9 * melee * (1.0 - serre_cam) + (1.4 + vit * 0.05 if etat == "plane" else 0.0) + 2.9 * sg + 1.3 * geant + 1.5 * sensations * smoothstep(0.0, 0.7, coup) * smoothstep(1.0, 0.8, coup)) * lerpf(1.0, 0.62, clampf(tangage / 0.9, 0.0, 1.0)); var ec := 0.32 + 0.45 * melee; var tc := _rayon(but, but + q.x * 1.5, 1); if tc: ec = clampf((tc.position.distance_to(but) - 0.34) * 0.5, -0.15, ec)
	var gg := smoothstep(0.0, 1.0, clampf(geant - 1.2, 0.0, 1.0))                # face à un colosse : basse, serrée, elle le regarde d'en bas, le héros sur le côté, jamais devant lui
	if envol > 0.01: dd += 4.6 * envol * (1.0 - gg); but.y += (1.0 - gg) * minf(1.0, envol * 1.6) * dd * sin(maxf(tangage, 0.0))      # le même recul pour la caméra ordinaire, sans passer sous le sol
	if gg > 0.0: but = but.lerp(lisse + visee * 0.3 + Vector3.UP * 1.35, gg); q = Basis(Vector3.UP, lacet) * Basis(Vector3.RIGHT, tangage - 0.13 * melee * (1.0 - gg)); serre_g = lerpf(serre_g, _contact(), 1.0 - exp(-2.6 * dt)); dd = lerpf(dd, 8.6 - 2.0 * smoothstep(2.32, 2.2, geant) + 1.5 * serre_g + 3.4 * clampf(geant - 2.3, 0.0, 0.8) + 1.4 * envol, gg); but.y += gg * smoothstep(2.3, 2.5, geant) * (dd * sin(maxf(tangage, 0.0)) - 0.25); ec = lerpf(ec, minf(ecart_g, ec_g), gg)      # le regard monte, l'œil reste à hauteur d'homme
	but = but.lerp(intime_p + Vector3.UP * 0.80, fi); dd = lerpf(dd, intime_d, fi); ec = lerpf(ec, 0.0, fi)
	lien = move_toward(lien, 1.0 if etat == "lien" and lien_t < 0.52 else 0.0, dt * (18.0 if etat == "lien" and lien_t < 0.52 else 3.2)); var li := lien * lien * (3.0 - 2.0 * lien) * sensations      # le Nœud : à l'épaule, en trois images
	if etat == "lien" and lien_t <= dt * 1.5: lien_a = wrapf(atan2(-regard.x, -regard.z) - lacet, -PI, PI); lien_a += (1.12 if absf(lien_a + 1.12) < absf(lien_a - 1.12) else -1.12); lien_a = clampf(lien_a, -1.9, 1.9)      # de profil, du côté le plus proche : on voit les deux visages et les crosses entre eux
	if li > 0.0: q = Basis(Vector3.UP, lacet + lien_a * li) * Basis(Vector3.RIGHT, lerpf(tangage - 0.13 * melee, 0.03, li))
	but = but.lerp(lisse + regard * 0.73 + Vector3.UP * 1.24, li); dd = lerpf(dd, 3.0, li); ec = lerpf(ec, 0.0, li)
	epaule = lerpf(epaule, ec, 1.0 - exp(-(24.0 if ec < epaule or lien > 0.0 and etat == "lien" else 4.0) * dt)); var fin := but + q * Vector3(epaule, 0.12 + 0.15 * melee, dd)
	var libre := 1.0; var long := (fin - but).length()
	for o in [Vector3.ZERO, q.x * 0.28, -q.x * 0.28, q.y * 0.2, -q.y * 0.2]:                                                        # cinq rayons : on voit venir le mur avant de le toucher
		var t := _rayon(but, fin + o, 1); if t: libre = minf(libre, clampf((t.position.distance_to(but) - 0.25) / long, 0.16, 1.0))
	var veut_r := libre * long
	if enclos.w > 0.0 and gg > 0.0:                                        # le bord du lieu, mesuré dans l'axe de la caméra : elle avance vers le héros sans glisser de côté
		var bo := Vector2(but.x - enclos.x, but.z - enclos.z); var ax_ := Vector2(fin.x - but.x, fin.z - but.z) / long; var qa := ax_.length_squared(); var qb := bo.dot(ax_); var qc := bo.length_squared() - enclos.w * enclos.w
		if qc < 0.0 and qa > 0.0001: veut_r = minf(veut_r, maxf(2.4, (-qb + sqrt(qb * qb - qa * qc)) / qa))
	recul_t = 0.22 if veut_r < recul - 0.05 else recul_t - dt
	if veut_r < recul: recul = lerpf(recul, veut_r, 1.0 - exp(-26.0 * dt))
	elif recul_t <= 0.0: recul = lerpf(recul, veut_r, 1.0 - exp(-3.2 * dt))
	fin = but + (fin - but) / long * recul
	if enclos.w > 0.0:                                                     # chez un gardien, l'œil ne sort jamais du lieu : au bord, il se rapproche et monte un peu
		var ho := Vector2(fin.x - enclos.x, fin.z - enclos.z); var de_ := ho.length() - enclos.w
		if de_ > 0.0: ho = ho.normalized() * enclos.w; fin.x = enclos.x + ho.x; fin.z = enclos.z + ho.y; fin.y += minf(de_, 7.0) * 0.10
	fin.y = maxf(fin.y, monde.sous(fin) + 0.25); if fin.y < Monde.MER + 0.75 and monde.sous(fin) < Monde.MER: fin.y = Monde.MER + 0.75
	court = lerpf(court, clampf(long / maxf(0.5, (fin - but).length()), 1.0, 2.4), 1.0 - exp(-9.0 * dt))
	if gg * (1.0 - li) * (1.0 - fi) > 0.01:                                # quoi qu'il arrive, le héros reste dans le cadre : l'œil pivote de ce qui manque
		var oh := q.inverse() * (lisse + Vector3.UP * 0.95 - fin); var th := tan(deg_to_rad(cam.fov) * 0.5); var pv := gg * (1.0 - li) * (1.0 - fi)
		if oh.z < -0.4:
			var lx := atan(th * 1.7778 * 0.60); var an := atan2(oh.x, -oh.z); var tourne := an - clampf(an, -lx, lx)
			var ly := atan(th * 0.36); var am := atan2(oh.y, Vector2(oh.x, oh.z).length()); var leve_ := am - clampf(am, -ly, ly)
			q = Basis(Vector3.UP, -tourne * pv) * q * Basis(Vector3.RIGHT, leve_ * pv)
	secousse = maxf(rase * 0.16 * sensations, secousse - dt * 1.7); var tm := Time.get_ticks_msec() * 0.03; var se := secousse * secousse * secoue; cam.global_position = fin; cam.global_basis = q * Basis(Vector3.FORWARD, penche * 0.22 + sin(tm * 1.3) * se * 0.05); recul_v += (-recul_c * 420.0 - recul_v * 24.0) * minf(dt, 0.034); recul_c += recul_v * minf(dt, 0.034); cam.h_offset = sin(tm) * se * 0.12 + recul_c.x * secoue; cam.v_offset = cos(tm * 1.7) * se * 0.12 + recul_c.y * secoue
	fov = lerpf(fov, 64.0 + clampf((velocity.length() - 5.5) * 1.05, 0.0, 20.0) * sensations + rase * 3.0 * sensations, 1.0 - exp(-4.0 * dt)); coup = maxf(0.0, coup - dt * 2.1); geant = lerpf(geant, geant_but, 1.0 - exp(-1.6 * dt)); envol = lerpf(envol, envol_but, 1.0 - exp(-(9.0 if envol_but > envol else 2.6) * dt));      # un géant bondit : on recule et on lève les yeux d'un coup, on revient doucement
	cam.fov = lerpf(fov + 3.0 * geant, lerpf(32.0, 42.0, serre_g) + 8.0 * envol, gg) - 9.0 * li - 7.0 * serre_cam * (1.0 - gg) + 13.0 * sensations * smoothstep(0.0, 1.0, coup) * smoothstep(1.0, 0.86, coup);
	if gg > 0.0 and court > 1.01: cam.fov = maxf(cam.fov, lerpf(cam.fov, minf(64.0, rad_to_deg(2.0 * atan(tan(deg_to_rad(cam.fov) * 0.5) * court))), gg))      # à court de recul, on ouvre le champ
	if cam.current: monde.suivre(cam.global_position)      # en scène filmée, l'herbe suit la caméra de cinéma (jeu.gd)
	var rel := -Vector3(velocity.x, clampf(velocity.y, -4.0, 6.0) * 0.5, velocity.z) * 0.95; cape.vent = rel + Vector3(2.4, 0.4, 1.2) * (0.7 + 0.5 * sin(tm * 0.05)); cape.ouvert = lerpf(cape.ouvert, 0.12 if elan_t > 0.27 else (1.0 if etat == "plane" else 0.0), 1.0 - exp(-(26.0 if elan_t > 0.27 else 13.0 if elan_t > 0.0 else 8.0) * dt)); cape.chute = velocity.y; cape.avancer(dt, Vector3(sin(cap), 0, cos(cap)), pivot.global_basis); trainee.avancer(dt, cape.p[Cape.C * 3], cape.p[Cape.C * 3 + Cape.C - 1], clampf((vit - 21.0) / 9.0 + (absf(penche) - 0.30) * 1.6 * smoothstep(9.0, 15.0, vit), 0.0, 1.0) * cape.ouvert if etat == "plane" and elan_t <= 0.0 else (1.0 if elan_t > 0.0 else 0.0), cam.global_position)
## Ce qu'il fait quand on le laisse tranquille : se chauffer près d'un feu, grelotter en altitude, lever sa lanterne la nuit, puis s'asseoir.
const ATTENTES := {"horizon": 4.1, "chauffe": 5.3, "froid": 3.4, "lanterne": 4.05, "assoit": 1.45}
var foyers: Array[Vector3] = []; var songe := 0.0; var attente := ""; var attente_t := 0.0; var immobile := 0.0; var nuit := 0.0; var _tour_a := 0; var leve := 0.0; var la: Node3D; var hanche: Node3D; var poing: Node3D
func _foyer() -> Vector3:
	for f in foyers: if absf(f.y - global_position.y) < 4.0 and Vector2(f.x - global_position.x, f.z - global_position.z).length() < 6.5: return f
	return Vector3.INF
func veiller(v: Vector3) -> void: arme = 0.0; attente = "assoit"; attente_t = ATTENTES.assoit; immobile = 40.0; face_ = v; velocity = Vector3(0, velocity.y, 0); anim = ""; bruit.emit("pas", 0.4)      # il pose sa lanterne et s'assoit
var face_ := Vector3.ZERO; var intime := 0.0; var intime_but := false; var intime_p := Vector3.ZERO; var intime_a := 0.0; var intime_d := 3.5
func _attendre(dt: float) -> void:
	repos += dt; immobile += dt; var f := _foyer(); var feu := f != Vector3.INF
	if attente != "":
		attente_t -= dt
		if face_ != Vector3.ZERO and attente in ["assoit", "assis"]: _tourner(face_, 3.5, dt)
		elif feu and attente != "horizon": _tourner(f - global_position, 3.5, dt)
		if attente == "assis": jouer("assis", 1.0, 0.25); return
		jouer(attente, 1.0, 0.3)
		if attente_t <= 0.0: repos = -2.5 if feu else -5.0; attente = "assis" if attente == "assoit" else ""
		return
	face_ = Vector3.ZERO; jouer("repos", 1.0, 0.35)
	if immobile > 38.0: attente = "assoit"
	elif repos > (3.0 if feu else 6.0):
		_tour_a += 1; attente = "chauffe" if feu else ("froid" if global_position.y > 42.0 and _tour_a % 3 != 0 else ("lanterne" if nuit > 0.5 and _tour_a % 2 == 1 else "horizon"))
	if attente != "": attente_t = ATTENTES[attente]
func _porter(dt: float) -> void:                                         # la lanterne quitte la hanche pour la main, puis y retourne
	var t := 4.05 - attente_t; var main := attente == "lanterne" and t > 0.34 and t < 3.62 or etat == "ravive" and ravive_t > 0.10 and ravive_t < 0.85; leve = move_toward(leve, 1.0 if main else 0.0, dt * (3.0 if etat != "ravive" else 7.0))
	if main:
		if la.get_parent() != poing: la.reparent(poing)
		var but := poing.global_position + Vector3.DOWN * 0.15; la.global_position = la.global_position.lerp(but, 1.0 - exp(-30.0 * dt)); la.global_basis = Basis(Vector3.UP, atan2(regard.x, regard.z)) * Basis(Vector3.BACK, 0.10 * sin(t * 5.2) * exp(-0.5 * maxf(0.0, t - 0.6)))
	elif attente == "assis" or (attente == "assoit" and attente_t < 0.75):   # assis, il la pose à côté de lui
		if la.get_parent() != self: la.reparent(self)
		var o := global_position + Basis(Vector3.UP, atan2(regard.x, regard.z)) * Vector3(-0.46, 0.0, 0.34); var s := _rayon(o + Vector3.UP * 0.6, o + Vector3.DOWN * 0.6); if s: o = s.position
		la.global_transform = la.global_transform.interpolate_with(Transform3D(Basis(Vector3.UP, atan2(regard.x, regard.z) + 0.5), o + Vector3.UP * 0.086), 1.0 - exp(-9.0 * dt))
	else:
		if la.get_parent() != hanche: la.reparent(hanche)
		la.transform = la.transform.interpolate_with(Transform3D(Basis(), Vector3(-0.25, -0.10, 0.05)), 1.0 - exp(-14.0 * dt))
	var plante := attente == "assis" or (attente == "assoit" and attente_t < 1.1)            # assis, la hampe est plantée à sa droite, la braise au-dessus de l'épaule
	if plante:
		if hampe.get_parent() != self: hampe.reparent(self)
		var ba := Basis(Vector3.UP, atan2(regard.x, regard.z)); var oo := global_position + ba * Vector3(0.62, 0.0, -0.12); var ss := _rayon(oo + Vector3.UP * 0.8, oo + Vector3.DOWN * 0.8); if ss: oo = ss.position
		hampe.global_transform = hampe.global_transform.interpolate_with(Transform3D(ba * Basis(Vector3.BACK, 0.07) * Basis(Vector3.RIGHT, -0.05) * Basis(Vector3.UP, PI), oo + Vector3.DOWN * 0.07), 1.0 - exp(-8.0 * dt))
	elif arme > 0.0 and etat not in ["nage", "grimpe", "plane", "roule"]:
		if hampe.get_parent() != dos_: hampe.reparent(dos_)
		_tenir(dt); _boule(dt)
	elif etat == "roule" or hampe.get_parent() != dos_ or not hampe.transform.is_equal_approx(AU_DOS):
		if hampe.get_parent() != dos_: hampe.reparent(dos_)
		prise = 0.0; hampe.transform = hampe.transform.interpolate_with(EN_TRAVERS if etat == "roule" and roul > 0.12 else AU_DOS, 1.0 - exp(-(22.0 if etat == "roule" else 11.0) * dt))
	if not lames.is_empty(): _degainer()
	var br := hampe.get_node("Braise") as Node3D; br.global_basis = Basis(Vector3.UP, br.global_rotation.y) * Basis(Vector3.BACK, 0.16 * sin(Time.get_ticks_msec() * 0.0031) + clampf(velocity.dot(cam.global_basis.x) * 0.03, -0.5, 0.5))     # la cage pend toujours droit
var pousse := 0.0; var _appuis := {"l": [0.0, Vector3.UP], "r": [0.0, Vector3.UP]}; var _bas := 0.0; var _tenue := 0.0
func _pieds(dt: float) -> void:                                        # les pieds épousent le relief : le bassin descend vers le plus bas, chaque genou se plie pour son pied
	var sol := (etat in ["sol", "frappe", "touche", "lien"] and is_on_floor() or etat == "air" and coyote > 0.0 and velocity.y < 1.0) and anim != "retombee"; _tenue = move_toward(_tenue, 1.0 if sol else 0.0, dt * (9.0 if sol else 12.0)); if _tenue < 0.01: return
	var g := sq.get_global_transform_interpolated(); var base := get_global_transform_interpolated().origin.y; var gi := g.affine_inverse(); var vite := clampf(Vector2(velocity.x, velocity.z).length() / SPRINT, 0.0, 1.0); var plus_bas := 0.0
	for s: String in _appuis:
		var pied := g * sq.get_bone_global_pose(sq.find_bone("foot_" + s)).origin; var orteil := g * sq.get_bone_global_pose(sq.find_bone("ball_" + s)).origin; var c := pied.lerp(orteil, 0.4); var t := _rayon(Vector3(c.x, base + 0.55, c.z), Vector3(c.x, base - 0.55, c.z)); var m: Array = _appuis[s]
		var h := 0.0; var n := Vector3.UP; if t and t.normal.y > 0.6: h = clampf(t.position.y - base, -0.42, 0.42); n = t.normal
		var k := 1.0 - exp(-lerpf(14.0, 26.0, vite) * dt); m[0] = lerpf(m[0], h, k); m[1] = (m[1] as Vector3).lerp(n, k).normalized(); plus_bas = minf(plus_bas, m[0])
	_bas = lerpf(_bas, plus_bas, 1.0 - exp(-14.0 * dt)); var he := sq.find_bone("pelvis"); var ech := g.basis.get_scale().y
	var dec := sq.get_bone_global_pose(sq.get_bone_parent(he)).basis.inverse() * (g.basis.inverse() * Vector3(0, (_bas * (1.0 - 0.60 * vite) + flex) * _tenue, 0)); var cibles := {}
	for s: String in _appuis: cibles[s] = sq.get_bone_global_pose(sq.find_bone("foot_" + s))
	sq.set_bone_pose_position(he, sq.get_bone_pose_position(he) + dec)
	for s: String in _appuis:
		var hc := sq.find_bone("thigh_" + s); var hm := sq.find_bone("calf_" + s); var hp := sq.find_bone("foot_" + s); var a := sq.get_bone_global_pose(hc); var b := sq.get_bone_global_pose(hm); var p := sq.get_bone_global_pose(hp); var m: Array = _appuis[s]; var voulu: Transform3D = cibles[s]
		var leve := clampf((g * voulu.origin).y - base - 0.10, 0.0, 0.4) / 0.4; var but := voulu.origin + g.basis.inverse() * Vector3(0, float(m[0]) * _tenue * (1.0 - 0.45 * leve * vite), 0); var l1 := a.origin.distance_to(b.origin); var l2 := b.origin.distance_to(p.origin)
		var d := but - a.origin; var lg := clampf(d.length(), 0.28 / ech, (l1 + l2) * 0.998); var u := d.normalized(); but = a.origin + u * lg; var x := (l1 * l1 - l2 * l2 + lg * lg) / (2.0 * lg); var pole := b.origin - a.origin; var u0 := (p.origin - a.origin).normalized(); pole += gi.basis * Vector3(sin(cap), 0, cos(cap)) * 0.05 * l1; pole = Quaternion(u0, u) * (pole - u0 * pole.dot(u0)); pole = pole - u * pole.dot(u)
		var genou := a.origin + u * x + pole.normalized() * sqrt(maxf(l1 * l1 - x * x, 0.0)); var r1 := Basis(Quaternion((b.origin - a.origin).normalized(), (genou - a.origin).normalized())); var nc := r1 * a.basis; var r2 := Basis(Quaternion((r1 * (p.origin - b.origin)).normalized(), (but - genou).normalized())); var nm := r2 * r1 * b.basis
		var pente := Basis(Quaternion(Vector3.UP, (gi.basis * (m[1] as Vector3)).normalized())); var np := Basis.IDENTITY.slerp(pente, _tenue * (1.0 - leve)) * voulu.basis.orthonormalized()
		var par := sq.get_bone_global_pose(sq.get_bone_parent(hc)).basis; sq.set_bone_pose_rotation(hc, (par.inverse() * nc).get_rotation_quaternion()); sq.set_bone_pose_rotation(hm, (nc.inverse() * nm).get_rotation_quaternion()); sq.set_bone_pose_rotation(hp, (nm.inverse() * np).get_rotation_quaternion())
var interet := Vector3.INF; var _tl := 0.0; var _tt := 0.0
func _tete(dt: float) -> void:                                         # le regard part avant le corps : ce qui brille tout près, sinon là où va la caméra
	var yl := 0.0; var yt := 0.0; var libre := etat in ["sol", "nage", "air"] and geste <= 0.0 and anim not in ["horizon", "chauffe", "froid", "lanterne", "assoit"]
	if libre:
		var vers := -cam.global_basis.z; var fort := 0.55
		if interet != Vector3.INF: vers = interet - (global_position + Vector3.UP * 1.6); fort = 1.0
		var a := wrapf(atan2(vers.x, vers.z) - cap, -PI, PI); var tg := -atan2(vers.y, Vector2(vers.x, vers.z).length())
		if absf(a) < 1.9: yl = clampf(a, -1.15, 1.15) * fort; yt = clampf(tg, -0.6, 0.45) * fort
	_tl = lerpf(_tl, yl, 1.0 - exp(-7.5 * dt)); _tt = lerpf(_tt, yt, 1.0 - exp(-7.5 * dt)); if absf(_tl) + absf(_tt) < 0.01: return
	for x in [["spine_03", 0.16], ["neck_01", 0.30], ["Head", 0.54]]:
		var h := sq.find_bone(x[0]); var g := sq.get_bone_global_pose(h).basis.orthonormalized(); var pa := sq.get_bone_global_pose(sq.get_bone_parent(h)).basis.orthonormalized(); var f: float = x[1]
		sq.set_bone_pose_rotation(h, (pa.inverse() * (Basis(Vector3.UP, _tl * f) * Basis(Vector3.RIGHT, _tt * f) * g)).get_rotation_quaternion())
var _pb := 0.0
func _bras() -> void:                                                    # bras écartés pour tendre la cape
	if _pb > 0.01:
		for nom in ["spine_01", "spine_02", "spine_03", "clavicle_l", "clavicle_r"]: var h := sq.find_bone(nom); sq.set_bone_pose_rotation(h, sq.get_bone_pose_rotation(h).slerp(sq.get_bone_rest(h).basis.get_rotation_quaternion(), _pb))
		var hb := sq.find_bone("pelvis"); sq.set_bone_pose_rotation(hb, sq.get_bone_pose_rotation(hb).slerp(sq.get_bone_rest(hb).basis.get_rotation_quaternion(), _pb))
	for s in [["upperarm_l", "lowerarm_l", "hand_l", 1.0], ["upperarm_r", "lowerarm_r", "hand_r", -1.0]]:
		var h := sq.find_bone(s[0]); var a := sq.find_bone(s[1])
		if _pb < 0.01: continue
		var gp := sq.get_bone_global_pose(h); var dir := (sq.get_bone_global_pose(a).origin - gp.origin).normalized(); var but := Vector3(s[3], 0.06, -0.06).normalized(); var ro := Quaternion(dir, but); var gb := Basis(Quaternion.IDENTITY.slerp(ro, _pb)) * gp.basis; var par := sq.get_bone_global_pose(sq.get_bone_parent(h)); sq.set_bone_pose_rotation(h, (par.basis.inverse() * gb).get_rotation_quaternion())
		sq.set_bone_pose_rotation(a, sq.get_bone_pose_rotation(a).slerp(sq.get_bone_rest(a).basis.get_rotation_quaternion(), _pb))
	if _pb > 0.01:                                                       # jambes tendues vers l'arrière, avec un léger battement
		var tm := Time.get_ticks_msec() * 0.004
		for s in [["thigh_l", 0.0], ["thigh_r", 2.2], ["calf_l", 0.8], ["calf_r", 3.0], ["foot_l", 0.0], ["foot_r", 1.0]]:
			var h := sq.find_bone(s[0]); var q := sq.get_bone_rest(h).basis.get_rotation_quaternion() * Quaternion(Vector3.RIGHT if not "foot" in s[0] else Vector3.FORWARD, sin(tm + s[1]) * 0.07); sq.set_bone_pose_rotation(h, sq.get_bone_pose_rotation(h).slerp(q, _pb * 0.9))
var ecart_g := 1.2; var court := 1.0
func _biais(l: float, dt: float) -> float:
	biais = lerpf(biais, lerpf(0.66, 0.20, smoothstep(2.4, 9.0, l)), 1.0 - exp(-2.5 * dt)); ecart_g = lerpf(ecart_g, clampf(0.62 * l * sin(biais), 0.78, 1.6), 1.0 - exp(-2.5 * dt)); return biais
func _contact() -> float:                                                 # 1 quand on est dans les jambes d'un géant : la caméra prend du champ
	var a := 0.0
	for e in ennemis: a = maxf(a, smoothstep(6.5, 2.6, Vector2(e.x - global_position.x, e.z - global_position.z).length()))
	return a
