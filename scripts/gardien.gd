class_name Gardien extends Eteint
## Le gardien d'un feu. Quatre anciens, quatre silhouettes, quatre façons de se battre. Il enchaîne, il retient son bras pour piéger l'esquive trop rapide, puis il s'essouffle : c'est là qu'on le punit.
# un coup : [geste, temps retenu bras levé, vitesse, genre] ; genres : "" simple, "saut" bond sur toi, "tour" tout autour, "cendre" laisse du feu froid
# une phrase : [distance de départ, coups, à partir de quelle moitié du combat, essoufflement]
const PROFILS := [
	{"nom": ["LE", "PASS", "EUR"], "titre": "Le Passeur", "titre2": "Le Passeur, sans rive", "sonne": Color("5fd0e6"), "reprend": 0.0, "sous": "Il menait les barques vers la lumière", "pv": 28.0, "grand": 1.72, "aime": [1, 2], "teinte": Color("8da9aa"), "laine": Color("315b65"), "garni": Color("b49a70"), "metal": Color("8a7450"), "mot": "« Plus personne ne traverse. »", "rage": "« L'eau est froide. Tu verras. »", "phrases": [
		[4.4, [["e_coup", 0.55, 0.80, ""]], 0, 1.7], [4.4, [["e_balaie", 0.0, 0.80, ""], ["e_balaie", 0.0, 0.85, ""]], 0, 1.5], [4.4, [["e_balaie", 0.0, 0.80, ""], ["e_coup", 0.85, 0.90, ""]], 0, 1.8], [9.0, [["e_coup", 0.30, 0.85, "saut"]], 1, 1.7], [4.4, [["e_balaie", 0.0, 0.9, ""], ["e_balaie", 0.45, 0.9, "tour"]], 1, 1.7]]},
	{"nom": ["LE", "FAUCH", "EUR"], "titre": "Le Grand Faucheur", "titre2": "Le Grand Faucheur, dernière moisson", "sonne": Color("d9e06a"), "reprend": 0.0, "sous": "Il coupait l'herbe autour des feux", "pv": 42.0, "grand": 1.92, "aime": [1, 2], "teinte": Color("b9a862"), "laine": Color("555b3a"), "garni": Color("6d6a3c"), "metal": Color("c5c6b3"), "mot": "« Tout ce qui dépasse, je le couche. »", "rage": "« L'hiver vient. Il faut finir. »", "phrases": [
		[4.6, [["e_balaie", 0.0, 0.92, ""], ["e_balaie", 0.0, 1.0, ""], ["e_coup", 0.85, 0.95, ""]], 0, 1.7], [4.6, [["e_balaie", 0.60, 0.95, "tour"]], 0, 1.6], [9.5, [["e_coup", 0.25, 0.9, "saut"], ["e_balaie", 0.35, 1.0, "tour"]], 0, 1.8], [4.6, [["e_balaie", 0.0, 1.05, ""], ["e_balaie", 0.55, 1.05, ""], ["e_balaie", 0.0, 1.1, "tour"], ["e_coup", 0.45, 1.0, ""]], 1, 2.0], [4.6, [["e_balaie", 0.40, 1.0, "cendre"], ["e_coup", 0.0, 1.0, ""]], 1, 1.7]]},
	{"nom": ["LE", "PORTE", "CENDRE"], "titre": "Le Porte-Cendre", "titre2": "Le Porte-Cendre, foyer ouvert", "sonne": Color("8fb4ff"), "reprend": 0.12, "sous": "Il vidait les foyers à l'aube", "pv": 56.0, "grand": 2.00, "aime": [0, 2], "teinte": Color("b4c9d5"), "laine": Color("5a5463"), "garni": Color("77717b"), "metal": Color("77717b"), "mot": "« Tu sais ce qu'il reste d'un feu ? Moi. »", "rage": "« Alors respire-la. Toute. »", "phrases": [
		[4.9, [["e_coup", 0.55, 0.80, "cendre"]], 0, 1.8], [10.0, [["e_coup", 0.45, 0.82, "saut"]], 0, 1.8], [4.9, [["e_coup", 0.0, 0.85, ""], ["e_coup", 0.90, 0.95, "cendre"]], 0, 2.0], [4.9, [["e_balaie", 0.35, 0.82, "cendre"], ["e_coup", 0.55, 0.9, ""]], 0, 1.8], [10.0, [["e_coup", 0.30, 0.9, "saut"], ["e_coup", 0.0, 0.95, "cendre"], ["e_balaie", 0.50, 0.95, "tour"]], 1, 2.2]]},
	{"nom": ["LE", "DERNIER", "RONDIER"], "titre": "Le Dernier Rondier", "titre2": "Le Dernier Rondier, seul dans le noir", "sonne": Color("ff5a3a"), "reprend": 0.22, "sous": "Il fait encore sa ronde, dans le noir", "pv": 74.0, "grand": 2.12, "aime": [1, 3], "teinte": Color("d7a868"), "laine": Color("8a2c2a"), "garni": Color("a07b43"), "metal": Color("d7b778"), "mot": "« Une lumière, à cette heure ? Éteins ça. »", "rage": "« Personne ne passe. Personne ! »", "phrases": [
		[8.5, [["e_coup", 0.12, 1.10, "saut"], ["e_balaie", 0.0, 1.1, ""]], 0, 1.5], [4.4, [["e_balaie", 0.0, 1.12, ""], ["e_coup", 0.0, 1.12, ""], ["e_balaie", 0.55, 1.1, "tour"]], 0, 1.6], [4.4, [["e_coup", 0.95, 1.15, ""]], 0, 1.4], [4.4, [["e_balaie", 0.0, 1.15, ""], ["e_balaie", 0.0, 1.15, ""], ["e_coup", 0.50, 1.1, ""], ["e_balaie", 0.0, 1.1, ""], ["e_coup", 0.55, 1.1, "cendre"]], 1, 2.2], [10.0, [["e_coup", 0.15, 1.1, "saut"], ["e_coup", 0.45, 1.1, "saut"], ["e_balaie", 0.30, 1.1, "tour"]], 1, 1.9]]},
	{"nom": ["LA", "SONN", "EUSE"], "titre": "La Sonneuse", "titre2": "La Sonneuse, voix brisée", "sonne": Color("9fe0b4"), "reprend": 0.0, "sous": "Elle sonnait pour qu'on rentre", "pv": 66.0, "grand": 1.92, "aime": [1, 3], "teinte": Color("8fae92"), "laine": Color("5b5a3a"), "garni": Color("8a7a4a"), "metal": Color("a08a50"), "mot": "« J'ai sonné toutes les heures. Personne n'est rentré. »", "rage": "« Écoute. C'est l'heure où l'on oublie. »", "phrases": []},
	{"nom": ["LE PREMIER", "VEILL", "EUR"], "titre": "Le Premier Veilleur", "titre2": "Le Premier Veilleur, grande lanterne", "sonne": Color("ffe2a8"), "reprend": 0.0, "sous": "Il a soufflé les feux pour ne plus les voir mourir", "pv": 96.0, "grand": 2.29, "aime": [1, 2], "teinte": Color("e0cfa0"), "laine": Color("5a564c"), "garni": Color("8a6a4a"), "metal": Color("a86a40"), "mot": "« N'allume rien. Une flamme, ça finit toujours. »", "rage": "« Alors regarde-la finir. »", "phrases": []}]
const TENU := 0.34                                                       # l'instant où le bras s'arrête, en haut
var bois: ShaderMaterial; var lame_m: ShaderMaterial; var masque_t := Transform3D.IDENTITY; var qui := 0; var pr: Dictionary = PROFILS[0]; var atours: Array = [[], [], [], []]; var armes: Array = [[], [], [], []]; var vus_ := {}
var file: Array = []; var coup: Array = ["e_coup", 0.0, 1.0, ""]; var retient := 0.0; var phrase: Array = []; var derniere := -1; var souffle_t := 0.0; var fini_ := false
func preparer(c: Node, i: int) -> void:
	grand = 1.7; super(c, i); resurgit = true; brise_d = 1.8
	bois = mo.shader("etoffe", {"teinte": Color("6b5238"), "genre": 2}); lame_m = mo.shader("etoffe", {"teinte": Color("c5c6b3"), "genre": 2}); var fer := lame_m; var or_v := mo.shader("bronze", {"graine": 2.0}); autres = [or_v]
	masque_t = masque.transform; coiffe.visible = false; for x in hampe.get_children(): x.visible = false
	var tete := func(k: int, me: Mesh, ma_: Material, o: Vector3, inc := 0.0, os := "Head") -> void: var p := _pose(os, me, ma_, o, inc); p.visible = false; atours[k].append(p)
	var arme_ := func(k: int, me: Mesh, ma_: Material, t := Transform3D.IDENTITY) -> void: var p := MeshInstance3D.new(); p.mesh = me; p.material_override = ma_; p.transform = t; p.visible = false; hampe.add_child(p); armes[k].append(p)
	var L := Tenue.LONG; var manche := j._tour([[0.0, L + 0.02], [0.022, L], [0.026, L * 0.6], [0.028, 0.1], [0.036, 0.02], [0.0, -0.02]], 10)
	for k in 4: arme_.call(k, manche, bois)
	# le Passeur : un chapeau large comme une barque, une rame
	tete.call(0, j._tour([[0.004, 0.265], [0.07, 0.225], [0.20, 0.140], [0.40, 0.030], [0.60, -0.075], [0.61, -0.090], [0.38, 0.000]], 44, 0.012, 7.0, 0.06), mc, Vector3(0, 0.300, -0.05), -0.26)
	tete.call(0, j._tour([[0.13, 0.20], [0.25, 0.14], [0.36, 0.00], [0.42, -0.20], [0.44, -0.44]], 40, 0.09, 8.0, 0.4), mb, Vector3(0, -0.02, -0.01), 0.06, "neck_01")
	arme_.call(0, Tenue.tube(PackedVector3Array([Vector3(0, L - 0.35, 0), Vector3(0, L - 0.10, 0), Vector3(0, L + 0.25, 0), Vector3(0, L + 0.60, 0), Vector3(0, L + 0.74, 0)]), PackedFloat32Array([0.03, 0.12, 0.17, 0.15, 0.06]), 0.20, 12), bois)
	# le Faucheur : une cagoule haute, une faux
	tete.call(1, j._tour([[0.003, 0.72], [0.030, 0.58], [0.070, 0.42], [0.125, 0.27], [0.185, 0.14], [0.215, 0.06], [0.200, 0.05]], 36, 0.05, 6.0, 0.2), mb, Vector3(0, 0.135, -0.075), -0.26)
	tete.call(1, j._tour([[0.12, 0.24], [0.20, 0.20], [0.34, 0.09], [0.40, -0.04], [0.37, -0.10]], 9, 0.10, 9.0, 0.3), mb, Vector3(0, -0.13, -0.03), 0.10, "neck_01")
	var ar := PackedVector3Array(); var rr := PackedFloat32Array(); for k in 17: var u := k / 16.0; ar.append(Vector3(1.15 * sin(u * 1.45), L - 0.04 + 0.16 * sin(u * PI) - 0.52 * u * u, 0)); rr.append(lerpf(0.095, 0.006, pow(u, 1.3)))
	arme_.call(1, Tenue.tube(ar, rr, 0.16, 8), fer)
	# le Porte-Cendre : deux cornes, une vasque morte sur le dos, une masse
	for s: float in [-1.0, 1.0]:
		var co := PackedVector3Array(); var rc := PackedFloat32Array(); for k in 15: var u := k / 14.0; co.append(Vector3(s * (0.08 + 0.34 * sin(u * 2.0)), 0.10 + 0.52 * u * u, 0)); rc.append(lerpf(0.055, 0.006, u))
		tete.call(2, Tenue.tube(co, rc, 1.0, 9), fer, Vector3(0, 0.27, -0.02), -0.15)
		tete.call(2, j._tour([[0.0, 0.10], [0.10, 0.085], [0.19, 0.02], [0.23, -0.09], [0.19, -0.07]], 18), or_v, Vector3(s * 0.33, 0.0, -0.01), 0.0, "neck_01")
	tete.call(2, j._tour([[0.06, 0.20], [0.12, 0.19], [0.17, 0.12], [0.185, 0.03], [0.17, 0.0]], 30), or_v, Vector3(0, 0.21, -0.02), -0.12)
	tete.call(2, j._tour([[0.05, -0.30], [0.16, -0.26], [0.29, -0.10], [0.35, 0.10], [0.39, 0.13], [0.36, 0.15], [0.30, 0.08], [0.0, 0.02]], 34), or_v, Vector3(0, 0.16, -0.36), 0.25, "neck_01")
	arme_.call(2, j._tour([[0.0, 0.36], [0.05, 0.33], [0.09, 0.24], [0.20, 0.17], [0.25, 0.02], [0.25, -0.10], [0.19, -0.23], [0.08, -0.29], [0.04, -0.36]], 7), fer, Transform3D(Basis(), Vector3(0, L, 0)))
	# le Dernier Rondier : une couronne de cierges éteints, une lame à chaque bout
	tete.call(3, j._tour([[0.165, 0.035], [0.185, 0.03], [0.190, -0.015], [0.170, -0.025], [0.160, 0.0]], 36), or_v, Vector3(0, 0.205, -0.03), -0.12)
	for k in 9: var a := k / 9.0 * TAU; var h := 0.20 + 0.17 * absf(cos(a * 0.5)); tete.call(3, j._tour([[0.0, h], [0.013, h - 0.01], [0.017, h * 0.6], [0.021, 0.0]], 8), mc, Vector3(sin(a) * 0.176, 0.225, cos(a) * 0.176 - 0.04), -0.12)
	tete.call(3, j._tour([[0.12, 0.24], [0.19, 0.24], [0.25, 0.13], [0.33, -0.10], [0.38, -0.50], [0.36, -0.78]], 40, 0.11, 7.0, 0.5), mb, Vector3(0, -0.01, -0.05), 0.12, "neck_01")
	for s: float in [1.0, -1.0]:
		var la := PackedVector3Array(); var rl := PackedFloat32Array(); for k in 13: var u := k / 12.0; la.append(Vector3(0.20 * u * u, u * 0.78, 0)); rl.append(0.085 * sin(clampf(u * 1.05 + 0.20, 0.0, 1.0) * PI) + 0.004)
		arme_.call(3, Tenue.tube(la, rl, 0.16, 8), fer, Transform3D(Basis(Vector3.BACK, 0.0 if s > 0.0 else PI), Vector3(0, L - 0.04 if s > 0.0 else 0.06, 0)))
var niveau := 0; var tenu_cap := false
func devenir(k: int, niv := 0) -> void:
	qui = k; niveau = niv; pr = PROFILS[k]; grand = pr.grand; pvm = float(pr.pv) * (1.0 + 0.20 * niv); pv = pvm; posture = 0.0; colere = false; if feu_arme: allumer_arme(false)
	scale = Vector3.ONE * grand; _p("taille", grand); lame_m.set_shader_parameter("teinte", pr.metal); mc.set_shader_parameter("lisere", 0.35); mb.set_shader_parameter("lisere", 0.45); for x: ShaderMaterial in [ma, mb, mc]: x.set_shader_parameter("propre", 1.0 if x != ma else 0.4); x.set_shader_parameter("laine", pr.laine if x != mc else pr.garni); x.set_shader_parameter("aura", pr.teinte)
	mk.set_shader_parameter("mort", 0.12); masque.transform = masque_t * Transform3D(Basis.from_scale(Vector3(1.16, 1.20, 1.14)), Vector3(0, 0.035, 0.0))
	for i in 4: for l in [atours[i], armes[i]]: for x in l: x.visible = i == k
func milieu() -> Vector3: return global_position + Vector3.UP * 1.15 * grand
func vivant() -> bool: return super() and etat not in ["felure", "arrive"]
func ranger() -> void:
	if combat.jeu.test and etat not in ["loin", "fin"]: print("GARDIEN range ", etat, " ", get_stack().slice(1, 3), " heros ", j.global_position, " ", j.etat)
	super(); file = []; retient = 0.0; j.geant_but = 0.0
# ---- Il vient : la brume se ferme, son nom se dresse derrière lui
func arriver(p: Vector3) -> void:
	var jeu: Node = combat.jeu; var neuf := not vus_.has(qui); vus_[qui] = true; var v := (p - j.global_position) * Vector3(1, 0, 1); v = v.normalized(); naitre(p); etat = "arrive"; t = 0.0; cap = atan2(-v.x, -v.z); file = []; retient = 0.0; j.regard = v; j.arme = 6.0; jeu.ui._cons += 1; jeu.ui.fondu(jeu.ui.conseil, 0.0, 0.3); jeu.so.effacer(18.0, 3.0)
	ap.stop(); ap.play("e_leve", 0.0); jeu.so.jouer("eteint", 1.2, 0.7); jeu.so.jouer("frappe_sol", 0.9, 0.6); combat._ronde(p, 5.0); j.secousse = maxf(j.secousse, 0.5); Touches.vibrer(0.5, 1.0, 0.4)
	tenu_cap = neuf and jeu.opt.get("eclats", true)
	if neuf and jeu.opt.get("eclats", true):
		var oe := _oeil(p, v); v = ((p - oe) * Vector3(1, 0, 1)).normalized(); cap = atan2(-v.x, -v.z); j.actif = false; j.velocity = Vector3.ZERO; j.lacet = atan2(-v.x, -v.z); combat.duel.plan(oe, p + Vector3.UP * 1.05 * grand, 56.0, 3.4)
		Enseigne.poser(combat, p + v * 1.6 + Vector3.UP * 1.45 * grand, oe, pr.nom[0], pr.nom[1], pr.nom[2], minf(9.6, 7.6 + 0.2 * (pr.nom[1] + pr.nom[2]).length()), 1.7, 2.7); jeu.ui.surnom(pr.sous, 1.6)
	await get_tree().create_timer(3.4 if neuf else 0.9, false).timeout
	if etat != "arrive": return
	j.actif = true; etat = "guette"; t = 0.0; repos = 0.6; ap.play("e_garde", 0.3); jeu.ui.dire(pr.mot, 3.6)
	await get_tree().create_timer(4.5, false).timeout
	if vivant() and not colere: combat._conseils()
func _oeil(p: Vector3, v: Vector3) -> Vector3:                             # d'où le filmer : rien entre lui et l'œil, et jamais la vasque dans le cadre
	var f: Vector3 = combat.jeu.feux[combat.lieu].global_position; var bon := p - v * 5.2 + Vector3.UP * 0.8; var mieux := -9.0
	for i in 16:
		var d := v.rotated(Vector3.UP, i * TAU / 16.0); var o := p - d * 5.2 + Vector3.UP * 0.8; o.y = maxf(o.y, mo.sous(o + Vector3.UP * 5.0) + 0.5); if o.y > p.y + 2.2: continue
		var w := (f - o) * Vector3(1, 0, 1); var devant := w.dot(d); var note := cos(i * TAU / 16.0) * 0.6; if w.length() < 2.6: note -= 4.0
		if devant > 0.0 and (w - d * devant).length() < 1.6 + devant * 0.42: note -= 3.0 if devant < 6.0 else 0.8
		for k: float in [-0.7, 0.0, 0.7]: if not j._rayon(o + d.cross(Vector3.UP) * k * 0.5, p + Vector3.UP * 1.6 + d.cross(Vector3.UP) * k, 3).is_empty(): note -= 1.5
		for k: float in [-3.4, -2.2, -1.2, 1.2, 2.2, 3.4]: if not j._rayon(o, p + d * 1.4 + Vector3.UP * 2.2 + d.cross(Vector3.UP) * k, 3).is_empty(): note -= 0.7      # son nom aussi doit se lire
		if note > mieux: mieux = note; bon = o
	return bon
# ---- Il choisit une phrase, jamais deux fois la même, selon la distance
const DUR := [1.0, 1.08, 1.20, 1.27]; const OUVRE := [1.0, 0.90, 0.80, 0.70]; const MORD := [1.0, 1.0, 1.5, 1.5]      # plus on avance, plus il va vite, moins il s'essouffle, plus il mord
func dur() -> float: return 1.0 if combat.jeu.opt["doux"] else float(DUR[qui]) + 0.04 * mini(niveau, 5)
func degats() -> float: return float(MORD[qui]) + (0.5 if niveau >= 2 else 0.0) + (0.5 if qui > 0 and coup[3] in ["saut", "cendre"] else 0.0)
const RIPOSTES := [[4.4, [["e_balaie", 0.0, 0.92, "tour"]], 0, 1.5], [4.4, [["e_balaie", 0.0, 1.05, "tour"], ["e_coup", 0.40, 1.0, ""]], 0, 1.6], [4.4, [["e_coup", 0.0, 0.98, "cendre"], ["e_balaie", 0.30, 0.95, ""]], 0, 1.8], [4.4, [["e_balaie", 0.0, 1.15, "tour"], ["e_coup", 0.42, 1.12, ""], ["e_balaie", 0.0, 1.1, ""]], 0, 1.8]]
var agace := 0; var puni := false
func riposter() -> void:                                                  # il coupe court à ton enchaînement
	agace = 0; combat.jeton = self; phrase = RIPOSTES[qui]; file = (phrase[1] as Array).duplicate(); suite = false; repond = false; fini_ = false; _prendre(); etat = "frappe"; t = 0.0; fait = false; ap.stop(); ap.play(geste, 0.08); combat.jeu.so.jouer("arme", 1.0, 0.85); eclair = maxf(eclair, 0.6)
func punir() -> void:                                                     # il te voit souffler sur ta lanterne : il fond sur toi
	var l := range(pr.phrases.size()).filter(func(i: int) -> bool: return float(pr.phrases[i][0]) > 7.0 and int(pr.phrases[i][2]) <= int(colere)); if l.is_empty(): return
	derniere = l.pick_random(); phrase = pr.phrases[derniere]; file = (phrase[1] as Array).duplicate(); suite = false; repond = false; fini_ = false; combat.jeton = self; _prendre(); etat = "va"; t = 0.0
func attaquer() -> void:
	agace = 0
	var d := (j.global_position - global_position).length(); var l: Array = []; var poids := []
	for i in pr.phrases.size():
		var ph: Array = pr.phrases[i]; if int(ph[2]) > int(colere) or i == derniere: continue
		for r in ((3 if (float(ph[0]) > 7.0) == (d > 6.0) else 1) + (3 if int(ph[2]) == 1 else 0)) * (2 if i in pr.aime else 1): l.append(i)
	derniere = l.pick_random(); phrase = pr.phrases[derniere]; file = (phrase[1] as Array).duplicate(); suite = false; repond = false; fini_ = false; _prendre(); etat = "va"; t = 0.0
func _prendre() -> void:
	coup = file.pop_front(); geste = coup[0]; retient = float(coup[1]) * (0.85 if colere else 1.0); lent = float(coup[2]); fige = 0.40; cue = float(FRAPPES[geste][0]) - TENU - 0.01 if retient > 0.0 else 0.40
func _depart() -> float: return float(phrase[0]) if phrase else 4.4
func _enchaine(dist: float) -> bool:
	if file.is_empty() or dist > 9.0: file = []; return false
	_prendre(); t = 0.12; fait = false; ap.play(geste, 0.16); ap.seek(0.12); combat.jeu.so.jouer("arme", 0.9, 0.9 if retient > 0.0 else 1.1); return true
func _elan(dist: float) -> Vector3:
	var saut: bool = coup[3] == "saut"; return Vector3(sin(cap), 0, cos(cap)) * minf(24.0 if saut else 9.0, maxf(0.0, dist - 1.15 * grand) / maxf(0.04, float(FRAPPES[geste][0]) - t))
func _atteint(v: Vector3, demi: float) -> bool:
	if coup[3] == "tour": demi = PI
	elif coup[3] == "saut" and v.length() < 2.3: return absf(j.global_position.y - global_position.y) < 1.0
	return super(v, demi)
func briser(d: Vector3, long := 0.0) -> void: file = []; retient = 0.0; lent = 1.0; super(d, long)
func toucher(n: int, d: Vector3) -> void:
	if etat in ["felure", "arrive"]: return
	super(n, d)
	if not colere and vivant() and pv <= pvm * 0.5: _rage(); return
	if etat in ["guette", "va"] and n < 8:                                 # on insiste hors de son ouverture : il ne se laisse pas faire
		agace += 1; if agace >= (9 if combat.jeu.opt["doux"] else int([6, 4, 3, 3][qui]) - int(colere and qui < 2)): riposter()
var posture := 0.0; const POSTURE := 10.0
func _plie(n: int, f: float, d: Vector3) -> bool:                          # assez de coups d'affilée : un genou à terre, l'arme lui échappe
	posture += f * (1.5 if n >= 3 else 1.0) * (combat.jeu.sac.poids() * combat.casse * (1.5 if j.art == 2 else 1.0) if n < 8 else 1.0); if posture < POSTURE or etat == "brise": return false
	posture = 0.0; briser(d, 3.0); combat.jeu.so.jouer("parade3", 0.9, 0.85, 0.0); combat._ronde(global_position, 4.5); combat._gerbe(milieu(), Vector3.UP); combat.gic.eclair(milieu(), 1.2); j.secousse = maxf(j.secousse, 0.7); combat._geler(0.10); return true
var phase2 := 0.0; var feu_arme: OmniLight3D; var aura: MeshInstance3D; var maura: ShaderMaterial
func allumer_arme(o: bool) -> void:                                       # deuxième phase : son arme prend feu, d'un feu qui n'appartient qu'à lui
	if feu_arme == null:
		feu_arme = OmniLight3D.new(); feu_arme.omni_range = 7.0; feu_arme.shadow_enabled = false; hampe.add_child(feu_arme); feu_arme.position = Vector3(0, Tenue.LONG - 0.1, 0)
		aura = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.8, 1.8); aura.mesh = q; maura = mo.shader("boule", {"charge": 0.0, "serre": 0.0}); aura.material_override = maura; aura.cast_shadow = 0; aura.extra_cull_margin = 2.0; hampe.add_child(aura); aura.position = Vector3(0, Tenue.LONG, 0)
	feu_arme.visible = o; aura.visible = o; feu_arme.light_color = pr.sonne; feu_arme.light_energy = 0.0
	for x: ShaderMaterial in [ma, mb, mc]: x.set_shader_parameter("lisere", 0.95 if o else 0.40)
func _rage() -> void:                                                     # à mi-combat, il cesse de retenir ses coups
	colere = true; phase2 = 0.0; combat.rendre(self); combat.jeton = self; etat = "felure"; t = 0.0; file = []; retient = 0.0; geste = ""; ap.stop(); ap.play("e_souffle", 0.15); var jeu: Node = combat.jeu; jeu.so.taire(0.15); jeu.so.jouer("inspire", 1.2, 0.7, 0.0); jeu.so.effacer(14.0, 2.0); combat._geler(0.14); combat.arene.fureur()
	get_tree().create_timer(0.95, false).timeout.connect(func() -> void:
		if etat != "felure": return
		jeu._impact(milieu()); combat._ronde(global_position, 7.0); jeu.so.jouer("vague", 1.2, 0.7, 0.0); jeu.so.jouer("frappe_sol", 1.1, 0.6); j.secousse = maxf(j.secousse, 1.0); Touches.vibrer(0.8, 1.0, 0.5); combat.gic.eclair(milieu(), 1.6); jeu.ui.dire(pr.rage, 3.0); allumer_arme(true)
		var v := (j.global_position - global_position) * Vector3(1, 0, 1); if v.length() < 4.5: j.velocity += v.normalized() * 9.0)
func avancer(dt: float) -> void:
	var av := etat; var ralenti := false; if vivant() and etat != "brise": posture = maxf(0.0, posture - dt * 0.45)
	if etat == "frappe" and gel <= 0.0:
		if retient > 0.0 and t >= TENU and not fait:                       # le bras reste en l'air ; il te suit des yeux
			retient -= dt; ralenti = true; eclair = maxf(0.0, eclair - dt * 10.0); var v := j.global_position - global_position; cap = lerp_angle(cap, atan2(v.x, v.z), 1.0 - exp(-4.0 * dt))
		var c: Array = FRAPPES[geste]; fini_ = fait and file.is_empty() and t > float(c[0]) + 0.40      # à bout de souffle : la punition commence ici
		if fini_: armure = -1.0
		lent = 0.03 if ralenti else ((float(c[1]) - float(c[0]) - 0.40) / [0.0, 1.1, 1.5, 1.7, 2.1, 2.3][(phrase[1] as Array).size()] / (1.0 if combat.jeu.opt["doux"] else float(OUVRE[qui])) if fini_ else float(coup[2]) * dur())
	elif etat == "felure" and t > 0.95: pv = minf(pvm * (0.5 + float(pr.reprend)), pv + pvm * float(pr.reprend) * dt / 0.9)      # les derniers reprennent même un peu de vie
	if etat == "felure" and t > 1.9: combat.rendre(self); etat = "guette"; t = 0.0; repos = 0.2; ap.play("e_garde", 0.3)
	var pas_fait := not fait; var c0 := cap; super(dt); if etat == "arrive" and tenu_cap: cap = c0      # pendant son entrée, il fait face à l'image
	if av == "frappe" and etat == "frappe" and pas_fait and fait: _choc()
	if av == "frappe" and etat == "guette": repos = (randf_range(0.25, 0.8) if colere else randf_range(0.6, 1.4)) * float([1.0, 0.8, 0.45, 0.42][qui]); combat.pause = minf(combat.pause, float([1.1, 0.8, 0.38, 0.35][qui]))
	if j.etat != "ravive": puni = false
	elif not puni and etat == "guette" and qui > 0 and not combat.jeu.opt["doux"]:
		puni = true; if randf() < [0.0, 0.5, 0.7, 0.9][qui]: punir()
	if etat == "loin": return
	if etat == "frappe":
		tors = lerpf(tors, -0.16 + 0.05 * sin(Time.get_ticks_msec() * 0.011) if ralenti else 0.0, 0.10)
		if coup[3] == "saut": corps.position.y = 0.10 + 1.15 * sin(PI * clampf((t - TENU) / (float(FRAPPES[geste][0]) - TENU), 0.0, 1.0))
	else: tors = 0.0
	mk.set_shader_parameter("eclat", 3.2 + (3.0 if etat == "frappe" and not fait else 0.0) + (2.0 if colere else 0.0)); if etat not in ["fin"]: mk.set_shader_parameter("iris_", (pr.teinte as Color).lerp(Color("ff5a22"), 0.75 if colere or etat == "frappe" and not fait else 0.0))
	if colere and feu_arme and feu_arme.visible: phase2 = minf(1.0, phase2 + dt * 1.4); var bat := 0.88 + 0.12 * sin(Time.get_ticks_msec() * 0.021); feu_arme.light_energy = 2.6 * phase2 * bat; maura.set_shader_parameter("charge", 0.75 * phase2 * bat); if etat == "fin": allumer_arme(false)
	j.geant_but = 0.16 if vivant() else 0.0
func _choc() -> void:
	var av := Vector3(sin(cap), 0, cos(cap))
	match coup[3]:
		"saut": combat._ronde(global_position + av * 1.5, 4.4); combat.jeu.so.jouer("frappe_sol", 1.1, 0.7); j.secousse = maxf(j.secousse, 0.9); combat._gerbe(global_position + av * 1.6, Vector3.UP)
		"cendre": combat.marques.arc_froid(global_position, cap, 2.05 * grand)
		"tour": combat.marques.arc_froid(global_position, cap, 2.4 * grand, 2.9) if colere else combat._ronde(global_position, 2.6 * grand)
