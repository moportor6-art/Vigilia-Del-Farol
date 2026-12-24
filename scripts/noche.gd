extends RefCounted
## 0.85: la hora, la luna, el tiempo que cambia y los sucesos de la noche. (Sin class_name: llega por el actualizador.)

const LUNAS := {
	"creciente": ["Luna creciente", "Noche tranquila.", {}],
	"llena": ["Luna llena", "Más experiencia, pero corren más.", {"xp": 0.2}],
	"nueva": ["Luna nueva", "Más oscura y con más veteranas.", {"crit": 0.04}],
	"azul": ["Luna azul", "Los materiales salen dobles.", {}],
	"dorada": ["Luna dorada", "Cae más equipo.", {}]}
## tiempo -> [nombre, qué hace, color, cantidad, velocidad, tamaño]
const TIEMPOS := {
	"claro": ["Despejado", "", "", 0, Vector3.ZERO, Vector3.ZERO],
	"lluvia": ["Lluvia", "Las criaturas se mojan", "a8c8e0", 420, Vector3(1.0, -15.0, 0.0), Vector3(0.018, 0.5, 0.018)],
	"tormenta": ["Tormenta", "Caen rayos", "a8c8e0", 520, Vector3(2.5, -17.0, 0.0), Vector3(0.018, 0.55, 0.018)],
	"niebla": ["Niebla", "Se ve menos; más experiencia", "", 0, Vector3.ZERO, Vector3.ZERO],
	"viento": ["Vendaval", "Corres más; el aire empuja", "d8d0b8", 130, Vector3(9.0, -0.6, 1.5), Vector3(0.12, 0.03, 0.03)],
	"brasas": ["Brasas", "El fuego dura más", "ff9a4a", 120, Vector3(0.6, -1.2, 0.2), Vector3(0.05, 0.05, 0.05)],
	"nevada": ["Nevada", "Las criaturas van más lentas", "ffffff", 340, Vector3(1.2, -2.4, 0.5), Vector3(0.07, 0.07, 0.07)],
	"polvo": ["Polvo de cristal", "Más golpes críticos", "c0a8ff", 160, Vector3(0.2, -0.7, 0.2), Vector3(0.05, 0.05, 0.05)]}
const TOCA := {
	"guarida": ["claro", "polvo", "niebla", "polvo"], "capilla": ["claro", "lluvia", "tormenta", "niebla"], "brasa": ["claro", "brasas", "viento", "brasas"], "nido": ["claro", "niebla", "polvo", "niebla"],
	"templo": ["claro", "polvo", "niebla", "viento"],
	"castillo": ["claro", "niebla", "tormenta", "polvo"],
	"bosque": ["claro", "lluvia", "tormenta", "niebla", "viento", "brasas"], "marjal": ["claro", "niebla", "tormenta", "niebla"], "dunas": ["claro", "viento", "brasas", "niebla"],
	"cumbre": ["claro", "nevada", "niebla", "viento"], "galerias": ["claro", "polvo", "niebla", "polvo"], "costa": ["claro", "lluvia", "tormenta", "niebla", "viento"],
	"selva": ["claro", "lluvia", "niebla", "tormenta"], "quemada": ["claro", "brasas", "viento", "brasas"], "cielo": ["claro", "viento", "tormenta", "niebla", "polvo"], "fondo": ["claro", "polvo", "niebla"]}
## suceso -> [título, instrucción, modelo, segundos, radio]
const SUCESOS := {
	"campana": ["La campana perdida", "Quédate junto a la campana para tocarla", "campana", 45.0, 2.6],
	"fogata": ["Campamento cercado", "Que no apaguen la fogata", "fogata", 30.0, 6.0],
	"estrellas": ["Lluvia de estrellas", "Recoge las que caen", "", 28.0, 1.5],
	"caza": ["La marcada", "Véncela antes de que escape", "", 45.0, 0.0],
	"altar": ["Altar olvidado", "Ofrece un poco de vida por una bendición", "altar", 40.0, 2.4],
	"buhonero": ["Buhonera de medianoche", "60 de cera por una pieza de equipo", "tienda", 45.0, 2.6],
	"almas": ["Luces perdidas", "Junta las ocho luces", "", 40.0, 1.3],
	"totems": ["Tótems de la ronda", "Rompe los tres tótems", "totem_r", 50.0, 1.8],
	"cerco": ["¡Cerco!", "Ábrete paso", "", 25.0, 0.0],
	"maldito": ["Cofre maldito", "", "cofre_oro", 40.0, 2.4],
	"asalto": ["Campamento", "Asáltalo por sorpresa y llévate el botín", "", 110.0, 0.0],
	"encargo": ["Encargo", "Acércate si quieres ayudar", "", 60.0, 2.2],
	"ladrona": ["Ladrona de cera", "Que no se escape con lo tuyo", "", 34.0, 0.0],
	"meteoros": ["Lluvia de meteoros", "Esquiva y pica lo que cae", "", 24.0, 0.0],
	"portal": ["Grieta", "Ciérrala desde dentro", "portal", 45.0, 3.2]}

const Consumo := preload("res://scripts/consumo.gd")
var g
var luna := "creciente"
var roja := 0.0            # segundos que quedan de luna roja
var roja_c := 1e9          # cuándo sale
var tiempo := "claro"
var cam_t := 60.0
var nube: GPUParticles3D
var ray := 5.0
var racha := Vector2.ZERO
var s := {}                # suceso en marcha
var prox := 75.0
var ult := ""
var bend := {}             # bendición: {k, v, t, n}
var hechos := 0
var _b := 0.0
var _hora := 0

func _init(juego) -> void:
	g = juego
	luna = ["creciente", "creciente", "llena", "nueva", "azul", "dorada"].pick_random()
	if g.modo in ["noche", "sinfin"] and (randf() < 0.6 or g.osc >= 6): roja_c = randf_range(560.0, 1320.0)
	if g.osc >= 6 and g.modo in ["noche", "sinfin"]: luna = "nueva"          # Pesadilla: noche cerrada
	if g.modo == "jefes": prox = 1e9

func suma(bo: Dictionary) -> void:
	var l := [LUNAS[luna][2]]
	if roja > 0.0: l.append({"xp": 0.6})
	match tiempo:
		"niebla": l.append({"xp": 0.15})
		"viento": l.append({"vel": 0.08})
		"polvo": l.append({"crit": 0.08})
		"brasas": l.append({"quema": 1.0})
	if not bend.is_empty(): l.append({bend["k"]: bend["v"]})
	for q: Dictionary in l:
		for k: String in q: bo[k] = float(bo.get(k, 0.0)) + float(q[k])

## La noche va de las ocho de la tarde a las seis de la mañana
func hora() -> String:
	var x: float = (g.t / g.dur if g.dur < 1e8 else fmod(g.t / Data.DURACION, 1.0)) * 600.0 + 1200.0
	if g.av != null: x = g.av.hora()
	if g.modo == "viaje": x = 1200.0 + 600.0 * (float(g.etapa) + minf(1.0, g.t / g.dur)) / maxf(1.0, g.rutas.size())
	var m := int(x) % 1440
	return "%02d:%02d" % [m / 60, m % 60]

func vel_en() -> float: return (1.22 if roja > 0.0 else 1.0) * (1.07 if luna == "llena" else 1.0) * (0.84 if tiempo == "nevada" else 1.0)
func ritmo() -> float: return 0.55 if roja > 0.0 else 1.0
func veteranas() -> float: return (3.0 if roja > 0.0 else 1.0) * (2.0 if luna == "nueva" else 1.0)
func oscura() -> float: return 0.72 if luna == "nueva" else 1.12 if luna == "llena" else 1.0
func cerrada() -> float: return 1.0 if tiempo == "niebla" else 0.0

func tick(d: float) -> void:
	_tiempo(d)
	_roja(d)
	if not bend.is_empty():
		bend["t"] -= d
		if bend["t"] <= 0.0: bend = {}; g._bonos()
	if s.is_empty():
		prox -= d * (0.0 if g.jefe != null and g.jefe.hp > 0.0 else 1.0)
		if prox <= 0.0:
			var l := SUCESOS.keys().filter(func(k): return k != ult and (k != "buhonero" or int(g.datos["cera"]) >= 60) and (k != "maldito" or g.t > 200.0 and g.ret.mald.size() < 3) and (k != "asalto" or g.t > 60.0 and g.modo != "calma" and g.zona in g.Bandas.CON_CAMPO and not g.ban.activa() and g.av == null) and (k != "ladrona" or int(g.datos["cera"]) >= 20) and (k != "meteoros" or g.world.mapa == null))
			empieza(l.pick_random())
	else: _suceso(d)

# ---------- Tiempo ----------
func _tiempo(d: float) -> void:
	cam_t -= d
	if cam_t <= 0.0:
		cam_t = randf_range(70.0, 120.0)
		pon_tiempo(TOCA.get(g.zona, ["claro", "niebla"]).filter(func(x): return x != tiempo and (g.osc < 6 or x != "claro")).pick_random())
	if nube != null: nube.position = Vector3(g.pos.x, 6.0, g.pos.y)
	_b -= d
	if tiempo in ["lluvia", "tormenta"] and _b <= 0.0:
		_b = 0.8
		for e in g.en: if e.p.distance_squared_to(g.pos) < 300.0: e.moj = 1.6
	if tiempo == "viento": g.pos += racha * d
	if tiempo == "tormenta":
		ray -= d
		if ray <= 0.0:
			ray = randf_range(1.6, 3.4)
			var o = g.cerca(g.pos, 11.0)
			if not o.is_empty() and randf() < 0.65: _cae(o.pick_random().p)
			else: _cae(g.pos + Vector2.from_angle(randf() * TAU) * randf_range(1.0, 6.0))

func _cae(p: Vector2) -> void:
	g.fx(3, p, 2.0, 0.8, Color("fff27a"))
	g.get_tree().create_timer(0.8, false).timeout.connect(func():
		if not is_instance_valid(g) or g.acabado: return
		g.sfx.play("trueno", 0.4); g.sfx.play("estallido", 0.1); g.sac = maxf(g.sac, 0.2)
		g.fx(0, p, 2.6, 0.35, Color("fff8c0"))
		var n: MeshInstance3D = g.fx(1, p, 1.2, 0.16, Color("ffffff"), 0.0, 1.0)
		n.scale.y = 1.0
		if p.distance_to(g.pos) < 1.8: g.causa = "terreno"; g.dano(9.0 * (1.0 + g.tt() / 900.0))
		for e in g.cerca(p, 2.4): g._rayo(e, (30.0 + 3.0 * g.niv) * g.m_dmg()))

func pon_tiempo(x: String) -> void:
	tiempo = x
	g.sfx.clima(x)
	if nube != null: nube.emitting = false; nube.queue_free(); nube = null
	racha = Vector2.from_angle(randf() * TAU) * 0.7
	g._bonos()
	var q: Array = TIEMPOS[x]
	if x != "claro": g.suceso.emit(q[0], q[1])
	if int(q[3]) == 0 or float(Data.aj["particulas"]) <= 0.0: return
	nube = GPUParticles3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(17, 5, 15)
	pm.gravity = Vector3.ZERO
	var v: Vector3 = q[4]
	if x == "viento": v = Vector3(racha.x, -0.06, racha.y).normalized() * 9.0
	pm.direction = v.normalized(); pm.spread = 5.0
	pm.initial_velocity_min = v.length() * 0.8; pm.initial_velocity_max = v.length() * 1.2
	var bm := BoxMesh.new(); bm.size = q[5]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(q[2]); m.emission_enabled = true; m.emission = Color(q[2]); m.emission_energy_multiplier = 1.6 if x in ["brasas", "polvo"] else 0.4
	bm.material = m
	nube.process_material = pm; nube.draw_pass_1 = bm
	nube.amount = maxi(1, int(q[3] * float(Data.aj["particulas"])))
	nube.lifetime = clampf(11.0 / maxf(1.0, absf(v.y)), 0.8, 4.5)
	nube.local_coords = false
	nube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nube.visibility_aabb = AABB(Vector3(-40, -20, -40), Vector3(80, 40, 80))
	g.add_child(nube)

# ---------- Luna roja ----------
func _roja(d: float) -> void:
	if roja > 0.0:
		roja -= d
		if roja <= 0.0:
			g._bonos(); g.cuenta("roja"); g._extra("cofre", g.world.push_out(g.pos + Vector2(2.0, 0), 1.0))
			g.suceso.emit("La luna se aclara", "Has aguantado. Hay un cofre a tu lado")
	elif g.t >= roja_c and (g.jefe == null or g.jefe.hp <= 0.0):
		roja_c = g.t + 600.0 if g.modo == "sinfin" else 1e9
		sale_roja()

func sale_roja() -> void:
	roja = 60.0
	g._bonos(); g.aviso.emit("Luna roja"); g.sfx.play("jefe"); g.sac = 0.5
	g.suceso.emit("Luna roja", "Un minuto de furia: salen el doble y dan más experiencia")

# ---------- Sucesos ----------
func _obj(m: String, p: Vector2, r := 0.0, col := Color(1.0, 0.85, 0.45, 0.5)) -> Node3D:
	var n := Node3D.new()
	n.position = Vector3(p.x, g.world.ras(p), p.y)
	if m != "": n.add_child(g._mi(Art.archivo("d_" + m) if m != "ascua" else Art.prop("ascua"), Art.mat(Art.SH_BODY)))
	if r > 0.0:
		var a: MeshInstance3D = g._disco(2, col, r)
		a.position.y = 0.08
		n.add_child(a)
	g.add_child(n)
	s["nod"].append(n)
	return n

func empieza(k: String) -> void:
	ult = k
	var q: Array = SUCESOS[k]
	var p: Vector2 = g.world.push_out(g.pos + Vector2.from_angle(randf() * TAU) * randf_range(9.0, 12.0), 1.6)
	s = {"k": k, "p": p, "t": q[3], "q": 0.0, "nod": [], "l": [], "vida": 100.0}
	var x: float = 1.0 + g.tt() / 200.0
	if k == "asalto" and not _campo(): s = {}; prox = 4.0; return
	match k:
		"campana", "altar", "buhonero": _obj(q[2], p, q[4])
		"maldito": _obj(q[2], p, q[4], Color(0.75, 0.3, 1.0, 0.6)); s["mal"] = g.ret.ofrece()
		"fogata":
			_obj("fogata", p, 1.6, Color(1.0, 0.5, 0.2, 0.6))
			var l := OmniLight3D.new(); l.light_color = Color("ff9a4a"); l.light_energy = 2.5; l.omni_range = 9.0; l.position.y = 1.4; s["nod"][0].add_child(l)
			for i in 3: _obj(["barril", "caja_g", "tienda"][i], p + Vector2.from_angle(TAU * i / 3.0 + 0.6) * 2.6)
		"portal": _obj("portal", p, q[4], Color(0.75, 0.5, 1.0, 0.5)); g.viv.prepara()
		"encargo": g.viv.encargo(s, 0)
		"ladrona":
			var id: String = g.z["esp"]["rapido"][0]
			var e = g.crear(id, p, x); e.b = e.b.duplicate(); e.b.erase("salto"); e.b.erase("tiro"); e.b["ladrona"] = true
			if e.esc < 1.3: e.hp *= 9.0
			e.esc = 1.4; e.mhp = e.hp; e.vel = g.m_vel() * 1.05; e.mar = 60.0; e.xp = 10; e.dmg = 1.0
			s["e"] = e
		"almas":
			for i in 8:
				var a: Vector2 = p + Vector2.from_angle(TAU * i / 8.0) * randf_range(3.0, 7.5)
				s["l"].append({"p": a, "n": _obj("ascua", a, 1.1, Color(0.6, 0.85, 1.0, 0.7))})
		"totems":
			for i in 3:
				var a: Vector2 = g.world.push_out(p + Vector2.from_angle(TAU * i / 3.0) * 5.0, 1.2)
				s["l"].append({"p": a, "v": 3.0, "n": _obj("totem_r" if i % 2 == 0 else "totem_v", a, 1.8, Color(1.0, 0.4, 0.3, 0.5))})
		"caza":
			var e = g.crear(g.z["esp"]["rapido"][0], p, x)
			e.b = e.b.duplicate(); e.b["huye"] = true
			e.esc = 1.7; e.r *= 1.5; e.hp *= 16.0; e.mhp = e.hp; e.vel = g.m_vel() * 0.78; e.mar = 60.0; e.xp *= 10
			s["e"] = e
		"cerco":
			var id: String = g.z["esp"]["andar"][0]
			for i in 26: g.crear(id, g.pos + Vector2.from_angle(TAU * i / 26.0) * 9.5, x * 0.8)
	g.sfx.play("campana", 0.1)
	g.suceso.emit(q[0], "Tres mejoras y equipo, pero " + g.ret.MAL[s["mal"]][1] if k == "maldito" else q[1])

## 1.72: fuego, tiendas, estandarte, cosas que se rompen y la banda dormida
func _campo() -> bool:
	var p: Vector2 = g.ban.sitio()
	if p == Vector2.INF: return false
	s["p"] = p
	_obj("fogata", p)
	var l := OmniLight3D.new(); l.light_color = Color("ff9a4a"); l.light_energy = 2.8; l.omni_range = 10.0; l.position.y = 1.4; s["nod"][0].add_child(l)
	var a0 := randf() * TAU
	for i in 3:
		var a := a0 + TAU * i / 3.0
		_obj("tipi" + ("2" if g.zona in ["cumbre", "cielo", "costa", "fondo"] else "3" if g.zona in ["quemada", "galerias"] else "1"), p + Vector2.from_angle(a) * 5.4).rotation.y = -a - PI / 2.0
		if i < 2: _obj("estandarte", p + Vector2.from_angle(a + 1.0) * 5.8)
		for k in 2: s["l"].append(g.obs.pon(["barril", "cajon", "saco", "vasija"].pick_random(), g.world.push_out(p + Vector2.from_angle(a + 0.55 + 0.2 * k) * (6.4 + 0.5 * k), 0.4)))
	_obj("cofre_oro", p + Vector2.from_angle(a0 + PI / 3.0) * 1.7)
	s["b"] = g.ban.crea(p, true)
	return true

func _cierra(bien: bool) -> void:
	var k: String = s["k"]
	if k == "asalto" and not bien: g.ban.levanta(s["b"])
	if k == "encargo": g.viv.suelta(s)
	var viejo := s
	for n in s["nod"]: if is_instance_valid(n): n.queue_free()
	var p: Vector2 = s["p"]
	var mal: String = s.get("mal", "")
	s = {}
	prox = randf_range(70.0, 105.0) * (0.8 if g.modo == "viaje" else 1.0)
	if not bien and k == "portal" and g.viv.empieza_inv(): return
	if not bien and k == "encargo" and viejo["f"] == 0: return           # pasar de largo no cuesta nada
	if not bien and k == "ladrona" and int(viejo.get("cera", 0)) > 0: g.suceso.emit("Se ha escapado", "Se lleva %d de cera" % viejo["cera"]); return
	if not bien:
		g.suceso.emit("Se perdió la ocasión", SUCESOS[k][0])
		return
	hechos += 1
	g.cuenta("sucesos"); g.sfx.play("nivel"); g.fx(0, g.pos, 3.0, 0.6, Color("ffe0a0"))
	var pr := ""
	match k:
		"campana":
			g.sfx.play("campana"); g.sac = 0.4; g.fx(0, p, 11.0, 0.9, Color("fff2c0"))
			for e in g.cerca(p, 11.0): g._aturde(e, 3.0); g.herir(e, (30.0 + 5.0 * g.niv) * g.m_dmg(), (e.p - p).normalized() * 6.0, "impacto")
			_xp(0.5); pr = "Todo se aturde y ganas experiencia"
		"fogata": g._extra("cofre", p); g.curar(g.mhp * 0.4); pr = "Un cofre y te curas"
		"estrellas", "almas": _xp(1.0); g.datos["chispas"] = int(g.datos["chispas"]) + 1; pr = "Un nivel y una chispa"
		"caza": g._extra("cofre", p); pr = "Ha soltado un cofre"
		"altar":
			var b: Array = [["dmg_arma", 0.3, "Filo: +30 % de daño con el arma"], ["vel", 0.18, "Prisa: +18 % de velocidad"], ["red", 0.18, "Piel de piedra: -18 % de daño"], ["sangre", 0.8, "Sed: te curas con cada baja"], ["crit", 0.18, "Ojo: +18 % de críticos"], ["ulti", 0.6, "Fervor: la definitiva carga antes"]].pick_random()
			bend = {"k": b[0], "v": b[1], "t": 60.0, "n": b[2]}
			g._bonos(); pr = b[2]
		"buhonero": pr = "Trato hecho"
		"maldito":
			g.pend += 3; g.soltar_equipo(p + Vector2(1.2, 0.6), true); g.soltar_equipo(p + Vector2(-1.2, 0.6), true)
			g.ret.maldice(mal); pr = "Maldición de esta noche: " + g.ret.MAL[mal][0]
		"totems": _xp(0.6); g.ful = 1.0; pr = "Experiencia y la definitiva cargada"
		"cerco": _xp(0.5); pr = "Experiencia"
		"asalto":
			g._extra("cofre", p); g.soltar_equipo(p + Vector2(1.4, 0.4), true); _xp(0.7)
			var ms: String = Consumo.ZONA.get(g.zona, "gema"); var nn: int = 4 + 2 * int(g.osc / 3)
			Consumo.mat(g.datos)[ms] = int(Consumo.mat(g.datos).get(ms, 0)) + nn; g.con_b.cogido[ms] = int(g.con_b.cogido.get(ms, 0)) + nn
			pr = "Un cofre, equipo y %d de %s" % [nn, Consumo.MAT[ms][0].to_lower()]
		"encargo":
			pr = g.viv.premia(viejo)
			if viejo["n"] < 2:                       # la cadena: sigue pidiendo donde acabó
				g.suceso.emit("Encargo %d de 3: hecho" % (viejo["n"] + 1), pr + ". Quédate cerca si quieres seguir")
				ult = k; s = {"k": k, "t": 60.0, "q": 0.0, "nod": [], "l": [], "vida": 100.0, "ult": viejo["ult"]}
				var hh: Vector2 = Vector2(viejo["h"].position.x, viejo["h"].position.z) if viejo["q_"] != "recado" and viejo["q_"] != "caza" else viejo["o"]
				g.viv.encargo(s, viejo["n"] + 1, viejo["i"], g.world.push_out(hh, 0.5))
				return
			pr = "Cadena completa: " + pr
		"ladrona":
			var ce: int = int(viejo.get("cera", 0)); g.datos["cera"] = int(g.datos["cera"]) + ce + 25
			g._extra("frasco", p); pr = "Recuperas %d de cera y le quitas 25 más" % ce if ce > 0 else "25 de cera que no eran suyos"
		"meteoros": _xp(0.5); pr = "Quedan %d piedras del cielo para picar" % int(viejo.get("pi", 0))
		"portal": g.soltar_equipo(p, true); g.sac = 0.5; pr = "Ha dejado una pieza de equipo"
	g.suceso.emit(SUCESOS[k][0] + ": hecho", pr)

func _xp(k: float) -> void: g.orbes.append([g.pos + Vector2(0.6, 0), int(g.xp_sig() * k) + 1, 1.0])

func _suceso(d: float) -> void:
	s["t"] -= d
	var k: String = s["k"]
	var r: float = SUCESOS[k][4]
	var p: Vector2 = s["p"]
	var cerca: bool = p.distance_to(g.pos) < r
	match k:
		"campana", "altar", "buhonero", "maldito":
			s["q"] = clampf(s["q"] + (d / 2.2 if cerca else -d * 0.4), 0.0, 1.0)
			if s["q"] >= 1.0:
				if k == "altar": g.helada(minf(g.mhp * 0.15, g.hp - 1.0))
				if k == "buhonero": g.datos["cera"] = int(g.datos["cera"]) - 60; g.soltar_equipo(p + Vector2(0, 2.0), true)
				_cierra(true); return
		"fogata":
			var n := 0
			n = g.cerca(p, 1.5).size()
			s["vida"] -= d * minf(5.0, n) * 2.6
			s["c"] = float(s.get("c", 0.0)) - d
			if s["c"] <= 0.0:
				s["c"] = 1.3
				g.fx(0, p, 2.2, 0.3, Color("ff9a50"))
				for o in g.cerca(p, 2.0): g.herir(o, (8.0 + 1.5 * g.niv) * g.m_dmg(), (o.p - p).normalized() * 4.0, "fuego")
				var e = g.crear(g.z["esp"]["andar"].pick_random(), p + Vector2.from_angle(randf() * TAU) * 12.0, 0.7 + g.tt() / 260.0)
				e.b = e.b.duplicate(); e.b["meta"] = p
			s["q"] = s["vida"] / 100.0
			if s["vida"] <= 0.0: _cierra(false); return
			if s["t"] <= 0.0: _cierra(true); return
		"estrellas":
			s["c"] = float(s.get("c", 0.0)) - d
			if s["c"] <= 0.0 and s["t"] > 3.0:
				s["c"] = 1.3
				var a: Vector2 = g.pos + Vector2.from_angle(randf() * TAU) * randf_range(3.0, 7.0)
				var n := _obj("ascua", a, 1.0, Color(1.0, 0.95, 0.6, 0.7)); n.get_child(0).position.y = 9.0; n.get_child(0).scale = Vector3.ONE * 2.2
				s["l"].append({"p": a, "n": n, "t": 6.0})
			for q: Dictionary in s["l"]:
				var c: Node3D = q["n"].get_child(0)
				q["t"] -= d; c.position.y = maxf(0.4, c.position.y - d * 12.0); c.rotation.y += d * 4.0
				if c.position.y < 1.5 and q["p"].distance_to(g.pos) < r: q["t"] = -9.0; s["q"] += 0.1; g.sfx.play("ascua")
				if q["t"] <= 0.0: q["n"].visible = false
			s["l"] = s["l"].filter(func(q): return q["t"] > 0.0)
			if s["q"] >= 0.99: _cierra(true); return
		"almas":
			for q: Dictionary in s["l"]:
				q["n"].get_child(0).position.y = 0.7 + 0.25 * sin(s["t"] * 3.0 + q["p"].x)
				if q["p"].distance_to(g.pos) < r: q["n"].visible = false; q["fin"] = true; s["q"] += 0.125; g.sfx.play("ascua")
			s["l"] = s["l"].filter(func(q): return not q.has("fin"))
			if s["l"].is_empty(): _cierra(true); return
		"totems":
			for q: Dictionary in s["l"]:
				if q["p"].distance_to(g.pos) < r + 0.4:
					q["v"] -= d * 2.0
					q["n"].rotation.z = sin(s["t"] * 40.0) * 0.06
					if q["v"] <= 0.0: q["n"].visible = false; q["fin"] = true; s["q"] += 0.334; g.sfx.play("estallido", 0.1); g.fx(0, q["p"], 2.0, 0.4, Color("ff9a5a"))
			s["l"] = s["l"].filter(func(q): return not q.has("fin"))
			s["c"] = float(s.get("c", 2.0)) - d
			if s["c"] <= 0.0 and not s["l"].is_empty():
				s["c"] = 2.6
				for q: Dictionary in s["l"]: g.pel.caer(q["p"], 2.4, 1.1, 12.0 * (1.0 + g.tt() / 900.0))
			if s["l"].is_empty(): _cierra(true); return
		"caza":
			var e = s["e"]
			s["p"] = e.p; s["q"] = 1.0 - e.hp / e.mhp
			if e.hp <= 0.0: _cierra(true); return
			if s["t"] <= 0.0: e.hp = 0.0; e.fuera = true; g.fx(0, e.p, 1.5, 0.4, Color("8a95a8"))
		"cerco":
			s["p"] = g.pos; s["q"] = 1.0 - s["t"] / 25.0
			if s["t"] <= 0.0: _cierra(true); return
		"encargo":
			var fin: int = g.viv.paso_encargo(s, d)
			if fin != 0: _cierra(fin > 0); return
		"ladrona":
			var e = s["e"]
			s["p"] = e.p; s["q"] = 1.0 - e.hp / e.mhp
			if e.hp <= 0.0: _cierra(true); return
			if not e.b.has("huye") and e.p.distance_to(g.pos) < e.r + 1.1:
				s["cera"] = mini(40 + 2 * g.niv, int(int(g.datos["cera"]) * 0.25)); g.datos["cera"] = int(g.datos["cera"]) - s["cera"]
				e.b["huye"] = true; e.vel = g.m_vel() * 0.82; s["t"] = 26.0; g.sfx.play("ascua")
				g.suceso.emit("¡Te ha robado %d de cera!" % s["cera"], "Alcánzala antes de que se pierda en lo oscuro")
			if s["t"] <= 0.0: e.hp = 0.0; e.fuera = true; g.fx(0, e.p, 1.5, 0.4, Color("8a95a8"))
		"meteoros":
			s["p"] = g.pos; s["q"] = 1.0 - s["t"] / 24.0
			s["c"] = float(s.get("c", 0.6)) - d
			if s["c"] <= 0.0 and s["t"] > 2.0:
				s["c"] = randf_range(0.45, 0.8)
				var a: Vector2 = g.pos + (g.mover * 2.5 if randf() < 0.45 else Vector2.from_angle(randf() * TAU) * randf_range(2.0, 9.0))
				g.pel.caer(a, 2.1, 1.25, 11.0 * (1.0 + g.tt() / 900.0), true)
				s["l"].append([a, 1.3])
			for m: Array in s["l"]:
				m[1] -= d
				if m[1] <= 0.0 and randf() < 0.3 and int(s.get("pi", 0)) < 7 and g.world.push_out(m[0], 0.8).distance_to(m[0]) < 0.01 and g.world.y(m[0]) > -0.1:
					s["pi"] = int(s.get("pi", 0)) + 1; g.con_b.pon("hierro" if randf() < 0.6 else "gema", m[0], 3.0)
			s["l"] = s["l"].filter(func(m): return m[1] > 0.0)
			if s["t"] <= 0.0: _cierra(true); return
		"asalto":
			var b: Dictionary = s["b"]
			s["n0"] = maxi(int(s.get("n0", 1)), b["m"].size()); s["q"] = 1.0 - float(b["m"].size()) / s["n0"]
			if b.has("fin"): _cierra(true); return
			if b["est"] == 1: s["t"] = maxf(s["t"], 5.0)                 # una vez empezado, se termina
			if b["est"] == 0 and p.distance_to(g.pos) > 48.0: _cierra(false); return
		"portal":
			s["nod"][0].get_child(0).rotation.y += d
			s["c"] = float(s.get("c", 1.0)) - d
			if s["c"] <= 0.0:
				s["c"] = 1.5
				g.crear(g.z["esp"]["rapido"].pick_random(), p, 0.8 + g.tt() / 240.0)
			s["q"] = clampf(s["q"] + (d / 7.0 if cerca else 0.0), 0.0, 1.0)
			if s["q"] >= 1.0: _cierra(true); return
	if not s.is_empty() and s["t"] <= 0.0: _cierra(false)
