extends RefCounted
## 1.4: qué cambia de verdad al subir cada mejora (antes → después) y de dónde sale tu daño.
## (Sin class_name: llega por el actualizador.)

## bono -> [texto, tipo]. p = porcentaje, n = número, s = segundos
const BONO := {"hp": ["Vida extra", "n"], "cd_arma": ["Arma más rápida", "p"], "cd_arco": ["Arco más rápido", "p"], "red": ["Daño que evitas", "p"], "dmg_arma": ["Daño del arma", "p"], "dmg_arco": ["Daño del arco", "p"],
	"rad": ["Alcance", "p"], "ulti": ["Carga de la definitiva", "p"], "ulti_t": ["Definitiva, tiempo extra", "s"], "esq_dmg": ["Daño del rastro", "n"], "poder_cd": ["Golpe cargado antes", "p"], "sangre": ["Vida por baja", "d"],
	"furia": ["Daño máximo por furia", "p"], "explota": ["Bajas que estallan", "p"], "flechas": ["Flechas extra", "n"], "pasa": ["Atraviesa", "n"], "vel": ["Velocidad", "p"], "crit": ["Críticos", "p"], "critx": ["Daño crítico", "p"],
	"quema": ["Quemadura por segundo", "n"], "veneno": ["Veneno por segundo", "n"], "dmg_debil": ["Daño a debilitadas", "p"], "esq_cd": ["Esquiva antes", "p"], "cura_crit": ["Vida por crítico", "d"], "aturde": ["Golpes que aturden", "p"],
	"evita": ["Golpes esquivados", "p"], "hiela": ["Golpes que hielan", "p"], "xp": ["Experiencia extra", "p"], "suerte": ["Suerte", "p"]}

static func _f(x: float, ti: String) -> String:
	match ti:
		"p": return "%d %%" % roundi(x * 100.0) if absf(x * 100.0 - roundf(x * 100.0)) < 0.06 else ("%.1f %%" % (x * 100.0)).replace(".", ",")
		"s": return ("%.1f s" % x).replace(".", ",")
		"d": return ("%.2f" % x).replace(".", ",")
		"m": return ("%.1f m" % x).replace(".", ",")
	return str(roundi(x)) if absf(x - roundf(x)) < 0.06 or x >= 20.0 else ("%.1f" % x).replace(".", ",")

## Valores de una mejora en un nivel n: [texto, valor, tipo]
static func _v(g, id: String, n: int) -> Array:
	var dm: float = g.m_dmg(); var ar: float = g.m_area()
	var dc: float = dm * {"cazadora": 1.0, "sombra": 0.8, "lenador": 0.5}.get(g.cl, 0.6)
	match id:
		"farol": return [["Daño por golpe", float(g.w["dmg"]) * Items.mult(g.eq["arma"]) * (1.0 + 0.3 * (n - 1)) * dm * (1.0 + g.bono("dmg_arma")) * (1.25 if Items.fam(g.eq["arma"]) == Clases.C[g.cl]["arma"] else 1.0), "n"], ["Alcance", (float(g.w["rad"]) + 0.14 * (n - 1)) * (1.0 if g.w.has("bola") else ar * (1.0 + g.bono("rad"))), "m"]]
		"ascuas": return [["Daño", (14.0 + 4.0 * n) * dm, "n"], ["Chispas", 1 + (n + 1) / 2, "n"]]
		"halo": return [["Daño", (3.5 + 1.8 * n) * dm, "n"], ["Radio", (2.0 + 0.24 * n) * ar, "m"]]
		"campana": return [["Daño", (14.0 + 7.0 * n) * dm, "n"], ["Cada", (4.2 - 0.25 * n) * g.m_cd(), "s"]]
		"lucier": return [["Daño", (7.0 + 2.6 * n) * dm, "n"], ["Luciérnagas", 1 + n, "n"]]
		"astas": return [["Daño", (11.0 + 3.6 * n) * dm, "n"], ["Lanzas", 1 + n / 2, "n"]]
		"raices": return [["Daño", (24.0 + 9.0 * n) * dc, "n"], ["Raíces", 1 + n / 3, "n"]]
		"zarzas": return [["Daño", (5.5 + 2.6 * n) * dc, "n"], ["Radio", (1.9 + 0.16 * n) * ar, "m"]]
		"gemelo": return [["Daño", (13.0 + 5.0 * n) * dc, "n"], ["Cortes", 1 + n / 4, "n"]]
		"humo": return [["Daño", (2.4 + 1.2 * n) * dc, "n"], ["Radio", (2.1 + 0.17 * n) * ar, "m"]]
		"temblor": return [["Daño", (22.0 + 11.0 * n) * dc, "n"]]
		"resaca": return [["Daño", (16.0 + 8.0 * n) * dc, "n"], ["Radio", (4.4 + 0.3 * n) * ar, "m"]]
		"cepo": return [["Daño", (38.0 + 17.0 * n) * dc, "n"], ["Cada", maxf(1.0, 2.6 - 0.2 * n) * g.m_cd(), "s"]]
		"reguero": return [["Daño", (2.2 + 1.3 * n) * dc, "n"], ["Radio", (0.95 + 0.07 * n) * ar, "m"]]
		"frascos": return [["Daño", (12.0 + 6.0 * n) * dc, "n"], ["Radio", (1.5 + 0.12 * n) * ar, "m"]]
		"brotes_a": return [["Daño", (8.0 + 3.5 * n) * dc * (1.0 + g.bono("dmg_arma")), "n"], ["Brotes", 1 + n / 3, "n"]]
		"puas_e": return [["Daño", (12.0 + 6.0 * n) * dc, "n"], ["Radio", (1.9 + 0.12 * n) * ar, "m"]]
		"carambanos": return [["Daño", (9.0 + 4.0 * n) * dc, "n"], ["Carámbanos", 1 + n / 2, "n"]]
		"jabalinas": return [["Daño", (13.0 + 5.5 * n) * dc, "n"], ["Jabalinas", 1 + n / 3, "n"]]
		"petardos": return [["Daño", (15.0 + 6.0 * n) * dc, "n"], ["Virotes", 1 + n / 4, "n"]]
		"meteoro": return [["Daño", (21.0 + 9.0 * n) * dc, "n"], ["Brasas", 1 + n / 4, "n"]]
		"llamarada": return [["Daño", (13.0 + 6.0 * n) * dc, "n"], ["Largo", (3.4 + 0.2 * n) * ar, "m"]]
		"nova_h": return [["Daño", (15.0 + 7.5 * n) * dc, "n"], ["Radio", (2.8 + 0.2 * n) * ar, "m"]]
		"orbe_h": return [["Daño", (20.0 + 9.0 * n) * dc, "n"], ["Orbes", 1 + n / 4, "n"]]
		"burbujas": return [["Daño", (13.0 + 5.0 * n) * dc, "n"], ["Burbujas", 1 + (n + 1) / 3, "n"]]
		"tormenta": return [["Daño", (18.0 + 8.0 * n) * dc, "n"], ["Saltos", 2 + n / 2, "n"]]
		"hojas": return [["Daño", (9.0 + 3.6 * n) * dc, "n"], ["Hojas", 2 + n / 2, "n"]]
		"flor": return [["Daño", (4.0 + 2.0 * n) * dc, "n"], ["Cura por segundo", g.mhp * (0.006 + 0.0012 * n), "n"]]
		"aceite": return [["Daño extra", 0.12 * n, "p"]]
		"s_fuerza": return [["Daño extra", 0.04 * n, "p"]]
		"mecha": return [["Espera menos", 1.0 - pow(0.92, n), "p"]]
		"cristal": return [["Área extra", 0.12 * n, "p"]]
		"botas": return [["Velocidad extra", 0.07 * n, "p"]]
		"abrigo": return [["Vida máxima", g.mhp + 20.0 * (n - g.lv("abrigo")) * (0.5 if g.con == "fragil" else 1.0), "n"]]
		"iman": return [["Recoges desde", 2.4 * (1.0 + 0.35 * n), "m"]]
		"raicilla": return [["Vida por segundo", 0.5 * n, "n"]]
	return []

## Líneas "Daño  24 → 31" para la carta de una mejora
static func lineas(g, id: String) -> Array:
	var m: Dictionary = Data.MEJORAS[id]
	if m.has("evo"): return []
	var n: int = g.lv(id)
	var out := []
	if m.has("b"):
		for k: String in m["b"]:
			var q: Array = BONO.get(k, [k, "n"])
			var a: float = g.bono(k)
			out.append([q[0], _f(a, q[1]), _f(a + float(m["b"][k]), q[1])])
	else:
		var a := _v(g, id, n) if n > 0 or not m.has("arma") else []
		var b := _v(g, id, n + 1)
		for i in b.size():
			var x := _f(b[i][1], b[i][2])
			var y := _f(a[i][1], a[i][2]) if i < a.size() else ""
			if x != y: out.append([b[i][0], y, x])
	return out

# ---------- De dónde sale el daño ----------
const FUENTE := {"arma": ["Tu arma", "farol"], "arco": ["Tu arco", "astas"], "poder": ["Golpe cargado", "poder"], "ulti": ["Definitiva", "fulgor"], "torres": ["Torretas y brotes", "semilla"], "mascota": ["Mascota", "raicilla"], "companero": ["Compañero", "farol"], "montura": ["Montura", "botas"],
	"arte": ["Artefactos", "espejo"], "bolsa": ["Bolsa", "bolsa"], "veneno": ["Veneno", "raicilla"], "fuego": ["Quemaduras", "ascuas"], "sangre": ["Sangrado", "farol"], "estalla": ["Estallidos", "semilla"], "chispa": ["Descargas", "halo"], "armadura": ["Púas y contraataques", "guardia"], "esquiva": ["Rastro al esquivar", "esquiva"], "entorno": ["El terreno y los sucesos", "campana"]}

## [[nombre, icono, daño, parte del total]] de mayor a menor
static func reparto(g) -> Array:
	var tot := 0.0
	for k: String in g.hecho: tot += float(g.hecho[k])
	var l := []
	for k: String in g.hecho:
		var q: Array = [Data.MEJORAS[k]["n"], k] if Data.MEJORAS.has(k) else FUENTE.get(k, [k, "farol"])
		l.append([q[0], q[1], float(g.hecho[k]), float(g.hecho[k]) / maxf(1.0, tot)])
	l.sort_custom(func(a, b): return a[2] > b[2])
	return l

static func corto(x: float) -> String:
	if x >= 1e6: return ("%.1f M" % (x / 1e6)).replace(".", ",")
	return "%d mil" % int(x / 1000.0) if x >= 10000.0 else str(int(x))
