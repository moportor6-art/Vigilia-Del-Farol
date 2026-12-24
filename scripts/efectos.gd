extends RefCounted
## 0.987: qué partículas de Veloren suelta cada cosa. g.ef.algo(...) (Sin class_name.)
const Par := preload("res://scripts/particulas.gd")
## Gesto de la definitiva de cada clase
const ULTI := {"vigia": "pilar1", "lenador": "torbellino2", "cazadora": "lluvia2", "farolero": "pira2", "sombra": "finta1", "campanera": "trueno2", "boticaria": "aura2", "raizal": "escudo_c2", "guardian": "tenaz1", "escarcha": "onda2", "lancera": "espiral2", "ballestero": "pesada2"}
## Polvo suelto en el aire de cada zona: [clase, cada cuántos segundos, vida, altura, radio]
const AIRE := {
	"guarida": [["CAVE_DUST", 0.2, 4.0, 2.0, 9.0], ["FIREFLY", 0.8, 5.0, 0.6, 9.0]], "capilla": [["FIREFLY", 0.8, 5.0, 0.6, 9.0]], "brasa": [["CAVE_DUST", 0.3, 4.0, 2.0, 9.0]], "nido": [["CAVE_DUST", 0.3, 4.0, 2.0, 9.0], ["FIREFLY", 1.6, 5.0, 0.6, 9.0]],
	"templo": [["FIREFLY", 1.4, 5.0, 0.6, 9.0], ["LEAF", 0.8, 4.0, 3.0, 9.0]],
	"castillo": [["CAVE_DUST", 0.2, 4.0, 2.0, 9.0], ["FIREFLY", 1.2, 5.0, 0.6, 9.0]],
	"bosque": [["LEAF", 0.5, 4.0, 5.0, 11.0], ["FIREFLY", 0.7, 5.0, 0.6, 9.0]], "marjal": [["FIREFLY", 0.35, 6.0, 0.4, 10.0], ["SPORE", 0.5, 4.0, 1.0, 9.0]],
	"dunas": [["CAVE_DUST", 0.12, 3.0, 1.5, 11.0]], "cumbre": [["AIRFLOW", 0.6, 2.0, 1.5, 9.0]], "galerias": [["CAVE_DUST", 0.2, 4.0, 2.0, 9.0], ["DRIP", 0.8, 1.0, 5.0, 8.0]],
	"costa": [["WATER_FOAM", 0.6, 2.0, 0.2, 10.0]], "selva": [["LEAF", 0.35, 4.0, 5.0, 11.0], ["BEE", 0.8, 5.0, 1.2, 8.0]], "quemada": [["FIERY_BURST_ASH", 0.18, 4.0, 0.5, 11.0], ["BLACK_SMOKE", 0.5, 3.0, 0.2, 10.0]],
	"cielo": [["AIRFLOW", 0.4, 2.5, 1.5, 10.0]], "fondo": [["BUBBLE_AMBIENT", 0.14, 4.0, 0.2, 10.0]]}

const TIERRA := Vector3(0.42, 0.18, -0.29)      # el polvo lleva su color en la dirección
var g
var p: Node3D
var _t := 0.0
var _a := {}

func _init(juego) -> void:
	g = juego
	p = Par.new()
	g.add_child(p)

func v(q: Vector2, h := 0.0) -> Vector3: return Vector3(q.x, g.world.ras(q) + h, q.y)
func d3(d: Vector2, y := 0.0) -> Vector3: return Vector3(d.x, y, d.y)
func echa(que: String, q: Vector2, n: int, vida: float, rad := 0.0, h := 0.6, dir := Vector3.ZERO, abre := 0.0, alto := 0.0, borde := false) -> void:
	p.echa(que, v(q, h), n, vida, rad, dir, abre, alto, borde)

func tick(d: float, todo := true) -> void:
	if todo: p.tick(d)
	for q: Array in [] if not todo else AIRE.get(g.zona, []) if g.rui == null else [["CAVE_DUST", 0.2, 4.0, 2.0, 9.0]]:
		_a[q[0]] = float(_a.get(q[0], randf())) - d
		if _a[q[0]] <= 0.0:
			_a[q[0]] = q[1]
			echa(q[0], g.pos + g.mira * 2.0, 1, q[2], q[4], q[3], Vector3(0, 0.6, 0), 0.3, 1.0)
	_t -= d if todo else 0.0
	if _t > 0.0 and todo or not todo and randf() > d * 9.0: return
	if todo: _t = 0.11
	# lo que llevan encima
	var k := 0
	for e in g.en:
		if e.p.distance_squared_to(g.pos) > 260.0: continue
		var h: float = 0.5 * e.esc + e.y
		if e.que[1] > 0.0: p.echa("CAMPFIRE", Vector3(e.p.x, h, e.p.y), 1, 0.7, e.r * 0.8); k += 1
		if e.ven[1] > 0.0 and randf() < 0.5: p.echa("POISON", Vector3(e.p.x, h, e.p.y), 1, 0.6, e.r * 0.7, Vector3(0, 0.7, 0), 0.4); k += 1
		if e.san[1] > 0.0 and randf() < 0.6: p.echa("BLOOD", Vector3(e.p.x, h, e.p.y), 1, 0.5, e.r * 0.5); k += 1
		if e.moj > 0.0 and randf() < 0.25: p.echa("DRIP", Vector3(e.p.x, h + 0.3, e.p.y), 1, 0.4, e.r * 0.6); k += 1
		if k > 30: break
	for q: Dictionary in g.suelos:
		match q["ef"]:
			"quema", "fuego": echa("FIRE_BOWL", q["p"], 2, 0.9, q["r"] * 0.9, 0.05); echa("CAMPFIRE", q["p"], 1, 0.7, q["r"] * 0.8, 0.05)
			"humo": echa("POISON", q["p"], 1, 1.0, q["r"] * 0.85, 0.1, Vector3(0, 0.9, 0), 0.3)
			"flor", "flor_e": echa("LEAF", q["p"], 1, 1.2, q["r"] * 0.85, 0.5); echa("ENERGY_HEALING", q["p"], 1, 1.0, q["r"] * 0.7, 0.1, Vector3(0, 0.6, 0))
			"luz": echa("ENERGY_PHOENIX", q["p"], 2, 1.0, q["r"] * 0.9, 0.1, Vector3(0, 0.5, 0))
	for q: Dictionary in g.proys:
		if q.has("bola") or q.has("tp"):
			var c: String = {"hielo": "ICE", "veneno": "POISON", "luz": "ENERGY_PHOENIX", "asta": "ENERGY_PHOENIX", "bola_h": "ICE", "hoja": "LEAF"}.get(q.get("tp", ""), "FLAMETHROWER")
			echa(c, q["p"], 1, 0.35, 0.1, 0.9, d3(-q["v"].normalized()) * 0.5, 0.3)
	if g.mon != null and g.mon.va and g.mover.length() > 0.3: echa("DUST", g.pos, 2, 0.7, 0.4, 0.1, TIERRA)
	elif g.corre and g.mover.length() > 0.3: echa("DUST", g.pos, 1, 0.6, 0.2, 0.05, TIERRA)
	if g.ult_t > 0.0: _dura()

## Impacto según el tipo de daño
func golpe(e, ti: String, fuerte: bool) -> void:
	var q := Vector3(e.p.x, 0.6 * e.esc + e.y, e.p.y)
	match ti:
		"fuego": p.echa("EXPLOSION", q, 3, 0.35, 0.1, Vector3(0, 0.3, 0), 1.2)
		"hielo": p.echa("ICE", q, 3, 0.4, 0.1, Vector3(0, 0.3, 0), 1.0)
		"veneno": p.echa("POISON", q, 2, 0.5, 0.1, Vector3(0, 0.4, 0), 0.7)
		"rayo": p.echa("ELECTRIC_SPARKS", q, 5, 0.4, 0.2, Vector3(0, 0.6, 0), 1.0)
		"filo": p.echa("BLOOD", q, 5 if fuerte else 2, 0.5, 0.1)
		"luz": p.echa("ENERGY_PHOENIX", q, 2, 0.4, 0.2, Vector3(0, 0.5, 0))
		_: p.echa("GUN_POWDER_SPARK", q, 5 if fuerte else 2, 0.35, 0.1)

func muerte(e) -> void: p.echa("DEATH", Vector3(e.p.x, 0.3 + e.y, e.p.y), 4 if e.esc < 1.4 else 14, 0.8, e.r)
func estallido(q: Vector2, r: float, ti := "") -> void:
	match ti:
		"hielo": echa("ICE", q, 26, 0.7, 0.2, 0.5, Vector3.ZERO, r * 0.8); echa("ICE_SPIKES", q, 9, 0.6, r * 0.7, 0.0, Vector3(0, 0.5, 0))
		"veneno": echa("POISON", q, 14, 0.8, r * 0.5, 0.3, Vector3(0, 0.8, 0), 0.8)
		"luz": echa("ENERGY_PHOENIX", q, 18, 0.7, r * 0.4, 0.3, Vector3(0, 1.0, 0), 0.6)
		_:
			echa("EXPLOSION", q, 26, 0.6, 0.2, 0.5, Vector3.ZERO, r * 0.8)
			echa("GUN_POWDER_SPARK", q, 8, 0.6, 0.3, 0.5); echa("BLACK_SMOKE", q, 5, 1.6, r * 0.5, 0.4)
func polvo(q: Vector2, r: float, n := 12) -> void:
	echa("GROUND_SHOCKWAVE", q, n, 0.45, r, 0.0, Vector3.ZERO, 0.0, 0.0, true)
	echa("DUST", q, n / 2, 0.9, r * 0.9, 0.1, TIERRA, 0.0, 0.0, true)
func cura(q: Vector2, n := 14) -> void: echa("ENERGY_HEALING", q, n, 1.0, 0.1, 0.1, Vector3(0, 0, 1.0))
func voltereta(q: Vector2) -> void: echa("DUST", q, 7, 0.6, 0.35, 0.05, TIERRA)

## Golpe cargado
func poder(cl: String, dir: Vector2) -> void:
	var q: Vector2 = g.pos; var f := d3(dir)
	match cl:
		"vigia": for i in 14: echa("ENERGY_PHOENIX", q + dir.rotated(randf_range(-1.1, 1.1)) * randf_range(2.0, 5.2), 2, 0.7, 0.3, 0.6, Vector3(0, 0.7, 0))
		"lenador": echa("ENRAGED", q, 24, 0.5, 2.4, 0.7, Vector3.ZERO, 0.8, 0.3, true); polvo(q, 3.6, 16)
		"cazadora": echa("ENERGY_NATURE", q, 16, 0.7, 0.3, 0.7, Vector3(0, 0, 1.0)); voltereta(q)
		"farolero": echa("FLAMETHROWER", q + dir * 0.6, 26, 0.5, 0.2, 0.9, f * 3.2, 0.28)
		"sombra": for i in 9: echa("CULTIST_FLAME", q - dir * i * 0.6, 3, 0.7, 0.3, 0.6, Vector3(0, 0.6, 0), 0.6)
		"campanera": polvo(q, 2.4, 14); polvo(q, 4.6, 26); echa("SHRAPNEL", q, 12, 0.9, 2.0, 0.2)
		"boticaria": for i in 3: echa("BUBBLES", q + dir.rotated((i - 1) * 0.55) * 4.0, 7, 0.7, 0.8, 0.3, Vector3(0, 1.0, 0), 0.5)
		"raizal": for i in 6: echa("LEAF", q + dir * (1.4 + i * 1.35), 3, 1.0, 0.6, 0.6); polvo(q + dir * (1.4 + i * 1.35), 0.6, 3)
		"guardian": for i in 5: polvo(q - dir * i * 0.8, 0.9, 5)
		"escarcha": echa("ICE", q + dir * 0.8, 18, 0.6, 0.3, 0.8, f * 2.6, 0.4)
		"lancera": for i in 10: echa("ENERGY_PHOENIX", q - dir * i * 0.7, 2, 0.6, 0.25, 0.7, Vector3(0, 0.4, 0))
		"ballestero": echa("GUN_POWDER_SPARK", q + dir * 1.4, 10, 0.5, 0.4, 0.4); echa("SMOKE", q + dir * 1.4, 4, 1.0, 0.3, 0.3)

func ulti(cl: String) -> void:
	var q: Vector2 = g.pos
	match cl:
		"vigia": echa("ENERGY_PHOENIX", q, 60, 1.2, 5.0, 0.1, Vector3(0, 1.4, 0), 0.0, 0.0, true); echa("FIRE_SHOCKWAVE", q, 24, 0.5, 5.2, 0.0, Vector3.ZERO, 0.0, 0.0, true)
		"lenador": echa("ENRAGED", q, 40, 0.8, 1.2, 0.8, Vector3(0, 1.2, 0), 0.8)
		"cazadora", "raizal": echa("ENERGY_NATURE", q, 50, 1.2, 0.5, 0.2, Vector3(0, 0, 2.4)); echa("LEAF", q, 24, 2.0, 3.4, 2.0)
		"farolero": for r: float in [2.5, 5.0, 8.0]: echa("FIRE_SHOCKWAVE", q, int(r * 9), 0.55, r, 0.0, Vector3.ZERO, 0.0, 0.0, true)
		"sombra": echa("CULTIST_FLAME", q, 50, 1.0, 2.2, 0.5, Vector3(0, 0.8, 0), 0.8); echa("BLACK_SMOKE", q, 24, 2.0, 2.4, 0.2)
		"campanera": for r: float in [2.0, 5.0, 8.0]: polvo(q, r, int(r * 6))
		"boticaria": echa("POISON", q, 50, 1.2, 5.0, 0.2, Vector3(0, 1.0, 0), 0.5); cura(q, 26)
		"guardian": echa("ENERGY_BUFFING", q, 46, 1.2, 0.2, 0.1, Vector3(0, 0, 2.0)); polvo(q, 3.0, 22)
		"escarcha": for r: float in [2.0, 4.5, 7.5, 10.0]: echa("ICE_SPIKES", q, int(r * 5), 1.1, r, 0.0, Vector3(0, 0.7, 0), 0.0, 0.0, true)
		"lancera": echa("ENERGY_PHOENIX", q, 40, 0.9, 1.0, 0.3, Vector3(0, 1.2, 0), 0.6)
		"ballestero": echa("GUN_POWDER_SPARK", q, 40, 0.8, 2.6, 0.5); echa("SMOKE", q, 14, 1.8, 2.6, 0.2)
	if g.hero.Golpes.hay(ULTI[cl]): g.hero.lanza_clip(ULTI[cl], g.mira, 1.0, cl in ["cazadora", "ballestero"], 0.4)

## Mientras dura la definitiva
func _dura() -> void:
	var q: Vector2 = g.pos
	match g.cl:
		"lenador": echa("ENRAGED", q, 3, 0.5, 2.2, 0.7, Vector3.ZERO, 0.6, 0.0, true); echa("TORNADO", q, 2, 0.7, 0.4, 0.0)
		"cazadora": echa("ENERGY_NATURE", q, 3, 0.8, 0.2, 0.2, Vector3(0, 0, 1.2))
		"farolero": echa("CAMPFIRE", q, 4, 0.7, 0.7, 0.2, Vector3.ZERO, 0.0, 1.0)
		"sombra": echa("CULTIST_FLAME", q, 3, 0.7, 0.5, 0.3, Vector3(0, 0.6, 0), 0.5)
		"campanera": polvo(q, randf_range(2.0, 7.0), 8)
		"boticaria": echa("POISON", q, 5, 1.0, 5.4, 0.2, Vector3(0, 0.8, 0), 0.3)
		"guardian": echa("ENERGY_BUFFING", q, 3, 0.8, 0.1, 0.1, Vector3(0, 0, 1.4))
		"escarcha": echa("GIGA_SNOW", q, 3, 1.0, 9.0, 3.0, Vector3(0, -2.0, 0)); echa("ICE", q, 2, 0.6, 7.0, 0.4, Vector3(0, 0.4, 0), 0.6)
		"lancera": echa("ENERGY_PHOENIX", q - g.mira * 0.8, 4, 0.6, 0.4, 0.6, d3(-g.mira) * 1.2, 0.3)
