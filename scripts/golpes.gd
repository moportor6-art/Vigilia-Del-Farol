extends RefCounted
## 0.986: golpes de Veloren. Son sus propias animaciones, grabadas ejecutando su código (tools/golpes.py).
## Cada clip trae torso, cabeza, cadera, manos, pies y arma: 10 cuadros de preparación, 10 de golpe y 10 de recogida.
## (Sin class_name: llega por el actualizador.)

const U := 0.066
const B := ["torso", "cabeza", "cadera", "manoi", "manod", "piei", "pied", "arma"]
## Dónde nace cada pieza de la heroína, en vóxeles
const R := [Vector3(0, 6, 0), Vector3(0, 15, 0), Vector3(0, 3, 0), Vector3(-7, 8.5, 0), Vector3(7, 8.5, 0), Vector3(-3.4, 2, -0.5), Vector3(3.4, 2, -0.5), Vector3.ZERO]

## Arma -> [postura, [golpe 1, golpe 2, remate]]
const ARMA := {
	"espada": ["pose_sword1", ["tajo_a1", "tajo_b1", "caida1"]], "sable": ["pose_sword1", ["cruz_a1", "cruz_b1", "saque1"]], "sierra": ["pose_sword1", ["tajada1", "corva1", "sangre1"]],
	"katana": ["pose_sword2", ["saque2", "tajo_b2", "media2"]], "espadon": ["pose_sword2", ["barrido2", "media2", "losa2"]],
	"hacha": ["pose_axe2", ["torbellino2", "torbellino2", "espiral2"]], "alabarda": ["pose_axe2", ["espiral2", "torbellino2", "espiral2"]],
	"mazo": ["pose_hammer2", ["mazazo2", "ancho2", "clavo2"]], "maza": ["pose_hammer1", ["mazazo1", "reves1", "yelmo1"]],
	"daga": ["pose_sword1", ["rafaga1", "cien_11", "destripa1"]], "lanza": ["pose_lanza2", ["estoc_a2", "estoc_b2", "estoc_c2"]],
	"baston": ["pose_staff2", ["bola2", "bola2", "onda2"]], "cetro": ["pose_sceptre2", ["rayo_c2", "rayo_c2", "aura2"]]}
const ARCO := {"arco": ["flecha2", "flecha2", "flechon2"], "ballesta": ["salva2", "salva2", "pesada2"]}

## Golpe cargado de cada clase (se prepara mientras cargas) y guardia según el arma
const PODER := {"vigia": "poderoso1", "lenador": "vortice2", "cazadora": "salva2", "farolero": "bola2", "sombra": "destripa1", "campanera": "temblor2", "boticaria": "lanza", "raizal": "escudo_c2", "guardian": "muralla1", "escarcha": "onda2", "lancera": "estoc_c2", "ballestero": "pesada2"}
const GUARDIA := {"pose_sword1": "guarda_e1", "pose_sword2": "guarda_e2", "pose_lanza2": "guarda_e2", "pose_axe2": "guarda_h2", "pose_hammer2": "guarda_m2", "pose_hammer1": "guarda1", "pose_staff2": "guarda_m2", "pose_sceptre2": "guarda_m2"}
const SON := {"espada": "corte", "sable": "corte", "sierra": "corte", "katana": "corte", "espadon": "pesado", "hacha": "pesado", "alabarda": "pesado", "mazo": "pesado", "maza": "pesado", "daga": "corte", "lanza": "corte", "baston": "fuego", "cetro": "cetro"}

## Vóxeles de mango por debajo de la mano (manifiesto de Veloren)
const MANGO := {"espada": 3.0, "sable": 3.0, "sierra": 3.0, "katana": 4.5, "espadon": 5.0, "hacha": 4.0, "alabarda": 4.0, "mazo": 4.5, "maza": 2.5, "daga": 3.0, "lanza": 8.0, "baston": 4.0, "cetro": 3.0}
## Los modelos estaban a 0,05 m por vóxel; el cuerpo va a 0,066
## k: tamaño elegido en Ajustes. Crece desde la mano, así que el agarre no se mueve. Hoja y cabeza engordan un poco más.
const HOJA := ["espada", "sable", "sierra", "katana", "espadon", "hacha", "alabarda", "daga"]
const TAMANO := [1.0, 1.35, 1.7]
static func ajuste(b: String, m: Mesh, k := 1.0) -> Transform3D:
	var e := U / 0.05 * k * float(EXTRA.get(b, 1.0))
	var g := e * (1.0 + 0.25 * (k - 1.0))
	var fino := e * (1.0 + 1.3 * (k - 1.0)) if m.get_aabb().size.x < 3.1 * 0.066 and b != "lanza" else g      # las hojas, más gruesas
	return Transform3D(Basis().scaled(Vector3(fino, e, g)), Vector3(0, -float(MANGO.get(b, 3.5)) * U * k - m.get_aabb().position.y * e, 0))
## Modelos que en Veloren ya son cortos
const EXTRA := {"baston": 1.25, "sable": 1.2, "daga": 1.1, "lanza": 0.88, "maza": 1.1}

static var idx := {}
static var dat: PackedFloat32Array

static func _carga() -> void:
	if not idx.is_empty(): return
	idx = JSON.parse_string(FileAccess.get_file_as_string("res://modelos/golpes_i.bin"))
	dat = FileAccess.get_file_as_bytes("res://modelos/golpes_d.bin").to_float32_array()

static func hay(c: String) -> bool:
	_carga()
	return idx.has(c)

## Tiempos originales: preparación, golpe, recogida
static func tiempos(c: String) -> Array:
	_carga()
	return [idx[c][2], idx[c][3], idx[c][4]]

## x: 0 a 3 (una unidad por fase). Devuelve las ocho piezas en metros, desde los pies
static func pose(c: String, x := 0.0) -> Array[Transform3D]:
	_carga()
	var q: Array = idx[c]
	var f := clampf(x, 0.0, 3.0) / 3.0 * (float(q[1]) - 1.0)
	var i := int(f)
	var k := f - i
	var a := (int(q[0]) + i) * 56
	var b := (int(q[0]) + mini(i + 1, int(q[1]) - 1)) * 56
	var l: Array[Transform3D] = []
	for h in 8:
		var o := a + h * 7; var p := b + h * 7
		var v := Vector3(dat[o], dat[o + 1], dat[o + 2]).lerp(Vector3(dat[p], dat[p + 1], dat[p + 2]), k)
		var g := Quaternion(dat[o + 3], dat[o + 4], dat[o + 5], dat[o + 6]).normalized().slerp(Quaternion(dat[p + 3], dat[p + 4], dat[p + 5], dat[p + 6]).normalized(), k)
		var t := Transform3D(Basis(g), v * U)
		l.append(t * Transform3D(Basis(), R[h] * U))
	return l

## Gestos sin arma: bucles y de una vez
const GESTO := ["corre", "anda", "baila", "sienta", "duerme", "habla", "acaricia", "monta", "monta_c", "trepa", "nada", "flota", "agacha", "planea", "sube", "cae", "aturdido", "tropieza", "recoge", "bebe", "lanza", "laud", "flauta", "tambor", "lira"]
## Instrumento -> malla y sitio en la mano, en vóxeles (manifiesto de Veloren)
const TOCA := {"laud": ["x_a_tool_wooden_lute", Vector3(2, 8.5, 3.5)], "flauta": ["x_a_tool_wooden_flute", Vector3(2.5, 14, 2.5)], "tambor": ["x_a_tool_wildskin_drum", Vector3(1.5, 14, 3.5)]}
## Bucle: segundos -> 0 a 3
static func vuelta(c: String, t: float) -> float:
	_carga()
	return fposmod(t / float(idx[c][2]), 1.0) * 3.0

static func una_mano(postura: String) -> bool: return postura.ends_with("1")
