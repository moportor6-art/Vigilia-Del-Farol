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
	for q: Array in [["mis", "Misiones"], ["log", "Logros %d/%d" % [datos["logros"].size(), Logros.todos().size()]], ["est", "Estadísticas"], ["cri", "Criaturas"], ["mae", "Maestría"], ["noc", "Noches"], ["mas", "Mascotas"], ["his", "Historia"]]:
		var b := hud._bot(q[1], func(): tab = q[0]; pintar(), 112, 15)
		if tab == q[0]: hud.encendido(b)
		h.add_child(b)
	var s := Control.new(); s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(s)
	h.add_child(hud._bot("Volver", hud.ver_menu, 126))
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var l := VBoxContainer.new()
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_constant_override("separation", 8)
	sc.add_child(l)
	if tab in ["mis", "log"] and Logros.Cobro.cuantos(datos) > 0: l.add_child(Logros.Cobro.boton(hud, datos, func(): await get_tree().create_timer(1.6).timeout; pintar()))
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
			_barra(l, Logros.texto(m), "Al cumplirla queda por cobrar." if not m["ok"] else "Por cobrar" if Logros.Cobro.falta(datos, "mis_%s_%d_%s" % [q[0], datos["mis"]["n_" + q[0]], m["k"]]) else "Cobrada", float(n) / float(m["meta"]), "%d de %d    %s" % [n, m["meta"], Logros._pago(m["cera"], m["chispas"])], m["ok"])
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
	for q: Dictionary in hechos: _barra(l, q["n"], q["d"], 1.0, "Por cobrar: " + Logros._pago(q["cera"], q["chispas"]) if Logros.Cobro.falta(datos, q["id"]) else q["titulo"], true)

const Mascotas := preload("res://scripts/mascotas.gd")
func _mas(l: Control) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var d := Mascotas.de(datos)
	var hs := HBoxContainer.new(); hs.add_theme_constant_override("separation", 10); l.add_child(hs)
	for q: Array in [["mis", "Mascotas"], ["nido", "Nido"], ["mon", "Monturas"]]:
		var bs := hud._bot(q[1], func(): sub = q[0]; pintar(), 180, 19)
		bs.custom_minimum_size.y = 44
		if sub == q[0]: hud.encendido(bs)
		hs.add_child(bs)
	if sub == "nido": _nido(l); return
	if sub == "mon": _mon(l); return
	l.add_child(hud._txt("Una vez por noche asoma una criatura mansa: quédate a su lado y se viene contigo. La que te sigue sube de nivel.", 19, Color("b9c3d6")))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 10)
	l.add_child(g)
	for id: String in Mascotas.M:
		var q: Array = Mascotas.M[id]
		var ten: bool = d["mias"].has(id)
		var n := Mascotas.nivel(datos, id)
		var b := hud._bot("", func(): d["va"] = "" if d["va"] == id else id; Data.save_store(datos); pintar(), 560)
		b.custom_minimum_size = Vector2(560, 92)
		b.disabled = not ten
		if d["va"] == id: hud.encendido(b)
		b.draw.connect(func():
			b.draw_texture_rect(Items.dibujo("m_" + id), Rect2(12, 8, 76, 76), false, Color.WHITE.lerp(Color(Mascotas.COL[int(Mascotas.lin(datos, id)["col"])][1]), Mascotas.COL[int(Mascotas.lin(datos, id)["col"])][2]) if ten else Color(0, 0, 0, 0.6))
			b.draw_string(hud.f_txt, Vector2(104, 32), "%s, nivel %d%s" % [q[0], n[0], ", gen. %d" % Mascotas.lin(datos, id)["g"] if int(Mascotas.lin(datos, id)["g"]) > 0 else ""] if ten else "???", HORIZONTAL_ALIGNMENT_LEFT, 440, 21, Hud.LLAMA if ten else Color("6b7484"))
			b.draw_string(hud.f_txt, Vector2(104, 56), q[2] if ten else "Aparece en %s" % ("cualquier zona" if q[1] == "" else "cualquier zona tras tres albas" if q[1] == "alba" else Zonas.Z[q[1]]["n"]), HORIZONTAL_ALIGNMENT_LEFT, 446, 16, Hud.PAPEL if ten else Color("8a95a8"))
			if ten: b.draw_rect(Rect2(104, 72, 430.0 * n[1] / n[2], 5), Color("8df08a")))
		g.add_child(b)

var ver_c := ""
var giro: Node3D
func _process(d: float) -> void: if is_instance_valid(giro): giro.rotation.y += d * 0.8
## Ficha con el modelo dando vueltas
func _modelo(l: Control) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	l.add_child(h)
	var c := SubViewportContainer.new()
	c.custom_minimum_size = Vector2(380, 230); c.stretch = true
	h.add_child(c)
	var sv := SubViewport.new()
	sv.own_world_3d = true; sv.transparent_bg = true
	c.add_child(sv)
	giro = Node3D.new()
	sv.add_child(giro)
	var me: Mesh = Art.creature(ver_c) if ver_c in ["bufido", "vejiga"] else Art.archivo(ver_c)
	var mi := MeshInstance3D.new()
	mi.mesh = me; mi.material_override = Art.mat(Art.SH_BODY, preload("res://scripts/marcha.gd").de(ver_c))
	giro.add_child(mi)
	var a := me.get_aabb()
	mi.position = -a.get_center()
	var ca := Camera3D.new()
	var t := maxf(a.size.y, maxf(a.size.x, a.size.z) * 0.7)
	ca.position = Vector3(0, t * 0.45, t * 1.9); ca.fov = 40
	sv.add_child(ca)
	ca.look_at_from_position(ca.position, Vector3.ZERO)
	var li := DirectionalLight3D.new()
	li.rotation = Vector3(-0.8, 0.6, 0); li.light_energy = 1.3
	sv.add_child(li)
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.environment.ambient_light_color = Color.WHITE; we.environment.ambient_light_energy = 0.55
	sv.add_child(we)
	var v := VBoxContainer.new()
	h.add_child(v)
	var e: Array = Zonas.ESP[ver_c]
	var f: Array = Bestias.F[ver_c]
	var n := int(datos["cont"].get("m_" + ver_c, 0))
	v.add_child(hud._txt(e[0], 36, Hud.LLAMA, true))
	v.add_child(hud._txt("Débil a %s%s" % [Bestias.TIPO[f[0]][0], ". Resiste %s" % Bestias.TIPO[f[1]][0] if f[1] != "" else ""], 21))
	v.add_child(hud._txt("%d vencidas. Con 100 le haces un 5 %% más de daño; con 500, un 10 %%." % n, 19, Color("8df08a") if n >= 100 else Color("b9c3d6")))

const Bestias := preload("res://scripts/bestias.gd")
const Bandas := preload("res://scripts/bandas.gd")
const Talentos := preload("res://scripts/talentos.gd")
func _mae(l: Control) -> void:
	var cl: String = Data.pj(datos)["clase"]
	var n := Talentos.nivel(datos, cl)
	_barra(l, "%s, maestría %d de %d" % [Clases.C[cl]["n"], n[0], Talentos.TOPE], "Cada nivel da un punto. En el 15, la definitiva dura 2 s más y pega un 35 % más.", float(n[1]) / n[2], "%d / %d" % [n[1], n[2]], n[0] >= Talentos.TOPE)
	_largo(l, cl, n[0])
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	l.add_child(h)
	h.add_child(hud._txt("Puntos libres: %d" % Talentos.libres(datos, cl), 26, Hud.LLAMA))
	var re := hud._bot("Repartir de nuevo", func(): Talentos.de(datos, cl)["t"] = {}; Data.save_store(datos); pintar(), 240, 20)
	re.disabled = Talentos.gastados(datos, cl) == 0
	h.add_child(re)
	var f := HBoxContainer.new()
	f.add_theme_constant_override("separation", 16)
	l.add_child(f)
	for r: String in Talentos.R:
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		f.add_child(v)
		v.add_child(hud._txt("%s  %d" % [Talentos.R[r][0], Talentos.gastados(datos, cl, r)], 26, Color(Talentos.R[r][1]), true))
		for i in Talentos.R[r][2].size():
			var q: Array = Talentos.R[r][2][i]
			var t := int(Talentos.de(datos, cl)["t"].get(q[0], 0))
			var b := hud._bot("%s  %d/%d\n%s" % [q[1], t, q[4], q[2] if Talentos.gastados(datos, cl, r) >= 3 * i else "Pide %d puntos en esta rama" % (3 * i)], func():
				Talentos.de(datos, cl)["t"][q[0]] = t + 1
				Data.save_store(datos); pintar(), 300, 18)
			b.custom_minimum_size.y = 72
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.disabled = not Talentos.puede(datos, cl, r, i)
			if t > 0: hud.encendido(b)
			v.add_child(b)

const Largo := preload("res://scripts/largo.gd")
var _abre := ""
var _segura := false
## 1.8: postura, segunda clase y renacer
func _largo(l: Control, cl: String, m: int) -> void:
	var f := HBoxContainer.new(); f.add_theme_constant_override("separation", 10); l.add_child(f)
	var po: String = Largo.post(datos, cl, m); var se: String = Largo.seg(datos, cl); var re: int = Largo.ren(datos, cl)
	for q: Array in [["post", "Postura: " + Largo.POST[po][0]], ["seg", "Segunda clase: " + (Clases.C[se]["n"] if se != "" else "ninguna")], ["ren", "Renacer  %d de %d" % [re, Largo.REN]]]:
		var b := hud._bot(q[1], func(): _abre = "" if _abre == q[0] else q[0]; _segura = false; pintar(), 300, 19)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if _abre == q[0]: hud.encendido(b)
		f.add_child(b)
	match _abre:
		"post":
			var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 8); l.add_child(g)
			for k: String in Largo.POST:
				var p: Array = Largo.POST[k]; var ok: bool = m >= int(p[3]) or re > 0
				var b := hud._bot("%s\n%s" % [p[0], p[1] if ok else "Pide maestría %d" % p[3]], func(): Largo.de(datos)["post"][cl] = k; Data.save_store(datos); pintar(), 380, 17)
				b.custom_minimum_size.y = 74; b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; b.disabled = not ok
				if k == po: hud.encendido(b)
				g.add_child(b)
		"seg":
			hud._parrafo(l, "Heredas el 40 %% de lo bueno de esa clase y de sus talentos, y sus mejoras salen al subir de nivel. Pide maestría %d." % Largo.PIDE_SEG, 19, Color("b9c3d6"))
			var g := GridContainer.new(); g.columns = 4; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 8); l.add_child(g)
			for k: String in [""] + Clases.ORDEN:
				if k == cl: continue
				var b := hud._bot("Ninguna" if k == "" else Clases.C[k]["n"], func(): Largo.de(datos)["seg"][cl] = k; Data.save_store(datos); pintar(), 270, 19)
				b.disabled = not Largo.puede_seg(datos, cl, m) or k != "" and not Clases.abierta(datos, k)
				if k == se: hud.encendido(b)
				g.add_child(b)
		"ren":
			hud._parrafo(l, "La maestría de %s vuelve a 0 y pierdes sus talentos. A cambio, para siempre: +5 %% de daño, +12 de vida, +6 %% de experiencia y 3 puntos de talento. Pide maestría %d. Conservas equipo, segunda clase y posturas." % [Clases.C[cl]["n"], Talentos.TOPE], 19, Color("b9c3d6"))
			var b := hud._bot("Renacer" if not _segura else "Sí, volver a empezar", func():
				if not _segura: _segura = true; pintar(); return
				_segura = false; Largo.renace(datos, cl); Data.save_store(datos); pintar(), 360, 22)
			b.disabled = m < Talentos.TOPE or re >= Largo.REN
			l.add_child(b)

## Tus últimas 30 noches: gráfica de minutos y lista
func _noc(l: Control) -> void:
	var hs: Array = Largo.de(datos)["hist"]
	if hs.is_empty(): l.add_child(hud._txt("Aún no hay noches apuntadas. Juega una y aparecerá aquí.", 22)); return
	var c := Control.new(); c.custom_minimum_size = Vector2(0, 200); c.mouse_filter = Control.MOUSE_FILTER_PASS; l.add_child(c)
	c.draw.connect(func():
		var w: float = c.size.x; var mx := 600.0
		for q: Dictionary in hs: mx = maxf(mx, float(q["t"]))
		c.draw_rect(Rect2(0, 0, w, 190), Color("222a38"))
		for i in 4:
			var y: float = 170.0 - 150.0 * i / 3.0
			c.draw_line(Vector2(56, y), Vector2(w - 10, y), Color(1, 1, 1, 0.12)); c.draw_string(hud.f_txt, Vector2(8, y + 5), "%d min" % int(mx * i / 180.0), HORIZONTAL_ALIGNMENT_LEFT, 46, 13, Color("b9c3d6"))
		var an: float = (w - 76.0) / 30.0
		for i in hs.size():
			var q: Dictionary = hs[i]; var al: float = 150.0 * float(q["t"]) / mx
			c.draw_rect(Rect2(62.0 + an * i, 170.0 - al, an - 5.0, maxf(2.0, al)), Color("8df08a") if q["g"] else Hud.LLAMA)
		c.draw_string(hud.f_txt, Vector2(56, 187), "Minutos por noche. En verde, las que ganaste", HORIZONTAL_ALIGNMENT_LEFT, w - 70, 13, Color("b9c3d6")))
	var g := 0; var b := 0
	for q: Dictionary in hs: g += 1 if q["g"] else 0; b += int(q["b"])
	l.add_child(hud._txt("%d noches, %d ganadas, %d bajas de media" % [hs.size(), g, b / hs.size()], 22, Hud.LLAMA))
	for i in range(hs.size() - 1, -1, -1):
		var q: Dictionary = hs[i]; var f: Dictionary = Time.get_datetime_dict_from_unix_time(int(q["f"]) + int(Time.get_time_zone_from_system()["bias"]) * 60)
		var mo: String = {"diario": "Desafío", "duelo": "Señor del día", "aventura": "Aventura"}.get(q["m"], Logros.MODOS[q["m"]][0] if Logros.MODOS.has(q["m"]) else q["m"])
		_barra(l, "%s en %s" % [mo, Zonas.Z[q["z"]]["n"] if Zonas.Z.has(q["z"]) else q["z"]], "%s, nivel %d, %d bajas, oscuridad %d" % [Clases.C[q["cl"]]["n"], q["n"], q["b"], q["o"]], 1.0 if q["g"] else 0.0, "%d/%d  %d:%02d  +%d de cera" % [f["day"], f["month"], int(q["t"]) / 60, int(q["t"]) % 60, q["c"]], q["g"])

func _cri(l: Control) -> void:
	if ver_c != "": _modelo(l)
	for z: String in Zonas.todas():
		l.add_child(hud._txt(Zonas.Z[z]["n"], 28, Hud.LLAMA, true))
		var ids := []
		for p: String in Zonas.Z[z]["esp"]: for id: String in Zonas.Z[z]["esp"][p]: if not id in ids: ids.append(id)
		for id: String in Bandas.de(z): if not id in ids: ids.append(id)
		ids.append(Zonas.Z[z]["jefe"])
		var fl := HFlowContainer.new()
		fl.add_theme_constant_override("h_separation", 8); fl.add_theme_constant_override("v_separation", 8)
		l.add_child(fl)
		for id: String in ids:
			var n := int(datos["cont"].get("m_" + id, 0))
			var b := hud._bot("%s\n%d" % [Zonas.ESP[id][0], n] if n > 0 else "???", func(): ver_c = id; pintar(), 216, 18)
			b.custom_minimum_size.y = 62
			b.disabled = n <= 0
			if ver_c == id: hud.encendido(b)
			fl.add_child(b)
	l.add_child(hud._txt("Combinaciones", 28, Hud.LLAMA, true))
	for t: String in Bestias.COMBOS: l.add_child(hud._txt(t, 20))
	l.add_child(hud._txt("Estados", 28, Hud.LLAMA, true))
	for q: Array in Bestias.TEXTO: l.add_child(hud._txt("%s: %s" % [q[0], q[2]], 20, Color(q[1])))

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

const Historia := preload("res://scripts/historia.gd")
func _his(l: Control) -> void:
	var n: int = Historia.cap(datos)
	for i in Historia.CAPS.size():
		var q: Array = Historia.CAPS[i]
		if i > n: break
		l.add_child(hud._txt("Capítulo %d. %s" % [i + 1, q[0]], 24, Hud.LLAMA if i < n else Color("b9c3d6"), true))
		if i < n:
			for x: String in q[6] + q[7]: hud._parrafo(l, x, 18, Hud.PAPEL)
		else: hud._parrafo(l, "Pendiente: %s (%s). Se juega desde el mapa." % [q[5], Zonas.Z[q[1]]["n"]], 18, Color("b9c3d6"))
	var no := Historia.notas(datos)
	l.add_child(hud._txt("Notas encontradas: %d de %d" % [no.size(), Historia.NOTAS.size()], 24, Hud.LLAMA, true))
	if no.is_empty(): hud._parrafo(l, "Cada ruina vencida guarda una.", 18, Color("b9c3d6"))
	for i in no: hud._parrafo(l, Historia.NOTAS[int(i)], 18, Hud.PAPEL)

const Monturas := preload("res://scripts/monturas.gd")
static var sub := "mis"
var pa := ["", ""]
func _nido(l: Control) -> void:
	hud._parrafo(l, "Dos mascotas de nivel 5 hacen un huevo por 80 de cera. Nace tras dos noches de tres minutos: la primera sube una generación, hereda parte de la virtud de la segunda y puede salir de un color raro.", 19, Color("b9c3d6"))
	var d := Mascotas.de(datos)
	if d.get("huevo") is Dictionary:
		l.add_child(hud._txt("Hay un huevo de %s y %s. Nace %s." % [Mascotas.M[d["huevo"]["a"]][0], Mascotas.M[d["huevo"]["b"]][0], "en dos noches" if int(d["huevo"]["n"]) > 1 else "la próxima noche"], 24, Hud.LLAMA))
	var ok: Array = d["mias"].keys().filter(func(k): return Mascotas.nivel(datos, k)[0] >= 5)
	if ok.size() < 2: hud._parrafo(l, "Tienes %d de nivel 5. La que te sigue de noche es la que sube." % ok.size(), 20, Hud.PAPEL)
	for i in 2:
		if ok.size() < 2: break
		l.add_child(hud._txt(["La que cría (sube de generación)", "La que aporta su virtud"][i], 21, Hud.LLAMA))
		var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 8); f.add_theme_constant_override("v_separation", 8); l.add_child(f)
		for id: String in ok:
			var b := hud._bot(Mascotas.M[id][0], func(): pa[i] = id; pintar(), 150, 18)
			b.custom_minimum_size.y = 44
			if pa[i] == id: hud.encendido(b)
			f.add_child(b)
	if ok.size() >= 2:
		var no := Mascotas.puede_criar(datos, pa[0], pa[1])
		var b := hud._bot("Poner el huevo: 80 de cera" if no == "" else no, func(): Mascotas.cria(datos, pa[0], pa[1]); Data.save_store(datos); pintar(), 420, 21)
		b.disabled = no != ""; b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		l.add_child(b)
	l.add_child(hud._txt("Colores", 26, Hud.LLAMA, true))
	for id: String in d["mias"]:
		var li := Mascotas.lin(datos, id)
		if int(li["g"]) == 0: continue
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); l.add_child(h)
		var t := hud._txt("%s, gen. %d" % [Mascotas.M[id][0], int(li["g"])], 20); t.custom_minimum_size.x = 210; h.add_child(t)
		for c in li["cols"]:
			var b := hud._bot(Mascotas.COL[int(c)][0], func(): li["col"] = int(c); Data.save_store(datos); pintar(), 110, 17)
			b.custom_minimum_size.y = 42
			if int(li["col"]) == int(c): hud.encendido(b)
			h.add_child(b)

func _mon(l: Control) -> void:
	hud._parrafo(l, "Una vez por noche puede asomar la montura salvaje de la zona. Acércate y aguanta encima llevando la palanca hacia la flecha. Montada vas más rápido, atropellas, y los golpes se los lleva ella.", 19, Color("b9c3d6"))
	var d := Monturas.de(datos)
	var g := GridContainer.new(); g.columns = 2
	g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 10)
	l.add_child(g)
	for id: String in Monturas.M:
		var q: Array = Monturas.M[id]
		var ten: bool = id in d["mias"]
		var b := hud._bot("", func(): d["va"] = "" if d["va"] == id else id; Data.save_store(datos); pintar(), 560)
		b.custom_minimum_size = Vector2(560, 92); b.disabled = not ten
		if d["va"] == id: hud.encendido(b)
		b.draw.connect(func():
			b.draw_texture_rect(Items.dibujo("m_" + id), Rect2(12, 8, 76, 76), false, Color.WHITE if ten else Color(0, 0, 0, 0.6))
			b.draw_string(hud.f_txt, Vector2(104, 32), q[0] if ten else "???", HORIZONTAL_ALIGNMENT_LEFT, 440, 21, Hud.LLAMA if ten else Color("6b7484"))
			b.draw_string(hud.f_txt, Vector2(104, 56), q[2] if ten else "Anda por %s" % ("cualquier zona, tras tres albas" if q[1] == "alba" else Zonas.Z[q[1]]["n"]), HORIZONTAL_ALIGNMENT_LEFT, 446, 16, Hud.PAPEL if ten else Color("8a95a8"))
			if ten: b.draw_string(hud.f_txt, Vector2(104, 78), "Velocidad +%d %%, aguante %d" % [roundi((q[4] - 1.0) * 100), int(q[5])], HORIZONTAL_ALIGNMENT_LEFT, 440, 16, Color("8df08a")))
		g.add_child(b)
