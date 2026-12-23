class_name Clases
extends RefCounted
## Clases: base, pasiva, golpe cargado, definitiva, requisito y ropa de partida.
## b = bonos permanentes de la clase (mismas claves que las mejoras con "b")

const ORDEN := ["vigia", "lenador", "cazadora", "farolero", "sombra", "campanera"]
const C := {
	"vigia": {"n": "Vigía", "d": "Espada y farol. Equilibrada y fácil de llevar.", "col": "ffb14a", "arma": "espada", "dif": 1, "icono": "farol",
		"pas": "La definitiva se carga un 20 % antes.", "b": {"ulti": 0.2, "red": 0.03},
		"pod": ["Tajo de luz", "Un corte ancho que atraviesa todo lo que hay delante.", 7.5], "ult": ["Círculo de luz", "Un círculo sagrado: dentro te curas y ellas arden y van lentas. 7 s."],
		"ropa": {"pecho": "adventurer", "pantalon": "adventurer", "botas": "adventurer", "guantes": "adventurer", "cinturon": "", "hombreras": "", "espalda": "misc_short_0", "sombrero": ""}, "tintes": {"espalda": "7e222c", "pecho": "9e2c32"}},
	"lenador": {"n": "Leñador", "d": "Hacha a dos manos. Mucha vida y golpes en círculo.", "col": "7fc46a", "arma": "hacha", "dif": 1, "icono": "hacha",
		"pas": "+25 de vida y cada baja cura 0,1.", "b": {"hp": 25.0, "sangre": 0.1, "vel": -0.04},
		"pod": ["Remolino", "Giras el hacha y te curas por cada criatura alcanzada.", 8.0], "ult": ["Tala", "5 s girando sin parar: resistes un 30 % más y corres más."],
		"ropa": {"pecho": "rugged", "pantalon": "rugged", "botas": "hide_rawhide", "guantes": "hide_rawhide", "cinturon": "hide_rawhide", "hombreras": "hide_rawhide", "espalda": "", "sombrero": ""}, "tintes": {}},
	"cazadora": {"n": "Cazadora", "d": "Arco. Ataca de lejos y se mueve rápido.", "col": "8fe6ff", "arma": "daga", "arco": "arco_largo", "dif": 2, "icono": "astas",
		"pas": "Una flecha más, disparo un 20 % antes y +6 % de velocidad.", "b": {"flechas": 1.0, "cd_arco": 0.2, "dmg_arco": 0.2, "vel": 0.06, "hp": -10.0},
		"pod": ["Abanico", "Siete flechas que atraviesan mientras saltas hacia atrás.", 5.5], "ult": ["Lluvia de astas", "Durante 6 s caen lanzas de luz sobre las criaturas cercanas."],
		"ropa": {"pecho": "cloth_druid", "pantalon": "cloth_druid", "botas": "cloth_druid", "guantes": "hide_leather", "cinturon": "hide_leather", "hombreras": "", "espalda": "misc_short_1", "sombrero": "hood"}, "tintes": {}},
	"farolero": {"n": "Farolero", "d": "Bastón de brasa. Todo lo que toca estalla.", "col": "ff7a4a", "arma": "baston", "dif": 2, "icono": "ascuas", "req": ["zona", "bosque", 1, "Vence al jefe del Bosque de Ceniza"],
		"pas": "Un 15 % de las bajas estalla y tus golpes queman.", "b": {"explota": 0.15, "quema": 4.0, "hp": -10.0},
		"pod": ["Gran brasa", "Una bola enorme que estalla y deja fuego en el suelo.", 6.0], "ult": ["Hoguera viva", "Tres anillos de fuego y 8 s en los que toda baja estalla."],
		"ropa": {"pecho": "cloth_sunsilk", "pantalon": "cloth_sunsilk", "botas": "cloth_sunsilk", "guantes": "cloth_sunsilk", "cinturon": "", "hombreras": "cloth_sunsilk", "espalda": "cloth_sunsilk", "sombrero": ""}, "tintes": {}},
	"sombra": {"n": "Sombra", "d": "Dagas. Críticos y veneno, pero poca vida.", "col": "b48cff", "arma": "daga", "dif": 3, "icono": "mecha", "req": ["cont", "max_bajas", 500, "Vence a 500 criaturas en una noche"],
		"pas": "+15 % de críticos y tus golpes envenenan.", "b": {"crit": 0.15, "veneno": 3.5, "hp": -25.0, "vel": 0.05},
		"pod": ["Paso sombrío", "Cruzas a través de ellas, las hieres y las envenenas.", 4.5], "ult": ["Apagón", "5 s invisible: te pierden de vista y todo golpe es crítico."],
		"ropa": {"pecho": "assassin", "pantalon": "assassin", "botas": "assassin", "guantes": "assassin", "cinturon": "assassin", "hombreras": "assassin", "espalda": "", "sombrero": "thief"}, "tintes": {}},
	"campanera": {"n": "Campanera", "d": "Mazo. Aturde, empuja y aguanta.", "col": "ffd76a", "arma": "mazo", "dif": 2, "icono": "campana", "req": ["zona", "marjal", 1, "Vence al jefe del Marjal Hondo"],
		"pas": "Un 25 % de tus golpes aturde y recibes un 8 % menos.", "b": {"aturde": 0.25, "red": 0.08, "hp": 15.0, "vel": -0.03},
		"pod": ["Mazazo", "Una onda que hiere, empuja y aturde 1,6 s.", 7.0], "ult": ["Tañido mayor", "Tres campanadas enormes que aturden todo lo que hay en pantalla."],
		"ropa": {"pecho": "mail_bronze", "pantalon": "mail_bronze", "botas": "mail_bronze", "guantes": "mail_bronze", "cinturon": "", "hombreras": "mail_bronze", "espalda": "mail_bronze", "sombrero": ""}, "tintes": {}}}

static func abierta(datos: Dictionary, id: String) -> bool:
	if not C[id].has("req"): return true
	var r: Array = C[id]["req"]
	return int((datos["zonas"] if r[0] == "zona" else datos["cont"]).get(r[1], 0)) >= int(r[2])

static func equipo(id: String) -> Dictionary:
	var e := Items.inicial()
	e["arma"] = Items.crear(C[id]["arma"], 0, 1)
	if C[id].has("arco"): e["arco"] = Items.crear(C[id]["arco"], 0, 1)
	return e

## Personaje nuevo con esta clase, vestido para ella
static func nuevo(id: String, nombre := "Portador") -> Dictionary:
	var a := Pjs.aspecto()
	a["ropa"] = C[id]["ropa"].duplicate(); a["tintes"] = C[id]["tintes"].duplicate()
	return {"nombre": nombre, "clase": id, "asp": a, "equipo": equipo(id)}

static func al_azar(a: Dictionary) -> void:
	a["cab"] = randi() % 6 if randf() < 0.6 else 0
	a["cuerpo"] = randi() % 2
	var k := "%d%d" % [a["cab"], a["cuerpo"]]
	a["ojo"] = Piezas.OJOS[k].pick_random()
	a["pelo_f"] = Piezas.PELO.filter(func(x): return x.begins_with(k)).pick_random()
	var b := Piezas.BARBA.filter(func(x): return x.begins_with(k))
	a["barba"] = b.pick_random() if not b.is_empty() and randf() < 0.5 else ""
	var c := Piezas.ACC.filter(func(x): return x.begins_with(k))
	a["acc"] = c.pick_random() if not c.is_empty() and randf() < 0.35 else ""
	a["piel"] = Pjs.PIEL.slice(0, 8 if a["cab"] < 3 else 14).pick_random()
	a["pelo"] = Pjs.PELO.pick_random(); a["ojos"] = Pjs.OJOS.pick_random(); a["llama"] = Pjs.LLAMAS.pick_random()
	a["alto"] = snappedf(randf_range(0.92, 1.08), 0.02); a["voz"] = randi() % 4; a["pose"] = randi() % 4
	# conjunto coherente: mismo estilo en casi todo, con algún cambio
	var base: String = Piezas.PECHO.filter(func(x): return x in Piezas.PANTALON and x in Piezas.BOTAS and x in Piezas.GUANTES).pick_random()
	a["tintes"] = {}
	for h: String in Pjs.ROPA:
		var l: Array = Pjs.LISTA[h]
		var v: String = base if base in l else "" if h in Pjs.PUEDE_NADA else l.pick_random()
		if h == "sombrero": v = l.pick_random() if randf() < 0.3 else ""
		elif h in Pjs.PUEDE_NADA and randf() < 0.3: v = ""
		a["ropa"][h] = v
	if randf() < 0.6: a["tintes"][["pecho", "espalda", "hombreras"].pick_random()] = Pjs.TELA.slice(1).pick_random()
