class_name Pjs
extends RefCounted
## Personajes: aspecto, nombre, clase y equipo propio. Hasta 4 guardados

const TOPE := 4
const ROPA := ["pecho", "pantalon", "botas", "guantes", "cinturon", "hombreras", "espalda", "sombrero"]
const NOM_ROPA := {"pecho": "Pecho", "pantalon": "Pantalón", "botas": "Botas", "guantes": "Guantes", "cinturon": "Cinturón", "hombreras": "Hombreras", "espalda": "Espalda", "sombrero": "Sombrero"}
const LISTA := {"pecho": Piezas.PECHO, "pantalon": Piezas.PANTALON, "botas": Piezas.BOTAS, "guantes": Piezas.GUANTES, "cinturon": Piezas.CINTURON, "hombreras": Piezas.HOMBRERAS, "espalda": Piezas.ESPALDA, "sombrero": Piezas.SOMBRERO}
const PUEDE_NADA := ["cinturon", "hombreras", "espalda", "sombrero"]
const CAB := ["Ribereña", "Espigada", "Recia", "Colmillo", "Astada", "Ceniza"]
const PIEL := ["f2cfae", "e2ae86", "c68a62", "b07452", "8a5638", "5f3a28", "3f261c", "d8c0b0", "8fa86a", "5d7d52", "7f8fc0", "a58ac8", "c0c8cc", "c86a5a"]
const PELO := ["1c1a20", "3a2a22", "6a4228", "a0662e", "d8a848", "f0dca0", "b8452c", "e8e8f0", "8890a0", "58586c", "3a6a9a", "4a9a6a", "9a4a9a", "e07aa0"]
const OJOS := ["e29632", "6a4a2a", "4a8ad0", "58b070", "9a6ad0", "d04a4a", "8a95a8", "f0e070"]
const TELA := ["", "9e2c32", "c4842c", "d8c06a", "4a7a44", "2f7a78", "2f5a9a", "70468a", "a8587a", "6a4a34", "38404e", "8a95a8", "e4e0d4", "1e1e26"]
const LLAMAS := ["ffbf5e", "ff7a4a", "ff5a7a", "c07aff", "6aa8ff", "6affe0", "9aff6a", "ffffff"]
const POSES := ["Saltos", "Farol en alto", "Reverencia", "Baile", "Sentarse", "Laúd", "Flauta", "Tambor", "Saludo"]
const VOCES := ["Grave", "Media", "Clara", "Aguda"]
const NOMBRES := ["Alda", "Bruno", "Ciro", "Dalia", "Ema", "Farid", "Gala", "Hugo", "Iria", "Jano", "Lena", "Milo", "Nerea", "Osmán", "Petra", "Quino", "Runa", "Saúl", "Tilda", "Uma", "Vera", "Yago", "Zoe"]

static func aspecto() -> Dictionary:
	return {"cab": 0, "cuerpo": 1, "piel": "b07452", "pelo_f": "01_3", "pelo": "58586c", "ojo": "01_0", "ojos": "e29632", "barba": "", "acc": "", "alto": 1.0,
		"llama": "ffbf5e", "voz": 2, "pose": 0, "armadura": false, "tintes": {"espalda": "7e222c", "pecho": "9e2c32"},
		"ropa": {"pecho": "adventurer", "pantalon": "adventurer", "botas": "adventurer", "guantes": "adventurer", "cinturon": "", "hombreras": "", "espalda": "misc_short_0", "sombrero": ""}}

## Peinados: primero los hechos para esa cabeza, luego los demás
static func ordena(l: Array, k: String) -> Array:
	return l.filter(func(x): return x.begins_with(k)) + l.filter(func(x): return not x.begins_with(k))
