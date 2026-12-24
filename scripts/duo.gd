extends RefCounted
## 2.1 Cooperativo de dos. La partida se escribió para una sola heroína: aquí se guarda todo lo que es "de cada una" y se
## cambia de golpe para que la segunda use el mismo código (clase, armas, mejoras, golpes) sin duplicarlo.
const PERSO := ["pos", "mover", "mira", "hp", "mhp", "hero", "mat_h", "luz", "luz_h", "halo", "hfl", "inv", "esq", "esq_cd", "esq_dir", "tis_cd", "tis_max", "ful", "niveles", "cds", "eq", "w", "red", "hp_eq", "acd", "amax",
	"escudo", "escudo_d", "disco_e", "empuje", "frenada", "pie", "base_y", "trepa", "cl", "bo", "pcd", "pmax", "carga", "ult_t", "ult_c", "ult_n", "oculto", "rastro", "quieta", "agu", "agu_t", "corre", "guardia", "g_t", "rota", "contra",
	"alto", "vy", "planea", "paso_c", "paso_t", "regue", "maes", "cuerno", "viento", "roble", "cargado", "nado", "e_agua", "cl2", "ofi", "hez", "mal", "tec", "prest", "taller", "masc", "mon", "comp", "plato", "deseo", "barajas", "saltos", "destierros",
	"vetadas", "pegas", "brotes", "causa", "bombas", "zonas", "suelos", "expl", "drop_cd", "voz_t", "pend", "hecho", "fte"]
const LEJOS := 17.0          # más allá no se separan
const CAIDA := 25.0          # segundos en el suelo antes de levantarse sola
const COL := "7fe0ff"
var g
var B := {}
var dentro := false          # ahora mismo manda la segunda
var caida := [0.0, 0.0]      # segundos que lleva en el suelo cada una (0 = en pie)
var ayuda := [0.0, 0.0]
var disp := -1               # mando de la segunda; -1 = teclado (flechas)
var remoto := false          # la lleva alguien por la red
var red = null
var nombre := ""
var pj := {}
var luces: Array = []
var _mira := 0.0

func _init(juego, quien: Dictionary, por_red := false) -> void:
	g = juego; pj = quien; remoto = por_red; nombre = quien.get("nombre", "Dos")
	var t = load("res://scripts/game.gd").new()
	for k: String in PERSO: B[k] = t.get(k)
	t.free()
	B["ofi"] = g.Oficios.new(g); B["hez"] = load("res://scripts/hechizos.gd").new(g); B["mal"] = g.Males.new(g); B["tec"] = g.Tecnicas.new(g)
	var p: Dictionary = quien.duplicate(true); p["mio"] = true
	B["prest"] = p; B["taller"] = g.taller; B["niveles"] = {"farol": 1}
	B["mat_h"] = Art.mat(Art.SH_BODY)
	var h: Node3D = g.Heroe.new(); h.scale = Vector3.ONE * 1.18; g.add_child(h); B["hero"] = h
	var an: MeshInstance3D = g._disco(2, Color(Color(COL), 0.55), 0.66); an.position.y = 0.07; h.add_child(an)
	B["luz"] = g.luz.duplicate(); B["luz"].light_energy = 2.4; g.add_child(B["luz"])
	B["luz_h"] = g.luz_h.duplicate(); h.add_child(B["luz_h"])
	B["halo"] = g._disco(2, Color("ffb050"), 1.0); B["halo"].visible = false; g.add_child(B["halo"])
	B["tis_max"] = 30.0 - 3.0 * int(g.taller.get("tisana", 0)); B["pend"] = g.pend
	B["pos"] = g.world.push_out(g.pos + Vector2(1.6, 0.4), 0.5)
	cambia(); g.equipar(); g.hp = g.mhp; cambia()
	var ps := Input.get_connected_joypads()
	disp = ps[1] if ps.size() > 1 else ps[0] if ps.size() == 1 else -1

func cambia() -> void:
	for k: String in PERSO:
		var x = g.get(k)
		g.set(k, B[k]); B[k] = x
	dentro = not dentro
## Hace algo en el papel de la que toque (0 la primera, 1 la segunda)
func con(i: int, f: Callable) -> void:
	if (i == 1) == dentro: f.call(); return
	cambia(); f.call(); cambia()
func yo() -> int: return 1 if dentro else 0
func en_pie(i: int) -> bool: return caida[i] <= 0.0
func p(i: int) -> Vector2: return g.pos if (i == 1) == dentro else B["pos"]
func medio() -> Vector2: return (p(0) + p(1)) * 0.5
## La más cercana de las que siguen en pie
func cerca_de(q: Vector2) -> int:
	if not en_pie(0): return 1
	if not en_pie(1): return 0
	return 0 if p(0).distance_squared_to(q) <= p(1).distance_squared_to(q) else 1

## Reparte las criaturas: cada una va a por la que tiene más cerca, sin cambiar de idea a cada paso
func reparte(d: float) -> void:
	_mira -= d
	if _mira > 0.0: return
	_mira = 0.35
	for e in g.en:
		if not en_pie(e.qui): e.qui = 1 - e.qui; continue
		if not en_pie(1 - e.qui): continue
		if e.p.distance_to(p(1 - e.qui)) < e.p.distance_to(p(e.qui)) - 1.2: e.qui = 1 - e.qui

## Lo que hace la segunda en cada fotograma, ya con la primera hecha
func paso(d: float) -> void:
	if not remoto: _lee()
	cambia()
	if en_pie(1):
		g._heroe(d); g._armas(d); g._artefactos(d); g._clase(d); luces = g._luc()
	else: _tirada(d); luces = []
	cambia()
	# correa: la que se aleja no pasa de ahí
	var v: Vector2 = B["pos"] - g.pos
	if v.length() > LEJOS:
		var x: Vector2 = v.normalized() * (v.length() - LEJOS) * 0.5
		if v.length() > LEJOS + 8.0: B["pos"] = g.world.push_out(g.pos + Vector2(1.2, 0.5), 0.5)
		else: g.pos += x; B["pos"] -= x
	# levantar a la otra: quedarse a su lado tres segundos
	for i in 2:
		if en_pie(i): continue
		caida[i] += d
		if en_pie(1 - i) and p(0).distance_to(p(1)) < 2.0:
			ayuda[i] += d
			if fmod(ayuda[i], 0.5) < d: g.fx(0, p(i), 1.6, 0.4, Color("8df08a"))
		else: ayuda[i] = maxf(0.0, ayuda[i] - d)
		if ayuda[i] >= 3.0 or caida[i] >= CAIDA: _levanta(i)

func _tirada(d: float) -> void:
	g.carga = -1.0; g.guardia = false; g.inv = 1.0
	g.hero.final = -1; g.hero.paso(d, 0.0, g.hero.yaw)
	g.luz.position = g.hero.position + Vector3(0, 1.4, 0); g.luz.light_energy = 1.0; g.halo.visible = false

func _levanta(i: int) -> void:
	var rap: bool = ayuda[i] >= 3.0
	caida[i] = 0.0; ayuda[i] = 0.0
	con(i, func(): g.hp = g.mhp * (0.5 if rap else 0.3); g.inv = 2.5; g.hero.final = 0; g.hero.fin_t = 0.0; g.fx(0, g.pos, 3.0, 0.6, Color("ffe0a0")))
	g.sfx.play("nivel"); g.cuenta("levantadas")

## La llama _acabar cuando alguien se queda sin vida. true = la partida sigue
func cae() -> bool:
	var i := yo()
	if caida[i] > 0.0: return true
	if not en_pie(1 - i): return false
	caida[i] = 0.01; ayuda[i] = 0.0; g.hp = 0.0; g.inv = 1.0; g.carga = -1.0
	g.suceso.emit("%s ha caído" % (nombre if i == 1 else Data.pj(g.datos)["nombre"]), "Quédate a su lado tres segundos para levantarla")
	g.sfx.play("campana"); return true

## Golpes de área de jefes y del suelo: también a la otra
func tambien(q: Vector2, r: float, x: float) -> void:
	var o := 1 - yo()
	if en_pie(o) and p(o).distance_to(q) < r: con(o, func(): g.dano_suelo(x))

## Le tocan sus propias tres cartas
func elige() -> void:
	B["pend"] = int(B["pend"]) - 1
	if remoto:
		if red != null: red.pide_carta()
		return
	cambia(); g.subir_nivel.emit()
	if not g.eligiendo: cambia()

# ---------- Mandos ----------
func _lee() -> void:
	var m := Vector2.ZERO; var co := false
	if disp >= 0:
		m = Vector2(Input.get_joy_axis(disp, JOY_AXIS_LEFT_X), Input.get_joy_axis(disp, JOY_AXIS_LEFT_Y))
		if m.length() < 0.2: m = Vector2.ZERO
		co = Input.is_joy_button_pressed(disp, JOY_BUTTON_A)
	if m == Vector2.ZERO:
		m.x = float(Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_LEFT))
		m.y = float(Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_UP))
		co = co or Input.is_physical_key_pressed(KEY_KP_0)
	mueve(m, co)
func mueve(m: Vector2, co: bool) -> void:
	B["mover"] = m.limit_length(1.0).rotated(-g.giro_c) if en_pie(1) else Vector2.ZERO
	B["corre"] = co and B["esq"] <= 0.0 and B["agu"] > (2.0 if B["corre"] else 15.0) and m.length() > 0.15
func boton(id: String, si := true) -> void:
	if not en_pie(1) or g.acabado: return
	con(1, func(): _hace(id, si))
func _hace(id: String, si: bool) -> void:
	match id:
		"esquiva": if si: g.esquivar()
		"tisana": if si: g.tisana()
		"fulgor": if si: g.fulgor()
		"salto": if si: g.saltar()
		"guardia": g.cubrir(si)
		"poder":
			if si: g.poder_ini()
			else: g.poder_fin()
		"art1", "art2", "art3": if si: g.artefacto(int(id.right(1)) - 1)
const PAD := {JOY_BUTTON_A: "esquiva", JOY_BUTTON_X: "tisana", JOY_BUTTON_Y: "fulgor", JOY_BUTTON_RIGHT_STICK: "salto", JOY_BUTTON_DPAD_UP: "salto", JOY_BUTTON_LEFT_SHOULDER: "art1", JOY_BUTTON_RIGHT_SHOULDER: "art2", JOY_BUTTON_B: "art3"}
const TEC := {KEY_KP_0: "esquiva", KEY_KP_1: "poder", KEY_KP_2: "tisana", KEY_KP_3: "fulgor", KEY_KP_4: "guardia", KEY_KP_5: "salto", KEY_KP_7: "art1", KEY_KP_8: "art2", KEY_KP_9: "art3"}
## true = era para la segunda
func entrada(ev: InputEvent) -> bool:
	if remoto: return false
	if ev is InputEventJoypadButton and ev.device == disp:
		if ev.button_index == JOY_BUTTON_START: return false
		if PAD.has(ev.button_index): boton(PAD[ev.button_index], ev.pressed)
		return true
	if ev is InputEventJoypadMotion and ev.device == disp:
		if ev.axis == JOY_AXIS_TRIGGER_LEFT: boton("guardia", ev.axis_value > 0.5)
		elif ev.axis == JOY_AXIS_TRIGGER_RIGHT:
			if ev.axis_value > 0.5 and B["carga"] < 0.0: boton("poder", true)
			elif ev.axis_value < 0.3 and B["carga"] >= 0.0: boton("poder", false)
		return true
	if ev is InputEventKey and not ev.echo and TEC.has(ev.physical_keycode): boton(TEC[ev.physical_keycode], ev.pressed); return true
	return ev is InputEventKey and ev.physical_keycode in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]
