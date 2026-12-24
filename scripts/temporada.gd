extends RefCounted
## 2.2: una temporada por mes. Veinte tramos con premio, ocho encargos, una visitante y una estela propia. Cada una vuelve al año siguiente.
## [nombre, frase, estela, nombre de la estela, visitante, texto de la ventaja, ventaja, color, partícula del aire]
const T := [
	["Luna de Escarcha", "El año empieza en silencio y con los pies fríos.", "ICE", "Rastro de escarcha", "wendigo", "+8 de vida", {"hp": 8.0}, "9ad4ee", "GIGA_SNOW"],
	["Luna de Cera", "Se funden los restos para hacer velas nuevas.", "FIREFLY", "Luz de cera", "oni_azul", "+5 % de experiencia", {"xp": 0.05}, "f0dca0", "FIREFLY"],
	["Luna de Savia", "La ceniza se agrieta y algo empuja desde abajo.", "ENERGY_NATURE", "Savia viva", "ngoubou", "+4 % de daño", {"dmg_arma": 0.04, "dmg_arco": 0.04}, "8dd06a", "LEAF"],
	["Luna de Charcos", "Llueve para arriba, dicen. Nadie lo ha comprobado.", "BUBBLE", "Pompas", "caiman", "+4 % de velocidad", {"vel": 0.04}, "7ac0e8", "DRIP"],
	["Luna de Flor", "Hasta las trampas huelen bien.", "LEAF", "Pétalos sueltos", "cocatriz", "+3 % de críticos", {"crit": 0.03}, "f08ab8", "LEAF"],
	["Luna de Abejas", "Zumban de noche. Mala señal, buena miel.", "BEE", "Enjambre amigo", "hirdrasil", "+5 % de experiencia", {"xp": 0.05}, "f0c040", "BEE"],
	["Luna de Ascua", "El calor del día se queda debajo del suelo.", "CAMPFIRE", "Pasos de ascua", "oni_rojo", "+4 % de daño", {"dmg_arma": 0.04, "dmg_arco": 0.04}, "ff8a4a", "FIERY_BURST_ASH"],
	["Luna de Estrellas", "Caen tantas que ya nadie pide deseos.", "ENERGY_PHOENIX", "Polvo de estrella", "archaeos", "+3 % de críticos", {"crit": 0.03}, "c8a8ff", "FIREFLY"],
	["Luna de Cosecha", "Todo lo que madura atrae a alguien.", "ENERGY_HEALING", "Brillo de cosecha", "tarasca", "+4 % de velocidad", {"vel": 0.04}, "e0b050", "LEAF"],
	["Luna de Niebla", "Si oyes tu nombre, no contestes.", "STATIC_SMOKE", "Jirones de niebla", "barghest", "+4 % de daño", {"dmg_arma": 0.04, "dmg_arco": 0.04}, "a8a0c8", "SPORE"],
	["Luna de Hojas", "El bosque se desviste sin mirar a nadie.", "SPORE", "Esporas de otoño", "licantropo", "+5 % de experiencia", {"xp": 0.05}, "d07a40", "LEAF"],
	["Luna Larga", "La noche más larga del año. Que no falte cera.", "FIREWORK_WHITE", "Chispas de fiesta", "tursus", "+8 de vida", {"hp": 8.0}, "ffe0a0", "GIGA_SNOW"]]
const TRAMOS := 20
const PASO := 100
const MES := ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"]
const FUERA := ["misiones"]

static func ahora() -> int:
	var f := Time.get_date_dict_from_system(); return int(f["year"]) * 12 + int(f["month"]) - 1
static func quedan() -> int:
	var f := Time.get_date_dict_from_system(); var m: int = f["month"]; var a: int = f["year"]
	var n: int = [31, 29 if a % 4 == 0 and (a % 100 != 0 or a % 400 == 0) else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][m - 1]
	return n - int(f["day"]) + 1
static func cual(n := -1) -> Array: return T[(ahora() if n < 0 else n) % 12]

## Estado al día. Al cambiar de mes se entrega sola lo que no se recogió
static func de(d: Dictionary, n := -1) -> Dictionary:
	if n < 0: n = ahora()
	if not d.get("temp") is Dictionary: d["temp"] = {"n": -1, "p": 0, "c": 0, "mis": [], "est": "", "ests": [], "avisos": []}
	var t: Dictionary = d["temp"]
	if int(t["n"]) == n: return t
	if int(t["n"]) >= 0 and int(t["c"]) < tramo(t):
		var l := recoge(d); if not l.is_empty(): t["avisos"] = ["Lo que quedaba de %s ya es tuyo" % T[int(t["n"]) % 12][0]]
	t["n"] = n; t["p"] = 0; t["c"] = 0; t["mis"] = []
	var r := RandomNumberGenerator.new(); r.seed = hash("temporada%d" % n)
	var ks: Array = Logros.MIS.keys().filter(func(k): return not k in FUERA)
	while t["mis"].size() < 8 and not ks.is_empty():
		var k: String = ks[r.randi() % ks.size()]; ks.erase(k)
		t["mis"].append({"k": k, "meta": Logros.MIS[k][2], "ini": int(d["cont"].get(k, 0)), "ok": false})
	return t
static func tramo(t: Dictionary) -> int: return mini(TRAMOS, int(t["p"]) / PASO)

## Premio de cada tramo: [texto, icono, clase, cuánto]
static func premio(n: int, i: int) -> Array:
	var q: Array = T[n % 12]
	if i == 6: return ["Estela: " + q[3], "estela", "est", 0]
	if i == 12: return ["Título: Vela de la %s" % q[0], "titulo", "tit", 0]
	if i in [4, 9, 15]: return ["Una pieza de equipo rara" if i == 4 else "Una pieza de equipo épica", "equipo", "eq", 1 if i == 4 else 2]
	if i == 20: return ["Una pieza del Alba y 1.000 de cera", "equipo", "eq", 3]
	if i % 3 == 2: return ["%d chispas" % (3 + i / 3), "chispas", "ch", 3 + i / 3]
	if i % 3 == 1: return ["Materiales de tu tierra", "mat", "mat", 6 + i / 2]
	return ["%d de cera" % (120 + 20 * i), "cera", "ce", 120 + 20 * i]

static func recoge(d: Dictionary) -> Array:
	var t: Dictionary = d["temp"]; var li := []; var q: Array = T[int(t["n"]) % 12]
	for i in range(int(t["c"]) + 1, tramo(t) + 1):
		var p := premio(int(t["n"]), i); li.append(p[0])
		match p[2]:
			"est": if not q[2] in t["ests"]: t["ests"].append(q[2]); if t["est"] == "": t["est"] = q[2]
			"tit": if not "Vela de la " + q[0] in d["titulos"]: d["titulos"].append("Vela de la " + q[0])
			"ch": Logros.premio(d, 0, p[3])
			"ce": Logros.premio(d, p[3], 0)
			"mat":
				var m: Dictionary = preload("res://scripts/consumo.gd").mat(d); var z: String = preload("res://scripts/consumo.gd").ZONA.get(d["zona"], "savia")
				for k: String in ["madera", "hierro", z]: m[k] = int(m.get(k, 0)) + p[3]
			"eq":
				if i == TRAMOS: Logros.premio(d, 1000, 0)
				var it: Dictionary = Items.azar(Items.poder(d["equipo"]) + 1.0); it = Items.crear(it["b"], p[3], int(it["p"]))
				if d["mochila"].size() < Items.TOPE: d["mochila"].append(it)
				else: var va: Array = Items.fundir(it); Logros.premio(d, va[0], va[1]); li[-1] += " (fundida: la mochila está llena)"
	t["c"] = maxi(int(t["c"]), tramo(t))
	return li

static func suma(d: Dictionary, bo: Dictionary) -> void:
	for k: String in cual()[6]: bo[k] = float(bo.get(k, 0.0)) + float(cual()[6][k])
static func puntos(d: Dictionary, n: int) -> void: var t := de(d); t["p"] = mini(TRAMOS * PASO, int(t["p"]) + n)

## Encargos cumplidos: [título, texto]
static func revisa(d: Dictionary) -> Array:
	var t := de(d); var o := []
	for a: String in t["avisos"]: o.append([a, "Temporada nueva: %s" % cual()[0]])
	t["avisos"] = []
	for m: Dictionary in t["mis"]:
		if not m["ok"] and int(d["cont"].get(m["k"], 0)) - int(m["ini"]) >= int(m["meta"]):
			m["ok"] = true; var a := tramo(t); puntos(d, 100)
			o.append(["Encargo de temporada", "%s. +100 puntos%s" % [Logros.texto(m), ", tramo %d" % tramo(t) if tramo(t) > a else ""]])
	return o
## Al cerrar una noche
static func noche(d: Dictionary, g, gano: bool) -> Array:
	var mi: float = (g.t + g.t_ant) / 60.0
	if g.modo == "calma" or mi < 2.0: return []
	var t := de(d); var a := tramo(t)
	var p := roundi(mi * 2.0 + g.bajas / 40.0 + 25.0 * g.vencidos * (0.25 if g.modo == "jefes" else 1.0)) + (40 if gano else 0)
	puntos(d, p)
	return ["%s: +%d puntos%s" % [cual()[0], p, ". Tramo %d alcanzado, recógelo en De hoy" % tramo(t) if tramo(t) > a else ""]]

# ---------- Durante la noche ----------
var g
var vis                      # la visitante
var cuando := 1e9
var _e := 0.0
var _a := 0.0
func _init(juego) -> void:
	g = juego
	if g.modo in ["noche", "sinfin"] and g.esp == "": cuando = g.t + randf_range(280.0, 900.0)
func tick(d: float) -> void:
	_e -= d; _a -= d
	var es: String = str(de(g.datos)["est"])
	if es != "" and _e <= 0.0 and g.ef != null:
		_e = 0.16 if g.mover.length() > 0.3 else 0.5
		g.ef.echa(es, g.pos, 1, 1.0, 0.45, 0.15, Vector3(0, 0.5, 0), 0.3)
	if _a <= 0.0 and g.rui == null and g.ef != null: _a = 0.7; g.ef.echa(cual()[8], g.pos + g.mira * 2.0, 1, 4.0, 10.0, 4.0, Vector3(0, -0.5, 0), 0.3, 1.0)
	if vis != null:
		if vis.hp <= 0.0:
			var p: Vector2 = vis.p; vis = null
			g._extra("cofre", p); puntos(g.datos, 40); Logros.suma(g.datos, "visitantes")
			g.suceso.emit("La visitante ha caído", "+40 puntos de %s" % cual()[0])
	elif g.t > cuando and (g.jefe == null or g.jefe.hp <= 0.0):
		cuando = 1e9
		var id: String = cual()[4]
		g.carga_especie(id, "duro")
		vis = g.crear(id, g.pos + Vector2.from_angle(randf() * TAU) * 13.0, 1.0)
		vis.hp *= 7.0; vis.mhp = maxf(vis.mhp, vis.hp); vis.esc = 1.45; vis.r *= 1.3; vis.xp *= 14; vis.dmg *= 1.2
		g.suceso.emit("Visitante de la %s" % cual()[0].to_lower().replace("luna", "Luna"), "%s. Deja un cofre y 40 puntos" % Zonas.ESP[id][0]); g.sfx.voz(vis.b["voz"], true)
