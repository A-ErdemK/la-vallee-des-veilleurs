class_name Echos extends Node3D
## Chaque lieu a sa voix : feuilles sous les arbres, vent creux dans les pierres, air mince en hauteur. Par-dessus, de rares sons isolés, et parfois rien.
var jeu: Node; var mo: Monde; var lits := {}; var but := {}; var t := 0.0; var attente := 8.0; var cloche_t := 55.0; var points: Array[AudioStreamPlayer3D] = []; var k := 0; var pierres: Array[Vector2] = []; var dernier := ""

func preparer(m: Monde) -> void:
	mo = m; process_mode = Node.PROCESS_MODE_PAUSABLE
	for n in ["l_feuilles", "l_creux", "l_cime"]: var a := AudioStreamPlayer.new(); a.stream = Sons.boucle(n); a.bus = "Effets"; a.volume_db = -60.0; add_child(a); a.play(randf() * 8.0); lits[n] = a; but[n] = 0.0
	for i in 3: var p := AudioStreamPlayer3D.new(); p.bus = "Effets"; p.unit_size = 9.0; p.max_distance = 90.0; p.attenuation_filter_cutoff_hz = 7000.0; add_child(p); points.append(p)
	for i in range(1, 7): pierres.append(Vector2(Monde.LIEUX[i][0], Monde.LIEUX[i][1]))
	for i in 8: pierres.append(Vector2(-4.0 - 10.8 * i, -57.0 + 1.87 * i))
	for q in [[12, 54], [-2, 40], [27, -44], [-52, -35], [52, 9], [7, 97]]: pierres.append(Vector2(q[0], q[1]))
func _sentir() -> Dictionary:                                              # ce qui entoure le veilleur, de 0 à 1
	var p: Vector3 = jeu.j.global_position; var bois := 0.0
	for a in 6: var q := Vector2(p.x, p.z) + Vector2.from_angle(a * PI / 3.0) * 7.0; bois += mo._c(q.x, q.y, 2) / 6.0
	var pi := 0.0
	for q in pierres: pi = maxf(pi, smoothstep(15.0, 5.0, q.distance_to(Vector2(p.x, p.z))))
	var ras := smoothstep(16.0, 4.0, p.y - mo.sous(p)); var eau := smoothstep(16.0, 4.0, (jeu.eaux.position as Vector3).distance_to(p))
	return {"bois": bois * ras, "pierre": pi * ras, "haut": smoothstep(34.0, 58.0, p.y), "eau": eau, "nuit": smoothstep(0.5, 0.8, jeu.heure)}
func _process(dt: float) -> void:
	if mo == null or not jeu.pret: return
	t -= dt
	if t <= 0.0:
		t = 0.4; var s := _sentir(); var calme := 1.0
		for f in jeu.feux: if not f.allume and f.global_position.distance_to(jeu.j.global_position) < 9.0: calme = 0.35; jeu.so.effacer(7.0, 1.2)      # devant un foyer éteint, la vallée retient son souffle
		but["l_feuilles"] = 0.55 * s.bois * calme; but["l_creux"] = 0.42 * s.pierre * (1.0 if calme > 0.5 else 0.8); but["l_cime"] = 0.5 * s.haut * calme
		if jeu.etat == "jeu" and calme > 0.5: attente -= 0.4; cloche_t -= 0.4
		if attente <= 0.0: attente = randf_range(7.0, 19.0); _isole(s)
		if cloche_t <= 0.0 and not jeu.lanterne.allume: cloche_t = randf_range(80.0, 130.0); _poser("cloche", jeu.lanterne.global_position, -2.0, 1.0, 400.0, 60.0)
	for n in lits: var a: AudioStreamPlayer = lits[n]; a.volume_db = linear_to_db(maxf(0.001, lerpf(db_to_linear(a.volume_db), but[n], 1.0 - exp(-0.9 * dt))))
func _isole(s: Dictionary) -> void:
	var choix: Array = [["", 0.35]]                                         # le silence fait partie du tirage
	if s.nuit > 0.5: choix.append(["chouette0", 0.8 * s.bois + 0.12]); choix.append(["chouette1", 0.4 * s.bois]); choix.append(["grenouille", 1.1 * s.eau])
	else: choix.append(["pepie%d" % (randi() % 3), 0.7 * s.bois + 0.1])
	choix.append(["craque", 0.6 * s.bois]); choix.append(["cailloux", 0.7 * s.pierre + 0.3 * s.haut])
	var tot := 0.0; for c in choix: tot += c[1]
	var r := randf() * tot; var nom := ""
	for c in choix:
		r -= c[1]
		if r <= 0.0: nom = c[0]; break
	if nom == "" or nom == dernier: dernier = ""; return
	dernier = nom; var a := randf() * TAU; var d := randf_range(9.0, 22.0); var p: Vector3 = jeu.j.global_position + Vector3(sin(a) * d, 0, cos(a) * d); p.y = maxf(mo.hauteur(p.x, p.z), Monde.MER) + (6.0 if nom.begins_with("chou") or nom.begins_with("pepie") else 0.4)
	if nom == "grenouille": p = jeu.eaux.position
	_poser(nom, p, -7.0, randf_range(0.93, 1.07), 90.0, 9.0)
func _poser(n: String, p: Vector3, db: float, h: float, loin: float, u: float) -> void: var a := points[k]; k = (k + 1) % 3; a.stream = Sons.charge(n); a.position = p; a.volume_db = db; a.pitch_scale = h; a.max_distance = loin; a.unit_size = u; a.play()
