class_name Registro
extends Control
## Misiones, logros y estadísticas
var hud: Hud
var datos: Dictionary
var tab := "mis"

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Logros.revisa(datos)
	Data.save_store(datos)
	pintar()

func pintar() -> void:
	for c in get_children(): c.queue_free()
	var v := VBoxContainer.new()
	add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 50; v.offset_right = -50; v.offset_top = 14; v.offset_bottom = -16
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	for q: Array in [["mis", "Misiones"], ["log", "Logros %d de %d" % [datos["logros"].size(), Logros.todos().size()]], ["est", "Estadísticas"], ["cri", "Criaturas"]]:
		var b := hud._bot(q[1], func(): tab = q[0]; pintar(), 200, 22)
		if tab == q[0]: hud.encendido(b)
		h.add_child(b)
	var s := Control.new(); s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(s)
	h.add_child(hud._bot("Volver", hud.ver_menu, 160))
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var l := VBoxContainer.new()
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_constant_override("separation", 8)
	sc.add_child(l)
	call("_" + tab, l)

func _barra(l: Control, t: String, d: String, k: float, pie: String, hecho: bool) -> void:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, 70)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_PASS
	c.draw.connect(func():
		var w := c.size.x
		c.draw_rect(Rect2(0, 0, w, 66), Color("222a38") if not hecho else Color("33402c"))
		c.draw_rect(Rect2(0, 60, w * clampf(k, 0, 1), 6), Hud.LLAMA if not hecho else Color("8df08a"))
		c.draw_string(hud.f_txt, Vector2(14, 27), t, HORIZONTAL_ALIGNMENT_LEFT, w * 0.62, 21, Hud.LLAMA if not hecho else Color("8df08a"))
		c.draw_string(hud.f_txt, Vector2(14, 51), d, HORIZONTAL_ALIGNMENT_LEFT, w * 0.62, 18, Hud.PAPEL)
		c.draw_string(hud.f_txt, Vector2(w * 0.63, 40), pie, HORIZONTAL_ALIGNMENT_RIGHT, w * 0.36, 18, Color("b9c3d6")))
	l.add_child(c)

func _mis(l: Control) -> void:
	for q: Array in [["dia", "Hoy"], ["sem", "Esta semana"]]:
		l.add_child(hud._txt(q[1], 28, Hud.LLAMA, true))
		for m: Dictionary in datos["mis"][q[0]]:
			var n := mini(int(m["meta"]), int(datos["cont"].get(m["k"], 0)) - int(m["ini"]))
			if m["ok"]: n = int(m["meta"])
			_barra(l, Logros.texto(m), "Se paga sola al cumplirla." if not m["ok"] else "Cumplida", float(n) / float(m["meta"]), "%d de %d    %s" % [n, m["meta"], Logros._pago(m["cera"], m["chispas"])], m["ok"])
	l.add_child(hud._txt("Los contratos y los retos de cada zona están en Salir a la noche.", 19, Color("b9c3d6")))

func _log(l: Control) -> void:
	# de cada familia se ve el siguiente escalón; al final, lo conseguido
	var vistos := {}
	var hechos := []
	for q: Dictionary in Logros.todos():
		if datos["logros"].has(q["id"]): hechos.append(q); continue
		if vistos.has(q["k"]): continue
		vistos[q["k"]] = 1
		var n := int(datos["cont"].get(q["k"], 0))
		_barra(l, q["n"], q["d"] + (". Título: " + q["titulo"] if q["titulo"] != "" else ""), float(n) / float(q["meta"]), "%d de %d    %s" % [n, q["meta"], Logros._pago(q["cera"], q["chispas"])], false)
	if not hechos.is_empty(): l.add_child(hud._txt("Conseguidos", 28, Hud.LLAMA, true))
	hechos.reverse()
	for q: Dictionary in hechos: _barra(l, q["n"], q["d"], 1.0, q["titulo"], true)

const Bestias := preload("res://scripts/bestias.gd")
func _cri(l: Control) -> void:
	l.add_child(hud._txt("Combinaciones", 28, Hud.LLAMA, true))
	for t: String in Bestias.COMBOS: l.add_child(hud._txt(t, 20))
	l.add_child(hud._txt("Estados", 28, Hud.LLAMA, true))
	for q: Array in Bestias.TEXTO: l.add_child(hud._txt("%s: %s" % [q[0], q[2]], 20, Color(q[1])))
	for z: String in Zonas.ORDEN:
		l.add_child(hud._txt(Zonas.Z[z]["n"], 28, Hud.LLAMA, true))
		var ids := []
		for p: String in Zonas.Z[z]["esp"]: for id: String in Zonas.Z[z]["esp"][p]: if not id in ids: ids.append(id)
		ids.append(Zonas.Z[z]["jefe"])
		for id: String in ids:
			var n := int(datos["cont"].get("m_" + id, 0))
			var f: Array = Bestias.F[id]
			var t := "Débil a %s%s" % [Bestias.TIPO[f[0]][0], ". Resiste %s" % Bestias.TIPO[f[1]][0] if f[1] != "" else ""]
			_barra(l, Zonas.ESP[id][0] if n > 0 else "???", t if n > 0 else "Vence a una para conocer su punto débil.", minf(1.0, n / 100.0), "%d vencidas" % n if n > 0 else "", n >= 100)

func _est(l: Control) -> void:
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 26); g.add_theme_constant_override("v_separation", 8)
	l.add_child(g)
	var c: Dictionary = datos["cont"]
	for q: Array in [["Criaturas vencidas", "bajas"], ["Más en una noche", "max_bajas"], ["Noches", "noches"], ["Amaneceres", "alba"], ["Minutos fuera", "minutos"], ["Más minutos seguidos", "max_min"], ["Nivel más alto", "max_niv"], ["Oscuridad superada", "osc_max"],
			["Jefes", "jefes"], ["Señores menores", "menores"], ["Veteranas", "veteranas"], ["Gigantes", "gigantes"], ["Críticos", "criticos"], ["Golpes recibidos", "tocadas"], ["Esquivas", "esquivas"], ["Tisanas", "tisanas"], ["Golpes cargados", "poderes"], ["Definitivas", "definitivas"],
			["Artefactos usados", "artefactos"], ["Evoluciones", "evos"], ["Paradas a tiempo", "paradas"], ["Combinaciones", "combos"], ["Saltos", "saltos"], ["Cofres", "cofres"], ["Piezas halladas", "equipo"], ["Piezas del alba", "del_alba"], ["Piezas fundidas", "fundidas"], ["Cera ganada", "cera_t"], ["Misiones", "misiones"], ["Contratos", "contratos"], ["Retos", "retos"]]:
		g.add_child(hud._txt(q[0], 21, Color("b9c3d6")))
		var x := hud._txt(str(int(c.get(q[1], 0))), 21)
		x.custom_minimum_size.x = 130
		g.add_child(x)
	l.add_child(hud._txt("Por clase", 28, Hud.LLAMA, true))
	for id: String in Clases.ORDEN:
		l.add_child(hud._txt("%s: %d criaturas, %d amaneceres" % [Clases.C[id]["n"], int(c.get("bajas_" + id, 0)), int(c.get("alba_" + id, 0))], 20, Color(Clases.C[id]["col"])))
