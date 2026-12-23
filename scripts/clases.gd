class_name Clases
extends RefCounted
## Clases: base, pasiva, golpe cargado, definitiva, requisito y ropa de partida.
## b = bonos permanentes de la clase (mismas claves que las mejoras con "b")

const ORDEN := ["vigia", "lenador", "cazadora", "farolero", "sombra", "campanera", "boticaria", "raizal", "guardian", "escarcha", "lancera", "ballestero"]
const C := {
	"vigia": {"n": "Vigía", "d": "Espada y farol. Equilibrada y fácil de llevar.", "col": "ffb14a", "arma": "espada", "dif": 1, "icono": "farol",
		"pas": "La definitiva se carga un 20 % antes.", "b": {"ulti": 0.2, "red": 0.03},
		"pod": ["Tajo de luz", "Un corte ancho que atraviesa todo lo que hay delante.", 7.5], "ult": ["Círculo de luz", "Un círculo sagrado: dentro te curas y ellas arden y van lentas. 7 s."],
		"ropa": {"pecho": "adventurer", "pantalon": "adventurer", "botas": "adventurer", "guantes": "adventurer", "cinturon": "hide_leather", "hombreras": "adventurer", "espalda": "misc_short_0", "sombrero": "headband"}, "tintes": {"espalda": "7e222c", "pecho": "9e2c32"}},
	"lenador": {"n": "Leñador", "d": "Hacha a dos manos. Mucha vida y golpes en círculo.", "col": "7fc46a", "arma": "hacha", "dif": 1, "icono": "hacha",
		"pas": "+25 de vida y cada baja cura 0,1.", "b": {"hp": 25.0, "sangre": 0.1, "vel": -0.04},
		"pod": ["Remolino", "Giras el hacha y te curas por cada criatura alcanzada.", 8.0], "ult": ["Tala", "5 s girando sin parar: resistes un 30 % más y corres más."],
		"ropa": {"pecho": "rugged", "pantalon": "rugged", "botas": "hide_rawhide", "guantes": "hide_rawhide", "cinturon": "hide_rawhide", "hombreras": "hide_primal", "espalda": "hide_primal", "sombrero": "woolly_wintercap"}, "tintes": {}},
	"cazadora": {"n": "Cazadora", "d": "Arco. Ataca de lejos y se mueve rápido.", "col": "8fe6ff", "arma": "daga", "arco": "arco_largo", "dif": 2, "icono": "astas",
		"pas": "Una flecha más, disparo un 20 % antes y +6 % de velocidad.", "b": {"flechas": 1.0, "cd_arco": 0.2, "dmg_arco": 0.2, "vel": 0.06, "hp": -10.0},
		"pod": ["Abanico", "Siete flechas que atraviesan mientras saltas hacia atrás.", 5.5], "ult": ["Lluvia de astas", "Durante 6 s caen lanzas de luz sobre las criaturas cercanas."],
		"ropa": {"pecho": "cloth_druid", "pantalon": "cloth_druid", "botas": "hide_leather", "guantes": "hide_leather", "cinturon": "hide_leather", "hombreras": "hide_leather", "espalda": "cloth_druid", "sombrero": "hood"}, "tintes": {}},
	"farolero": {"n": "Farolero", "d": "Bastón de brasa. Todo lo que toca estalla.", "col": "ff7a4a", "arma": "baston", "dif": 2, "icono": "ascuas", "req": ["zona", "bosque", 1, "Vence al jefe del Bosque de Ceniza"],
		"pas": "Un 15 % de las bajas estalla y tus golpes queman.", "b": {"explota": 0.15, "quema": 4.0, "hp": -10.0},
		"pod": ["Gran brasa", "Una bola enorme que estalla y deja fuego en el suelo.", 6.0], "ult": ["Hoguera viva", "Tres anillos de fuego y 8 s en los que toda baja estalla."],
		"ropa": {"pecho": "cloth_sunsilk", "pantalon": "cloth_sunsilk", "botas": "cloth_sunsilk", "guantes": "cloth_sunsilk", "cinturon": "cardinal", "hombreras": "cloth_sunsilk", "espalda": "cloth_sunsilk", "sombrero": "wanderers_hat"}, "tintes": {}},
	"sombra": {"n": "Sombra", "d": "Dagas. Críticos y veneno, pero poca vida.", "col": "b48cff", "arma": "daga", "dif": 3, "icono": "mecha", "req": ["cont", "max_bajas", 500, "Vence a 500 criaturas en una noche"],
		"pas": "+15 % de críticos y tus golpes envenenan.", "b": {"crit": 0.15, "veneno": 3.5, "hp": -25.0, "vel": 0.05},
		"pod": ["Paso sombrío", "Cruzas a través de ellas, las hieres y las envenenas.", 4.5], "ult": ["Apagón", "5 s invisible: te pierden de vista y todo golpe es crítico."],
		"ropa": {"pecho": "assassin", "pantalon": "assassin", "botas": "assassin", "guantes": "assassin", "cinturon": "assassin", "hombreras": "assassin", "espalda": "cloth_moonweave", "sombrero": "hood_dark"}, "tintes": {"espalda": "2a2438"}},
	"campanera": {"n": "Campanera", "d": "Mazo. Aturde, empuja y aguanta.", "col": "ffd76a", "arma": "mazo", "dif": 2, "icono": "campana", "req": ["zona", "marjal", 1, "Vence al jefe del Marjal Hondo"],
		"pas": "Un 25 % de tus golpes aturde y recibes un 8 % menos.", "b": {"aturde": 0.25, "red": 0.08, "hp": 15.0, "vel": -0.03},
		"pod": ["Mazazo", "Una onda que hiere, empuja y aturde 1,6 s.", 7.0], "ult": ["Tañido mayor", "Tres campanadas enormes que aturden todo lo que hay en pantalla."],
		"ropa": {"pecho": "mail_bronze", "pantalon": "mail_bronze", "botas": "mail_bronze", "guantes": "mail_bronze", "cinturon": "cardinal", "hombreras": "mail_bronze", "espalda": "mail_bronze", "sombrero": "crown"}, "tintes": {}},
	"boticaria": {"n": "Boticaria", "d": "Cetro. Venenos, charcos y curas.", "col": "8fd060", "arma": "cetro", "dif": 2, "icono": "raicilla", "req": ["cont", "combos", 40, "Consigue 40 combinaciones de estados"],
		"pas": "Tus golpes envenenan y cada baja cura un poco.", "b": {"veneno": 4.0, "sangre": 0.06, "hp": -5.0},
		"pod": ["Frasco volátil", "Tres frascos que dejan charcos de veneno.", 6.5], "ult": ["Miasma", "7 s de nube a tu alrededor: envenena, frena y te cura."],
		"ropa": {"pecho": "witch", "pantalon": "witch", "botas": "witch", "guantes": "witch", "cinturon": "cloth_green", "hombreras": "witch", "espalda": "misc_backpack", "sombrero": "turban"}, "tintes": {}},
	"raizal": {"n": "Raizal", "d": "Cetro. Brotes aliados que pelean por ti.", "col": "a8d070", "arma": "cetro", "dif": 2, "icono": "lucier", "req": ["cont", "bajas", 3000, "Vence a 3.000 criaturas en total"],
		"pas": "Cada 5 s nace un brote que hiere a lo cercano.", "b": {"dmg_debil": 0.15, "hp": 5.0},
		"pod": ["Raíces hondas", "Una fila de raíces hiere y sujeta.", 6.5], "ult": ["Bosque en pie", "Seis brotes mayores durante 9 s."],
		"ropa": {"pecho": "twigsleaves", "pantalon": "twigsleaves", "botas": "twigsleaves", "guantes": "twigsleaves", "cinturon": "twigsleaves", "hombreras": "twigsleaves", "espalda": "savage", "sombrero": "gnarling_mask"}, "tintes": {}},
	"guardian": {"n": "Guardián", "d": "Maza y guardia. Para golpes y los devuelve.", "col": "cfd6e2", "arma": "maza", "dif": 1, "icono": "cota", "req": ["cont", "paradas", 25, "Para 25 golpes justo a tiempo"],
		"pas": "La parada dura un 50 % más y la guardia gasta la mitad.", "b": {"red": 0.08, "hp": 20.0, "vel": -0.03},
		"pod": ["Embate", "Cargas con el escudo: empuja y aturde.", 6.0], "ult": ["Muralla", "6 s sin recibir daño y aturdes lo que se acerca."],
		"ropa": {"pecho": "mail_steel", "pantalon": "mail_steel", "botas": "mail_steel", "guantes": "mail_steel", "cinturon": "leather_plate", "hombreras": "mail_steel", "espalda": "mail_steel", "sombrero": "spikeguard"}, "tintes": {}},
	"escarcha": {"n": "Escarcha", "d": "Bastón de hielo. Frena, congela y rompe.", "col": "9fd8ff", "arma": "baston", "dif": 2, "icono": "cristal", "req": ["zona", "cumbre", 1, "Vence al jefe de la Cumbre"],
		"pas": "Tus golpes hielan. Lo congelado se rompe.", "b": {"hiela": 0.16, "rad": 0.05, "hp": -8.0},
		"pod": ["Lanzas de hielo", "Cinco carámbanos que atraviesan y hielan.", 6.0], "ult": ["Noche blanca", "Congela todo lo que ves y graniza 6 s."],
		"ropa": {"pecho": "boreal", "pantalon": "boreal", "botas": "boreal", "guantes": "boreal", "cinturon": "boreal", "hombreras": "boreal", "espalda": "boreal", "sombrero": "boreal_warhelm"}, "tintes": {}},
	"lancera": {"n": "Lancera", "d": "Lanza. Embiste en línea sin parar.", "col": "ffe08a", "arma": "lanza", "dif": 2, "icono": "astas", "req": ["cont", "alba", 1, "Llega al alba una vez"],
		"pas": "+6 % de velocidad y de críticos. Corriendo pegas un 15 % más.", "b": {"vel": 0.06, "crit": 0.06},
		"pod": ["Embestida", "Atraviesas siete metros hiriendo a todo.", 4.8], "ult": ["Carga del alba", "5 s de carrera: arrollas lo que tocas."],
		"ropa": {"pecho": "mail_orichalcum", "pantalon": "mail_orichalcum", "botas": "mail_orichalcum", "guantes": "mail_orichalcum", "cinturon": "ferocious", "hombreras": "mail_orichalcum", "espalda": "mail_orichalcum", "sombrero": "winged_coronet"}, "tintes": {}},
	"ballestero": {"n": "Ballestero", "d": "Ballesta y torretas. Prepara el terreno.", "col": "e0b070", "arma": "daga", "arco": "ballesta", "dif": 3, "icono": "semilla", "req": ["zona", "dunas", 1, "Vence al jefe de las Dunas"],
		"pas": "Tus torretas duran un 25 % más. +15 % de daño con arco.", "b": {"dmg_arco": 0.15, "hp": -5.0},
		"pod": ["Torreta", "Planta una torreta 12 s. Hasta tres a la vez.", 7.0], "ult": ["Batería", "Cinco torretas a la vez durante 9 s."],
		"ropa": {"pecho": "leather_plate", "pantalon": "miner", "botas": "leather_plate", "guantes": "leather_plate", "cinturon": "leather_plate", "hombreras": "misc_leather_iron_0", "espalda": "npc_back_backpack_blue", "sombrero": "helmet"}, "tintes": {}}}

## Farol y planeador de cada clase, si no eliges otro
const LUZ := {"vigia": ["tin_torch", "basic_red"], "lenador": ["red_0", "leaves"], "cazadora": ["green_0", "woodraptor"], "farolero": ["pumpkin", "sunset"], "sombra": ["magic_lantern", "cultists"], "campanera": ["crux", "basic_white"], "boticaria": ["geode_purp", "moth"], "raizal": ["luminous_bloom", "cloverleaf"], "guardian": ["black_0", "blue"], "escarcha": ["frozen_heart", "winter_wings"], "lancera": ["polaris", "butterfly2"], "ballestero": ["delvers_lamp", "tephras"]}
const FAROLES := {"": "El de la clase", "mio": "Farol sencillo", "tin_torch": "Tea de lata", "black_0": "Farol negro", "red_0": "Farol rojo", "green_0": "Farol verde", "blue_0": "Farol azul", "magic_lantern": "Farol encantado", "geode_purp": "Geoda", "pumpkin": "Calabaza", "polaris": "Estrella polar", "bloodmoon": "Luna de sangre", "crux": "Cruz de luz", "delvers_lamp": "Lámpara de minero", "seeking_eye": "Ojo que busca", "divers_light": "Luz de buzo", "frozen_heart": "Corazón helado", "luminous_bloom": "Flor de luz"}
const ALAS := {"": "El de la clase", "basic_red": "Lona roja", "basic_white": "Lona blanca", "blue": "Halcón azul", "butterfly1": "Mariposa azul", "butterfly2": "Monarca", "butterfly3": "Mariposa violeta", "moth": "Polilla", "cloverleaf": "Trébol", "leaves": "Hojas", "sandraptor": "Plumas de arena", "snowraptor": "Plumas de nieve", "woodraptor": "Plumas de fronda", "sunset": "Ocaso", "moonrise": "Luna naciente", "cultists": "Culto", "winter_wings": "Alas de invierno", "tephras": "Ceniza"}

## Conjuntos de antes de la 0.989: quien no tocó su ropa estrena el nuevo
const ANTES := {"vigia": ["adventurer", "adventurer", "adventurer", "adventurer", "", "", "misc_short_0", ""], "lenador": ["rugged", "rugged", "hide_rawhide", "hide_rawhide", "hide_rawhide", "hide_rawhide", "", ""], "cazadora": ["cloth_druid", "cloth_druid", "cloth_druid", "hide_leather", "hide_leather", "", "misc_short_1", "hood"], "farolero": ["cloth_sunsilk", "cloth_sunsilk", "cloth_sunsilk", "cloth_sunsilk", "", "cloth_sunsilk", "cloth_sunsilk", ""], "sombra": ["assassin", "assassin", "assassin", "assassin", "assassin", "assassin", "", "thief"], "campanera": ["mail_bronze", "mail_bronze", "mail_bronze", "mail_bronze", "", "mail_bronze", "mail_bronze", ""], "boticaria": ["alchemist", "alchemist", "hide_leather", "hide_leather", "", "", "", ""], "raizal": ["cloth_green", "cloth_druid", "cloth_druid", "cloth_druid", "", "", "", ""], "guardian": ["mail_steel", "mail_steel", "mail_steel", "mail_steel", "", "mail_steel", "", ""], "escarcha": ["boreal", "boreal", "boreal", "boreal", "", "", "", ""], "lancera": ["ferocious", "ferocious", "ferocious", "ferocious", "", "", "", ""], "ballestero": ["miner", "leather_plate", "leather_plate", "leather_plate", "", "", "", ""]}
static func estrena(pj: Dictionary) -> void:
	if pj["asp"].get("r989", false): return
	pj["asp"]["r989"] = true
	var a: Array = ANTES.get(pj["clase"], [])
	var i := 0
	for h: String in ["pecho", "pantalon", "botas", "guantes", "cinturon", "hombreras", "espalda", "sombrero"]:
		if a.is_empty() or pj["asp"]["ropa"].get(h, "") != a[i]: return
		i += 1
	pj["asp"]["ropa"] = C[pj["clase"]]["ropa"].duplicate(); pj["asp"]["tintes"] = C[pj["clase"]]["tintes"].duplicate()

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
