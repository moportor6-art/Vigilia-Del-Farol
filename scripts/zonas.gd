class_name Zonas
extends RefCounted
## Las diez tierras sin luz. Todo por datos: suelo, decorado, criaturas, jefe, luz y música.
## especies: papel -> criatura. Papeles: andar, rapido, tira, duro, salta, bum, mole
## decorado: modelo -> [mínimo, máximo por trozo de 16 m, radio sólido (0 = se atraviesa)]

const ORDEN := ["bosque", "marjal", "dunas", "cumbre", "galerias", "costa", "selva", "quemada", "cielo", "fondo"]
## 1.71: mapas aparte, con edificios enteros. id -> [dureza, mapa del que dependen, texto del candado]
const MAPAS := {"castillo": [3.0, "dunas", "Vence 2 jefes en Dunas"], "templo": [3.6, "cumbre", "Vence 2 jefes en Cumbre"], "guarida": [4.0, "galerias", "Vence 2 jefes en Galerías"],
	"capilla": [4.2, "costa", "Vence 2 jefes en Costa"], "nido": [4.0, "selva", "Vence 2 jefes en Selva"], "brasa": [5.0, "quemada", "Vence 2 jefes en Tierra Quemada"]}
## Los mapas viajan en su propio paquete: puede que aún se esté bajando
static func hay(id: String) -> bool: return not MAPAS.has(id) or FileAccess.file_exists("res://modelos/mapa_%s.bin" % id)
static func todas() -> Array: return ORDEN + MAPAS.keys()
const Z := {
	"castillo": {"n": "Castillo de la Luna Roja", "d": "Las luces de dentro siguen encendidas. Nadie las encendió.", "suelo": ["4e4a52", "3a383e", "5a5660", "6a6070"],
		"cielo": "1c1020", "luz": "ffb0b8", "amb": "9a84a8", "mus": "m_galerias", "eco": "galerias", "farol": "ff9a50", "jefe": "heredera", "jefes": ["La Heredera", "La Heredera, con hambre", "La Luna Roja en persona"],
		"esp": {"andar": ["sirviente", "rata"], "rapido": ["murcielago_rojo", "murcielago_pardo", "murcielago"], "tira": ["arlequin"], "duro": ["huesos", "maldito", "jiangshi"], "salta": ["barghest"], "bum": ["vejiga"], "mole": ["verdugo", "licantropo"]},
		"deco": {}},
	"templo": {"n": "Templo Hueco", "d": "Mil soldados de barro esperan una orden. Alguien se la dio.", "suelo": ["8a7a58", "586c3e", "a0522e", "9a9078"],
		"cielo": "1e2430", "luz": "ffdcae", "amb": "8c9ab4", "mus": "m_dunas", "eco": "galerias", "farol": "ffb45a", "jefe": "mariscal", "jefes": ["El Mariscal de Barro", "El Mariscal, vuelto a cocer", "La Orden que nadie retiró"],
		"esp": {"andar": ["haniwa_soldado"], "rapido": ["cuervo", "raptor_arena", "murcielago_pardo"], "tira": ["haniwa_arquero"], "duro": ["haniwa_guardia", "corcel_barro"], "salta": ["cantaro_filo", "leon"], "bum": ["cantaro_bomba"], "mole": ["golem_barro", "cantaro_porra", "oni_rojo"]},
		"deco": {}},
	"guarida": {"n": "Guarida del Culto", "d": "Rezan en voz baja para no despertar a quien les contesta.", "suelo": ["4a4254", "3c3646", "5a5068", "6a3a88"],
		"cielo": "120c1c", "luz": "d8b0ff", "amb": "9080b8", "mus": "m_galerias", "eco": "galerias", "farol": "c078ff", "jefe": "mente_mayor", "jefes": ["La Voz del Culto", "La Voz, sin máscara", "Lo que contestaba"],
		"esp": {"andar": ["husk", "rata"], "rapido": ["murcielago", "murcielago_rojo"], "tira": ["brujo"], "duro": ["maldito", "huesos", "husk"], "salta": ["sabueso", "barghest"], "bum": ["vejiga"], "mole": ["verdugo", "ahogado"]},
		"deco": {}},
	"capilla": {"n": "Capilla del Mar", "d": "La marea entra a misa todas las noches.", "suelo": ["c8d0d4", "b0c4d0", "ccc09c", "4a8ab0"],
		"cielo": "102a40", "luz": "c8e8ff", "amb": "8ab0c8", "mus": "m_costa", "eco": "costa", "farol": "ffd890", "jefe": "obispo_mayor", "jefes": ["El Obispo de la Marea", "El Obispo, con marea alta", "El sermón del fondo"],
		"esp": {"andar": ["sahagin_lanza", "cangrejo"], "rapido": ["gaviota", "elbst"], "tira": ["sahagin_arco", "sahagin_mago"], "duro": ["cangrejo_soldado", "dagonita"], "salta": ["kelpie", "akhlut"], "bum": ["vejiga"], "mole": ["golem_coral", "guerrero_marea"]},
		"deco": {}},
	"brasa": {"n": "Corazón de Brasa", "d": "Una fragua que nadie apagó. Todavía martillea.", "suelo": ["4a3c3a", "3a3230", "6a4030", "8a4a2a"],
		"cielo": "2a0e08", "luz": "ffc090", "amb": "c08a78", "mus": "m_dunas", "eco": "quemada", "farol": "ff7a30", "jefe": "ascua_madre", "jefes": ["Ascua Madre", "Ascua Madre, avivada", "El corazón, latiendo"],
		"esp": {"andar": ["enano", "salamandra"], "rapido": ["murcielago_rojo", "polilla"], "tira": ["ceniza_mago", "driggle"], "duro": ["ceniza_hacha", "guardallama", "dracolava"], "salta": ["sabueso"], "bum": ["cantaro_bomba"], "mole": ["minotauro", "gigante_fuego"]},
		"deco": {}},
	"nido": {"n": "Nido de la Viuda", "d": "No es niebla. Es seda.", "suelo": ["4e4642", "423c3c", "5e5248", "8a8a94"],
		"cielo": "0c0c14", "luz": "b8c0f0", "amb": "8a90c0", "mus": "m_galerias", "eco": "galerias", "farol": "8ad0ff", "jefe": "viuda_reina", "jefes": ["La Viuda", "La Viuda, de luto", "Mil ojos abiertos"],
		"esp": {"andar": ["arana", "escarabajo"], "rapido": ["murcielago", "murcielago_pardo"], "tira": ["tragona"], "duro": ["escarabajo_hoja", "oruga_musgo", "hormigaleon"], "salta": ["viuda", "arana"], "bum": ["vejiga"], "mole": ["trol_cueva", "golem_piedra"]},
		"deco": {}},
	"bosque": {"n": "Bosque de Ceniza", "d": "Donde empezó la noche.", "suelo": ["66734a", "77707a", "96603c", "8d765a"],
		"cielo": "1a2130", "luz": "a9b8e8", "amb": "7f93b8", "mus": "m_bosque", "jefe": "ciervo", "jefes": ["Cuernohueco", "Cuernohueco, el que vuelve", "La Última Noche"],
		"esp": {"andar": ["seta", "brote", "venado", "castor", "cerdo", "limo_verde"], "rapido": ["polilla", "buho", "liebre_cuerno", "zorro_ala"], "tira": ["mofeta"], "duro": ["raiz", "tronco", "trufero", "puas", "colmillar"], "salta": ["lobo"], "bum": ["vejiga"], "mole": ["arbolon", "ogro", "licantropo", "ngoubou"]},
		"deco": {"ocre1": [0, 2, 0.45], "ocre2": [0, 2, 0.45], "alamo1": [0, 1, 0.35], "alamo2": [0, 1, 0.35], "pino2": [0, 1, 0.55], "tocon1": [0, 1, 0.8], "roca1": [0, 1, 0.8], "roca2": [0, 1, 0.7], "hito": [0, 1, 0.45, 0.2], "pasto1": [8, 14, 0], "pasto2": [6, 12, 0], "helecho1": [2, 6, 0], "hongo1": [0, 3, 0], "hongo2": [0, 3, 0], "flor1": [1, 4, 0]}},
	"marjal": {"n": "Marjal Hondo", "d": "El barro respira.", "suelo": ["4c5b36", "3b4a3a", "5a4a34", "2f5a5a"],
		"cielo": "16241f", "luz": "9cc7a8", "amb": "7aa38f", "mus": "m_marjal", "jefe": "madre_lodo", "jefes": ["Madre del Lodo", "Madre del Lodo, hambrienta", "El Marjal despierta"],
		"esp": {"andar": ["rana", "caracol", "pato", "limo_morado"], "rapido": ["polilla", "murcielago", "ganso", "rata"], "tira": ["tragona", "saurio_oculto"], "duro": ["cocodrilo", "oruga_musgo", "caiman", "draco_musgo", "kappa"], "salta": ["vibora", "saurio"], "bum": ["vejiga"], "mole": ["trol_pantano", "catoblepas", "wendigo"]},
		"deco": {"sauce1": [0, 1, 0.7], "sauce2": [0, 1, 0.7], "tocon2": [0, 2, 0.75], "roca3": [0, 1, 0.7], "junco1": [4, 9, 0], "junco2": [4, 9, 0], "hoja1": [1, 4, 0], "hoja2": [0, 2, 0], "helecho2": [3, 7, 0], "hongo2": [1, 4, 0], "flor2": [0, 3, 0]}},
	"dunas": {"n": "Dunas de Vidrio", "d": "La arena guarda lo que se traga.", "suelo": ["c4a468", "b08c56", "a8744a", "d3bb86"],
		"cielo": "2a2030", "luz": "d9b9d0", "amb": "a08fa8", "mus": "m_dunas", "jefe": "rey_cantaro", "jefes": ["Rey Cántaro", "Rey Cántaro, agrietado", "El trono vacío"],
		"esp": {"andar": ["oruga_arena", "antilope", "cebra", "pangolin", "varano", "cactido", "limo_ocre"], "rapido": ["lagarto_sol", "buho", "raptor_arena"], "tira": ["cantaro_arco"], "duro": ["tiburon_arena", "hormigaleon", "camello"], "salta": ["hiena", "leon", "cantaro_filo"], "bum": ["cantaro_bomba"], "mole": ["golem_barro", "cantaro_porra", "odonto"]},
		"deco": {"cacto1": [0, 2, 0.5], "cacto2": [0, 1, 0.4], "palma1": [0, 1, 0.35], "palma2": [0, 1, 0.35], "roca2": [0, 1, 0.75], "cacto3": [0, 3, 0], "cacto4": [0, 2, 0], "seco1": [1, 4, 0], "seco2": [1, 3, 0], "hueso1": [0, 2, 0], "hueso2": [0, 1, 0]}},
	"cumbre": {"n": "Cumbre Muda", "d": "Aquí hasta el eco se congela.", "suelo": ["c8d4e0", "a9bccd", "8b97a8", "dfe8f0"],
		"cielo": "1c2a42", "luz": "bcd0ff", "amb": "8aa0cc", "mus": "m_cumbre", "jefe": "aliento_blanco", "jefes": ["Aliento Blanco", "Aliento Blanco, herido", "El invierno largo"],
		"esp": {"andar": ["yak", "pinguino", "oveja"], "rapido": ["buho_nieve", "raptor_nieve", "liebre"], "tira": ["adlet"], "duro": ["mamut", "morsa", "boreal_martillo"], "salta": ["lobo_hielo", "muflon"], "bum": ["vejiga"], "mole": ["yeti", "wendigo", "tursus", "oni_azul"]},
		"deco": {"pinonieve1": [0, 1, 0.6], "pinonieve2": [0, 2, 0.5], "hielo1": [0, 1, 0.7], "hielo2": [0, 1, 0.55], "hielo3": [0, 2, 0.5], "roca1": [0, 1, 0.8], "nieve1": [1, 3, 0], "nieve2": [1, 4, 0], "hueso2": [0, 1, 0]}},
	"galerias": {"n": "Galerías de Cristal", "d": "La luz de otros, enterrada.", "suelo": ["625d80", "50506c", "76627c", "6f769a"],
		"cielo": "0e0d18", "luz": "b3aeff", "amb": "9a98e0", "mus": "m_galerias", "jefe": "tejedora", "jefes": ["Tejedora Honda", "Tejedora Honda, madre de mil", "El último hilo"],
		"esp": {"andar": ["arana", "escarabajo", "limo_pardo", "gnomo"], "rapido": ["murcielago", "rata", "murcielago_pardo"], "tira": ["maldito"], "duro": ["oruga_lava", "mordisco_roca", "mogwai", "huesos"], "salta": ["arana", "viuda"], "bum": ["vejiga"], "mole": ["golem_piedra", "trol_cueva", "golem_hierro", "verdugo"]},
		"deco": {"gema1": [0, 1, 0.8], "gema2": [0, 1, 0.8], "gema3": [0, 1, 0.7], "veta1": [0, 1, 0.6], "roca1": [0, 2, 0.8], "roca3": [0, 1, 0.7], "cueva1": [0, 2, 0], "cueva2": [1, 4, 0], "cueva3": [0, 3, 0], "azul1": [4, 9, 0], "azul2": [4, 10, 0]}},
	"costa": {"n": "Costa Ahogada", "d": "El faro se apagó primero.", "suelo": ["b9a987", "8fa39a", "7d8f8a", "d2c6a4"],
		"cielo": "13283a", "luz": "9fd0e6", "amb": "7fa9bd", "mus": "m_costa", "jefe": "guardafaro", "jefes": ["Guardafaro", "Guardafaro, con marea alta", "Lo que trajo el mar"],
		"esp": {"andar": ["cangrejo", "foca", "dodo"], "rapido": ["gaviota", "tucan"], "tira": ["tragona"], "duro": ["cangrejo_soldado", "mordisco_mar", "saurio_fuerte"], "salta": ["cocodrilo_mar", "kelpie"], "bum": ["vejiga"], "mole": ["golem_coral", "guiverno_mar"]},
		"deco": {"palma1": [0, 1, 0.35], "coral1": [0, 2, 0.45], "coral2": [0, 2, 0], "coral3": [0, 1, 0.4], "coral4": [0, 2, 0.45], "roca2": [0, 2, 0.75], "farola": [0, 1, 0.3, 0.25], "concha": [1, 4, 0], "junco2": [0, 3, 0], "hueso1": [0, 1, 0]}},
	"selva": {"n": "Selva Ciega", "d": "Las hojas taparon hasta la última estrella.", "suelo": ["46593c", "5a6e48", "5b4a38", "6d7a4a"],
		"cielo": "10231a", "luz": "a8e0a0", "amb": "78a888", "mus": "m_marjal", "jefe": "hidra", "jefes": ["Hidra de Raíz", "Hidra de Raíz, dos veces cortada", "La selva entera"],
		"esp": {"andar": ["gecko", "gorgojo", "holladon"], "rapido": ["loro", "raptor_selva", "tucan", "cacatua", "periquito"], "tira": ["lengua", "cocatriz"], "duro": ["mordisco_raiz", "escarabajo_hoja", "panda"], "salta": ["tigre", "smilodon"], "bum": ["vejiga"], "mole": ["golem_madera", "elefante", "archaeos", "ntouka"]},
		"deco": {"selva1": [0, 1, 0.5], "selva2": [0, 1, 0.5], "selva3": [0, 2, 0.45], "tocon2": [0, 1, 0.75], "roca3": [0, 1, 0.7], "hselva1": [1, 3, 0], "hselva2": [2, 4, 0], "proja1": [1, 4, 0], "proja2": [1, 3, 0], "planta1": [1, 3, 0], "planta2": [1, 3, 0], "florroja": [0, 3, 0], "florrosa": [0, 2, 0]}},
	"quemada": {"n": "Tierra Quemada", "d": "Aquí la luz no se apagó: se volvió loca.", "suelo": ["5a4540", "6d4a3c", "443836", "8a5432"],
		"cielo": "2a120e", "luz": "ffc8a0", "amb": "c09080", "mus": "m_dunas", "jefe": "dragon", "jefes": ["Cinder, la que duerme", "Cinder, despierta", "El último incendio"],
		"esp": {"andar": ["salamandra", "cornudo", "dodarock", "limo_rojo"], "rapido": ["murcielago_rojo"], "tira": ["driggle", "brujo"], "duro": ["dracolava", "oruga_lava", "tarasca", "corcel_barro", "grolgar"], "salta": ["sabueso", "barghest"], "bum": ["cantaro_bomba"], "mole": ["minotauro", "gigante_fuego", "oni_rojo"]},
		"deco": {"quem1": [0, 1, 0.35], "quem2": [0, 1, 0.45], "tocon1": [0, 1, 0.8], "roca1": [0, 2, 0.8], "roca2": [0, 1, 0.7], "fuegob": [0, 1, 0.5, 0.4], "ascuas": [1, 4, 0], "muerta1": [1, 4, 0], "muerta2": [1, 3, 0], "hueso1": [0, 2, 0], "hueso2": [0, 1, 0]}},
	"cielo": {"n": "Islas del Cielo", "d": "Tan arriba que se oye respirar a la luna.", "suelo": ["8fae7a", "a8b8c8", "b8a890", "d8dcec"],
		"cielo": "26325a", "luz": "d8dcff", "amb": "a0a8d8", "mus": "m_cumbre", "jefe": "guiverno_nube", "jefes": ["Velo Lila", "Velo Lila, sin paciencia", "La tormenta con alas"],
		"esp": {"andar": ["cabra", "alpaca", "llama", "burro"], "rapido": ["cuervo", "aguila"], "tira": ["pavo"], "duro": ["alce", "vaca", "toro", "yale"], "salta": ["leopardo", "hirdrasil"], "bum": ["vejiga"], "mole": ["ciclope", "guiverno_prado"]},
		"deco": {"nube1": [0, 2, 0.35], "nube2": [0, 1, 0.45], "nube3": [0, 1, 0.35], "roca2": [0, 1, 0.75], "hito": [0, 1, 0.45, 0.25], "diamante": [0, 1, 0.5, 0.3], "florblanca": [2, 6, 0], "florlila": [1, 5, 0], "pastoc": [4, 9, 0], "flor1": [0, 3, 0]}},
	"fondo": {"n": "Fondo del Mar", "d": "La luz del faro cayó hasta aquí y nadie bajó a buscarla.", "suelo": ["3f6a78", "2f5468", "5a7a70", "8a9a80"],
		"cielo": "081c2c", "luz": "7ac8e0", "amb": "5a9ab8", "mus": "m_costa", "jefe": "dagon", "jefes": ["Dagón", "Dagón, con sed", "Lo que había antes del mar"],
		"esp": {"andar": ["hakulaq", "cangrejo"], "rapido": ["elbst"], "tira": ["tragona"], "duro": ["tortugon", "dagonita"], "salta": ["akhlut", "kelpie"], "bum": ["vejiga"], "mole": ["guerrero_marea", "golem_coral", "guiverno_mar", "ahogado"]},
		"deco": {"coral1": [0, 2, 0.45], "coral3": [0, 2, 0.4], "coral4": [0, 2, 0.45], "pilar1": [0, 1, 0.5, 0.35], "pilar2": [0, 1, 0.5, 0.35], "roca3": [0, 1, 0.7], "alga1": [1, 4, 0], "alga2": [1, 3, 0], "alga3": [2, 6, 0], "alga4": [1, 5, 0], "alga5": [1, 4, 0], "pastom": [3, 8, 0], "coral2": [0, 3, 0], "concha": [0, 3, 0]}},
}

## minuto -> pesos por papel
const OLEADAS := [
	[0.0, {"andar": 1.0}], [1.0, {"andar": 1.0, "rapido": 0.6}], [2.5, {"andar": 1.0, "rapido": 0.8, "tira": 0.35}],
	[4.0, {"andar": 0.8, "rapido": 0.8, "tira": 0.35, "duro": 0.25}], [6.0, {"andar": 0.7, "rapido": 0.9, "salta": 0.4, "duro": 0.35, "bum": 0.35}],
	[8.5, {"andar": 0.5, "rapido": 0.8, "tira": 0.5, "salta": 0.6, "duro": 0.5, "bum": 0.4, "mole": 0.05}],
	[11.5, {"rapido": 1.0, "tira": 0.5, "salta": 0.8, "duro": 0.9, "bum": 0.6, "mole": 0.1}],
	[15.0, {"rapido": 0.8, "tira": 0.6, "salta": 0.9, "duro": 1.1, "bum": 0.6, "mole": 0.16}], [18.0, {"rapido": 0.6, "tira": 0.6, "salta": 1.0, "duro": 1.2, "bum": 0.7, "mole": 0.24}]]

const PAPEL := {
	"andar": {"hp": 14.0, "vel": 2.1, "dmg": 8.0, "xp": 1}, "rapido": {"hp": 9.0, "vel": 3.6, "dmg": 6.0, "xp": 1}, "tira": {"hp": 26.0, "vel": 1.9, "dmg": 9.0, "xp": 2, "tiro": 3.2},
	"duro": {"hp": 70.0, "vel": 1.5, "dmg": 16.0, "xp": 4}, "salta": {"hp": 24.0, "vel": 2.6, "dmg": 12.0, "xp": 2, "salto": 3.0}, "bum": {"hp": 20.0, "vel": 2.7, "dmg": 26.0, "xp": 2, "bum": true},
	"mole": {"hp": 320.0, "vel": 1.6, "dmg": 26.0, "xp": 14}, "jefe": {"hp": 1500.0, "vel": 2.3, "dmg": 24.0, "xp": 60, "jefe": true}}

## criatura -> [nombre, radio, voz, vuela]
const ESP := {
	"haniwa_soldado": ["Soldado hueco", 0.5, ""], "haniwa_arquero": ["Arquero hueco", 0.5, ""], "haniwa_guardia": ["Lancero hueco", 0.6, "trol"], "mariscal": ["El Mariscal de Barro", 1.35, "trol"],
	"gnarling_daga": ["Gnarling ratero", 0.42, "fiera"], "gnarling_hacha": ["Gnarling leñador", 0.45, "fiera"], "gnarling_dardo": ["Gnarling acechador", 0.42, "fiera"], "gnarling_jefe": ["Cacique gnarling", 0.6, "ogro"],
	"gnoll_daga": ["Gnoll bribón", 0.5, "fiera"], "gnoll_arco": ["Gnoll trampero", 0.5, "fiera"], "gnoll_chaman": ["Gnoll chamán", 0.55, "aullido"], "adlet_lanza": ["Adlet cazador", 0.55, "aullido"], "adlet_pico": ["Adlet picahielo", 0.55, "aullido"], "adlet_arco": ["Adlet rastreador", 0.55, "aullido"],
	"mirmidon_lanza": ["Mirmidón de lanza", 0.55, "cabra"], "mirmidon_arco": ["Mirmidón arquero", 0.55, "cabra"], "mirmidon_hacha": ["Estratega mirmidón", 0.65, "cabra"], "boreal_martillo": ["Boreal", 0.7, "trol"], "boreal_arco": ["Boreal arquero", 0.6, "trol"],
	"duende_bruto": ["Duende bruto", 0.45, "ogro"], "duende_tira": ["Duende tirapiedras", 0.42, "ogro"], "duende_rufian": ["Duende rufián", 0.45, "ogro"], "gnomo": ["Gnomo", 0.4, ""], "jiangshi": ["Jiangshi", 0.5, "gemido"], "kappa": ["Kappa", 0.5, "reptil"], "espiritu": ["Espíritu", 0.5, "gemido"],
	"cactido": ["Cáctido", 0.42, ""], "limo_verde": ["Limo verde", 0.4, ""], "limo_rojo": ["Limo de brasa", 0.4, ""], "limo_morado": ["Limo morado", 0.4, ""], "limo_ocre": ["Limo ocre", 0.4, ""], "limo_pardo": ["Limo pardo", 0.4, ""],
	"husk": ["Cascarón", 0.5, "gemido"], "sahagin_lanza": ["Sahagin lancero", 0.55, "reptil"], "sahagin_arco": ["Sahagin arponero", 0.55, "reptil"], "sahagin_mago": ["Sahagin hechicero", 0.55, "reptil"],
	"enano": ["Enano de hierro", 0.55, "trol"], "ceniza_hacha": ["Ceniciento", 0.65, "ogro"], "ceniza_mago": ["Ceniciento brujo", 0.6, "ogro"], "guardallama": ["Guardallama", 0.7, "trol"],
	"mente_mayor": ["La Voz del Culto", 1.3, "gemido"], "obispo_mayor": ["El Obispo de la Marea", 1.4, "gemido"], "ascua_madre": ["Ascua Madre", 1.5, "ave"], "viuda_reina": ["La Viuda", 1.6, "vibora"],
	"sirviente": ["Sirvienta de sangre", 0.5, ""], "arlequin": ["Arlequín", 0.5, ""], "heredera": ["La Heredera", 0.95, "gemido"],
	"fenix": ["El sol, asustado", 1.2, "ave"], "muneco": ["Muñeco de paja", 0.5, ""],
	# 0.991
	"venado": ["Venado huraño", 0.5, "antilope"], "mofeta": ["Mofeta", 0.45, "fiera"], "castor": ["Castor gruñón", 0.45, ""], "liebre_cuerno": ["Liebre astada", 0.4, ""], "zorro_ala": ["Zorro alado", 0.45, "fiera"], "trufero": ["Trufero", 0.55, "fiera"],
	"cerdo": ["Cerdo suelto", 0.45, "fiera"], "puas": ["Lomo de púas", 0.6, "fiera"], "colmillar": ["Colmillar", 0.65, "yak"], "ogro": ["Ogro", 1.0, "ogro"], "licantropo": ["Licántropo", 0.9, "aullido"], "ngoubou": ["Ngoubou", 0.95, "yak"],
	"pato": ["Pato de charca", 0.4, "ave"], "ganso": ["Ganso furioso", 0.45, "ave"], "rata": ["Rata gorda", 0.4, ""], "caiman": ["Caimán", 0.7, "reptil"], "draco_musgo": ["Draco de musgo", 0.7, "reptil"], "saurio": ["Saurok furtivo", 0.6, "reptil"],
	"saurio_oculto": ["Saurok ocultista", 0.6, "reptil"], "catoblepas": ["Catoblepas", 1.0, "yak"], "wendigo": ["Wendigo", 1.0, "gemido"], "cebra": ["Cebra", 0.5, "antilope"], "pangolin": ["Pangolín", 0.5, ""], "varano": ["Varano", 0.55, "reptil"],
	"raptor_arena": ["Corredor de arena", 0.5, "reptil"], "leon": ["León", 0.6, "leon"], "camello": ["Camello", 0.8, "yak"], "cantaro_arco": ["Arquero de barro", 0.7, "trol"], "cantaro_filo": ["Perseguidor de barro", 0.65, "trol"], "cantaro_porra": ["Castigador de barro", 0.95, "trol"],
	"odonto": ["Odonto", 1.0, "reptil"], "pinguino": ["Pingüino", 0.4, "ave"], "oveja": ["Oveja negra", 0.5, "cabra"], "liebre": ["Liebre blanca", 0.4, ""], "adlet": ["Adlet viejo", 0.7, "aullido"], "muflon": ["Muflón", 0.55, "cabra"],
	"morsa": ["Roshwalr", 0.8, "yak"], "tursus": ["Tursus", 1.0, "trol"], "oni_azul": ["Oni azul", 1.0, "ogro"], "murcielago_pardo": ["Murciélago pardo", 0.4, "", true], "viuda": ["Viuda negra", 0.7, ""], "mogwai": ["Mogwai", 0.7, "trol"],
	"huesos": ["Costillar", 0.6, "fiera"], "maldito": ["Guardián maldito", 0.75, "gemido"], "golem_hierro": ["Gólem de hierro", 1.1, "trol"], "verdugo": ["Verdugo", 1.0, "ogro"], "dodo": ["Dodo", 0.45, "ave"], "saurio_fuerte": ["Saurok fornido", 0.75, "reptil"],
	"kelpie": ["Kelpie", 0.6, "antilope"], "guiverno_mar": ["Guiverno de mar", 0.95, "ave"], "tucan": ["Tucán", 0.4, "ave"], "holladon": ["Hoyadón", 0.45, ""], "cacatua": ["Ninfa", 0.35, "ave", true], "periquito": ["Periquito", 0.35, "ave", true],
	"smilodon": ["Dientes de sable", 0.6, "leon"], "cocatriz": ["Cocatriz", 0.7, "ave"], "panda": ["Panda", 0.75, "fiera"], "elefante": ["Elefante", 1.2, "yak"], "archaeos": ["Archaeos", 1.0, "reptil"], "ntouka": ["Ntouka", 1.0, "reptil"],
	"barghest": ["Barghest", 0.65, "aullido"], "tarasca": ["Tarasca", 0.85, "reptil"], "corcel_barro": ["Corcel de barro", 0.7, "antilope"], "dodarock": ["Dodarroca", 0.65, "reptil"], "grolgar": ["Grolgar", 0.8, "fiera"], "brujo": ["Brujo del culto", 0.7, "gemido"],
	"cantaro_bomba": ["Demoledor de barro", 0.7, "trol"], "oni_rojo": ["Oni rojo", 1.0, "ogro"], "llama": ["Llama terca", 0.55, "yak"], "burro": ["Burro", 0.55, "yak"], "vaca": ["Vaca de nube", 0.7, "yak"], "toro": ["Toro lanudo", 0.75, "yak"],
	"yale": ["Yale", 0.7, "cabra"], "hirdrasil": ["Hirdrasil", 0.6, "antilope"], "guiverno_prado": ["Guiverno de prado", 0.95, "ave"], "ahogado": ["Ahogado", 1.0, "gemido"],
	"seta": ["Seta errante", 0.5, "seta"], "brote": ["Brote huraño", 0.4, ""], "polilla": ["Mosca de brasa", 0.45, "", true], "buho": ["Búho ciego", 0.45, "ave", true], "bufido": ["Bufido", 0.5, ""],
	"raiz": ["Jabalí terco", 0.6, "fiera"], "tronco": ["Tronco hueco", 0.55, ""], "lobo": ["Lobo gris", 0.5, "fiera"], "vejiga": ["Vejiga roja", 0.5, ""], "arbolon": ["Viejo del bosque", 1.2, "trol"], "ciervo": ["Cuernohueco", 1.3, "trol"],
	"rana": ["Rana gorda", 0.45, ""], "caracol": ["Caracol musgoso", 0.45, ""], "murcielago": ["Murciélago", 0.45, "", true], "tragona": ["Tragona", 0.5, "tragona"], "cocodrilo": ["Cocodrilo", 0.7, "reptil"], "oruga_musgo": ["Oruga de musgo", 0.5, ""], "vibora": ["Víbora azul", 0.6, "vibora"], "trol_pantano": ["Trol de pantano", 1.0, "trol"], "madre_lodo": ["Madre del Lodo", 1.5, "reptil"],
	"oruga_arena": ["Oruga de arena", 0.5, ""], "antilope": ["Antílope", 0.45, "antilope"], "lagarto_sol": ["Lagarto sol", 0.5, "reptil"], "tiburon_arena": ["Tiburón de arena", 0.6, "reptil"], "hormigaleon": ["Hormigaleón", 0.7, ""], "hiena": ["Hiena", 0.5, "fiera"], "golem_barro": ["Gólem de barro", 1.0, "trol"], "rey_cantaro": ["Rey Cántaro", 1.4, "trol"],
	"yak": ["Yak", 0.6, "yak"], "buho_nieve": ["Búho nival", 0.45, "ave", true], "raptor_nieve": ["Corredor blanco", 0.5, "reptil"], "mamut": ["Mamut joven", 1.1, "yak"], "lobo_hielo": ["Colmillo de hielo", 0.6, "fiera"], "yeti": ["Yeti", 1.0, "trol"], "aliento_blanco": ["Aliento Blanco", 1.4, "reptil"],
	"arana": ["Araña de gruta", 0.6, ""], "escarabajo": ["Escarabajo cornudo", 0.6, ""], "oruga_lava": ["Oruga de lava", 0.5, ""], "mordisco_roca": ["Mordisco de roca", 0.6, "reptil"], "golem_piedra": ["Gólem de piedra", 1.1, "trol"], "trol_cueva": ["Trol de cueva", 1.0, "trol"], "tejedora": ["Tejedora Honda", 1.6, "vibora"],
	"cangrejo": ["Cangrejo", 0.5, ""], "foca": ["Foca arisca", 0.5, ""], "gaviota": ["Frailecillo", 0.45, "ave", true], "cangrejo_soldado": ["Cangrejo soldado", 0.55, ""], "mordisco_mar": ["Mordisco de arrecife", 0.6, "reptil"], "cocodrilo_mar": ["Cocodrilo marino", 0.7, "reptil"], "golem_coral": ["Gólem de coral", 1.0, "trol"], "guardafaro": ["Guardafaro", 1.5, "trol"],
	"gecko": ["Geco sordo", 0.4, "reptil"], "gorgojo": ["Gorgojo", 0.5, ""], "loro": ["Loro burlón", 0.45, "ave", true], "raptor_selva": ["Corredor de fronda", 0.5, "reptil"], "lengua": ["Lengua larga", 0.65, "reptil"], "mordisco_raiz": ["Mordisco de raíz", 0.65, "reptil"], "escarabajo_hoja": ["Escarabajo hoja", 0.6, ""], "tigre": ["Tigre velado", 0.6, "fiera"], "golem_madera": ["Gólem de leña", 1.1, "trol"], "hidra": ["Hidra", 1.4, "reptil"],
	"salamandra": ["Salamandra", 0.5, "reptil"], "cornudo": ["Cornudo de hollín", 0.6, ""], "murcielago_rojo": ["Murciélago de sangre", 0.45, "", true], "driggle": ["Escupefuego", 0.55, "tragona"], "dracolava": ["Draco de lava", 0.7, "reptil"], "sabueso": ["Sabueso de humo", 0.6, "fiera"], "minotauro": ["Minotauro", 1.1, "trol"], "gigante_fuego": ["Gigante de brasa", 1.2, "trol"], "dragon": ["Cinder", 1.6, "reptil"],
	"cabra": ["Cabra de risco", 0.5, "yak"], "alpaca": ["Alpaca altiva", 0.55, "yak"], "aguila": ["Águila", 0.45, "ave", true], "cuervo": ["Cuervo", 0.4, "ave", true], "pavo": ["Pavo real", 0.5, "ave"], "alce": ["Alce de nube", 0.9, "yak"], "leopardo": ["Leopardo pálido", 0.55, "fiera"], "ciclope": ["Cíclope", 1.1, "trol"], "guiverno_nube": ["Velo Lila", 1.3, "ave"], "roc": ["Roc", 0.9, "ave"],
	"segador": ["El Segador", 1.1, "trol"], "strigoi": ["Strigoi", 1.1, "trol"], "general_barro": ["General de Barro", 1.1, "trol"], "gigante_hielo": ["Gigante de Escarcha", 1.1, "trol"], "desuellamentes": ["Lector de Mentes", 1.1, "trol"], "obispo_mar": ["Obispo del Mar", 1.1, "trol"], "guardatumbas": ["Guardatumbas", 1.1, "trol"], "maestra_forja": ["Maestra de la Forja", 1.1, "trol"], "sin_cabeza": ["Jinete sin Cabeza", 1.1, "trol"], "caudillo": ["Caudillo del Culto", 1.1, "trol"],
	"hakulaq": ["Draco de espuma", 0.6, "reptil"], "elbst": ["Anguila", 0.5, "vibora"], "dagonita": ["Dagonita", 0.6, ""], "akhlut": ["Akhlut", 0.7, "fiera"], "guerrero_marea": ["Guerrero de marea", 1.1, "trol"], "tortugon": ["Tortugón", 0.75, "reptil"], "dagon": ["Dagón", 1.5, "reptil"],
}

## Cada noche salen hasta tres especies por papel, sacadas a suerte: no hay dos noches con la misma fauna
static func sorteo(zona: String) -> Dictionary:
	var o := {}
	for p: String in Z[zona]["esp"]:
		var l: Array = Z[zona]["esp"][p].duplicate()
		l.shuffle(); o[p] = l.slice(0, 1 if p == "bum" else 2 if p == "mole" else 3)
	return o

static func ficha(id: String, papel: String) -> Dictionary:
	var b: Dictionary = PAPEL[papel].duplicate()
	b["r"] = ESP[id][1]; b["voz"] = ESP[id][2]; b["papel"] = papel
	if ESP[id].size() > 3: b["vuela"] = true
	if id == "haniwa_arquero": b["tiro"] = 4.2
	if id == "arlequin": b["tiro"] = 4.8; b["hp"] = 20.0          # entre muros, sus dagas pesan más
	b["paso"] = 11.0 if b.has("vuela") or papel in ["rapido", "salta"] else 5.0 if papel in ["mole", "jefe"] else 8.0
	return b

## Dureza de la tierra: las cuatro últimas suben más despacio
static func grado(id: String) -> float:
	if MAPAS.has(id): return MAPAS[id][0]
	var i := float(ORDEN.find(id))
	return i if i <= 2.0 else 2.0 + (i - 2.0) * 0.62

static func abierta(datos: Dictionary, id: String) -> bool:
	if MAPAS.has(id): return hay(id) and int(datos["zonas"].get(MAPAS[id][1], 0)) >= 2
	var i := ORDEN.find(id)
	return i == 0 or int(datos["zonas"].get(ORDEN[i - 1], 0)) >= 2
