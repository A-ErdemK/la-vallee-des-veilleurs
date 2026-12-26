class_name Veille extends RefCounted
## La loi cachée de la vallée : pose ta lanterne et assieds-toi, ce qui a froid vient à toi. Aucun texte ne la dit avant qu'on l'ait trouvée.
var c: Node; var j: Joueur; var jeu: Node; var lu := OmniLight3D.new(); var tenu := 0.0; var libre := false; var pose := false; var paix := false; var sieges := 0; var centre := Vector3.ZERO; var face := Vector3.FORWARD; var fini := 0.0; var doutes := 0
const EN_VEILLE := ["vient", "doute", "rejoint", "chauffe"]
func preparer(combat: Node) -> void:
	c = combat; jeu = c.jeu; j = c.j; lu.light_color = Color("ffa24e"); lu.omni_range = 6.5; lu.omni_attenuation = 1.3; lu.shadow_enabled = false; lu.visible = false; c.add_child(lu)
func avancer(dt: float, ici: bool) -> void:
	# garder « agir » enfoncé quand rien d'autre n'est proposé : le veilleur s'assoit
	if Input.is_action_just_pressed("agir"): libre = jeu.proche == null and not jeu.pres_premier and not jeu.pres_luret and not jeu.epreuves.pres
	tenu = tenu + dt if libre and ici and j.actif and j.etat == "sol" and Input.is_action_pressed("agir") and Input.get_vector("gauche", "droite", "avance", "recule").length() < 0.2 else 0.0
	var pr := _proche(["guette", "va", "leve", "nait"])
	if tenu > 0.38 and j.attente not in ["assoit", "assis"]: j.veiller(pr.global_position - j.global_position if pr else Vector3.ZERO); tenu = 0.0; libre = false
	var assis: bool = ici and j.attente in ["assoit", "assis"] and j.etat == "sol"
	if assis and not pose: face = (pr.global_position - j.global_position if pr else j.regard); face.y = 0.0; face = face.normalized(); centre = j.global_position + face * 1.05; sieges = 0; doutes = 0; fini = 0.0; _cadrer()
	if not assis and pose: _rompre()
	pose = assis; var chauds := 0; var restent := 0
	if pose and c.lieu >= 0 and c.lieu < 5 and c.sonneuse.etat == "loin":
		c.pause = maxf(c.pause, 0.6); var occupe := false; var pret: bool = j.attente == "assis" or j.attente_t < 0.9
		for e: Eteint in c.tous:
			if e.vivant() or e.etat in ["nait", "leve"]: restent += 1
			if e.etat == "chauffe" and e.t > DUREE: chauds += 1
			if e.etat in ["vient", "doute"]: occupe = true
			if e.etat == "va": c.rendre(e); e.etat = "guette"; e.t = 0.0
			elif e.etat == "frappe" and e.geste != "e_souffle" and e.t < 0.48: c.rendre(e); e.douter(); occupe = true      # son arme était déjà levée : elle se fige
		if not occupe and pret: var e := _proche(["guette"]); if e: e.etat = "vient"; e.t = 0.0
		if restent > 0 and chauds == restent: _paix()
	var n := 0.0; for e: Eteint in c.tous: if e.etat == "chauffe": n += clampf(e.t / DUREE, 0.0, 1.0)
	fini = maxf(0.0, fini - dt); var but := (0.55 + 0.75 * n + (1.6 if fini > 0.0 else 0.0)) if pose and c.lieu >= 0 or fini > 0.0 else 0.0
	j.intime_d = lerpf(j.intime_d, 3.4 + 0.45 * maxf(0.0, sieges - 1.0), 1.0 - exp(-1.0 * dt))
	j.intime_but = pose and (c.lieu >= 0 and c.lieu < 5 and c.sonneuse.etat == "loin" or fini > 0.0); jeu.ui.conseil.visible = not j.intime_but
	lu.light_energy = lerpf(lu.light_energy, but, 1.0 - exp(-1.8 * dt)); lu.visible = lu.light_energy > 0.02; if lu.visible: lu.global_position = centre + Vector3.UP * (0.75 + 0.04 * sin(Time.get_ticks_msec() * 0.009))
const DUREE := 4.6
func _proche(quels: Array) -> Eteint:
	var b: Eteint = null
	for e: Eteint in c.tous: if e.etat in quels and (b == null or e.global_position.distance_to(j.global_position) < b.global_position.distance_to(j.global_position)): b = e
	return b
func _cadrer() -> void:                                                    # de quel côté les voit-on le mieux tous les deux ?
	var mi := centre + Vector3.UP * 0.9; var note := -1.0; j.intime_p = centre
	for a: float in [1.35, -1.35, 1.75, -1.75, 1.0, -1.0, 0.7, -0.7]:
		var v := face.rotated(Vector3.UP, a); var n := 3.4
		for d: float in [0.0, 0.16, -0.16]: var s := j._rayon(mi, mi + v.rotated(Vector3.UP, d) * 3.7, 1); if s: n = minf(n, (s.position as Vector3).distance_to(mi) - 0.3)
		if absf(a) < 0.9: n -= 0.7
		if n > note + 0.05: note = n; j.intime_a = atan2(v.x, v.z)
func siege() -> Vector3:                                                   # une place libre du cercle, ni dans une souche ni dans une pierre
	var a: float = [0.0, 1.15, -1.15, 1.9, -1.9][mini(sieges, 4)]; sieges += 1
	for d: float in [0.0, 0.3, -0.3, 0.55, -0.55]:
		var p := centre + face.rotated(Vector3.UP, a + d) * (1.5 if sieges == 1 else 1.75); var s := j._rayon(p + Vector3.UP * 1.6, p + Vector3.DOWN * 1.5, 1); if not s or absf(s.position.y - j.global_position.y) > 0.28: continue
		if range(6).all(func(k: int) -> bool: var q := p + Vector3.UP * 0.3; return j._rayon(q + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 6.0) * 0.45, q, 1).is_empty()): return p
	return centre + face.rotated(Vector3.UP, a) * 1.75
func patience() -> float: doutes += 1; return 2.1 if doutes == 1 and not jeu.vus.has("veille") else 0.8           # le premier hésite longtemps, l'arme levée : il faut tenir
func _rompre() -> void:                                                    # on se lève, ou l'on frappe : la confiance est perdue
	for e: Eteint in c.tous:
		if e.etat == "chauffe": e.lever()
		elif e.etat in ["vient", "doute", "rejoint"]: e.etat = "guette"; e.t = 0.0; e.repos = 1.2; e.ap.play("e_garde", 0.3)
func _paix() -> void:
	paix = true; fini = 8.4; for e: Eteint in c.tous: if e.etat == "chauffe": e.reveiller()
func dire(mot: String) -> void:                                            # ce qu'il dit à celui qui ne l'a pas frappé, puis ce qu'il aurait dit de toute façon
	paix = false; var neuf: bool = not jeu.vus.has("veille"); jeu.vus["veille"] = true; await c.get_tree().create_timer(0.8, false).timeout
	if neuf: jeu.ui.dire("« Tu ne m'as pas frappé. »", 3.4); await c.get_tree().create_timer(5.0, false).timeout
	jeu.ui.dire(mot, 4.5)
