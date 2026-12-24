extends Control
## 2.1: jugar a dos. Misma pantalla, por wifi o por código
var hud
var datos: Dictionary
var red
var _i := 0
var _l := []
var _quien: Label
var _est: Label
var _salas: VBoxContainer
var _cod: Array = []

func _ready() -> void:
	red = hud.main.red
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new(); add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 50; v.offset_right = -50; v.offset_top = 20; v.offset_bottom = -20
	v.add_theme_constant_override("separation", 14)
	var h := HBoxContainer.new(); v.add_child(h)
	var t: Label = hud._txt("Jugar a dos", 44, Hud.LLAMA, true); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t); h.add_child(hud._bot("Volver", func(): red.corta(); hud.ver_mapa(), 170))
	var sel: Dictionary = datos["sel"]
	var mo: String = sel["modo"] if sel["modo"] in ["noche", "sinfin", "jefes", "calma"] else "noche"
	v.add_child(hud._txt("%s, %s, oscuridad %d" % [Zonas.Z[datos["zona"]]["n"], {"noche": "una noche", "sinfin": "sin fin", "jefes": "solo jefes", "calma": "en calma"}[mo], 0 if mo == "calma" else int(sel["osc"])], 21, Color("b9c3d6")))
	var f := HBoxContainer.new(); f.add_theme_constant_override("separation", 34); f.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(f)
	# misma pantalla
	var a := _col(f, "Misma pantalla")
	for i in datos["pjs"].size(): if i != int(datos["pj"]): _l.append(datos["pjs"][i])
	for c: String in Clases.ORDEN: _l.append({"clase": c})
	var fi := HBoxContainer.new(); a.add_child(fi)
	fi.add_child(hud._bot("<", func(): _gira(-1), 64)); _quien = hud._txt("", 23); _quien.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quien.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _quien.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; _quien.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_quien.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fi.add_child(_quien); fi.add_child(hud._bot(">", func(): _gira(1), 64)); _gira(0)
	var n := Input.get_connected_joypads().size()
	_par(a, "Con dos mandos, uno cada una." if n > 1 else "El mando lo lleva la segunda. La primera, la pantalla o el teclado." if n == 1 else "Conecta un mando para la segunda. Con teclado: flechas para andar y el bloque de números para lo demás.")
	var b: Button = hud._bot("Empezar a dos", func(): red.corta(); hud.main.jugar_duo(elegida()), 300, 26); a.add_child(b); hud.encendido(b)
	# wifi
	var w := _col(f, "Por wifi")
	_par(w, "Las dos en la misma red. Una abre la sala y la otra la toca en la lista.")
	w.add_child(hud._bot("Abrir sala", red.abre_wifi, 300, 24))
	_salas = VBoxContainer.new(); w.add_child(_salas)
	var fw := HBoxContainer.new(); w.add_child(fw)
	var nu := _campo("Número", 3); nu.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER; fw.add_child(nu)
	fw.add_child(hud._bot("Entrar", func(): if nu.text.is_valid_int(): red.entra_wifi(nu.text), 150, 22))
	_par(w, "Si no sale en la lista, escribe el número de la sala.")
	# código
	var c := _col(f, "Por código")
	var av := _par(c, "")
	var ba: Button = hud._bot("Pedir código", red.abre_codigo, 300, 24); c.add_child(ba)
	var fc := HBoxContainer.new(); c.add_child(fc)
	var co := _campo("ABCDE", 5); fc.add_child(co)
	var be: Button = hud._bot("Entrar", func(): red.entra_codigo(co.text), 150, 22); fc.add_child(be)
	_cod = [av, ba, be, co]
	_est = hud._txt("", 24, Color("8df08a")); _est.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _est.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _est.custom_minimum_size.y = 60; v.add_child(_est)
	red.cambia.connect(_dice); red.salas.connect(_pinta)
	red.busca(); _pinta(); b.grab_focus.call_deferred()

func _exit_tree() -> void: if red.modo == "busca": red.corta()
func _dice(t: String) -> void: _est.text = t
func _col(f: Control, t: String) -> VBoxContainer:
	var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.size_flags_stretch_ratio = 1.0; v.add_theme_constant_override("separation", 12); f.add_child(v)
	v.add_child(hud._txt(t, 30, Hud.LLAMA, true)); return v
func _par(v: Control, t: String) -> Label:
	var l: Label = hud._txt(t, 20, Hud.PAPEL); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 250; v.add_child(l); return l
func _campo(t: String, n: int) -> LineEdit:
	var e := LineEdit.new(); e.placeholder_text = t; e.max_length = n; e.custom_minimum_size = Vector2(130, 56); e.size_flags_horizontal = Control.SIZE_EXPAND_FILL; e.add_theme_font_size_override("font_size", 24); return e
func _gira(k: int) -> void:
	_i = posmod(_i + k, _l.size()); var p: Dictionary = _l[_i]
	_quien.text = "%s\n%s" % [p["nombre"], Clases.C[p["clase"]]["n"]] if p.has("nombre") else "%s\nnueva" % Clases.C[p["clase"]]["n"]
func elegida() -> Dictionary:
	var p: Dictionary = _l[_i]
	return p if p.has("nombre") else Clases.nuevo(p["clase"], "Dos")
func _pinta() -> void:
	for x: Node in _salas.get_children(): x.queue_free()
	for k: String in red.lista:
		var q: Array = red.lista[k]
		_salas.add_child(hud._bot("%s, %s" % [q[0], q[1]] if q[2] == red.version() else "%s (versión %s)" % [q[0], q[2]], red.entra_wifi.bind(k), 300, 20))
	var hay: bool = red.url != ""
	_cod[0].text = "Desde cualquier sitio. Una pide el código y la otra lo escribe." if hay else "Todavía no hay servidor de salas, así que esto no funciona. Por wifi sí."
	_cod[1].disabled = not hay; _cod[2].disabled = not hay; _cod[3].editable = hay
