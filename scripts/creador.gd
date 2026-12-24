class_name Creador
extends Control
## Personajes guardados y creador: panel a la izquierda, modelo girable a la derecha

const TABS := [["clase", "Clase"], ["cuerpo", "Cuerpo"], ["cara", "Cara"], ["pelo", "Pelo"], ["ropa", "Ropa"], ["otros", "Nombre"]]
var hud: Hud
var datos: Dictionary
var tab := "clase"
var editando := false
var estreno := false        # primera vez que se abre el juego
var pj: Dictionary
var copia: Dictionary       # para deshacer
var nuevo := false
var cara := false
var ropa_mia := false       # ya tocó la ropa: cambiar de clase no la cambia
var arr := false
var borra := -1

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	pj = Data.pj(datos)
	if estreno: editar(false)
	else: pintar()

func editar(n: bool) -> void:
	editando = true; nuevo = n; tab = "clase"; ropa_mia = not n and not estreno
	pj = Data.pj(datos)
	copia = pj.duplicate(true)
	pintar()

func vestir() -> void: hud.main.game.equipar()

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_LEFT: arr = ev.pressed
		elif ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _zoom(ev.button_index == MOUSE_BUTTON_WHEEL_UP)
	elif ev is InputEventMouseMotion and arr: hud.main.giro_pj += ev.relative.x * 0.012
	elif ev is InputEventMagnifyGesture: _zoom(ev.factor > 1.0)

func _zoom(c: bool) -> void:
	cara = c
	hud.main.vista_pj = 2 if cara else 1

func pintar() -> void:
	for c in get_children(): c.queue_free()
	hud.main.vista_pj = 2 if cara else 1
	var f := ColorRect.new()
	f.color = Color(0.04, 0.05, 0.08, 0.82)
	f.size = Vector2(690, 3000); f.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(f)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	v.offset_left = 40; v.offset_right = 660; v.offset_top = 14; v.offset_bottom = -16
	if editando: _editor(v)
	else: _lista(v)

# ---------- Lista ----------
func _lista(v: VBoxContainer) -> void:
	v.add_child(hud._txt("Personajes", 52, Hud.LLAMA, true))
	for i in datos["pjs"].size():
		var p: Dictionary = datos["pjs"][i]
		var c: Dictionary = Clases.C[p["clase"]]
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var b := hud._bot("%s\n%s, poder %.1f" % [p["nombre"], c["n"], Items.poder(p["equipo"])], func():
			Data.usa_pj(datos, i); Data.save_store(datos); pj = Data.pj(datos); borra = -1; vestir(); pintar(), 360, 22)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = 84
		if i != int(datos["pj"]): b.add_theme_color_override("font_color", Color(c["col"]))
		if i == int(datos["pj"]): hud.encendido(b)
		h.add_child(b)
		if i == int(datos["pj"]):
			h.add_child(hud._bot("Editar", editar.bind(false), 110, 20))
			var x := hud._bot("¿Seguro?" if borra == i else "Borrar", func():
				if borra != i: borra = i; pintar(); return
				# su equipo vuelve a la mochila
				for k: String in Items.RANURAS:
					if p["equipo"].get(k) != null and datos["mochila"].size() < Items.TOPE and int(p["equipo"][k]["r"]) > 0: datos["mochila"].append(p["equipo"][k])
				datos["pjs"].remove_at(i); borra = -1
				Data.usa_pj(datos, 0); pj = Data.pj(datos); Data.save_store(datos); vestir(); pintar(), 110, 20)
			x.disabled = datos["pjs"].size() < 2
			h.add_child(x)
		v.add_child(h)
	if datos["pjs"].size() < Pjs.TOPE:
		v.add_child(_corto(hud._bot("Crear otro personaje", func():
			datos["pjs"].append(Clases.nuevo("vigia", Pjs.NOMBRES.pick_random()))
			Data.usa_pj(datos, datos["pjs"].size() - 1)
			vestir(); editar(true), 360, 22)))
	var n := hud._txt("Cada personaje lleva su propio equipo. La mochila, la cera y el taller son de todos. Arrastra el modelo para girarlo.", 19, Color("b9c3d6"))
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(n)
	_hueco(v)
	v.add_child(_corto(hud._bot("Volver", func(): hud.main.vista_pj = 0; hud.ver_menu())))

func _corto(b: Control) -> Control:
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return b

func _hueco(v: Control) -> void:
	var s := Control.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(s)

# ---------- Editor ----------
func _editor(v: VBoxContainer) -> void:
	v.add_child(hud._txt("Crea a tu portador" if estreno else "Nuevo personaje" if nuevo else pj["nombre"], 46, Hud.LLAMA, true))
	var t := HFlowContainer.new()
	t.add_theme_constant_override("h_separation", 6); t.add_theme_constant_override("v_separation", 6)
	v.add_child(t)
	for q: Array in TABS:
		var b := hud._bot(q[1], func(): tab = q[0]; _zoom(tab in ["cara", "pelo"]); pintar(), 94, 18)
		b.custom_minimum_size.y = 46
		if tab == q[0]: hud.encendido(b)
		t.add_child(b)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var l := VBoxContainer.new()
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_constant_override("separation", 9)
	sc.add_child(l)
	call("_t_" + tab, l)
	var p := HBoxContainer.new()
	p.add_theme_constant_override("separation", 8)
	v.add_child(p)
	p.add_child(hud._bot("Al azar", func(): Clases.al_azar(pj["asp"]); ropa_mia = true; vestir(); pintar(), 130, 21))
	p.add_child(hud._bot("Ver cuerpo" if cara else "Ver cara", func(): _zoom(not cara); pintar(), 150, 21))
	if not estreno:
		p.add_child(hud._bot("Cancelar", func():
			if nuevo: datos["pjs"].pop_back(); Data.usa_pj(datos, 0)
			else: datos["pjs"][int(datos["pj"])] = copia; Data.usa_pj(datos, int(datos["pj"]))
			pj = Data.pj(datos); editando = false; cara = false; vestir(); pintar(), 130, 21))
	var ok := hud._bot("Listo", func():
		if pj["nombre"].strip_edges() == "": pj["nombre"] = Pjs.NOMBRES.pick_random()
		datos["creado"] = true
		Data.save_store(datos); editando = false; cara = false
		if estreno: hud.main.vista_pj = 0; hud.ver_menu()
		else: pintar(), 150, 24)
	hud.encendido(ok)
	p.add_child(ok)

func _fila(l: Control, t: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var x := hud._txt(t, 21)
	x.custom_minimum_size.x = 150
	h.add_child(x)
	l.add_child(h)
	return h

## Fila con flechas: anterior, dónde vas, siguiente
func _flechas(l: Control, t: String, vals: Array, actual, fn: Callable, nombres := []) -> HBoxContainer:
	var h := _fila(l, t)
	var i := maxi(0, vals.find(actual))
	var pon := func(k: int): fn.call(vals[posmod(k, vals.size())]); vestir(); pintar()
	h.add_child(_m(hud._bot("<", pon.bind(i - 1), 58, 24)))
	var c := hud._txt(nombres[i] if not nombres.is_empty() else "Nada" if vals[i] is String and vals[i] == "" else "%d de %d" % [i + (0 if vals[0] is String and vals[0] == "" else 1), vals.size() - (1 if vals[0] is String and vals[0] == "" else 0)], 20)
	c.custom_minimum_size.x = 130
	c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_child(c)
	h.add_child(_m(hud._bot(">", pon.bind(i + 1), 58, 24)))
	return h

func _m(b: Button) -> Button:
	b.custom_minimum_size.y = 46
	return b

func _colores(l: Control, t: String, cols: Array, actual: String, fn: Callable, libre := true) -> void:
	if t != "": l.add_child(hud._txt(t, 21))
	var g := HFlowContainer.new()
	g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6)
	l.add_child(g)
	for c: String in cols:
		var b := Button.new()
		b.custom_minimum_size = Vector2(44, 44)
		var s := StyleBoxFlat.new()
		s.bg_color = Color(c) if c != "" else Color("28303f")
		s.border_color = Hud.PAPEL if c == actual else Color("141821")
		s.set_border_width_all(4 if c == actual else 2)
		s.set_corner_radius_all(8)
		for k: String in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, s)
		if c == "": b.draw.connect(func(): b.draw_line(Vector2(10, 34), Vector2(34, 10), Hud.PAPEL, 3, true))
		b.pressed.connect(func(): hud.main.sfx.play("boton"); fn.call(c); vestir(); pintar())
		g.add_child(b)
	if libre:
		var q := ColorPickerButton.new()
		q.text = "Otro"
		q.custom_minimum_size = Vector2(84, 44)
		q.color = Color(actual) if actual != "" else Color("808080")
		q.edit_alpha = false
		q.picker_created.connect(func():
			var pk := q.get_picker()
			pk.presets_visible = false; pk.sampler_visible = false; pk.color_modes_visible = false; pk.sliders_visible = false; pk.hex_visible = false)
		q.color_changed.connect(func(x: Color): fn.call(x.to_html(false)); vestir())
		q.popup_closed.connect(pintar)
		g.add_child(q)

func _t_clase(l: Control) -> void:
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 8)
	l.add_child(g)
	for id: String in Clases.ORDEN:
		var c: Dictionary = Clases.C[id]
		var ab := Clases.abierta(datos, id)
		var b := hud._bot("", func(): _clase(id), 196)
		b.custom_minimum_size = Vector2(196, 84)
		b.disabled = not ab
		if id == pj["clase"]: hud.encendido(b)
		b.draw.connect(func():
			hud.icono(b, c["icono"], Vector2(36, 42), 20, 1.0 if ab else 0.25)
			b.draw_string(hud.f_txt, Vector2(68, 40), c["n"], HORIZONTAL_ALIGNMENT_LEFT, 124, 21, Color(c["col"]) if ab else Color("6b7484"))
			b.draw_string(hud.f_txt, Vector2(68, 64), ["", "Fácil", "Media", "Difícil"][c["dif"]] if ab else "Cerrada", HORIZONTAL_ALIGNMENT_LEFT, 124, 16, Color("b9c3d6")))
		g.add_child(b)
	var c: Dictionary = Clases.C[pj["clase"]]
	for q: Array in [[c["d"], 21, Hud.PAPEL], ["Pasiva. " + c["pas"], 19, Color("b9c3d6")], ["Golpe cargado: %s. %s" % [c["pod"][0], c["pod"][1]], 19, Color("b9c3d6")], ["Definitiva: %s. %s" % c["ult"], 19, Color("b9c3d6")]]:
		var t := hud._txt(q[0], q[1], q[2])
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_child(t)
	var b: Dictionary = c["b"]
	l.add_child(hud._txt("Vida %d    Velocidad %d %%    Defensa +%d %%    Crítico %d %%" % [100 + int(b.get("hp", 0)), 100 + roundi(b.get("vel", 0.0) * 100), roundi(b.get("red", 0.0) * 100), 8 + roundi(b.get("crit", 0.0) * 100)], 19, Color(c["col"])))
	for id: String in Clases.ORDEN:
		if not Clases.abierta(datos, id): l.add_child(hud._txt("%s: %s" % [Clases.C[id]["n"], Clases.C[id]["req"][3]], 17, Color("8a95a8")))

func _clase(id: String) -> void:
	pj["clase"] = id
	var c: Dictionary = Clases.C[id]
	if nuevo or estreno and datos["regalos"].size() < 2 and int(datos["cont"].get("noches", 0)) == 0 and int(datos["bajas"]) == 0: pj["equipo"] = Clases.equipo(id)
	else: _arma_de(id)
	Data.usa_pj(datos, int(datos["pj"]))
	if not ropa_mia:
		pj["asp"]["ropa"] = c["ropa"].duplicate(); pj["asp"]["tintes"] = c["tintes"].duplicate()
	vestir(); pintar()

## Al cambiar de clase te pones la mejor arma de esa clase; si no tienes ninguna, una de regalo la primera vez
func _arma_de(id: String) -> void:
	var b: String = Clases.C[id]["arma"]
	var eq: Dictionary = pj["equipo"]
	if Items.fam(eq["arma"]) == b: return
	var m = null
	for it: Dictionary in datos["mochila"]:
		if (it["b"] == b or Items.fam(it) == b) and (m == null or Items.mult(it) > Items.mult(m)): m = it
	if m != null: datos["mochila"].erase(m)
	elif not id in datos["regalos"]:
		datos["regalos"].append(id)
		m = Items.crear(b, 0, maxi(1, int(Items.poder(eq))))
	if m != null:
		datos["mochila"].append(eq["arma"])
		eq["arma"] = m

func _t_cuerpo(l: Control) -> void:
	var a: Dictionary = pj["asp"]
	var cam := func(k: String, x):
		a[k] = x
		var q := "%d%d" % [a["cab"], a["cuerpo"]]
		a["ojo"] = q + "_" + (str(a["ojo"]).get_slice("_", 1) if q + "_" + str(a["ojo"]).get_slice("_", 1) in Piezas.OJOS[q] else Piezas.OJOS[q][0].get_slice("_", 1))
		if a["pelo_f"] != "" and not a["pelo_f"].begins_with(q): a["pelo_f"] = Piezas.PELO.filter(func(y): return y.begins_with(q))[0]
		if a["barba"] != "" and not a["barba"].begins_with(q): a["barba"] = ""
		if a["acc"] != "" and not a["acc"].begins_with(q): a["acc"] = ""
	_flechas(l, "Tipo", [0, 1], a["cuerpo"], func(x): cam.call("cuerpo", x), ["Primero", "Segundo"])
	_flechas(l, "Complexión", [0, 1, 2, 3, 4, 5], a["cab"], func(x): cam.call("cab", x), Pjs.CAB)
	l.add_child(hud._txt("Rasgo: " + preload("res://scripts/largo.gd").RAZA[clampi(int(a["cab"]), 0, 5)][0], 17, Color("b9c3d6")))
	var al := [0.88, 0.92, 0.96, 1.0, 1.04, 1.08, 1.12]
	var cerca: float = al.reduce(func(m, x): return x if absf(x - a["alto"]) < absf(m - a["alto"]) else m)
	_flechas(l, "Estatura", al, cerca, func(x): a["alto"] = x, ["Muy baja", "Baja", "Algo baja", "Media", "Algo alta", "Alta", "Muy alta"])
	_colores(l, "Tono de piel", Pjs.PIEL, a["piel"], func(c): a["piel"] = c)

func _t_cara(l: Control) -> void:
	var a: Dictionary = pj["asp"]
	var q := "%d%d" % [a["cab"], a["cuerpo"]]
	_flechas(l, "Ojos y cejas", Piezas.OJOS[q], a["ojo"], func(x): a["ojo"] = x)
	_colores(l, "Color de ojos", Pjs.OJOS, a["ojos"], func(c): a["ojos"] = c)
	_flechas(l, "Accesorio", [""] + Pjs.ordena(Piezas.ACC, q), a["acc"], func(x): a["acc"] = x)
	var n := hud._txt("Pendientes, parches, pinturas de guerra, colmillos y cuernos. Primero salen los hechos para tu complexión; los demás pueden no encajar del todo.", 18, Color("b9c3d6"))
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_child(n)

func _t_pelo(l: Control) -> void:
	var a: Dictionary = pj["asp"]
	var q := "%d%d" % [a["cab"], a["cuerpo"]]
	_flechas(l, "Peinado", [""] + Pjs.ordena(Piezas.PELO, q), a["pelo_f"], func(x): a["pelo_f"] = x)
	_flechas(l, "Barba", [""] + Pjs.ordena(Piezas.BARBA, q), a["barba"], func(x): a["barba"] = x)
	_colores(l, "Color", Pjs.PELO, a["pelo"], func(c): a["pelo"] = c)

var pieza := "pecho"
func _t_ropa(l: Control) -> void:
	var a: Dictionary = pj["asp"]
	var h := _fila(l, "Enseñar")
	for q: Array in [[false, "Mi ropa"], [true, "La armadura puesta"]]:
		var b := _m(hud._bot(q[1], func(): a["armadura"] = q[0]; vestir(); pintar(), 130, 19))
		if a["armadura"] == q[0]: hud.encendido(b)
		h.add_child(b)
	if a["armadura"]: return
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6)
	l.add_child(g)
	for k: String in Pjs.ROPA:
		var b := _m(hud._bot(Pjs.NOM_ROPA[k], func(): pieza = k; _zoom(k == "sombrero"); pintar(), 148, 18))
		if k == pieza: hud.encendido(b)
		g.add_child(b)
	_flechas(l, Pjs.NOM_ROPA[pieza], ([""] if pieza in Pjs.PUEDE_NADA else []) + Pjs.LISTA[pieza], a["ropa"][pieza], func(x): a["ropa"][pieza] = x; ropa_mia = true)
	_colores(l, "Tinte", Pjs.TELA, a["tintes"].get(pieza, ""), func(c): a["tintes"][pieza] = c; ropa_mia = true)
	l.add_child(_corto(_m(hud._bot("Vestir como %s" % Clases.C[pj["clase"]]["n"], func():
		a["ropa"] = Clases.C[pj["clase"]]["ropa"].duplicate(); a["tintes"] = Clases.C[pj["clase"]]["tintes"].duplicate(); vestir(); pintar(), 260, 19))))

func _t_otros(l: Control) -> void:
	var a: Dictionary = pj["asp"]
	var h := _fila(l, "Nombre")
	var e := LineEdit.new()
	e.text = pj["nombre"]; e.max_length = 14
	e.custom_minimum_size = Vector2(250, 48)
	e.text_changed.connect(func(x: String): pj["nombre"] = x)
	h.add_child(e)
	h.add_child(_m(hud._bot("Otro", func(): pj["nombre"] = Pjs.NOMBRES.pick_random(); pintar(), 90, 19)))
	_flechas(l, "Voz", [0, 1, 2, 3], int(a["voz"]), func(x): a["voz"] = x; hud.main.sfx.grito(x), Pjs.VOCES)
	_flechas(l, "Victoria", [0, 1, 2, 3, 4, 5, 6, 7, 8], int(a["pose"]), func(x): a["pose"] = x; hud.main.muestra_pose(), Pjs.POSES)
	_flechas(l, "Farol", Clases.FAROLES.keys(), a.get("farol", ""), func(x): a["farol"] = x, Clases.FAROLES.values())
	_flechas(l, "Planeador", Clases.ALAS.keys(), a.get("ala", ""), func(x): a["ala"] = x; hud.main.ensena_ala(), Clases.ALAS.values())
	_colores(l, "Llama del farol", Pjs.LLAMAS, a["llama"], func(c): a["llama"] = c)
	if not datos["titulos"].is_empty():
		_flechas(l, "Título", [""] + datos["titulos"], datos["titulo"], func(x): datos["titulo"] = x, ["Nada"] + datos["titulos"])
