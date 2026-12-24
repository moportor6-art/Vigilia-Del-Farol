extends RefCounted
## 1.711: notas del parche. Lo que cambió en cada versión, sacado del roadmap por tools/notas.py. (Sin class_name.)

const COL := {"nuevo": ["Nuevo", "8df08a"], "mejora": ["Mejorado", "ffd76a"], "arreglo": ["Arreglado", "8fd0ff"]}
static var _l: Array = []
static var ver := ""

static func lee() -> Array:
	if _l.is_empty():
		var d = JSON.parse_string(FileAccess.get_file_as_string("res://notas.json")) if FileAccess.file_exists("res://notas.json") else null
		if d is Array: _l = d
	return _l
static func ultima() -> String: return str(lee()[0]["v"]) if not lee().is_empty() else ""
## Versiones que aún no has visto, de la más nueva a la más vieja
static func nuevas(desde: String) -> Array: return lee().filter(func(n): return float(n["v"]) > float(desde))

static func pinta(hud, desde := "", sabe := true) -> void:
	var p: Control = hud._panel(0.9)
	var v := VBoxContainer.new()
	p.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 44; v.offset_right = -44; v.offset_top = 16; v.offset_bottom = -16
	v.add_theme_constant_override("separation", 10)
	var cab := HBoxContainer.new(); v.add_child(cab)
	var nu := nuevas(desde) if desde != "" else []
	var ti: Label = hud._txt("Esto es lo nuevo" if not nu.is_empty() else "Notas del parche", 42, hud.LLAMA, true)
	ti.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cab.add_child(ti)
	var be: Button = hud._bot("Entendido" if not nu.is_empty() else "Volver", hud.ver_menu, 210, 24)
	hud.encendido(be); cab.add_child(be)
	if not nu.is_empty(): hud._parrafo(v, ("Has pasado de la %s a la %s." % [desde, ultima()] if sabe else "Tu juego está en la %s." % ultima()) + " Puedes repasarlo cuando quieras en Novedades.", 19, Color("b9c3d6"))
	var h := HBoxContainer.new(); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; h.add_theme_constant_override("separation", 20)
	v.add_child(h)
	if nu.is_empty():
		var li := _rueda(h, 236.0)
		if ver == "" or not lee().any(func(n): return n["v"] == ver): ver = ultima()
		for n: Dictionary in lee():
			var b: Button = hud._bot(str(n["v"]) + ("   " + n["f"] if n["f"] != "" else ""), func(): ver = n["v"]; pinta(hud), 214, 20)
			b.custom_minimum_size.y = 46
			li.add_child(b)
			if n["v"] == ver: hud.encendido(b); b.ready.connect(func(): li.get_parent().ensure_control_visible.call_deferred(b))
		nu = lee().filter(func(n): return n["v"] == ver)
	var d := _rueda(h, 0.0)
	for n: Dictionary in nu: _version(hud, d, n)
	be.grab_focus.call_deferred()

static func _rueda(h: Control, w: float) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	if w > 0.0: sc.custom_minimum_size.x = w
	else: sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(sc)
	var l := VBoxContainer.new()
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_constant_override("separation", 8)
	sc.add_child(l)
	return l

static func _version(hud, d: Control, n: Dictionary) -> void:
	d.add_child(hud._txt("%s%s" % [n["v"], "  " + n["t"] if n["t"] != "" else ""], 32, hud.LLAMA, true))
	if n["r"] != "": hud._parrafo(d, n["r"] + ("" if str(n["r"]).ends_with(".") else "."), 20, Color("e8dcc8"))
	for k: String in COL:
		var l: Array = n["l"].filter(func(q): return q[0] == k)
		if l.is_empty(): continue
		d.add_child(hud._txt(COL[k][0], 21, Color(COL[k][1])))
		for q: Array in l:
			var f := HBoxContainer.new(); f.add_theme_constant_override("separation", 10)
			var pu: Label = hud._txt("•", 19, Color(COL[k][1])); pu.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			f.add_child(pu); d.add_child(f)
			var t: Label = hud._txt(q[1], 19, Color("d5dbe8"))
			t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			f.add_child(t)
	var e := Control.new(); e.custom_minimum_size.y = 14; d.add_child(e)

## Al llegar al menú: ¿hay algo que contar? Devuelve true si abrió las notas
static func toca(hud) -> bool:
	var d: Dictionary = hud.main.datos
	var u := ultima()
	if u == "" or not d["creado"]: return false
	var a := str(d.get("nota_vista", ""))
	if a == u: return false
	var nueva: bool = a == "" and int(d["cont"].get("noches", 0)) == 0      # recién instalado: nada que contar
	d["nota_vista"] = u; Data.save_store(d)
	if nueva or float(a) > float(u): return false
	pinta(hud, a if a != "" else "1.7", a != "")
	return true
