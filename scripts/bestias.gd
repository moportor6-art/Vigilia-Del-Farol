extends RefCounted
## Tipos de daño, puntos débiles, resistencias y combinaciones de estados. (Sin class_name: llega por el actualizador.)

const TIPO := {"corte": ["corte", "d8d8e4"], "impacto": ["impacto", "ffd76a"], "punta": ["punta", "8fe6ff"], "fuego": ["fuego", "ff8a4a"], "veneno": ["veneno", "a8f070"], "hielo": ["hielo", "9fd8ff"], "rayo": ["rayo", "fff27a"], "luz": ["luz", "ffe0a0"]}
const ARMA := {"espada": "corte", "hacha": "corte", "mazo": "impacto", "daga": "punta", "baston": "fuego"}
const DEBIL := 1.4
const DURA := 0.65

## criatura -> [débil a, resiste a]
const F := {
	"gnarling_daga": ["fuego", "veneno"], "gnarling_hacha": ["fuego", "veneno"], "gnarling_dardo": ["fuego", "veneno"], "gnarling_jefe": ["fuego", "veneno"], "gnoll_daga": ["luz", "corte"], "gnoll_arco": ["luz", "corte"], "gnoll_chaman": ["punta", "veneno"], "adlet_lanza": ["fuego", "hielo"], "adlet_pico": ["fuego", "hielo"], "adlet_arco": ["fuego", "hielo"], "boreal_martillo": ["fuego", "hielo"], "boreal_arco": ["fuego", "hielo"], "mirmidon_lanza": ["rayo", "corte"], "mirmidon_arco": ["rayo", "corte"], "mirmidon_hacha": ["rayo", "corte"], "duende_bruto": ["punta", "veneno"], "duende_tira": ["punta", "veneno"], "duende_rufian": ["punta", "veneno"], "gnomo": ["impacto", "rayo"], "jiangshi": ["luz", "veneno"], "kappa": ["rayo", "hielo"], "espiritu": ["luz", "impacto"], "cactido": ["fuego", "punta"], "limo_verde": ["fuego", "impacto"], "limo_morado": ["fuego", "veneno"], "limo_rojo": ["hielo", "fuego"], "limo_ocre": ["rayo", "impacto"], "limo_pardo": ["corte", "impacto"],
	"husk": ["luz", "veneno"], "sahagin_lanza": ["rayo", "hielo"], "sahagin_arco": ["rayo", "hielo"], "sahagin_mago": ["rayo", "hielo"], "enano": ["rayo", "corte"], "ceniza_hacha": ["hielo", "fuego"], "ceniza_mago": ["hielo", "fuego"], "guardallama": ["hielo", "fuego"],
	"mente_mayor": ["punta", "luz"], "obispo_mayor": ["rayo", "hielo"], "ascua_madre": ["hielo", "fuego"], "viuda_reina": ["fuego", "veneno"],
	"haniwa_soldado": ["impacto", "punta"], "haniwa_arquero": ["impacto", "punta"], "haniwa_guardia": ["impacto", "corte"], "mariscal": ["impacto", "punta"],
	"fenix": ["hielo", "fuego"],
	"venado": ["punta", "impacto"], "mofeta": ["fuego", "veneno"], "castor": ["corte", "rayo"], "liebre_cuerno": ["punta", ""], "zorro_ala": ["luz", ""], "trufero": ["fuego", "veneno"], "cerdo": ["corte", ""], "puas": ["impacto", "punta"],
	"colmillar": ["punta", "impacto"], "ogro": ["punta", "impacto"], "licantropo": ["luz", "corte"], "ngoubou": ["punta", "corte"], "pato": ["punta", "hielo"], "ganso": ["punta", ""], "rata": ["fuego", "veneno"], "caiman": ["hielo", "corte"],
	"draco_musgo": ["fuego", "veneno"], "saurio": ["hielo", "veneno"], "saurio_oculto": ["luz", "veneno"], "catoblepas": ["rayo", "veneno"], "wendigo": ["fuego", "hielo"], "cebra": ["corte", ""], "pangolin": ["impacto", "corte"], "varano": ["hielo", "fuego"],
	"raptor_arena": ["hielo", "fuego"], "leon": ["hielo", "fuego"], "camello": ["punta", "fuego"], "cantaro_arco": ["impacto", "punta"], "cantaro_filo": ["impacto", "corte"], "cantaro_porra": ["impacto", "fuego"], "odonto": ["hielo", "fuego"], "pinguino": ["fuego", "hielo"],
	"oveja": ["fuego", "hielo"], "liebre": ["fuego", "hielo"], "adlet": ["fuego", "hielo"], "muflon": ["fuego", "impacto"], "morsa": ["fuego", "hielo"], "tursus": ["fuego", "hielo"], "oni_azul": ["fuego", "hielo"], "murcielago_pardo": ["luz", "veneno"],
	"viuda": ["impacto", "veneno"], "mogwai": ["impacto", "punta"], "huesos": ["impacto", "veneno"], "maldito": ["luz", "veneno"], "golem_hierro": ["rayo", "corte"], "verdugo": ["luz", "corte"], "dodo": ["punta", ""], "saurio_fuerte": ["rayo", "corte"],
	"kelpie": ["rayo", "hielo"], "guiverno_mar": ["rayo", "hielo"], "tucan": ["punta", ""], "holladon": ["fuego", "veneno"], "cacatua": ["punta", ""], "periquito": ["punta", ""], "smilodon": ["punta", ""], "cocatriz": ["luz", "veneno"],
	"panda": ["fuego", "impacto"], "elefante": ["rayo", "impacto"], "archaeos": ["hielo", "corte"], "ntouka": ["hielo", "impacto"], "barghest": ["luz", "fuego"], "tarasca": ["hielo", "corte"], "corcel_barro": ["impacto", "fuego"], "dodarock": ["impacto", "fuego"],
	"grolgar": ["hielo", "fuego"], "brujo": ["luz", "fuego"], "cantaro_bomba": ["hielo", "fuego"], "oni_rojo": ["hielo", "fuego"], "llama": ["fuego", "hielo"], "burro": ["corte", ""], "vaca": ["corte", ""], "toro": ["fuego", "hielo"],
	"yale": ["punta", "rayo"], "hirdrasil": ["fuego", "rayo"], "guiverno_prado": ["fuego", "veneno"], "ahogado": ["luz", "hielo"],
	"segador": ["fuego", "veneno"], "strigoi": ["luz", "veneno"], "general_barro": ["impacto", "punta"], "gigante_hielo": ["fuego", "hielo"], "desuellamentes": ["punta", "luz"], "obispo_mar": ["rayo", "hielo"], "guardatumbas": ["impacto", "veneno"], "maestra_forja": ["hielo", "fuego"], "sin_cabeza": ["luz", "corte"], "caudillo": ["corte", "rayo"],
	"gecko": ["hielo", "veneno"], "gorgojo": ["impacto", "corte"], "loro": ["punta", ""], "raptor_selva": ["corte", "veneno"], "lengua": ["rayo", "hielo"], "mordisco_raiz": ["fuego", "impacto"], "escarabajo_hoja": ["fuego", "corte"], "tigre": ["punta", ""], "golem_madera": ["fuego", "punta"], "hidra": ["fuego", "veneno"],
	"salamandra": ["hielo", "fuego"], "cornudo": ["impacto", "fuego"], "murcielago_rojo": ["luz", "veneno"], "driggle": ["hielo", "fuego"], "dracolava": ["hielo", "fuego"], "sabueso": ["luz", "fuego"], "minotauro": ["punta", "impacto"], "gigante_fuego": ["hielo", "fuego"], "dragon": ["hielo", "fuego"],
	"cabra": ["corte", "hielo"], "alpaca": ["fuego", "hielo"], "aguila": ["rayo", ""], "cuervo": ["luz", ""], "pavo": ["fuego", "luz"], "alce": ["punta", "hielo"], "leopardo": ["fuego", "hielo"], "ciclope": ["punta", "impacto"], "guiverno_nube": ["punta", "rayo"], "roc": ["rayo", "hielo"],
	"hakulaq": ["rayo", "hielo"], "elbst": ["corte", "rayo"], "dagonita": ["impacto", "veneno"], "akhlut": ["rayo", "hielo"], "guerrero_marea": ["rayo", "hielo"], "tortugon": ["impacto", "corte"], "dagon": ["luz", "hielo"],
	"seta": ["fuego", "veneno"], "brote": ["fuego", "impacto"], "polilla": ["punta", "fuego"], "buho": ["punta", ""], "bufido": ["punta", "impacto"], "raiz": ["punta", "impacto"], "tronco": ["fuego", "punta"], "lobo": ["corte", "hielo"], "vejiga": ["punta", "impacto"], "arbolon": ["fuego", "punta"], "ciervo": ["fuego", "veneno"],
	"rana": ["rayo", "veneno"], "caracol": ["impacto", "corte"], "murcielago": ["luz", "veneno"], "tragona": ["fuego", "veneno"], "cocodrilo": ["hielo", "corte"], "oruga_musgo": ["fuego", "veneno"], "vibora": ["hielo", "veneno"], "trol_pantano": ["fuego", "impacto"], "madre_lodo": ["rayo", "veneno"],
	"oruga_arena": ["hielo", "fuego"], "antilope": ["corte", "fuego"], "lagarto_sol": ["hielo", "fuego"], "tiburon_arena": ["impacto", "punta"], "hormigaleon": ["impacto", "corte"], "hiena": ["corte", "fuego"], "golem_barro": ["impacto", "veneno"], "rey_cantaro": ["impacto", "corte"],
	"yak": ["fuego", "hielo"], "buho_nieve": ["fuego", "hielo"], "raptor_nieve": ["fuego", "hielo"], "mamut": ["fuego", "hielo"], "lobo_hielo": ["fuego", "hielo"], "yeti": ["fuego", "hielo"], "aliento_blanco": ["fuego", "hielo"],
	"arana": ["impacto", "veneno"], "escarabajo": ["impacto", "corte"], "oruga_lava": ["hielo", "fuego"], "mordisco_roca": ["impacto", "punta"], "golem_piedra": ["impacto", "veneno"], "trol_cueva": ["luz", "impacto"], "tejedora": ["fuego", "veneno"],
	"cangrejo": ["impacto", "corte"], "foca": ["rayo", "hielo"], "gaviota": ["rayo", "hielo"], "cangrejo_soldado": ["impacto", "corte"], "mordisco_mar": ["rayo", "fuego"], "cocodrilo_mar": ["rayo", "corte"], "golem_coral": ["rayo", "fuego"], "guardafaro": ["rayo", "corte"]}

static func factor(id: String, tipo: String) -> float:
	var f: Array = F.get(id, ["", ""])
	return DEBIL if tipo == f[0] and tipo != "" else DURA if tipo == f[1] and tipo != "" else 1.0

## Estados que se dibujan sobre la criatura: campo -> color
const ESTADOS := [["que", "ff8a4a"], ["ven", "a8f070"], ["san", "e8475a"], ["fri", "9fd8ff"], ["rai", "8a6a3a"], ["atu", "ffd76a"], ["mar", "ffffff"], ["moj", "4aa0e8"]]

const TEXTO := [["Quemadura", "ff8a4a", "Daño cada medio segundo."], ["Veneno", "a8f070", "Daño cada medio segundo. No se apaga con agua."], ["Sangrado", "e8475a", "Duele más cuanto más se mueve."], ["Hielo", "9fd8ff", "Frena; al llenarse, congela."],
	["Raíces", "8a6a3a", "No puede andar, pero sí atacar."], ["Aturdida", "ffd76a", "No hace nada."], ["Marcada", "ffffff", "Recibe un 25 % más."], ["Mojada", "4aa0e8", "El rayo salta más lejos y el hielo congela de golpe."]]
const COMBOS := ["Congelada + mazo o golpe cargado: se rompe y hiere alrededor.", "Veneno + quemadura: estalla y gasta el veneno.", "Mojada + rayo: la descarga salta a seis y aturde.", "Mojada + hielo: congela al instante."]
