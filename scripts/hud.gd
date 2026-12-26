class_name Hud
extends CanvasLayer
## Interfaz completa: menú, taller, actualizador, HUD de partida, controles táctiles, niveles y resultado

const Notas := preload("res://scripts/notas.gd")
const Dific := preload("res://scripts/dificultad.gd")
const TINTA := Color("141821")
const PAPEL := Color("f1e3c6")
const LLAMA := Color("ffb14a")
var main: Node3D
var g: Game
var f_tit: Font
var f_txt: Font
var raiz: Control
var panel: Control
var lienzo: Control
var stick_id := -99
var stick_o := Vector2.ZERO
var stick_p := Vector2.ZERO
var tactil := false
var mando := false         # el último botón vino de un mando
var telon: ColorRect
var filtro: ColorRect
var nums: Array = []
var banner := ""
var banner_t := 0.0
var banner_s := ""
var act := ""
var act_k := 0.0
var act_url := ""
var act_l: Label
var botines: Array = []
var suc := ["", "", 0.0]
var avisos: Array = []      # logros y misiones [título, texto, tiempo]
var poder_id := -99
var guar_id := -99
var golpe_id := -99
var corre_id := -99
const Bestias := preload("res://scripts/bestias.gd")
const Pausada := preload("res://scripts/pausada.gd")
const Cifras := preload("res://scripts/cifras.gd")

const Marco := preload("res://scripts/marco.gd")
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	tactil = OS.has_feature("mobile")
	f_tit = load("res://fonts/titulo.ttf")
	f_txt = load("res://fonts/texto.ttf")
	var th := Theme.new()
	th.default_font = f_txt
	th.default_font_size = 22
	th.set_color("font_color", "Label", PAPEL)
	for st: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		var s := Marco.caja(st)
		s.content_margin_left = 20; s.content_margin_right = 20
		th.set_stylebox(st, "Button", s)
	th.set_color("font_color", "Button", PAPEL)
	th.set_color("font_disabled_color", "Button", Color("6b7484"))
	raiz = Control.new()
	raiz.theme = th
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	lienzo = Control.new()
	lienzo.set_anchors_preset(Control.PRESET_FULL_RECT)
	lienzo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lienzo.draw.connect(_pintar)
	raiz.add_child(lienzo)
	Updater.status.connect(func(s: String): _act(s))
	Updater.progress.connect(func(a: int, b: int): act_k = float(a) / maxf(1, b))
	Updater.update_ready.connect(func(v: String, n: String):
		_act("Versión %s lista: %s" % [v, n])
		if g == null and en_menu: ver_menu())
	Updater.app_required.connect(func(u: String, _v: String): act_url = u)

func _act(s: String) -> void:
	act = s
	if is_instance_valid(act_l): act_l.text = s

# ---------- Piezas ----------
var en_menu := false
func _panel(velo := 0.0) -> Control:
	en_menu = false
	_enfoca.call_deferred()
	if is_instance_valid(panel): panel.queue_free()
	panel = Control.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(panel)
	if velo > 0.0:
		var c := ColorRect.new()
		c.color = Color(0.04, 0.05, 0.08, velo)
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		panel.add_child(c)
	else:
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return panel

## Con mando conectado, siempre hay un botón elegido
func _enfoca() -> void:
	if Input.get_connected_joypads().is_empty() or not is_instance_valid(panel): return
	var f := get_viewport().gui_get_focus_owner()
	if f != null and panel.is_ancestor_of(f): return
	for b: Button in panel.find_children("*", "Button", true, false):
		if not b.disabled and b.is_visible_in_tree(): b.grab_focus(); return

## Matrices de corrección (simula lo que no se ve y reparte la diferencia en lo que sí)
const FILTRO := """shader_type canvas_item;
uniform sampler2D pant : hint_screen_texture, filter_nearest;
uniform int tipo = 1;
void fragment(){
	vec3 c = texture(pant, SCREEN_UV).rgb;
	mat3 s = tipo == 1 ? mat3(vec3(0.567, 0.558, 0.0), vec3(0.433, 0.442, 0.242), vec3(0.0, 0.0, 0.758))
		: tipo == 2 ? mat3(vec3(0.625, 0.7, 0.0), vec3(0.375, 0.3, 0.3), vec3(0.0, 0.0, 0.7))
		: mat3(vec3(0.95, 0.0, 0.0), vec3(0.05, 0.433, 0.475), vec3(0.0, 0.567, 0.525));
	vec3 e = c - s * c;
	COLOR = vec4(clamp(c + (tipo == 3 ? vec3(e.r + 0.7 * e.b, e.g + 0.7 * e.b, 0.0) : vec3(0.0, 0.7 * e.r + e.g, 0.7 * e.r + e.b)), 0.0, 1.0), 1.0);
}"""
func color_filtro() -> void:
	var t := int(Data.aj["dalton"])
	if t == 0:
		if is_instance_valid(filtro): filtro.get_parent().queue_free()
		filtro = null
		return
	if not is_instance_valid(filtro):
		var ca := CanvasLayer.new(); ca.layer = 90
		add_child(ca)
		filtro = ColorRect.new()
		filtro.set_anchors_preset(Control.PRESET_FULL_RECT); filtro.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sh := Shader.new(); sh.code = FILTRO
		filtro.material = ShaderMaterial.new(); filtro.material.shader = sh
		ca.add_child(filtro)
	filtro.material.set_shader_parameter("tipo", t)

## Entrada a la zona: se abre desde negro con su nombre
func _telon(t: String, sub: String) -> void:
	if is_instance_valid(telon): telon.queue_free()
	telon = ColorRect.new()
	telon.color = Color("0a0c12"); telon.set_anchors_preset(Control.PRESET_FULL_RECT); telon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(telon)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_CENTER); v.grow_horizontal = Control.GROW_DIRECTION_BOTH; v.grow_vertical = Control.GROW_DIRECTION_BOTH
	telon.add_child(v)
	for q: Array in [[t, 60, LLAMA, true], [sub, 23, PAPEL, false]]:
		var l := _txt(q[0], q[1], q[2], q[3]); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	var tw := telon.create_tween()
	tw.tween_interval(0.7)
	tw.tween_property(telon, "modulate:a", 0.0, 0.7)
	tw.tween_callback(telon.queue_free)

func _txt(t: String, tam := 22, col := PAPEL, tit := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", roundi(tam * float(Data.aj["texto"])))
	l.add_theme_color_override("font_color", col)
	if tit: l.add_theme_font_override("font", f_tit)
	return l

func _bot(t: String, fn: Callable, w := 300.0, tam := 26) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(w, 58)
	b.add_theme_font_size_override("font_size", roundi(tam * (1.0 + 0.6 * (float(Data.aj["texto"]) - 1.0))))
	b.pressed.connect(func(): main.sfx.play("boton"); fn.call())
	return b

## Botón elegido
func encendido(b: Button) -> void:
	if not b.is_inside_tree():
		b.tree_entered.connect(encendido.bind(b), CONNECT_ONE_SHOT)
		return
	Marco.enciende(b)

func _caja(p: Control, centro: bool, sep := 14) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	if centro:
		var c := CenterContainer.new()
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		p.add_child(c); c.add_child(v)
	else:
		p.add_child(v)
	return v

# ---------- Menú ----------
var _pres := false
func ver_menu() -> void:
	g = null
	var real := get_tree().current_scene != null           # las pruebas entran sin escena y van directas
	if real and not _pres: _presenta()
	if not main.datos["creado"]:
		ver_personajes(true)
		return
	if real and Notas.toca(self): return
	var p := _panel()
	en_menu = true
	var v := _caja(p, false, 12)
	v.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	v.offset_left = 80
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var pj: Dictionary = Data.pj(main.datos)
	var ca := HBoxContainer.new()
	ca.add_theme_constant_override("separation", 18); v.add_child(ca)
	ca.add_child(_logo(156))
	var cv := VBoxContainer.new()
	cv.alignment = BoxContainer.ALIGNMENT_CENTER; ca.add_child(cv)
	cv.add_child(_txt("Vigilia del Farol", 56, LLAMA, true))
	cv.add_child(_txt("%s, %s%s" % [pj["nombre"], Clases.C[pj["clase"]]["n"], ". " + main.datos["titulo"] if main.datos["titulo"] != "" else ""], 24, Color(Clases.C[pj["clase"]]["col"])))
	var j := _bot("Salir a la noche", ver_mapa, 330, 30)
	var t := _bot("Taller", ver_taller, 330)
	var rf := _bot("Refugio del Alba", main.refugio, 330)
	var a := _bot("Ajustes y versión", ver_ajustes, 330)
	var e := _bot("Equipo", ver_equipo, 330)
	var pe := _bot("Personajes", ver_personajes, 330)
	var li: int = main.datos["mis"]["dia"].filter(func(x): return not x["ok"]).size()
	var po: int = Logros.Cobro.cuantos(main.datos)
	var lo := _bot("Misiones y logros%s" % (" (%d por cobrar)" % po if po > 0 else " (%d hoy)" % li if li > 0 else ""), ver_registro, 330, 23)
	var nt := _bot("Novedades de la %s" % Notas.ultima(), Notas.pinta.bind(self), 330, 23)
	var avb := _bot("Modo Aventura", func(): _seguro(main.aventura), 330)
	var cl_ := _bot("Construcción libre", main.construir, 330, 23)
	var bs := [j, avb, rf, cl_, pe, e, t, lo, a]
	if Notas.ultima() != "": bs.append(nt)
	if Updater.pending != "":
		bs.push_front(_bot("Actualizar a la %s" % Updater.pending, Updater.restart, 330))
	elif act_url.begins_with("https://"):
		bs.append(_bot("Hay versión nueva: bajarla", func(): OS.shell_open(act_url), 330, 22))
	var me: Dictionary = Pausada.lee()
	if not me.is_empty():                # noche a medias: lo primero que se ve
		var fi := HBoxContainer.new()
		fi.add_theme_constant_override("separation", 12)
		var co := _bot("Continuar: " + Pausada.resumen(me), main.continuar, 330, 24)
		co.custom_minimum_size.y = 52
		encendido(co)
		fi.add_child(co)
		v.add_child(fi)
		bs.erase(j)
		j.custom_minimum_size.y = 52
		fi.add_child(j)
	var de := bs.slice(3) if me.is_empty() else bs.slice(2)                         # lo de menos uso, en dos columnas: así cabe con el logo
	var gd := GridContainer.new(); gd.columns = 2
	gd.add_theme_constant_override("h_separation", 12); gd.add_theme_constant_override("v_separation", 12)
	for b: Button in bs:
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		b.custom_minimum_size.y = 52
		if b in de: gd.add_child(b)
		else: v.add_child(b)
	v.add_child(gd)
	var m: float = main.datos["mejor"]
	v.add_child(_txt("Mejor vigilia %d:%02d    Cera %d" % [int(m) / 60, int(m) % 60, main.datos["cera"]], 20, Color("b9c3d6")))
	j.grab_focus()

func _logo(t: float) -> TextureRect:
	var l := TextureRect.new()
	l.texture = load("res://iconos/logo.png")
	l.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; l.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	l.custom_minimum_size = Vector2(t, t); l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return l

## El logo al abrir el juego. Se salta con un toque
func _presenta() -> void:
	_pres = true
	if OS.get_name() == "Windows": DisplayServer.set_icon((load("res://iconos/logo.png") as Texture2D).get_image())
	var c := CanvasLayer.new(); c.layer = 90; add_child(c)
	var f := ColorRect.new(); f.color = Color("07080d"); f.set_anchors_preset(Control.PRESET_FULL_RECT); c.add_child(f)
	var l := _logo(100); l.set_anchors_preset(Control.PRESET_FULL_RECT); l.offset_top = 60; l.offset_bottom = -60; f.add_child(l)
	l.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 0.45); tw.tween_interval(1.3); tw.tween_property(f, "modulate:a", 0.0, 0.5); tw.tween_callback(c.queue_free)
	f.gui_input.connect(func(e): if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed: tw.kill(); c.queue_free())

## Aviso suelto, por encima de cualquier pantalla
func avisa(t: String) -> void:
	var c := PanelContainer.new()
	c.add_theme_stylebox_override("panel", Marco.caja("panel"))
	c.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	c.grow_horizontal = Control.GROW_DIRECTION_BOTH; c.grow_vertical = Control.GROW_DIRECTION_BEGIN
	c.offset_bottom = -26; c.offset_top = -26
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.z_index = 50
	c.add_child(_txt(t, 21))
	raiz.add_child(c)
	var tw := c.create_tween()
	tw.tween_interval(6.0); tw.tween_property(c, "modulate:a", 0.0, 0.6); tw.tween_callback(c.queue_free)

## Salir de nuevo con una noche a medias la pierde: se pregunta antes
func _seguro(fn: Callable) -> void:
	var d: Dictionary = Pausada.lee()
	if d.is_empty(): fn.call(); return
	var v := _caja(_panel(0.86), true, 16)
	v.add_child(_txt("Tienes una noche a medias", 46, LLAMA, true))
	v.add_child(_txt(Pausada.resumen(d), 24))
	v.add_child(_txt("Si sales a otra, esa se pierde. El equipo que ya cogiste es tuyo.", 21, Color("b9c3d6")))
	var b := _bot("Continuar esa noche", main.continuar, 420)
	encendido(b); v.add_child(b)
	v.add_child(_bot("Dejarla y salir a otra", func(): Pausada.borra(); fn.call(), 420))
	v.add_child(_bot("Volver", ver_mapa, 420))
	b.grab_focus.call_deferred()

func ver_personajes(estreno := false) -> void:
	var p := _panel()
	var e := Creador.new()
	e.hud = self; e.datos = main.datos; e.estreno = estreno
	p.add_child(e)

func ver_registro() -> void:
	var p := _panel(0.86)
	var e := Registro.new()
	e.hud = self; e.datos = main.datos
	p.add_child(e)

var _map_y := 0.0
var _gr                    # la rejilla de mapas, mientras está abierta
func _mapa_nuevo() -> void:
	if _gr == null or not is_instance_valid(_gr) or not _gr.is_visible_in_tree(): return
	if main.paq.estado == "": ver_mapa()
	else:
		for b in _gr.get_children(): b.queue_redraw()

func ver_mapa() -> void:
	var da: Dictionary = main.datos
	var sel: Dictionary = da["sel"]
	if not Zonas.abierta(da, da["zona"]): da["zona"] = "bosque"
	var omax := Dific.tope(da, da["zona"])
	sel["osc"] = clampi(int(sel["osc"]), 0, omax)
	Logros.renueva(da)
	if sel["con"] != "" and (not sel["con"] in Logros.contratos_hoy() or sel["con"] in da["mis"].get("con_ok", [])): sel["con"] = ""
	var h := HBoxContainer.new()
	_panel(0.84).add_child(h)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 36; h.offset_right = -36; h.offset_top = 12; h.offset_bottom = -14
	h.add_theme_constant_override("separation", 28)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	h.add_child(v)
	var ht := HBoxContainer.new(); v.add_child(ht)
	var tt := _txt("¿Adónde llevas la luz?", 46 if float(Data.aj["texto"]) <= 1.0 else 38, LLAMA, true); tt.size_flags_horizontal = Control.SIZE_EXPAND_FILL; ht.add_child(tt)
	var bd2 := _bot("A dos", ver_duo, 140, 24); bd2.custom_minimum_size.y = 48; bd2.size_flags_vertical = Control.SIZE_SHRINK_CENTER; ht.add_child(bd2)
	var bh2 := _bot("De hoy", ver_hoy, 170, 24); bh2.custom_minimum_size.y = 48; bh2.size_flags_vertical = Control.SIZE_SHRINK_CENTER; ht.add_child(bh2)
	var gr := GridContainer.new()
	gr.columns = 4
	gr.add_theme_constant_override("h_separation", 10); gr.add_theme_constant_override("v_separation", 10)
	# 1.713: la rejilla se desliza; tres filas y un trozo a la vista, para que se note que hay más
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size = Vector2(4 * 188 + 30 + 14, 450)
	sc.scroll_deadzone = 14
	v.add_child(sc); sc.add_child(gr)
	sc.get_v_scroll_bar().value_changed.connect(func(y: float): _map_y = y if is_instance_valid(sc) and sc.is_inside_tree() and sc.has_meta("ya") else _map_y)
	(func():
		if not is_instance_valid(sc): return
		sc.scroll_vertical = int(_map_y); sc.set_meta("ya", true)
		for b in gr.get_children(): if b.has_meta("sel"): sc.ensure_control_visible(b)).call_deferred()
	if not main.paq.cambio.is_connected(_mapa_nuevo): main.paq.cambio.connect(_mapa_nuevo)
	_gr = gr
	for id: String in Zonas.todas():
		var q: Dictionary = Zonas.Z[id]
		var ab := Zonas.abierta(da, id)
		var b := _bot("", func(): da["zona"] = id; ver_mapa(), 188)
		b.custom_minimum_size = Vector2(188, 132)
		b.disabled = not ab
		b.clip_contents = true
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		if id == da["zona"]: encendido(b); b.set_meta("sel", true)
		var tx: Texture2D = load("res://iconos/z_%s.jpg" % id)
		b.draw.connect(func():
			b.draw_texture_rect(tx, Rect2(4, 4, 180, 79), false, Color.WHITE if ab else Color(0.22, 0.24, 0.3))
			b.draw_string(f_txt, Vector2(9, 102), q["n"], HORIZONTAL_ALIGNMENT_LEFT, 174, 17, PAPEL if ab else Color("8a95a8"))
			var ve := int(da["zonas"].get(id, 0))
			var pie: String = "Jefe %d de 3, retos %d de 5" % [ve, da["retos"].get(id, []).size()] if ab else main.paq.estado if not Zonas.hay(id) and main.paq.estado != "" else Zonas.MAPAS[id][2] if Zonas.MAPAS.has(id) else "Vence 2 jefes de la anterior"
			b.draw_string(f_txt, Vector2(9, 122), pie, HORIZONTAL_ALIGNMENT_LEFT, 174, 13, PAPEL if ab else Color("8a95a8"))
			for i in 4: if i in Dific.hechas(da, id): b.draw_circle(Vector2(176 - (3 - i) * 13, 13), 5.0, Color(Dific.COL[i])))
		gr.add_child(b)
	var ca: int = Game.Historia.cap(da)
	if ca < Game.Historia.CAPS.size():
		var qc: Array = Game.Historia.CAPS[ca]
		var bh := _bot("Historia, capítulo %d\n%s\n%s" % [ca + 1, qc[0], qc[5]], _seguro.bind(main.jugar_cap.bind(ca)), 188, 16)
		bh.custom_minimum_size = Vector2(188, 132)
		bh.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bh.add_theme_color_override("font_color", LLAMA)
		bh.mouse_filter = Control.MOUSE_FILTER_PASS
		gr.add_child(bh); gr.move_child(bh, 0)
	v.add_child(_txt("Retos: %s" % Zonas.Z[da["zona"]]["n"], 21, LLAMA))
	var re: Array = da["retos"].get(da["zona"], [])
	var gg := GridContainer.new()
	gg.columns = 2
	gg.add_theme_constant_override("h_separation", 22)
	v.add_child(gg)
	for q: Array in Logros.RETOS: gg.add_child(_txt(("Hecho: " if q[0] in re else "") + q[1], 17, Color("8df08a") if q[0] in re else Color("b9c3d6")))
	# derecha: modo, oscuridad, contrato
	var d := VBoxContainer.new()
	d.custom_minimum_size.x = 400
	d.add_theme_constant_override("separation", 7 if float(Data.aj["texto"]) <= 1.0 else 3)
	h.add_child(d)
	var gm := GridContainer.new(); gm.columns = 2
	gm.add_theme_constant_override("h_separation", 6); gm.add_theme_constant_override("v_separation", 6)
	d.add_child(gm)
	for m: String in Logros.MODOS:
		var b := _bot(Logros.MODOS[m][0], func(): sel["modo"] = m; ver_mapa(), 197, 19 if float(Data.aj["texto"]) <= 1.0 else 15)
		b.clip_text = true
		b.custom_minimum_size.y = 44 if float(Data.aj["texto"]) <= 1.0 else 38
		if m == "final" and int(da.get("cap", 0)) < Game.Historia.CAPS.size(): b.disabled = true
		if m == sel["modo"]: encendido(b)
		gm.add_child(b)
	_parrafo(d, Logros.MODOS[sel["modo"]][1], 18, Color("b9c3d6"))
	if sel["modo"] == "mina":
		var en: Array = Game.Minas.entradas(da)
		if not int(sel.get("piso", 1)) in en: sel["piso"] = 1
		var pm := HBoxContainer.new()
		d.add_child(pm)
		var lm := _txt("Empezar en el piso %d" % sel.get("piso", 1), 22, LLAMA)
		lm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pm.add_child(lm)
		var ix: int = en.find(int(sel.get("piso", 1)))
		for k: int in [-1, 1]:
			var b := _bot("-" if k < 0 else "+", func(): sel["piso"] = en[ix + k]; ver_mapa(), 60, 26)
			b.custom_minimum_size.y = 44
			b.disabled = ix + k < 0 or ix + k >= en.size()
			pm.add_child(b)
	var fd := HBoxContainer.new()
	fd.add_theme_constant_override("separation", 6); d.add_child(fd)
	var dva: int = Dific.de(int(sel["osc"]))
	for i in 4:
		var b := _bot(Dific.N[i], func(): sel["osc"] = Dific.OSC[i]; ver_mapa(), 95, 16 if float(Data.aj["texto"]) <= 1.0 else 13)
		b.custom_minimum_size.y = 46
		b.clip_text = true
		b.disabled = not Dific.abierta(da, da["zona"], i) or sel["modo"] == "calma"
		b.add_theme_color_override("font_color", Color(Dific.COL[i]))
		fd.add_child(b)
		if i == dva and sel["modo"] != "calma": encendido(b); b.remove_theme_color_override("font_color")
		for q: String in ["normal", "hover", "pressed", "disabled", "focus"]:          # sin tanto margen, para que quepa el nombre
			var sb := b.get_theme_stylebox(q).duplicate(); sb.content_margin_left = 3; sb.content_margin_right = 3; b.add_theme_stylebox_override(q, sb)
	var o := HBoxContainer.new()
	d.add_child(o)
	var l := _txt("Oscuridad %d" % sel["osc"], 22)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.add_child(l)
	for k: int in [-1, 1]:
		var b := _bot("-" if k < 0 else "+", func(): sel["osc"] = int(sel["osc"]) + k; ver_mapa(), 60, 26)
		b.custom_minimum_size.y = 44
		b.disabled = int(sel["osc"]) + k < 0 or int(sel["osc"]) + k > omax or sel["modo"] == "calma"
		o.add_child(b)
	var cie := ""
	for i in [2, 3]: if cie == "" and not Dific.abierta(da, da["zona"], i): cie = " %s se abre venciendo a 2 jefes en %s." % [Dific.N[i], Dific.N[i - 1]]
	_parrafo(d, "%s%s%s" % [Dific.TXT[dva], " Cera +%d %%." % (20 * int(sel["osc"])) if int(sel["osc"]) > 0 else "", cie], 16, Color("b9c3d6"))
	d.add_child(_txt("Contrato de hoy", 20, LLAMA))
	for c: String in Logros.contratos_hoy():
		var q: Array = Logros.CON[c]
		var ok: bool = c in da["mis"].get("con_ok", [])
		var b := _bot("%s  %s" % [q[1], "Cumplido" if ok else "+%d" % q[2]], func(): sel["con"] = "" if sel["con"] == c else c; ver_mapa(), 400, 16)
		b.custom_minimum_size.y = 38
		b.disabled = ok or sel["modo"] == "calma"
		b.clip_text = true
		if c == sel["con"] and sel["modo"] != "calma": encendido(b)
		d.add_child(b)
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	d.add_child(sp)
	var f := HBoxContainer.new()
	f.add_theme_constant_override("separation", 10)
	d.add_child(f)
	f.add_child(_bot("Volver", ver_menu, 120, 22))
	var ir := _bot("Salir a la noche", func(): Data.save_store(da); _seguro(main.jugar), 270, 26)
	encendido(ir)
	f.add_child(ir)
	ir.grab_focus.call_deferred()

const Hoy := preload("res://scripts/hoy.gd")
func ver_duo() -> void:
	var h: Control = preload("res://scripts/a_dos.gd").new(); h.hud = self; h.datos = main.datos
	_panel(0.86).add_child(h)

var esperando := false
func espera(t: String) -> void:
	if g == null or g.acabado: return
	esperando = true; get_tree().paused = true; soltar()
	var v := _caja(_panel(0.45), true, 16)
	v.add_child(_txt(t, 44, LLAMA, true))
func fin_espera() -> void:
	if not esperando and (g == null or g.cli == null or not g.eligiendo): return
	esperando = false
	if g != null: g.eligiendo = false
	if is_instance_valid(panel): panel.queue_free()
	get_tree().paused = false
func cartas_red(ops: Array) -> void:
	if g == null or g.acabado or ops.is_empty(): return
	esperando = false; get_tree().paused = true; soltar(); main.sfx.play("nivel"); _cartas(ops)

func ver_temp() -> void:
	var h: Control = preload("res://scripts/ver_temp.gd").new(); h.hud = self; h.datos = main.datos
	_panel(0.88).add_child(h)

func ver_hoy() -> void:
	var h: Control = Hoy.new(); h.hud = self; h.datos = main.datos
	_panel(0.86).add_child(h)

func _parrafo(v: Control, t: String, tam: int, col: Color) -> void:
	var l := _txt(t, tam, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 400
	v.add_child(l)

func ver_equipo() -> void:
	var p := _panel(0.86)
	var e := Equipo.new()
	e.hud = self
	e.datos = main.datos
	e.volver = ver_menu if g == null else func():
		panel.queue_free()
		get_tree().paused = false
		ver_pausa()
	p.add_child(e)

func ver_tecnicas(volver: Callable) -> void:
	var h: Control = preload("res://scripts/ver_tecnicas.gd").new(); h.hud = self; h.datos = main.datos; h.volver = volver
	_panel(0.9).add_child(h)

const Taller := preload("res://scripts/taller.gd")
func ver_taller() -> void:
	var p := _panel(0.78)
	var t := Taller.new()
	t.hud = self; t.d = main.datos
	p.add_child(t)

const Ajustes := preload("res://scripts/ajustes.gd")
const Editor := preload("res://scripts/editor_hud.gd")

func _a_pausa() -> void:
	panel.queue_free()
	get_tree().paused = false
	ver_pausa()

func ver_ajustes() -> void:
	var p := _panel(0.86)
	var e := Ajustes.new()
	e.hud = self
	e.volver = ver_menu if g == null else _a_pausa
	p.add_child(e)

func ver_editor() -> void:
	var p := _panel(0.86)
	var e := Editor.new()
	e.hud = self
	e.volver = ver_ajustes
	p.add_child(e)

# ---------- Partida ----------
## Un solo anuncio a la vez: el mismo nombre se funde en uno y lo demás espera su turno
var cola := []
func anuncia(t: String, sub: String, grande: bool) -> void:
	if t == "": return
	if banner_t > 0.6 and banner == t:
		if sub != "": banner_s = sub; banner_t = maxf(banner_t, 3.5)
		return
	if suc[2] > 0.6 and suc[0] == t:
		if sub != "": suc[1] = sub
		if grande: banner = t; banner_s = suc[1]; banner_t = 3.5; suc[2] = 0.0
		return
	for q: Array in cola:
		if q[0] == t:
			if sub != "": q[1] = sub
			q[2] = q[2] or grande
			return
	cola.append([t, sub, grande])
	if cola.size() > 4: cola.pop_front()
	_turno()
func _turno() -> void:
	if banner_t > 0.0 or suc[2] > 0.0 or cola.is_empty(): return
	var q: Array = cola.pop_front()
	var du := 2.0 if cola.size() > 1 else 3.5
	if q[2]: banner = q[0]; banner_s = q[1]; banner_t = du
	else: suc = [q[0], q[1], du + 0.8]

func conectar(x: Game) -> void:
	if is_instance_valid(panel): panel.queue_free()
	g = x
	nums.clear(); botines.clear(); stick_id = -99; banner_t = 0.0
	g.subir_nivel.connect(ver_nivel)
	g.fin.connect(ver_fin)
	cola.clear()
	g.aviso.connect(func(s: String): anuncia(s, "", true))
	if g.modo == "ruina": _telon(g.Ruinas.R[g.zona][0], "Siete salas y una llave")
	elif g.modo == "final": _telon("El Taller de Vidrio", "Aquí se hizo tu farol.")
	elif g.modo == "aventura": _telon(g.z["n"], "Día %d, %s" % [int(g.av.d["dia"]), g.av.reloj()])
	elif g.modo == "refugio": _telon("Refugio del Alba", "Donde siempre amanece.")
	elif g.modo == "mina": _telon(g.Minas.VETA[g.Minas.tramo(g.piso)][1], "Piso %d de la Mina Honda" % g.piso)
	else: _telon(g.z["n"], g.z["d"])
	avisos.clear(); poder_id = -99; guar_id = -99; corre_id = -99
	g.logro.connect(func(a: String, b: String): avisos.append([a, b, 5.0]); main.sfx.play("campana", 1.0))
	g.siguiente.connect(main.siguiente)
	suc = ["", "", 0.0]
	g.suceso.connect(func(a: String, b: String): anuncia(a, b, false))
	g.botin.connect(func(it: Dictionary): botines.append([it, 4.0]))
	g.numero.connect(func(p: Vector3, s: String, c: Color):
		if nums.size() < 60 and Data.aj["numeros"]: nums.append([p + Vector3(randf_range(-0.3, 0.3), 0, 0), s, c, 0.0]))

func ver_nivel() -> void:
	var ops := g.opciones()
	if ops.is_empty():
		g.curar(20.0)
		return
	get_tree().paused = true
	soltar()
	main.sfx.play("nivel")
	_cartas(ops)

func _elegida() -> void:
	g.eligiendo = false
	if g.duo != null and g.duo.dentro: g.duo.cambia()
	panel.queue_free()
	get_tree().paused = false

## Tres mejoras. Abajo: barajar, saltar y desterrar
func _cartas(ops: Array) -> void:
	g.eligiendo = true
	var listo := Time.get_ticks_msec() + 350        # el dedo que venía jugando no elige sin querer
	var est := {"quita": false, "va": null}
	var v := _caja(_panel(0.62), true, 16)
	var tt := _txt("Nivel %d" % g.niv if g.duo == null else "Elige %s" % (g.duo.nombre if g.duo.dentro and g.cli == null else Data.pj(main.datos)["nombre"]), 56, LLAMA if g.duo == null or not g.duo.dentro else Color(g.duo.COL), true)
	tt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tt)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 22)
	v.add_child(h)
	for id: String in ops:
		var m: Dictionary = Data.MEJORAS[id]
		var n := g.lv(id)
		var b := _bot("", func(): pass, 320)
		b.pressed.connect(func():
			if Time.get_ticks_msec() < listo: return
			if est["quita"]:
				if m.has("sobra"): tt.text = "Esa no se puede desterrar"; return
				g.destierra(id)
				_cartas(_unicas(ops.filter(func(x): return x != id) + g.opciones(ops)))
				return
			if Data.aj["confirma"] and tactil and est["va"] != id:
				est["va"] = id
				tt.text = "Toca otra vez para elegirla"
				for c in h.get_children(): c.modulate = Color.WHITE if c == b else Color(0.6, 0.6, 0.65)
				return
			g.elegir(id)
			_elegida())
		b.custom_minimum_size = Vector2(320, 372)
		if m.has("evo"): encendido(b)
		var c := VBoxContainer.new()
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.offset_left = 22; c.offset_right = -22; c.offset_top = 16; c.offset_bottom = -16
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ic := Control.new()
		ic.custom_minimum_size = Vector2(0, 88)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.draw.connect(func(): icono(ic, id, Vector2(ic.size.x / 2, 44), 38.0))
		c.add_child(ic)
		var nm := _txt(m["n"], 28, LLAMA)
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		c.add_child(nm)
		c.add_child(_txt("Evolución" if m.has("evo") else "Hechizo nuevo" if m.has("mag") and n == 0 else "Nueva, de %s" % Clases.C[m["cl"]]["n"] if m.has("cl") and n == 0 else "Nueva" if n == 0 else "Nivel %d → %d" % [n, n + 1], 20, Color("8fe6ff")))
		var de := _txt(m["d"] if n == 0 else m["s"], 21)
		de.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		c.add_child(de)
		var hu := Control.new()
		hu.size_flags_vertical = Control.SIZE_EXPAND_FILL; hu.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(hu)
		for q: Array in Cifras.lineas(g, id):
			var fi := HBoxContainer.new()
			fi.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var l1 := _txt(q[0], 18, Color("b9c3d6"))
			l1.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l1.clip_text = true
			fi.add_child(l1)
			fi.add_child(_txt(q[1] + " → " + q[2] if q[1] != "" else q[2], 19, Color("8df08a")))
			c.add_child(fi)
		b.add_child(c)
		h.add_child(b)
	var ab := HBoxContainer.new()
	ab.alignment = BoxContainer.ALIGNMENT_CENTER
	ab.add_theme_constant_override("separation", 14)
	v.add_child(ab)
	var ba := _bot("Barajar (%d)" % g.barajas, func(): if Time.get_ticks_msec() >= listo: _cartas(g.baraja(ops)), 230, 21)
	ba.disabled = g.barajas <= 0
	var sa := _bot("Saltar y curarte (%d)" % g.saltos, func(): if Time.get_ticks_msec() >= listo: g.salta_mejora(); _elegida(), 300, 21)
	sa.disabled = g.saltos <= 0
	var qu := _bot("Desterrar (%d)" % g.destierros, func(): pass, 230, 21)
	qu.disabled = g.destierros <= 0
	qu.pressed.connect(func():
		est["quita"] = not est["quita"]; est["va"] = null
		tt.text = "¿Cuál no quieres ver más esta noche?" if est["quita"] else "Nivel %d" % g.niv
		qu.text = "No, dejarlo" if est["quita"] else "Desterrar (%d)" % g.destierros
		for c in h.get_children(): c.modulate = Color(1.0, 0.72, 0.68) if est["quita"] else Color.WHITE)
	for b: Button in [ba, sa, qu]:
		b.custom_minimum_size.y = 52
		ab.add_child(b)
	(h.get_child(0) as Button).grab_focus.call_deferred()

func _unicas(l: Array) -> Array:
	var o := []
	for x: String in l: if not x in o and o.size() < 3: o.append(x)
	return o

## De dónde sale tu daño: barras de mayor a menor
func _reparto(tope: int) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	v.custom_minimum_size.x = 470
	var l := Cifras.reparto(g)
	var tot := 0.0
	for q: Array in l: tot += q[2]
	if not g.dolor.is_empty():                       # y lo que te lo devolvió
		var ks: Array = g.dolor.keys(); ks.sort_custom(func(a, b): return g.dolor[a] > g.dolor[b])
		var no := func(k: String) -> String: return Zonas.ESP[k][0] if Zonas.ESP.has(k) else "Otros" if k == "" else k.left(1).to_upper() + k.substr(1)
		_parrafo(v, "Lo que más te hirió: " + ", ".join(ks.slice(0, 3).map(func(k): return "%s (%d)" % [no.call(k), roundi(g.dolor[k])])), 18, Color("ffb0a0"))
	v.add_child(_txt("Tu daño esta noche", 28, LLAMA, true))
	if l.is_empty():
		v.add_child(_txt("Todavía no has golpeado nada.", 20, Color("b9c3d6")))
		return v
	v.add_child(_txt("%s en total, %s por segundo, %d %% de críticos" % [Cifras.corto(tot), Cifras.corto(tot / maxf(1.0, g.t + g.t_ant)), roundi(100.0 * g.criticos / maxf(1.0, g.golpes))], 19, Color("b9c3d6")))
	if l.size() > tope:
		var re := ["Lo demás", "", 0.0, 0.0]
		for q: Array in l.slice(tope - 1): re[2] += q[2]; re[3] += q[3]
		l = l.slice(0, tope - 1); l.append(re)
	for q: Array in l:
		var f := Control.new()
		f.custom_minimum_size = Vector2(470, 36)
		f.draw.connect(func():
			f.draw_rect(Rect2(40, 27, 430, 6), Color("1d2430"))
			f.draw_rect(Rect2(40, 27, 430.0 * q[3] / maxf(0.001, l[0][3]), 6), LLAMA)
			if q[1] != "": icono(f, q[1], Vector2(17, 18), 13.0)
			f.draw_string(f_txt, Vector2(40, 21), q[0], HORIZONTAL_ALIGNMENT_LEFT, 260, 19, PAPEL)
			f.draw_string(f_txt, Vector2(290, 21), "%s   %d %%" % [Cifras.corto(q[2]), roundi(q[3] * 100.0)], HORIZONTAL_ALIGNMENT_RIGHT, 180, 19, PAPEL))
		v.add_child(f)
	return v

func ver_mundo() -> void:
	if g == null or g.av == null or get_tree().paused or g.av.hoja != null: return
	get_tree().paused = true; soltar(); g.av.pide = false
	g.av.ver_mapa(func(): panel.queue_free(); get_tree().paused = false)

func ver_pausa() -> void:
	if g == null or g.acabado or get_tree().paused: return
	get_tree().paused = true
	soltar()
	var no: bool = g.modo == "refugio"
	var gu: bool = main.guarda_noche()
	var fuera := _caja(_panel(0.8), true)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 60)
	fuera.add_child(h)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	h.add_child(v)
	v.add_child(_txt("En pausa", 60, LLAMA, true))
	v.add_child(_bot("Seguir", func(): panel.queue_free(); get_tree().paused = false))
	if g.av != null:
		v.add_child(_bot("Mapa", func(): g.av.ver_mapa(_a_pausa)))
		var mb := _bot("Golpe: %s" % ("a mano" if g.av.manual else "solo"), func(): pass)
		mb.pressed.connect(func(): g.av.manual = not g.av.manual; Data.aj["av_auto"] = not g.av.manual; Data.save_store(main.datos); mb.text = "Golpe: %s" % ("a mano" if g.av.manual else "solo"))
		v.add_child(mb)
	v.add_child(_bot("Equipo", ver_equipo))
	v.add_child(_bot("Ajustes", ver_ajustes))
	if no: v.add_child(_bot("Volver al menú", func(): main.guardar_partida(false); main.menu()))
	else:
		var gs := _bot("Guardar y salir", func(): if main.guarda_noche(): main.menu())
		gs.disabled = not gu
		v.add_child(gs)
		if g.av != null: return
		var ab := _bot("Abandonar", func(): pass)
		ab.pressed.connect(func():
			if ab.text == "Abandonar": ab.text = "¿Terminar la noche? Sí"; return
			main.guardar_partida(false); main.menu())
		v.add_child(ab)
		var de := VBoxContainer.new()
		de.add_theme_constant_override("separation", 10)
		h.add_child(de)
		de.add_child(_reparto(8))
		if g.ret.amu != "": de.add_child(_txt("%s: %s" % [g.ret.AMU[g.ret.amu][0], g.ret.AMU[g.ret.amu][1]], 17, Color("c8a0ff")))
		for k: String in g.ret.mald: de.add_child(_txt("Maldición, %s: %s." % [g.ret.MAL[k][0].to_lower(), g.ret.MAL[k][1]], 17, Color("ff9ac0")))

func ver_fin(gano: bool) -> void:
	soltar()
	var q: Dictionary = main.guardar_partida(gano)
	main.sfx.play("nivel" if gano else "campana")
	await get_tree().create_timer(2.2).timeout
	if g == null or not g.acabado: return
	if g.cap_ok:
		var ca: Array = g.Historia.CAPS[g.cap]
		g.cap_ok = false
		ver_escena(ca[0], ca[7], func(): _fin(gano, q))
		return
	if gano and g.modo == "final":
		ver_escena("El día", g.Final.SALIDA, func(): _fin(gano, q))
		return
	_fin(gano, q)

func _fin(gano: bool, q: Dictionary) -> void:
	var fuera := _caja(_panel(0.78), true)
	var hh := HBoxContainer.new()
	hh.add_theme_constant_override("separation", 60)
	fuera.add_child(hh)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	hh.add_child(v)
	hh.add_child(_reparto(10))
	v.add_child(_txt({"jefes": "Seis señores caídos", "viaje": "Fin del viaje", "ruina": "Ruina vencida", "mina": "De vuelta arriba", "final": "Es de día"}.get(g.modo, "Llegó el alba") if gano else "La llama se apagó", 70, LLAMA, true))
	var tt := int(g.t + g.t_ant)
	v.add_child(_txt("Aguantaste %d:%02d y venciste a %d criaturas." % [tt / 60, tt % 60, g.bajas], 24))
	v.add_child(_txt("Cera ganada: %d" % q["cera"], 24))
	var pc: bool = Logros.Cobro.cuantos(main.datos) > 0
	for x: String in q["lineas"].slice(0, 3 if pc else 5): v.add_child(_txt(x, 21, Color("8df08a")))
	if pc:
		var otra := []
		v.add_child(Logros.Cobro.boton(self, main.datos, func(): if not otra.is_empty(): otra[0].grab_focus()))
		(func(): for b: Node in v.get_children(): if b is Button: otra.append(b); break).call_deferred()
	if g.av_vuelta: v.add_child(_bot("Volver a la aventura", main.aventura))
	else: v.add_child(_bot("Otra vigilia", main.repite))
	v.add_child(_bot("Cambiar de zona o modo", func(): main.menu(); ver_mapa(), 300, 21))
	v.add_child(_bot("Volver al menú", main.menu))

# ---------- Controles ----------
func soltar() -> void:
	stick_id = -99
	if g: g.mover = Vector2.ZERO

## Sitio de cada pieza del HUD: por defecto, más lo que hayas movido en el editor
func pieza(id: String) -> Dictionary:
	var s := lienzo.size
	var q: Array = {"esquiva": [s - Vector2(120, 120), 66.0], "tisana": [s - Vector2(275, 95), 52.0], "fulgor": [s - Vector2(100, 275), 52.0],
		"golpe": [s - Vector2(252, 226), 56.0], "poder": [s - Vector2(388, 204), 52.0], "salto": [s - Vector2(92, 402), 48.0], "guardia": [s - Vector2(512, 128), 50.0], "bolsa": [s - Vector2(516, 246), 42.0], "cambia": [s - Vector2(590, 205), 27.0], "monta": [s - Vector2(306, 330), 42.0], "camara": [Vector2(s.x - 122, 51), 26.0], "art1": [s - Vector2(392, 80), 44.0], "art2": [s - Vector2(262, 226), 44.0], "art3": [s - Vector2(196, 366), 44.0], "pausa": [Vector2(s.x - 51, 51), 30.0],
		"mapa": [Vector2(s.x - 150, 190), 72.0], "auto": [Vector2(s.x - 262, 128), 32.0], "vida": [Vector2(180, 85), 70.0], "reloj": [Vector2(s.x / 2, 52), 46.0], "palanca": [Vector2(170, s.y - 170), 82.0]}[id]
	if id == "art2" and g != null and g.av != null and g.av.manual: q = [s - Vector2(412, 316), 44.0]       # ahí va el botón de golpe
	var d: Dictionary = Data.diseno().get(id, {"x": 0.0, "y": 0.0, "s": 1.0, "a": 1.0, "o": false})
	var p: Vector2 = q[0] + Vector2(d["x"], d["y"])
	if Data.aj["zurdo"] and id not in ["vida", "reloj", "pausa", "camara", "mapa", "auto"]: p.x = s.x - p.x
	return {"p": p, "r": q[1] * float(d["s"]), "s": float(d["s"]), "a": float(d["a"]), "o": bool(d["o"]), "d": Vector2(d["x"], d["y"])}

func botones() -> Array:
	var l := []
	for id: String in ["golpe", "esquiva", "tisana", "fulgor", "poder", "salto", "guardia", "art1", "art2", "art3", "bolsa", "cambia", "monta"]:
		if id == "golpe" and (g == null or g.av == null or not g.av.manual): continue
		if g != null and g.cli != null and id in ["bolsa", "cambia", "monta"]: continue
		if g != null and id == "monta" and (g.mon == null or g.mon.id == "" or g.rui != null): continue
		if g != null and g.con_b != null and (id == "bolsa" and g.con_b.elegido() == "" or id == "cambia" and g.con_b.hay().size() < 2): continue
		var e := pieza(id)
		if not e["o"]: l.append([e["p"], e["r"], id, e["a"]])
	return l

const VISTAS := ["Normal", "Lejana", "Desde arriba", "Isométrica", "Al hombro", "A ras de suelo"]
func otra_vista() -> void:
	Data.aj["vista"] = (int(Data.aj["vista"]) + 1) % VISTAS.size()
	Data.save_store(main.datos)
	g.aviso.emit("Cámara: " + VISTAS[Data.aj["vista"]])

func otro_auto() -> void:
	Data.aj["au_on"] = not Data.aj["au_on"]
	Data.save_store(main.datos)
	main.sfx.play("boton")
	g.au.di("AUTO encendido" if Data.aj["au_on"] else "AUTO apagado")

func _usar(id: String) -> void:
	match id:
		"esquiva": g.esquivar()
		"tisana": g.tisana()
		"fulgor": g.fulgor()
		"salto": g.saltar()
		"bolsa": if g.con_b != null: g.con_b.usa()
		"monta": if g.mon != null: g.mon.usa()
		"cambia": if g.con_b != null: g.con_b.cambia()
		"art1": g.artefacto(0)
		"art2": g.artefacto(1)
		"art3": g.artefacto(2)

func _unhandled_input(ev: InputEvent) -> void:
	if g == null or g.acabado or get_tree().paused: return
	if g.duo != null and g.duo.entrada(ev): return
	if ev is InputEventScreenTouch:
		tactil = true
		var p: Vector2 = ev.position
		if ev.pressed:
			var pz := pieza("pausa")
			if p.distance_to(pz["p"]) < maxf(44.0, pz["r"] * 1.35):
				ver_pausa()
				return
			pz = pieza("camara")
			if not pz["o"] and p.distance_to(pz["p"]) < pz["r"] * 1.3:
				otra_vista()
				return
			if g.av != null and not pieza("mapa")["o"] and p.distance_to(pieza("mapa")["p"]) < pieza("mapa")["r"]:
				ver_mundo()
				return
			pz = pieza("auto")
			if not pz["o"] and g.modo != "refugio" and p.distance_to(pz["p"]) < pz["r"] * 1.25:
				otro_auto()
				return
			for b: Array in botones():
				if p.distance_to(b[0]) < b[1] * 1.2:
					if b[2] == "poder":
						g.poder_ini(); poder_id = ev.index
						return
					if b[2] == "golpe":
						g.av.pide = true; golpe_id = ev.index
						return
					if b[2] == "guardia":
						g.cubrir(true); guar_id = ev.index
						return
					if b[2] == "esquiva": corre_id = ev.index
					_usar(b[2])
					return
			var fr := p.x / lienzo.size.x
			if (fr > 0.4 if Data.aj["zurdo"] else fr < 0.6) and stick_id == -99:
				var pa := pieza("palanca")
				if Data.aj["fijo"] and p.distance_to(pa["p"]) > pa["r"] * 1.8: return
				stick_id = ev.index; stick_o = pa["p"] if Data.aj["fijo"] else p; stick_p = p
		else:
			if ev.index == stick_id: stick_id = -99
			if ev.index == golpe_id:
				golpe_id = -99
				if g.av != null: g.av.pide = false
			if ev.index == poder_id: poder_id = -99; g.poder_fin()
			if ev.index == guar_id: guar_id = -99; g.cubrir(false)
			if ev.index == corre_id: corre_id = -99; g.corre = false
	elif ev is InputEventScreenDrag and ev.index == stick_id:
		stick_p = ev.position
		var lar: float = 90.0 * float(Data.aj["palanca"])
		if not Data.aj["fijo"] and stick_o.distance_to(stick_p) > lar:
			stick_o = stick_p + (stick_o - stick_p).limit_length(lar)
	elif ev is InputEventKey and ev.physical_keycode == KEY_R and not ev.echo:
		tactil = false
		if ev.pressed: g.poder_ini()
		else: g.poder_fin()
	elif ev is InputEventKey and ev.physical_keycode == KEY_C and not ev.echo:
		tactil = false
		g.cubrir(ev.pressed)
	elif ev is InputEventJoypadMotion and ev.axis == JOY_AXIS_TRIGGER_LEFT:
		g.cubrir(ev.axis_value > 0.5)
	elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not tactil and g.av != null: g.av.pide = ev.pressed
	elif ev is InputEventKey and ev.physical_keycode == KEY_J and g.av != null: g.av.pide = ev.pressed
	elif ev is InputEventJoypadButton and ev.button_index == JOY_BUTTON_RIGHT_SHOULDER and g.av != null and g.av.manual: mando = true; g.av.pide = ev.pressed
	elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_RIGHT:
		if ev.pressed: g.poder_ini()
		else: g.poder_fin()
	elif ev is InputEventJoypadMotion and ev.axis == JOY_AXIS_TRIGGER_RIGHT:
		if ev.axis_value > 0.5: g.poder_ini()
		elif ev.axis_value < 0.3: g.poder_fin()
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		tactil = false; mando = false
		match ev.physical_keycode:
			KEY_SPACE: g.esquivar()
			KEY_E: g.tisana()
			KEY_F: g.saltar()
			KEY_G: if g.con_b != null: g.con_b.usa()
			KEY_V: otra_vista()
			KEY_M: if g.av != null: ver_mundo()
			KEY_B: otro_auto()
			KEY_H: if g.mon != null: g.mon.usa()
			KEY_T: if g.con_b != null: g.con_b.cambia()
			KEY_Q: g.fulgor()
			KEY_1: g.artefacto(0)
			KEY_2: g.artefacto(1)
			KEY_3: g.artefacto(2)
			KEY_ESCAPE, KEY_P: ver_pausa()
	elif ev is InputEventJoypadButton and ev.pressed:
		tactil = false; mando = true
		match ev.button_index:
			JOY_BUTTON_A: g.esquivar()
			JOY_BUTTON_X: g.tisana()
			JOY_BUTTON_RIGHT_STICK, JOY_BUTTON_DPAD_UP: g.saltar()
			JOY_BUTTON_Y: g.fulgor()
			JOY_BUTTON_DPAD_RIGHT: if g.con_b != null: g.con_b.usa()
			JOY_BUTTON_BACK: otra_vista()
			JOY_BUTTON_LEFT_STICK: otro_auto()
			JOY_BUTTON_DPAD_DOWN: if g.mon != null: g.mon.usa()
			JOY_BUTTON_DPAD_LEFT: if g.av != null and g.av.manual: g.artefacto(1)
			else: g.con_b.cambia()
			JOY_BUTTON_LEFT_SHOULDER: g.artefacto(0)
			JOY_BUTTON_RIGHT_SHOULDER: g.artefacto(1)
			JOY_BUTTON_B: g.artefacto(2)
			JOY_BUTTON_START: ver_pausa()

func _notification(q: int) -> void:
	if q in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_GO_BACK_REQUEST]:
		ver_pausa()

func _process(d: float) -> void:
	if g and not g.acabado and not get_tree().paused:
		var m := Vector2.ZERO
		if stick_id != -99:
			m = (stick_p - stick_o) / (70.0 * float(Data.aj["palanca"]))
			if m.length() < float(Data.aj["muerta"]): m = Vector2.ZERO
		else:
			var fle: bool = g.duo == null or g.duo.remoto          # a dos en la misma pantalla, las flechas son de la otra
			m.x = float(Input.is_physical_key_pressed(KEY_D) or fle and Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or fle and Input.is_physical_key_pressed(KEY_LEFT))
			m.y = float(Input.is_physical_key_pressed(KEY_S) or fle and Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or fle and Input.is_physical_key_pressed(KEY_UP))
			var dv: int = 0
			if not fle and g.duo.disp == 0: dv = 1
			var j := Vector2(Input.get_joy_axis(dv, JOY_AXIS_LEFT_X), Input.get_joy_axis(dv, JOY_AXIS_LEFT_Y))
			if j.length() > 0.2: m = j
		if not main.has_meta("bot"):
			if int(Data.aj["vista"]) >= 4:         # al hombro: ir de lado o la palanca derecha giran la cámara
				var gi := m.x * 0.9 + Input.get_joy_axis(0, JOY_AXIS_RIGHT_X) * 2.6 if absf(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)) > 0.2 else m.x * 0.9
				gi += 2.2 * (float(Input.is_physical_key_pressed(KEY_X)) - float(Input.is_physical_key_pressed(KEY_Z)))
				g.giro_c = wrapf(g.giro_c - gi * d, -PI, PI)
			g.mover = m.limit_length(1.0).rotated(-g.giro_c)
			# mantener Esquivar (o Mayús) = correr
			var co: bool = corre_id != -99 or Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_A) and (g.duo == null or g.duo.disp != 0)
			g.corre = co and g.esq <= 0.0 and g.agu > (2.0 if g.corre else 15.0) and m.length() > 0.15
		for x: Array in nums: x[3] += d
		nums = nums.filter(func(x): return x[3] < 0.7)
		banner_t -= d
		suc[2] -= d
		_turno()
		for x: Array in botines: x[1] -= d
		botines = botines.filter(func(x): return x[1] > 0.0)
		if not avisos.is_empty():
			avisos[0][2] -= d * (1.0 if avisos.size() < 3 else 2.0)
			if avisos[0][2] <= 0.0: avisos.pop_front()
	lienzo.queue_redraw()

# ---------- Dibujo del HUD ----------
func _t(p: Vector2, s: String, tam: int, col := PAPEL, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, tit := false) -> void:
	var f := f_tit if tit else f_txt
	tam = roundi(tam * (1.0 + 0.7 * (float(Data.aj["texto"]) - 1.0)))
	lienzo.draw_string_outline(f, p, s, al, w, tam, maxi(4, tam / 5), Color(TINTA, 0.85))
	lienzo.draw_string(f, p, s, al, w, tam, col)

func _barra(r: Rect2, k: float, col: Color) -> void:
	var v := Vector2(r.size.x * clampf(k, 0, 1), r.size.y)
	var g3 := r.grow(3)
	# marco de píxel: esquinas comidas y filo claro
	lienzo.draw_rect(Rect2(g3.position + Vector2(3, 0), g3.size - Vector2(6, 0)), Color("0a0d14"))
	lienzo.draw_rect(Rect2(g3.position + Vector2(0, 3), g3.size - Vector2(0, 6)), Color("0a0d14"))
	lienzo.draw_rect(r, Color("1d2430"))
	lienzo.draw_rect(Rect2(r.position, v), col)
	if r.size.y > 8.0:
		lienzo.draw_rect(Rect2(r.position, Vector2(v.x, 3)), col.lightened(0.35))
		lienzo.draw_rect(Rect2(r.position + Vector2(0, r.size.y - 3), Vector2(v.x, 3)), col.darkened(0.3))
		if v.x > 4.0: lienzo.draw_rect(Rect2(r.position + Vector2(v.x - 3, 0), Vector2(3, r.size.y)), col.lightened(0.5))
		lienzo.draw_rect(Rect2(g3.position + Vector2(3, -3), Vector2(g3.size.x - 6, 3)), Color("7a5a30"))
		lienzo.draw_rect(Rect2(g3.position + Vector2(3, g3.size.y), Vector2(g3.size.x - 6, 3)), Color("7a5a30"))
		lienzo.draw_rect(Rect2(g3.position + Vector2(-3, 3), Vector2(3, g3.size.y - 6)), Color("7a5a30"))
		lienzo.draw_rect(Rect2(g3.position + Vector2(g3.size.x, 3), Vector2(3, g3.size.y - 6)), Color("7a5a30"))

var _cajas := {}
func _marco(r: Rect2, al := 1.0) -> void:
	if not _cajas.has("p"): _cajas["p"] = Marco.caja("panel")
	_cajas["p"].modulate_color = Color(1, 1, 1, al)
	lienzo.draw_style_box(_cajas["p"], r)

func _marcadores(s: Vector2) -> void:
	_barra(Rect2(0, 0, s.x, 9), float(g.xp) / g.xp_sig(), LLAMA)
	var pv := pieza("vida")
	lienzo.draw_set_transform(pv["d"] + Vector2(30, 36) * (1.0 - pv["s"]), 0.0, Vector2.ONE * (pv["s"] if not pv["o"] else 0.001))
	_barra(Rect2(30, 36, 300, 24), g.hp / g.mhp, Color("d8475a"))
	_t(Vector2(38, 56), "%d / %d" % [mini(ceili(g.hp), int(g.mhp)), int(g.mhp)], 20)
	_barra(Rect2(30, 62, 220, 7), g.agu / 100.0, Color("8df08a") if g.rota <= 0.0 else Color("8a95a8"))
	_t(Vector2(30, 98), "Nivel %d" % g.niv, 24)
	_t(Vector2(130, 98), "%d vencidas" % g.bajas, 24, Color("b9c3d6"))
	var i := 0
	for id: String in g.niveles:
		var c := Vector2(48 + (i % 7) * 44, 130 + (i / 7) * 46)
		icono(lienzo, id, c, 15.0)
		_t(c + Vector2(8, 20), str(g.niveles[id]), 16)
		i += 1
	if g.duo != null:
		var q2: Dictionary = g.duo.B; var y2 := 216.0
		_barra(Rect2(30, y2, 240, 18), q2["hp"] / q2["mhp"], Color(g.duo.COL))
		_t(Vector2(36, y2 + 15), g.duo.nombre if g.duo.en_pie(1) else "En el suelo: ve con ella", 17)
		_barra(Rect2(30, y2 + 22, 170, 5), q2["ful"], LLAMA)
		var i2 := 0
		for id: String in q2["niveles"]: icono(lienzo, id, Vector2(42 + i2 * 30, y2 + 46), 10.0); i2 += 1
		var pd: Vector2 = g.duo.p(1); var p3 := Vector3(pd.x, 2.5 + g.duo.B["base_y"], pd.y)
		if not main.cam.is_position_behind(p3):
			var pe: Vector2 = main.cam.unproject_position(p3)
			var fu2: bool = not Rect2(Vector2.ZERO, s).grow(-20).has_point(pe); pe = pe.clamp(Vector2(60, 60), s - Vector2(60, 60))
			_t(pe - Vector2(90, 0), g.duo.nombre, 24 if fu2 else 18, Color(g.duo.COL), HORIZONTAL_ALIGNMENT_CENTER, 180)
		if not g.duo.en_pie(0): _t(Vector2(s.x / 2 - 260, s.y * 0.62), "Has caído. Aguanta: te pueden levantar" if g.duo.ayuda[0] <= 0.0 else "Te están levantando", 26, Color("ffb0a0"), HORIZONTAL_ALIGNMENT_CENTER, 520)
	if g.pel != null and g.pel.tipo in ["frio", "aire"]:
		_barra(Rect2(30, 74, 300, 5), g.pel.frio if g.pel.tipo == "frio" else 1.0 - g.pel.frio, Color("8fd0ff"))
	var pr := pieza("reloj")
	lienzo.draw_set_transform(pr["d"] + Vector2(s.x / 2, 30) * (1.0 - pr["s"]), 0.0, Vector2.ONE * (pr["s"] if not pr["o"] else 0.001))
	var q := maxf(0, g.dur - g.t) if g.dur < 1e8 else g.t
	var pie := "para el alba"
	if g.av != null: q = floorf(g.av.hora())
	match g.modo:
		"sinfin": pie = "noche sin fin"
		"jefes" when g.esp == "duelo": pie = "señor del día"
		"jefes": pie = "señor %d de 6" % clampi(g.asalto, 1, 6)
		"viaje": pie = "%s, zona %d de %d" % [g.z["n"], g.etapa + 1, g.rutas.size()] if q > 0.0 else "vence al jefe para seguir"
		"mina": pie = "%s, piso %d de %d" % [g.Minas.VETA[g.Minas.tramo(g.piso)][1], g.piso, g.Minas.HONDO]
		"final": pie = "forma %d de 3" % mini(3, g.rui.va + 1) if g.rui != null else ""
		"calma": pie = "paseo tranquilo"
		"aventura": pie = "%s, nivel %d. Día %d" % [g.z["n"], g.av.nivel_z(g.zona), int(g.av.d["dia"])]
		"ruina": pie = "%s, sala %d de 7" % [g.Ruinas.R[g.zona][0], mini(7, g.rui.act + 1)] if g.rui != null and g.rui.act < 7 else "Cámara del tesoro"
	if g.cap >= 0 and not g.cap_ok: pie = "%s  %d %%" % [g.Historia.CAPS[g.cap][5], int(100.0 * minf(1.0, g.Historia.lleva(g)))]
	if g.osc > 0: pie += ", " + Dific.N[Dific.de(g.osc)].to_lower() + (" +%d" % (g.osc - Dific.OSC[Dific.de(g.osc)]) if g.osc > Dific.OSC[Dific.de(g.osc)] else "")
	_t(Vector2(s.x / 2 - 150, 60), "%d:%02d" % [int(q) / 60, int(q) % 60], 46, PAPEL, HORIZONTAL_ALIGNMENT_CENTER, 300, true)
	_t(Vector2(s.x / 2 - 200, 84), pie, 18, Color("b9c3d6"), HORIZONTAL_ALIGNMENT_CENTER, 400)
	if g.noc != null:
		var ho: String = "%s%s" % [g.noc.hora() + ", " if g.av == null else "", "luna roja" if g.noc.roja > 0.0 else g.noc.LUNAS[g.noc.luna][0].to_lower()]
		if g.noc.tiempo != "claro": ho += ", " + g.noc.TIEMPOS[g.noc.tiempo][0].to_lower()
		_t(Vector2(s.x / 2 - 250, 104), ho, 17, Color("ff8a7a") if g.noc.roja > 0.0 else Color("9fb4d8"), HORIZONTAL_ALIGNMENT_CENTER, 500)

func _pintar() -> void:
	if g == null: return
	var s := lienzo.size
	for x: Array in nums:
		if get_tree().paused: break
		if g.cam.is_position_behind(x[0]): continue
		var p := g.cam.unproject_position(x[0] + Vector3(0, x[3] * 1.4, 0))
		_t(p - Vector2(40, 0), x[1], 24 if x[2] == Color.WHITE else 32, Color(x[2], 1.0 - x[3] / 0.7), HORIZONTAL_ALIGNMENT_CENTER, 80)
	# estados sobre las criaturas cercanas: punto de color con lo que le queda
	var ne := 0
	for e in g.en:
		if ne >= 36: break
		var li := []
		for q: Array in Bestias.ESTADOS:
			var v = e.get(q[0])
			var k: float = (v[1] / 3.0 if v is Array else v / 2.5)
			if v is Array and v[0] <= 0.0 or k <= 0.0: continue
			li.append([q[1], clampf(v[0] if q[0] == "fri" else k, 0.1, 1.0)])
		if li.is_empty() or e.p.distance_squared_to(g.pos) > 110.0: continue
		var p3 := Vector3(e.p.x, 1.7 * e.esc + e.r + (1.2 if e.b["papel"] in ["mole", "jefe"] else 0.0), e.p.y)
		if g.cam.is_position_behind(p3): continue
		var p := g.cam.unproject_position(p3) - Vector2((mini(4, li.size()) - 1) * 7.5, 0)
		for q: Array in li.slice(0, 4):
			lienzo.draw_circle(p, 6.5, Color(TINTA, 0.8))
			lienzo.draw_circle(p, 3.2, Color(q[0]))
			lienzo.draw_arc(p, 5.2, -PI / 2, -PI / 2 + TAU * q[1], 14, Color(q[0]), 2.0)
			p.x += 15.0
		ne += 1
	for q: Array in g.ret.aros:          # nombre de su atributo, para saber a qué te enfrentas
		var e = q[0]
		if e.hp <= 0.0 or e.b.has("menor") or e.p.distance_squared_to(g.pos) > 90.0: continue
		var p3 := Vector3(e.p.x, e.y + 1.05 * e.esc + 0.4, e.p.y)
		if g.cam.is_position_behind(p3): continue
		_t(g.cam.unproject_position(p3) - Vector2(70, 0), g.ret.ATR[e.atr[0]][0], 17, Color(g.ret.ATR[e.atr[0]][2]), HORIZONTAL_ALIGNMENT_CENTER, 140)
	if g.modo == "refugio":
		var rf: Dictionary = g.Refugio.de(main.datos)
		_t(Vector2(30, 46), "Refugio del Alba", 30, LLAMA, HORIZONTAL_ALIGNMENT_LEFT, 400, true)
		_t(Vector2(30, 74), "%d albas.  Cera %d" % [int(rf["albas"]), int(main.datos["cera"])], 20, Color("b9c3d6"))
		if rf["plato"] != "": _t(Vector2(30, 100), "Para la noche: %s" % g.Refugio.Rec.PLATOS[rf["plato"]][0], 20, PAPEL)
	else: _marcadores(s)
	lienzo.draw_set_transform(Vector2.ZERO)
	if Data.aj["ver_fps"]: _t(Vector2(s.x - 190, 40), "%d FPS" % Engine.get_frames_per_second(), 20, Color("8df08a"), HORIZONTAL_ALIGNMENT_RIGHT, 100)
	var yb := 142.0
	for e in [g.jefe, g.menor]:
		if e != null and e.hp > 0.0:
			var an: float = 260.0 if e == g.jefe else 190.0
			_barra(Rect2(s.x / 2 - an, yb, an * 2, 16 if e == g.jefe else 11), e.hp / e.mhp, Color("ff8a3d") if e == g.jefe else Color("c48aff"))
			if not (banner_t > 0.0 and banner == e.titulo): _t(Vector2(s.x / 2 - 260, yb - 8), e.titulo, 24 if e == g.jefe else 20, PAPEL, HORIZONTAL_ALIGNMENT_CENTER, 520)
			yb += 46.0
	_mapa()
	if g.modo != "refugio":
		var pa := pieza("auto")
		if not pa["o"]:
			var on: bool = Data.aj["au_on"]
			lienzo.draw_circle(pa["p"], pa["r"], Color(LLAMA if on else TINTA, (0.92 if on else 0.62) * pa["a"]))
			lienzo.draw_arc(pa["p"], pa["r"] - 3, 0, TAU, 40, Color(TINTA if on else PAPEL, 0.6 * pa["a"]), 2.5, true)
			lienzo.draw_string(f_txt, pa["p"] + Vector2(-pa["r"], 6.0 * pa["s"]), "AUTO", HORIZONTAL_ALIGNMENT_CENTER, pa["r"] * 2.0, roundi(17 * pa["s"]), Color(TINTA if on else PAPEL, pa["a"]))
			if not tactil: _t(pa["p"] + Vector2(-60, pa["r"] + 16), "L3" if mando else "B", 17, PAPEL, HORIZONTAL_ALIGNMENT_CENTER, 120)
		if g.au.dice_t > 0.0: _t(Vector2(0, s.y - 34), g.au.dice, 22, Color(PAPEL, minf(1.0, g.au.dice_t)), HORIZONTAL_ALIGNMENT_CENTER, s.x)
	_suceso(s, yb)
	if g.mal != null:
		var xm: float = s.x / 2.0 - 90.0 * g.mal.l.size()
		for k: String in g.mal.l:
			var q: Array = g.mal.M[k]
			lienzo.draw_rect(Rect2(xm + 4, s.y - 92, 172, 30), Color(TINTA, 0.8)); lienzo.draw_rect(Rect2(xm + 4, s.y - 65, 172.0 * clampf(float(g.mal.l[k]) / float(q[3]), 0.0, 1.0), 3), Color(q[2]))
			_t(Vector2(xm + 4, s.y - 71), q[0], 18, Color(q[2]), HORIZONTAL_ALIGNMENT_CENTER, 172); xm += 180.0
	if banner_t > 0.0 and not get_tree().paused and not g.acabado:
		var yt := maxf(s.y * 0.34, yb + 105.0)
		_t(Vector2(0, yt), banner, 72, Color(LLAMA, minf(1, banner_t)), HORIZONTAL_ALIGNMENT_CENTER, s.x, true)
		if banner_s != "": _t(Vector2(0, yt + 38), banner_s, 24, Color(PAPEL, minf(1, banner_t)), HORIZONTAL_ALIGNMENT_CENTER, s.x)
	for q2 in botines.size():
		var it: Dictionary = botines[q2][0]
		var y := 230.0 + q2 * 74
		var al := minf(1.0, botines[q2][1])
		lienzo.draw_rect(Rect2(24, y, 330, 64), Color(TINTA, 0.8 * al))
		lienzo.draw_rect(Rect2(24, y, 6, 64), Color(Items.color(it), al))
		icono_obj(lienzo, it, Rect2(38, y + 6, 52, 52))
		_t(Vector2(102, y + 28), Items.nombre(it), 23, Color(Items.color(it), al))
		_t(Vector2(102, y + 53), "%s, poder %d" % [Items.rareza(it), int(it["p"])], 18, Color(PAPEL, al))
	if not avisos.is_empty():
		var x: Array = avisos[0]
		var al := minf(1.0, minf(x[2], (5.0 - x[2]) * 4.0 + 0.05))
		var ax := s.x - 160.0 - 350.0
		_marco(Rect2(ax, 12, 350, 66), al)
		_t(Vector2(ax + 18, 42), x[0], 20, Color(LLAMA, al), HORIZONTAL_ALIGNMENT_LEFT, 318)
		_t(Vector2(ax + 18, 67), x[1], 16, Color(PAPEL, al), HORIZONTAL_ALIGNMENT_LEFT, 318)
	if tactil:
		var pz := pieza("pausa")
		lienzo.draw_circle(pz["p"], pz["r"], Color(TINTA, 0.6 * pz["a"]))
		for k: float in [-7.0, 7.0]:
			lienzo.draw_rect(Rect2(pz["p"] + Vector2(k - 3.5, -12) * pz["s"], Vector2(7, 24) * pz["s"]), Color(PAPEL, pz["a"]))
		pz = pieza("camara")
		if not pz["o"]:
			var e: float = pz["s"]
			lienzo.draw_circle(pz["p"], pz["r"], Color(TINTA, 0.6 * pz["a"]))
			lienzo.draw_rect(Rect2(pz["p"] + Vector2(-13, -8) * e, Vector2(18, 16) * e), Color(PAPEL, pz["a"]))
			lienzo.draw_colored_polygon(PackedVector2Array([pz["p"] + Vector2(6, -1) * e, pz["p"] + Vector2(14, -8) * e, pz["p"] + Vector2(14, 8) * e, pz["p"] + Vector2(6, 1) * e]), Color(PAPEL, pz["a"]))
		if Data.aj["fijo"] and stick_id == -99:
			var pa := pieza("palanca")
			lienzo.draw_arc(pa["p"], pa["r"], 0, TAU, 48, Color(PAPEL, 0.25 * pa["a"]), 3, true)
	if stick_id != -99:
		var rp: float = 82.0 * float(Data.aj["palanca"])
		lienzo.draw_circle(stick_o, rp, Color(TINTA, 0.35))
		lienzo.draw_arc(stick_o, rp, 0, TAU, 48, Color(PAPEL, 0.4), 3, true)
		lienzo.draw_circle(stick_o + (stick_p - stick_o).limit_length(rp * 0.85), rp * 0.41, Color(PAPEL, 0.6))
	for b: Array in botones():
		var c: Vector2 = b[0]
		var r: float = b[1]
		var ai := int(str(b[2]).right(1)) - 1 if str(b[2]).begins_with("art") else -1
		if ai >= 0 and g.eq.get(b[2]) == null: continue
		var k: float = 1.0 - g.acd[ai] / g.amax[ai] if ai >= 0 else {"golpe": 1.0, "bolsa": 1.0, "monta": g.mon.lista() if g.mon != null else 1.0, "cambia": 1.0, "esquiva": minf(1.0 - g.esq_cd / 0.75, g.agu / 30.0), "salto": 1.0 if g.alto > 0.0 else g.agu / 14.0, "guardia": 0.0 if g.rota > 0.0 else g.agu / 25.0, "tisana": 1.0 - g.tis_cd / g.tis_max, "fulgor": g.ful, "poder": 1.0 - g.pcd / g.pmax}[b[2]]
		var op: float = b[3]
		lienzo.draw_circle(c, r, Color(TINTA, 0.62 * op))
		if b[2] == "poder" and g.carga >= 0.0: lienzo.draw_circle(c, r * minf(1.0, g.carga), Color(LLAMA, 0.55 * op))
		if b[2] == "monta" and g.mon.va: lienzo.draw_arc(c, r + 5, -PI / 2, -PI / 2 + TAU * clampf(g.mon.hp / (float(g.mon.q[5]) * (1.0 + 0.04 * g.niv)), 0.0, 1.0), 40, Color("8df08a"), 5, true)
		if b[2] == "guardia" and g.guardia or b[2] == "salto" and g.planea or b[2] == "esquiva" and g.corre: lienzo.draw_circle(c, r, Color(LLAMA, 0.4 * op))
		if b[2] == "fulgor" and g.ult_t > 0.0: lienzo.draw_circle(c, r, Color(LLAMA, 0.3 * op))
		var tx: Texture2D = Items.icono(g.eq[b[2]]) if ai >= 0 else Items.icono(g.eq["arma"]) if b[2] == "golpe" else Items.dibujo(g.Consumo.CONS[g.con_b.elegido()][2]) if b[2] == "bolsa" else Items.dibujo("m_" + g.mon.id) if b[2] == "monta" else null
		if tx != null: lienzo.draw_texture_rect(tx, Rect2(c - Vector2.ONE * r * 0.62, Vector2.ONE * r * 1.24), false, Color(1, 1, 1, (1.0 if k >= 1.0 else 0.45) * op))
		elif b[2] == "cambia":
			lienzo.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.3, -0.45) * r, c + Vector2(0.45, 0) * r, c + Vector2(-0.3, 0.45) * r]), Color(PAPEL, op))
		else: icono(lienzo, g.eq[b[2]]["b"] if ai >= 0 else "farol" if b[2] == "golpe" else ("tec_" + g.tec.c if g.tec.c != "" else "pod_" + g.cl) if b[2] == "poder" else "ult_" + g.cl if b[2] == "fulgor" else b[2], c, r * 0.54, (1.0 if k >= 1.0 else 0.4) * op)
		lienzo.draw_arc(c, r - 4, -PI / 2, -PI / 2 + TAU * clampf(k, 0, 1), 48, Color(LLAMA, op) if k >= 1.0 else Color(PAPEL, 0.6 * op), 5, true)
		if b[2] == "bolsa": _t(c + Vector2(r * 0.35, r * 0.9), str(int(g.Consumo.bolsa(g.datos).get(g.con_b.elegido(), 0))), 21, PAPEL)
		if Data.aj["rotulos"] and tactil:          # nombre corto debajo: qué es cada botón
			var no: String = Items.nombre(g.eq[b[2]]) if ai >= 0 else (g.Tecnicas.T[g.tec.c][0] if g.tec.c != "" else Clases.C[g.cl]["pod"][0]) if b[2] == "poder" else Clases.C[g.cl]["ult"][0] if b[2] == "fulgor" else {"golpe": "Golpe", "esquiva": "Esquivar", "tisana": "Tisana", "salto": "Saltar", "guardia": "Cubrirse", "monta": "Montura"}.get(b[2], "")
			_t(c + Vector2(-70, r + 5), no, 14, Color(PAPEL, op), HORIZONTAL_ALIGNMENT_CENTER, 140)
		if not tactil:
			_t(c + Vector2(-40, r + 6), {"golpe": "Clic, J", "bolsa": "G", "monta": "H", "cambia": "T", "esquiva": "Espacio", "tisana": "E", "fulgor": "Q", "poder": "R", "salto": "F", "guardia": "C", "art1": "1", "art2": "2", "art3": "3"}[b[2]] if not mando else {"bolsa": "Derecha", "monta": "Abajo", "cambia": "Izq.", "esquiva": "A", "tisana": "X", "fulgor": "Y", "poder": "RT", "salto": "Arriba", "guardia": "LT", "art1": "LB", "art2": "RB", "art3": "B"}[b[2]], 20, PAPEL, HORIZONTAL_ALIGNMENT_CENTER, 80)

## Suceso en marcha: qué hacer, cuánto queda y hacia dónde
func _suceso(s: Vector2, y: float) -> void:
	var gh: bool = g.gui != null and Data.aj["guia"]           # con el halo, las flechas van en el suelo
	var gu: Dictionary = g.gui.q if gh else g.av.guia() if g.av != null else {}
	if not gu.is_empty() and gu["t"] != "" and (g.noc == null or g.noc.s.is_empty()):
		_t(Vector2(s.x / 2 - 260, y), gu["t"] + ("  %d m" % int(g.pos.distance_to(gu["p"])) if gu["p"] != Vector2.INF else ""), 20, Color("ffe0a0"), HORIZONTAL_ALIGNMENT_CENTER, 520)
		if not gh and gu["p"] != Vector2.INF: _flecha(s, gu["p"])
	if g.modo == "ruina" and g.rui != null: _plano_ruina(s)
	if not gh and g.modo == "mina" and g.rui != null and g.rui.meta() != Vector2.INF: _flecha(s, g.rui.meta())
	if g.mon != null and not g.mon.rodeo.is_empty():
		var ro: Dictionary = g.mon.rodeo
		var ud: Vector2 = (ro["d"] as Vector2).rotated(g.giro_c)
		var cc := s / 2 + Vector2(0, 20) + ud * 140
		var col := Color("8df08a") if g.mover.length() > 0.3 and g.mover.normalized().dot(ro["d"]) > 0.7 else LLAMA
		lienzo.draw_colored_polygon(PackedVector2Array([cc + ud * 60, cc + ud.orthogonal() * 40 - ud * 5, cc + ud.orthogonal() * 16 - ud * 5, cc + ud.orthogonal() * 16 - ud * 55, cc - ud.orthogonal() * 16 - ud * 55, cc - ud.orthogonal() * 16 - ud * 5, cc - ud.orthogonal() * 40 - ud * 5]), Color(col, 0.9))
		_barra(Rect2(s.x / 2 - 150, s.y * 0.72, 300, 16), ro["q"], col)
		_t(Vector2(s.x / 2 - 200, s.y * 0.72 - 10), "Lleva la palanca hacia la flecha", 22, PAPEL, HORIZONTAL_ALIGNMENT_CENTER, 400)
	var q: Dictionary = g.noc.s if g.noc != null else {}
	if suc[2] > 0.0:
		var al: float = minf(1.0, suc[2])
		var an := 520.0
		_marco(Rect2(s.x / 2 - an / 2, y - 8, an, 66), al)
		_t(Vector2(s.x / 2 - an / 2, y + 20), suc[0], 24, Color(LLAMA, al), HORIZONTAL_ALIGNMENT_CENTER, an, true)
		_t(Vector2(s.x / 2 - an / 2, y + 45), suc[1], 18, Color(PAPEL, al), HORIZONTAL_ALIGNMENT_CENTER, an)
	elif not q.is_empty():
		_t(Vector2(s.x / 2 - 260, y + 14), "%s  %d s" % [q.get("nom", g.noc.SUCESOS[q["k"]][0]) + (", " + q["nom2"] if q.has("nom2") else "") + (": " + g.ret.MAL[q["mal"]][1] if q.get("mal", "") != "" else ""), ceili(q["t"])], 20, PAPEL, HORIZONTAL_ALIGNMENT_CENTER, 520)
		_barra(Rect2(s.x / 2 - 110, y + 22, 220, 7), clampf(q["q"], 0.0, 1.0), LLAMA)
	elif g.noc != null and not g.noc.bend.is_empty():
		_t(Vector2(s.x / 2 - 260, y + 14), "%s  %d s" % [g.noc.bend["n"], ceili(g.noc.bend["t"])], 18, Color("ffe0a0"), HORIZONTAL_ALIGNMENT_CENTER, 520)
	if not gh and not g.ret.ras.is_empty() and int(g.ret.ras["i"]) < 3: _flecha(s, g.ret.ras["p"])
	if q.is_empty() or q["k"] in ["cerco", "estrellas", "meteoros"]: return
	if not gh: _flecha(s, q["p"])

## Minimapa: tú en el centro; señores, cofres, sucesos y piedras. Lo que cae fuera se queda en el borde
const ALC := 34.0
func _mapa() -> void:
	if not Data.aj["mapa"] or g.modo in ["ruina", "refugio"]: return
	var e := pieza("mapa")
	if e["o"]: return
	var c: Vector2 = e["p"]; var r: float = e["r"]; var a: float = e["a"]
	lienzo.draw_circle(c, r, Color(TINTA, 0.62 * a))
	lienzo.draw_arc(c, r, 0, TAU, 48, Color(PAPEL, 0.45 * a), 2.0, true)
	var k := r / ALC
	if g.world.mapa != null:                       # los muros, en el plano
		var pp := PackedVector2Array(); var uu := PackedVector2Array()
		for i in 32:
			var v := Vector2.from_angle(TAU * i / 32.0)
			pp.append(c + v * r * 0.98); uu.append(g.world.mapa.uv(g.pos + v.rotated(-g.giro_c) * ALC * 0.98))
		lienzo.draw_colored_polygon(pp, Color(1, 1, 1, a), uu, g.world.mapa.plano())
	var n := 0
	for x in g.en:
		if n >= 150: break
		if x.hp <= 0.0 or x == g.jefe or x == g.menor: continue
		var v: Vector2 = (x.p - g.pos).rotated(g.giro_c)
		if v.length_squared() > ALC * ALC * 0.9: continue
		var gr: float = 2.6 if x.esc > 1.3 or x.b["papel"] == "mole" else 1.3
		lienzo.draw_rect(Rect2(c + v * k - Vector2(gr, gr), Vector2(gr, gr) * 2.0), Color("ffd76a" if x.esc > 1.3 else "e0606a", 0.85 * a))
		n += 1
	if g.con_b != null:
		for q: Dictionary in g.con_b.vetas:
			var v: Vector2 = (q["p"] - g.pos).rotated(g.giro_c)
			if v.length() < ALC * 0.93: lienzo.draw_rect(Rect2(c + v * k - Vector2(1.5, 1.5), Vector2(3, 3)), Color("7fd0a0", 0.8 * a))
	for x: Array in g.extras: _marca(c, r, k, x[1], Color(Items.color(x[3]) if x[2] == "equipo" else Color("ffb0b0") if x[2] == "frasco" else Color("ffd76a"), a), 4.0, x[2] != "frasco")
	if g.av != null: for q: Dictionary in g.av.sit: if q["p"].distance_to(g.pos) < 90.0: _marca(c, r, k, q["p"], Color(Color({"aldea": "ffd76a", "senor": "c48aff", "campo": "ff7a5a", "ruina": "8fe6ff", "mina": "ffb060"}[q["k"]]), a), 5.0, g.av.d["cam_vis"].has(q["i"]))
	if g.masc != null and g.masc.salvaje.has("mm"): _marca(c, r, k, g.masc.salvaje["p"], Color("8df08a", a), 4.0, true)
	if g.noc != null and not g.noc.s.is_empty() and g.noc.s["k"] not in ["cerco", "estrellas", "meteoros"]: _marca(c, r, k, g.noc.s["p"], Color("8fe6ff", a), 5.0, true)
	if g.modo == "mina" and g.rui != null and g.rui.meta() != Vector2.INF: _marca(c, r, k, g.rui.meta(), Color("8fe6ff", a), 5.0, true)
	if not g.ret.ras.is_empty(): _marca(c, r, k, g.ret.ras["p"], Color("ffe08a", a), 5.0, true)
	for q: Array in g.ret.aros: if q[0].hp > 0.0 and not q[0].b.has("menor"): _marca(c, r, k, q[0].p, Color(Color(g.ret.ATR[q[0].atr[0]][2]), a), 3.5, false)
	for x in g.en: if x.b.has("eterna"): _marca(c, r, k, x.p, Color(1, 1, 1, a), 6.0, true)
	if g.menor != null and g.menor.hp > 0.0: _marca(c, r, k, g.menor.p, Color("c48aff", a), 5.5, true)
	if g.jefe != null and g.jefe.hp > 0.0: _marca(c, r, k, g.jefe.p, Color("ff8a3d", a), 7.0, true)
	var u: Vector2 = g.mira.rotated(g.giro_c).normalized()
	lienzo.draw_colored_polygon(PackedVector2Array([c + u * 7.0, c - u * 4.0 + u.orthogonal() * 4.5, c - u * 4.0 - u.orthogonal() * 4.5]), Color(PAPEL, a))

func _marca(c: Vector2, r: float, k: float, p: Vector2, col: Color, t: float, borde: bool) -> void:
	var v: Vector2 = (p - g.pos).rotated(g.giro_c) * k
	if v.length() > r - t:
		if not borde or v.length() > r * 3.0: return
		v = v.limit_length(r - 1.0); t *= 0.8
	lienzo.draw_circle(c + v, t + 1.5, Color(TINTA, col.a))
	lienzo.draw_circle(c + v, t, col)

func _flecha(s: Vector2, me: Vector2) -> void:
	var v: Vector2 = (me - g.pos).rotated(g.giro_c)
	if v.length() < 6.0: return
	var c := s / 2 + v.normalized() * minf(s.y * 0.36, 60.0 + v.length() * 16.0)
	var u := v.normalized()
	lienzo.draw_colored_polygon(PackedVector2Array([c + u * 22, c + u.orthogonal() * 13 - u * 8, c - u.orthogonal() * 13 - u * 8]), Color(LLAMA, 0.9))
	_t(c - u * 26 + Vector2(-40, 7), "%d m" % int(v.length()), 17, PAPEL, HORIZONTAL_ALIGNMENT_CENTER, 80)

## Plano de la ruina: salas vistas, la tuya y las que quedan
func _plano_ruina(s: Vector2) -> void:
	var r = g.rui
	var o := Vector2(s.x - 150, 190)
	var ce := Vector2.ZERO
	for q: Dictionary in r.salas: ce += Vector2(q["k"]) / r.salas.size()
	for p: Dictionary in r.pasos:
		if r.salas[p["a"]]["vista"]: lienzo.draw_line(o + (Vector2(r.salas[p["a"]]["k"]) - ce) * 26, o + (Vector2(r.salas[p["b"]]["k"]) - ce) * 26, Color("ff9a6a") if p["llave"] else Color(PAPEL, 0.6), 4)
	for i in r.salas.size():
		var q: Dictionary = r.salas[i]
		var junto: bool = r.pasos.any(func(p): return p["b"] == i and r.salas[p["a"]]["vista"])
		if not q["vista"] and not junto: continue
		var c := o + (Vector2(q["k"]) - ce) * 26
		lienzo.draw_rect(Rect2(c - Vector2(10, 10), Vector2(20, 20)), Color(TINTA, 0.9))
		lienzo.draw_rect(Rect2(c - Vector2(8, 8), Vector2(16, 16)), LLAMA if i == r.act else Color("8df08a") if q["est"] == 2 else Color("ffd76a") if q["tipo"] == "tesoro" else Color("d8475a") if q["tipo"] == "jefe" else Color("8a95a8"))

## Texto de la historia: se pasa tocando
func ver_escena(titulo: String, lineas: Array, luego: Callable) -> void:
	soltar()
	var p := _panel(0.96)
	var v := _caja(p, true, 22)
	v.add_child(_txt(titulo, 46, LLAMA, true))
	for i in lineas.size():
		var l := _txt(lineas[i], 25)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 820; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.modulate.a = 0.0
		v.add_child(l)
		l.create_tween().tween_property(l, "modulate:a", 1.0, 0.8).set_delay(0.3 + i * 1.1)
	var b := _bot("Seguir", luego, 260)
	v.add_child(b)
	b.grab_focus.call_deferred()

func icono_obj(o: Control, it: Dictionary, q: Rect2) -> void:
	var tx := Items.icono(it)
	if tx != null:
		o.draw_texture_rect(tx, q, false)
	else:
		icono(o, it["b"], q.get_center(), q.size.x * 0.4)

## Iconos dibujados a mano con formas simples
func icono(o: Control, id: String, c: Vector2, r: float, al := 1.0) -> void:
	var evo := id.begins_with("e_")
	var tx := Marco.icono(id.substr(2) if evo else id)
	if tx != null:
		var q := Rect2(c - Vector2.ONE * r * 1.12, Vector2.ONE * r * 2.24)
		if evo: o.draw_rect(q.grow(r * 0.14), Color(LLAMA, al))
		o.draw_texture_rect(tx, q, false, Color(1, 1, 1, al))
		return
	var a := Color(LLAMA, al)
	var b := Color(Color("8fe6ff"), al)
	var w := maxf(2.0, r * 0.18)
	if Data.MEJORAS.has(id) and Data.MEJORAS[id].has("i"):       # de clase o evolución: el dibujo base con su marco
		var m: Dictionary = Data.MEJORAS[id]
		icono(o, m["i"], c, r * 0.72, al)
		if m.has("evo"):
			for i in 8: o.draw_line(c + Vector2.from_angle(TAU * i / 8.0) * r * 1.0, c + Vector2.from_angle(TAU * i / 8.0) * r * 1.25, a, w, true)
		o.draw_arc(c, r * 1.02, 0, TAU, 32, Color(Color(LLAMA if m.has("evo") else Clases.C[m["cl"]]["col"]), al), w * 0.9, true)
		return
	match id:
		"farol":
			o.draw_arc(c + Vector2(-r * 0.3, r * 0.3), r * 1.1, -PI * 0.55, PI * 0.05, 20, a, w * 1.7, true)
			o.draw_arc(c + Vector2(-r * 0.3, r * 0.3), r * 0.65, -PI * 0.5, 0, 16, Color(a, al * 0.5), w, true)
		"ascuas":
			for i in 3: _llama(o, c + Vector2(-0.6 + i * 0.6, 0.25 - 0.35 * (i % 2)) * r, r * 0.5, a)
		"halo":
			o.draw_circle(c, r * 0.35, a); o.draw_arc(c, r * 0.95, 0, TAU, 32, a, w, true); o.draw_arc(c, r * 0.65, 0, TAU, 32, Color(a, al * 0.5), w, true)
		"campana":
			o.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.3, -0.7) * r, c + Vector2(0.3, -0.7) * r, c + Vector2(0.5, 0.2) * r, c + Vector2(0.85, 0.6) * r, c + Vector2(-0.85, 0.6) * r, c + Vector2(-0.5, 0.2) * r]), b)
			o.draw_circle(c + Vector2(0, 0.75) * r, r * 0.2, b)
		"lucier":
			o.draw_arc(c, r * 0.8, 0, TAU, 32, Color(b, al * 0.4), w * 0.7, true)
			for i in 3: o.draw_circle(c + Vector2.from_angle(TAU * i / 3.0 - 1.57) * r * 0.8, r * 0.26, Color(Color("d9ff7a"), al))
		"astas":
			for i in 3:
				var d := Vector2.from_angle(-PI / 4 + (i - 1) * 0.42)
				var q := c - Vector2(0.6, -0.6) * r
				o.draw_line(q, q + d * r * 1.7, b, w, true); o.draw_circle(q + d * r * 1.7, w, b)
		"aceite", "tisana", "raicilla":
			var k: Color = {"aceite": a, "tisana": Color(Color("ff7f92"), al), "raicilla": Color(Color("8df08a"), al)}[id]
			o.draw_circle(c + Vector2(0, 0.25) * r, r * 0.65, k); o.draw_rect(Rect2(c + Vector2(-0.22, -0.85) * r, Vector2(0.44, 0.6) * r), k)
			o.draw_rect(Rect2(c + Vector2(-0.36, -0.95) * r, Vector2(0.72, 0.2) * r), Color(PAPEL, al))
		"mecha":
			_llama(o, c + Vector2(0, -0.35) * r, r * 0.6, a); o.draw_line(c + Vector2(0, 0.1) * r, c + Vector2(0.15, 0.95) * r, Color(PAPEL, al), w, true)
		"cristal":
			o.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -1) * r, c + Vector2(0.65, -0.2) * r, c + Vector2(0, 1) * r, c + Vector2(-0.65, -0.2) * r]), b)
			o.draw_line(c + Vector2(-0.65, -0.2) * r, c + Vector2(0.65, -0.2) * r, Color(1, 1, 1, al * 0.7), w * 0.6)
		"botas", "esquiva":
			for i in 3: o.draw_polyline(PackedVector2Array([c + Vector2(-0.75 + i * 0.5, -0.6) * r, c + Vector2(-0.25 + i * 0.5, 0) * r, c + Vector2(-0.75 + i * 0.5, 0.6) * r]), Color(a if id == "botas" else Color(PAPEL, al), al * (0.4 + 0.3 * i)), w * 1.3, true)
		"abrigo", "capa", "cota", "tunica":
			o.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.3, -0.8) * r, c + Vector2(0.3, -0.8) * r, c + Vector2(0.9, -0.3) * r, c + Vector2(0.55, 0) * r, c + Vector2(0.6, 0.85) * r, c + Vector2(-0.6, 0.85) * r, c + Vector2(-0.55, 0) * r, c + Vector2(-0.9, -0.3) * r]), Color(Color({"abrigo": "d8475a", "capa": "3d9fb0", "cota": "a9b6cc", "tunica": "b278a8"}[id]), al))
		"iman":
			o.draw_arc(c, r * 0.65, 0, PI, 20, a, w * 2.2, true); o.draw_line(c + Vector2(-0.65, 0) * r, c + Vector2(-0.65, -0.7) * r, a, w * 2.2); o.draw_line(c + Vector2(0.65, 0) * r, c + Vector2(0.65, -0.7) * r, a, w * 2.2)
		"fulgor":
			for i in 8: o.draw_line(c + Vector2.from_angle(TAU * i / 8.0) * r * 0.6, c + Vector2.from_angle(TAU * i / 8.0) * r * (1.05 if i % 2 else 0.85), a, w, true)
			o.draw_circle(c, r * 0.42, a)
		"guardia":
			o.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.75, -0.75) * r, c + Vector2(0, -0.95) * r, c + Vector2(0.75, -0.75) * r, c + Vector2(0.7, 0.2) * r, c + Vector2(0, 0.95) * r, c + Vector2(-0.7, 0.2) * r]), Color(Color("a9b6cc"), al))
			o.draw_line(c + Vector2(0, -0.8) * r, c + Vector2(0, 0.75) * r, Color(Color("5a6680"), al), w, true)
		"salto":
			for i in 2: o.draw_polyline(PackedVector2Array([c + Vector2(-0.65, 0.1 + i * 0.55) * r, c + Vector2(0, -0.55 + i * 0.55) * r, c + Vector2(0.65, 0.1 + i * 0.55) * r]), Color(PAPEL, al * (1.0 - 0.4 * i)), w * 1.4, true)
			o.draw_circle(c + Vector2(0, -0.85) * r, r * 0.17, a)
		"hacha":
			o.draw_line(c + Vector2(-0.55, 0.9) * r, c + Vector2(0.3, -0.75) * r, Color(Color("a87848"), al), w * 1.5, true)
			o.draw_colored_polygon(PackedVector2Array([c + Vector2(0.05, -0.75) * r, c + Vector2(0.75, -0.95) * r, c + Vector2(0.98, -0.3) * r, c + Vector2(0.55, 0.15) * r, c + Vector2(0.0, -0.2) * r]), Color(Color("c8f0a0"), al))
		"baston":
			o.draw_line(c + Vector2(-0.6, 0.9) * r, c + Vector2(0.35, -0.35) * r, Color(Color("a87848"), al), w * 1.4, true); _llama(o, c + Vector2(0.45, -0.5) * r, r * 0.45, a)
		"fuelle":
			for i in 3: o.draw_arc(c + Vector2(-0.9, 0) * r, r * (0.7 + 0.5 * i), -0.6, 0.6, 14, Color(Color("d8f3ff"), al * (1.0 - 0.25 * i)), w * 1.3, true)
		"semilla":
			o.draw_circle(c + Vector2(0, 0.2) * r, r * 0.62, Color(Color("8a6244"), al)); o.draw_line(c + Vector2(0, -0.4) * r, c + Vector2(0.35, -0.8) * r, Color(PAPEL, al), w, true); _llama(o, c + Vector2(0.42, -0.85) * r, r * 0.26, a)
		"brasero":
			_llama(o, c + Vector2(0, -0.25) * r, r * 0.6, a); o.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.8, 0.2) * r, c + Vector2(0.8, 0.2) * r, c + Vector2(0.35, 0.85) * r, c + Vector2(-0.35, 0.85) * r]), Color(Color("8a95a8"), al))
		"espejo":
			o.draw_circle(c, r * 0.8, b); o.draw_arc(c, r * 0.8, 0, TAU, 32, Color(PAPEL, al), w, true); o.draw_line(c + Vector2(-0.35, 0.1) * r, c + Vector2(0.1, -0.4) * r, Color(1, 1, 1, al), w, true)
		"arena":
			o.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.6, -0.8) * r, c + Vector2(0.6, -0.8) * r, c]), a); o.draw_colored_polygon(PackedVector2Array([c, c + Vector2(0.6, 0.8) * r, c + Vector2(-0.6, 0.8) * r]), a)
			for y: float in [-0.85, 0.85]: o.draw_line(c + Vector2(-0.75, y) * r, c + Vector2(0.75, y) * r, Color(PAPEL, al), w, true)
		"enjambre":
			for i in 7: o.draw_circle(c + Vector2.from_angle(i * 2.4) * r * (0.15 + 0.13 * i), r * 0.17, a)

func _llama(o: Control, c: Vector2, r: float, col: Color) -> void:
	o.draw_circle(c + Vector2(0, 0.3) * r, r * 0.62, col)
	o.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.58, 0.12) * r, c + Vector2(0.08, -1.1) * r, c + Vector2(0.58, 0.12) * r]), col)
