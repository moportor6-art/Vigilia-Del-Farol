extends RefCounted
## 0.982: monturas. Una por zona: se doma aguantando encima y luego se llama con su botón.
## Mientras montas vas más rápido, atropellas y los golpes se los lleva ella. (Sin class_name.)

## id -> [nombre, zona ("alba" = tras tres albas), texto, escala, velocidad, aguante, rasgo]
const M := {
	"caballo": ["Tizna", "bosque", "La más veloz en llano.", 1.0, 1.75, 70.0, "corre"],
	"cocodrilo": ["Doña Fango", "marjal", "El agua no la frena.", 1.7, 1.45, 110.0, "nada"],
	"corredor": ["Zancadas", "dunas", "Sube mesetas sin pararse.", 0.85, 1.7, 65.0, "trepa"],
	"lobo_hielo": ["Escarcha", "cumbre", "Atropella y congela.", 1.2, 1.6, 85.0, "hiela"],
	"lagarto_sol": ["Prisma", "galerias", "Atropella y aturde.", 1.35, 1.55, 90.0, "aturde"],
	"foca": ["Barriga", "costa", "Resbala por el agua más deprisa que por tierra.", 1.8, 1.4, 120.0, "nada"],
	"tigre": ["Raya", "selva", "Atropella con garras: hace sangrar.", 1.25, 1.65, 85.0, "sangra"],
	"sabueso": ["Humo", "quemada", "Deja fuego por donde pasa.", 1.3, 1.6, 85.0, "arde"],
	"guiverno_nube": ["Velo Chico", "cielo", "Vuela bajo: ni ríos ni mesetas la paran.", 0.5, 1.55, 70.0, "vuela"],
	"akhlut": ["Marea", "fondo", "Embiste con el doble de fuerza.", 1.15, 1.6, 100.0, "fuerte"],
	"ciervo": ["Alborada", "alba", "Todo a la vez. Solo se deja ver tras tres albas.", 0.52, 1.75, 130.0, "alba"]}

static func de(d: Dictionary) -> Dictionary:
	if not d.get("mont") is Dictionary: d["mont"] = {"mias": [], "va": ""}
	return d["mont"]

var g
var id := ""
var q := []
var mm: MultiMesh
var zan := 1.0
var asiento := 0.6
var va := false            # montada ahora
var t := 0.0               # lo que queda de paseo
var cd := 0.0
var hp := 0.0
var rot := 0.0
var ph := 0.0
var cam := 0.0
var _pis := {}
var _hue := Vector2.ZERO
var salv := {}             # la salvaje: {id, p, mm, l, an, t}
var rodeo := {}            # {q progreso, f fallos, d dirección, t}
var _cuando := 0.0

func _init(juego) -> void:
	g = juego
	_cuando = randf_range(120.0, 260.0)
	pon(de(g.datos)["va"])

func _hace(cual: String) -> Array:
	var me: ArrayMesh = Art.archivo(cual)
	var m: MultiMesh = g._mm(me, Art.mat(Art.SH_BODY, preload("res://scripts/marcha.gd").de(cual)), 1, true)
	m.visible_instance_count = 0
	var al := 0.0          # altura del lomo: lo más alto cerca del centro
	for v: Vector3 in me.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if absf(v.x) < 0.12 and absf(v.z) < 0.22: al = maxf(al, v.y)
	return [m, preload("res://scripts/marcha.gd").paso_real(cual, 4.0), al * float(M[cual][3])]

func pon(cual: String) -> void:
	id = cual if M.has(cual) else ""
	if id == "": return
	q = M[id]
	var h := _hace(id)
	mm = h[0]; zan = h[1]; asiento = h[2]
	boca = Vector3.ZERO                    # el morro: lo más adelantado, para atar las riendas
	for v: Vector3 in Art.archivo(id).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if absf(v.x) < 0.2 and v.z < boca.z: boca = v
	boca *= float(q[3])

## Dos riendas, de las manos al morro
var boca := Vector3.ZERO
var rie: Array[MeshInstance3D] = []
func _riendas(si: bool) -> void:
	if rie.is_empty():
		if not si: return
		var bm := BoxMesh.new(); bm.size = Vector3(0.035, 0.035, 1.0)
		var mt := StandardMaterial3D.new(); mt.albedo_color = Color("5a3a24"); mt.roughness = 1.0
		for i in 2: var n: MeshInstance3D = g._mi(bm, mt); g.add_child(n); rie.append(n)
	for i in 2:
		rie[i].visible = si
		if not si: continue
		var a: Vector3 = g.hero.n["manoi" if i == 0 else "manod"].global_position
		var b: Vector3 = Vector3(g.pos.x, g.base_y + g.alto + (0.5 if q[6] == "vuela" else 0.0), g.pos.y) + Basis(Vector3.UP, rot) * (boca * Vector3(1, 0.96, 0.82) + Vector3(-0.12 if i == 0 else 0.12, 0, 0))
		if a.distance_to(b) < 0.1: continue
		rie[i].look_at_from_position((a + b) * 0.5, b, Vector3.UP); rie[i].scale = Vector3(1, 1, a.distance_to(b))

func rasgo(x: String) -> bool: return va and (q[6] == x or q[6] == "alba")
func vel() -> float: return float(q[4]) if va else 1.0
func lista() -> float: return 1.0 if va else 1.0 - clampf(cd / 40.0, 0.0, 1.0)

func usa() -> void:
	if g.acabado or id == "" or not rodeo.is_empty(): return
	if va: baja(); return
	if cd > 0.0 or g.rui != null: return
	va = true; t = 26.0; hp = float(q[5]) * (1.0 + 0.04 * g.niv); rot = g.hero.yaw
	mm.visible_instance_count = 1
	g.cuenta("montadas")
	g.sfx.play("pisoton", 0.1); g.fx(0, g.pos, 2.2, 0.35, Color("e8dcc8"))

func baja(caida := false) -> void:
	_riendas(false)
	va = false
	cd = 48.0 if caida else 40.0 - minf(18.0, t * 0.7)
	mm.visible_instance_count = 0
	g.fx(0, g.pos, 1.8, 0.3, Color("d8c8a0"))
	if caida:
		g.inv = maxf(g.inv, 0.9); g.sfx.play("golpe"); g.sac = maxf(g.sac, 0.3)
		g.aviso.emit("%s se cansa y te baja" % q[0])

## El golpe se lo lleva ella
func recibe(x: float) -> void:
	hp -= x
	g.inv = maxf(g.inv, 0.35)
	g.numero.emit(g.hero.position + Vector3(0, 1.0, 0), "-%d" % int(x), Color("e0b070"))
	g.sfx.play("golpe", 0.15)
	if hp <= 0.0: baja(true)

func _pinta(m: MultiMesh, cual: String, p: Vector2, y: float, v: float, d: float, gesto := 0.0) -> void:
	var es: float = M[cual][3]
	cam = move_toward(cam, clampf(v / 5.0, 0.0, 1.0), d * 5.0)
	ph += (9.0 if cual == "guiverno_nube" else zan / es * v) * d
	m.set_instance_transform(0, Transform3D(Basis(Vector3.UP, rot).scaled(Vector3.ONE * es), Vector3(p.x, y, p.y)))
	m.set_instance_custom_data(0, Color(ph, 0.0, maxf(cam, 1.0 if cual == "guiverno_nube" else 0.0), gesto))

func tick(d: float) -> void:
	cd = maxf(0.0, cd - d)
	if g.rui == null: _salvaje(d)
	if not va: return
	t -= d
	rot = lerp_angle(rot, atan2(-g.mira.x, -g.mira.y), minf(1.0, d * 8.0))
	var v: float = g.mover.length() * g.m_vel()
	_pinta(mm, id, g.pos, g.base_y + g.alto + (0.5 if q[6] == "vuela" else 0.0), v, d)
	for e in _pis.keys():
		_pis[e] -= d
		if _pis[e] <= 0.0: _pis.erase(e)
	if v > 3.0:
		for e in g.cerca(g.pos + g.mira * 0.5, 1.5):
			if _pis.has(e): continue
			_pis[e] = 0.8
			var x: float = (16.0 + 3.2 * g.niv) * g.m_dmg() * (2.0 if rasgo("fuerte") else 1.0)
			g.herir(e, x, ((e.p - g.pos).normalized() + g.mira * 0.6) * 9.0, "impacto")
			if rasgo("hiela"): g._congela(e, 0.5)
			if rasgo("aturde"): g._aturde(e, 1.0)
			if rasgo("sangra"): g._sangra(e, 5.0 + g.niv * 0.6, 3.0)
			if e.hp <= 0.0: g.cuenta("atropelladas")
		if rasgo("arde") and g.pos.distance_to(_hue) > 1.4:
			_hue = g.pos
			g._suelo(g.pos, 1.1, 2.6, (4.0 + 0.7 * g.niv) * g.m_dmg(), "fuego", Color("ff9a50"))
	_riendas(true)
	if t <= 0.0: baja()

# ---------- La salvaje y el rodeo ----------
func _salvaje(d: float) -> void:
	if not rodeo.is_empty(): _rodeo(d); return
	if salv.is_empty():
		_cuando -= d
		if _cuando > 0.0: return
		_cuando = 1e9
		var mi: Array = de(g.datos)["mias"]
		var l := M.keys().filter(func(k): return not k in mi and (M[k][1] == g.zona or M[k][1] == "alba" and int(g.datos["cont"].get("alba", 0)) >= 3))
		if l.is_empty(): return
		sale(l.pick_random())
		return
	if not salv.has("mm"): return
	salv["t"] -= d
	var p: Vector2 = salv["p"]
	var dis: float = p.distance_to(g.pos)
	var u := Vector2.from_angle(salv["t"] * 0.35)
	if dis > 5.0: salv["p"] = g.world.push_out(p + u * 1.2 * d, 0.8)
	rot = lerp_angle(rot, atan2(-u.x, -u.y), d * 3.0)
	_pinta(salv["mm"], salv["id"], salv["p"], g.world.y(salv["p"]), 1.2 if dis > 5.0 else 0.0, d)
	var y: float = g.world.ras(p)
	salv["l"].position = Vector3(p.x, y + 2.9, p.y); salv["l"].text = "%s, salvaje\nAcércate para montarla  (%d m)" % [M[salv["id"]][0], int(dis)]
	salv["an"].position = Vector3(p.x, y + 0.08, p.y)
	if dis < 1.7 and g.alto <= 0.0 and not va and g.jefe == null:
		rodeo = {"q": 0.25, "f": 0, "d": Vector2.from_angle(randf() * TAU), "t": 1.6}
		salv["l"].visible = false; salv["an"].visible = false
		g.pos = salv["p"]; g.sfx.play("jefe", 0.3)
	elif salv["t"] <= 0.0: _quita()

func sale(cual: String) -> void:
	var h := _hace(cual)
	h[0].visible_instance_count = 1
	var la := Label3D.new()
	la.billboard = BaseMaterial3D.BILLBOARD_ENABLED; la.no_depth_test = true
	la.font_size = 40; la.outline_size = 12; la.pixel_size = 0.007; la.modulate = Color("a8e8ff")
	g.add_child(la)
	var an: MeshInstance3D = g._disco(2, Color(0.55, 0.85, 1.0, 0.6), 2.4)
	g.add_child(an)
	salv = {"id": cual, "p": g.world.push_out(g.pos + Vector2.from_angle(randf() * TAU) * 12.0, 1.0), "mm": h[0], "zan": h[1], "as": h[2], "l": la, "an": an, "t": 60.0}
	zan = h[1]
	g.aviso.emit("Una montura salvaje anda cerca")

func _quita() -> void:
	salv["mm"].visible_instance_count = 0
	salv["l"].queue_free(); salv["an"].queue_free()
	salv = {"fin": true}
	if id != "": var h := _hace(id); mm = h[0]; zan = h[1]; asiento = h[2]

func _rodeo(d: float) -> void:
	var r := rodeo
	g.inv = maxf(g.inv, 0.3)
	r["t"] -= d
	var u: Vector2 = r["d"]
	var bien: bool = g.mover.length() > 0.3 and g.mover.normalized().dot(u) > 0.7
	r["q"] = clampf(r["q"] + d * (0.17 if bien else -0.13), 0.0, 1.0)
	if r["t"] <= 0.0:
		r["d"] = u.rotated(randf_range(0.9, 2.4) * (1.0 if randf() < 0.5 else -1.0)); r["t"] = randf_range(1.1, 1.9)
		g.sfx.play("esquiva", 0.2)
	var p: Vector2 = g.world.push_out(g.pos + u * 5.0 * d, 0.5)
	if g.world.y(p) < 1.0: g.pos = p
	salv["p"] = g.pos
	rot = lerp_angle(rot, atan2(-u.x, -u.y), d * 9.0)
	g.mira = u
	_pinta(salv["mm"], salv["id"], g.pos, maxf(0.0, g.world.y(g.pos)) + absf(sin(r["t"] * 9.0)) * 0.35, 6.0, d)
	if r["q"] >= 1.0:
		var c: String = salv["id"]
		de(g.datos)["mias"].append(c); de(g.datos)["va"] = c
		g.cuenta("monturas"); g.sfx.play("nivel"); g.fx(0, g.pos, 4.0, 0.7, Color("a8e8ff"))
		g.suceso.emit("%s es tuya" % M[c][0], M[c][2] + " Llámala con su botón")
		rodeo = {}; _quita(); pon(c); cd = 0.0
	elif r["q"] <= 0.0:
		rodeo = {}; _quita(); g.empuje = -u * 9.0; g.inv = maxf(g.inv, 1.2)
		g.suceso.emit("Te ha tirado", "Volverá otra noche")

## Altura a la que va sentada la heroína ahora mismo
func silla() -> float:
	if not rodeo.is_empty(): return float(salv["as"]) - 0.12 + absf(sin(rodeo["t"] * 9.0)) * 0.35
	return asiento - 0.12 + (0.5 if q[6] == "vuela" else 0.0) + 0.05 * absf(sin(ph)) * cam if va else 0.0
