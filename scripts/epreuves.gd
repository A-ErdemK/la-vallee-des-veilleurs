class_name Epreuves extends Node3D
## Aucun feu ne se gagne comme le précédent : les barques perdues du lac, les cloches qui font taire le vent, les pierres qui chantent, la braise qu'il faut porter.
const AVIS := [[], ["Trois barques se sont perdues sur le lac"], ["#frappe", "sonner les trois cloches ensemble : le vent se taira"], ["#frappe", "répondre aux pierres, dans l'ordre où elles chantent"], ["Trop froid pour ta lanterne : une braise veille au carrefour"]]
const REFUS := ["", "Le foyer est trempé", "Le vent souffle la flamme", "Le foyer attend son chant", "Le foyer est trop froid"]
const AIR := [0, 2, 1, 3]; const NOTES := [1.0, 1.189, 1.335, 1.498]      # la mineure pentatonique du jeu : ré, fa, sol, la
const BOLS := [Vector2(4.5, -13.0), Vector2(20.5, -34.5), Vector2(32.5, -50.5)]
var jeu: Node; var m: Monde; var j: Joueur; var faite: Array = [true, false, false, false, false]; var t := 0.0; var dit := {}; var gong := 0.0
var barques: Array[Node3D] = []; var b_feu := [false, false, false]; var b_lampe: Array[MeshInstance3D] = []; var b_halo: Array[MeshInstance3D] = []; var b_quai := PackedVector3Array(); var eteinte: Material; var vive: Material
var cloches: Array[Node3D] = []; var c_t := [0.0, 0.0, 0.0]; var c_halo: Array[MeshInstance3D] = []; const DUREE := 11.0; var t_vent := 0.0; var souffle_t := 0.0
var pierres := PackedVector3Array(); var p_halo: Array[MeshInstance3D] = []; var p_v := [0.0, 0.0, 0.0, 0.0]; var suite := 0; var chante := -1; var chant_t := 4.0; var repond := 0.0
var bols: Array[MeshInstance3D] = []; var bol_p := PackedVector3Array(); var braise: MeshInstance3D; var portee := 0.0; var lu := OmniLight3D.new(); var lb := OmniLight3D.new(); var pres := false
func preparer(mo: Monde) -> void:
	m = mo; j = jeu.j; process_mode = Node.PROCESS_MODE_PAUSABLE; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; j.frappe_.connect(_frappe); vive = m.shader("lampion", {"bas": -0.98, "haut": -0.16}); eteinte = m.shader("etoffe", {"teinte": Color("8c4a3a"), "genre": 0, "tours": 6.0}); _barques(); _cloches(); _pierres(); _bols()
	lu.light_color = Color("ff9a4c"); lu.omni_range = 8.0; lu.visible = false; add_child(lu)
# ---- Fabriquer
static func _tube(pts: PackedVector3Array, r0: float, r1: float, n := 7) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var nb := pts.size()
	for i in nb:
		var d := (pts[mini(i + 1, nb - 1)] - pts[maxi(i - 1, 0)]).normalized(); var a := d.cross(Vector3.BACK if absf(d.z) < 0.9 else Vector3.UP).normalized(); var b := d.cross(a); var r := lerpf(r0, r1, i / float(nb - 1))
		for k in n + 1:
			var g := k * TAU / n; var o := a * cos(g) + b * sin(g); st.set_normal(o); st.set_color(Color(0.52 + 0.10 * sin(i * 2.7 + k * 1.9), 0.95, 0.0)); st.set_normal(o); st.set_uv(Vector2(k / float(n), i / float(nb - 1))); st.add_vertex(pts[i] + o * r)
	for i in nb - 1:
		for k in n:
			var q := i * (n + 1) + k
			for x in [q, q + n + 1, q + 1, q + 1, q + n + 1, q + n + 2]: st.add_index(x)
	return st.commit()
static func _crosse(h: float, r: float) -> PackedVector3Array:                    # la hampe du veilleur, encore : droite, puis enroulée
	var l := PackedVector3Array(); for i in 6: l.append(Vector3(0.05 * sin(i * 1.3), h * i / 5.0, 0))
	for i in 15: var a := PI - i * 0.30; var k := r * (1.0 - 0.032 * i); l.append(Vector3(r + cos(a) * k, h + sin(a) * k, 0))
	return l
func _halo(par: Node, p: Vector3, taille: float, c := "ff8a3c") -> MeshInstance3D:
	var h := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * taille; h.mesh = q; h.material_override = m.shader("lueur", {"teinte": Color(c), "force": 0.6}); h.cast_shadow = 0; h.visible = false; par.add_child(h); h.position = p; return h
func _flamme(par: Node, p: Vector3, l: float, h: float) -> MeshInstance3D:
	var f := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(l, h); q.center_offset = Vector3(0, h * 0.5, 0); f.mesh = q; f.material_override = m.shader("flamme", {"graine": randf() * 20.0, "prop": l / h}); f.cast_shadow = 0; f.extra_cull_margin = 2.0; f.visible = false; par.add_child(f); f.position = p; return f
func _coque() -> ArrayMesh:                                               # une barque en croissant de lune, vue de côté
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 18; var c := 8
	for i in n + 1:
		var u := i / float(n) * 2.0 - 1.0; var w := 0.62 * pow(maxf(0.0, 1.0 - u * u), 0.62) + 0.015; var bas := -0.16 + 0.62 * pow(absf(u), 2.6); var haut := 0.30 + 0.72 * pow(absf(u), 2.4)
		for k in c + 1: var a := (k / float(c)) * PI; st.set_uv(Vector2(i / float(n), k / float(c))); st.add_vertex(Vector3(-cos(a) * w, lerpf(haut, bas, pow(sin(a), 0.7)), u * 1.75))
	for i in n:
		for k in c:
			var q := i * (c + 1) + k
			for x in [q, q + 1, q + c + 1, q + 1, q + c + 2, q + c + 1]: st.add_index(x)
	st.generate_normals(); return st.commit()
func _pont() -> ArrayMesh:                                                # le plancher, juste au-dessus de l'eau
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 16
	for i in n + 1:
		var u := (i / float(n) * 2.0 - 1.0) * 0.93; var w := 0.60 * pow(maxf(0.0, 1.0 - u * u), 0.62)
		for k in 2: st.set_normal(Vector3.UP); st.set_uv(Vector2(i / float(n), 0.5 + 0.36 * k)); st.add_vertex(Vector3(w * (k * 2 - 1), 0.12 + 0.30 * pow(absf(u), 3.0), u * 1.75))
	for i in n: for x in [0, 1, 2, 1, 3, 2]: st.add_index(i * 2 + x)
	return st.commit()
func _barques() -> void:
	var l: Array = Monde.LIEUX[1 + 1]; var c := Vector2(l[0], l[1]); var bois := j._etoffe("3a251c", 2); var bord := j._etoffe("6b3526", 5); var pont := _pont(); var coque := _coque(); var mat := _tube(_crosse(1.35, 0.26), 0.045, 0.022)
	var corps := j._tour([[0.0, -0.98], [0.16, -0.97], [0.29, -0.86], [0.36, -0.62], [0.34, -0.40], [0.22, -0.20], [0.13, -0.16]], 20, 0.035, 8.0); var pris: Array[Vector2] = []
	for i in 3:
		var mieux := Vector2.ZERO; var note := -1e9
		for a in 40:
			for r: float in [15.0, 19.0, 23.0, 27.0]:
				var p: Vector2 = c + Vector2.from_angle(a * TAU / 40.0) * r; var pire := -99.0
				for q in 8: pire = maxf(pire, m.hauteur(p.x + cos(q * 0.785) * 3.0, p.y + sin(q * 0.785) * 3.0))
				if pire > Monde.MER - 0.7: continue
				var s := minf(r, 23.0) * 0.3; for x in pris: s += minf(x.distance_to(p), 26.0)
				if s > note: note = s; mieux = p
		pris.append(mieux); var n := Node3D.new(); add_child(n); n.position = Vector3(mieux.x, Monde.MER, mieux.y); n.rotation.y = i * 2.1; j._piece(n, coque, bord); j._piece(n, pont, j._etoffe("57402f", 5)); j._piece(n, mat, bois, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0.0, 0.55)))
		var p2 := j._piece(n, corps, eteinte, Transform3D(Basis().scaled(Vector3.ONE * 0.62), Vector3(0, 1.45, 0.12))); b_lampe.append(p2); b_halo.append(_halo(n, Vector3(0, 1.1, 0.12), 4.2)); barques.append(n)
		var a2 := (mieux - c).angle(); var ray := 6.0; while m.hauteur(c.x + cos(a2) * ray, c.y + sin(a2) * ray) > Monde.MER - 0.45 and ray < 14.0: ray += 0.4
		b_quai.append(Vector3(c.x + cos(a2) * (ray + 0.8), Monde.MER, c.y + sin(a2) * (ray + 0.8)))
func _place(i: int, r: float, a0: float) -> Vector3:                       # une place dégagée autour d'un foyer
	var l: Array = Monde.LIEUX[i + 1]; var mieux := Vector3.ZERO; var note := 1e9
	for k in 13:
		var a := a0 + (k - 6) * 0.09; var q := Vector2(l[0] + sin(a) * r, l[1] + cos(a) * r); var y := m.sous(Vector3(q.x, float(l[4]) + 3.0, q.y)); var s := absf(y - float(l[4])) * 1.5 + absf(k - 6) * 0.1
		for x in m.appuis: s += maxf(0.0, 2.3 - (x[0] as Vector2).distance_to(q)) * 3.0
		if s < note: note = s; mieux = Vector3(q.x, y, q.y)
	return mieux
func _cloches() -> void:
	var bois := j._etoffe("4a2f24", 2); var bronze := j._etoffe("8a5a30", 6); var hampe := _tube(_crosse(2.05, 0.42), 0.07, 0.035); var cloche := j._tour([[0.012, 0.03], [0.03, 0.02], [0.035, -0.01], [0.09, -0.025], [0.145, -0.07], [0.17, -0.15], [0.182, -0.26], [0.20, -0.38], [0.235, -0.47], [0.268, -0.52], [0.262, -0.545], [0.225, -0.52], [0.17, -0.40]], 32)
	var fer := j._etoffe("6e4626", 6); var anneau := j._tour([[0.23, -0.20], [0.262, -0.23], [0.262, -0.29], [0.235, -0.31]], 24); var langue := BoxMesh.new(); langue.size = Vector3(0.13, 0.52, 0.012)
	for i in 3:
		var p := _place(2, 4.7, 0.6 + i * TAU / 3.0); var n := Node3D.new(); add_child(n); n.position = p; var v := Vector3(Monde.LIEUX[3][0] - p.x, 0, Monde.LIEUX[3][1] - p.z); n.rotation.y = atan2(-v.z, v.x); j._piece(n, hampe, bois)
		var b := Node3D.new(); n.add_child(b); b.position = Vector3(0.42, 2.02, 0); j._piece(b, cloche, bronze, Transform3D(Basis().scaled(Vector3.ONE * 1.35), Vector3.ZERO)); j._piece(b, anneau, fer); j._piece(b, langue, j._etoffe("b8432a"), Transform3D(Basis(), Vector3(0, -0.98, 0))); cloches.append(b); c_halo.append(_halo(n, Vector3(0.42, 1.55, 0), 2.6))
		var cy := CylinderShape3D.new(); cy.radius = 0.16; cy.height = 2.4; m.bloc(cy, Transform3D(Basis(), p + Vector3.UP * 1.2))
func _pierres() -> void:
	var c := Vector3(Monde.LIEUX[4][0], Monde.LIEUX[4][4], Monde.LIEUX[4][1]); var pierre: Material = m.shader("statue", {"seuil": 0.72})
	for i in 4:                                                            # des crosses de pierre dressées en orgue : la plus haute a la voix la plus grave
		var p := _place(3, 4.4, 0.4 + i * TAU / 4.0); var h: float = [1.55, 1.25, 0.98, 0.72][i]; var ray: float = [0.42, 0.37, 0.33, 0.29][i]; var mi := j._piece(self, _tube(_crosse(h, ray), 0.21, 0.085, 9), pierre); var v := c - p
		mi.transform = Transform3D(Basis(Vector3.UP, atan2(-v.z, v.x) + 0.9).scaled(Vector3(1.0, 1.0, 1.35)), p - Vector3.UP * 0.12); pierres.append(p); p_halo.append(_halo(mi, Vector3(ray, h + 0.02, 0), 2.2, "ffc06a")); var cy := CylinderShape3D.new(); cy.radius = 0.26; cy.height = h; m.bloc(cy, Transform3D(Basis(), p + Vector3.UP * h * 0.5))
func _degage(q: Vector2) -> Vector2:                                       # le point libre le plus proche, à l'écart des troncs et des murs
	for k in 60:
		var p := q + Vector2.from_angle(k * 2.4) * 0.45 * sqrt(float(k)); var libre := m.normale(p.x, p.y).y > 0.86
		for x in m.appuis: if (x[0] as Vector2).distance_to(p) < maxf((x[1] as Vector2).x, (x[1] as Vector2).y) + 1.4: libre = false; break
		for x in m.troncs: if Vector2(x.x, x.z).distance_to(p) < 3.4: libre = false; break
		if libre: return p
	return q
func _bols() -> void:
	var bol := j._tour([[0.0, 0.0], [0.30, 0.02], [0.24, 0.10], [0.13, 0.22], [0.12, 0.62], [0.20, 0.74], [0.42, 0.86], [0.46, 0.98], [0.40, 0.97], [0.05, 0.86]], 14, 0.02, 7.0); var pi: Material = m.mats["tour"]
	for q: Vector2 in BOLS:
		q = _degage(q); var p := Vector3(q.x, m.sous(Vector3(q.x, 60, q.y)), q.y); j._piece(self, bol, pi, Transform3D(Basis(), p - Vector3.UP * 0.05)); bol_p.append(p); bols.append(_flamme(self, p + Vector3.UP * 0.82, 1.0, 1.5)); var cy := CylinderShape3D.new(); cy.radius = 0.34; cy.height = 1.0; m.bloc(cy, Transform3D(Basis(), p + Vector3.UP * 0.5))
	lb.light_color = Color("ff9a4c"); lb.omni_range = 9.0; lb.visible = false; add_child(lb); bols[0].visible = true; braise = _flamme(self, Vector3.ZERO, 0.8, 1.25); braise.top_level = true; (braise.material_override as ShaderMaterial).set_shader_parameter("rond", 1.0)
# ---- Ce que demande un foyer
func ouverte(i: int) -> bool: return i < 0 or i > 4 or faite[i] or i == 4 and portee > 0.0
func forcer(i: int) -> void: if i >= 0 and i < 5: faite[i] = true
func reprendre(l: Array) -> void:
	for i in mini(5, l.size()): if l[i]: faite[i] = true
	if faite[1]: for i in 3: b_feu[i] = true; b_lampe[i].material_override = vive; b_halo[i].visible = true; barques[i].position = b_quai[i]
	if faite[4]: for b in bols: b.visible = true
func tenter(f: Feu) -> void:                                              # il essaie quand même : l'étincelle meurt
	jeu.so.jouer("eteint", 0.7, 1.2); jeu.ui.conseiller(AVIS[f.numero], 7.0); j.anim = ""; j.jouer("allumer", 1.4, 0.12); j.geste = 0.9; TraitFeu.peindre(self, m, TraitFeu.courbe(j.global_position + Vector3.UP * 1.3, j.global_position + Vector3.UP * 1.7 + j.regard * 0.5, f.global_position + Vector3.UP * 2.0, f.global_position + Vector3.UP * 1.2), Vector3.INF, j.cam.global_position, 0.3, 0.10, 0.02, 0.25, 0.1)
func guide(i: int) -> Vector3:                                            # où le vent doit mener quand l'épreuve attend
	if ouverte(i): return Vector3.INF
	var mieux := Vector3.INF; var d := 1e9
	if i == 1: for k in 3: if not b_feu[k] and barques[k].position.distance_to(j.global_position) < d: d = barques[k].position.distance_to(j.global_position); mieux = barques[k].position + Vector3.UP
	if i == 4: return bol_p[0] + Vector3.UP
	return mieux
func _gagner(i: int) -> void:
	faite[i] = true; jeu.proche = null; jeu.so.jouer("rallume", 1.0, 1.0, 0.0); jeu.so.effacer(6.0, 1.5); jeu.ui.conseiller(["Le foyer est prêt"], 4.0); Touches.vibrer(0.4, 0.4, 0.3); jeu._sauver()
func _frappe(_n: int) -> void:
	if jeu.etat != "jeu": return
	var h := j.global_position + j.regard * 0.9
	if not faite[2]:
		for i in 3:
			var c := cloches[i].global_position; if Vector2(c.x - h.x, c.z - h.z).length() > 1.9 or absf(c.y - 1.6 - h.y) > 2.0: continue
			c_t[i] = DUREE; jeu.so.jouer("cloche", 0.8, [2.0, 2.378, 2.997][i], 0.0); j.secousse = maxf(j.secousse, 0.2); Touches.vibrer(0.3, 0.3, 0.12); var nb: int = c_t.filter(func(x: float) -> bool: return x > 0.0).size(); jeu.ui.noter("%d / 3 cloches" % nb)
			if nb == 3: _gagner(2)
			return
	if not faite[3] and chante < 0:
		for i in 4:
			if Vector2(pierres[i].x - h.x, pierres[i].z - h.z).length() > 1.7 or absf(pierres[i].y - h.y) > 1.8: continue
			_note(i); repond = 9.0
			if i == AIR[suite]: suite += 1; jeu.ui.noter("%d / 4" % suite)
			else: suite = 1 if i == AIR[0] else 0; jeu.so.jouer("pas_souffle", 0.5); chant_t = 2.2; repond = 0.0 if suite == 0 else repond
			if suite == 4: _gagner(3)
			return
func _note(i: int) -> void: p_v[i] = 1.0; jeu.so.jouer("chant", 0.9, NOTES[i], 0.0)
# ---- À chaque image
func _process(dt: float) -> void:
	if j == null or not jeu.pret: return
	t += dt; var h := j.global_position; var joue: bool = jeu.etat == "jeu" and not jeu.combat.actif()
	for i in range(1, 5):
		if joue and not jeu.combat.outre.occupe and not jeu.combat.outre.dedans and not faite[i] and not dit.has(i) and h.distance_to(jeu.feux[i].global_position) < 13.0 and portee <= 0.0: dit[i] = true; jeu.ui.conseiller(AVIS[i], 8.0)
	_vivre_barques(dt, h, joue); _vivre_cloches(dt, h, joue); _vivre_pierres(dt, h, joue); _vivre_braise(dt, h, joue)
func _vivre_barques(dt: float, h: Vector3, joue: bool) -> void:
	for i in 3:
		var n := barques[i]; if n.position.distance_to(h) > 160.0 and not b_feu[i]: continue
		if b_feu[i]:                                                       # rallumée, elle rentre seule vers l'îlot
			var v := b_quai[i] - n.position; v.y = 0.0; if v.length() > 0.3: n.position += v.normalized() * minf(v.length(), 2.4 * dt); n.rotation.y = lerp_angle(n.rotation.y, atan2(v.x, v.z), 1.0 - exp(-1.2 * dt))
		elif joue and Vector2(n.position.x - h.x, n.position.z - h.z).length() < 2.9 and h.y - n.position.y < 3.6:
			b_feu[i] = true; b_lampe[i].material_override = vive; b_halo[i].visible = true; var nb: int = b_feu.count(true); jeu.so.jouer("rallume", 0.8, 1.0 + 0.12 * nb, 0.0); jeu.so.jouer("cloche", 0.5, 0.9 + 0.3 * nb, 0.0); j.elans = mini(j.elans + 1, j.elans_max); jeu.ui.noter("%d / 3 barques" % nb); Touches.vibrer(0.4, 0.3, 0.2)
			if nb == 3: _gagner(1)
		n.position.y = Monde.MER + 0.05 * sin(t * 1.3 + i * 2.0); n.rotation.z = 0.05 * sin(t * 0.9 + i); n.rotation.x = 0.03 * sin(t * 1.1 + i * 3.0)
func _vivre_cloches(dt: float, h: Vector3, joue: bool) -> void:
	var c: Vector3 = jeu.feux[2].global_position; var loin := c.distance_to(h); if loin > 70.0: return
	for i in 3:
		c_t[i] = maxf(0.0, c_t[i] - dt); var k: float = c_t[i] / DUREE; cloches[i].rotation.z = sin(t * 9.0) * 0.55 * k * k + (0.0 if faite[2] else 0.10 * sin(t * 3.1 + i * 2.0)); c_halo[i].visible = k > 0.0 or faite[2]; c_halo[i].scale = Vector3.ONE * (0.7 if faite[2] else 0.25 + 0.9 * k)
	if faite[2] or not joue: return
	t_vent -= dt
	if t_vent < 0.0:                                                       # le vent tourne autour du foyer et couche tout ce qu'on y allume
		t_vent = 0.13; souffle_t -= 0.13; if souffle_t < 0.0 and loin < 30.0: souffle_t = randf_range(1.6, 3.2); jeu.so.jouer("souffle", 0.45 * smoothstep(30.0, 6.0, loin), randf_range(0.8, 1.0))
		var a := randf() * TAU; var r := randf_range(1.6, 6.5); var y := randf_range(0.3, 3.4); var l := PackedVector3Array(); for i in 17: var q := a + i * 0.115; l.append(c + Vector3(sin(q) * r, y + i * 0.03, cos(q) * r))
		var tr := TraitFeu.peindre(self, m, l, Vector3.INF, j.cam.global_position, randf_range(0.22, 0.55), 0.26, 0.10, 0.45, 0.1); (tr.material_override as ShaderMaterial).set_shader_parameter("froid", 1.0)
func _vivre_pierres(dt: float, h: Vector3, joue: bool) -> void:
	var loin: float = jeu.feux[3].global_position.distance_to(h); if loin > 60.0: return
	for i in 4: p_v[i] = maxf(0.0, p_v[i] - dt * 0.9); var k: float = maxf(p_v[i], 0.45 if faite[3] else 0.0); p_halo[i].visible = k > 0.02; p_halo[i].scale = Vector3.ONE * (0.3 + 0.9 * k)
	if faite[3] or not joue or loin > 15.0: return
	repond -= dt; chant_t -= dt; if repond > 0.0: return
	if chant_t <= 0.0:                                                     # elles chantent leur air, une à une, et la lumière dit laquelle
		if chante < 0: suite = 0
		chante += 1; if chante >= 4: chante = -1; chant_t = 6.5; return
		_note(AIR[chante]); chant_t = 0.85
func _vivre_braise(dt: float, h: Vector3, joue: bool) -> void:
	for i in range(1, 3): bols[i].scale = bols[i].scale.lerp(Vector3.ONE, 1.0 - exp(-5.0 * dt))
	var ib := -1; var db := 38.0      # une seule lampe, posée sur la vasque allumée la plus proche
	for i in 3: if bols[i].visible and bol_p[i].distance_to(h) < db: db = bol_p[i].distance_to(h); ib = i
	if ib >= 0: lb.global_position = bol_p[ib] + Vector3(0.2 * sin(t * 7.3), 1.9 + 0.12 * sin(t * 11.0), 0.2 * cos(t * 6.1)); lb.light_energy = (1.7 + 0.25 * sin(t * 13.0)) * smoothstep(38.0, 24.0, db)
	lb.visible = ib >= 0 and lb.light_energy > 0.16
	var p: bool = joue and not faite[4] and portee <= 0.0 and jeu.proche == null and j.etat == "sol" and bol_p[0].distance_to(h) < 2.0
	if p != pres:
		pres = p; if p: jeu.ui.demander(["#agir", "Prendre la braise"])
		elif jeu.proche == null: jeu.ui.ne_plus_demander()
	if p and Input.is_action_just_pressed("agir"): portee = 1.0; braise.visible = true; jeu.so.jouer("rallume", 0.7, 1.3); jeu.ui.conseiller(["Porte-la au foyer. Elle reprend des forces à chaque vasque"], 7.0)
	if portee > 0.0 and joue:
		var vite := j.velocity.length(); portee -= dt / 15.0 * (1.0 + 0.5 * smoothstep(8.0, 16.0, vite)); if h.y < Monde.MER - 0.2: portee = 0.0
		for i in 3:
			if bol_p[i].distance_to(h) < 3.4 and portee > 0.0:
				if portee < 0.9: jeu.so.jouer("luciole", 0.5, 0.8)
				portee = 1.0; if not bols[i].visible: bols[i].visible = true; bols[i].scale = Vector3.ONE * 0.05; jeu.so.jouer("rallume", 0.6, 1.1 + 0.15 * i, 0.0)
		if portee < 0.34 and gong <= 0.0: gong = 1.1; jeu.so.jouer("pas_souffle", 0.35, 1.2)
		gong -= dt
		if portee <= 0.0: portee = 0.0; braise.visible = false; jeu.so.jouer("eteint", 0.7, 1.3); jeu.ui.conseiller(["La braise est morte. Une autre veille au carrefour"], 6.0)
	if braise.visible:
		braise.global_position = (j.hampe.get_node("Braise") as Node3D).global_position + Vector3.DOWN * 0.30; braise.scale      # elle brûle dans la cage, au creux de la crosse
		braise.scale = Vector3.ONE * (0.30 + 0.62 * portee) * (1.0 + 0.10 * sin(t * 19.0) * (1.0 - portee)); lu.global_position = braise.global_position
	lu.light_energy = 1.7 * portee; lu.visible = braise.visible and lu.light_energy > 0.16
func donner() -> void: portee = 0.0; braise.visible = false; faite[4] = true      # le foyer froid la reçoit
