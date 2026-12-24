extends Node3D
## 2.0 Modo Aventura: las diez tierras unidas, sin reloj ni oleadas. Aldeas, encargos, campamentos, guaridas, ruinas y mina.
## El progreso (sitio, nivel, mejoras, mapa visto) va aparte del de las noches. (Sin class_name.)
const Casas := preload("res://scripts/casas.gd")
const Con5 := preload("res://scripts/consumo.gd")
const Noche5 := preload("res://scripts/noche.gd")
## tierra -> [nivel, nombre de su aldea, consejo]
const T := {
	"bosque": [1, "Candil", "Al sur se hunde el marjal y al este arden las dunas. Aquí, de momento, se duerme."],
	"marjal": [4, "Juncal", "No pises donde burbujea. Y si te ofrecen caldo de rana, di que ya has cenado."],
	"costa": [6, "Sal Quieta", "La marea devuelve lo que quiere, cuando quiere. Al sur empieza el Fondo."],
	"cumbre": [8, "Piedrafría", "Camina cerca del fuego. Las campanas suenan solas cuando viene ventisca."],
	"dunas": [11, "Pozo Claro", "Por la noche el vidrio canta. De día, corta. Más al este no hay agua."],
	"selva": [14, "Nido Alto", "Las plantas de aquí miran. Tú míralas también."],
	"galerias": [17, "Eco", "La boca de la Mina Honda está cerca. Baja con cuerda y con miedo."],
	"fondo": [20, "Lámpara Azul", "Respira despacio. Lo de abajo oye el corazón."],
	"cielo": [23, "Veleta", "Si te caes, te da tiempo a pensar. Agárrate al viento."],
	"quemada": [27, "Rescoldo", "Tráenos agua. Es broma: se evapora por el camino."]}
const CAMINOS := [["bosque", "marjal"], ["bosque", "dunas"], ["bosque", "cumbre"], ["bosque", "costa"], ["dunas", "quemada"], ["dunas", "galerias"], ["dunas", "selva"], ["cumbre", "cielo"], ["costa", "fondo"], ["marjal", "selva"], ["cumbre", "galerias"]]
const GENTE := [["Olmo", "lenador"], ["Brisa", "cazadora"], ["Tomasa", "boticaria"], ["Lía", "farolero"], ["Marcial", "guardian"], ["Pía", "raizal"], ["Curro", "lancera"], ["Inés", "vigia"]]
const DICE := ["Los campamentos duermen de noche y de día. El primer golpe, si no te ven, vale doble.", "Descansa en el farol: guarda y te cura.", "Cada tierra tiene su señor, en un círculo de piedras. No lo despiertes con hambre.", "Dicen que quien venza a los diez señores verá salir el sol de verdad.", "Las que no te han visto no te persiguen. Rodéalas y ahorra tisana.", "En el tablón siempre hay trabajo. Vuelve a cobrar a cualquier aldea."]
const DIA := 780.0          # segundos por día: ocho minutos de luz y cinco de noche
const HOJA_COL := Color(0.03, 0.05, 0.09, 0.82)
var g
var main
var hud
var d: Dictionary            # datos["av"]
var sit := []                # {k, z, p, r, n (nodo), i}
var manual := true
var toque := 0.0             # un toque se guarda un momento: no se pierde si el brazo aún vuelve
var pide := false:           # botón de golpe apretado
	set(v):
		if v and not pide: toque = 0.6
		pide = v
var cola := []               # especies por cargar
var ptos := []
var _cual := {}
var ui: CanvasLayer
var boton: Button
var hoja: Control
var _lista: VBoxContainer
var _z2 := {}                # colores a los que va la luz
var _ap := 2.0
var _gu := 20.0
var _vis := 0.0
var _img: ImageTexture
var _sol := []
var _mira_t := 0.0
var _cerca_al := Vector2(1e5, 1e5)
var _fr := 0
var _mat_c: ShaderMaterial
var _camp := {}              # campamento abierto: {i, b}
var _bajas0 := 0
var _t0 := 0.0

# ---------- Datos y sitios (sin partida) ----------
static func de(dd: Dictionary) -> Dictionary:
	if not dd.get("av") is Dictionary: dd["av"] = {}
	var a: Dictionary = dd["av"]
	for q: Array in [["seed", randi() % 90000 + 100], ["pos", [0.0, 7.0]], ["hora", 480.0], ["dia", 1], ["niv", 1], ["xp", 0], ["niveles", {"farol": 1}], ["hp", 1.0], ["visto", {}], ["camp", {}], ["senor", {}], ["enc", []], ["ald", {"bosque": 1}], ["ult", "bosque"], ["hechos", 0], ["pend", 0], ["cam_vis", {}]]:
		if not a.has(q[0]): a[q[0]] = q[1]
	return a

static func sitios(sem: int) -> Array:
	var l := []
	for z: String in T:
		var r := RandomNumberGenerator.new(); r.seed = hash("%s%d" % [z, sem])
		var c: Vector2 = World.centro_av(z) + Vector2.from_angle(r.randf() * TAU) * (0.0 if z == "bosque" else r.randf_range(0.0, 14.0))
		l.append({"k": "aldea", "z": z, "p": c, "r": 19.0, "i": z})
		var a0 := r.randf() * TAU; var q := [["senor", 13.0], ["campo", 9.0], ["ruina", 6.0], ["campo", 9.0]]
		if z == "galerias": q.append(["mina", 6.0])
		for i in q.size():
			var p: Vector2 = c + Vector2.from_angle(a0 + TAU * i / q.size() + r.randf_range(-0.2, 0.2)) * r.randf_range(50.0, 68.0)
			var b := World.borde_av().grow(-16.0); p = p.clamp(b.position, b.end)
			l.append({"k": q[i][0], "z": z, "p": p, "r": q[i][1], "i": "%s%d" % [z, i]})
	return l
## Lo que el mundo necesita saber antes de hacerse
static func mundo(w, a: Dictionary) -> void:
	w.av = true; w.seed_ = int(a["seed"])
	var ce := {}
	for q: Dictionary in sitios(w.seed_):
		w.llanos.append([q["p"], q["r"]])
		if q["k"] == "aldea": ce[q["z"]] = q["p"]
	for i in CAMINOS.size(): w.sendas.append([ce[CAMINOS[i][0]], ce[CAMINOS[i][1]], 9.0 + (i * 5) % 7])

# ---------- Arranque ----------
func _ready() -> void:
	main = g.get_parent(); hud = main.hud; d = de(g.datos)
	sit = sitios(int(d["seed"]))
	_mat_c = Art.mat(Art.SH_PROP); g.world.mats.append(_mat_c)          # se clarean si te tapan
	manual = not Data.aj["av_auto"]
	g.pos = Vector2(d["pos"][0], d["pos"][1]); g.niv = int(d["niv"]); g.xp = int(d["xp"]); g.pend = int(d["pend"])
	g.niveles.clear()
	for k: String in d["niveles"]: if Data.MEJORAS.has(k): g.niveles[k] = int(d["niveles"][k])
	g._bonos(); g.hp = g.mhp * clampf(float(d["hp"]), 0.1, 1.0)
	_entra(g.zona, true)
	g.ret.cuando = 1e9; g.ret.prox_e = -1.0
	_bajas0 = 0
	ui = CanvasLayer.new(); ui.layer = 5; add_child(ui)
	boton = hud._bot("", func(): if not _cual.is_empty(): _cual["fn"].call(), 330, 26)
	boton.focus_mode = Control.FOCUS_NONE
	boton.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); boton.offset_left = -330; boton.offset_right = 0; boton.offset_top = -150; boton.offset_bottom = -88
	boton.visible = false; boton.theme = hud.raiz.theme; ui.add_child(boton)
	for i in 3: _obras()

func nivel_z(z: String) -> int: return int(T[z][0])
## Minutos de noche equivalentes: lo que manda en vida y daño
func dureza() -> float: return 60.0 * (nivel_z(g.zona) * 0.36 + 0.4) * (1.2 if es_noche() else 1.0)
func hora() -> float: return fmod(float(d["hora"]), 1440.0)
func es_noche() -> bool: return hora() < 360.0 or hora() > 1230.0
## 0 de día, 1 en plena noche
func negrura() -> float:
	var h := hora()
	return 1.0 - smoothstep(300.0, 420.0, h) if h < 720.0 else smoothstep(1140.0, 1290.0, h)
func reloj() -> String: return "%d:%02d" % [int(hora()) / 60, int(hora()) % 60]

func guarda() -> void:
	d["pos"] = [snappedf(g.pos.x, 0.01), snappedf(g.pos.y, 0.01)]; d["niv"] = g.niv; d["xp"] = g.xp; d["pend"] = g.pend + (1 if g.eligiendo else 0)
	d["niveles"] = g.niveles.duplicate(); d["hp"] = clampf(g.hp / g.mhp, 0.1, 1.0)
	var mi: float = (g.t - _t0) / 60.0
	if mi > 1.0:                      # lo andado también cuenta para la maestría y las mascotas
		g.Talentos.gana(g.datos, g.cl, mi * 0.8, g.bajas - _bajas0, false, 0); Logros.suma(g.datos, "minutos", int(mi))
		if g.masc != null and g.masc.id != "": var ma: Dictionary = g.Mascotas.de(g.datos)["mias"]; ma[g.masc.id] = int(ma.get(g.masc.id, 0)) + int(mi * 4.0)
		_t0 = g.t; _bajas0 = g.bajas
	Data.save_store(g.datos)

# ---------- Cada fotograma ----------
func tick(dt: float) -> void:
	_fr += 1
	var antes := hora()
	d["hora"] = float(d["hora"]) + dt * 1440.0 / DIA * (1.5 if es_noche() else 0.85)
	if float(d["hora"]) >= 1440.0: d["hora"] = float(d["hora"]) - 1440.0; d["dia"] = int(d["dia"]) + 1
	if antes < 1230.0 and hora() >= 1230.0: g.suceso.emit("Cae la noche", "Salen más y más fuertes. En las aldeas hay luz")
	elif antes < 360.0 and hora() >= 360.0: g.suceso.emit("Amanece", "Día %d" % int(d["dia"]))
	if not cola.is_empty() and _fr % 4 == 0:
		var q: Array = cola.pop_front(); g.carga_especie(q[0], q[1])
		if q.size() > 2: g.fichas[q[0]]["ataques"] = q[2]
	var b := World.borde_av()
	if not b.has_point(g.pos):
		g.pos = g.pos.clamp(b.position, b.end)
		if g.numero != null and _mira_t <= 0.0: _mira_t = 4.0; g.suceso.emit("Bruma cerrada", "El mundo conocido acaba aquí")
	_mira_t -= dt
	var za: String = g.world.bioma(g.pos)
	if za != g.zona and (g.jefe == null or g.jefe.hp <= 0.0): _entra(za, false)
	for k: String in _z2: g.z[k] = Color(g.z[k]).lerp(_z2[k], minf(1.0, dt * 0.7))
	_vis -= dt
	if _vis <= 0.0: _vis = 0.5; _descubre(); _obras(); _cerca_al = _aldea(g.zona)["p"]
	if g.pos.distance_to(_cerca_al) < 21.0:      # en la aldea no pasa nada malo
		g.pel.reloj = maxf(g.pel.reloj, 6.0); g.pel.frio = 0.0
		if g.noc != null: g.noc.prox = maxf(g.noc.prox, 8.0)
	_enemigos(dt)
	_campos()
	_senor_tick()
	_gente(dt)
	_gu -= dt
	if _gu <= 0.0: _gu = 25.0; guarda()
	# lo que hay a mano
	_cual = {}; var mej := 99.0
	for q: Dictionary in ptos:
		var l: float = q["p"].distance_to(g.pos) - float(q["r"])
		if l < 0.0 and l < mej: mej = l; _cual = q
	boton.visible = not _cual.is_empty() and hoja == null and not g.eligiendo
	if boton.visible: boton.text = _cual["t"]

func _unhandled_input(ev: InputEvent) -> void:
	if hoja != null:
		if ev.is_action_pressed("ui_cancel"): _cierra(); get_viewport().set_input_as_handled()
		return
	if boton != null and boton.visible and (ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode in [KEY_B, KEY_ENTER] or ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_LEFT_STICK):
		_cual["fn"].call(); get_viewport().set_input_as_handled()

## Cambia de tierra: criaturas, peligros, cielo, sonido y luz
func _entra(z: String, ya: bool) -> void:
	g.zona = z; g.world.zona = z
	var viejo: Dictionary = g.z
	g.z = Zonas.Z[z].duplicate(); g.z["esp"] = Zonas.sorteo(z)
	_z2 = {}
	for k: String in ["cielo", "amb", "luz"]:
		_z2[k] = Color(Zonas.Z[z][k])
		g.z[k] = Color(viejo[k]) if not ya else _z2[k]
	cola = []
	for pap: String in g.z["esp"]: for id: String in g.z["esp"][pap]: if not g.fichas.has(id): cola.append([id, pap])
	var ba: Dictionary = g.Bandas.de(z)
	for id: String in ba: if not g.fichas.has(id): cola.append([id, ba[id]])
	if not ya:
		var tp: String = g.pel.tipo
		g.pel.queue_free(); g.pel = g.Peligros.new(); g.pel.g = g; g.add_child(g.pel)
		g.cie.queue_free(); g.cie = g.Cielo.new(g); g.add_child(g.cie)
		g.sfx.ambiente(z); g.sfx.pista(g.z["mus"])
		var n := nivel_z(z)
		g.aviso.emit(Zonas.Z[z]["n"])
		if g.niv + 3 < n: g.suceso.emit("Tierra peligrosa", "Nivel recomendado %d. Tú tienes %d" % [n, g.niv])
		_ap = 3.0
	d["ult_z"] = z

func _descubre() -> void:
	var c := Vector2i(floori(g.pos.x / 16.0), floori(g.pos.y / 16.0)); var nue := false
	for x in range(-2, 3): for y in range(-2, 3):
		var k := "%d,%d" % [c.x + x, c.y + y]
		if not d["visto"].has(k): d["visto"][k] = 1; nue = true
	if nue: _img = null
	for q: Dictionary in sit:
		if q["p"].distance_to(g.pos) < 34.0 and not d["cam_vis"].has(q["i"]):
			d["cam_vis"][q["i"]] = 1
			g.suceso.emit({"aldea": "Aldea de " + str(T[q["z"]][1]), "senor": "Círculo de piedras", "campo": "Campamento", "ruina": "Entrada a unas ruinas", "mina": "Boca de la Mina Honda"}[q["k"]], {"aldea": "Hay gente, tienda y trabajo", "senor": "Aquí duerme %s" % Zonas.Z[q["z"]]["jefes"][0], "campo": "Aún no te han visto", "ruina": "Siete salas y una llave", "mina": "Cincuenta pisos hacia abajo"}[q["k"]])
			g.xp += 10 * nivel_z(q["z"]) + 10

# ---------- Criaturas que viven en el mapa ----------
func _enemigos(dt: float) -> void:
	for e in g.en:
		if not e.b.has("av"): continue
		var l: float = e.p.distance_to(g.pos)
		if l > 46.0 and not e.b.has("menor"): e.hp = 0.0; e.fuera = true; continue
		if e.b["av"]:
			if e.hp < e.mhp - 0.5 or l < float(e.b["ve"]) * (0.5 if g.oculto > 0.0 else 1.25 if g.corre else 1.0): _alerta(e)
		else:
			e.b["pier"] = float(e.b["pier"]) + dt if l > 15.0 else 0.0
			if e.b["pier"] > 2.5: e.b["av"] = true; e.b["casa"] = e.p; e.est = 0; e.g = 0.0
	_ap -= dt
	if _ap > 0.0 or g.jefe != null and g.jefe.hp > 0.0: return
	_ap = 0.8
	var vivas := 0
	for e in g.en: if e.b.has("av"): vivas += 1
	if vivas < (26 if es_noche() else 18): _nace()

func _alerta(e) -> void:
	for o in g.en:
		if o.b.has("av") and o.b["av"] and (o == e or o.b["gr"] == e.b["gr"] and o.p.distance_to(e.p) < 9.0):
			o.b["av"] = false; o.b["pier"] = 0.0; o.cd = randf_range(0.4, 1.4)
			g.numero.emit(Vector3(o.p.x, o.y + 1.6 * o.esc, o.p.y), "!", Color("ffd76a"))

func _nace() -> void:
	var p: Vector2 = g.pos + Vector2.from_angle(randf() * TAU if g.mover.length() < 0.2 or randf() < 0.35 else g.mover.angle() + randf_range(-0.9, 0.9)) * randf_range(21.0, 32.0)
	if not World.borde_av().has_point(p) or g.world.y(p) < -0.1: return
	for q: Dictionary in sit: if q["p"].distance_to(p) < float(q["r"]) + (12.0 if q["k"] == "aldea" else 4.0): return
	if g.world.bioma(p) != g.zona: return
	var u := randf(); var es: Dictionary = g.z["esp"]
	var pap: String = "andar" if u < 0.42 else "rapido" if u < 0.6 else "tira" if u < 0.7 else "salta" if u < 0.82 else "duro" if u < 0.95 else "mole" if es.has("mole") else "duro"
	if not es.has(pap): pap = "andar"
	var id: String = es[pap].pick_random()
	if not g.fichas.has(id): return
	var n: int = {"andar": 2 + randi() % 3, "rapido": 2 + randi() % 2, "duro": 1, "mole": 1}.get(pap, 1 + randi() % 2)
	var gr := randi(); var mi := dureza() / 60.0
	for i in n:
		if int(g.cnts.get(id, 0)) >= g.topes[id] - 1: break
		viste(g.crear(id, g.world.push_out(p + Vector2.from_angle(i * 2.4) * 1.3 * minf(1.0, i), 0.6), 1.0 + mi * 0.2 + mi * mi * 0.022), gr)

func viste(e, gr: int) -> void:
	e.b = e.b.duplicate(); e.b["av"] = true; e.b["casa"] = e.p; e.b["gr"] = gr; e.b["pier"] = 0.0; e.b["paso"] = randf() * 4.0; e.b["ir"] = e.p
	e.b["ve"] = {"andar": 5.5, "rapido": 8.0, "tira": 8.0, "salta": 7.5, "duro": 5.0, "mole": 6.0}.get(e.b["papel"], 6.5) * (1.3 if es_noche() else 1.0)
	e.xp = maxi(1, roundi(e.xp * (1.6 + 0.5 * nivel_z(g.zona)) * clampf(1.0 - 0.13 * (g.niv - nivel_z(g.zona) - 3), 0.08, 1.0)))         # lo que te queda corto enseña poco; e.y = g.world.y(e.p)

## Mientras no te ven: pasean por su sitio
func calma(e, dt: float) -> Vector2:
	e.est = 0; e.g = 0.0
	e.b["paso"] = float(e.b["paso"]) - dt
	if e.b["paso"] <= 0.0:
		e.b["paso"] = randf_range(2.0, 6.0)
		var q: Vector2 = e.b["casa"] + Vector2.from_angle(randf() * TAU) * randf_range(0.5, 4.5)
		e.b["ir"] = q if randf() < 0.65 and g.world.y(q) > -0.1 else e.p
	var v: Vector2 = e.b["ir"] - e.p
	if v.length() < 0.3: return Vector2.ZERO
	e.dir = v.normalized()
	return e.dir * e.vel * 0.35

## Te enteras de cada baja: encargos
func cae(e) -> void:
	for q: Dictionary in d["enc"]:
		if q["k"] == "mata" and q["id"] == e.id and int(q["v"]) < int(q["n"]):
			q["v"] = int(q["v"]) + 1
			if int(q["v"]) == int(q["n"]): g.suceso.emit("Encargo listo", "Cóbralo en cualquier aldea")

## Caer no es el final: despiertas en la última aldea
func despierta() -> void:
	var q: Dictionary = _aldea(d["ult"])
	var pi: int = mini(g.xp, int(g.xp_sig() * 0.2)); g.xp -= pi
	for e in g.en: e.hp = 0.0; e.fuera = true
	g.jefe = null; g.menor = null; g.pos = q["p"] + Vector2(0, 3.0); g.hp = g.mhp * 0.6; g.inv = 3.0; g.espor.clear(); g.pel.caidas.clear()
	d["hora"] = 420.0 if es_noche() else float(d["hora"])
	if g.mal != null: g.mal.quita()
	g.sfx.pista(g.z["mus"]); hud._telon("Te trajeron a %s" % T[d["ult"]][1], "Pierdes un poco de experiencia. Todo lo demás sigue contigo.")
	_ap = 4.0; guarda()

# ---------- Lo construido ----------
func _aldea(z: String) -> Dictionary: return sit.filter(func(q): return q["k"] == "aldea" and q["z"] == z)[0]
func _obras() -> void:
	for q: Dictionary in sit:
		var l: float = q["p"].distance_to(g.pos)
		if l < 56.0 and not q.has("n"): _haz(q); return
		elif l > 80.0 and q.has("n"):
			q["n"].queue_free(); q.erase("n"); q.erase("gente")
			ptos = ptos.filter(func(x): return x["s"] != q["i"]); _sol = _sol.filter(func(x): return x[2] != q["i"])

func _pon(q: Dictionary, m: String, p: Vector2, s := 1.0, rad := 0.0, rot := 0.0) -> MeshInstance3D:
	var no: MeshInstance3D = g._mi(Art.archivo(m), Art.mat(Art.SH_BODY))
	no.position = Vector3(q["p"].x + p.x, 0, q["p"].y + p.y); no.scale = Vector3.ONE * s; no.rotation.y = rot; q["n"].add_child(no)
	if rad > 0.0: _sol.append([q["p"] + p, rad, q["i"]])
	return no
func _luz(q: Dictionary, p: Vector2, c: Color, e: float, r: float, y := 2.2) -> void:
	var l := OmniLight3D.new(); l.light_color = c; l.light_energy = e; l.omni_range = r; l.position = Vector3(q["p"].x + p.x, y, q["p"].y + p.y); q["n"].add_child(l)
func _pto(q: Dictionary, p: Vector2, r: float, t: String, fn: Callable) -> void: ptos.append({"p": q["p"] + p, "r": r, "t": t, "fn": fn, "s": q["i"]})

func _haz(q: Dictionary) -> void:
	q["n"] = Node3D.new(); add_child(q["n"])
	var r := RandomNumberGenerator.new(); r.seed = hash(q["i"])
	var z: String = q["z"]
	match q["k"]:
		"aldea":
			var a0 := r.randf() * TAU
			for i in 6:
				var a := a0 + TAU * i / 6.0; var p := Vector2.from_angle(a) * r.randf_range(13.0, 14.6); var v := r.randi() % 3
				var mi := MeshInstance3D.new(); mi.mesh = Casas.malla(z, v); mi.material_override = _mat_c
				mi.position = Vector3(q["p"].x + p.x, -0.1, q["p"].y + p.y)
				var giro := roundf((PI * 0.5 - a + PI) / (PI / 2.0)) * PI / 2.0          # la puerta, hacia la plaza
				mi.rotation.y = giro; q["n"].add_child(mi)
				var me: Vector2 = Casas.medida(v)
				for s: float in [-0.5, 0.5]: _sol.append([q["p"] + p + Vector2(me.x * s, 0).rotated(-giro), me.y + 0.15, q["i"]])
				_luz(q, p * 0.72, Color("ffc47a"), 0.9, 5.0)
			_pon(q, "x_o_furniture_street_lamp_0", Vector2.ZERO, 1.5, 0.5); _pon(q, "x_b_sea_lantern", Vector2(0, 0), 1.0).position.y = 2.6; _luz(q, Vector2.ZERO, Color("ffd890"), 3.6, 17.0, 3.2)
			_pto(q, Vector2.ZERO, 2.6, "Farol de %s: descansar y viajar" % T[z][1], _farol.bind(z))
			var pt := Vector2.from_angle(a0 + 0.52) * 6.2; var pb := Vector2.from_angle(a0 + 2.6) * 6.0
			_pon(q, "x_o_furniture_diningtable_wood_woodland_square", pt, 1.1, 0.8); _pon(q, "x_o_furniture_crate_2", pt + Vector2(1.2, 0.4), 1.0, 0.5); _pon(q, "x_o_furniture_barrel", pt + Vector2(-1.3, 0.3), 1.0, 0.4)
			_pto(q, pt, 2.3, "Tienda", _tienda.bind(z))
			_pon(q, "x_o_sign_basic", pb, 1.7, 0.4); _pto(q, pb, 2.2, "Tablón de encargos", _tablon.bind(z))
			_pon(q, "x_o_furniture_fountain_arabic", Vector2.from_angle(a0 + 4.4) * 6.0, 0.8, 1.0)
			q["gente"] = []
			for i in 4:
				var k: int = (r.randi() % 2) + i * 2; var p := Vector2.from_angle(a0 + 1.2 + i * 1.5) * r.randf_range(4.0, 7.0)
				if i == 0: p = pt + (pt.normalized() * 1.5)
				seed(hash(z + str(k)))
				var asp := Pjs.aspecto(); Clases.al_azar(asp); asp["ropa"] = Clases.C[GENTE[k][1]]["ropa"].duplicate(); asp["tintes"] = {"pecho": Pjs.TELA.slice(1).pick_random()}
				randomize()
				var h: Node3D = g.Vivo.Heroe3.new(); q["n"].add_child(h); h.base = "espada"; h.postura = "pose_sword1"
				h.vestir(asp, Art.archivo("daga0"), Art.archivo("arco_corto0"), Art.mat(Art.SH_BODY)); h.scale = Vector3.ONE * 1.1 * float(asp["alto"])
				h.position = Vector3(q["p"].x + p.x, 0, q["p"].y + p.y)
				var ge := {"h": h, "c": q["p"] + p, "m": q["p"] + p, "t": r.randf_range(2.0, 12.0), "fijo": i == 0, "n": GENTE[k][0]}
				q["gente"].append(ge)
				if i > 0:
					_pto(q, p, 1.8, "Hablar con %s" % GENTE[k][0], _habla.bind(z, i, GENTE[k][0])); ge["pto"] = ptos[-1]
		"senor":
			for i in 9:
				var p := Vector2.from_angle(TAU * i / 9.0) * 11.0
				_pon(q, ["d_menhir1", "d_menhir2", "d_menhir3"][i % 3], p, 1.15, 0.7, -p.angle() - PI / 2.0)
			_pon(q, "x_o_wizard_magical_seal", Vector2.ZERO, 1.7); _luz(q, Vector2.ZERO, Color("a07aff"), 2.4, 12.0)
			_pto(q, Vector2.ZERO, 2.4, "Despertar a %s" % Zonas.Z[z]["jefes"][0], _senor.bind(q))
		"campo":
			if int(d["camp"].get(q["i"], -9)) + 1 >= int(d["dia"]): _pon(q, "x_b_campfire", Vector2.ZERO, 1.2) if FileAccess.file_exists("res://modelos/x_b_campfire.malla.res.bin") else null; return
			_pon(q, "x_b_campfire_lit", Vector2.ZERO, 1.3, 0.7); _luz(q, Vector2.ZERO, Color("ff9a4a"), 2.8, 10.0, 1.4)
			var a0 := r.randf() * TAU; var ti := "2" if z in ["cumbre", "cielo", "costa", "fondo"] else "3" if z in ["quemada", "galerias"] else "1"
			for i in 3:
				var a := a0 + TAU * i / 3.0; _pon(q, "d_tipi" + ti, Vector2.from_angle(a) * 5.4, 1.0, 1.3, -a - PI / 2.0)
				if i < 2: _pon(q, "d_estandarte", Vector2.from_angle(a + 1.0) * 5.8, 1.0, 0.3)
		"ruina", "mina":
			for s: float in [-1.0, 1.0]:
				for k in 4: _pon(q, "x_o_furniture_crate_block" if q["k"] == "mina" else "d_menhir%d" % (1 + k % 3), Vector2(2.1 * s, -0.4 - k * 1.3), 1.3 if q["k"] == "mina" else 0.8, 0.7)
			var bo := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(3.0, 0.1, 4.2); bo.mesh = bm
			var mt := StandardMaterial3D.new(); mt.albedo_color = Color("08080c"); mt.roughness = 1.0; bo.material_override = mt; bo.position = Vector3(q["p"].x, 0.02, q["p"].y - 2.2); q["n"].add_child(bo)
			for s: float in [-1.9, 1.9]: _pon(q, "x_o_lantern_mine_lamp" if q["k"] == "mina" else "x_o_furniture_street_lamp_0", Vector2(s, 0.9), 1.2, 0.3)
			_luz(q, Vector2(0, 0.5), Color("ffb060") if q["k"] == "mina" else Color("8ad0ff"), 2.0, 8.0)
			_pto(q, Vector2(0, 0.4), 2.4, "Entrar en %s" % (g.Ruinas.R[z][0] if q["k"] == "ruina" else "la Mina Honda"), _baja.bind(q))

func fuera(p: Vector2, rad: float) -> Vector2:
	for s: Array in _sol:
		var v: Vector2 = p - s[0]; var m: float = float(s[1]) + rad
		if v.length_squared() < m * m: p = s[0] + (v.normalized() if v.length_squared() > 0.0001 else Vector2.RIGHT) * m
	return p

## Los vecinos pasean por su plaza y se paran si te acercas
func _gente(dt: float) -> void:
	for q: Dictionary in sit:
		if not q.has("gente") or q["p"].distance_to(g.pos) > 30.0: continue
		for x: Dictionary in q["gente"]:
			var h: Node3D = x["h"]; var p := Vector2(h.position.x, h.position.z); var a: Vector2 = g.pos - p
			x["t"] -= dt
			if x["t"] <= 0.0 and not x["fijo"]: x["t"] = randf_range(4.0, 14.0); x["m"] = q["p"] + Vector2.from_angle(randf() * TAU) * randf_range(3.0, 7.5)
			var v: Vector2 = x["m"] - p; var an: bool = v.length() > 0.2 and a.length() > 2.6
			if an:
				p = fuera(p + v.normalized() * 1.3 * dt, 0.35); h.position = Vector3(p.x, 0, p.y)
				if x.has("pto"): x["pto"]["p"] = p
			h.hace = "habla" if a.length() < 2.6 else ""
			h.paso(dt, 1.3 if an else 0.0, atan2(-v.x, -v.y) if an else atan2(-a.x, -a.y) if a.length() < 6.0 else h.rotation.y)
			h.arma.visible = false; h.farol.visible = negrura() > 0.4

# ---------- Campamentos ----------
func _campos() -> void:
	if not _camp.is_empty():
		var b: Dictionary = _camp["b"]
		if b.has("fin"):
			d["camp"][_camp["i"]] = int(d["dia"]); d["hechos"] = int(d["hechos"]) + 1
			var p: Vector2 = _camp["p"]
			g._extra("cofre", p + Vector2(1.6, 0.6)); g.soltar_equipo(p + Vector2(-1.6, 0.6), true); g.cuenta("campamentos")
			var ms: String = Con5.ZONA.get(g.zona, "gema"); Con5.mat(g.datos)[ms] = int(Con5.mat(g.datos).get(ms, 0)) + 4
			g.suceso.emit("Campamento limpio", "Un cofre, equipo y 4 de %s" % Con5.MAT[ms][0].to_lower())
			for q: Dictionary in d["enc"]: if q["k"] == "campo" and q["z"] == g.zona and int(q["v"]) < 1: q["v"] = 1; g.suceso.emit("Encargo listo", "Cóbralo en cualquier aldea"); break
			_camp = {}; guarda()
		elif _camp["p"].distance_to(g.pos) > 52.0: g.ban.levanta(b); _camp = {}
		return
	for q: Dictionary in sit:
		if q["k"] != "campo" or q["z"] != g.zona or q["p"].distance_to(g.pos) > 38.0 or int(d["camp"].get(q["i"], -9)) + 1 >= int(d["dia"]): continue
		var t: Array = g.Bandas.T[g.zona]
		if not (t[4] + t[5] + [t[1]] + ([t[6]] if t[6] != "" else [])).all(func(k): return g.fichas.has(k)): return
		var b: Dictionary = g.ban.crea(q["p"], true)
		for e in b["m"]: e.xp = int(e.xp * (1.5 + 0.25 * nivel_z(g.zona)))
		_camp = {"i": q["i"], "p": q["p"], "b": b}
		return

# ---------- Señor de la tierra ----------
func _senor(q: Dictionary) -> void:
	var z: String = q["z"]
	if g.jefe != null and g.jefe.hp > 0.0: return
	var ult: int = int(d["senor"].get(z, -9))
	if ult + 1 >= int(d["dia"]): g.numero.emit(Vector3(g.pos.x, 2.2, g.pos.y), "Duerme. Vuelve mañana", Color("b9c3d6")); return
	var id: String = Zonas.Z[z]["jefe"]
	if not g.fichas.has(id):
		g.carga_especie(id, "jefe"); g.fichas[id]["ataques"] = g.Peligros.ATAQUES.get(id, ["embiste", "pisoton", "anillo"])
		if id in ["dragon", "guiverno_nube"]: g.fichas[id]["vuelo"] = true
	for e in g.en: if e.b.has("av"): e.hp = 0.0; e.fuera = true
	g.z["jefe"] = id; g.jefe_i = 0
	g.crear_jefe(0.7 + nivel_z(z) * 0.11)
	g.jefe.p = q["p"] + Vector2(0, -7.0); _rey = z
var _rey := ""
func _senor_tick() -> void:
	if _rey == "": return
	if g.jefe == null: _rey = ""; return
	if g.jefe.hp <= 0.0:
		var pri: bool = not d["senor"].has(_rey)
		d["senor"][_rey] = int(d["dia"])
		g.xp += int(g.xp_sig() * (1.5 if pri else 0.6)); g.datos["cera"] = int(g.datos["cera"]) + 60 + 12 * nivel_z(_rey)
		g.sfx.pista(g.z["mus"])
		for q: Dictionary in d["enc"]: if q["k"] == "senor" and q["z"] == _rey: q["v"] = 1
		if pri: Logros.maximo(g.datos, "av_senores", d["senor"].size())
		if pri and d["senor"].size() >= 10: hud.ver_escena("Sale el sol", ["Los diez señores callan. En Candil alguien abre una ventana.", "Por primera vez en cien noches, la luz no viene de un farol.", "Puedes seguir andando. Ahora el camino también es tuyo."], func(): main.get_tree().paused = false; hud.panel.queue_free())
		else: g.suceso.emit("%s descansa" % Zonas.Z[_rey]["jefes"][0], "%d de 10 señores. +%d de cera" % [d["senor"].size(), 60 + 12 * nivel_z(_rey)])
		_rey = ""; guarda()
	elif _sitio_jefe().distance_to(g.pos) > 34.0:       # huiste: vuelve a dormirse
		g.jefe.hp = 0.0; g.jefe.fuera = true; g.jefe = null; _rey = ""; g.sfx.pista(g.z["mus"]); g.suceso.emit("Vuelve a dormirse", "Te alejaste demasiado")
func _sitio_jefe() -> Vector2: return sit.filter(func(q): return q["k"] == "senor" and q["z"] == _rey)[0]["p"]

func _baja(q: Dictionary) -> void:
	guarda()
	main.sala.call_deferred("ruina" if q["k"] == "ruina" else "mina", q["z"])

# ---------- Pantallas ----------
func _abre(t: String, sub: String) -> void:
	if hoja != null: hoja.queue_free()
	hud.soltar(); pide = false; g.set_process(false); boton.visible = false
	hoja = Control.new(); hoja.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); hoja.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; hoja.theme = hud.raiz.theme; ui.add_child(hoja)
	var f := ColorRect.new(); f.color = HOJA_COL; f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); hoja.add_child(f)
	var v := VBoxContainer.new(); hoja.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 70; v.offset_right = -70; v.offset_top = 22; v.offset_bottom = -20; v.add_theme_constant_override("separation", 10)
	var h := HBoxContainer.new(); v.add_child(h)
	var ti: Label = hud._txt(t, 40, Hud.LLAMA, true); ti.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(ti)
	var b: Button = hud._bot("Cerrar", _cierra, 170, 24); h.add_child(b)
	var s: Label = hud._txt(sub, 22, Hud.PAPEL); s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(s)
	var sc := ScrollContainer.new(); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(sc)
	_lista = VBoxContainer.new(); _lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _lista.add_theme_constant_override("separation", 8); sc.add_child(_lista)
	b.grab_focus.call_deferred()
func _fila(ic: String, t: String, sub: String, bo: String, puede: bool, fn: Callable) -> void:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); _lista.add_child(h)
	if ic != "" and ResourceLoader.exists("res://iconos/%s.png" % ic):
		var r := TextureRect.new(); r.texture = load("res://iconos/%s.png" % ic); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; r.custom_minimum_size = Vector2(58, 58); h.add_child(r)
	var c := VBoxContainer.new(); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(c)
	c.add_child(hud._txt(t, 23, Hud.LLAMA))
	if sub != "":
		var s: Label = hud._txt(sub, 18, Color("b9c3d6")); s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; c.add_child(s)
	if bo != "":
		var b: Button = hud._bot(bo, fn, 220, 21); b.disabled = not puede; h.add_child(b)
func _cierra() -> void:
	if hoja != null: hoja.queue_free(); hoja = null
	g.set_process(true)

func _farol(z: String) -> void:
	if not d["ald"].has(z): d["ald"][z] = 1; g.cuenta("aldeas")
	d["ult"] = z
	_abre("Farol de %s" % T[z][1], T[z][2])
	_fila("", "Descansar", "Te curas del todo, pasan ocho horas y se guarda", "Descansar", true, func():
		var h := float(d["hora"]) + 480.0
		if h >= 1440.0: h -= 1440.0; d["dia"] = int(d["dia"]) + 1
		d["hora"] = h; g.hp = g.mhp; g.tis_cd = 0.0; g.agu = 100.0; g.mal.quita(); guarda(); _cierra(); hud._telon("Descansas en %s" % T[z][1], "Día %d, %s" % [int(d["dia"]), reloj()]))
	for o: String in d["ald"]:
		if o != z: _fila("", "Viajar a %s" % T[o][1], "%s, nivel %d" % [Zonas.Z[o]["n"], nivel_z(o)], "Viajar", true, func(): viaja(o))
	if d["ald"].size() < 2: _fila("", "Viajar", "Enciende faroles de otras aldeas para saltar entre ellas", "", false, func(): pass)

func viaja(z: String) -> void:
	_cierra(); var q := _aldea(z)
	for e in g.en: e.hp = 0.0; e.fuera = true
	if not _camp.is_empty(): g.ban.levanta(_camp["b"]); _camp = {}
	g.pos = q["p"] + Vector2(0, 3.0); d["ult"] = z; g.inv = 2.0
	_entra(z, false)
	for i in 30: g.world.focus(Vector3(g.pos.x, 0, g.pos.y), g.cam.position)
	for i in 3: _obras()
	guarda(); hud._telon("Aldea de %s" % T[z][1], Zonas.Z[z]["n"])

func _habla(z: String, i: int, n: String) -> void:
	var k := int(d.get("fr", 0)); d["fr"] = k + 1
	_abre(n, "«%s»" % (T[z][2] if k % 3 == 0 else DICE[(k + i) % DICE.size()]))
	var falta: Array = sit.filter(func(q): return q["z"] == z and not d["cam_vis"].has(q["i"]))
	if not falta.is_empty(): _fila("", "¿Qué hay por aquí?", "Te lo marca en el mapa", "Preguntar", true, func():
		var q: Dictionary = falta.pick_random(); d["cam_vis"][q["i"]] = 1; _cierra(); g.suceso.emit({"senor": "Un círculo de piedras", "campo": "Un campamento", "ruina": "Unas ruinas", "mina": "La Mina Honda", "aldea": "La aldea"}[q["k"]], "Marcado en el mapa, a %d m" % int(q["p"].distance_to(g.pos))))

func _tienda(z: String) -> void:
	var ce := int(g.datos["cera"]); var n := nivel_z(z)
	_abre("Tienda de %s" % T[z][1], "Tienes %d de cera." % ce)
	for k: String in Con5.CONS:
		if k == "segunda": continue
		var p: int = 18 + 2 * n
		var ll := int(Con5.bolsa(g.datos).get(k, 0))
		_fila(Con5.CONS[k][2], Con5.CONS[k][0], "%s Llevas %d" % [Con5.CONS[k][1], ll], "%d de cera" % p, ce >= p and ll < Con5.TOPE, func(): g.datos["cera"] = ce - p; Con5.bolsa(g.datos)[k] = ll + 1; g.sfx.play("ascua"); _tienda(z))
	var pe := 90 + 14 * n
	_fila("", "Pieza sorpresa", "Equipo de poder parecido al tuyo", "%d de cera" % pe, ce >= pe and g.datos["mochila"].size() < Items.TOPE, func(): g.datos["cera"] = ce - pe; _cierra(); g.soltar_equipo(g.pos + Vector2(0, 1.4), true))
	for m: String in ["gema", Con5.ZONA.get(z, "gema")]:
		var t := int(Con5.mat(g.datos).get(m, 0))
		if t > 0: _fila(Con5.MAT[m][1], "Vender %s" % Con5.MAT[m][0].to_lower(), "Tienes %d" % t, "+%d de cera" % (22 if m == "gema" else 14), true, func(): Con5.mat(g.datos)[m] = t - 1; g.datos["cera"] = ce + (22 if m == "gema" else 14); _tienda(z))

# ---------- Encargos ----------
func ofertas(z: String) -> Array:
	var r := RandomNumberGenerator.new(); r.seed = hash("%s%d%d" % [z, int(d["dia"]), int(d["seed"])])
	var es: Dictionary = Zonas.Z[z]["esp"]; var l := []
	var id: String = es["andar"][r.randi() % es["andar"].size()] if r.randf() < 0.6 else es["rapido"][r.randi() % es["rapido"].size()]
	l.append({"k": "mata", "z": z, "id": id, "n": 6 + r.randi() % 5, "v": 0})
	l.append({"k": ["campo", "senor"][r.randi() % 2], "z": z, "n": 1, "v": 0})
	var ve: Array = CAMINOS.filter(func(q): return z in q).map(func(q): return q[0] if q[1] == z else q[1])
	l.append({"k": "carta", "z": ve[r.randi() % ve.size()], "de": z, "n": 1, "v": 0} if r.randf() < 0.6 else {"k": "mat", "z": z, "m": Con5.ZONA.get(z, "gema"), "n": 3 + r.randi() % 3, "v": 0})
	for q: Dictionary in l: q["id_"] = "%s%d%s" % [z, int(d["dia"]), q["k"]]
	return l
func texto(q: Dictionary) -> String:
	match q["k"]:
		"mata": return "Vence a %d: %s (%d)" % [q["n"], Zonas.ESP[q["id"]][0].to_lower() if Zonas.ESP.has(q["id"]) else q["id"], q["v"]]
		"campo": return "Limpia un campamento en %s" % Zonas.Z[q["z"]]["n"]
		"senor": return "Vence a %s" % Zonas.Z[q["z"]]["jefes"][0]
		"carta": return "Lleva una carta a %s" % T[q["z"]][1]
		"mat": return "Trae %d de %s" % [q["n"], Con5.MAT[q["m"]][0].to_lower()]
	return ""
func paga(q: Dictionary) -> int: return int((40 + 11 * nivel_z(q["z"])) * {"senor": 2.2, "campo": 1.6, "carta": 1.1}.get(q["k"], 1.0))
func listo(q: Dictionary, z: String) -> bool:
	return z == q["z"] if q["k"] == "carta" else int(Con5.mat(g.datos).get(q["m"], 0)) >= int(q["n"]) if q["k"] == "mat" else int(q["v"]) >= int(q["n"])
func cobra(q: Dictionary, z: String) -> void:
	if not listo(q, z) or not q in d["enc"]: return
	if q["k"] == "mat": Con5.mat(g.datos)[q["m"]] = int(Con5.mat(g.datos)[q["m"]]) - int(q["n"])
	d["enc"].erase(q); d["cob"] = (d.get("cob", []) as Array).slice(-30) + [q["id_"]]
	g.datos["cera"] = int(g.datos["cera"]) + paga(q); g.xp += int(g.xp_sig() * {"senor": 1.0, "campo": 0.8}.get(q["k"], 0.5)); g.cuenta("av_enc")
	if q["k"] in ["senor", "campo"]: g.soltar_equipo(g.pos + Vector2(0, 1.4), true)
	g.sfx.play("nivel"); guarda()
func _tablon(z: String) -> void:
	_abre("Tablón de %s" % T[z][1], "Hasta tres encargos a la vez. Se cobran en cualquier aldea; las cartas, en su destino.")
	for q: Dictionary in d["enc"]:
		_fila("", texto(q), "%d de cera y experiencia" % paga(q), "Cobrar" if listo(q, z) else "Dejarlo", true, func():
			if listo(q, z): cobra(q, z)
			else: d["enc"].erase(q)
			_tablon(z))
	for q: Dictionary in ofertas(z):
		if q["id_"] in d.get("cob", []) or d["enc"].any(func(x): return x["id_"] == q["id_"]): continue
		_fila("", texto(q), "Nuevo. %d de cera y experiencia" % paga(q), "Aceptar", d["enc"].size() < 3, func(): d["enc"].append(q); g.sfx.play("boton"); guarda(); _tablon(z))

## Hacia dónde ir: tu marca del mapa, el encargo que toque o, sin encargos, lo siguiente. {p, t, c, cerca} o vacío
func _mejor_aldea(solo_vistas: bool) -> Dictionary:
	var m := {}
	for q: Dictionary in sit:
		if q["k"] == "aldea" and (not solo_vistas or q["z"] in d["ald"]) and (m.is_empty() or q["p"].distance_to(g.pos) < m["p"].distance_to(g.pos)): m = q
	return m
func guia() -> Dictionary:
	if _rey != "" and g.jefe != null: return {"p": g.jefe.p, "t": "", "c": "jefe", "cerca": 11.0}
	if d.get("marca") is Array and d["marca"].size() == 2:
		var mp := Vector2(d["marca"][0], d["marca"][1])
		if mp.distance_to(g.pos) > 6.0: return {"p": mp, "t": "Tu marca del mapa", "c": "marca"}
		d.erase("marca"); g.sfx.play("boton")
	var enc: Array = d["enc"].duplicate(); enc.sort_custom(func(a, b): return int(a["k"] != "carta" and listo(a, "")) > int(b["k"] != "carta" and listo(b, "")))
	for q: Dictionary in enc:
		var t := texto(q)
		if q["k"] == "carta": return {"p": _aldea(q["z"])["p"], "t": t, "c": "encargo", "cerca": 9.0}
		if listo(q, ""):
			var m := _mejor_aldea(true); if m.is_empty(): m = _mejor_aldea(false)
			return {"p": m["p"], "t": "Cobra el encargo en %s" % T[m["z"]][1], "c": "cobro", "cerca": 9.0}
		if q["k"] in ["campo", "senor"]:
			var l: Array = sit.filter(func(s): return s["z"] == q["z"] and s["k"] == q["k"] and (q["k"] == "senor" or int(d["camp"].get(s["i"], -9)) + 1 < int(d["dia"])))
			l.sort_custom(func(a, b): return a["p"].distance_squared_to(g.pos) < b["p"].distance_squared_to(g.pos))
			if not l.is_empty(): return {"p": l[0]["p"], "t": t, "c": "encargo"}
		if g.zona != q["z"]: return {"p": World.centro_av(q["z"]), "t": t, "c": "encargo"}
		if q["k"] == "mata":
			var r: Dictionary = g.gui._mas_cerca(func(e): return e.id == q["id"], t) if g.gui != null else {}
			return r if not r.is_empty() else {"p": Vector2.INF, "t": t + ". Salen por aquí"}
		if q["k"] == "mat" and g.con_b != null:
			var v = null
			for x: Dictionary in g.con_b.vetas: if x["m"] == q["m"] and (v == null or x["p"].distance_squared_to(g.pos) < v.distance_squared_to(g.pos)): v = x["p"]
			if v != null: return {"p": v, "t": t, "c": "encargo", "cerca": 2.0}
		return {"p": Vector2.INF, "t": t + ". Salen por aquí"}
	if d["ald"].is_empty():
		var a := _mejor_aldea(false); return {"p": a["p"], "t": "Ve a %s y mira el tablón de encargos" % T[a["z"]][1], "c": "meta", "cerca": 9.0}
	for z: String in T:
		if d["senor"].has(z): continue
		if g.niv >= nivel_z(z): return {"p": sit.filter(func(s): return s["k"] == "senor" and s["z"] == z)[0]["p"], "t": "Vence a %s, señor de %s" % [Zonas.Z[z]["jefes"][0], Zonas.Z[z]["n"]], "c": "meta"}
		var a := _mejor_aldea(true)
		if g.pos.distance_to(a["p"]) < 14.0: return {"p": Vector2.INF, "t": "Coge encargos en el tablón. Para el siguiente señor conviene el nivel %d" % nivel_z(z)}
		return {"p": a["p"], "t": "Coge encargos en %s. Para el siguiente señor conviene el nivel %d" % [T[a["z"]][1], nivel_z(z)], "c": "meta", "cerca": 9.0}
	return {}

# ---------- Mapa ----------
func imagen() -> ImageTexture:
	if _img != null: return _img
	var b := World.borde_av().grow(4.0); var e := 5.0
	var im := Image.create(int(b.size.x / e), int(b.size.y / e), false, Image.FORMAT_RGB8)
	for y in im.get_height(): for x in im.get_width():
		var p := b.position + Vector2(x + 0.5, y + 0.5) * e
		if not d["visto"].has("%d,%d" % [floori(p.x / 16.0), floori(p.y / 16.0)]): im.set_pixel(x, y, Color("10131c")); continue
		var z: String = g.world.bioma(p); var c := Color(Zonas.Z[z]["suelo"][0]).lerp(Color(Zonas.Z[z]["suelo"][1]), 0.4)
		if not g.world._llano(p) and absf(g.world.n3.get_noise_2dv(p)) < g.world._cau(z): c = Color("ff6a20") if z == "quemada" else Color("a8d8f0") if z == "cumbre" else Color("3a86b0")
		if g.world._a_senda(p, g.world.sendas) < 2.6: c = Color("c8b080")
		im.set_pixel(x, y, c * 1.15)
	_img = ImageTexture.create_from_image(im)
	return _img

func ver_mapa(volver: Callable) -> void:
	var p: Control = hud._panel(0.9)
	var c := Control.new(); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); p.add_child(c)
	var im := imagen(); var b := World.borde_av().grow(4.0)
	# tocar el mapa pone o quita la marca que sigue el halo
	c.gui_input.connect(func(ev: InputEvent):
		if not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT): return
		var k := minf((c.size.x - 340.0) / b.size.x, (c.size.y - 60.0) / b.size.y); var o := Vector2(30, (c.size.y - b.size.y * k) / 2.0)
		if not Rect2(o, b.size * k).has_point(ev.position): return
		var w: Vector2 = (ev.position - o) / k + b.position
		if d.get("marca") is Array and Vector2(d["marca"][0], d["marca"][1]).distance_to(w) < 22.0 / k: d.erase("marca")
		else:
			for q: Dictionary in sit: if d["cam_vis"].has(q["i"]) and q["p"].distance_to(w) < 20.0 / k: w = q["p"]; break
			w = w.clamp(World.borde_av().position + Vector2.ONE * 6.0, World.borde_av().end - Vector2.ONE * 6.0); d["marca"] = [w.x, w.y]
		g.sfx.play("boton"); c.queue_redraw())
	c.draw.connect(func():
		var s: Vector2 = c.size; var k := minf((s.x - 340.0) / b.size.x, (s.y - 60.0) / b.size.y); var o := Vector2(30, (s.y - b.size.y * k) / 2.0)
		c.draw_rect(Rect2(o - Vector2(4, 4), b.size * k + Vector2(8, 8)), Color("c8b080")); c.draw_texture_rect(im, Rect2(o, b.size * k), false)
		for z: String in T:
			var q := o + (World.centro_av(z) - b.position) * k + Vector2(-90, -34)
			if d["cam_vis"].has(z): c.draw_string_outline(hud.f_txt, q, "%s  %d" % [Zonas.Z[z]["n"], nivel_z(z)], HORIZONTAL_ALIGNMENT_CENTER, 180, 16, 5, Color("141821")); c.draw_string(hud.f_txt, q, "%s  %d" % [Zonas.Z[z]["n"], nivel_z(z)], HORIZONTAL_ALIGNMENT_CENTER, 180, 16, Hud.PAPEL)
		for q: Dictionary in sit:
			if not d["cam_vis"].has(q["i"]): continue
			var a: Vector2 = o + (q["p"] - b.position) * k
			var co := Color({"aldea": "ffd76a", "senor": "c48aff", "campo": "ff7a5a", "ruina": "8fe6ff", "mina": "ffb060"}[q["k"]])
			if q["k"] == "campo" and int(d["camp"].get(q["i"], -9)) + 1 >= int(d["dia"]) or q["k"] == "senor" and int(d["senor"].get(q["z"], -9)) + 1 >= int(d["dia"]): co = Color("6a7488")
			c.draw_circle(a, 9.0 if q["k"] == "aldea" else 7.0, Color("141821")); c.draw_circle(a, 6.5 if q["k"] == "aldea" else 5.0, co)
		var gu := guia()
		if not gu.is_empty() and gu["p"] != Vector2.INF: c.draw_arc(o + (gu["p"] - b.position) * k, 14.0, 0, TAU, 24, Color.WHITE, 2.5)
		if d.get("marca") is Array: var ma: Vector2 = o + (Vector2(d["marca"][0], d["marca"][1]) - b.position) * k; c.draw_colored_polygon(PackedVector2Array([ma, ma + Vector2(-9, -20), ma + Vector2(9, -20)]), Color("ff5a5a")); c.draw_circle(ma + Vector2(0, -22), 9.0, Color("ff5a5a")); c.draw_circle(ma + Vector2(0, -22), 4.0, Color.WHITE)
		c.draw_string_outline(hud.f_txt, Vector2(o.x + 10, o.y + b.size.y * k - 12), "Toca el mapa para marcar adónde ir. Toca la marca para quitarla", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 6, Color("141821")); c.draw_string(hud.f_txt, Vector2(o.x + 10, o.y + b.size.y * k - 12), "Toca el mapa para marcar adónde ir. Toca la marca para quitarla", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Hud.PAPEL)
		var yo: Vector2 = o + (g.pos - b.position) * k; var u: Vector2 = g.mira.normalized()
		c.draw_colored_polygon(PackedVector2Array([yo + u * 12.0, yo - u * 7.0 + u.orthogonal() * 8.0, yo - u * 7.0 - u.orthogonal() * 8.0]), Color.WHITE)
		var x := s.x - 290.0; var y := 60.0
		for l: Array in [["Aldea", "ffd76a"], ["Señor de la tierra", "c48aff"], ["Campamento", "ff7a5a"], ["Ruinas", "8fe6ff"], ["Mina", "ffb060"], ["Ya hecho hoy", "6a7488"]]:
			c.draw_circle(Vector2(x, y), 7.0, Color(l[1])); c.draw_string(hud.f_txt, Vector2(x + 18, y + 6), l[0], HORIZONTAL_ALIGNMENT_LEFT, 250, 18, Hud.PAPEL); y += 30.0
		y += 10.0
		c.draw_string(hud.f_txt, Vector2(x - 8, y), "Día %d, %s. %d de 10 señores" % [int(d["dia"]), reloj(), d["senor"].size()], HORIZONTAL_ALIGNMENT_LEFT, 290, 18, Hud.LLAMA); y += 34.0
		for q: Dictionary in d["enc"]: c.draw_multiline_string(hud.f_txt, Vector2(x - 8, y), texto(q), HORIZONTAL_ALIGNMENT_LEFT, 270, 17, 2, Color("b9c3d6")); y += 46.0)
	var v: Button = hud._bot("Volver", volver, 200, 24); v.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); v.offset_left = -240; v.offset_right = -40; v.offset_top = -90; v.offset_bottom = -30; c.add_child(v)
	v.grab_focus.call_deferred()
