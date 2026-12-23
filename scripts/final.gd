extends "res://scripts/minas.gd"
## 1.0: El Taller de Vidrio. El último combate, en tres formas: el Vidriero, la Jaula y el sol asustado.
## (Sin class_name: llega por el actualizador.)

const RA := 17.0
## criatura, nombre, fuerza, ataques, color del aire, textos al empezar y al caer
const FORMA := [
	["verdugo", "El Vidriero", 1.5, ["lluvia", "embiste", "anillo", "llamar"], "6fb0d8", ["El Vidriero", "«Lo hice yo. Me quedó precioso»"], "El vidrio se levanta solo"],
	["golem_hierro", "La Jaula", 2.0, ["pisoton", "haz", "red", "barrido"], "d8c06a", ["La Jaula", "No hay nadie dentro. O sí"], "La puerta se abre"],
	["fenix", "El sol, asustado", 2.2, ["picado", "aliento", "anillo", "lluvia"], "ffb050", ["El sol, asustado", "No lo venzas: haz que se canse"], "Se deja coger"]]
const SALIDA := ["El Vidriero barrió los cristales. Tardó toda la mañana. Había mañana.", "Te ofreció otro farol, el mejor que supo hacer. Le dijiste que ya tenías uno.", "En el Refugio, Abuela Sol dormía al sol por primera vez en cuarenta noches.", "Y las setas, de día, se quedaron muy quietas. Les daba vergüenza.", "Gracias por llevar la luz."]

var va := 0
var est := 0                 # 0 espera, 1 pelea, 2 calma
var tt_ := 3.0
var _lu: OmniLight3D
var _cr := []
var _es := 6.0

func _ready() -> void:
	for x in range(-19, 20): for y in range(-19, 20): if Vector2(x, y).length() < RA: F[Vector2i(x, y)] = 0
	cen = [Vector2.ZERO]
	_suelo_v()
	_lu = _luz(Vector2.ZERO, Color("ffd890"), 3.2, 24.0); _lu.position.y = 7.0
	g.pos = Vector2(0, 9.0)
	g.jefe = null; g.jefe_i = 0
	for i in FORMA.size():
		var id: String = FORMA[i][0]
		g.fichas[id]["ataques"] = FORMA[i][3]
	if g.con_b != null:
		for q: Dictionary in g.con_b.vetas: q["n"].queue_free()
		g.con_b.vetas.clear()
	g.suceso.emit("El Taller de Vidrio", "Aquí se hizo tu farol")

func _suelo_v() -> void:
	var a := Art.new(4)
	for x in range(-30, 31):
		for y in range(-30, 31):
			var l := Vector2(x, y).length(); var h := float(hash(Vector2i(x, y)) % 100) / 100.0
			if l > 29.0: continue
			var an := atan2(y, x); var ra := absf(sin(an * 6.0)) < 0.12 + 0.6 / maxf(l, 1.0) or absf(l - 9.0) < 0.6 or absf(l - 15.5) < 0.6      # vidriera emplomada
			var c := Color("20242e") if ra else Color.from_hsv(fposmod(an / TAU + floorf(l / 6.0) * 0.17, 1.0), 0.45, 0.42 + 0.14 * h)
			if l > RA: c = Color("141824") * (0.7 + 0.5 * h)
			c = Art.rgb(c.to_html(false)); c.a = 0.0
			var al := 0.0 if l < RA + 0.4 else floorf((l - RA) * 0.5 + h * 2.0)
			a.cara(Vector3(x - 0.5, -1.0 + al, y - 0.5), Vector3i.UP, Vector3.ONE, c)
			if al > 0.0: for q: Vector3i in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]: a.cara(Vector3(x - 0.5, -1.0, y - 0.5), q, Vector3(1, al + 1.0, 1), c * 0.8)
	var mi := MeshInstance3D.new(); mi.mesh = a.mesh(); mi.material_override = Art.mat(Art.SH_PROP, {"fijo": true}); add_child(mi)
	for i in 14:             # faroles que no salieron bien
		var an := TAU * i / 14.0
		var n: MeshInstance3D = g._mi(Art.archivo("x_f_" + ["crux", "polaris", "delvers_lamp", "bloodmoon", "geode_purp", "pumpkin", "divers_light"][i % 7]), Art.mat(Art.SH_BODY))
		n.scale = Vector3.ONE * 2.6; n.position = Vector3(cos(an) * 18.6, 3.4 + 0.6 * sin(i * 2.0), sin(an) * 18.6); add_child(n); _cr.append(n)

func fondo() -> bool: return true
func hechas() -> int: return va
func meta() -> Vector2: return Vector2.INF
func guia(_p: Vector2, dir: Vector2) -> Vector2: return dir

func paso(d: float) -> void:
	for i in _cr.size(): _cr[i].rotation.y = sin(g.t * 0.7 + i) * 0.5
	match est:
		0:
			tt_ -= d
			if tt_ <= 0.0:
				var q: Array = FORMA[va]
				g.z["jefe"] = q[0]; g.z["jefes"] = [q[1], q[1], q[1]]; g.jefe_i = va
				g.crear_jefe(q[2]); guar = g.jefe; guar.p = Vector2(0, -8.0) if g.pos.length() < 14.0 else -g.pos * 0.4
				guar.esc = [1.25, 1.35, 1.5][va]
				g.suceso.emit(q[1], q[5][1]); est = 1; _es = 8.0
				_lu.light_color = Color(q[4])
		1:
			_es -= d
			if _es <= 0.0 and guar.hp > 0.0:          # cristales: pocos, para que haya ascuas y flechas que esquivar
				_es = 9.0
				if g.en.size() < 14:
					for k in 3 + va: g.crear(g.z["esp"][["andar", "rapido", "salta"].pick_random()].pick_random(), fuera(g.pos + Vector2.from_angle(randf() * TAU) * 11.0, 0.6), 1.2 + 0.3 * va)
			if guar.hp <= 0.0:
				est = 2; tt_ = 5.0
				g.suceso.emit(FORMA[va][6], ["Coge aliento", "Falta lo de dentro", ""][va])
				for e in g.en: if e != guar: g.herir(e, 1e6, Vector2.ZERO)
				for r in 4: g.fx(0, guar.p, 4.0 + r * 3.0, 0.6 + r * 0.15, Color(FORMA[va][4]))
				g.curar(g.mhp * 0.4)
		2:
			tt_ -= d
			if va == 2: g.env.ambient_light_energy = lerpf(g.env.ambient_light_energy, 1.6, d); g.env.background_color = g.env.background_color.lerp(Color("ffd8a0"), d)
			if tt_ <= 0.0:
				va += 1; est = 0; tt_ = 2.0
				if va > 2:
					est = 3; g.datos["final"] = int(g.datos.get("final", 0)) + 1
					if not "Quien soltó el sol" in g.datos["titulos"]: g.datos["titulos"].append("Quien soltó el sol")
					g._acabar(true)
				else: g.pend += 3
