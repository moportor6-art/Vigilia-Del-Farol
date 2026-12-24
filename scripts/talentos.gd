extends RefCounted
## Maestría por clase (30 niveles) y talentos en 3 ramas. (Sin class_name: llega por el actualizador.)

const TOPE := 30
## rama -> [nombre, color, [[id, nombre, texto por rango, bonos por rango, rangos], ...]]. Cada fila pide 3 puntos más en la rama
const R := {
	"llama": ["Llama", "ff8a4a", [["ll1", "Mano firme", "+4 % de daño de arma", {"dmg_arma": 0.04, "dmg_arco": 0.04}, 5], ["ll2", "Ojo al hueco", "+2 % de críticos", {"crit": 0.02}, 5], ["ll3", "Ascua viva", "Tus golpes queman", {"quema": 1.0}, 3], ["ll4", "Rematar", "+8 % de daño a debilitadas", {"dmg_debil": 0.08}, 3], ["ll5", "Reacción en cadena", "+4 % de bajas que estallan", {"explota": 0.04}, 3], ["ll6", "Incendio", "+20 % de daño crítico y +6 % de área", {"critx": 0.2, "rad": 0.06}, 2]]],
	"corteza": ["Corteza", "7fc46a", [["co1", "Aguante", "+8 de vida", {"hp": 8.0}, 5], ["co2", "Piel curtida", "+1 % de defensa", {"red": 0.01}, 5], ["co3", "Savia", "Cada baja cura 0,04", {"sangre": 0.04}, 3], ["co4", "Reflejos", "3 % de evitar un golpe", {"evita": 0.03}, 3], ["co5", "Rabia", "+15 % de daño con poca vida", {"furia": 0.15}, 3], ["co6", "Roble viejo", "+25 de vida y +3 % de defensa", {"hp": 25.0, "red": 0.03}, 2]]],
	"senda": ["Senda", "8fe6ff", [["se1", "Paso ligero", "+1,5 % de velocidad", {"vel": 0.015}, 5], ["se2", "Aprendiz", "+3 % de experiencia", {"xp": 0.03}, 5], ["se3", "Pulso", "Golpe cargado un 5 % antes", {"poder_cd": 0.05}, 3], ["se4", "Vocación", "Definitiva un 8 % antes", {"ulti": 0.08}, 3], ["se5", "Escurridiza", "Esquiva un 8 % antes", {"esq_cd": 0.08}, 3], ["se6", "Maestra de armas", "+6 % de velocidad de ataque", {"cd_arma": 0.06, "cd_arco": 0.06}, 2]]],
}

static func de(d: Dictionary, cl: String) -> Dictionary:
	if not d.get("maes") is Dictionary: d["maes"] = {}
	if not d["maes"].has(cl): d["maes"][cl] = {"xp": 0, "t": {}}
	return d["maes"][cl]
static func pide(n: int) -> int: return 60 + 28 * n          # de n a n+1
static func nivel(d: Dictionary, cl: String) -> Array:       # [nivel, lo que llevas, lo que pide]
	var x := int(de(d, cl)["xp"])
	var n := 0
	while n < TOPE and x >= pide(n): x -= pide(n); n += 1
	return [n, x, pide(n)]
static func gastados(d: Dictionary, cl: String, rama := "") -> int:
	var s := 0
	for r: String in R:
		if rama != "" and r != rama: continue
		for q: Array in R[r][2]: s += int(de(d, cl)["t"].get(q[0], 0))
	return s
static func libres(d: Dictionary, cl: String) -> int: return nivel(d, cl)[0] + 3 * (int(d["largo"]["ren"].get(cl, 0)) if d.get("largo") is Dictionary and d["largo"].has("ren") else 0) - gastados(d, cl)
static func puede(d: Dictionary, cl: String, r: String, i: int) -> bool:
	var q: Array = R[r][2][i]
	return libres(d, cl) > 0 and int(de(d, cl)["t"].get(q[0], 0)) < q[4] and gastados(d, cl, r) >= 3 * i
static func suma(d: Dictionary, cl: String, bo: Dictionary) -> void:
	var t: Dictionary = de(d, cl)["t"]
	if t.is_empty(): return
	for r: String in R:
		for q: Array in R[r][2]:
			var n := int(t.get(q[0], 0))
			if n > 0:
				for k: String in q[3]: bo[k] = float(bo.get(k, 0.0)) + float(q[3][k]) * n
## Al acabar una noche: devuelve los niveles ganados
static func gana(d: Dictionary, cl: String, minutos: float, bajas: int, gano: bool, osc: int) -> int:
	var a: int = nivel(d, cl)[0]
	var m := de(d, cl)
	m["xp"] = int(m["xp"]) + roundi((minutos * 6.0 + bajas * 0.05 + (40.0 if gano else 0.0)) * (1.0 + 0.1 * osc))
	return nivel(d, cl)[0] - a
