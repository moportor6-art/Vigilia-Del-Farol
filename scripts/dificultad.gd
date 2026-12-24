extends RefCounted
## 1.71: cuatro dificultades por mapa. Agrupan la Oscuridad (0 a 10), que sigue mandando por debajo.

const N := ["Normal", "Difícil", "Pesadilla", "Infierno"]
const OSC := [0, 3, 6, 10]
const COL := ["8df08a", "ffd76a", "c48aff", "ff6a5a"]
const TXT := ["Para conocer el mapa.", "Más vida, golpes más fuertes, más trampas y más veteranas.", "Noche cerrada y mal tiempo. Las veteranas llevan dos atributos.", "Los jefes traen dos ataques nuevos y a su sombra. Lunas rojas."]
const PREMIO := [[150, 3, 0], [350, 6, 3], [700, 10, 6], [1500, 20, 12]]      # cera, chispas, esencias

static func de(osc: int) -> int: return 3 if osc >= 10 else 2 if osc >= 6 else 1 if osc >= 3 else 0
static func _t(d: Dictionary, k: String) -> Dictionary:
	if not d.get(k) is Dictionary: d[k] = {}
	return d[k]
## Normal y Difícil, abiertas. Las otras, venciendo a dos jefes en la anterior
static func abierta(d: Dictionary, z: String, i: int) -> bool: return i <= 1 or int(_t(d, "difz").get(z, 0)) >= i - 1 or int(d["osc"].get(z, 0)) >= OSC[i]
static func tope(d: Dictionary, z: String) -> int:
	var m := 5
	if abierta(d, z, 2): m = 9
	if abierta(d, z, 3): m = 10
	return maxi(m, int(d["osc"].get(z, 0)))
static func apunta(d: Dictionary, z: String, osc: int, jefes: int) -> void:
	if jefes >= 2: _t(d, "difz")[z] = maxi(int(_t(d, "difz").get(z, 0)), de(osc))
## Primera vez que llegas al alba en cada una
static func premia(d: Dictionary, z: String, osc: int) -> String:
	var i := de(osc)
	var h: Array = _t(d, "difp").get(z, [])
	if i in h or float(i) in h: return ""
	h.append(i); _t(d, "difp")[z] = h
	Logros.premio(d, PREMIO[i][0], PREMIO[i][1])
	var ma: Dictionary = preload("res://scripts/consumo.gd").mat(d)
	ma["esencia"] = int(ma.get("esencia", 0)) + PREMIO[i][2]
	return "Superaste %s: +%d de cera, %d chispas%s" % [N[i], PREMIO[i][0], PREMIO[i][1], " y %d esencias" % PREMIO[i][2] if PREMIO[i][2] > 0 else ""]
static func hechas(d: Dictionary, z: String) -> Array: return _t(d, "difp").get(z, []).map(func(x): return int(x))
