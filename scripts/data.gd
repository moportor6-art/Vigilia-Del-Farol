class_name Data
extends RefCounted
## Números del juego en un solo sitio

const DURACION := 1800.0   # 30 minutos hasta el alba

const JEFES := [[480.0, 1.0], [1080.0, 2.6], [1680.0, 5.0]]
const MENORES := [240.0, 760.0, 1330.0, 1540.0]   # segundo, multiplicador

const MEJORAS := {
	"farol":  {"n": "Golpe firme", "max": 7, "arma": true, "d": "Tu arma golpea sola al enemigo más cercano.", "s": "+30 % de daño y más alcance."},
	"ascuas": {"n": "Ascuas buscadoras", "max": 7, "arma": true, "para": ["vigia", "farolero"], "d": "Chispas que persiguen a las criaturas.", "s": "Una chispa más o más daño."},
	"halo":   {"n": "Halo", "max": 7, "arma": true, "d": "La luz quema lo que se acerca.", "s": "Halo más ancho y más caliente."},
	"campana":{"n": "Campana de vigía", "max": 7, "arma": true, "d": "Un tañido hiere y empuja en anillo.", "s": "Tañido más fuerte y más seguido."},
	"lucier": {"n": "Luciérnagas", "max": 7, "arma": true, "d": "Giran a tu alrededor y muerden.", "s": "Otra luciérnaga y más daño."},
	"astas":  {"n": "Astas de luz", "max": 7, "arma": true, "para": ["vigia", "cazadora"], "d": "Lanzas que atraviesan, hacia la criatura más cercana.", "s": "Más lanzas y más daño."},
	"aceite": {"n": "Aceite espeso", "max": 5, "d": "+12 % de daño.", "s": "+12 % de daño."},
	"mecha":  {"n": "Mecha corta", "max": 5, "d": "Atacas un 8 % más seguido.", "s": "Atacas un 8 % más seguido."},
	"cristal":{"n": "Cristal tallado", "max": 5, "d": "+12 % de área.", "s": "+12 % de área."},
	"botas":  {"n": "Botas de senda", "max": 5, "d": "+7 % de velocidad.", "s": "+7 % de velocidad."},
	"abrigo": {"n": "Abrigo de lana", "max": 5, "d": "+20 de vida máxima y cura 20.", "s": "+20 de vida máxima y cura 20."},
	"iman":   {"n": "Mano de urraca", "max": 5, "d": "Recoges ascuas desde un 35 % más lejos.", "s": "Un 35 % más lejos."},
	"raicilla":{"n": "Infusión lenta", "max": 5, "d": "Recuperas 0,5 de vida por segundo.", "s": "+0,5 de vida por segundo."},
	# --- 1.712: pasivas que valen para todas. "gen" = no sale si tu clase ya tiene la suya ---
	"g_crit": {"n": "Buen ojo", "max": 5, "gen": true, "d": "+4 % de críticos.", "s": "+4 % de críticos.", "b": {"crit": 0.04}},
	"g_critx": {"n": "Donde duele", "max": 5, "gen": true, "d": "Los críticos hacen un 20 % más.", "s": "Los críticos hacen un 20 % más.", "b": {"critx": 0.2}},
	"g_sangre": {"n": "Calor robado", "max": 5, "gen": true, "d": "Cada baja cura 0,04.", "s": "Cada baja cura 0,04.", "b": {"sangre": 0.04}},
	"g_evita": {"n": "Pie ligero", "max": 5, "gen": true, "d": "3 % de evitar un golpe.", "s": "3 % de evitar un golpe.", "b": {"evita": 0.03}},
	"g_piel": {"n": "Piel curtida", "max": 5, "gen": true, "d": "Recibes un 2 % menos de daño.", "s": "Recibes un 2 % menos de daño.", "b": {"red": 0.02}},
	"g_xp": {"n": "Cuaderno de campo", "max": 5, "gen": true, "d": "+7 % de experiencia.", "s": "+7 % de experiencia.", "b": {"xp": 0.07}},
	"g_suerte": {"n": "Trébol", "max": 5, "gen": true, "d": "+15 % de botín, frascos y cofres.", "s": "+15 % de botín, frascos y cofres.", "b": {"suerte": 0.15}},
	"g_poder": {"n": "Muñeca suelta", "max": 5, "gen": true, "d": "El golpe cargado vuelve un 7 % antes.", "s": "El golpe cargado vuelve un 7 % antes.", "b": {"poder_cd": 0.07}},
	"g_ulti": {"n": "Fe en el alba", "max": 5, "gen": true, "d": "La definitiva se carga un 10 % antes.", "s": "La definitiva se carga un 10 % antes.", "b": {"ulti": 0.1}},
	# --- cuando ya no queda qué subir: nunca se acaban ---
	"s_fuerza": {"n": "Rescoldo de fuerza", "max": 99, "sobra": true, "d": "+4 % de todo el daño.", "s": "+4 % de todo el daño."},
	"s_vida": {"n": "Rescoldo de vida", "max": 99, "sobra": true, "d": "+18 de vida máxima.", "s": "+18 de vida máxima.", "b": {"hp": 18.0}},
	"s_prisa": {"n": "Rescoldo de prisa", "max": 12, "sobra": true, "d": "El arma ataca un 3 % antes.", "s": "El arma ataca un 3 % antes.", "b": {"cd_arma": 0.03}},
	"s_piel": {"n": "Rescoldo de piedra", "max": 10, "sobra": true, "d": "Recibes un 1,5 % menos de daño.", "s": "Recibes un 1,5 % menos de daño.", "b": {"red": 0.015}},
	# --- de clase: b = lo que suma cada nivel ---
	"filo_alba": {"n": "Filo del alba", "max": 5, "cl": "vigia", "d": "+15 % de daño con el arma.", "s": "+15 % de daño con el arma.", "b": {"dmg_arma": 0.15}, "i": "farol"},
	"ronda": {"n": "Paso de ronda", "max": 5, "cl": "vigia", "d": "+10 % de alcance del arma.", "s": "+10 % de alcance del arma.", "b": {"rad": 0.1}, "i": "cristal"},
	"juramento": {"n": "Juramento", "max": 5, "cl": "vigia", "d": "Recibes un 2,5 % menos de daño.", "s": "Recibes un 2,5 % menos de daño.", "b": {"red": 0.025}, "i": "abrigo"},
	"llama_fiel": {"n": "Llama fiel", "max": 5, "cl": "vigia", "d": "La definitiva se carga un 20 % antes.", "s": "La definitiva se carga un 20 % antes.", "b": {"ulti": 0.2}, "i": "fulgor"},
	"estela": {"n": "Estela de luz", "max": 5, "cl": "vigia", "d": "Esquivar deja un rastro que quema.", "s": "Esquivar deja un rastro que quema.", "b": {"esq_dmg": 9.0}, "i": "esquiva"},
	"centinela": {"n": "Centinela", "max": 5, "cl": "vigia", "d": "El golpe cargado vuelve un 10 % antes.", "s": "El golpe cargado vuelve un 10 % antes.", "b": {"poder_cd": 0.1}, "i": "mecha"},
	"corteza": {"n": "Corteza", "max": 5, "cl": "lenador", "d": "+15 de vida máxima.", "s": "+15 de vida máxima.", "b": {"hp": 15.0}, "i": "abrigo"},
	"savia": {"n": "Savia", "max": 5, "cl": "lenador", "d": "Cada baja cura 0,06 más.", "s": "Cada baja cura 0,06 más.", "b": {"sangre": 0.06}, "i": "raicilla"},
	"hacha_honda": {"n": "Hacha honda", "max": 5, "cl": "lenador", "d": "+12 % de alcance del arma.", "s": "+12 % de alcance del arma.", "b": {"rad": 0.12}, "i": "farol"},
	"furia": {"n": "Furia", "max": 5, "cl": "lenador", "d": "Hasta +20 % de daño cuanta menos vida tengas.", "s": "Hasta +20 % de daño cuanta menos vida tengas.", "b": {"furia": 0.2}, "i": "ascuas"},
	"astillas": {"n": "Astillas", "max": 5, "cl": "lenador", "d": "Un 6 % más de bajas estalla.", "s": "Un 6 % más de bajas estalla.", "b": {"explota": 0.06}, "i": "semilla"},
	"raigon": {"n": "Raigón", "max": 5, "cl": "lenador", "d": "Recibes un 2,5 % menos de daño.", "s": "Recibes un 2,5 % menos de daño.", "b": {"red": 0.025}, "i": "cota"},
	"carcaj": {"n": "Carcaj lleno", "max": 3, "cl": "cazadora", "d": "Una flecha más.", "s": "Una flecha más.", "b": {"flechas": 1.0}, "i": "astas"},
	"punta": {"n": "Punta fina", "max": 5, "cl": "cazadora", "d": "Las flechas atraviesan a una criatura más.", "s": "Las flechas atraviesan a una criatura más.", "b": {"pasa": 1.0}, "i": "astas"},
	"viento": {"n": "Pies de viento", "max": 5, "cl": "cazadora", "d": "+6 % de velocidad.", "s": "+6 % de velocidad.", "b": {"vel": 0.06}, "i": "botas"},
	"ojo": {"n": "Ojo de halcón", "max": 5, "cl": "cazadora", "d": "+6 % de críticos.", "s": "+6 % de críticos.", "b": {"crit": 0.06}, "i": "halo"},
	"abrojos": {"n": "Abrojos", "max": 5, "cl": "cazadora", "d": "Esquivar deja pinchos en el suelo.", "s": "Esquivar deja pinchos en el suelo.", "b": {"esq_dmg": 16.0}, "i": "esquiva"},
	"tensa": {"n": "Cuerda tensa", "max": 5, "cl": "cazadora", "d": "El arco dispara un 8 % antes.", "s": "El arco dispara un 8 % antes.", "b": {"cd_arco": 0.08}, "i": "mecha"},
	"pavesa": {"n": "Pavesa", "max": 5, "cl": "farolero", "d": "La quemadura duele más.", "s": "La quemadura duele más.", "b": {"quema": 4.0}, "i": "ascuas"},
	"polvora": {"n": "Pólvora", "max": 5, "cl": "farolero", "d": "Un 9 % más de bajas estalla.", "s": "Un 9 % más de bajas estalla.", "b": {"explota": 0.09}, "i": "semilla"},
	"boca_ancha": {"n": "Boca ancha", "max": 5, "cl": "farolero", "d": "Estallidos un 12 % más grandes.", "s": "Estallidos un 12 % más grandes.", "b": {"rad": 0.12}, "i": "cristal"},
	"aceite_negro": {"n": "Aceite negro", "max": 5, "cl": "farolero", "d": "+15 % de daño a las que arden, van lentas o están aturdidas.", "s": "+15 % de daño a las que arden, van lentas o están aturdidas.", "b": {"dmg_debil": 0.15}, "i": "aceite"},
	"soplo": {"n": "Soplo", "max": 5, "cl": "farolero", "d": "El arma ataca un 7 % antes.", "s": "El arma ataca un 7 % antes.", "b": {"cd_arma": 0.07}, "i": "fuelle"},
	"brasa_viva": {"n": "Brasa viva", "max": 5, "cl": "farolero", "d": "La definitiva dura 1,5 s más.", "s": "La definitiva dura 1,5 s más.", "b": {"ulti_t": 1.5}, "i": "fulgor"},
	"ponzona": {"n": "Ponzoña", "max": 5, "cl": "sombra", "d": "El veneno duele más.", "s": "El veneno duele más.", "b": {"veneno": 3.0}, "i": "raicilla"},
	"garganta": {"n": "A la garganta", "max": 5, "cl": "sombra", "d": "Los críticos hacen un 35 % más.", "s": "Los críticos hacen un 35 % más.", "b": {"critx": 0.35}, "i": "farol"},
	"niebla": {"n": "Niebla", "max": 5, "cl": "sombra", "d": "Esquivas un 9 % antes.", "s": "Esquivas un 9 % antes.", "b": {"esq_cd": 0.09}, "i": "esquiva"},
	"mil_cortes": {"n": "Mil cortes", "max": 5, "cl": "sombra", "d": "El arma ataca un 7 % antes.", "s": "El arma ataca un 7 % antes.", "b": {"cd_arma": 0.07}, "i": "mecha"},
	"rapina": {"n": "Rapiña", "max": 5, "cl": "sombra", "d": "Cada crítico cura 0,15.", "s": "Cada crítico cura 0,15.", "b": {"cura_crit": 0.15}, "i": "tisana"},
	"acecho": {"n": "Acecho", "max": 5, "cl": "sombra", "d": "+15 % de daño a las envenenadas, lentas o aturdidas.", "s": "+15 % de daño a las envenenadas, lentas o aturdidas.", "b": {"dmg_debil": 0.15}, "i": "halo"},
	"eco_grave": {"n": "Eco grave", "max": 5, "cl": "campanera", "d": "Un 6 % más de golpes aturde.", "s": "Un 6 % más de golpes aturde.", "b": {"aturde": 0.06}, "i": "campana"},
	"badajo": {"n": "Badajo", "max": 5, "cl": "campanera", "d": "+15 % de daño con el arma.", "s": "+15 % de daño con el arma.", "b": {"dmg_arma": 0.15}, "i": "farol"},
	"resonancia": {"n": "Resonancia", "max": 5, "cl": "campanera", "d": "+10 % de alcance del arma.", "s": "+10 % de alcance del arma.", "b": {"rad": 0.1}, "i": "cristal"},
	"bronce": {"n": "Bronce", "max": 5, "cl": "campanera", "d": "Recibes un 2,5 % menos de daño.", "s": "Recibes un 2,5 % menos de daño.", "b": {"red": 0.025}, "i": "cota"},
	"vibrato": {"n": "Vibrato", "max": 5, "cl": "campanera", "d": "+18 % de daño a las aturdidas o lentas.", "s": "+18 % de daño a las aturdidas o lentas.", "b": {"dmg_debil": 0.18}, "i": "halo"},
	"procesion": {"n": "Procesión", "max": 5, "cl": "campanera", "d": "El golpe cargado vuelve un 10 % antes.", "s": "El golpe cargado vuelve un 10 % antes.", "b": {"poder_cd": 0.1}, "i": "mecha"},
	# --- armas de clase: nada de proyectiles para quien pelea cuerpo a cuerpo ---
	"raices": {"n": "Raíces vivas", "max": 7, "arma": true, "cl": "lenador", "d": "Brotan bajo las criaturas cercanas, las hieren y las sujetan.", "s": "Más raíces y más daño.", "i": "raicilla"},
	"zarzas": {"n": "Zarzal", "max": 7, "arma": true, "cl": "lenador", "d": "Un zarzal crece a tus pies y desgarra a quien lo pisa.", "s": "Zarzal más ancho y más dañino.", "i": "lucier"},
	"gemelo": {"n": "Sombra gemela", "max": 7, "arma": true, "cl": "sombra", "d": "Tu sombra aparece junto a las criaturas y las corta.", "s": "Más cortes y más daño.", "i": "farol"},
	"humo": {"n": "Humo negro", "max": 7, "arma": true, "cl": "sombra", "d": "Una nube a tus pies envenena y frena.", "s": "Nube más ancha y más veneno.", "i": "fuelle"},
	"temblor": {"n": "Temblor", "max": 7, "arma": true, "cl": "campanera", "d": "El suelo se abre delante de ti: hiere y aturde.", "s": "Más largo y más fuerte.", "i": "cristal"},
	"resaca": {"n": "Resaca", "max": 7, "arma": true, "cl": "campanera", "d": "Un tañido grave atrae a las criaturas y las golpea.", "s": "Más alcance y más daño.", "i": "campana"},
	"cepo": {"n": "Cepos", "max": 7, "arma": true, "cl": "cazadora", "d": "Dejas cepos que sujetan y hieren a quien los pisa.", "s": "Más cepos y más daño.", "i": "semilla"},
	"reguero": {"n": "Reguero", "max": 7, "arma": true, "cl": "farolero", "d": "Al andar dejas fuego en el suelo.", "s": "Fuego más ancho y más caliente.", "i": "brasero"},
	"e_raices": {"n": "Bosque hambriento", "max": 1, "evo": ["raices", "corteza"], "d": "Raíces mucho más anchas que además hacen sangrar.", "s": "Raíces mucho más anchas que además hacen sangrar.", "i": "raicilla"},
	"e_zarzas": {"n": "Zarzal eterno", "max": 1, "evo": ["zarzas", "savia"], "d": "El zarzal dura el doble y te cura por cada herida.", "s": "El zarzal dura el doble y te cura por cada herida.", "i": "lucier"},
	"e_gemelo": {"n": "Cien sombras", "max": 1, "evo": ["gemelo", "garganta"], "d": "Tu sombra corta en tres sitios a la vez.", "s": "Tu sombra corta en tres sitios a la vez.", "i": "farol"},
	"e_humo": {"n": "Noche tóxica", "max": 1, "evo": ["humo", "ponzona"], "d": "La nube te sigue y no se va.", "s": "La nube te sigue y no se va.", "i": "fuelle"},
	"e_temblor": {"n": "Terremoto", "max": 1, "evo": ["temblor", "badajo"], "d": "El temblor sale en las cuatro direcciones.", "s": "El temblor sale en las cuatro direcciones.", "i": "cristal"},
	"e_resaca": {"n": "Marea de bronce", "max": 1, "evo": ["resaca", "bronce"], "d": "Al llegar a ti salen despedidas y aturdidas.", "s": "Al llegar a ti salen despedidas y aturdidas.", "i": "campana"},
	"e_cepo": {"n": "Cepos de luz", "max": 1, "evo": ["cepo", "punta"], "d": "Los cepos estallan y marcan a las cercanas.", "s": "Los cepos estallan y marcan a las cercanas.", "i": "semilla"},
	"e_reguero": {"n": "Río de fuego", "max": 1, "evo": ["reguero", "pavesa"], "d": "El reguero dura el triple.", "s": "El reguero dura el triple.", "i": "brasero"},
	"destilado": {"n": "Destilado", "max": 5, "cl": "boticaria", "d": "Tus golpes envenenan más.", "s": "Tus golpes envenenan más.", "b": {"veneno": 2.5}, "i": "raicilla"},
	"emplasto": {"n": "Emplasto", "max": 5, "cl": "boticaria", "d": "Cada baja cura 0,05.", "s": "Cada baja cura 0,05.", "b": {"sangre": 0.05}, "i": "lucier"},
	"vapor": {"n": "Vapor", "max": 5, "cl": "boticaria", "d": "+10 % de alcance del arma y los charcos.", "s": "+10 % de alcance del arma y los charcos.", "b": {"rad": 0.1}, "i": "cristal"},
	"autopsia": {"n": "Autopsia", "max": 5, "cl": "boticaria", "d": "+18 % de daño a las debilitadas.", "s": "+18 % de daño a las debilitadas.", "b": {"dmg_debil": 0.18}, "i": "halo"},
	"abono": {"n": "Abono", "max": 5, "cl": "raizal", "d": "+14 % de daño con el arma y los brotes.", "s": "+14 % de daño con el arma y los brotes.", "b": {"dmg_arma": 0.14}, "i": "semilla"},
	"corteza2": {"n": "Segunda corteza", "max": 5, "cl": "raizal", "d": "+18 de vida.", "s": "+18 de vida.", "b": {"hp": 18.0}, "i": "abrigo"},
	"polen": {"n": "Polen", "max": 5, "cl": "raizal", "d": "Tus golpes envenenan.", "s": "Tus golpes envenenan.", "b": {"veneno": 2.0}, "i": "raicilla"},
	"raigal": {"n": "Raigal", "max": 5, "cl": "raizal", "d": "El golpe cargado vuelve un 10 % antes.", "s": "El golpe cargado vuelve un 10 % antes.", "b": {"poder_cd": 0.1}, "i": "mecha"},
	"remache": {"n": "Remaches", "max": 5, "cl": "guardian", "d": "Recibes un 3 % menos de daño.", "s": "Recibes un 3 % menos de daño.", "b": {"red": 0.03}, "i": "cota"},
	"rodela": {"n": "Rodela", "max": 5, "cl": "guardian", "d": "4 % de evitar un golpe.", "s": "4 % de evitar un golpe.", "b": {"evita": 0.04}, "i": "cota"},
	"peso_m": {"n": "Peso muerto", "max": 5, "cl": "guardian", "d": "+15 % de daño con el arma.", "s": "+15 % de daño con el arma.", "b": {"dmg_arma": 0.15}, "i": "farol"},
	"gong": {"n": "Gong", "max": 5, "cl": "guardian", "d": "Un 6 % más de golpes aturde.", "s": "Un 6 % más de golpes aturde.", "b": {"aturde": 0.06}, "i": "campana"},
	"aguanieve": {"n": "Aguanieve", "max": 5, "cl": "escarcha", "d": "+5 % de helar.", "s": "+5 % de helar.", "b": {"hiela": 0.05}, "i": "cristal"},
	"ventisca": {"n": "Ventisca", "max": 5, "cl": "escarcha", "d": "+10 % de área.", "s": "+10 % de área.", "b": {"rad": 0.1}, "i": "cristal"},
	"filo_h": {"n": "Filo helado", "max": 5, "cl": "escarcha", "d": "Críticos un 25 % más fuertes.", "s": "Críticos un 25 % más fuertes.", "b": {"critx": 0.25}, "i": "mecha"},
	"calma_h": {"n": "Calma", "max": 5, "cl": "escarcha", "d": "La definitiva se carga un 12 % antes.", "s": "La definitiva se carga un 12 % antes.", "b": {"ulti": 0.12}, "i": "halo"},
	"asta_l": {"n": "Asta larga", "max": 5, "cl": "lancera", "d": "+9 % de alcance.", "s": "+9 % de alcance.", "b": {"rad": 0.09}, "i": "astas"},
	"galope": {"n": "Galope", "max": 5, "cl": "lancera", "d": "+6 % de velocidad.", "s": "+6 % de velocidad.", "b": {"vel": 0.06}, "i": "botas"},
	"punteria": {"n": "Puntería", "max": 5, "cl": "lancera", "d": "+6 % de críticos.", "s": "+6 % de críticos.", "b": {"crit": 0.06}, "i": "halo"},
	"impulso_l": {"n": "Impulso", "max": 5, "cl": "lancera", "d": "La embestida vuelve un 10 % antes.", "s": "La embestida vuelve un 10 % antes.", "b": {"poder_cd": 0.1}, "i": "mecha"},
	"engrase": {"n": "Engrase", "max": 5, "cl": "ballestero", "d": "El arco dispara un 8 % antes.", "s": "El arco dispara un 8 % antes.", "b": {"cd_arco": 0.08}, "i": "mecha"},
	"virote": {"n": "Virote pesado", "max": 5, "cl": "ballestero", "d": "+14 % de daño con arco y torretas.", "s": "+14 % de daño con arco y torretas.", "b": {"dmg_arco": 0.14}, "i": "astas"},
	"haz_v": {"n": "Haz de virotes", "max": 5, "cl": "ballestero", "d": "Una flecha más.", "s": "Una flecha más.", "b": {"flechas": 1.0}, "i": "astas"},
	"mira_b": {"n": "Mira", "max": 5, "cl": "ballestero", "d": "+6 % de críticos.", "s": "+6 % de críticos.", "b": {"crit": 0.06}, "i": "halo"},
	"frascos": {"n": "Frascos al vuelo", "max": 7, "arma": true, "cl": "boticaria", "d": "Lanzas un frasco que deja un charco bajo la criatura más cercana.", "s": "Charco más ancho y más veneno.", "i": "raicilla"},
	"brotes_a": {"n": "Semillero", "max": 7, "arma": true, "cl": "raizal", "d": "Más brotes, más a menudo y más fuertes.", "s": "Más brotes y más fuertes.", "i": "semilla"},
	"puas_e": {"n": "Púas del escudo", "max": 7, "arma": true, "cl": "guardian", "d": "Un anillo de púas hiere a lo que tienes pegado.", "s": "Anillo más ancho y más dañino.", "i": "cota"},
	"carambanos": {"n": "Carámbanos", "max": 7, "arma": true, "cl": "escarcha", "d": "Caen carámbanos sobre criaturas al azar: hieren y hielan.", "s": "Más carámbanos y más daño.", "i": "cristal"},
	"jabalinas": {"n": "Jabalinas", "max": 7, "arma": true, "cl": "lancera", "d": "Lanzas una jabalina que atraviesa la fila.", "s": "Más jabalinas y más daño.", "i": "astas"},
	"petardos": {"n": "Virotes de pólvora", "max": 7, "arma": true, "cl": "ballestero", "d": "Cada poco sale un virote que estalla.", "s": "Más virotes y estallido mayor.", "i": "semilla"},
	"e_frascos": {"n": "Botica entera", "max": 1, "evo": ["frascos", "vapor"], "d": "Tres frascos cada vez.", "s": "Tres frascos cada vez.", "i": "raicilla"},
	"e_brotes_a": {"n": "Arboleda", "max": 1, "evo": ["brotes_a", "abono"], "d": "Los brotes duran el doble y sujetan siempre.", "s": "Los brotes duran el doble y sujetan siempre.", "i": "semilla"},
	"e_puas_e": {"n": "Erizo de hierro", "max": 1, "evo": ["puas_e", "peso_m"], "d": "Las púas aturden y hacen sangrar.", "s": "Las púas aturden y hacen sangrar.", "i": "cota"},
	"e_carambanos": {"n": "Granizada", "max": 1, "evo": ["carambanos", "ventisca"], "d": "Caen sin parar.", "s": "Caen sin parar.", "i": "cristal"},
	"e_jabalinas": {"n": "Lluvia de jabalinas", "max": 1, "evo": ["jabalinas", "asta_l"], "d": "Salen también hacia atrás y a los lados.", "s": "Salen también hacia atrás y a los lados.", "i": "astas"},
	"e_petardos": {"n": "Fuego de asedio", "max": 1, "evo": ["petardos", "virote"], "d": "Cada virote deja fuego en el suelo.", "s": "Cada virote deja fuego en el suelo.", "i": "semilla"},
	# --- 1.712: magia ---
	"meteoro": {"n": "Lluvia de brasas", "max": 7, "arma": true, "mag": true, "cl": "farolero", "d": "Una brasa enorme cae donde más criaturas hay.", "s": "Más brasas, más grandes y más daño.", "i": "meteoro"},
	"llamarada": {"n": "Llamarada", "max": 7, "arma": true, "mag": true, "cl": "farolero", "d": "Un cono de fuego hacia la criatura más cercana: hiere y quema.", "s": "Más largo, más daño y más quemadura.", "i": "llamarada"},
	"nova_h": {"n": "Nova helada", "max": 7, "arma": true, "mag": true, "cl": "escarcha", "d": "Un anillo de frío a tu alrededor: hiere, empuja y hiela.", "s": "Más ancha, más daño y más frío.", "i": "nova_h"},
	"orbe_h": {"n": "Orbe de invierno", "max": 7, "arma": true, "mag": true, "cl": "escarcha", "d": "Un orbe lento lo atraviesa todo y al apagarse estalla.", "s": "Más orbes, más daño y mayor estallido.", "i": "orbe_h"},
	"burbujas": {"n": "Burbujas ácidas", "max": 7, "arma": true, "mag": true, "cl": "boticaria", "d": "Burbujas que persiguen, estallan y envenenan.", "s": "Más burbujas, más daño y más veneno.", "i": "burbujas"},
	"tormenta": {"n": "Tormenta en frasco", "max": 7, "arma": true, "mag": true, "cl": "boticaria", "d": "Un rayo que salta de criatura en criatura. Mejor si están mojadas.", "s": "Más saltos y más daño.", "i": "tormenta"},
	"hojas": {"n": "Vendaval de hojas", "max": 7, "arma": true, "mag": true, "cl": "raizal", "d": "Hojas afiladas salen girando a tu alrededor.", "s": "Más hojas, más daño y atraviesan más.", "i": "hojas"},
	"flor": {"n": "Flor de vigilia", "max": 7, "arma": true, "mag": true, "cl": "raizal", "d": "Plantas una flor: dentro te curas y ellas van lentas y sufren.", "s": "Más ancha, más cura y más daño.", "i": "flor"},
	"e_meteoro": {"n": "Cielo en llamas", "max": 1, "evo": ["meteoro", "polvora"], "d": "Dos brasas más, y todas dejan fuego en el suelo.", "s": "Dos brasas más, y todas dejan fuego en el suelo.", "i": "meteoro"},
	"e_llamarada": {"n": "Aliento de dragón", "max": 1, "evo": ["llamarada", "soplo"], "d": "La llamarada sale también hacia atrás.", "s": "La llamarada sale también hacia atrás.", "i": "llamarada"},
	"e_nova_h": {"n": "Invierno sin fin", "max": 1, "evo": ["nova_h", "aguanieve"], "d": "Detrás de cada nova sale otra más ancha.", "s": "Detrás de cada nova sale otra más ancha.", "i": "nova_h"},
	"e_orbe_h": {"n": "Corazón de glaciar", "max": 1, "evo": ["orbe_h", "filo_h"], "d": "Al apagarse suelta seis esquirlas.", "s": "Al apagarse suelta seis esquirlas.", "i": "orbe_h"},
	"e_burbujas": {"n": "Hervidero", "max": 1, "evo": ["burbujas", "destilado"], "d": "Dos burbujas más y estallidos un 40 % mayores.", "s": "Dos burbujas más y estallidos un 40 % mayores.", "i": "burbujas"},
	"e_tormenta": {"n": "Tempestad", "max": 1, "evo": ["tormenta", "autopsia"], "d": "Tres saltos más y cada rayo aturde.", "s": "Tres saltos más y cada rayo aturde.", "i": "tormenta"},
	"e_hojas": {"n": "Otoño furioso", "max": 1, "evo": ["hojas", "polen"], "d": "Las hojas salen casi sin pausa.", "s": "Las hojas salen casi sin pausa.", "i": "hojas"},
	# --- 1.8: la luz del cetro ---
	"drena": {"n": "Rayo de savia", "max": 7, "arma": true, "mag": true, "cl": "raizal", "d": "Un rayo se engancha a una criatura, la seca y te cura.", "s": "Más daño, más lejos y más cura.", "i": "drena"},
	"aura_v": {"n": "Aura de savia", "max": 7, "arma": true, "mag": true, "cl": "raizal", "d": "Un pulso verde te cura y te quita maldiciones.", "s": "Más cura y más a menudo.", "i": "aura_v"},
	"e_drena": {"n": "Raíz sedienta", "max": 1, "evo": ["drena", "raigal"], "d": "El rayo se reparte entre tres criaturas.", "s": "El rayo se reparte entre tres criaturas.", "i": "drena"},
	"e_aura_v": {"n": "Primavera", "max": 1, "evo": ["aura_v", "abono"], "d": "El pulso también hiere y sujeta a las que tienes cerca.", "s": "El pulso también hiere y sujeta a las que tienes cerca.", "i": "aura_v"},
	"e_flor": {"n": "Jardín del alba", "max": 1, "evo": ["flor", "corteza2"], "d": "Flor un 35 % más ancha que cura la mitad más.", "s": "Flor un 35 % más ancha que cura la mitad más.", "i": "flor"},
	# --- evoluciones: arma al máximo + su pasiva ---
	"e_farol": {"n": "Golpe solar", "max": 1, "evo": ["farol", "aceite"], "d": "Cada golpe suelta además un estallido de luz a tu alrededor.", "s": "Cada golpe suelta además un estallido de luz a tu alrededor.", "i": "farol"},
	"e_ascuas": {"n": "Cometas", "max": 1, "evo": ["ascuas", "mecha"], "d": "Las ascuas estallan al dar y salen dos más.", "s": "Las ascuas estallan al dar y salen dos más.", "i": "ascuas"},
	"e_halo": {"n": "Amanecer", "max": 1, "evo": ["halo", "abrigo"], "d": "Halo un 40 % más ancho que te cura al quemar.", "s": "Halo un 40 % más ancho que te cura al quemar.", "i": "halo"},
	"e_campana": {"n": "Campana mayor", "max": 1, "evo": ["campana", "cristal"], "d": "Tañe dos veces y aturde.", "s": "Tañe dos veces y aturde.", "i": "campana"},
	"e_lucier": {"n": "Constelación", "max": 1, "evo": ["lucier", "iman"], "d": "Un segundo anillo gira al revés, más lejos.", "s": "Un segundo anillo gira al revés, más lejos.", "i": "lucier"},
	"e_astas": {"n": "Corona de astas", "max": 1, "evo": ["astas", "botas"], "d": "Las lanzas salen en todas las direcciones.", "s": "Las lanzas salen en todas las direcciones.", "i": "astas"},
}

const TALLER := {
	"dano": {"n": "Llama", "d": "+5 % de daño", "max": 8, "base": 60},
	"vida": {"n": "Temple", "d": "+10 de vida", "max": 8, "base": 50},
	"vel": {"n": "Zancada", "d": "+3 % de velocidad", "max": 5, "base": 80},
	"tisana": {"n": "Termo", "d": "Tisana 3 s antes", "max": 5, "base": 70},
}

const AJ_DEF := {"perfil": 1, "fps": 60, "vsync": true, "ver_fps": false, "escala": 1.0, "detalle": 1, "sombras": 2, "msaa": 1, "particulas": 1.0,
	"resplandor": true, "brillo": 1.0, "pantalla": false, "v_gen": 1.0, "v_mus": 0.8, "v_efe": 1.0, "v_amb": 0.8, "vista": 0, "t_arma": 1, "halo": 2, "fov": 0.0, "temblor": true,
	"zurdo": false, "fijo": false, "palanca": 1.0, "muerta": 0.12, "vibra": true, "ui": 1.0, "numeros": true, "diseno": 0,
	"texto": 1.0, "dalton": 0, "auto": true, "vib_m": true, "calma_luz": false, "confirma": false, "mapa": true,
	"consejos": true, "guia": true, "rotulos": true, "av_auto": false, "au_on": false, "au_mej": true, "au_tis": true, "au_bolsa": true, "au_def": true, "au_art": true, "au_eq": true, "au_est": 0}
static var aj := AJ_DEF.duplicate()

static func perfil(i: int) -> void:
	aj.merge([{"fps": 30, "escala": 0.6, "sombras": 0, "detalle": 0, "msaa": 0, "particulas": 0.4, "resplandor": false},
		{"fps": 60, "escala": 0.8, "sombras": 1, "detalle": 1, "msaa": 0, "particulas": 1.0, "resplandor": true},
		{"fps": 120, "escala": 1.0, "sombras": 2, "detalle": 1, "msaa": 1, "particulas": 1.0, "resplandor": true},
		{"fps": 0, "escala": 1.5, "sombras": 3, "detalle": 2, "msaa": 2, "particulas": 1.8, "resplandor": true}][i], true)

static func detecta() -> int:
	var g := RenderingServer.get_video_adapter_name().to_lower()
	if OS.has_feature("mobile"): return 2 if "adreno" in g and ") 8" in g else 1
	return 3 if "radeon rx" in g or "geforce rtx" in g else 1

## Posiciones del HUD del diseño elegido
static func diseno() -> Dictionary:
	if not aj.has("disenos"): aj["disenos"] = [{}, {}, {}]
	return aj["disenos"][int(aj["diseno"])]

static func respaldo(d: Dictionary) -> String:
	var b := JSON.stringify(d).to_utf8_buffer()
	return "VIGILIA1:%d:%s" % [b.size(), Marshalls.raw_to_base64(b.compress(FileAccess.COMPRESSION_DEFLATE))]

static func leer_respaldo(t: String):
	var q := t.strip_edges().split(":")
	if q.size() != 3 or q[0] != "VIGILIA1" or not q[1].is_valid_int() or int(q[1]) > 4000000: return null
	var b := Marshalls.base64_to_raw(q[2])
	if b.is_empty(): return null
	var d = JSON.parse_string(b.decompress(int(q[1]), FileAccess.COMPRESSION_DEFLATE).get_string_from_utf8())
	return d if d is Dictionary and d.has("cera") and (d.has("equipo") or d.has("pjs")) else null

static func coste(id: String, niv: int) -> int:
	return int(TALLER[id]["base"] * pow(1.55, niv))

static func save_load() -> Dictionary:
	var d = _lee("user://vigilia.json")
	if d == null:                # dañada o a medio escribir: la última copia buena
		for c: String in copias():
			d = _lee(COPIAS + c)
			if d != null: break
	var out := {"cera": 0, "mejor": 0.0, "bajas": 0, "victorias": 0, "taller": {}, "mochila": [], "chispas": 0, "zonas": {}, "zona": "bosque", "musica": true, "sonido": true}
	if d is Dictionary:
		out.merge(d, true)
	for q: Array in [["cont", {}], ["logros", {}], ["titulos", []], ["titulo", ""], ["mis", {}], ["retos", {}], ["osc", {}], ["sel", {"modo": "noche", "osc": 0, "con": ""}], ["pj", 0], ["creado", false], ["regalos", ["vigia"]], ["mejor_sf", 0.0]]:
		if not out.has(q[0]): out[q[0]] = q[1]
	if not out.has("pjs"):       # partida de antes: tu equipo pasa a tu primer personaje
		var p := Clases.nuevo("vigia")
		if out.has("equipo"): p["equipo"] = out["equipo"]
		out["pjs"] = [p]
		out["cont"]["bajas"] = int(out["bajas"]); out["cont"]["alba"] = int(out["victorias"]); out["cont"]["max_min"] = int(float(out["mejor"]) / 60.0)
	out["pj"] = clampi(int(out["pj"]), 0, out["pjs"].size() - 1)
	usa_pj(out, int(out["pj"]))
	Logros.renueva(out)
	aj = AJ_DEF.duplicate()
	if out.get("aj") is Dictionary:
		aj.merge(out["aj"], true)
	else:
		aj["perfil"] = detecta()
		perfil(aj["perfil"])
		if not out["musica"]: aj["v_mus"] = 0.0
		if not out["sonido"]: aj["v_efe"] = 0.0
	out["aj"] = aj
	return out

## Cambia de personaje: "equipo" siempre es el del personaje elegido
static func usa_pj(d: Dictionary, i: int) -> void:
	d["pj"] = i
	ajusta_arco(d)
	for q: Dictionary in d["pjs"]: Clases.estrena(q)
	d["equipo"] = d["pjs"][i]["equipo"]

## Solo la Cazadora lleva arco. A las demás se les guarda en la mochila (o se funde si no cabe)
static func ajusta_arco(d: Dictionary) -> void:
	for p: Dictionary in d["pjs"]:
		var eq: Dictionary = p["equipo"]
		if Clases.C[p["clase"]].has("arco"):
			if eq.get("arco") == null:
				var m = null
				for it: Dictionary in d["mochila"]:
					if Items.tipo(it) == "arco" and (m == null or Items.mult(it) > Items.mult(m)): m = it
				if m != null: d["mochila"].erase(m)
				eq["arco"] = m if m != null else Items.crear(Clases.C[p["clase"]]["arco"], 0, maxi(1, int(Items.poder(eq))))
		elif eq.get("arco") != null:
			if d["mochila"].size() < Items.TOPE: d["mochila"].append(eq["arco"])
			else: d["cera"] = int(d["cera"]) + Items.fundir(eq["arco"])[0]
			eq["arco"] = null

static func pj(d: Dictionary) -> Dictionary: return d["pjs"][int(d["pj"])]

const COPIAS := "user://copias/"
static func _lee(r: String):
	if not FileAccess.file_exists(r): return null
	var js := JSON.new()                 # así un archivo roto no llena el registro de errores
	if js.parse(FileAccess.get_file_as_string(r)) != OK: return null
	return js.data if js.data is Dictionary and not js.data.is_empty() else null

## Copias de cada día, de la más nueva a la más vieja
static func copias() -> Array:
	var d := DirAccess.open(COPIAS)
	if d == null: return []
	var l := Array(d.get_files()).filter(func(x): return x.ends_with(".json"))
	l.sort(); l.reverse()
	return l

## Se escribe aparte y se cambia de golpe: si se corta la luz, queda la anterior entera
static func save_store(d: Dictionary) -> void:
	var t := JSON.stringify(d)
	var f := FileAccess.open("user://vigilia.tmp", FileAccess.WRITE)
	if f == null: return
	var ok := f.store_string(t)
	f.close()
	if not ok: return
	DirAccess.rename_absolute("user://vigilia.tmp", "user://vigilia.json")
	var hoy := COPIAS + Time.get_date_string_from_system() + ".json"
	if FileAccess.file_exists(hoy): return
	DirAccess.make_dir_recursive_absolute(COPIAS)
	var c := FileAccess.open(hoy, FileAccess.WRITE)
	if c: c.store_string(t); c.close()
	for x: String in copias().slice(7): DirAccess.remove_absolute(COPIAS + x)
