extends RefCounted
## 1.6: más reto. Veteranas con atributo, amuletos, maldiciones, bestias legendarias, la que no se cansa,
## ritmo de oleadas y jefes que duran lo suficiente para verlos. (Sin class_name: llega por el actualizador.)

## atributo -> [nombre, qué hace, color]
const ATR := {"veloz": ["Veloz", "Corre mucho y aguanta menos", "7fe8ff"], "blindada": ["Blindada", "Solo le duelen de verdad el golpe cargado y los mazazos", "cfd6e2"], "vampirica": ["Vampírica", "Se cura al herirte y cura a las de al lado", "ff4a6a"],
	"explosiva": ["Explosiva", "Estalla poco después de caer", "ff8a3a"], "gelida": ["Gélida", "Cerca de ella vas más lenta", "8fb8ff"]}

## amuleto -> [nombre, qué cambia, icono]
const AMU := {
	"vidrio": ["Corazón de vidrio", "+60 % de daño, la mitad de vida.", "x_o_mineral_gem_ruby_1"], "cuerno": ["Cuerno roto", "Salen un 60 % más de criaturas. +35 % de experiencia.", "x_o_bone_bone_4"],
	"espera": ["Raíz de espera", "Quieta pegas un 50 % más; andando, un 10 % menos.", "x_o_cave_ceiling_root_2"], "sanguijuela": ["Sanguijuela", "Pierdes vida sin parar. Cada baja te devuelve 0,35.", "x_o_potion_potion_red"],
	"llamas": ["Dos llamas", "Solo dos armas, pero suben de dos en dos niveles y pegan un 20 % más.", "x_o_lantern_mine_lamp"], "sordo": ["Imán sordo", "Hay que pisar las ascuas. Valen un 60 % más.", "x_o_mineral_gem_topaz_2"],
	"avaro": ["Cofre hambriento", "Los cofres dan dos mejoras. El doble de veteranas, y más duras.", "x_o_mineral_gem_sapphire_2"], "ojo": ["Ojo rojo", "Luna roja cada cinco minutos. Mejor botín.", "x_o_mineral_gem_ruby_2"],
	"arena": ["Arena suelta", "Artefactos el doble de seguido. Sin tisana.", "x_o_mineral_gem_amethyst_2"], "bronce": ["Eco de bronce", "La definitiva suena dos veces, y tarda un 40 % más en cargar.", "x_o_mineral_deposit_copper_2"],
	"corcho": ["Piel de corcho", "Recibes un 25 % menos. Pegas un 20 % menos.", "x_o_wood_wood"], "liebre": ["Paso de liebre", "+22 % de velocidad, −30 de vida.", "x_o_flowers_snow_crocus_1"]}
const B_AMU := {"cuerno": {"xp": 0.35}, "sordo": {"xp": 0.6}, "corcho": {"red": 0.25}, "liebre": {"vel": 0.22, "hp": -30.0}, "sanguijuela": {"sangre": 0.35}}

## maldición -> [nombre, texto, bonos]
const MAL := {"plomo": ["Plomo", "andas un 10 % más lenta", {"vel": -0.1}], "costra": ["Costra", "las criaturas tienen un 20 % más de vida", {}], "sed": ["Sed", "la tisana tarda la mitad más", {}], "grieta": ["Grieta", "recibes un 12 % más de daño", {"red": -0.12}],
	"celo": ["Celo", "las criaturas corren un 10 % más", {}], "jauria": ["Jauría", "salen un 25 % más", {}], "torpeza": ["Torpeza", "un 6 % menos de críticos y de área", {"crit": -0.06, "rad": -0.06}]}

## zona -> [criatura, nombre, tamaño, ataques]
const LEY := {"guarida": ["caudillo", "El Caudillo en Persona", 1.3, ["haz", "llamar", "barrido"]], "capilla": ["tortugon", "Pila de Siglos", 2.0, ["pisoton", "embiste", "anillo"]], "brasa": ["dracolava", "Escoria Viva", 2.1, ["aliento", "embiste", "hundir"]], "nido": ["hormigaleon", "Lo que Cayó", 2.0, ["hundir", "embiste", "red"]], "templo": ["corcel_barro", "Montura del Mariscal", 1.7, ["embiste", "pisoton", "llamar"]], "castillo": ["barghest", "Sabueso de la Cripta", 2.1, ["embiste", "aliento", "llamar"]], "bosque": ["licantropo", "Luna Rota", 1.5, ["embiste", "llamar", "barrido"]], "marjal": ["catoblepas", "Mirada Baja", 1.4, ["aliento", "pisoton", "embiste"]], "dunas": ["leon", "Rey sin Sombra", 2.1, ["embiste", "barrido", "anillo"]],
	"cumbre": ["tursus", "Tritura", 1.4, ["pisoton", "lluvia", "embiste"]], "galerias": ["viuda", "Viuda del Eco", 1.9, ["red", "hundir", "anillo"]], "costa": ["kelpie", "Crin de Sal", 2.1, ["embiste", "aliento", "anillo"]],
	"selva": ["archaeos", "Primer Rugido", 1.5, ["embiste", "pisoton", "llamar"]], "quemada": ["tarasca", "Caldera", 1.7, ["aliento", "pisoton", "lluvia"]], "cielo": ["guiverno_prado", "Filo de Nube", 1.5, ["embiste", "aliento", "barrido"]], "fondo": ["ahogado", "El Último Buzo", 1.5, ["haz", "barrido", "anillo"]]}
const ETERNA := "segador"

var g
var amu := ""
var mald := []             # maldiciones de esta noche
var aros := []             # [criatura, aro]
var ras := {}              # rastro: {i, p, t}
var cuando := 1e9          # segundo en que aparece el rastro
var bestia = null
var cazada := false
var prox_e := -1.0         # cuándo llega la próxima que no se cansa
var eternas := 0
var _n := []
var _eco := -1.0
var _c := 0.0

func _init(juego) -> void: g = juego

static func mias(d: Dictionary) -> Array:
	if not d.get("amus") is Array: d["amus"] = []
	return d["amus"]
static func leyes(d: Dictionary) -> Dictionary:
	if not d.get("leyes") is Dictionary: d["leyes"] = {}
	return d["leyes"]

func empieza() -> void:
	amu = Data.pj(g.datos).get("amu", "") if g.modo != "refugio" else ""
	if not amu in mias(g.datos): amu = ""
	if g.modo in ["noche", "sinfin"]:
		if g.con == "bestia": cuando = 150.0
		elif g.cap < 0 and randf() < 0.3: cuando = randf_range(320.0, 900.0)
	prox_e = Data.DURACION + 300.0 if g.modo == "sinfin" else g.dur + 45.0 if g.modo == "noche" else -1.0

func suma(bo: Dictionary) -> void:
	var l := []
	if B_AMU.has(amu): l.append(B_AMU[amu])
	for k: String in mald: l.append(MAL[k][2])
	for q: Dictionary in l:
		for k: String in q: bo[k] = float(bo.get(k, 0.0)) + float(q[k])

func dano() -> float:
	match amu:
		"vidrio": return 1.6
		"espera": return 1.5 if g.mover.length() < 0.12 else 0.9
		"llamas": return 1.2
		"corcho": return 0.8
	return 1.0
func vida() -> float: return 0.5 if amu == "vidrio" else 1.0
func armas() -> int: return 2 if amu == "llamas" else 5

## Sube y baja: 80 segundos de marea, con la misma cantidad total
func ritmo() -> float:
	var r := 1.0
	if g.modo in ["noche", "sinfin", "viaje"] and g.t > 45.0: r /= 1.0 + 0.5 * sin(TAU * g.t / 80.0)
	if amu == "cuerno": r *= 0.625
	if "jauria" in mald: r *= 0.8
	return r

# ---------- Criaturas ----------
func nace(e) -> void:          # la llama crear() al terminar
	if "costra" in mald: e.hp *= 1.2
	if "celo" in mald: e.vel *= 1.1
	if e.esc > 1.3 and not e.b.has("jefe") and not e.b.has("ataques"):
		if amu == "avaro": e.hp *= 1.6
		if g.tt() > 150.0 and randf() < 0.6 + 0.04 * g.osc:
			marca(e, ATR.keys().pick_random())
			if g.osc >= 6: marca(e, ATR.keys().pick_random())
	e.mhp = e.hp

func marca(e, a: String) -> void:
	if a == "" or a in e.atr: return
	e.atr.append(a)
	match a:
		"veloz": e.vel *= 1.5; e.hp *= 0.75; e.mhp = e.hp
		"blindada": e.dmg *= 1.1
		"explosiva": e.hp *= 0.9; e.mhp = e.hp
	aro(e)

func aro(e) -> void:
	if e.atr.is_empty(): return
	for q: Array in aros: if is_same(q[0], e): return
	var n: MeshInstance3D = g._disco(2, Color(Color(ATR[e.atr[0]][2]), 0.75), e.r + 0.9 * e.esc)
	g.add_child(n)
	aros.append([e, n])

## Lo que de verdad entra de un golpe: corazas y el tope de los jefes
func filtra(e, x: float, ti: String) -> float:
	if x >= 1e6: return x
	if e.b.has("eterna"): return 0.0
	if e.prot > 0.0: x *= 0.55
	if "blindada" in e.atr and not g.cargado and ti != "impacto": x *= 0.4
	if e.b.has("jefe") or e.b.has("menor"):        # un jefe no cae en segundos: por mucho que pegues, hay un límite por segundo
		x = minf(x, e.cupo)
		e.cupo -= x
	return x

func cae(e) -> void:
	if "explosiva" in e.atr and not g.acabado:
		g.pel.caer(e.p, 2.9, 1.0, e.dmg * 1.5); g.numero.emit(Vector3(e.p.x, 2.4, e.p.y), "¡Aparta!", Color("ff8a3a"))
	if not e.atr.is_empty(): g.cuenta("atributos")
	if bestia != null and is_same(e, bestia): _cobrada(e)
	elif e.b.has("jefe") and g.jefe_i >= 3 and randf() < 0.12: regala(e.p)

func hiere(e, x: float) -> void:        # te acaba de tocar
	if "vampirica" in e.atr: e.hp = minf(e.mhp, e.hp + e.mhp * 0.08); g.fx(0, e.p, 1.6, 0.35, Color("ff4a6a"))

# ---------- Cada paso ----------
func tick(d: float) -> void:
	if g.modo == "refugio": return
	for e in [g.jefe, g.menor]: if e != null and e.hp > 0.0: e.cupo = minf(e.mhp * 0.07, e.cupo + e.mhp * d * (0.032 if e.b.has("jefe") else 0.055))
	for q: Array in aros:
		var e = q[0]
		if e.hp <= 0.0: q[1].queue_free(); continue
		q[1].position = Vector3(e.p.x, maxf(e.y, -0.1) + 0.1, e.p.y); q[1].rotation.y += d
	aros = aros.filter(func(q): return q[0].hp > 0.0)
	_c -= d
	if _c <= 0.0:
		_c = 0.25
		for q: Array in aros:
			var e = q[0]
			if "gelida" in e.atr and e.p.distance_to(g.pos) < 3.6: g.frenada = maxf(g.frenada, 0.35)
			if "vampirica" in e.atr: for o in g.cerca(e.p, 4.0): if not o.b.has("eterna") and not o.b.has("jefe") and not o.b.has("menor"): o.hp = minf(o.mhp, o.hp + minf(o.mhp * 0.01, e.mhp * 0.01))
	if amu == "sanguijuela" and not g.acabado: g.hp = maxf(1.0, g.hp - g.mhp * 0.008 * d)
	if amu == "arena": for i in 3: g.acd[i] = maxf(0.0, g.acd[i] - d)
	if amu == "ojo" and g.noc != null and g.noc.roja_c > g.t + 300.0 and g.noc.roja <= 0.0: g.noc.roja_c = g.t + 300.0
	if _eco >= 0.0:
		_eco -= d
		if _eco < 0.0 and not g.acabado: g.ful = 1.0; g.fulgor_eco()
	_rastro(d)
	if prox_e > 0.0 and g.t >= prox_e and eternas < 3: _eterna()

func eco() -> void: if amu == "bronce": _eco = 1.4

# ---------- Rastro y bestia legendaria ----------
func _rastro(d: float) -> void:
	if ras.is_empty():
		if g.t >= cuando and (g.jefe == null or g.jefe.hp <= 0.0): cuando = 1e9; _huella(0)
		return
	if ras["i"] >= 3:                              # esperando a que quede sitio
		if g.menor == null or g.menor.hp <= 0.0: _sale()
		return
	ras["t"] -= d
	if ras["p"].distance_to(g.pos) < 2.0:
		g.sfx.play("ascua"); g.fx(0, ras["p"], 2.4, 0.5, Color("ffe08a"))
		_huella(ras["i"] + 1)
	elif ras["t"] <= 0.0:
		_quita(); ras = {}
		g.suceso.emit("El rastro se enfría", "Saldrá otro más tarde" if g.con == "bestia" else "Otra noche será")
		if g.con == "bestia": cuando = g.t + 60.0

func _quita() -> void:
	for n in _n: if is_instance_valid(n): n.queue_free()
	_n.clear()

func _huella(i: int) -> void:
	_quita()
	if i >= 3: ras = {"i": 3, "p": ras["p"], "t": 9.0}; return
	var p: Vector2 = g.world.push_out(g.pos + Vector2.from_angle(randf() * TAU) * randf_range(16.0, 22.0), 1.4)
	ras = {"i": i, "p": p, "t": 50.0}
	_pinta_h()
	g.suceso.emit("Rastro de %s" % LEY[g.zona][1], ["Hay huellas enormes. Síguelas", "Más frescas. No está lejos", "Aún calientes. Prepárate"][i])

func _pinta_h() -> void:
	var p: Vector2 = ras["p"]
	for k in 3:
		var n: MeshInstance3D = g._mi(Art.archivo("d_hueso2"), Art.mat(Art.SH_BODY))
		var q := p + Vector2.from_angle(TAU * k / 3.0) * 0.8
		n.position = Vector3(q.x, g.world.ras(q), q.y); n.rotation.y = k * 2.0; n.scale = Vector3.ONE * 1.2
		g.add_child(n); _n.append(n)
	var a: MeshInstance3D = g._disco(2, Color(1.0, 0.85, 0.4, 0.6), 1.9)
	a.position = Vector3(p.x, g.world.ras(p) + 0.08, p.y); g.add_child(a); _n.append(a)

func _sale() -> void:
	var q: Array = LEY[g.zona]
	ras = {}
	var e = g.crear(q[0], g.world.push_out(g.pos + Vector2.from_angle(randf() * TAU) * 12.0, 1.5), 1.0)
	e.b = e.b.duplicate(); e.b["menor"] = true; e.b["ley"] = true; e.b["ataques"] = q[3]
	e.titulo = q[1]; e.esc = q[2]; e.r = float(e.b["r"]) * q[2]; e.vel = 2.9; e.xp = 60
	e.dmg = 20.0 * (1.15 if g.osc >= 2 else 1.0) * (1.0 + g.tt() / 900.0) * (1.0 + 0.04 * Zonas.grado(g.zona))
	e.hp = 2600.0 * (1.0 + g.tt() / 1100.0) * (1.4 if g.osc >= 7 else 1.0) * (1.0 + 0.13 * Zonas.grado(g.zona)) * (1.0 + 0.055 * (Items.poder(g.eq) - 1.0))
	e.mhp = e.hp; e.cupo = e.mhp * 0.07; e.est = 0; e.cd = 2.0
	var l := ["veloz", "vampirica", "gelida", "explosiva"]; l.shuffle()
	if l[0] == "veloz": e.vel *= 1.15
	e.atr = [l[0]]; aro(e)
	g.menor = e; bestia = e
	g.aviso.emit(q[1]); g.suceso.emit(q[1], "Bestia legendaria. %s: %s" % [ATR[l[0]][0], ATR[l[0]][1].to_lower()])
	g.sfx.voz(e.b["voz"], true); g.sfx.play("jefe"); g.sac = 0.5

func _cobrada(e) -> void:
	bestia = null; cazada = true
	var le := leyes(g.datos)
	var pri: bool = int(le.get(g.zona, 0)) == 0
	le[g.zona] = int(le.get(g.zona, 0)) + 1
	g.cuenta("legendarias")
	g._extra("cofre", e.p)
	var ma: Dictionary = g.Consumo.mat(g.datos)
	ma["esencia"] = int(ma.get("esencia", 0)) + 4
	if g.con_b != null: g.con_b.cogido["esencia"] = int(g.con_b.cogido.get("esencia", 0)) + 4
	for k in 2: g.soltar_equipo(e.p + Vector2(1.4 if k else -1.4, 0.8), true)
	if pri or randf() < 0.4: regala(e.p)
	Data.save_store(g.datos)

## Un amuleto que no tengas; con todos, esencias
func regala(p: Vector2) -> void:
	var l := AMU.keys().filter(func(k): return not k in mias(g.datos))
	g.fx(0, p, 4.0, 0.8, Color("c8a0ff")); g.sfx.play("nivel")
	if l.is_empty():
		var ma: Dictionary = g.Consumo.mat(g.datos)
		ma["esencia"] = int(ma.get("esencia", 0)) + 5
		g.suceso.emit("Cinco esencias de alba", "Ya tienes todos los amuletos")
		return
	var k: String = l.pick_random()
	mias(g.datos).append(k)
	g.cuenta("amuletos")
	g.suceso.emit("Amuleto: " + AMU[k][0], AMU[k][1] + " Póntelo en Equipo")
	Data.save_store(g.datos)

# ---------- Maldiciones ----------
func ofrece() -> String:
	var l := MAL.keys().filter(func(k): return not k in mald)
	return "" if l.is_empty() else l.pick_random()
func maldice(k: String) -> void:
	mald.append(k)
	if k == "sed": g.tis_max *= 1.5
	g._bonos(); g.cuenta("maldiciones")

# ---------- La que no se cansa ----------
func _eterna() -> void:
	eternas += 1
	prox_e = g.t + 240.0
	var e = g.crear(ETERNA, g.pos + Vector2.from_angle(randf() * TAU) * 16.0, 1.0)
	viste_eterna(e)
	g.aviso.emit("La que no se cansa"); g.suceso.emit("La que no se cansa", "No se la puede vencer. Corre")
	g.sfx.play("jefe"); g.sac = 0.6

func viste_eterna(e) -> void:
	e.b = e.b.duplicate(); e.b["eterna"] = true
	e.hp = 1e8; e.mhp = 1e8; e.esc = 1.5; e.r = 0.9; e.xp = 0
	e.vel = 3.5 + 0.3 * eternas; e.dmg = g.mhp * 0.32

# ---------- Guardar y retomar ----------
func estado() -> Dictionary:
	return {"amu": amu, "mald": mald, "ras": ras, "cuando": cuando, "cazada": cazada, "prox_e": prox_e, "eternas": eternas}
func pon(d: Dictionary) -> void:
	for k: String in d: set(k, d[k])
	if not ras.is_empty() and int(ras["i"]) < 3: _pinta_h()
	if "sed" in mald: g.tis_max *= 1.5
