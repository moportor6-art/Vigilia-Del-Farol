extends RefCounted
## Cómo camina cada tipo de cuerpo. Todo son parámetros del dibujo; el juego solo da fase, fuerza y gesto.
## (Sin class_name: llega por el actualizador.)
## bote: sube entre pasos · balanceo: se ladea al apoyar · onda: el cuerpo ondula · galope: cabecea · brinco: avanza a saltos · alza: altura del pie · lado: camina de costado

const TIPO := {
	"quadruped_small": {"bote": 0.04}, "quadruped_medium": {"bote": 0.035}, "quadruped_low": {"onda": 0.07},
	"golem": {"balanceo": 0.07, "bote": 0.05}, "biped_large": {"balanceo": 0.06, "bote": 0.05}, "theropod": {"bote": 0.07, "balanceo": 0.03},
	"arthropod": {"onda": 0.02, "alza": 0.5}, "crustacean": {"lado": 1.0, "alza": 0.7}, "bird_medium": {}}
const PROPIO := {
	"tigre": {"galope": 0.14, "bote": 0.06}, "sabueso": {"galope": 0.16, "bote": 0.06}, "leopardo": {"galope": 0.14, "bote": 0.07}, "akhlut": {"galope": 0.12, "bote": 0.06}, "elbst": {"onda": 0.16}, "salamandra": {"onda": 0.1}, "cabra": {"bote": 0.07}, "pavo": {"balanceo": 0.06},
	"lobo": {"galope": 0.16, "bote": 0.06}, "hiena": {"galope": 0.14, "bote": 0.06}, "lobo_hielo": {"galope": 0.16, "bote": 0.07}, "antilope": {"galope": 0.14, "bote": 0.09},
	"vibora": {"onda": 0.16}, "rana": {"brinco": 0.4}, "foca": {"brinco": 0.16, "galope": 0.2}, "caracol": {"onda": 0.03}, "vejiga": {"brinco": 0.22}, "bufido": {"brinco": 0.12},
	"seta": {"balanceo": 0.12, "bote": 0.05}, "raiz": {"bote": 0.05}, "ciervo": {"bote": 0.08}, "tragona": {"balanceo": 0.08}}
const CUERPO := {"viuda": "arthropod", "segador": "biped_large", "strigoi": "biped_large", "general_barro": "biped_large", "gigante_hielo": "biped_large", "desuellamentes": "biped_large", "obispo_mar": "biped_large", "guardatumbas": "golem", "maestra_forja": "biped_large", "sin_cabeza": "biped_large", "caudillo": "biped_large", "gecko": "quadruped_small", "gorgojo": "arthropod", "loro": "bird_medium", "raptor_selva": "theropod", "lengua": "quadruped_low", "mordisco_raiz": "quadruped_low", "escarabajo_hoja": "arthropod", "tigre": "quadruped_medium", "golem_madera": "golem", "hidra": "quadruped_low", "salamandra": "quadruped_low", "cornudo": "arthropod", "murcielago_rojo": "bird_medium", "dracolava": "quadruped_low", "sabueso": "quadruped_medium", "minotauro": "biped_large", "gigante_fuego": "biped_large", "cabra": "quadruped_small", "alpaca": "quadruped_medium", "aguila": "bird_medium", "cuervo": "bird_medium", "pavo": "bird_medium", "alce": "quadruped_medium", "leopardo": "quadruped_medium", "ciclope": "biped_large", "guiverno_nube": "bird_large", "roc": "bird_large", "hakulaq": "quadruped_low", "driggle": "quadruped_low", "elbst": "quadruped_low", "dagonita": "arthropod", "akhlut": "quadruped_medium", "guerrero_marea": "biped_large", "tortugon": "quadruped_low", "dagon": "quadruped_low", "lobo": "quadruped_medium", "brote": "quadruped_small", "erizo": "quadruped_small", "tronco": "quadruped_low", "buho": "bird_medium", "mapache": "quadruped_small", "arbolon": "golem", "rana": "quadruped_small", "cocodrilo": "quadruped_low", "caracol": "quadruped_small", "vibora": "quadruped_low", "trol_pantano": "biped_large", "oruga_musgo": "arthropod", "tragona": "quadruped_low", "madre_lodo": "quadruped_low", "hiena": "quadruped_small", "hormigaleon": "arthropod", "oruga_arena": "arthropod", "antilope": "quadruped_medium", "golem_barro": "golem", "lagarto_sol": "theropod", "tiburon_arena": "quadruped_low", "rey_cantaro": "golem", "lobo_hielo": "quadruped_medium", "yak": "quadruped_medium", "buho_nieve": "bird_medium", "mamut": "quadruped_medium", "yeti": "biped_large", "raptor_nieve": "theropod", "aliento_blanco": "quadruped_low", "arana": "arthropod", "murcielago": "bird_medium", "escarabajo": "arthropod", "oruga_lava": "arthropod", "golem_piedra": "golem", "mordisco_roca": "quadruped_low", "trol_cueva": "biped_large", "tejedora": "arthropod", "cangrejo": "crustacean", "cangrejo_soldado": "crustacean", "mordisco_mar": "quadruped_low", "foca": "quadruped_small", "golem_coral": "golem", "cocodrilo_mar": "quadruped_low", "gaviota": "bird_medium", "guardafaro": "crustacean", "gato": "quadruped_small", "zorro": "quadruped_small", "perro": "quadruped_small", "ajolote": "quadruped_small", "conejo": "quadruped_small", "ardilla": "quadruped_small", "quokka": "quadruped_small", "tortuga": "quadruped_small", "caballo": "quadruped_medium", "oso": "quadruped_medium", "corredor": "theropod", "seta": "quadruped_small", "raiz": "quadruped_small", "polilla": "arthropod", "ciervo": "quadruped_medium"}

## papel -> [aceleración, giro (rad/s), aviso, recuperación, alcance]
const PESO := {"rapido": [16.0, 9.0, 0.22, 0.35, 0.95], "andar": [10.0, 7.0, 0.32, 0.45, 1.0], "tira": [8.0, 6.0, 0.35, 0.4, 0.9], "salta": [13.0, 8.0, 0.26, 0.4, 1.0],
	"duro": [6.5, 4.5, 0.45, 0.6, 1.2], "mole": [4.5, 3.0, 0.6, 0.75, 1.7], "bum": [11.0, 8.0, 0.3, 0.3, 0.9], "jefe": [14.0, 6.0, 0.4, 0.5, 1.0]}

static func de(id: String) -> Dictionary:
	var u: Dictionary = TIPO.get(CUERPO.get(id, ""), {}).duplicate()
	u.merge(PROPIO.get(id, {}), true)
	u["inst"] = true
	if real(id):
		u["real"] = true; u["huesos"] = _tex(id); u["vuela_r"] = int(_info[id][1]) == 1
	return u

## Animaciones de Veloren grabadas hueso a hueso (tools/bestias_anim.py)
static var _info := {}
static var _t := {}
static func real(id: String) -> bool:
	if _info.is_empty(): _info = JSON.parse_string(FileAccess.get_file_as_string("res://modelos/an_i.bin")) if FileAccess.file_exists("res://modelos/an_i.bin") else {"": []}
	return _info.has(id)
static func _tex(id: String) -> ImageTexture:
	if not _t.has(id):
		var d := FileAccess.get_file_as_bytes("res://modelos/an_%s.bin" % id).decompress(85 * 48 * 8, FileAccess.COMPRESSION_DEFLATE)
		_t[id] = ImageTexture.create_from_image(Image.create_from_data(48, 85, false, Image.FORMAT_RGBAH, d))
	return _t[id]
## Radianes por metro con el ciclo real; las que en Veloren son más grandes no se quedan a cámara lenta
static func paso_real(id: String, vel: float) -> float: return maxf(TAU / float(_info[id][0]), TAU * 0.95 / maxf(vel, 0.5))

## Radianes de paso por metro, según lo larga que sea la pata: así el pie no patina
static func zancada(m: ArrayMesh) -> float:
	var a := m.surface_get_arrays(0)
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var u2: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]
	var h := 0.0
	for i in range(0, uv.size(), 3):
		if uv[i].y > 0.6: h = maxf(h, u2[i].y)
	return clampf(2.53 / h, 1.2, 7.0) if h > 0.0 else 5.0
