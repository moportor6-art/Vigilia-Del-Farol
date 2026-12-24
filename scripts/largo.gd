extends RefCounted
## 1.8 Largo plazo: segunda clase, renacer, posturas, razas, descanso, desafío del día, jefe del día y rango, e historial.
## Todo son funciones sueltas sobre los datos guardados. (Sin class_name: llega por el actualizador.)

const PIDE_SEG := 20        # maestría para la segunda clase
const REN := 3              # veces que se puede renacer
## postura -> [nombre, texto, bonos, maestría que pide]
const POST := {
	"": ["Neutra", "Sin cambios.", {}, 0],
	"agil": ["Ágil", "Golpeas un 10 % antes; pegas un 6 % menos.", {"cd_arma": 0.1, "dmg_arma": -0.06, "dmg_arco": -0.06, "cd_arco": 0.1}, 3],
	"amplia": ["Amplia", "+12 % de alcance; andas un 3 % más lenta.", {"rad": 0.12, "vel": -0.03}, 6],
	"defensiva": ["Defensiva", "Recibes un 5 % menos; pegas un 6 % menos.", {"red": 0.05, "dmg_arma": -0.06, "dmg_arco": -0.06}, 9],
	"incapac": ["Incapacitante", "+5 % de aturdir y +10 % a debilitadas; pegas un 5 % menos.", {"aturde": 0.05, "dmg_debil": 0.1, "dmg_arma": -0.05, "dmg_arco": -0.05}, 12],
	"pesada": ["Pesada", "+16 % de daño del arma; golpeas un 9 % más tarde.", {"dmg_arma": 0.16, "dmg_arco": 0.16, "cd_arma": -0.09, "cd_arco": -0.09}, 15]}
## cabeza del creador -> [rasgo, bonos]
const RAZA := [["+5 % de experiencia", {"xp": 0.05}], ["+3 % de críticos", {"crit": 0.03}], ["+12 de vida", {"hp": 12.0}], ["+4 % de daño", {"dmg_arma": 0.04, "dmg_arco": 0.04}], ["Golpe cargado un 5 % antes", {"poder_cd": 0.05}], ["Recibes un 2 % menos", {"red": 0.02}]]
const RANGOS := [["Sin rango", 0, "8a95a8"], ["Cera", 100, "f0dca0"], ["Bronce", 320, "d08a50"], ["Plata", 620, "cfd6e2"], ["Oro", 1000, "ffc84a"], ["Alba", 1450, "ff8ad0"]]
const CLIMAS := ["claro", "lluvia", "tormenta", "niebla", "viento"]

static func de(d: Dictionary) -> Dictionary:
	if not d.get("largo") is Dictionary: d["largo"] = {}
	var l: Dictionary = d["largo"]
	for q: Array in [["ren", {}], ["seg", {}], ["post", {}], ["desc", 0.0], ["visto", 0.0], ["hist", []], ["dia", {}], ["sem", {}]]:
		if not l.has(q[0]): l[q[0]] = q[1]
	return l

static func ren(d: Dictionary, cl: String) -> int: return int(de(d)["ren"].get(cl, 0))
static func seg(d: Dictionary, cl: String) -> String:
	var s: String = str(de(d)["seg"].get(cl, ""))
	return s if Clases.C.has(s) and s != cl else ""
static func puede_seg(d: Dictionary, cl: String, maes: int) -> bool: return maes >= PIDE_SEG or ren(d, cl) > 0
static func post(d: Dictionary, cl: String, maes: int) -> String:
	var p: String = str(de(d)["post"].get(cl, ""))
	return p if POST.has(p) and (maes >= int(POST[p][3]) or ren(d, cl) > 0) else ""

static func _mete(bo: Dictionary, x: Dictionary, k := 1.0) -> void:
	for q: String in x: bo[q] = float(bo.get(q, 0.0)) + float(x[q]) * k

## Lo que suma a la partida todo lo anterior
static func suma(d: Dictionary, cl: String, bo: Dictionary) -> void:
	var T := load("res://scripts/talentos.gd")
	var m: int = T.nivel(d, cl)[0]
	var r := ren(d, cl)
	if r > 0: _mete(bo, {"dmg_arma": 0.05, "dmg_arco": 0.05, "hp": 12.0, "xp": 0.06}, r)
	var s := seg(d, cl)
	if s != "":
		var bu := {}
		for k: String in Clases.C[s]["b"]: if float(Clases.C[s]["b"][k]) > 0.0: bu[k] = Clases.C[s]["b"][k]      # hereda lo bueno
		bu.erase("flechas"); if not Clases.C[cl].has("arco"): bu.erase("cd_arco"); bu.erase("dmg_arco")
		T.suma(d, s, bu)
		_mete(bo, bu, 0.4)
	_mete(bo, POST[post(d, cl, m)][2])
	_mete(bo, RAZA[clampi(int(Data.pj(d)["asp"]["cab"]), 0, 5)][1])
	if float(de(d)["desc"]) > 0.0: _mete(bo, {"xp": 0.5})

static func renace(d: Dictionary, cl: String) -> bool:
	var T := load("res://scripts/talentos.gd")
	if T.nivel(d, cl)[0] < T.TOPE or ren(d, cl) >= REN: return false
	T.de(d, cl)["xp"] = 0; T.de(d, cl)["t"] = {}
	de(d)["ren"][cl] = ren(d, cl) + 1
	Logros.suma(d, "renacidas"); Logros.premio(d, 500, 10)
	return true

# ---------- Descanso ----------
## Al abrir: cada hora fuera guarda 1,2 minutos de experiencia de más, hasta 20
static func abre(d: Dictionary) -> void:
	var l := de(d); var a := Time.get_unix_time_from_system()
	if float(l["visto"]) > 0.0:
		var h: float = clampf((a - float(l["visto"])) / 3600.0, 0.0, 48.0)
		if h >= 0.5: l["desc"] = minf(1200.0, float(l["desc"]) + h * 72.0)
	l["visto"] = a

# ---------- Desafío y jefe del día ----------
static func _r(k: String, n: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new(); r.seed = hash("%s%d" % [k, n]); return r
static func semana() -> int: return (Logros.hoy() + 3) / 7
static func desafio(n := -1) -> Dictionary:
	if n < 0: n = Logros.hoy()
	var r := _r("desafio", n)
	return {"n": n, "zona": Zonas.ORDEN[r.randi() % Zonas.ORDEN.size()], "cl": Clases.ORDEN[r.randi() % Clases.ORDEN.size()], "tiempo": CLIMAS[r.randi() % CLIMAS.size()], "osc": r.randi() % 4, "seed": r.randi() % 100000}
## El personaje prestado: la clase del día con equipo igual para todos y tu cara
static func prestado(d: Dictionary, q: Dictionary) -> Dictionary:
	var p: Dictionary = Clases.nuevo(q["cl"], Data.pj(d)["nombre"])
	var mio: Dictionary = Data.pj(d)["asp"]
	for k: String in ["cab", "cuerpo", "piel", "pelo_f", "pelo", "ojo", "ojos", "barba", "acc", "voz", "pose", "llama"]: p["asp"][k] = mio[k]
	for k: String in p["equipo"]: if p["equipo"][k] is Dictionary: p["equipo"][k]["r"] = 1; p["equipo"][k]["p"] = 4
	return p
static func puntos(g) -> int: return int(g.bajas) + int((g.t + g.t_ant) / 3.0) + g.niv * 15 + 250 * g.vencidos

static func senor(n := -1) -> Dictionary:
	if n < 0: n = Logros.hoy()
	var r := _r("senor", n)
	var at := ["veloz", "blindada", "explosiva", "gelida"]
	return {"n": n, "zona": Zonas.ORDEN[r.randi() % Zonas.ORDEN.size()], "atr": [at[r.randi() % at.size()]], "x": 2.2 + 0.2 * (r.randi() % 5)}

static func rango_de(p: int) -> int:
	var k := 0
	for i in RANGOS.size(): if p >= int(RANGOS[i][1]): k = i
	return k
static func pts_sem(d: Dictionary, s := -1) -> int: return int(de(d)["sem"].get(str(semana() if s < 0 else s), 0))
## El de esta semana, o el de la pasada menos uno: hay que defenderlo
static func rango(d: Dictionary) -> int: return maxi(rango_de(pts_sem(d)), rango_de(pts_sem(d, semana() - 1)) - 1)

## Cierra un desafío o un duelo. Devuelve lo que se enseña al final
static func cierra(d: Dictionary, g, gano: bool) -> Array:
	var l := de(d); var li := []
	var di: Dictionary = l["dia"]
	if int(di.get("n", -1)) != int(g.dia_n):
		if int(g.dia_n) < int(di.get("n", -1)): return ["Ese día ya pasó: no puntúa"]
		di = {"n": int(g.dia_n), "p": 0, "s": 0}; l["dia"] = di
	if g.esp == "diario":
		var p := puntos(g)
		if p > int(di["p"]):
			if int(di["p"]) == 0 and g.t >= 240.0:
				Logros.premio(d, 220, 3); Logros.suma(d, "desafios"); li.append("Desafío del día: +220 de cera y 3 chispas")
			li.push_front("%d puntos%s" % [p, ". Tu mejor marca de hoy" if int(di["p"]) > 0 else " en el desafío"]); di["p"] = p
			l["mejor_d"] = maxi(int(l.get("mejor_d", 0)), p)
		else: li.append("%d puntos. Hoy tienes %d" % [p, di["p"]])
	elif g.esp == "duelo":
		var a := rango(d)
		var p: int = 100 + int(maxf(0.0, 200.0 - g.t)) if gano else int(60.0 * (1.0 - g.jefe.hp / g.jefe.mhp)) if g.jefe != null else 0
		var k := str((int(g.dia_n) + 3) / 7)
		if p > int(di["s"]):
			l["sem"][k] = int(l["sem"].get(k, 0)) + p - int(di["s"])
			if int(di["s"]) < 100 and gano: Logros.premio(d, 260, 4); Logros.suma(d, "senores"); li.append("Señor del día vencido: +260 de cera y 4 chispas")
			di["s"] = p
		li.push_front("%d puntos de rango. Esta semana llevas %d" % [p, pts_sem(d)])
		if rango(d) > a: li.append("Subes a rango %s" % RANGOS[rango(d)][0])
		for q: String in l["sem"].keys(): if int(q) < semana() - 2: l["sem"].erase(q)
	return li

# ---------- Historial ----------
static func apunta(d: Dictionary, g, gano: bool, cera: int) -> void:
	var h: Array = de(d)["hist"]
	h.append({"f": int(Time.get_unix_time_from_system()), "z": g.zona, "m": g.esp if g.esp != "" else g.modo, "cl": g.cl, "t": int(g.t + g.t_ant), "b": g.bajas, "n": g.niv, "g": gano, "o": g.osc, "c": cera})
	while h.size() > 30: h.pop_front()
