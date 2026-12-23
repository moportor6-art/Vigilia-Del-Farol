class_name Zonas
extends RefCounted
## Las seis tierras sin luz. Todo por datos: suelo, decorado, criaturas, jefe, luz y música.
## especies: papel -> criatura. Papeles: andar, rapido, tira, duro, salta, bum, mole
## decorado: modelo -> [mínimo, máximo por trozo de 16 m, radio sólido (0 = se atraviesa)]

const ORDEN := ["bosque", "marjal", "dunas", "cumbre", "galerias", "costa"]
const Z := {
	"bosque": {"n": "Bosque de Ceniza", "d": "Donde empezó la noche.", "suelo": ["66734a", "77707a", "96603c", "8d765a"],
		"cielo": "1a2130", "luz": "a9b8e8", "amb": "7f93b8", "mus": "m_bosque", "jefe": "ciervo", "jefes": ["Cuernohueco", "Cuernohueco, el que vuelve", "La Última Noche"],
		"esp": {"andar": ["seta", "brote"], "rapido": ["polilla", "buho"], "tira": ["bufido"], "duro": ["raiz", "tronco"], "salta": ["lobo"], "bum": ["vejiga"], "mole": ["arbolon"]},
		"deco": {"ocre1": [0, 2, 0.45], "ocre2": [0, 2, 0.45], "alamo1": [0, 1, 0.35], "alamo2": [0, 1, 0.35], "pino2": [0, 1, 0.55], "tocon1": [0, 1, 0.8], "roca1": [0, 1, 0.8], "roca2": [0, 1, 0.7], "hito": [0, 1, 0.45, 0.2], "pasto1": [8, 14, 0], "pasto2": [6, 12, 0], "helecho1": [2, 6, 0], "hongo1": [0, 3, 0], "hongo2": [0, 3, 0], "flor1": [1, 4, 0]}},
	"marjal": {"n": "Marjal Hondo", "d": "El barro respira.", "suelo": ["4c5b36", "3b4a3a", "5a4a34", "2f5a5a"],
		"cielo": "16241f", "luz": "9cc7a8", "amb": "7aa38f", "mus": "m_marjal", "jefe": "madre_lodo", "jefes": ["Madre del Lodo", "Madre del Lodo, hambrienta", "El Marjal despierta"],
		"esp": {"andar": ["rana", "caracol"], "rapido": ["polilla", "murcielago"], "tira": ["tragona"], "duro": ["cocodrilo", "oruga_musgo"], "salta": ["vibora"], "bum": ["vejiga"], "mole": ["trol_pantano"]},
		"deco": {"sauce1": [0, 1, 0.7], "sauce2": [0, 1, 0.7], "tocon2": [0, 2, 0.75], "roca3": [0, 1, 0.7], "junco1": [4, 9, 0], "junco2": [4, 9, 0], "hoja1": [1, 4, 0], "hoja2": [0, 2, 0], "helecho2": [3, 7, 0], "hongo2": [1, 4, 0], "flor2": [0, 3, 0]}},
	"dunas": {"n": "Dunas de Vidrio", "d": "La arena guarda lo que se traga.", "suelo": ["c4a468", "b08c56", "a8744a", "d3bb86"],
		"cielo": "2a2030", "luz": "d9b9d0", "amb": "a08fa8", "mus": "m_dunas", "jefe": "rey_cantaro", "jefes": ["Rey Cántaro", "Rey Cántaro, agrietado", "El trono vacío"],
		"esp": {"andar": ["oruga_arena", "antilope"], "rapido": ["lagarto_sol", "buho"], "tira": ["bufido"], "duro": ["tiburon_arena", "hormigaleon"], "salta": ["hiena"], "bum": ["vejiga"], "mole": ["golem_barro"]},
		"deco": {"cacto1": [0, 2, 0.5], "cacto2": [0, 1, 0.4], "palma1": [0, 1, 0.35], "palma2": [0, 1, 0.35], "roca2": [0, 1, 0.75], "cacto3": [0, 3, 0], "cacto4": [0, 2, 0], "seco1": [1, 4, 0], "seco2": [1, 3, 0], "hueso1": [0, 2, 0], "hueso2": [0, 1, 0]}},
	"cumbre": {"n": "Cumbre Muda", "d": "Aquí hasta el eco se congela.", "suelo": ["c8d4e0", "a9bccd", "8b97a8", "dfe8f0"],
		"cielo": "1c2a42", "luz": "bcd0ff", "amb": "8aa0cc", "mus": "m_cumbre", "jefe": "aliento_blanco", "jefes": ["Aliento Blanco", "Aliento Blanco, herido", "El invierno largo"],
		"esp": {"andar": ["yak"], "rapido": ["buho_nieve", "raptor_nieve"], "tira": ["bufido"], "duro": ["mamut"], "salta": ["lobo_hielo"], "bum": ["vejiga"], "mole": ["yeti"]},
		"deco": {"pinonieve1": [0, 1, 0.6], "pinonieve2": [0, 2, 0.5], "hielo1": [0, 1, 0.7], "hielo2": [0, 1, 0.55], "hielo3": [0, 2, 0.5], "roca1": [0, 1, 0.8], "nieve1": [1, 3, 0], "nieve2": [1, 4, 0], "hueso2": [0, 1, 0]}},
	"galerias": {"n": "Galerías de Cristal", "d": "La luz de otros, enterrada.", "suelo": ["625d80", "50506c", "76627c", "6f769a"],
		"cielo": "0e0d18", "luz": "b3aeff", "amb": "9a98e0", "mus": "m_galerias", "jefe": "tejedora", "jefes": ["Tejedora Honda", "Tejedora Honda, madre de mil", "El último hilo"],
		"esp": {"andar": ["arana", "escarabajo"], "rapido": ["murcielago"], "tira": ["bufido"], "duro": ["oruga_lava", "mordisco_roca"], "salta": ["arana"], "bum": ["vejiga"], "mole": ["golem_piedra", "trol_cueva"]},
		"deco": {"gema1": [0, 1, 0.8], "gema2": [0, 1, 0.8], "gema3": [0, 1, 0.7], "veta1": [0, 1, 0.6], "roca1": [0, 2, 0.8], "roca3": [0, 1, 0.7], "cueva1": [0, 2, 0], "cueva2": [1, 4, 0], "cueva3": [0, 3, 0], "azul1": [4, 9, 0], "azul2": [4, 10, 0]}},
	"costa": {"n": "Costa Ahogada", "d": "El faro se apagó primero.", "suelo": ["b9a987", "8fa39a", "7d8f8a", "d2c6a4"],
		"cielo": "13283a", "luz": "9fd0e6", "amb": "7fa9bd", "mus": "m_costa", "jefe": "guardafaro", "jefes": ["Guardafaro", "Guardafaro, con marea alta", "Lo que trajo el mar"],
		"esp": {"andar": ["cangrejo", "foca"], "rapido": ["gaviota"], "tira": ["tragona"], "duro": ["cangrejo_soldado", "mordisco_mar"], "salta": ["cocodrilo_mar"], "bum": ["vejiga"], "mole": ["golem_coral"]},
		"deco": {"palma1": [0, 1, 0.35], "coral1": [0, 2, 0.45], "coral2": [0, 2, 0], "coral3": [0, 1, 0.4], "coral4": [0, 2, 0.45], "roca2": [0, 2, 0.75], "farola": [0, 1, 0.3, 0.25], "concha": [1, 4, 0], "junco2": [0, 3, 0], "hueso1": [0, 1, 0]}},
}

## minuto -> pesos por papel
const OLEADAS := [
	[0.0, {"andar": 1.0}], [1.0, {"andar": 1.0, "rapido": 0.6}], [2.5, {"andar": 1.0, "rapido": 0.8, "tira": 0.35}],
	[4.0, {"andar": 0.8, "rapido": 0.8, "tira": 0.35, "duro": 0.25}], [6.0, {"andar": 0.7, "rapido": 0.9, "salta": 0.4, "duro": 0.35, "bum": 0.35}],
	[8.5, {"andar": 0.5, "rapido": 0.8, "tira": 0.5, "salta": 0.6, "duro": 0.5, "bum": 0.4, "mole": 0.05}],
	[11.5, {"rapido": 1.0, "tira": 0.5, "salta": 0.8, "duro": 0.9, "bum": 0.6, "mole": 0.1}]]

const PAPEL := {
	"andar": {"hp": 14.0, "vel": 2.1, "dmg": 8.0, "xp": 1}, "rapido": {"hp": 9.0, "vel": 3.6, "dmg": 6.0, "xp": 1}, "tira": {"hp": 26.0, "vel": 1.9, "dmg": 9.0, "xp": 2, "tiro": 3.2},
	"duro": {"hp": 70.0, "vel": 1.5, "dmg": 16.0, "xp": 4}, "salta": {"hp": 24.0, "vel": 2.6, "dmg": 12.0, "xp": 2, "salto": 3.0}, "bum": {"hp": 20.0, "vel": 2.7, "dmg": 26.0, "xp": 2, "bum": true},
	"mole": {"hp": 320.0, "vel": 1.6, "dmg": 26.0, "xp": 14}, "jefe": {"hp": 1500.0, "vel": 2.3, "dmg": 24.0, "xp": 60, "jefe": true}}

## criatura -> [nombre, radio, voz, vuela]
const ESP := {
	"seta": ["Seta errante", 0.5, "seta"], "brote": ["Brote huraño", 0.4, ""], "polilla": ["Mosca de brasa", 0.45, "", true], "buho": ["Búho ciego", 0.45, "ave", true], "bufido": ["Bufido", 0.5, ""],
	"raiz": ["Jabalí terco", 0.6, "fiera"], "tronco": ["Tronco hueco", 0.55, ""], "lobo": ["Lobo gris", 0.5, "fiera"], "vejiga": ["Vejiga roja", 0.5, ""], "arbolon": ["Viejo del bosque", 1.2, "trol"], "ciervo": ["Cuernohueco", 1.3, "trol"],
	"rana": ["Rana gorda", 0.45, ""], "caracol": ["Caracol musgoso", 0.45, ""], "murcielago": ["Murciélago", 0.45, "", true], "tragona": ["Tragona", 0.5, "tragona"], "cocodrilo": ["Cocodrilo", 0.7, "reptil"], "oruga_musgo": ["Oruga de musgo", 0.5, ""], "vibora": ["Víbora azul", 0.6, "vibora"], "trol_pantano": ["Trol de pantano", 1.0, "trol"], "madre_lodo": ["Madre del Lodo", 1.5, "reptil"],
	"oruga_arena": ["Oruga de arena", 0.5, ""], "antilope": ["Antílope", 0.45, "antilope"], "lagarto_sol": ["Lagarto sol", 0.5, "reptil"], "tiburon_arena": ["Tiburón de arena", 0.6, "reptil"], "hormigaleon": ["Hormigaleón", 0.7, ""], "hiena": ["Hiena", 0.5, "fiera"], "golem_barro": ["Gólem de barro", 1.0, "trol"], "rey_cantaro": ["Rey Cántaro", 1.4, "trol"],
	"yak": ["Yak", 0.6, "yak"], "buho_nieve": ["Búho nival", 0.45, "ave", true], "raptor_nieve": ["Corredor blanco", 0.5, "reptil"], "mamut": ["Mamut joven", 1.1, "yak"], "lobo_hielo": ["Colmillo de hielo", 0.6, "fiera"], "yeti": ["Yeti", 1.0, "trol"], "aliento_blanco": ["Aliento Blanco", 1.4, "reptil"],
	"arana": ["Araña de gruta", 0.6, ""], "escarabajo": ["Escarabajo cornudo", 0.6, ""], "oruga_lava": ["Oruga de lava", 0.5, ""], "mordisco_roca": ["Mordisco de roca", 0.6, "reptil"], "golem_piedra": ["Gólem de piedra", 1.1, "trol"], "trol_cueva": ["Trol de cueva", 1.0, "trol"], "tejedora": ["Tejedora Honda", 1.6, "vibora"],
	"cangrejo": ["Cangrejo", 0.5, ""], "foca": ["Foca arisca", 0.5, ""], "gaviota": ["Frailecillo", 0.45, "ave", true], "cangrejo_soldado": ["Cangrejo soldado", 0.55, ""], "mordisco_mar": ["Mordisco de arrecife", 0.6, "reptil"], "cocodrilo_mar": ["Cocodrilo marino", 0.7, "reptil"], "golem_coral": ["Gólem de coral", 1.0, "trol"], "guardafaro": ["Guardafaro", 1.5, "trol"]}

static func ficha(id: String, papel: String) -> Dictionary:
	var b: Dictionary = PAPEL[papel].duplicate()
	b["r"] = ESP[id][1]; b["voz"] = ESP[id][2]; b["papel"] = papel
	if ESP[id].size() > 3: b["vuela"] = true
	b["paso"] = 11.0 if b.has("vuela") or papel in ["rapido", "salta"] else 5.0 if papel in ["mole", "jefe"] else 8.0
	return b

static func abierta(datos: Dictionary, id: String) -> bool:
	var i := ORDEN.find(id)
	return i == 0 or int(datos["zonas"].get(ORDEN[i - 1], 0)) >= 2
