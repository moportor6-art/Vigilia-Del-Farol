class_name Items
extends RefCounted
## Equipo: bases, rarezas, encantamientos y cálculo de estadísticas

const RAREZA := ["Común", "Pulida", "Rúnica", "Del alba"]
const COLOR := [Color("cfd6e2"), Color("6fd08c"), Color("6aa8ff"), Color("ffb14a")]
const MULT := [1.0, 1.1, 1.22, 1.38]
const RANURAS := ["arma", "arco", "armadura", "art1", "art2", "art3"]
const TOPE := 40

const BASES := {
	"espada": {"n": "Espada", "t": "arma", "d": "Tajo medio y equilibrado.", "dmg": 16.0, "cd": 0.85, "rad": 2.7, "arc": 0.05, "kb": 6.0},
	"hacha": {"n": "Hacha", "t": "arma", "d": "Gira y golpea a todo tu alrededor.", "dmg": 15.0, "cd": 1.1, "rad": 2.6, "arc": -2.0, "kb": 5.0},
	"mazo": {"n": "Mazo", "t": "arma", "d": "Lento. Aplasta y lanza lejos.", "dmg": 36.0, "cd": 1.55, "rad": 3.0, "arc": 0.0, "kb": 15.0},
	"daga": {"n": "Daga", "t": "arma", "d": "Muy rápida y de poco alcance.", "dmg": 9.0, "cd": 0.42, "rad": 2.3, "arc": 0.25, "kb": 2.0},
	"baston": {"n": "Bastón de brasa", "t": "arma", "d": "Lanza brasas que estallan en grupo.", "dmg": 13.0, "cd": 1.1, "rad": 8.0, "arc": 0.0, "kb": 4.0, "bola": 2.0},
	"arco_corto": {"n": "Arco corto", "t": "arco", "d": "Una flecha tras otra.", "dmg": 8.0, "cd": 1.0, "num": 1, "pasa": 0},
	"arco_largo": {"n": "Arco largo", "t": "arco", "d": "Flecha pesada que atraviesa.", "dmg": 21.0, "cd": 1.9, "num": 1, "pasa": 4},
	"ballesta": {"n": "Arco triple", "t": "arco", "d": "Tres flechas en abanico.", "dmg": 8.0, "cd": 1.5, "num": 3, "pasa": 0},
	"capa": {"n": "Capa de senda", "t": "armadura", "d": "Ligera: 8 % más de velocidad.", "hp": 12.0, "red": 0.04, "vel": 0.08},
	"cota": {"n": "Cota de vigía", "t": "armadura", "d": "Pesada: mucha vida y defensa.", "hp": 38.0, "red": 0.13},
	"tunica": {"n": "Túnica de cera", "t": "armadura", "d": "Artefactos un 20 % antes.", "hp": 16.0, "red": 0.05, "art": 0.2},
	"fuelle": {"n": "Fuelle", "t": "art", "d": "Un soplo aparta todo lo cercano.", "cdr": 12.0, "dmg": 12.0},
	"semilla": {"n": "Semillas bomba", "t": "art", "d": "Cinco semillas que estallan.", "cdr": 11.0, "dmg": 46.0},
	"brasero": {"n": "Brasero", "t": "art", "d": "Fuego que te cura y quema 6 s.", "cdr": 24.0, "dmg": 12.0},
	"espejo": {"n": "Espejo de agua", "t": "art", "d": "3 s sin daño. Devuelve esporas.", "cdr": 22.0, "dmg": 30.0},
	"arena": {"n": "Reloj de arena", "t": "art", "d": "Frena a todas las criaturas 5 s.", "cdr": 25.0, "dmg": 0.0},
	"enjambre": {"n": "Enjambre", "t": "art", "d": "Diez chispas buscan enemigos.", "cdr": 15.0, "dmg": 20.0},
}

## por = para qué tipos sirve
const ENC := {
	"filo": {"n": "Filo", "d": "+10 % de daño", "por": ["arma", "arco"]},
	"sed": {"n": "Sed", "d": "Cada baja cura 0,6", "por": ["arma", "armadura"]},
	"chispa": {"n": "Chispa", "d": "+8 % de saltar a 3 cercanos", "por": ["arma", "arco"]},
	"escarcha": {"n": "Escarcha", "d": "+12 % de frenar al golpear", "por": ["arma", "arco"]},
	"eco": {"n": "Eco", "d": "+9 % de repetir el golpe", "por": ["arma", "arco"]},
	"caza": {"n": "Caza mayor", "d": "+20 % a jefes y veteranas", "por": ["arma", "arco"]},
	"lluvia": {"n": "Lluvia", "d": "Una flecha más", "por": ["arco"]},
	"guardia": {"n": "Guardia", "d": "4 % menos de daño", "por": ["armadura"]},
	"puas": {"n": "Púas", "d": "Quien te toca recibe 15", "por": ["armadura"]},
	"raudo": {"n": "Raudo", "d": "Esquiva un 12 % antes", "por": ["armadura"]},
	"suerte": {"n": "Suerte", "d": "Mejor botín", "por": ["armadura"]},
}

static func tipo(it: Dictionary) -> String: return BASES[it["b"]]["t"]
static func mult(it: Dictionary) -> float: return MULT[int(it["r"])] * (1.0 + 0.07 * (int(it["p"]) - 1))
static func nombre(it: Dictionary) -> String: return BASES[it["b"]]["n"]
static func nivel_enc(it: Dictionary, id: String) -> int: return int(it["e"].get(id, 0))
static func coste_enc(n: int) -> int: return n + 1

static func malla(it: Dictionary) -> String:
	for r in range(int(it["r"]), -1, -1):
		if FileAccess.file_exists("res://modelos/%s%d.malla.res.bin" % [it["b"], r]):
			return "%s%d" % [it["b"], r]
	return ""

static var _ico := {}     # se guardan: si no, se liberan antes de dibujarse
static func icono(it: Dictionary) -> Texture2D:
	var m := malla(it)
	if m == "": return null
	if not _ico.has(m): _ico[m] = load("res://iconos/%s.png" % m)
	return _ico[m]

static func crear(b: String, r: int, p: int) -> Dictionary:
	var l := []
	for id: String in ENC:
		if BASES[b]["t"] in ENC[id]["por"]: l.append(id)
	l.shuffle()
	return {"b": b, "r": r, "p": clampi(p, 1, 40), "e": {}, "of": l.slice(0, r + 1 if r > 0 else 1), "id": randi()}

static func azar(poder: float, suerte := 0, buena := false, arcos := true) -> Dictionary:
	var x := randf() - 0.05 * suerte - (0.35 if buena else 0.0)
	var r := 3 if x < 0.03 else 2 if x < 0.15 else 1 if x < 0.45 else 0
	return crear(BASES.keys().filter(func(k): return arcos or BASES[k]["t"] != "arco").pick_random(), r, roundi(poder + randf_range(-0.6, 1.8)))

static func inicial() -> Dictionary:
	return {"arma": crear("espada", 0, 1), "arco": crear("arco_corto", 0, 1), "armadura": crear("capa", 0, 1), "art1": crear("fuelle", 0, 1), "art2": null, "art3": null}

static func poder(eq: Dictionary) -> float:
	var s := 0.0
	var n := 0
	for k: String in RANURAS:
		if eq.get(k) != null:
			s += float(eq[k]["p"]); n += 1
	return s / maxi(1, n)

static func enc_total(eq: Dictionary, id: String) -> int:
	var s := 0
	for k: String in ["arma", "arco", "armadura"]:
		if eq.get(k) != null: s += nivel_enc(eq[k], id)
	return s

## Fundir: cera y las chispas gastadas
static func fundir(it: Dictionary) -> Array:
	var ch := 0
	for id: String in it["e"]:
		for i in int(it["e"][id]): ch += coste_enc(i)
	return [8 * (int(it["r"]) + 1) + 3 * int(it["p"]), ch]

## Filas para comparar: [nombre, valor, texto, más es mejor]
static func filas(it: Dictionary) -> Array:
	var b: Dictionary = BASES[it["b"]]
	var m := mult(it)
	match b["t"]:
		"arma":
			var g: float = b["dmg"] * m
			return [["Daño por golpe", g, "%.0f" % g, true], ["Golpes por segundo", 1.0 / b["cd"], "%.1f" % (1.0 / b["cd"]), true], ["Alcance", b["rad"], "%.1f m" % b["rad"], true]]
		"arco":
			var g: float = b["dmg"] * m
			return [["Daño por flecha", g, "%.0f" % g, true], ["Flechas", b["num"], str(b["num"]), true], ["Tiros por segundo", 1.0 / b["cd"], "%.1f" % (1.0 / b["cd"]), true], ["Atraviesa", b["pasa"], str(b["pasa"]), true]]
		"armadura":
			return [["Vida", b["hp"] * m, "+%.0f" % (b["hp"] * m), true], ["Defensa", red(it), "%.0f %%" % (red(it) * 100), true]]
	return [["Fuerza", m, "×%.2f" % m, true], ["Recarga", b["cdr"], "%.0f s" % b["cdr"], false]]

static func red(it: Dictionary) -> float:
	return minf(0.35, float(BASES[it["b"]]["red"]) * (1.0 + 0.25 * int(it["r"])) * (1.0 + 0.02 * (int(it["p"]) - 1)))
