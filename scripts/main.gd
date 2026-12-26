extends Node3D
## Escena raíz: luz, mundo, menú y partida

const Dific := preload("res://scripts/dificultad.gd")
var datos := {}
var world: World
var game: Game
var sfx: Sfx
var paq
var hud: Hud
var cam: Camera3D
var sol: DirectionalLight3D
var env: Environment
var giro := 0.0
var giro_pj := 0.0         # creador: giro del modelo y vista (1 cuerpo, 2 cara)
var vista_pj := 0
var nota := 0.0
var _zc := ""
var _plato := {}
var semilla := -1           # mundo de una noche guardada
var _aut := 0.0
var _sana := 0.0
const Largo := preload("res://scripts/largo.gd")
const Pausada := preload("res://scripts/pausada.gd")
const Arranque := preload("res://scripts/arranque.gd")
var vis_a := Transform3D.IDENTITY

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	randomize()
	datos = Data.save_load()
	if not OS.has_feature("mobile") and DisplayServer.get_name() != "headless": Input.set_custom_mouse_cursor(load("res://iconos/cursor.png"), Input.CURSOR_ARROW, Vector2(1, 1))
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("1a2130")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("7f93b8")
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.25
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	env.fog_enabled = true
	env.fog_light_color = env.background_color
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 19.0
	env.fog_depth_end = 40.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sol = DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-52, -38, 0)
	sol.shadow_enabled = true
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sol.directional_shadow_max_distance = 42.0
	sol.shadow_blur = 1.4
	add_child(sol)
	cam = Camera3D.new()
	cam.fov = 42.0
	add_child(cam)
	cam.current = true
	sfx = Sfx.new()
	add_child(sfx)
	sfx.musica(true)
	paq = preload("res://scripts/paquetes.gd").new()
	add_child(paq)
	hud = Hud.new()
	hud.main = self
	add_child(hud)
	aplicar()
	menu()
	red = preload("res://scripts/red.gd").new(); red.main = self; add_child(red)
	Updater.check()
	paq.mira()

## Aplica todos los ajustes al momento
func aplicar() -> void:
	var a := Data.aj
	var w := get_window()
	Engine.max_fps = int(a["fps"])
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if a["vsync"] else DisplayServer.VSYNC_DISABLED)
		if not OS.has_feature("mobile"):
			var m := DisplayServer.WINDOW_MODE_FULLSCREEN if a["pantalla"] else DisplayServer.WINDOW_MODE_WINDOWED
			if (DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN) != bool(a["pantalla"]): DisplayServer.window_set_mode(m)
	w.scaling_3d_scale = a["escala"]
	w.msaa_3d = int(a["msaa"]) as Viewport.MSAA
	w.content_scale_factor = a["ui"]
	sol.shadow_enabled = int(a["sombras"]) > 0
	RenderingServer.directional_shadow_atlas_set_size([1024, 1024, 2048, 4096][int(a["sombras"])], true)
	env.glow_enabled = a["resplandor"]
	env.tonemap_exposure = 1.25 * float(a["brillo"])
	cam.fov = 42.0 + float(a["fov"])
	hud_listo = is_instance_valid(hud) and hud.is_inside_tree()
	if hud_listo: hud.color_filtro()
	baja = 1.0
	sfx.volumen()

## Calidad automática: si los FPS no llegan, baja la resolución 3D; si sobran, la devuelve
var baja := 1.0
var hud_listo := false
var _med := 0.0
var _nm := 0
var _bien := 0
func _calidad(d: float) -> void:
	if not Data.aj["auto"] or game == null or game.demo or get_tree().paused or DisplayServer.get_name() == "headless": return
	_med += d; _nm += 1
	if _med < 2.0: return
	var fps := _nm / _med
	_med = 0.0; _nm = 0
	var meta := minf(60.0, float(Data.aj["fps"]) if int(Data.aj["fps"]) > 0 else 60.0)
	if fps < meta * 0.82 and not Game.Encantos.recorta and not Game.Encantos.halo(datos["equipo"]["arma"]).is_empty():       # primero el halo; la resolución, después
		Game.Encantos.recorta = true
		Game.Encantos.pon(game.hero.arma, game.eq["arma"]); Game.Encantos.pon(game.hero.arco, game.eq.get("arco"))
	elif fps < meta * 0.82 and baja > 0.55:
		baja = maxf(0.55, baja - 0.12); _bien = 0
		get_window().scaling_3d_scale = float(Data.aj["escala"]) * baja
	elif fps > meta * 0.97 and baja < 1.0:
		_bien += 1
		if _bien >= 6: _bien = 0; baja = minf(1.0, baja + 0.12); get_window().scaling_3d_scale = float(Data.aj["escala"]) * baja

var av_d := {}            # datos de la Aventura mientras se prepara su mundo
func _limpiar(zona := "") -> void:
	get_tree().paused = false
	if game: game.free()
	if world: world.free()
	game = null
	var za: String = zona if zona != "" else datos["zona"]
	if za != _zc or Art._cache.size() > 900: Art._cache.clear(); _zc = za       # al cambiar de zona se sueltan las mallas de la otra
	world = World.new()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	world.seed_ = semilla if semilla >= 0 else randi() % 100000
	world.zona = zona if zona != "" else datos["zona"] if Zonas.abierta(datos, datos["zona"]) else "bosque"
	if not av_d.is_empty(): Game.Aventura.mundo(world, av_d); av_d = {}
	add_child(world)
	game = Game.new()
	game.process_mode = Node.PROCESS_MODE_PAUSABLE
	game.world = world; game.sfx = sfx; game.cam = cam; game.sol = sol; game.env = env
	game.taller = datos["taller"]
	game.datos = datos
	game.zona = world.zona

## Desafío del día ("diario") o señor del día ("duelo")
func jugar_dia(k: String) -> void:
	var q: Dictionary = Largo.desafio() if k == "diario" else Largo.senor()
	semilla = int(q.get("seed", -1))
	_limpiar(q["zona"]); semilla = -1
	game.esp = k; game.dia_n = q["n"]; game.modo = "noche" if k == "diario" else "jefes"
	if k == "diario":
		game.osc = q["osc"]; game.prest = Largo.prestado(datos, q); game.taller = {}
		seed(int(q["seed"]))
	_empieza()
	game.suceso.emit("Desafío del día" if k == "diario" else "Señor del día", "%s, 12 minutos. Bajas, tiempo y jefe dan puntos" % Clases.C[q["cl"]]["n"] if k == "diario" else "Cuanto antes caiga, más puntos de rango")

## 2.0: el mundo unido
func aventura() -> void:
	var a: Dictionary = Game.Aventura.de(datos)
	av_d = a
	_limpiar(str(a.get("ult_z", "bosque")))
	game.modo = "aventura"
	_empieza()

## Ruina o mina a la que se baja desde la Aventura, con lo que llevas
func sala(que: String, z: String) -> void:
	var a: Dictionary = Game.Aventura.de(datos)
	var pi := 1
	var ru := []
	if que == "mina": ru = Game.Minas.VETA.map(func(q): return q[0])
	_limpiar(ru[0] if que == "mina" else z)
	game.modo = que; game.piso = pi; game.etapa = 0; game.rutas = ru; game.av_vuelta = true
	game.osc = clampi(int(a["niv"]) / 7, 0, 8)
	game.previo = {"niveles": (a["niveles"] as Dictionary).duplicate(), "niv": int(a["niv"]), "hp": 999.0}
	_empieza()

var red
var _duo_ult := {}
## 2.1: a dos en la misma pantalla
func jugar_duo(p: Dictionary) -> void:
	_duo_ult = p; _duo_monta(datos["sel"]); game.duo_pj = p
	_empieza()
func _duo_monta(sel: Dictionary) -> void:
	_limpiar()
	game.modo = sel["modo"] if sel["modo"] in ["noche", "sinfin", "jefes", "calma"] else "noche"
	game.osc = 0 if game.modo == "calma" else int(sel["osc"])
	game.con = "" if game.modo == "calma" else sel["con"]
## La que abre la sala lleva la partida
func jugar_red(r) -> void:
	semilla = randi() % 100000; var se := semilla
	_duo_monta(datos["sel"]); semilla = -1; game.duo_pj = r.otro; game.duo_red = r
	r.dice(["empieza", {"zona": game.zona, "modo": game.modo, "osc": game.osc, "con": game.con, "seed": se, "pj": r.limpio(Data.pj(datos))}])
	_empieza()
	r.esp = r.Espejo.new(game, r, 0); game.reg = r.esp; r.esp.conecta()
	game.fin.connect(func(gano: bool):
		if r.esp == null: return
		r.dice(["fin", gano]); await get_tree().create_timer(1.0).timeout
		if game != null and game.acabado: r.corta())
## La que entra solo la dibuja
func entra_red(r, q: Dictionary) -> void:
	semilla = int(q["seed"]); _limpiar(q["zona"]); semilla = -1
	game.modo = q["modo"]; game.osc = clampi(int(q["osc"]), 0, 20); game.con = str(q["con"]); game.duo_pj = r.otro; game.duo_red = r
	_empieza()
	r.esp = r.Espejo.new(game, r, 1); game.cli = r.esp; r.esp.limpia(); r.dice(["lista"])

func repite() -> void:
	if game != null and game.duo_red != null: hud.ver_duo(); return
	if game != null and not game.duo_pj.is_empty(): jugar_duo(game.duo_pj); return
	if game != null and game.esp != "": jugar_dia(game.esp)
	else: jugar()

var obra
## 2.2: construcción libre
func construir(i := 0, pasear := false) -> void:
	menu()
	if is_instance_valid(hud.panel): hud.panel.queue_free()
	hud.en_menu = false
	obra = preload("res://scripts/obra.gd").new(); obra.main = self; obra.ranura = i; add_child(obra)
	if pasear: obra.pasea(true)

func menu() -> void:
	if is_instance_valid(obra): remove_child(obra); obra.queue_free(); obra = null
	if red != null: red.corta()
	Largo.abre(datos)
	if paq != null and is_inside_tree(): paq.mira()
	_limpiar()
	game.demo = true
	sfx.ambiente("")
	sfx.pista("musica")
	add_child(game)
	game.set_process(false)
	hud.ver_menu()

func refugio() -> void:
	_limpiar("bosque")
	game.modo = "refugio"
	_empieza()

func jugar() -> void:
	var sel: Dictionary = datos["sel"]
	var ru := []
	if sel["modo"] == "viaje": ru = Zonas.ORDEN.filter(func(q): return Zonas.abierta(datos, q))
	var pi := 1
	if sel["modo"] == "mina":
		pi = int(sel.get("piso", 1)) if int(sel.get("piso", 1)) in Game.Minas.entradas(datos) else 1
		ru = Game.Minas.VETA.map(func(q): return q[0])
	if sel["modo"] == "final": ru = ["cielo"]
	_limpiar(ru[Game.Minas.tramo(pi)] if not ru.is_empty() else "")
	if sel["modo"] == "final": ru = []
	game.piso = pi; game.etapa = Game.Minas.tramo(pi) if sel["modo"] == "mina" else 0
	game.modo = sel["modo"]
	game.osc = 0 if game.modo == "calma" else int(sel["osc"])
	game.con = "" if game.modo == "calma" else sel["con"]
	game.rutas = ru
	_empieza()

## Un capítulo de la historia: su zona, su modo y su meta
func jugar_cap(i: int) -> void:
	var q: Array = Game.Historia.CAPS[i]
	hud.ver_escena("Capítulo %d. %s" % [i + 1, q[0]], q[6], func():
		_limpiar(q[1])
		game.modo = q[2]; game.cap = i
		_empieza()
		game.suceso.emit("Capítulo %d" % (i + 1), q[5]))

func _empieza() -> void:
	if game.modo != "refugio" and game.previo.is_empty():
		game.plato = Game.Refugio.bono_plato(datos)
		if not game.plato.is_empty(): Game.Refugio.de(datos)["plato"] = ""
	elif game.modo != "refugio": game.plato = _plato
	_plato = game.plato
	vista_pj = 0
	add_child(game)
	hud.conectar(game)
	sfx.pista(game.z["mus"])

## Viaje: a la zona siguiente con todo lo que llevas
func siguiente() -> void:
	var v := game
	var p := {"niveles": v.niveles.duplicate(), "niv": v.niv, "pend": v.pend, "xp": v.xp, "bajas": v.bajas, "ful": v.ful, "etapa": v.etapa + 1, "rutas": v.rutas, "t_ant": v.t_ant + v.t, "sin_tis": v.sin_tis, "vencidos": v.vencidos, "hp": v.hp, "barajas": v.barajas, "saltos": v.saltos, "destierros": v.destierros, "vetadas": v.vetadas, "hecho": v.hecho, "golpes": v.golpes, "criticos": v.criticos, "deseo": v.deseo}
	var osc := v.osc; var con := v.con; var mo := v.modo; var pi := v.piso; var co: Dictionary = v.con_b.cogido if v.con_b != null else {}
	(func():
		_limpiar(p["rutas"][p["etapa"]])
		game.modo = mo; game.piso = pi; game.osc = osc; game.con = con; game.previo = p
		game.etapa = p["etapa"]
		_empieza()
		if mo == "mina": game.con_b.cogido = co
		else: game.aviso.emit(game.z["n"])).call_deferred()

## En el creador: abre el planeador un momento
func ensena_ala() -> void:
	game.hero.planea = true; game.hero.aire = 0.6; game.hero.sube = -1.0
	get_tree().create_timer(2.2).timeout.connect(func():
		if game != null and game.demo: game.hero.planea = false; game.hero.aire = 0.0)

func muestra_pose() -> void:
	game.hero.final = 1
	game.hero.fin_t = 0.0
	get_tree().create_timer(2.6).timeout.connect(func():
		if game != null and game.demo: game.hero.final = 0)

## Cierra la noche: cera, contadores, contrato, retos y oscuridad. Devuelve {cera, lineas}
func guardar_partida(gano: bool) -> Dictionary:
	var g := game
	if g.av != null: g.av.guarda(); return {"cera": 0, "lineas": []}
	if g.modo == "refugio": Data.save_store(datos); return {"cera": 0, "lineas": []}
	Pausada.borra()
	Game.Refugio.crece(datos, 2 if gano else 1 if g.t + g.t_ant > 90.0 else 0, g.bajas)
	var mi := int((g.t + g.t_ant) / 60.0)
	var li := []
	var cera := g.bajas * 0.25 + (g.t + g.t_ant) / 10.0 + (150.0 if gano else 0.0) + (90.0 if gano and g.modo == "ruina" else 0.0) + (60.0 * g.vencidos if g.esp == "" and g.modo in ["jefes", "viaje"] else 0.0)
	cera *= (1.0 + 0.2 * g.osc) * (0.35 if g.modo == "calma" else 1.0)
	datos["bajas"] = int(datos["bajas"]) + g.bajas
	Logros.suma(datos, "minutos", mi)
	var ma: Dictionary = g.Mascotas.de(datos)
	if g.masc != null and g.masc.id != "" and g.modo != "calma":
		ma["mias"][g.masc.id] = int(ma["mias"].get(g.masc.id, 0)) + roundi((g.t + g.t_ant) / 60.0 * 5.0 + g.bajas * 0.03)
		if g.Mascotas.nivel(datos, g.masc.id)[0] > g.masc.niv: li.append("%s sube a nivel %d" % [g.Mascotas.M[g.masc.id][0], g.Mascotas.nivel(datos, g.masc.id)[0]])
	if g.modo != "calma" and g.t + g.t_ant >= 180.0:
		var hu: String = g.Mascotas.noche(datos)
		if hu != "": li.append(hu)
	if g.modo == "mina":
		cera += 7.0 * g.piso * (1.0 if gano else 0.5)
		Logros.maximo(datos, "hondo", g.piso - (0 if gano else 1))
		li.append("Llegaste al piso %d de %d" % [g.piso, g.Minas.HONDO])
		if not gano and not g.con_b.cogido.is_empty():       # la mitad de lo recogido se queda abajo
			for k: String in g.con_b.cogido:
				var pie: int = int(g.con_b.cogido[k]) / 2
				g.con_b.cogido[k] = int(g.con_b.cogido[k]) - pie
				g.Consumo.mat(datos)[k] = maxi(0, int(g.Consumo.mat(datos).get(k, 0)) - pie)
			li.append("La mitad de lo recogido se quedó abajo")
	if g.con_b != null and not g.con_b.cogido.is_empty():
		li.append("Recogido: " + ", ".join(g.con_b.cogido.keys().map(func(k): return "%d %s" % [g.con_b.cogido[k], g.Consumo.MAT[k][0].to_lower()])))
	var ex: Array = []
	if g.esp != "":
		ex = Largo.cierra(datos, g, gano)
	if g.modo != "calma" and g.prest.is_empty():
		var nm: int = g.Talentos.gana(datos, g.cl, (g.t + g.t_ant) / 60.0, g.bajas, gano, g.osc)
		if g.duo != null and not g.duo.remoto and g.duo.B["cl"] != g.cl: g.Talentos.gana(datos, g.duo.B["cl"], (g.t + g.t_ant) / 60.0, g.bajas, gano, g.osc)
		if nm > 0: li.append("%s sube a maestría %d: %d punto%s para talentos" % [Clases.C[g.cl]["n"], g.Talentos.nivel(datos, g.cl)[0], nm, "" if nm == 1 else "s"])
	if g.duo != null and g.t > 180.0: Logros.suma(datos, "duos", 1)
	if g.modo != "calma":
		datos["mejor"] = maxf(float(datos["mejor"]), g.t + g.t_ant)
		for q: Array in [["max_min", mi], ["max_bajas", g.bajas], ["max_niv", g.niv]]: Logros.maximo(datos, q[0], q[1])
	if g.modo == "sinfin": Logros.maximo(datos, "sinfin", mi)
	if g.modo in ["noche", "sinfin"] and g.esp == "":
		datos["zonas"][g.zona] = maxi(int(datos["zonas"].get(g.zona, 0)), mini(3, g.vencidos))
		var re: Array = datos["retos"].get(g.zona, [])
		for q: Array in [["min8", mi >= 15], ["jefe3", g.vencidos >= 3], ["b1200", g.bajas >= 2500], ["seco", gano and g.sin_tis], ["osc3", gano and g.osc >= 3]]:
			if q[1] and not q[0] in re:
				re.append(q[0]); Logros.suma(datos, "retos"); Logros.premio(datos, 100, 2)
				li.append("Reto cumplido: %s. +100 de cera y 2 chispas" % Logros.RETOS.filter(func(x): return x[0] == q[0])[0][1])
		datos["retos"][g.zona] = re
		var an := Dific.tope(datos, g.zona)
		Dific.apunta(datos, g.zona, g.osc, g.vencidos)
		if Dific.tope(datos, g.zona) > an and Dific.de(g.osc) in [1, 2]: li.push_front("%s abierta en %s" % [Dific.N[Dific.de(g.osc) + 1], g.z["n"]])
		if gano and g.modo == "noche":
			var pr := Dific.premia(datos, g.zona, g.osc)
			if pr != "": li.push_front(pr)
	if gano and g.modo == "ruina":
		var ru := g.Ruinas.datos_de(datos)
		ru[g.zona] = int(ru.get(g.zona, 0)) + 1
		Logros.suma(datos, "ruinas")
		var no: int = g.Historia.nota(datos)
		if no >= 0: li.append("Nota encontrada: " + g.Historia.NOTAS[no])
	if g.cap_ok and g.cap == g.Historia.cap(datos):
		datos["cap"] = g.cap + 1
		Logros.suma(datos, "capitulos"); Logros.premio(datos, 120 + 40 * g.cap, 4)
		datos["zonas"][g.zona] = maxi(int(datos["zonas"].get(g.zona, 0)), 2)
		li.push_front("Capítulo %d cumplido. +%d de cera y 4 chispas" % [g.cap + 1, 120 + 40 * g.cap])
	if gano and g.modo == "noche" and g.cap < 0 and g.esp == "":
		datos["victorias"] = int(datos["victorias"]) + 1
		for k: String in ["alba", "alba_" + g.zona, "alba_" + g.cl]: Logros.suma(datos, k)
		Logros.maximo(datos, "osc_max", g.osc)
		if g.osc >= int(datos["osc"].get(g.zona, 0)) and g.osc < 10:
			datos["osc"][g.zona] = g.osc + 1
			if g.osc + 1 > Dific.tope(datos, g.zona): li.append("Oscuridad %d abierta en %s" % [g.osc + 1, g.z["n"]])
	if gano and g.modo == "viaje": Logros.suma(datos, "viajes")
	if g.con != "" and (mi >= Logros.CON_MIN or gano or g.con == "bestia") and (g.con != "bestia" or g.ret.cazada):
		var q: Array = Logros.CON[g.con]
		if not datos["mis"].has("con_ok") or int(datos["mis"].get("con_dia", -1)) != Logros.hoy(): datos["mis"]["con_ok"] = []; datos["mis"]["con_dia"] = Logros.hoy()
		if not g.con in datos["mis"]["con_ok"]:
			datos["mis"]["con_ok"].append(g.con)
			Logros.premio(datos, q[2], q[3]); Logros.suma(datos, "contratos")
			li.append("Contrato cumplido: %s. +%d de cera y %d chispas" % [q[0], q[2], q[3]])
		datos["sel"]["con"] = ""
	cera *= 1.0 + 0.04 * Largo.rango(datos)
	if g.modo != "calma": Largo.apunta(datos, g, gano, int(cera))
	for q: String in ex: li.push_front(q)
	datos["cera"] = int(datos["cera"]) + int(cera)
	Logros.suma(datos, "cera_t", int(cera))
	for c: String in Clases.ORDEN:
		if Clases.C[c].has("req") and Clases.abierta(datos, c) and not c in datos.get("vistas", []):
			if not datos.has("vistas"): datos["vistas"] = []
			datos["vistas"].append(c)
			li.append("Clase nueva: %s. Elígela en Personajes" % Clases.C[c]["n"])
	li.append_array(Game.Temporada.noche(datos, g, gano))
	Logros.revisa(datos)                # salen juntos en «Por cobrar»
	for q: Array in Game.Temporada.revisa(datos): li.append("%s. %s" % q)
	Data.save_store(datos)
	return {"cera": int(cera), "lineas": li.slice(0, 5)}

## Guarda la noche en marcha y el progreso. La llaman la pausa, el autoguardado y el sistema al minimizar
func guarda_noche() -> bool:
	if game != null and game.av != null: game.av.guarda(); return true
	if not Pausada.se_puede(game): return false
	Data.save_store(datos)
	return Pausada.guarda(self)

func continuar() -> void:
	var q: String = Pausada.retoma(self)
	if q != "": menu(); hud.avisa(q)
	else: game.aviso.emit("La noche sigue")

func _notification(q: int) -> void:
	if q in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_WM_GO_BACK_REQUEST]:
		if is_instance_valid(game): guarda_noche()
		if _sana < 1.5 and is_inside_tree(): _sana = 9.0; Arranque.sana()

func _process(d: float) -> void:
	_calidad(d)
	if _sana < 1.5:                    # el menú funciona: esta versión es buena
		_sana += d
		if _sana >= 1.5:
			var mala: String = Arranque.sana()
			if mala != "": hud.avisa("La versión %s no arrancaba y se ha quitado. Tu progreso está intacto." % mala)
	if game != null and not game.demo and not get_tree().paused:
		_aut += d
		if _aut > 20.0: _aut = 0.0; guarda_noche()
	if game and game.demo and not is_instance_valid(obra):
		giro += d * 0.12
		game.quieta = 0.0 if vista_pj > 0 else game.quieta + d      # en la portada se entretiene
		if game.hero.final <= 0: game.hero.hace = "" if game.quieta < 7.0 or fmod(game.quieta, 12.0) < 4.0 else ["laud", "sienta", "habla", "flauta", "baila", "tambor"][int(game.quieta / 12.0) % 6]
		game.cie.paso(d)
		nota -= d
		if game.hero.hace in ["laud", "flauta", "tambor"] and nota <= 0.0: nota = 1.0; sfx.play(game.hero.hace, 0.3); sfx.voces[(sfx.i + sfx.voces.size() - 1) % sfx.voces.size()].pitch_scale = 1.0
		game.hero.paso(d, 0.0, PI + 0.25 + giro_pj if vista_pj > 0 else PI - 0.45 + sin(giro * 2.0) * 0.25)
		cam.h_offset = 0.0; cam.v_offset = 0.0
		cam.position = Vector3(-1.5 + sin(giro) * 0.4, 2.1, 6.0)
		cam.look_at(Vector3(-1.5, 1.35, 0))
		if vista_pj > 0:
			var q := vista_pj == 2
			var a := cam.transform
			cam.position = Vector3(-0.8, 1.75, 2.9) if q else Vector3(-1.5, 1.5, 5.2)
			cam.look_at(Vector3(-0.8, 1.5, 0) if q else Vector3(-1.5, 0.95, 0))
			vis_a = vis_a.interpolate_with(cam.transform, minf(1.0, d * 9.0)) if vis_a != Transform3D.IDENTITY else a
			cam.transform = vis_a
		else: vis_a = Transform3D.IDENTITY
		game.luz.position = Vector3(0.6, 2.0, 1.2) if vista_pj == 0 else Vector3(2.0, 3.0, 3.0)
		game.luz.light_energy = 1.5 if vista_pj == 0 else 0.7
		for k in 6:
			world.focus(Vector3.ZERO, cam.position)
