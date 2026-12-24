extends Node3D
## 1.7: el terreno se rompe y muerde. Objetos rompibles con premio, pólvora, árboles que caen, trampas de Veloren
## y lo que los jefes dejan en el suelo. Siempre en los mismos sitios de cada mundo. (Sin class_name.)

## clase -> modelo, escala, radio, vida, sólido
const TIPO := {
	"barril": ["d_barril", 1.0, 0.45, 18.0, true], "caja": ["d_caja_g", 1.0, 0.5, 22.0, true], "cajon": ["x_o_furniture_crate_0", 1.0, 0.5, 24.0, true], "vasija": ["x_o_chests_chest_haniwa_urn", 1.0, 0.4, 8.0, true],
	"jarra": ["x_o_furniture_jug_clay_M", 1.0, 0.35, 6.0, true], "cesto": ["x_o_furniture_basket_woven_L_lid", 1.0, 0.4, 6.0, true], "saco": ["x_o_furniture_sack_leather_M", 1.0, 0.4, 10.0, true], "calabaza": ["x_o_pumpkin_3", 1.0, 0.4, 6.0, true],
	"polvora": ["x_o_furniture_barrel_wood_coal", 1.05, 0.45, 10.0, true], "cristal": ["x_o_mineral_deposit_crystal_floor_purple_1", 1.0, 0.5, 16.0, true], "colmena": ["x_o_beehive_beehive", 1.0, 0.45, 14.0, true],
	"barricada": ["x_o_barricades_wood_barricades_1", 1.0, 0.75, 70.0, true], "fuego": ["x_b_flamethrower_bone1", 1.0, 0.6, 1e9, true], "lava": ["x_b_lavathrower_bone1", 1.0, 0.6, 1e9, true], "centinela": ["x_b_haniwa_sentry_bone", 1.0, 0.55, 130.0, true],
	"mina": ["x_b_mine", 1.0, 0.5, 1e9, false], "totem_r": ["x_b_gnarling_totem_red", 1.0, 0.5, 90.0, true], "totem_v": ["x_b_gnarling_totem_green", 1.0, 0.5, 90.0, true], "totem_b": ["x_b_gnarling_totem_white", 1.0, 0.5, 90.0, true],
	"cactus": ["x_o_cacti_large_cactus", 1.0, 0.45, 40.0, true], "erizo": ["x_o_sea_urchin_sea_urchin", 1.0, 0.5, 26.0, false], "tela": ["x_t_ensnaring_web", 1.0, 1.0, 20.0, false], "vid": ["x_t_ensnaring_vines", 1.0, 1.0, 20.0, false],
	"pua_h": ["x_t_icespike", 1.0, 0.45, 26.0, true], "pua_f": ["x_t_iron_spike", 1.0, 0.45, 60.0, true], "tumba": ["d_tumba1", 1.0, 0.45, 1e9, true], "resorte": ["x_o_furniture_haniwa_trap_triggered_1", 1.0, 0.7, 1e9, false], "tornado": ["", 1.0, 1.7, 1e9, false], "cofre": ["d_cofre_oro", 1.0, 0.5, 1e9, false]}
## alto en metros de cada modelo, para igualarlos
const ALTO := {"barril": 1.0, "caja": 1.0, "cajon": 0.95, "vasija": 1.0, "jarra": 0.8, "cesto": 0.7, "saco": 0.8, "calabaza": 0.8, "polvora": 1.05, "cristal": 1.5, "colmena": 1.25, "barricada": 1.25, "fuego": 1.0, "lava": 1.0, "centinela": 1.25, "mina": 0.32, "totem_r": 1.5, "totem_v": 1.5, "totem_b": 1.5,
	"cactus": 2.1, "erizo": 0.8, "tela": 0.0, "vid": 0.0, "pua_h": 1.7, "pua_f": 1.2, "tumba": 1.15, "resorte": 1.05, "cofre": 0.9}
const ROMPE := ["barril", "caja", "cajon", "vasija", "jarra", "cesto", "saco", "calabaza"]
## zona -> lo que puede salir en cada casilla, con su peso
const ZON := {
	"guarida": {"cajon": 4, "barril": 3, "tumba": 2, "cristal": 2, "pua_f": 2, "fuego": 1, "polvora": 2, "alijo": 1},
	"capilla": {"cesto": 4, "vasija": 3, "barril": 3, "erizo": 3, "cristal": 1, "resorte": 1, "alijo": 1},
	"brasa": {"polvora": 4, "barril": 3, "cajon": 3, "lava": 2, "fuego": 1, "mina": 2, "alijo": 1},
	"nido": {"tela": 7, "saco": 4, "cesto": 3, "tumba": 1, "cristal": 2, "alijo": 1},
	"templo": {"vasija": 7, "jarra": 5, "centinela": 3, "polvora": 1, "resorte": 2, "pua_f": 2, "fuego": 1, "tumba": 1, "alijo": 1},
	"castillo": {"cajon": 4, "barril": 3, "vasija": 3, "polvora": 2, "tumba": 3, "pua_f": 1, "fuego": 1, "tela": 1, "alijo": 1},
	"bosque": {"barril": 5, "caja": 4, "calabaza": 4, "polvora": 2, "totem_r": 1, "totem_v": 1, "colmena": 2, "alijo": 1, "tumba": 1},
	"marjal": {"barril": 3, "saco": 4, "cesto": 3, "polvora": 1, "totem_v": 2, "totem_b": 1, "vid": 4, "tumba": 2, "alijo": 1},
	"dunas": {"vasija": 6, "jarra": 4, "polvora": 2, "cactus": 4, "centinela": 2, "resorte": 3, "mina": 2, "tornado": 1, "alijo": 1},
	"cumbre": {"caja": 5, "cajon": 4, "saco": 2, "polvora": 2, "pua_h": 4, "totem_b": 1, "alijo": 1},
	"galerias": {"cajon": 4, "barril": 2, "polvora": 3, "cristal": 6, "tela": 4, "mina": 2, "tumba": 1, "alijo": 1},
	"costa": {"barril": 5, "caja": 4, "cesto": 3, "erizo": 5, "polvora": 2, "alijo": 1},
	"selva": {"vasija": 4, "cesto": 4, "polvora": 1, "totem_r": 1, "totem_v": 1, "colmena": 3, "vid": 5, "alijo": 1},
	"quemada": {"barril": 3, "cajon": 3, "polvora": 5, "fuego": 3, "lava": 3, "resorte": 1, "alijo": 1},
	"cielo": {"cesto": 5, "jarra": 4, "caja": 3, "tornado": 3, "colmena": 1, "polvora": 1, "alijo": 1},
	"fondo": {"vasija": 5, "jarra": 3, "erizo": 6, "cristal": 2, "alijo": 1}}
const Dific := preload("res://scripts/dificultad.gd")
const CEL := 10.0

var g
var l := []                 # {k, p, n, r, hp, sol, t, est, cel...}
var cel := {}
var rotos := {}             # "x,y,i" -> true: lo que ya rompiste no vuelve
var pozas := []             # lava que se enfría: {p, r, t, n}
var tiros := []             # dardos: {p, v, t, n}
var cola := []              # estallidos en cadena: [t, p, r, x]
var caen := []              # árboles que caen: {n, d, t, p, a}
var luz: OmniLight3D        # resplandor de la lava cercana
var _c := 0.0
var _a := 0.0
var _q := 0.0
var _pic := 0.0

func _ready() -> void:
	luz = OmniLight3D.new()
	luz.light_color = Color("ff6a20"); luz.light_energy = 0.0; luz.omni_range = 9.0
	add_child(luz)

func dur() -> float: return 1.0 + g.tt() / 900.0

# ---------- Poner ----------
func pon(k: String, p: Vector2, id := "", s := 1.0) -> Dictionary:
	var q: Array = TIPO[k]
	var n: Node3D
	var y0: float = g.world.ras(p)
	if k == "tornado": n = _torno()
	elif k in ["tela", "vid"]:
		n = Node3D.new()
		var mi: MeshInstance3D = g._mi(Art.archivo(q[0]), Art.mat(Art.SH_BODY))
		var a := mi.mesh.get_aabb()
		if k == "tela": mi.rotation.x = -PI / 2.0; mi.scale = Vector3.ONE * 2.6 / maxf(a.size.x, a.size.y); mi.position.y = 0.06
		else: mi.scale = Vector3(2.4 / a.size.x, 1.1 / a.size.x, 2.4 / a.size.z)
		n.add_child(mi)
	else:
		var mi: MeshInstance3D = g._mi(Art.archivo(q[0]), Art.mat(Art.SH_BODY))
		var a := mi.mesh.get_aabb()
		var e: float = ALTO[k] * s / a.size.y
		mi.scale = Vector3.ONE * e
		mi.position = Vector3(-a.get_center().x * e, -a.position.y * e - (0.62 if k == "resorte" else 0.0), -a.get_center().z * e)
		n = Node3D.new()
		n.add_child(mi)
		n.rotation.y = randf() * TAU if k not in ["barricada", "tumba"] else 0.0
	n.position = Vector3(p.x, y0, p.y)
	add_child(n)
	if k in ["polvora", "totem_r", "totem_v", "totem_b", "mina"]:
		var ao: MeshInstance3D = g._disco(2, {"polvora": Color(1.0, 0.35, 0.1, 0.5), "totem_r": Color(1.0, 0.25, 0.2, 0.5), "totem_v": Color(0.4, 1.0, 0.4, 0.5), "totem_b": Color(1, 1, 1, 0.45), "mina": Color(1.0, 0.1, 0.1, 0.5)}[k], 0.85 if k in ["polvora", "mina"] else 1.4)
		ao.position.y = 0.07; n.add_child(ao)
	if k in ["fuego", "lava"]: n.set_meta("ch", _chorro(n))
	var o := {"k": k, "p": p, "n": n, "r": q[2] * s, "hp": q[3] * (dur() if q[3] < 1e8 else 1.0), "sol": q[4], "t": randf_range(0.5, 2.5), "est": 0, "id": id, "d": Vector2.RIGHT, "vida": 1e9, "g": 0.0}
	l.append(o)
	return o

func _torno() -> Node3D:
	var n := Node3D.new()
	var ps := GPUParticles3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	pm.emission_ring_axis = Vector3.UP; pm.emission_ring_radius = 0.5; pm.emission_ring_inner_radius = 0.2; pm.emission_ring_height = 0.2
	pm.direction = Vector3.UP; pm.spread = 8.0; pm.gravity = Vector3.ZERO
	pm.initial_velocity_min = 2.6; pm.initial_velocity_max = 3.8
	pm.orbit_velocity_min = 0.0; pm.orbit_velocity_max = 0.0
	pm.radial_accel_min = 1.2; pm.radial_accel_max = 1.8
	pm.tangential_accel_min = 9.0; pm.tangential_accel_max = 13.0
	var bm := BoxMesh.new(); bm.size = Vector3.ONE * 0.2
	var m := StandardMaterial3D.new(); m.albedo_color = Color("e8dcc0") if g.zona == "dunas" else Color("e8f0ff"); m.emission_enabled = true; m.emission = m.albedo_color * 0.35; bm.material = m
	ps.process_material = pm; ps.draw_pass_1 = bm; ps.amount = 90; ps.lifetime = 1.3; ps.local_coords = true
	ps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(ps)
	return n

## Chorro de fuego de los lanzallamas (apunta hacia -Z, como el modelo)
func _chorro(n: Node3D) -> GPUParticles3D:
	var ps := GPUParticles3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 0.02, -1); pm.spread = 12.0; pm.gravity = Vector3(0, 1.2, 0)
	pm.initial_velocity_min = 8.0; pm.initial_velocity_max = 11.5
	var cr := Curve.new(); cr.add_point(Vector2(0, 0.35)); cr.add_point(Vector2(0.5, 1.0)); cr.add_point(Vector2(1, 0.15))
	var ct := CurveTexture.new(); ct.curve = cr
	pm.scale_curve = ct; pm.scale_min = 0.6; pm.scale_max = 1.5
	var gr := Gradient.new(); gr.colors = PackedColorArray([Color(1.0, 0.42, 0.07), Color(0.85, 0.14, 0.01), Color(0.18, 0.02, 0.01)]); gr.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	var gt := GradientTexture1D.new(); gt.gradient = gr
	pm.color_ramp = gt
	var bm := BoxMesh.new(); bm.size = Vector3.ONE * 0.32
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.vertex_color_use_as_albedo = true; bm.material = m
	ps.process_material = pm; ps.draw_pass_1 = bm; ps.amount = 70; ps.lifetime = 0.5; ps.emitting = false
	ps.position = Vector3(0, 0.75, -0.3); ps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ps.visibility_aabb = AABB(Vector3(-4, -2, -8), Vector3(8, 6, 10))
	n.add_child(ps)
	return ps

func _quita(o: Dictionary) -> void:
	if is_instance_valid(o["n"]): o["n"].queue_free()
	o["hp"] = -1.0; o["fuera"] = true

func limpia() -> void:
	for o: Dictionary in l: _quita(o)
	l.clear(); cel.clear(); pozas.clear()

func _hueco(p: Vector2, r: float) -> bool:
	if p.length() < 7.0 or g.world.av and (g.world._llano(p, 2.0) or g.world._a_senda(p, g.world.sendas) < 2.2): return false
	for v: Vector2 in [Vector2.ZERO, Vector2(r, 0), Vector2(-r, 0), Vector2(0, r), Vector2(0, -r)]: if absf(g.world.y(p + v)) > 0.1: return false
	return g.world.push_out(p, r + 0.2).distance_to(p) < 0.02 and not g.pel.hay_charco(p) and not g.pel._en_celda(p)

## Reparte por casillas alrededor; cada una siempre trae lo mismo
func _siembra() -> void:
	var c := Vector2i(floori(g.pos.x / CEL), floori(g.pos.y / CEL))
	for x in range(c.x - 2, c.x + 3):
		for y in range(c.y - 2, c.y + 3):
			var k := Vector2i(x, y)
			if cel.has(k): continue
			cel[k] = true
			var r := RandomNumberGenerator.new()
			r.seed = hash(Vector3i(x, y, g.world.seed_ + 170))
			var di: int = Dific.de(g.osc)              # más difícil: más cosas, y más de ellas muerden
			if r.randf() > [0.6, 0.7, 0.78, 0.86][di]: continue
			var t: Dictionary = ZON[g.world.en(Vector2(x + 0.5, y + 0.5) * CEL)]
			if di > 0:
				t = t.duplicate()
				for z: String in t: if z not in ROMPE and z != "alijo": t[z] *= [1.0, 1.5, 1.8, 2.3][di]
			var u := r.randf() * float(t.values().reduce(func(a, b): return a + b))
			var q := ""
			for z: String in t:
				u -= t[z]
				if u <= 0.0: q = z; break
			var p := Vector2(x + r.randf_range(0.2, 0.8), y + r.randf_range(0.2, 0.8)) * CEL
			if g.world.mapa != null and (not g.world.mapa.libre(p) or g.world.mapa.liq(p) > 0): continue
			_grupo(q, p, r, "%d,%d" % [x, y])
	for k: Vector2i in cel.keys(): if maxi(absi(k.x - c.x), absi(k.y - c.y)) > 3: cel.erase(k)
	for o: Dictionary in l: if o["vida"] > 1e8 and o["p"].distance_to(g.pos) > CEL * 3.6: _quita(o)

func _grupo(q: String, p: Vector2, r: RandomNumberGenerator, id: String) -> void:
	var n := 1
	if q in ROMPE: n = r.randi_range(1, 4)
	elif q in ["cristal", "erizo", "pua_h", "resorte"]: n = r.randi_range(2, 4)
	elif q in ["mina", "cactus"]: n = r.randi_range(1, 3)
	elif q == "polvora": n = r.randi_range(1, 2)
	if q == "alijo":                       # un cofre encerrado entre barricadas
		if rotos.has(id) or not _hueco(p, 2.0): return
		pon("cofre", p, id)
		for i in 5:
			var v := Vector2.from_angle(TAU * i / 5.0 + r.randf() * 0.2)
			if rotos.has("%s,%d" % [id, i]): continue
			var o := pon("barricada", p + v * 1.55, "%s,%d" % [id, i])
			o["n"].rotation.y = atan2(v.x, v.y)
		return
	for i in n:
		var w := p + (Vector2.from_angle(TAU * i / n + r.randf()) * r.randf_range(0.7, 1.5) * (1.6 if q in ["mina", "resorte", "cactus"] else 1.0) if n > 1 else Vector2.ZERO)
		var kk := "%s,%d" % [id, i]
		var kind := q
		if q in ROMPE and i > 0 and r.randf() < 0.35: kind = ZON[g.zona].keys().filter(func(z): return z in ROMPE)[r.randi() % ZON[g.zona].keys().filter(func(z): return z in ROMPE).size()]
		if rotos.has(kk) or not _hueco(w, 0.5): continue
		pon(kind, w, kk, r.randf_range(0.9, 1.15) if q not in ["fuego", "lava", "mina"] else 1.0)

# ---------- Romper ----------
## Un golpe del jugador en un círculo (o en un arco)
func golpea(p: Vector2, r: float, x: float, dir := Vector2.ZERO, arco := -2.0) -> void:
	for o: Dictionary in l:
		if o["hp"] <= 0.0 or o["hp"] > 1e8: continue
		var v: Vector2 = o["p"] - p
		if v.length() > r + o["r"]: continue
		if arco > -1.0 and v.length() > 0.6 and v.normalized().dot(dir) < arco - 0.15: continue
		_hiere(o, x)

## Un proyectil tuyo que choca con algo rompible
func toca(p: Vector2, x: float) -> bool:
	for o: Dictionary in l:
		if o["hp"] > 0.0 and o["hp"] < 1e8 and o["p"].distance_squared_to(p) < (o["r"] + 0.15) * (o["r"] + 0.15): _hiere(o, x); return true
	return false

func _hiere(o: Dictionary, x: float) -> void:
	o["hp"] -= x; o["g"] = 1.0
	if o["hp"] <= 0.0 and not o.has("fuera"): _rompe(o)
	elif o["k"] == "colmena" and o["est"] == 0: _rompe(o)

func _rompe(o: Dictionary) -> void:
	var p: Vector2 = o["p"]
	var k: String = o["k"]
	if o["id"] != "": rotos[o["id"]] = true
	_quita(o)
	g.sfx.play("piedra" if k in ["vasija", "jarra", "cristal", "centinela", "pua_h", "pua_f"] else "golpe", 0.15)
	g.fx(0, p, 1.2, 0.25, Color("e0c090")); if g.ef != null: g.ef.estallido(p, 0.7, "hielo" if k in ["cristal", "pua_h"] else "")
	if k in ROMPE: g.cuenta("rotos"); _premio(p, k)
	match k:
		"polvora": cola.append([0.28, p, 3.3, (70.0 + 9.0 * g.niv) * g.m_dmg() * dur()])
		"cristal": cola.append([0.16, p, 2.5, (34.0 + 5.0 * g.niv) * g.m_dmg() * dur()])
		"colmena": _abejas(p)
		"centinela", "totem_r", "totem_v", "totem_b":
			g.cuenta("trampas")
			for i in 3: g.orbes.append([p + Vector2.from_angle(TAU * i / 3.0) * 0.6, 4 + g.niv / 4, 0.0])
		"tela", "vid": g.cuenta("trampas")

func _premio(p: Vector2, k: String) -> void:
	var x := randf()
	if x < 0.42: g.orbes.append([p, 2 + g.niv / 5, 0.0])
	elif x < 0.72:
		var c := randi_range(2, 5)
		g.datos["cera"] = int(g.datos["cera"]) + c
		g.numero.emit(Vector3(p.x, 1.5, p.y), "+%d cera" % c, Color("ffe0a0"))
	elif x < 0.86 and g.con_b != null:
		var m: String = {"calabaza": "hierba", "cesto": "seta", "vasija": "hierro", "jarra": "gema", "saco": "hierba"}.get(k, "madera")
		var ma: Dictionary = g.Consumo.mat(g.datos)
		ma[m] = int(ma.get(m, 0)) + 1; g.con_b.cogido[m] = int(g.con_b.cogido.get(m, 0)) + 1
		g.numero.emit(Vector3(p.x, 1.5, p.y), "+1 %s" % g.Consumo.MAT[m][0], Color("c8f0a0"))
	elif x < 0.925: g._extra("frasco", p)
	elif x < 0.94: g.soltar_equipo(p, false)

func _abejas(p: Vector2) -> void:
	g.sfx.play("disparo", 0.3); g.fx(0, p, 2.4, 0.4, Color("ffd84a"))
	var o: Array = g.cerca(p, 7.0)
	for i in 10:
		g.proys.append({"f": "entorno", "p": p, "v": Vector2.from_angle(TAU * i / 10.0) * 7.0, "d": (8.0 + 1.5 * g.niv) * g.m_dmg() * dur(), "vida": 3.0, "bus": o[i % o.size()] if not o.is_empty() else null, "pasa": 1, "hit": {}, "g": 0.6, "ti": "veneno"})
	if o.is_empty() and p.distance_to(g.pos) < 3.0: g.causa = "trampas"; g.dano(5.0 * dur())

func estalla(p: Vector2, r: float, x: float, mio := true) -> void:
	g.sfx.play("estallido", 0.08); g.sac = maxf(g.sac, 0.35)
	g.fx(0, p, r * 1.2, 0.4, Color("ff9a50"))
	if g.ef != null: g.ef.estallido(p, r, "")
	var f0: String = g.fte
	g.fte = "entorno"
	for e in g.cerca(p, r): g.herir(e, x, (e.p - p).normalized() * 9.0, "fuego")
	g.fte = f0
	if p.distance_to(g.pos) < r * 0.85: g.causa = "trampas"; g.dano_suelo((13.0 if mio else 19.0) * dur())
	golpea(p, r, 60.0 * dur())
	tala(p, r * 0.8, (p - g.pos).normalized())

# ---------- Árboles ----------
## Tira los árboles y rocas de un círculo. Los llaman el golpe cargado, las explosiones y las embestidas
func tala(p: Vector2, r: float, dir: Vector2) -> void:
	if g.world.rui != null: return
	var c := Vector2i(floori(p.x / 16.0), floori(p.y / 16.0))
	for x in range(c.x - 1, c.x + 2):
		for y in range(c.y - 1, c.y + 2):
			var li: Array = g.world.solids.get(Vector2i(x, y), [])
			for s: Array in li.duplicate():
				if s.size() < 5 or s[0].distance_to(p) > r + s[1]: continue
				if caen.size() > 5: return
				li.erase(s)
				var mm: MultiMesh = s[2]
				var xf: Transform3D = mm.get_instance_transform(s[3])
				mm.set_instance_transform(s[3], Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -9, 0)))
				_cae(s, xf, dir)

func _cae(s: Array, xf: Transform3D, dir: Vector2) -> void:
	var id: String = s[4]
	var al: float = g.world.meshes[id].get_aabb().size.y * xf.basis.get_scale().y
	var q: Vector2 = s[0]
	g.cuenta("talados")
	if al < 1.9:                       # roca o mata: se deshace
		g.sfx.play("piedra", 0.1); g.fx(0, q, 1.6, 0.3, Color("c8b090")); if g.ef != null: g.ef.estallido(q, 1.0, "")
		_da("piedra", q, 1)
		return
	var n := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = g.world.meshes[id]
	mi.material_override = Art.mat(Art.SH_PROP, {"wind": 0.0})
	mi.scale = xf.basis.get_scale(); mi.rotation.y = xf.basis.get_euler().y
	n.add_child(mi)
	n.position = Vector3(q.x, g.world.ras(q), q.y)
	add_child(n)
	g.sfx.play("tierra", 0.1)
	caen.append({"n": n, "d": dir if dir.length() > 0.1 else Vector2.RIGHT, "t": 0.0, "p": q, "al": al, "hecho": false})

func _da(m: String, p: Vector2, k: int) -> void:
	if g.con_b == null: return
	var ma: Dictionary = g.Consumo.mat(g.datos)
	ma[m] = int(ma.get(m, 0)) + k; g.con_b.cogido[m] = int(g.con_b.cogido.get(m, 0)) + k
	g.numero.emit(Vector3(p.x, 1.6, p.y), "+%d %s" % [k, g.Consumo.MAT[m][0]], Color("c8f0a0"))

# ---------- Lo que dejan los jefes ----------
const FRIOS := ["yeti", "gigante_hielo", "aliento_blanco", "tursus", "mamut", "adlet", "lobo_hielo"]
const LAVA := ["dragon", "gigante_fuego", "maestra_forja", "tarasca", "golem_hierro"]
const PUAS := ["minotauro", "golem_piedra", "general_barro", "rey_cantaro", "golem_barro", "ciclope", "segador"]
func pisa(e) -> void:
	golpea(e.p, 4.0, 60.0 * dur()); tala(e.p, 3.2, (g.pos - e.p).normalized())
	if e.id in FRIOS: _corona(e, "pua_h")
	elif e.id in PUAS: _corona(e, "pua_f")
	elif e.id in LAVA: for i in 3: charco(e.p + Vector2.from_angle(TAU * i / 3.0 + randf()) * randf_range(2.5, 4.5), 1.5, 7.0)
func _corona(e, k: String) -> void:
	if l.filter(func(o): return o["vida"] < 1e8).size() > 16: return
	var a := randf() * TAU
	for i in 6:
		var p: Vector2 = e.p + Vector2.from_angle(a + TAU * i / 6.0) * 4.6
		if p.distance_to(g.pos) < 1.2 or absf(g.world.y(p)) > 0.1: continue
		pon(k, p)["vida"] = 9.0
func arrolla(e) -> void:
	golpea(e.p, e.r + 0.5, 80.0 * dur()); tala(e.p, e.r + 0.3, e.dir)
func red(p: Vector2) -> void: pon("tela", p)["vida"] = 6.0
func impacto(e_id: String, p: Vector2, r: float) -> void: if e_id in LAVA: charco(p, r * 0.8, 6.0)

func charco(p: Vector2, r: float, t: float) -> void:
	if pozas.size() > 12: return
	var n: Node3D = g.pel._charco(r, true)
	n.position = Vector3(p.x, g.world.ras(p) + 0.02, p.y)
	add_child(n)
	pozas.append({"p": p, "r": r, "t": t, "n": n})

func en_lava(p: Vector2) -> bool:
	for q: Dictionary in pozas: if q["p"].distance_to(p) < q["r"] * 0.92: return true
	return g.world.lava(p)

# ---------- Cada paso ----------
## La heroína no atraviesa lo macizo (salvo que salte por encima)
func fuera(p: Vector2, rad: float) -> Vector2:
	if g.alto > 0.9: return p
	for o: Dictionary in l:
		if not o["sol"] or o["hp"] <= 0.0: continue
		var d: Vector2 = p - o["p"]
		var m: float = o["r"] + rad
		if d.length_squared() < m * m: p = o["p"] + (d.normalized() if d.length_squared() > 0.0001 else Vector2.RIGHT) * m
	return p

func paso(d: float) -> void:
	_c -= d
	if _c <= 0.0:
		_c = 0.5
		if g.world.rui == null and g.modo != "refugio": _siembra()
	_auto(d)
	for o: Dictionary in l:
		if o.has("fuera"): continue
		o["vida"] -= d
		if o["g"] > 0.0: o["g"] = maxf(0.0, o["g"] - d * 5.0); o["n"].rotation.z = sin(o["g"] * 18.0) * 0.12 * o["g"]
		if o["vida"] <= 0.0: _quita(o); continue
		if o["vida"] < 1.0 and o["k"] != "tela": o["n"].position.y = -1.6 * (1.0 - o["vida"])
		_trampa(o, d)
	l = l.filter(func(o): return not o.has("fuera"))
	for q: Array in cola: q[0] -= d
	var ya := cola.filter(func(q): return q[0] <= 0.0)
	cola = cola.filter(func(q): return q[0] > 0.0)
	for q: Array in ya: estalla(q[1], q[2], q[3])
	for q: Dictionary in pozas:
		q["t"] -= d
		q["n"].scale = Vector3.ONE * clampf(q["t"] * 1.5, 0.01, 1.0)
		if q["t"] <= 0.0: q["n"].queue_free()
	pozas = pozas.filter(func(q): return q["t"] > 0.0)
	_dardos(d)
	_troncos(d)
	_quema(d)

## Al pasar junto a algo rompible, le da un golpe sola (si no está peleando)
func _auto(d: float) -> void:
	_pic -= d
	if _pic > 0.0 or g.esq > 0.0 or g.carga >= 0.0 or g.guardia: return
	for o: Dictionary in l:
		if (o["k"] in ROMPE or o["k"] in ["barricada", "tela", "vid"]) and o["p"].distance_to(g.pos) < o["r"] + 1.05:
			_pic = 0.3
			_hiere(o, 12.0 * dur() + g.niv)
			if g.hero.clip == "": g.hero.gesto("recoge", 0.3)
			return

func _trampa(o: Dictionary, d: float) -> void:
	var p: Vector2 = o["p"]
	var h: float = p.distance_to(g.pos)
	o["t"] -= d
	match o["k"]:
		"fuego", "lava":
			if o["est"] == 0:
				if o["t"] <= 0.0 and h < 9.0:
					o["est"] = 1; o["t"] = 0.85; o["d"] = (g.pos - p).normalized()
					for i in 3: g.fx(3, p + o["d"] * (1.3 + i * 1.5), 0.8 + 0.25 * i, 0.85, Color("ff5a20"))
				elif o["t"] <= 0.0: o["t"] = 0.4
			elif o["est"] == 1:
				o["n"].rotation.y = atan2(-o["d"].x, -o["d"].y)
				if o["t"] <= 0.0: o["est"] = 2; o["t"] = 1.4; o["c"] = 0.0; o["n"].get_meta("ch").emitting = true; g.sfx.play("fuego", 0.1)
			else:
				o["c"] -= d
				if o["c"] <= 0.0:
					o["c"] = 0.16
					var al: float = minf(5.2, (1.4 - o["t"]) * 11.0)
					var v: Vector2 = g.pos - p
					if v.length() < al and v.normalized().dot(o["d"]) > 0.9: g.causa = "trampas"; g.dano_suelo(9.0 * dur())
					for e in g.cerca(p + o["d"] * 2.6, 3.0):
						var w: Vector2 = e.p - p
						if w.length() < al + e.r and w.normalized().dot(o["d"]) > 0.86: g._quema(e, 5.0 * dur() + g.niv, 2.5); g.herir(e, 5.0 * dur() + g.niv, w.normalized() * 1.5, "fuego")
				if o["t"] <= 0.25: o["n"].get_meta("ch").emitting = false
				if o["t"] <= 0.0:
					if o["k"] == "lava": charco(p + o["d"] * 3.4, 1.5, 5.0)
					o["est"] = 0; o["t"] = randf_range(2.4, 3.6)
		"centinela":
			if o["est"] == 0:
				if o["t"] <= 0.0 and h < 10.0 and h > 1.6: o["est"] = 1; o["t"] = 0.6; o["c"] = 0.0; o["s"] = 3; g.fx(3, p, 0.9, 0.6, Color("ff5a30"))
				elif o["t"] <= 0.0: o["t"] = 0.4
			elif o["t"] <= 0.0:
				o["c"] -= d
				if o["c"] <= 0.0:
					o["c"] = 0.22; o["s"] -= 1
					var v: Vector2 = (g.pos + g.mover * 1.2 - p).normalized().rotated(randf_range(-0.07, 0.07))
					o["n"].rotation.y = atan2(-v.x, -v.y)
					var n: MeshInstance3D = g._mi(Art.archivo("x_a_projectile_simple_arrow"), Art.mat(Art.SH_BODY))
					n.transform = Transform3D((Basis(Vector3.UP, atan2(-v.x, -v.y)) * g.tum).scaled(Vector3.ONE * 1.15), Vector3(p.x, 0.9, p.y))
					add_child(n)
					tiros.append({"p": p + v * 0.8, "v": v * 11.0, "t": 1.3, "n": n})
					g.sfx.play("disparo", 0.2)
					if o["s"] <= 0: o["est"] = 0; o["t"] = randf_range(2.6, 3.8)
		"mina":
			if o["est"] == 0:
				if h < 1.15 and g.alto < 0.4 or g.cerca(p, 0.8).any(func(e): return not e.b.has("vuela")):
					o["est"] = 1; o["t"] = 0.75; g.fx(3, p, 2.7, 0.75, Color("ff2f3c")); g.sfx.play("campana", 0.6)
			elif o["t"] <= 0.0:
				if o["id"] != "": rotos[o["id"]] = true
				_quita(o); estalla(p, 2.7, (45.0 + 7.0 * g.niv) * dur(), false)
		"totem_r", "totem_v", "totem_b":
			if o["t"] <= 0.0:
				o["t"] = 2.2
				var li: Array = g.cerca(p, 7.0).filter(func(e): return not e.b.has("eterna") and not e.b.has("jefe") and not e.b.has("menor"))
				if li.is_empty(): return
				g.fx(0, p, 7.0, 0.5, {"totem_r": Color("ff5a4a"), "totem_v": Color("7aff7a"), "totem_b": Color("ffffff")}[o["k"]] * Color(1, 1, 1, 0.5))
				for e in li:
					match o["k"]:
						"totem_v": e.hp = minf(e.mhp, e.hp + minf(e.mhp * 0.1, 40.0 * dur()))
						"totem_r": e.prisa = 2.4
						"totem_b": e.prot = 2.4
		"cactus", "erizo", "pua_h", "pua_f":
			if o["t"] <= 0.0:
				o["t"] = 0.3
				if h < o["r"] + 0.62 and g.alto < 0.8: g.causa = "trampas"; g.dano(6.0 * dur()); g.empuje = (g.pos - p).normalized() * 4.0
				for e in g.cerca(p, o["r"] + 0.25): if not e.b.has("ataques") and e.kb.length() > 1.0: g.herir(e, 9.0 * dur() + g.niv, Vector2.ZERO, "punta")
		"resorte":
			var y := 0.0
			match o["est"]:
				0: if o["t"] <= 0.0 and (h < 1.3 and g.alto < 0.4 or g.cerca(p, 0.9).any(func(e): return not e.b.has("vuela"))): o["est"] = 1; o["t"] = 0.55; g.fx(3, p, 1.1, 0.55, Color("ff2f3c"))
				1: if o["t"] <= 0.0:
					o["est"] = 2; o["t"] = 0.8; g.sfx.play("tajo", 0.2)
					if h < 1.2 and g.alto < 0.5: g.causa = "trampas"; g.dano_suelo(13.0 * dur())
					for e in g.cerca(p, 1.1): if not e.b.has("vuela"): g.herir(e, 26.0 * dur() + 3.0 * g.niv, Vector2.ZERO, "punta")
				2:
					y = 0.62
					if o["t"] <= 0.0: o["est"] = 0; o["t"] = 1.6
			var mi: Node3D = o["n"]
			mi.position.y = move_toward(mi.position.y, y, d * (9.0 if y > 0.0 else 2.0))
		"tela", "vid":
			if h < 1.25 and g.alto < 0.3: g.frenada = maxf(g.frenada, 0.2)
			if o["t"] <= 0.0:
				o["t"] = 0.4
				for e in g.cerca(p, 1.1): if not e.b.has("ataques") and not e.id in ["arana", "viuda", "tejedora"]: e.lento = maxf(e.lento, 0.7)
		"tornado":
			if o["est"] == 0: o["est"] = 1; o["d"] = Vector2.from_angle(randf() * TAU); o["o"] = p
			o["d"] = o["d"].rotated(sin(g.t * 0.7 + o["o"].x) * d * 1.4)
			if p.distance_to(o["o"]) > 6.0: o["d"] = (o["o"] - p).normalized()
			o["p"] = p + o["d"] * d * 1.7
			o["n"].position = Vector3(o["p"].x, g.world.ras(o["p"]), o["p"].y)
			if h < 4.2 and g.esq <= 0.0: g.empuje += ((p - g.pos).normalized() * 7.0 + (p - g.pos).orthogonal().normalized() * 9.0) * d * (1.6 if h < 2.4 else 0.8)
			if h < 1.3 and g.alto <= 0.1 and o["t"] <= 0.0: o["t"] = 1.6; g.vy = 9.5; g.alto = 0.01; g.causa = "trampas"; g.dano(5.0 * dur()); g.sfx.play("aire")
			for e in g.cerca(o["p"], 3.4): if not e.b.has("ataques"): e.kb += ((p - e.p) * 2.2 + (p - e.p).orthogonal() * 3.0) * d * 3.0
		"cofre":
			if h < 1.15:
				rotos[o["id"]] = true; _quita(o); g._extra("cofre", p); g.cuenta("alijos")
		"tumba":                       # cavar: te quedas al lado
			var qu: bool = h < 1.5 and g.mover.length() < 0.2 and not g.acabado
			o["c"] = clampf(float(o.get("c", 0.0)) + (d / 2.0 if qu else -d), 0.0, 1.0)
			if qu and g.hero.clip == "" and _pic <= 0.0: _pic = 0.45; g.hero.gesto("recoge", 0.45); g.sfx.play("tierra", 0.15); g.fx(0, p, 0.9, 0.25, Color("8a6a4a"))
			if o["c"] >= 1.0:
				rotos[o["id"]] = true; o["id"] = ""; _quita(o); g.cuenta("tumbas")
				if randf() < 0.45:
					g.suceso.emit("No era un tesoro", "Se han despertado")
					for i in 5 + g.niv / 8: g.crear(g.z["esp"]["duro" if i == 0 else "andar"].pick_random(), p + Vector2.from_angle(randf() * TAU) * 2.4, 1.0 + g.tt() / 300.0)
				else:
					if randf() < 0.4: g.soltar_equipo(p, true)
					else: g._extra("cofre", p)
					g.suceso.emit("Algo brillaba", "Buena pala")

func _dardos(d: float) -> void:
	for q: Dictionary in tiros:
		q["t"] -= d; q["p"] += q["v"] * d
		q["n"].position = Vector3(q["p"].x, 0.9 + maxf(0.0, g.world.y(q["p"])), q["p"].y)
		if q["p"].distance_squared_to(g.pos) < 0.3 and g.esq <= 0.0 and g.alto < 0.9: g.causa = "trampas"; g.dano(8.0 * dur()); q["t"] = 0.0; continue
		for e in g.cerca(q["p"], 0.2): g.herir(e, 14.0 * dur() + 2.0 * g.niv, q["v"].normalized() * 3.0, "punta"); q["t"] = 0.0; break
	for q: Dictionary in tiros: if q["t"] <= 0.0: q["n"].queue_free()
	tiros = tiros.filter(func(q): return q["t"] > 0.0)

func _troncos(d: float) -> void:
	for q: Dictionary in caen:
		q["t"] += d
		var u := minf(1.0, q["t"] / 0.75)
		var a := PI * 0.49 * u * u
		q["n"].basis = Basis(Vector3(q["d"].y, 0, -q["d"].x).normalized(), a)
		if u >= 1.0 and not q["hecho"]:
			q["hecho"] = true
			g.sfx.play("pisoton", 0.1); g.sac = maxf(g.sac, 0.3)
			var f0: String = g.fte
			g.fte = "entorno"
			var fin: Vector2 = q["p"] + q["d"] * q["al"]
			for e in g.en.duplicate(): if e.hp > 0.0 and not e.b.has("vuela") and Geometry2D.get_closest_point_to_segment(e.p, q["p"], fin).distance_to(e.p) < 1.1 + e.r: g._aturde(e, 1.2); g.herir(e, (40.0 + 6.0 * g.niv) * dur(), Vector2.ZERO, "impacto")
			g.fte = f0
			for i in 3: g.fx(0, q["p"].lerp(fin, 0.3 + 0.3 * i), 1.3, 0.35, Color("c8b090"))
			_da("madera", q["p"].lerp(fin, 0.5), 2)
		if q["t"] > 1.6: q["n"].position.y -= d * 1.2
		if q["t"] > 2.8: q["n"].queue_free()
	caen = caen.filter(func(q): return q["t"] <= 2.8)

## Lava: quema a quien la pisa y tiñe de rojo lo que tiene cerca
func _quema(d: float) -> void:
	_a -= d
	if _a <= 0.0:
		_a = 0.5
		if g.alto < 0.35 and en_lava(g.pos): g.causa = "trampas"; g.dano_suelo((6.0 if g.zona == "brasa" else 10.0) * dur()); g.hfl = maxf(g.hfl, 0.4)
		if not pozas.is_empty() or g.world.hay_lava():
			for e in g.en: if not e.b.has("vuela") and not e.b.has("ataques") and e.p.distance_squared_to(g.pos) < 260.0 and Bestias.factor(e.id, "fuego") >= 1.0 and en_lava(e.p): g._quema(e, 7.0 * dur() + 1.5 * g.niv, 2.5)
	_q -= d
	if _q <= 0.0:
		_q = 0.25
		var m := Vector2.INF
		if g.world.hay_lava() or not pozas.is_empty():
			for r: float in [0.0, 2.0, 4.0, 6.5]:
				for i in (1 if r == 0.0 else 8):
					var p: Vector2 = g.pos + Vector2.from_angle(TAU * i / 8.0) * r
					if en_lava(p): m = p; break
				if m != Vector2.INF: break
		luz.set_meta("p", m)
	var o: Vector2 = luz.get_meta("p", Vector2.INF)
	if o != Vector2.INF: luz.position = luz.position.lerp(Vector3(o.x, 1.1, o.y), minf(1.0, d * 5.0))
	luz.light_energy = move_toward(luz.light_energy, 2.6 + 0.4 * sin(g.t * 5.0) if o != Vector2.INF else 0.0, d * 5.0)

const Bestias := preload("res://scripts/bestias.gd")
