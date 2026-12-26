class_name Combat extends Node3D
## Le chef d'orchestre des combats : qui se lève, qui a le droit de frapper, ce que chaque coup fait à l'image et à l'oreille.
const NOMBRE := [1, 2, 2, 3, 3]
const MOTS := ["« J'avais si froid. Merci. »", "« Je gardais l'îlot. J'ai fermé les yeux un instant. »", "« On nous avait dit de ne plus attendre personne. »", "« Il est encore là-haut. C'est lui qui a soufflé les feux. »", "« Monte. Rends-lui sa flamme. »"]
var jeu: Node; var m: Monde; var j: Joueur; var tous: Array[Eteint] = []; var jeton: Eteint; var pause := 1.5; var lieu := -1; var a_faire := {}; var faits := {}; var vie := 5.0; const VIE := 5; var calme := 0.0; var melee := 0.0; var barre: Control; var barre_a := 0.0; var secoue_b := 0.0; var gele := false; var mort := false; var mheurt: Array[MeshInstance3D] = []; var ih := 0; var anneau: MeshInstance3D; var braises: GPUParticles3D; var dernier: Eteint; var premier: Eteint; var sonneuse: Sonneuse; var vague: MeshInstance3D; var vague_t := 9.0; var vague_ok := false; var repit := 0.0; var chute_t := 0.0; const DIT := ["« N'allume rien. Une flamme, ça finit toujours. »", "« Je les ai soufflées pour ne plus les voir mourir. »", "« La mienne s'est éteinte la première. »"]
func preparer(jeu_: Node) -> void:
	jeu = jeu_; m = jeu.m; j = jeu.j; process_mode = Node.PROCESS_MODE_PAUSABLE; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; j.frappe_.connect(_frappe)
	for i in 3: var e := Eteint.new(); add_child(e); e.preparer(self, i); tous.append(e)
	premier = Eteint.new(); premier.maitre = true; premier.pvm = 34.0; premier.pv = 34.0; add_child(premier); premier.preparer(self, 3); premier.scale = Vector3.ONE * 1.10; tous.append(premier)
	var cy := CylinderMesh.new(); cy.top_radius = 1.0; cy.bottom_radius = 1.0; cy.height = 1.0; cy.cap_top = false; cy.cap_bottom = false; cy.radial_segments = 64; cy.rings = 1; vague = MeshInstance3D.new(); vague.mesh = cy; vague.material_override = m.shader("vague"); vague.cast_shadow = 0; vague.visible = false; add_child(vague)
	for i in 4: var q := QuadMesh.new(); q.size = Vector2.ONE; var n := MeshInstance3D.new(); n.mesh = q; n.material_override = m.shader("heurt"); n.cast_shadow = 0; n.visible = false; n.extra_cull_margin = 3.0; add_child(n); mheurt.append(n)
	var qa := QuadMesh.new(); qa.size = Vector2(2, 2); qa.orientation = PlaneMesh.FACE_Y; anneau = MeshInstance3D.new(); anneau.mesh = qa; anneau.material_override = m.shader("onde"); anneau.cast_shadow = 0; anneau.visible = false; add_child(anneau)
	braises = jeu.vol._jet(m.shader("embrun", {"teinte": Color("ffa53d"), "nuit": Color("ffa53d"), "allonge": 4.2}), 40, 0.6, Vector2(3.0, 10.0), -7.0, Vector2(0.03, 0.10)); braises.one_shot = true; braises.explosiveness = 1.0; var pb: ParticleProcessMaterial = braises.process_material; pb.emission_box_extents = Vector3.ONE * 0.12; pb.spread = 62.0; pb.inherit_velocity_ratio = 0.0
	sonneuse = Sonneuse.new(); add_child(sonneuse); sonneuse.preparer(self, 4); tous.append(sonneuse)
	veille.preparer(self); add_child(formes); formes.preparer(self); add_child(duel); duel.preparer(self); add_child(marques); marques.preparer(self)
	var c := CanvasLayer.new(); c.layer = 3; add_child(c); barre = Control.new(); barre.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); barre.position.y = -150; barre.scale = Vector2.ONE * 1.9; barre.draw.connect(_dessiner); c.add_child(barre)
func chauffer(cam: Camera3D) -> void:                                      # derrière le rideau : un Éteint, une traînée, un impact, une vague, tout ce qu'on verra au premier coup
	var o := Vector3(0, 60, 100); cam.look_at_from_position(o + Vector3(0, 0, 6), o); var e: Eteint = tous[0]; e.visible = true; e.global_position = o; e.hampe.global_position = o; e.hampe.visible = true; e.lueur.visible = true; e.lueur.global_position = o; e.fumee.restart(); e.fumee.emitting = true; e.or_.restart(); e.or_.emitting = true; e._p("revenu", 0.5)
	vague.global_position = o; vague.visible = true; mheurt[0].global_position = o; mheurt[0].visible = true; anneau.global_position = o + Vector3.DOWN; anneau.visible = true; braises.global_position = o; braises.restart(); braises.emitting = true; TraitFeu.peindre(self, m, TraitFeu.courbe(o, o + Vector3.UP, o + Vector3.RIGHT, o + Vector3(1, 1, 0)), Vector3.INF, cam.global_position, 0.4, 0.05, 0.05, 0.2, 0.1); var b := j.charger(m)
	marques.annoncer(o, Vector3.RIGHT, o, 0.5, 1.0, 1.45, 4.0); marques.fendre(o, Vector3.RIGHT, o, 1.45); marques.arc_froid(o, 0.0, 2.0); marques.rosace_(e, 1); premier.visible = true; premier.global_position = o + Vector3.LEFT
	var fo := formes.chauffer(o + Vector3(0.4, 0, 0)); for i in 5: await get_tree().process_frame
	for x in fo: x.visible = false
	formes.vagues[0].visible = false
	marques.effacer(); premier.ranger(); b.queue_free(); e._p("revenu", 0.0); e.ranger(); vague.visible = false; mheurt[0].visible = false; anneau.visible = false; braises.emitting = false; jeton = null; pause = 1.5
func appeler(n: int, vite := false) -> void:                                             # un feu vient d'être rallumé : ceux qui ont froid le voient de loin
	var k: int = jeu._nb(); if not vite: jeu.ui.forme(Formes.RANGS[k], Formes.NOMS[k], "Le feu te rend une forme"); jeu.so.jouer("degaine", 0.7); jeu.so.jouer("clac", 0.5, 0.8)
	formes.souffle = Formes.PLEIN
	if not faits.has(n): a_faire[n] = [NOMBRE[k - 1], 2.6]
func actif() -> bool: return lieu >= 0
func _trouver(centre: Vector3, r0: float, a0: float, i: int) -> Vector3:        # une place au sol, dégagée, visible du veilleur
	var a: float = a0 + [0.9, -0.9, 1.7, -1.7, 2.5, -2.5, 0.4, -0.4, 3.1, 1.3][i % 10] + (i / 10) * 0.17; var p := centre + Vector3(sin(a), 0, cos(a)) * (r0 + (i / 10) * 1.1); var s := j._rayon(p + Vector3.UP * 3.5, p + Vector3.DOWN * 5.0, 1)
	if not s or (s.position as Vector3).y < Monde.MER + 0.1 or (s.normal as Vector3).y < 0.75 or absf(s.position.y - j.global_position.y) > 1.5 or (s.position as Vector3).distance_to(j.global_position) < 3.4: return Vector3.INF
	if tous.any(func(e: Eteint) -> bool: return e.etat != "loin" and e.global_position.distance_to(s.position) < 2.4): return Vector3.INF
	if j._rayon((s.position as Vector3) + Vector3.UP * 0.8, j.global_position + Vector3.UP * 1.0, 3): return Vector3.INF
	return s.position
const ROLES := [[0], [1, 2], [1, 2], [1, 2, 3], [2, 3, 2]]                # qui vient à chaque feu : 0 un égaré, 1 le Frileux, 2 le Faucheur, 3 l'Ancien
func _lever(n: int) -> void:
	if n != garde_n: pvs = []; roles = []                                  # la chaleur gardée appartient à un feu, pas au suivant
	if jeu._nb() >= 3 and not faits.has(6) and sonneuse.etat == "loin":      # au troisième feu, ce n'est pas un égaré qui vient : c'est elle
		var aj := atan2(-j.cam.global_basis.z.x, -j.cam.global_basis.z.z)
		for i in 60:
			var q := _trouver(j.global_position, 7.4, aj + (0.0 if i < 30 else PI), i % 30); if q == Vector3.INF: continue
			lieu = n; pause = 1.4; a_faire[n][0] = 1; sonneuse.chaud = 0.0; pvs = []; roles = []; sonneuse.arriver(q); return
		a_faire[n][1] = 1.0; return
	var dispo := tous.filter(func(x: Eteint) -> bool: return x.etat == "loin" and not x.maitre and x.grand < 1.5).size(); if dispo < int(a_faire[n][0]): a_faire[n][1] = 0.6; return      # les précédents n'ont pas fini de partir
	lieu = n; pause = 1.6; var f: Vector3 = jeu.feux[n].global_position; var k := 0; var a0 := atan2(j.global_position.x - f.x, j.global_position.z - f.z)
	for i in 80:                                                           # d'abord autour du feu, sinon autour du veilleur
		if k >= int(a_faire[n][0]): break
		var p := _trouver(f, 6.0, a0, i) if i < 40 else _trouver(j.global_position, 4.6, a0, i - 40); if p == Vector3.INF: continue
		var e: Eteint = tous.filter(func(x: Eteint) -> bool: return x.etat == "loin" and not x.maitre and x.grand < 1.5)[0]; var ro: Array = ROLES[clampi(jeu._nb() - 1, 0, 4)]; e.habiller(roles[k] if k < roles.size() else ro[k % ro.size()]); e.pv = pvs[k] if k < pvs.size() else e.pvm; e.chaud = 0.0; e.naitre(p); e.eleve = k == 0 and not jeu.vus.has("lecon"); e.lent = 0.75 if e.eleve else 1.0; k += 1
	if k == 0: lieu = -1; a_faire[n][1] = 3.0; if jeu.test: print("COMBAT aucune place, feu ", n, " ", j.global_position, " ", j.etat)
	if k == 0: return
	pvs = []; roles = []; a_faire[n][0] = k; j.arme = maxf(j.arme, 2.0); jeu.so.effacer(3.0, 1.0)
	_conseils()
func _conseils() -> void:                                                  # les gestes de base une fois, puis la forme que ce feu vient d'apprendre
	var k: int = jeu._nb()
	if not jeu.vus.has("frappe_dit"): jeu.vus["frappe_dit"] = true; await jeu.ui.conseiller(["Ne les tue pas : réchauffe-les"], 3.0); if lieu >= 0 and not retenu and not jeu.vus.has("lecon"): await jeu.ui.conseiller(["#frappe", "frapper", "#roule", "esquiver"], 5.0)
	if lieu >= 0 and lieu < 5 and not formes.dit.has(k): formes.dit[k] = true; await jeu.ui.conseiller(Formes.CONSEILS[k], 8.0)
	if lieu >= 0 and k >= 2 and not jeu.vus.has("contre_dit"): jeu.vus["contre_dit"] = true; await jeu.ui.conseiller(["#frappe", "pile quand son arme brille : le contrer"], 8.0)
	if lieu >= 0 and k >= 3 and not jeu.vus.has("serre_dit"): jeu.vus["serre_dit"] = true; jeu.ui.conseiller(["#frappe", "garder appuyé, puis lâcher : la grande roue"], 7.0)
var formes := Formes.new(); var duel := Duel.new(); var veille := Veille.new(); var marques := Marques.new()
var garde_n := -1; var roles: Array = []; var pvs: Array = []                                                       # la chaleur déjà reçue par ceux qui reviennent
func rapprocher(e: Eteint) -> void:                                        # coincé ou trop loin : il se défait en fumée et resurgit près du veilleur
	rendre(e)
	for i in 40: var p := _trouver(j.global_position, 4.6, e.cap + PI, i); if p != Vector3.INF: e.naitre(p); return
func _foyer(n: int) -> Vector3: return jeu.lanterne.global_position if n == 5 else jeu.feux[n].global_position
func au_sommet() -> bool: return j.global_position.y > m.sommet.y - 1.0 and Vector2(j.global_position.x - m.sommet.x, j.global_position.z - m.sommet.z).length() < 6.4
func _tour(dt: float, ici: bool) -> void:                                  # le premier de tous attend là-haut, adossé à la grande lanterne
	repit = maxf(0.0, repit - dt)
	if jeu._nb() < 5 or jeu.fini: return
	if faits.has(5):
		if premier.etat == "loin" and j.global_position.distance_to(m.sommet) < 75.0: premier.rester(m.sommet + Vector3(0, 0.02, 4.25), jeu.lanterne.global_position)
		return
	if premier.etat == "loin" and j.global_position.distance_to(m.sommet) < 75.0: _asseoir()
	elif premier.etat == "veille" and ici and lieu < 0 and repit <= 0.0 and au_sommet() and j.etat in ["sol", "roule", "frappe"]:
		if j.combats: lieu = 5; pause = 2.4; premier.lever(); duel.entree(); j.arme = maxf(j.arme, 3.0); jeu.so.jouer("eteint", 1.1, 0.8); jeu.so.effacer(4.0, 1.5)
		else: premier.plier(true); jeu.ui.dire(DIT[2], 4.0)
	if lieu == 5:
		chute_t = chute_t + dt if not au_sommet() and j.global_position.y < m.sommet.y + 7.0 or j.global_position.distance_to(m.sommet) > 22.0 else 0.0
		if chute_t > 2.6: chute_t = 0.0; lieu = -1; jeton = null; repit = 1.0; _asseoir()
func _asseoir() -> void: premier.asseoir(m.sommet + Vector3(0, 0.02, 4.25), 0.0)
func colere() -> void: duel.tempete()
var encore := 0
func souffle_(e: Eteint, rappel := false) -> void:
	if not rappel: encore = 1 if e.colere and faits.has(6) else 0            # dans la tempête, il se souvient de la Sonneuse : son souffle revient une seconde fois, en mesure
	if e.colere and faits.has(6): jeu.so.jouer("glas", 0.55, 0.944 if not rappel else 1.06, 0.0)
	vague.global_position = e.global_position + Vector3.UP * 0.36; vague_t = 0.0; vague_ok = false; vague.visible = true; (vague.material_override as ShaderMaterial).set_shader_parameter("graine", randf() * 9.0); _ronde(e.global_position, 3.4); jeu.so.jouer("vague", 1.1, 1.0, 0.0); j.secousse = maxf(j.secousse, 0.7); Touches.vibrer(0.5, 1.0, 0.3)
	if not jeu.vus.has("vague_dit"): jeu.vus["vague_dit"] = true; jeu.ui.conseiller(["#saute", "sauter par-dessus le souffle"], 5.0)
func _souffle(dt: float) -> void:
	if encore > 0 and vague_t > Sonneuse.PERIODE / 0.95 and lieu == 5 and premier.vivant() and not mort: encore = 0; souffle_(premier, true)
	if vague_t > 1.0: vague.visible = false; return
	vague_t += dt / 0.95; var ray := lerpf(0.9, 7.6, vague_t); vague.scale = Vector3(ray, 0.72, ray); (vague.material_override as ShaderMaterial).set_shader_parameter("age", vague_t); (vague.material_override as ShaderMaterial).set_shader_parameter("tour", 14.0 + ray * 6.0)
	var v := j.global_position - vague.global_position; var h := v.y + 0.36; v.y = 0.0
	if not vague_ok and lieu == 5 and premier.vivant() and absf(v.length() - ray) < 0.45 and h > -0.8 and h < 0.45: vague_ok = true; blesser(premier)
func rendre(e: Eteint) -> void: if jeton == e: jeton = null; pause = randf_range(0.55, 1.25)
func ecart(e: Eteint) -> Vector3:
	var v := Vector3.ZERO
	for o in tous: if o != e and o.etat != "loin": var d := e.global_position - o.global_position; d.y = 0.0; var l := maxf(d.length(), 0.05); if l < 2.4: v += d / l * (2.4 - l) * 2.2
	return v
func _process(dt: float) -> void:
	if not jeu.pret: return
	var ici: bool = jeu.etat == "jeu" and not mort; presse_t += dt; if Input.is_action_just_pressed("frappe"): presse_av = presse_t; presse_t = 0.0
	_tour(dt, ici); _souffle(dt); veille.avancer(dt, ici)
	if lieu < 0: contres_n = 0; noue = -9
	if retenu: _suivre_lecon()
	for k in 2: if fau[k].w < 6.5: fau[k].w += dt; RenderingServer.global_shader_parameter_set("fauche%d" % k, fau[k] if fau[k].w < 6.0 else Vector4(0, 0, 0, 99))
	for n in a_faire.keys():
		if lieu >= 0 or not ici or not j.combats: break
		var d: float = (jeu.feux[n].global_position as Vector3).distance_to(j.global_position); if d < 15.0 and j.etat in ["sol", "roule", "frappe"]: a_faire[n][1] -= dt; if float(a_faire[n][1]) <= 0.0: _lever(n)
	j.ennemis.clear(); var reste := 0
	for e in tous:
		if e.etat == "loin": continue
		e.avancer(dt if ici or e.etat in ["fin", "veille", "genoux", "recoit", "debout", "part"] else 0.0); if e.vivant() or e.etat in ["nait", "leve", "tempete", "felure", "arrive"]: reste += 1
		if e.vivant(): j.ennemis.append(e.global_position)
	if lieu >= 0 and not j.combats: for e in tous: if e.etat != "fin" and not (e.maitre and e.etat == "genoux"): e.ranger()
	if lieu >= 0:
		calme = 0.0; var fl := _foyer(lieu)
		if reste == 0 and not j.combats: lieu = -1; jeton = null
		elif reste == 0 and not mort: _fini()
		elif lieu < 5 and fl.distance_to(j.global_position) > 38.0:                         # il s'est envolé : ils se rassoient dans l'ombre et attendront
			pvs = tous.filter(func(x: Eteint) -> bool: return x.vivant()).map(func(x: Eteint) -> float: return x.pv); roles = tous.filter(func(x: Eteint) -> bool: return x.vivant()).map(func(x: Eteint) -> int: return x.genre); a_faire[lieu][0] = maxi(1, pvs.size()); garde_n = lieu
			for e in tous: if e.etat != "fin": e.ranger()
			a_faire[lieu][1] = 1.5; lieu = -1; jeton = null
		else:
			pause -= dt; if jeton == null and pause <= 0.0 and ici and j.actif:
				var mieux: Eteint = null
				var oeil := get_viewport().get_camera_3d(); var vu := false
				for e in tous:                                                 # celui qu'on voit frappe d'abord
					if e.etat != "guette" or e.repos > 0.0: continue
					var la: bool = oeil == null or oeil.is_position_in_frustum(e.milieu())
					if mieux == null or la and not vu or la == vu and e.repos < mieux.repos: mieux = e; vu = la
				if mieux and not vu and mieux.grand < 1.5 and not mieux.maitre: dos_t += dt; if dos_t < 1.0: mieux = null      # personne à l'image : encore une seconde pour se retourner
				if mieux: jeton = mieux; dos_t = 0.0; mieux.attaquer()
	else:
		calme += dt; if calme > 2.0 and vie < VIE: vie = minf(VIE, vie + dt * 0.7)
	if lieu == 5 and not mort and duel.dessus() and (j.etat in ["sol", "roule", "forme", "frappe", "touche", "serre"] or j.etat == "air" and j.global_position.y < m.sommet.y + 5.0):      # là-haut, une esquive ou un coup ne jette jamais dans le vide
		var bo := Vector2(j.global_position.x - m.sommet.x, j.global_position.z - m.sommet.z); if bo.length() > 5.7: bo = bo.normalized() * 5.7; j.global_position.x = m.sommet.x + bo.x; j.global_position.z = m.sommet.z + bo.y
	jeu.so.but[6] = 1.0 if lieu >= 0 and pause < 2.3 and not mort and not veille.pose else 0.0
	jeu.so.but[7] = (1.0 if sonneuse.colere else 0.78) if lieu >= 0 and not mort and sonneuse.etat not in ["loin", "fin"] else 0.0      # sa musique à elle : des cloches qui changent de rang
	melee = move_toward(melee, (0.0 if veille.pose and lieu < 5 else 1.0) if lieu >= 0 else 0.0, dt * 1.6); RenderingServer.global_shader_parameter_set("melee", melee); j.melee = melee
	barre_a = move_toward(barre_a, 1.0 if (lieu >= 0 or vie < VIE or formes.montre > 0.0) and jeu.etat == "jeu" and not veille.pose and sonneuse.etat != "arrive" and premier.etat != "leve" else 0.0, dt * 3.0); barre.modulate.a = 0.0 if formes.n in [1, 5, 6] and formes.oeil.current else barre_a; jeu.ui.hausser(smoothstep(0.0, 0.6, barre_a)); secoue_b = maxf(0.0, secoue_b - dt * 2.5); if barre_a > 0.0: barre.queue_redraw()
func _fini() -> void:
	var n := lieu; lieu = -1; jeton = null; if n == 5: jeu.ui.dire(DIT[2], 4.0); return
	faits[n] = true; a_faire.erase(n); if sonneuse.etat == "fin": faits[6] = true; sonneuse.adieu(); jeu._sauver(); return
	if veille.paix: veille.dire(MOTS[jeu._nb() - 1])
	else: jeu.ui.dire(MOTS[jeu._nb() - 1], 4.5)
	jeu._sauver()
func masque_casse(e: Eteint, p: Vector3, n: int) -> void:                 # le bois du masque cède : un craquement sec, et des braises à la place du sang
	jeu.so.jouer("craque", 1.1, 1.25 - 0.10 * n, 0.0); jeu.so.jouer("clac", 0.7, 0.7)
	if n == 4: jeu.so.taire(0.05); jeu.so.jouer("masque", 1.0, 1.0, 0.0); jeu.so.effacer(18.0, 1.4); _geler(0.22)      # trois fêlures dans l'image arrêtée, puis il tombe
	_heurt(p, 0.9 + 0.35 * n, randf() * TAU); _gerbe(p, Vector3(sin(e.cap), 0.25, cos(e.cap)).normalized()); j.secousse = maxf(j.secousse, 0.25 + 0.10 * n); Touches.vibrer(0.3, 0.6, 0.15)
func apaise(e: Eteint) -> void: vie = minf(VIE, vie + 1.0); dernier = e; Touches.vibrer(0.5, 0.2, 0.5)
var presse_t := 9.0; var presse_av := 9.0                                  # depuis quand il a frappé, et combien de temps après le coup d'avant : marteler le bouton ne pare rien
func signal_(e: Eteint) -> void:                                           # un éclat au bout de la hampe : c'est maintenant qu'on peut contrer
	_heurt(e.lueur.global_position, 0.85, randf() * TAU); jeu.so.jouer("signal", 0.8, 1.0, 0.0); _retenir(e); var oe := get_viewport().get_camera_3d()
	if oe and not oe.is_position_in_frustum(e.milieu()):                   # il est hors de l'image : la lanterne prévient, une langue de feu file au ras du sol vers lui
		var a := j.global_position + Vector3.UP * 0.25; var d := e.global_position - j.global_position; d.y = 0.0; d = d.normalized(); var c := Vector3.UP.cross(d) * 0.5; TraitFeu.peindre(self, m, TraitFeu.courbe(a + d * 0.5, a + d * 1.2 + c, a + d * 2.1 - c, a + d * 3.0), Vector3.INF, oe.global_position, 0.30, 0.16, 0.10, 0.35, 0.15)
var dos_t := 0.0
func _souffler_conseil(d: float) -> void:
	if int(jeu.vus.get("contres", 0)) >= 3: return
	jeu.vus["contres"] = int(jeu.vus.get("contres", 0)) + 1; if d > 0.0: await get_tree().create_timer(d, false).timeout
	if tous.any(func(x: Eteint) -> bool: return x.etat == "brise"): jeu.ui.conseiller(["#forme", "Dernière Ronde"], 2.3)
func _contrer(e: Eteint) -> bool:                                         # frapper pile quand il frappe : les deux hampes se heurtent et la sienne s'ouvre
	if e.etat != "frappe" or e.geste == "e_souffle" or not e.repond and (presse_t > (0.38 if jeu.opt["doux"] else 0.27) or presse_av < 0.33) or not j.actif or j.etat not in ["sol", "frappe", "serre"]: return false
	var v := e.global_position - j.global_position; v.y = 0.0; v = v.normalized() if v.length() > 0.05 else j.regard; var p := j.global_position + v * 1.0 + Vector3.UP * 1.35; presse_t = 9.0; j.regard = v; j.intouchable = maxf(j.intouchable, 0.6)
	contres_n += 1; var tiers := contres_n >= 3; var lie := not tiers and noue != lieu and not e is Sonneuse and j.is_on_floor(); _appris(e); var cote := Vector3.UP.cross(v)
	if not lie: e.briser(v, 4.8 if tiers else 0.0)
	marques.rosace_(e, contres_n); if tiers: contres_n = 0
	formes.gagner(0.5 if not tiers else 1.0); _heurt(p, 2.9, randf() * TAU, Vector3.UP + cote); _heurt(p, 2.3, randf() * TAU, Vector3.UP - cote); _gerbe(p, Vector3.UP * 0.4 + v * 0.6); _ronde(j.global_position + v * 0.9, 2.4)
	if tiers: jeu.so.jouer("parade3", 1.0, 1.0, 0.0)
	else: jeu.so.jouer("parade", 1.35, [1.0, 1.0, 1.122][contres_n], 0.02); jeu.so.jouer("choc", 0.6, 1.2)
	jeu.so.effacer(13.0, 0.75); Touches.vibrer(0.8, 0.9, 0.20); j.secousse = maxf(j.secousse, 0.75); j.pousser(-9.0, 3.0)
	if tiers: _ouvrir(e, p); return true
	if lie: _nouer(e, v)
	else: _geler(0.15)
	_souffler_conseil(0.7 if lie else 0.0)
	return true
# ---- Le Nœud : au premier contre d'une rencontre, les deux crosses se prennent. Seuls les deux corps s'arrêtent ; le vent, la cape et les braises continuent.
var noue := -9
func _nouer(e: Eteint, v: Vector3) -> void:
	noue = lieu; j.lier(v); e.lier(j.global_position + v * 1.46 * e.scale.x, v); jeton = e; jeu.so.jouer("tension", 0.8, 1.0, 0.0)
	var p := j.global_position + v * 0.74 + Vector3.UP * 1.46; var k := 0.0; var de := Time.get_ticks_msec()
	while j.etat == "lien" and j.lien_t < 0.49 and e.etat == "lien" and Time.get_ticks_msec() - de < 2500:
		if jeu.etat != "jeu": de = Time.get_ticks_msec()
		k -= get_process_delta_time(); if k <= 0.0 and jeu.etat == "jeu": k = 0.07; _gerbe(p, (Vector3.UP * 0.7 - v + Vector3.UP.cross(v) * randf_range(-0.8, 0.8)).normalized()); Touches.vibrer(0.35, 0.15, 0.08); j.secousse = maxf(j.secousse, 0.20)
		await get_tree().process_frame
	if e.etat != "lien": return
	e.briser(v); _heurt(p, 2.6, randf() * TAU, Vector3.UP.cross(v) + Vector3.UP * 0.5); _ronde(j.global_position + v * 0.6, 3.0); _gerbe(p, v); jeu.so.jouer("choc", 0.9, 0.9); j.secousse = maxf(j.secousse, 0.6); j.pousser(8.0, 2.0); Touches.vibrer(0.6, 0.9, 0.16); _geler(0.06)
# ---- La première leçon : l'arme brille, le monde retient son souffle, la touche s'affiche seule. Une réussite ou trois essais, et cela ne revient plus.
var retenu := false; var essais := 0
func _temps() -> float: return 0.30 if retenu else 1.0
func _retenir(e: Eteint) -> void:
	if not e.eleve or jeu.vus.has("lecon") or gele: return
	essais += 1; retenu = true; Engine.time_scale = _temps(); presse_t = 9.0; jeu.ui.conseiller(["#frappe"], 1.2); jeu.so.jouer("inspire", 0.5, 1.5, 0.0); if essais >= 3: jeu.vus["lecon"] = true
func relacher() -> void: if retenu: retenu = false; Engine.time_scale = 1.0
func _suivre_lecon() -> void:
	var e: Eteint = null; for x in tous: if x.eleve and x.etat == "frappe" and not x.fait: e = x
	if e == null or mort: relacher(); return
	if presse_t < 0.1: e.lent = 2.0; e.repond = true; relacher()          # il a répondu : tout repart, plus vite, et les deux hampes se rencontrent
	elif j.etat == "roule": relacher()
func _appris(e: Eteint) -> void: if e.eleve: jeu.vus["lecon"] = true; jeu.vus["contre_dit"] = true; relacher(); jeu.ui.conseiller([], 0.0)
func blesser(e: Eteint) -> void:
	if _contrer(e): return
	if not j.encaisser(e.global_position): return
	if jeu.test: print("BLESSE ", e.etat, " ", e.geste, " t %.2f" % e.t, " vie ", vie - 1.0)
	vie -= 0.5 if jeu.opt["doux"] else 1.0; secoue_b = 1.0; jeu.so.jouer("blesse", 0.9); _heurt(j.global_position + Vector3.UP * 1.2, 1.5, 0.6); Touches.vibrer(0.6, 1.0, 0.25); _geler(0.07); j.pousser(randf_range(-5.0, 5.0), 6.0)
	if vie <= 0.0: _tomber()
var contres_n := 0                                                        # contres réussis depuis le début de ce combat
func _ouvrir(e: Eteint, p: Vector3) -> void:                               # le troisième : l'image se fige, puis coule lentement pendant que son arme lui échappe
	jeu.so.jouer("rallume", 0.9, 0.7, 0.0); jeu._impact(p); _heurt(e.milieu(), 4.2 * e.grand, randf() * TAU)
	if not jeu.vus.has("ouvert_dit"): jeu.vus["ouvert_dit"] = true; jeu.ui.conseiller(["#frappe", "trois contres : sa garde est tombée, frappe tant que les crosses brûlent"], 4.5)
	while gele: await get_tree().process_frame
	gele = true; Engine.time_scale = 0.05; await get_tree().create_timer(0.17, true, false, true).timeout
	var de := Time.get_ticks_msec(); var u := 0.0
	while u < 1.0: u = minf(1.0, (Time.get_ticks_msec() - de) / 850.0); Engine.time_scale = lerpf(0.26, 1.0, smoothstep(0.55, 1.0, u)); await get_tree().process_frame      # du temps réel : même durée quelle que soit la machine
	Engine.time_scale = 1.0; gele = false
func bruler(ou: Vector3) -> bool:                                         # le feu froid mord moitié moins qu'un coup
	if not j.encaisser(ou): return false
	if jeu.test: print("BLESSE feu froid vie ", vie - 0.5)
	vie -= 0.25 if jeu.opt["doux"] else 0.5; secoue_b = 1.0; jeu.so.jouer("blesse", 0.7, 1.1); jeu.so.jouer("eteint", 0.5, 1.5); Touches.vibrer(0.5, 0.5, 0.2); if vie <= 0.0: _tomber()
	return true
func _tomber() -> void:                                                    # sa lanterne s'éteint : il se réveille près du feu, et eux gardent la chaleur reçue
	var n := lieu; mort = true; j.actif = false; j.anim = ""; j.jouer("e_fin", 1.0, 0.1); j.geste = 9.0; jeu.ui.rideau_nu(); jeu.ui.fondu(jeu.ui.voile, 1.0, 1.1); await get_tree().create_timer(1.3, false).timeout
	var garde := tous.map(func(e: Eteint) -> float: return e.pv if e.vivant() else 0.0); roles = tous.filter(func(e: Eteint) -> bool: return e.vivant() and e.pv > 0.0).map(func(e: Eteint) -> int: return e.genre); if n == 5: roles = []
	for e in tous: e.ranger()
	lieu = -1; jeton = null; if n == 5: repit = 3.5; _asseoir()
	elif n >= 0: pvs = garde.filter(func(x: float) -> bool: return x > 0.0); a_faire[n] = [pvs.size(), 5.0]; garde_n = n
	var f := _foyer(maxi(n, 0)); var d := j.global_position - f; d.y = 0.0; d = d.normalized() if d.length() > 0.2 else Vector3.BACK; var p := f + d * (3.4 if n != 5 else 4.6); var s := j._rayon(p + Vector3.UP * 3.0, p + Vector3.DOWN * 5.0, 1); if s: p = s.position
	j.global_position = p + Vector3.UP * 0.05; j.velocity = Vector3.ZERO; j.regard = -d; j.lacet = atan2(d.x, d.z); j.reset_physics_interpolation(); j.geste = 0.0; j.etat = "sol"; j.anim = ""; j.arme = 0.0; vie = VIE; await get_tree().create_timer(0.5, false).timeout
	jeu.ui.fondu(jeu.ui.voile, 0.0, 1.4); jeu.ui.dire("« Le feu, lui, ne s'est pas éteint. »" if n != 5 else "« Tu vois bien. Tout finit par s'éteindre. »", 3.5); j.actif = true; mort = false
	chutes = chutes + 1 if n == chute_n else 1; chute_n = n
	if chutes >= 2 and not jeu.opt["doux"] and not jeu.vus.has("doux_dit"):      # deux fois au même endroit : on dit une fois que c'est réglable, on ne change rien à sa place
		jeu.vus["doux_dit"] = true; await get_tree().create_timer(5.5, false).timeout; jeu.ui.conseiller(["#pause", "puis Combats : Doux. Plus de temps pour parer"], 6.0)
var chutes := 0; var chute_n := -9
# ---- Ce que fait un coup
func _arc(n: int) -> void:
	var b := Basis(Vector3.UP, atan2(j.regard.x, j.regard.z)); var o := j.global_position; var oeil := j.cam.global_position; var l := [PackedVector3Array(), PackedVector3Array()]
	var np := 30 if n < 5 else 40 * (n - 4)
	for i in np + 1:
		var u := i / float(np)
		for k in 2:
			var ray: float = [2.05, 2.45][k]; var p := Vector3.ZERO
			match n:
				1: var a := lerpf(-2.1, 2.0, u); p = Vector3(sin(a) * ray, 1.06 + 0.16 * sin(a) + 0.12 * k, cos(a) * ray)
				2: var a := lerpf(1.75, -1.9, u); p = Vector3(sin(a) * ray, lerpf(0.35, 2.15, smoothstep(0.1, 0.95, u)) + 0.10 * k, cos(a) * ray)
				5, 6: var a := -2.2 + u * TAU * (n - 4) * 0.98; var ry := ray * (1.18 + 0.42 * u * (n - 5)) + 0.25 * u; p = Vector3(sin(a) * ry, 1.0 + 0.10 * sin(a * 2.0) + 0.10 * k + 0.35 * u * (n - 5), cos(a) * ry)
				3: var a := lerpf(2.7, -0.42, u); p = Vector3(-0.10 + 0.16 * u + 0.12 * k, 1.05 + sin(a) * ray, 0.25 + cos(a) * ray)
			l[k].append(o + b * p)
	TraitFeu.peindre(self, m, l[0], o + Vector3.UP * (1.0 if n != 2 else 1.2), oeil, 1.15 if n < 3 else 1.45, 0.045, 0.07, 0.30, 0.15); TraitFeu.peindre(self, m, l[1], o + Vector3.UP, oeil, 0.30, 0.06, 0.03, 0.22, 0.1)
var fau: Array[Vector4] = [Vector4(0, 0, 0, 99), Vector4(0, 0, 0, 99)]; var fau_i := 0
func _faucher(_n: int) -> void:                                           # l'herbe garde la trace de la hampe : l'arc coupé rougeoie, puis repousse
	fau[fau_i] = Vector4(j.global_position.x, j.global_position.z, atan2(j.regard.x, j.regard.z), 0.0); fau_i = 1 - fau_i
func _frappe(n: int) -> void:
	_faucher(n)
	if n != 4 and n != 7: _arc(n)
	var o := j.global_position; var vus := 0
	if n >= 3:
		var p := o + j.regard * (1.5 if n == 3 else 0.35); var s := j._rayon(p + Vector3.UP * 1.0, p + Vector3.DOWN * 1.5, 1); if s: p = s.position
		if n >= 5: p = o + Vector3.UP * 0.05
		_ronde(p, {3: 2.9, 4: 4.2, 5: 3.9, 6: 3.6, 7: 6.2}[n]); _gerbe(p + Vector3.UP * 0.2, Vector3.UP); j.secousse = maxf(j.secousse, 0.55 if n in [3, 5, 6] else 0.8); jeu.so.jouer("frappe_sol", 0.9 if n in [3, 5, 6] else 1.2); if n == 7: jeu.so.jouer("vague", 0.7, 1.25); Touches.vibrer(0.4, 0.8, 0.18)
	for e in tous:
		if not e.vivant(): continue
		var v := e.global_position - o; var h := v.y; v.y = 0.0; var d := v.length(); var ang := absf(j.regard.signed_angle_to(v, Vector3.UP)) if d > 0.05 else 0.0
		var ok: bool = {1: d < 2.9 and ang < 1.75, 2: d < 2.9 and ang < 1.6, 3: d < 3.1 and ang < 0.75, 4: d < 3.9, 5: d < 3.7, 6: d < 3.7, 7: d < 5.8}[n] and absf(h) < 1.8
		if ok: vus += 1; formes.gagner(0.34 if n < 3 else 0.5); e.toucher(n, v.normalized() if d > 0.05 else j.regard); _heurt(e.milieu() - v.normalized() * 0.25, 1.9 if n < 3 else 2.7, randf() * TAU, _fil(n, v.normalized() if d > 0.05 else j.regard)); _gerbe(e.milieu(), v.normalized())
	if vus > 0:
		jeu.so.jouer("choc", 0.9 if n < 3 else 1.15, [1.0, 1.0, 1.08, 0.82, 0.80, 0.86, 0.86, 0.72][n]); if n >= 3: jeu.so.jouer("frappe_sol", 0.45, 1.3); jeu.so.effacer(5.0, 0.25)
		Touches.vibrer(0.4, 0.7 + 0.1 * mini(n, 3), 0.12); j.secousse = maxf(j.secousse, 0.38 + 0.12 * mini(n, 4)); _geler(0.080 if n < 3 else 0.130); var pp: Vector2 = {1: Vector2(-6.0, -0.8), 2: Vector2(6.0, 0.8), 3: Vector2(1.5, -8.0), 4: Vector2(0.0, -9.0), 5: Vector2(-8.0, 0.0), 6: Vector2(-9.0, 0.0), 7: Vector2(9.0, -3.0)}[n]; j.pousser(pp.x, pp.y)
func choc_ennemi(e: Eteint, g: String) -> void:
	jeu.so.jouer("fouet", 0.7, 0.75); var b := Basis(Vector3.UP, e.cap); var o := e.global_position; var l := PackedVector3Array()
	var gr := e.grand
	for i in 27:
		var u := i / 26.0; var a := lerpf(2.6, -0.4, u) if g == "e_coup" else lerpf(2.0, -2.0, u); l.append(o + b * gr * (Vector3(0.06, 1.1 + sin(a) * 2.0, 0.2 + cos(a) * 2.0) if g == "e_coup" else Vector3(sin(a) * 2.1, 1.05, cos(a) * 2.1)))
	var tr := TraitFeu.peindre(self, m, l, o + Vector3.UP * 1.05, j.cam.global_position, 0.75 * gr, 0.05, 0.05, 0.28, 0.15); (tr.material_override as ShaderMaterial).set_shader_parameter("froid", 1.0)
	if g == "e_balaie" and e is Sonneuse and e.colere: marques.arc_froid(o, e.cap, 2.0 * gr)      # la cloche est fendue : son balayage laisse du feu froid
	if g == "e_coup":
		var p := o + b * Vector3(0.1, 0.1, 1.7) * gr
		if e is Sonneuse:
			if e.cible != Vector3.INF: p = e.cible
			if jeu.test: print("LURET coup cible ", p, " bout ", e.hampe.global_transform * Vector3(0, Tenue.LONG, 0), " corps ", o, " cap ", Vector3(sin(e.cap), 0, cos(e.cap)))
			e.frapper_sol()
		_ronde(p, 1.7 * gr); jeu.so.jouer("frappe_sol", 0.6, 1.15); if gr > 1.5: jeu.so.jouer("dong", 0.8, 0.5); j.secousse = maxf(j.secousse, 0.6)
func _fil(n: int, v: Vector3) -> Vector3:                                 # le sens de la lame au point touché : l'éclat s'étire le long de la coupe
	var c := Vector3.UP.cross(v); return {1: c, 2: (Vector3.UP * 1.1 - c).normalized(), 3: (Vector3.DOWN + c * 0.12).normalized()}.get(n, -c)
func _heurt(p: Vector3, taille: float, a: float, sens := Vector3.ZERO) -> void:
	var n := mheurt[ih]; ih = (ih + 1) % mheurt.size(); n.global_position = p; n.scale = Vector3.ONE * taille; n.visible = true; var ma: ShaderMaterial = n.material_override; ma.set_shader_parameter("graine", a); ma.set_shader_parameter("fil", 0.0 if sens == Vector3.ZERO else 1.0); ma.set_shader_parameter("angle", a if sens == Vector3.ZERO else atan2(sens.dot(jeu.oeil_().y), sens.dot(jeu.oeil_().x)) + randf_range(-0.14, 0.14)); var t := create_tween(); t.tween_method(func(x: float) -> void: ma.set_shader_parameter("age", x), 0.0, 1.0, 0.20); t.tween_callback(func() -> void: n.visible = false)
func _ronde(p: Vector3, r: float) -> void:
	anneau.global_position = p + Vector3.UP * 0.12; anneau.scale = Vector3(r, 1, r); anneau.visible = true; var ma: ShaderMaterial = anneau.material_override; ma.set_shader_parameter("graine", randf() * 9.0); var t := create_tween(); t.tween_method(func(x: float) -> void: ma.set_shader_parameter("age", x), 0.12, 1.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); t.tween_callback(func() -> void: anneau.visible = false)
func _gerbe(p: Vector3, d: Vector3) -> void: var h := Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT; braises.global_transform = Transform3D(Basis.looking_at(-d, h) * Basis(Vector3.RIGHT, -PI * 0.5 + 1.05), p) if absf(d.y) < 0.95 else Transform3D(Basis(), p); braises.restart(); braises.emitting = true
func _geler(d: float) -> void:                                            # le temps retient son souffle au moment du choc
	if gele: return
	gele = true; Engine.time_scale = 0.05; await get_tree().create_timer(d, true, false, true).timeout; Engine.time_scale = _temps(); gele = false
func _dessiner() -> void:
	if formes.nb() > 0:                                                    # la réserve de souffle : trois petites crosses qui s'embrasent
		for i in int(Formes.PLEIN):
			var x := (i - 1) * 30.0 + formes.refus * sin(formes.refus * 40.0) * 6.0; var a := clampf(formes.souffle - i, 0.0, 1.0); var l := PackedVector2Array()
			for k in 15: var u := k / 14.0; l.append(Vector2(x, 42.0) + (Vector2(-5.0, 12.0 - 30.0 * u) if u < 0.3 else Vector2(1.0, 0.0) + Vector2(cos(PI + (u - 0.3) * 6.2), sin(PI + (u - 0.3) * 6.2)) * 7.0 * exp(-(u - 0.3) * 0.9)))
			barre.draw_polyline(l, Color(0.08, 0.06, 0.12, 0.60), 6.5, true); if a > 0.02: barre.draw_polyline(l.slice(0, maxi(2, int(ceilf(15 * a)))), Color("ffb04a") if a >= 1.0 else Color("c9562c"), 3.2 if a >= 1.0 else 2.4, true)
	for i in VIE:
		var x := (i - (VIE - 1) * 0.5) * 34.0 + secoue_b * sin(i * 5.0 + secoue_b * 40.0) * 5.0; var a := clampf(vie - i, 0.0, 1.0); var pts := PackedVector2Array(); var bat := 1.0 + 0.06 * sin(Time.get_ticks_msec() * 0.006 + i * 1.3)
		for k in 17: var u := k / 16.0 * TAU; var r := 9.0; var y := -cos(u); pts.append(Vector2(x + sin(u) * r * (0.55 + 0.45 * smoothstep(-1.0, 0.5, y)) * (1.0 if y > -0.9 else 0.3), y * r * (1.0 if y > 0.0 else 1.85 * bat)))
		barre.draw_colored_polygon(pts, Color(0.08, 0.06, 0.12, 0.55)); if a <= 0.02: continue
		var p2 := PackedVector2Array(); for q in pts: p2.append(Vector2(x, 3.0) + (q - Vector2(x, 3.0)) * 0.80 * sqrt(a))
		barre.draw_colored_polygon(p2, Color("ff8a3c").lerp(Color("ffd27a"), a * 0.4)); var p3 := PackedVector2Array(); for q in pts: p3.append(Vector2(x, 5.0) + (q - Vector2(x, 5.0)) * 0.42 * sqrt(a))
		barre.draw_colored_polygon(p3, Color("fff0c4"))
