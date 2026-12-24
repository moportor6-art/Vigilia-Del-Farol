extends RefCounted
## 1.74 Mundo vivo: tu última derrota que vuelve, zonas que se cuelan por una grieta mal cerrada y encargos a mitad de la noche.
## (Sin class_name: llega por el actualizador.)

const Heroe3 := preload("res://scripts/heroe.gd")
const VECINAS := {"bosque": "marjal", "marjal": "selva", "dunas": "quemada", "cumbre": "cielo", "galerias": "dunas", "costa": "fondo", "selva": "bosque", "quemada": "galerias", "cielo": "cumbre", "fondo": "costa"}
const LEJOS := ["cazadora", "ballestero"]
const MAGIA := ["farolero", "escarcha", "raizal", "boticaria"]
const GENTE := [["Olmo, leñador", "lenador"], ["Brisa, cartera", "cazadora"], ["Tomasa, boticaria", "boticaria"], ["Ciro, buhonero", "sombra"], ["Lía, aprendiz", "farolero"], ["Marcial, guarda", "guardian"]]
const PIDE := {
	"escolta": ["Acompáñame al campamento, que solo no llego", "No te alejes: solo camina si estás cerca"],
	"traer": ["Se me cayó el zurrón huyendo. ¿Me lo traes?", "Recógelo y vuelve"],
	"recado": ["Lleva esto a mi compadre antes de que se enfríe", "Llega antes de que acabe el tiempo"],
	"caza": ["Hay una que no me deja dormir. Ocúpate tú", "Véncela"]}
const MOTE := ["Rompecercas", "la Tuerta", "Pelo Malo", "Tragahuertos", "Sin Sueño", "la Coja", "Mala Sombra"]

var g
var eco = null              # la criatura que lleva tu sombra
var eco_h: Node3D
var eco_en := 1e9
var inv := {}               # invasión: {z, ids, t, c, n}
var ids := []               # especies ya cargadas de la zona vecina
var _pide := []

func _init(juego) -> void:
	g = juego
	var q = g.datos.get("eco")
	if q is Dictionary and q.get("z", "") == g.zona and g.modo in ["noche", "sinfin"]: eco_en = clampf(float(q["t"]), 150.0, 900.0)

## Especies de más que hay que cargar al empezar
static func de(datos: Dictionary, zona: String) -> Dictionary:
	var q = datos.get("eco")
	return {"espiritu": "tira"} if q is Dictionary and q.get("z", "") == zona else {}

func guarda_eco() -> void:
	if not g.modo in ["noche", "sinfin"] or g.t < 60.0: return
	g.datos["eco"] = {"z": g.zona, "cl": g.cl, "t": g.t, "niv": g.niv, "asp": Data.pj(g.datos)["asp"].duplicate(true), "arma": g.eq["arma"].duplicate(true), "n": Data.pj(g.datos).get("nombre", "")}

func tick(d: float) -> void:
	if eco == null and g.t >= eco_en and (g.jefe == null or g.jefe.hp <= 0.0) and (g.menor == null or g.menor.hp <= 0.0): _sale_eco()
	if eco != null: _eco(d)
	if not inv.is_empty(): _invade(d)
	if not _pide.is_empty(): _carga()

# ---------- Eco del caído ----------
func _persona(cl: String, asp: Dictionary, arma: Mesh, mt: Material) -> Node3D:
	var h: Node3D = Heroe3.new(); g.add_child(h)
	h.base = "espada"; h.postura = "pose_sword1"
	var a := asp.duplicate(true)
	if a.get("farol", "") == "": a["farol"] = Clases.LUZ[cl][0]
	h.vestir(a, arma, Art.archivo("arco_corto0"), mt)
	h.scale = Vector3.ONE * 1.14 * float(a.get("alto", 1.0))
	return h

func _sale_eco() -> void:
	eco_en = 1e9
	var q: Dictionary = g.datos["eco"]
	var p: Vector2 = g.world.push_out(g.pos + Vector2.from_angle(randf() * TAU) * 11.0, 1.0)
	eco = g.crear("espiritu", p, 1.0)
	eco.b = eco.b.duplicate(); eco.b.erase("tiro"); eco.b["menor"] = true; eco.b["eco"] = true
	eco.b["ataques"] = ["lluvia", "anillo"] if q["cl"] in LEJOS else ["anillo", "haz"] if q["cl"] in MAGIA else ["embiste", "barrido"]
	eco.titulo = "Eco de " + (q["n"] if q["n"] != "" else "tu caída")
	eco.esc = 1.35; eco.r = 0.6; eco.vel = 3.2; eco.xp = 25; eco.cd = 2.0
	var mi: float = g.tt() / 60.0
	eco.hp = (420.0 + 14.0 * float(q["niv"])) * (1.0 + 0.12 * mi) * (1.0 + 0.13 * Zonas.grado(g.zona)) * (1.0 + 0.055 * (Items.poder(g.eq) - 1.0)); eco.mhp = eco.hp
	eco.dmg = 13.0 * (1.0 + g.tt() / 900.0)
	g.menor = eco
	var mt: ShaderMaterial = Art.mat(Art.SH_BODY, {"tine": 0.85, "tinte": Vector3(0.45, 0.6, 1.1)})
	eco_h = _persona(q["cl"], q["asp"], Art.archivo(Items.malla(q["arma"])), mt)
	eco_h.set_meta("mt", mt)
	g.fx(0, p, 3.0, 0.8, Color("8ab8ff")); g.sfx.play("campana")
	g.suceso.emit(eco.titulo, "Aquí caíste. Véncelo y recupera lo perdido")

func _eco(d: float) -> void:
	if eco.hp <= 0.0 or eco.fuera:
		if eco.hp <= 0.0 and not g.acabado:
			var ce: int = 20 + int(g.datos["eco"]["niv"]) if g.datos.has("eco") else 20
			g.datos.erase("eco"); g.datos["cera"] = int(g.datos["cera"]) + ce; g.cuenta("ecos")
			g.soltar_equipo(eco.p + Vector2(0.8, 0), true); g.sfx.play("nivel")
			g.suceso.emit("Descansa", "El eco se apaga: %d de cera y su equipo" % ce)
		eco = null; eco_h.queue_free(); return
	eco_h.position = Vector3(eco.p.x, eco.y, eco.p.y)
	eco_h.get_meta("mt").set_shader_parameter("flash", eco.fl)
	if eco.at > 0.95 and eco_h.golpe >= 1.0: eco_h.atacar(eco.dir, eco.ult == "barrido")
	eco_h.golpe = minf(1.0, eco_h.golpe + d * 2.6)
	eco_h.paso(d, eco.va.length(), eco.rot)

# ---------- Invasión ----------
## Mientras la grieta está abierta se van cargando sus criaturas, de una en una
func prepara() -> void:
	if not VECINAS.has(g.zona) or not ids.is_empty(): return
	var es: Dictionary = Zonas.Z[VECINAS[g.zona]]["esp"]
	_pide = [[es["andar"].pick_random(), "andar"], [es["rapido"].pick_random(), "rapido"], [es["duro"].pick_random(), "duro"]]

func _carga() -> void:
	var q: Array = _pide.pop_front()
	g.carga_especie(q[0], q[1]); ids.append(q[0])

func empieza_inv() -> bool:
	if ids.is_empty() or not inv.is_empty(): return false
	while not _pide.is_empty(): _carga()
	inv = {"z": VECINAS[g.zona], "t": 50.0, "c": 0.0, "b0": g.bajas, "n": 0}
	g.sfx.play("jefe"); g.sac = 0.6; g.aviso.emit("Invasión")
	g.suceso.emit("Invasión: " + Zonas.Z[inv["z"]]["n"], "La grieta se ha quedado abierta. Aguanta 50 segundos")
	return true

func _invade(d: float) -> void:
	inv["t"] -= d; inv["c"] -= d
	if inv["c"] <= 0.0 and inv["t"] > 4.0 and g.en.size() < 220:
		inv["c"] = 1.5
		var a := randf() * TAU; var mi: float = g.tt() / 60.0
		for i in 3 + int(mi / 4.0):
			var id: String = ids.pick_random()
			if int(g.cnts.get(id, 0)) < g.topes[id] - 2: g.crear(id, g.pos + Vector2.from_angle(a + randf_range(-0.7, 0.7)) * randf_range(14.0, 17.0), 0.9 + mi * 0.2 + mi * mi * 0.02); inv["n"] += 1
	if inv["t"] <= 0.0:
		inv = {}
		g._extra("cofre", g.world.push_out(g.pos + Vector2(2.0, 0), 0.8)); g.cuenta("invasiones"); g.sfx.play("nivel")
		g.suceso.emit("La grieta se cierra", "Has aguantado la invasión. Hay un cofre a tu lado")

# ---------- Encargos ----------
func _libre(p: Vector2, r0: float) -> Vector2:
	for i in 14:
		var q: Vector2 = g.world.push_out(p + Vector2.from_angle(randf() * TAU) * r0, 1.0)
		if g.world.y(q) < -0.1 or g.world.y(q) > 0.6: continue
		if g.world.mapa != null and (not g.world.mapa.libre(q) or g.world.mapa.liq(q) > 0): continue
		return q
	return g.world.push_out(p + Vector2(r0, 0), 1.0)

func _vecino(p: Vector2, i: int) -> Node3D:
	seed(hash(GENTE[i][0]))
	var a := Pjs.aspecto(); Clases.al_azar(a); a["ropa"] = Clases.C[GENTE[i][1]]["ropa"].duplicate(); a["tintes"] = {"pecho": Pjs.TELA.slice(1).pick_random()}
	randomize()
	var h := _persona(GENTE[i][1], a, Art.archivo("daga0"), Art.mat(Art.SH_BODY))
	h.position = Vector3(p.x, g.world.ras(p), p.y); h.hace = "habla"
	return h

## s es el suceso de noche.gd: f = 0 te espera, 1 en marcha
func encargo(s: Dictionary, n: int, quien := -1, donde := Vector2.INF) -> void:
	s["n"] = n; s["f"] = 0; s["i"] = quien if quien >= 0 else randi() % GENTE.size()
	s["p"] = donde if donde != Vector2.INF else _libre(g.pos, 13.0)
	s["h"] = _vecino(s["p"], s["i"]); s["nod"].append(s["h"])
	var an: MeshInstance3D = g._disco(2, Color(0.55, 0.9, 1.0, 0.6), 2.0); g.add_child(an); an.position = Vector3(s["p"].x, g.world.ras(s["p"]) + 0.08, s["p"].y); s["nod"].append(an); s["an"] = an
	s["nom"] = "%s te llama" % GENTE[s["i"]][0].split(",")[0]
	s["sal"] = n == 0            # en cadena hay que apartarse y volver, o esperar un momento
	s["t"] = 60.0

func _acepta(s: Dictionary) -> void:
	var l := ["traer", "caza"] if g.world.mapa != null else ["escolta", "traer", "recado", "caza"]
	l.erase(s.get("ult", ""))
	var k: String = l.pick_random()
	s["q_"] = k; s["ult"] = k; s["f"] = 1; s["o"] = s["p"]; s["q"] = 0.0; s["h"].hace = ""
	var nom: String = GENTE[s["i"]][0].split(",")[0]
	s["nom"] = {"escolta": "Escolta a ", "traer": "El zurrón de ", "recado": "Recado de ", "caza": "Por encargo de "}[k] + nom
	var mi: float = g.tt() / 60.0
	match k:
		"escolta":
			s["m"] = _libre(s["p"], 34.0); s["d0"] = s["p"].distance_to(s["m"]); s["t"] = 75.0; s["vida"] = 100.0
			_nodo(s, "d_fogata", s["m"])
		"traer":
			s["m"] = _libre(s["p"], 27.0); s["t"] = 60.0; s["obj"] = _nodo(s, "x_o_furniture_sack_leather_M", s["m"]); s["p"] = s["m"]
		"recado":
			s["m"] = _libre(s["p"], 42.0); s["t"] = 34.0; var o := _vecino(s["m"], (int(s["i"]) + 1) % GENTE.size()); s["nod"].append(o); s["p"] = s["m"]
		"caza":
			var id: String = g.z["esp"][["salta", "duro"].pick_random()][0]
			var e = g.crear(id, _libre(s["p"], 20.0), 1.0 + mi * 0.2 + mi * mi * 0.022)
			if e.esc < 1.3: e.hp *= 9.0
			e.esc = 1.75; e.r = float(e.b["r"]) * 1.5; e.mhp = e.hp; e.dmg *= 1.3; e.xp = 14; e.mar = 90.0
			s["e"] = e; s["p"] = e.p; s["t"] = 70.0; s["nom"] = "Caza: " + MOTE.pick_random()
	s["an"].position = Vector3(s["p"].x, g.world.ras(s["p"]) + 0.08, s["p"].y)
	g.sfx.play("nivel"); g.suceso.emit("%s: «%s»" % [nom, PIDE[k][0]], PIDE[k][1])

func _nodo(s: Dictionary, m: String, p: Vector2) -> Node3D:
	var mu: String = m if FileAccess.file_exists("res://modelos/%s.malla.res.bin" % m) else "d_barril"
	var n: MeshInstance3D = g._mi(Art.archivo(mu), Art.mat(Art.SH_BODY))
	if m != "d_fogata": n.scale = Vector3.ONE * 0.9 / maxf(0.1, n.mesh.get_aabb().size.y)
	n.position = Vector3(p.x, g.world.ras(p), p.y); g.add_child(n); s["nod"].append(n)
	return n

## 1 cumplido, -1 fallado, 0 sigue
func paso_encargo(s: Dictionary, d: float) -> int:
	var h: Node3D = s["h"]
	var hp := Vector2(h.position.x, h.position.z)
	var ve: Vector2 = g.pos - hp
	if s["f"] == 0:
		h.paso(d, 0.0, atan2(-ve.x, -ve.y))
		if not s["sal"]:
			s["esp"] = float(s.get("esp", 0.0)) + d
			if ve.length() > 3.2: s["sal"] = true
			s["q"] = clampf(s["esp"] / 3.0, 0.0, 1.0)
			if s["esp"] >= 3.0 and ve.length() < 2.4: _acepta(s)
		elif ve.length() < 2.2: _acepta(s)
		return 0
	match s["q_"]:
		"escolta":
			var a: Vector2 = s["m"] - hp
			var anda: bool = ve.length() < 9.0
			if anda:
				hp = g.world.push_out(hp + a.normalized() * minf(a.length(), 2.9 * d), 0.4)
				h.position = Vector3(hp.x, move_toward(h.position.y, maxf(-0.12, g.world.y(hp)), d * 6.0), hp.y)
			h.paso(d, 2.9 if anda else 0.0, atan2(-a.x, -a.y) if anda else atan2(-ve.x, -ve.y))
			s["p"] = hp; s["an"].position = h.position + Vector3(0, 0.08, 0)
			s["c"] = float(s.get("c", 1.5)) - d
			if s["c"] <= 0.0:
				s["c"] = maxf(1.1, 2.4 - g.tt() / 1500.0)
				var e = g.crear(g.z["esp"]["andar"].pick_random(), hp + Vector2.from_angle(randf() * TAU) * 11.0, 0.8 + g.tt() / 260.0)
				e.b = e.b.duplicate(); s["mt"] = s.get("mt", []); s["mt"].append(e)
			for e in s.get("mt", []): if e.hp > 0.0: e.b["meta"] = hp
			s["vida"] -= d * minf(4.0, g.cerca(hp, 1.2).size()) * 3.2
			s["q"] = clampf(1.0 - a.length() / s["d0"], 0.0, 1.0)
			s["nom2"] = "vida %d %%" % maxi(0, int(s["vida"]))
			if s["vida"] <= 0.0: return -1
			if a.length() < 1.6: s["o"] = hp; return 1
		"traer":
			h.paso(d, 0.0, atan2(-ve.x, -ve.y))
			if not s.has("lo"):
				if g.pos.distance_to(s["m"]) < 1.6:
					s["lo"] = true; s["obj"].visible = false; s["q"] = 0.5; s["p"] = s["o"]; s["t"] = maxf(s["t"], 35.0); g.sfx.play("ascua")
					s["an"].position = Vector3(s["p"].x, g.world.ras(s["p"]) + 0.08, s["p"].y); g.suceso.emit("Lo tienes", "Llévaselo de vuelta")
			elif ve.length() < 2.2: return 1
		"recado":
			h.paso(d, 0.0, atan2(-ve.x, -ve.y))
			s["q"] = clampf(1.0 - g.pos.distance_to(s["m"]) / 42.0, 0.0, 1.0)
			if g.pos.distance_to(s["m"]) < 2.2: s["o"] = s["m"]; s["i"] = (int(s["i"]) + 1) % GENTE.size(); return 1
		"caza":
			h.paso(d, 0.0, atan2(-ve.x, -ve.y))
			var e = s["e"]
			s["p"] = e.p; s["q"] = 1.0 - e.hp / e.mhp; s["an"].position = Vector3(e.p.x, e.y + 0.08, e.p.y)
			if e.hp <= 0.0: s["o"] = e.p; return 1
	return 0

func suelta(s: Dictionary) -> void:
	for e in s.get("mt", []): e.b.erase("meta")
	if s.has("e") and s["e"].hp > 0.0: s["e"].mar = 0.0

## Premio según el eslabón de la cadena (0, 1, 2)
func premia(s: Dictionary) -> String:
	var n: int = s["n"]; var ce: int = [15, 25, 45][n]
	g.datos["cera"] = int(g.datos["cera"]) + ce; g.cuenta("encargos")
	g.orbes.append([g.pos + Vector2(0.6, 0), int(g.xp_sig() * [0.6, 0.8, 1.2][n]) + 1, 1.0])
	if n == 1: g._extra("frasco", g.pos + Vector2(1.0, 0.5))
	if n == 2: g._extra("cofre", g.world.push_out(g.pos + Vector2(1.6, 0), 0.6)); g.soltar_equipo(g.pos + Vector2(-1.4, 0.4), true); g.cuenta("cadenas")
	return "%d de cera y experiencia" % ce + ["", ", y un frasco", ", un cofre y equipo"][n]
